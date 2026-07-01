#include "HelloGeoSuiteManager.h"
#include <QJsonDocument>
#include <QNetworkRequest>
#include <QNetworkReply>
#include <QSettings>
#include <QCoreApplication>

HelloGeoSuiteManager::HelloGeoSuiteManager(QObject *parent)
    : QObject(parent), _net(new QNetworkAccessManager(this)) { _load(); }

HelloGeoSuiteManager *HelloGeoSuiteManager::instance() {
    static HelloGeoSuiteManager *i = new HelloGeoSuiteManager(QCoreApplication::instance());
    return i;
}

void HelloGeoSuiteManager::login(const QString &email, const QString &password) {
    if (_busy) return;
    _busy = true; _setError({}); emit authStateChanged();

    QNetworkRequest req{QUrl(QString::fromLatin1(kLoginUrl))};
    req.setHeader(QNetworkRequest::ContentTypeHeader, "application/json");
    QJsonObject body; body["email"] = email; body["password"] = password;
    QNetworkReply *reply = _net->post(req, QJsonDocument(body).toJson(QJsonDocument::Compact));

    connect(reply, &QNetworkReply::finished, this, [this, reply]() {
        reply->deleteLater();
        _busy = false;
        const QJsonDocument doc = QJsonDocument::fromJson(reply->readAll());
        const QJsonObject   obj = doc.isObject() ? doc.object() : QJsonObject();

        if (reply->error() != QNetworkReply::NoError) {
            QString err = obj.value("message").toString();
            if (err.isEmpty()) err = reply->errorString();
            _setError(err); emit authStateChanged(); return;
        }

        _userName     = obj.value("userName").toString();
        _userId       = obj.value("userId").toString();
        _accessToken  = obj.value("accessToken").toString();
        _refreshToken = obj.value("refreshToken").toString();

        if (_accessToken.isEmpty()) { _setError(tr("Login failed")); emit authStateChanged(); return; }

        _loggedIn = true;
        _save();
        emit authStateChanged();
        emit loginSucceeded();
    });
}

void HelloGeoSuiteManager::logout() {
    _loggedIn=false; _userName.clear(); _accessToken.clear(); _refreshToken.clear();
    QSettings s; s.beginGroup("HGSuite"); s.remove({}); s.endGroup();
    emit authStateChanged();
}

void HelloGeoSuiteManager::_save() {
    QSettings s; s.beginGroup("HGSuite");
    s.setValue("token",_accessToken); s.setValue("refresh",_refreshToken);
    s.setValue("name",_userName); s.setValue("uid",_userId);
    s.endGroup();
}

void HelloGeoSuiteManager::_load() {
    QSettings s; s.beginGroup("HGSuite");
    _accessToken=s.value("token").toString(); _refreshToken=s.value("refresh").toString();
    _userName=s.value("name").toString(); _userId=s.value("uid").toString();
    s.endGroup();
    _loggedIn = !_accessToken.isEmpty();
}

void HelloGeoSuiteManager::_setError(const QString &e) {
    if (_error!=e) { _error=e; emit errorMessageChanged(); }
}
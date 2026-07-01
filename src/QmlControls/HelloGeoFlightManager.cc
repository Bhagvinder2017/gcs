#include "HelloGeoFlightManager.h"
#include <QJsonDocument>
#include <QNetworkRequest>
#include <QSettings>
#include <QCoreApplication>

HelloGeoFlightManager::HelloGeoFlightManager(QObject *parent)
    : QObject(parent), _net(new QNetworkAccessManager(this)) { _load(); }

HelloGeoFlightManager *HelloGeoFlightManager::instance() {
    static HelloGeoFlightManager *i = new HelloGeoFlightManager(QCoreApplication::instance());
    return i;
}

void HelloGeoFlightManager::_post(const QString &path, const QJsonObject &body,
    std::function<void(bool, const QJsonObject &, const QString &)> cb)
{
    QNetworkRequest req{QUrl(QString::fromLatin1(kBase) + path)};
    req.setHeader(QNetworkRequest::ContentTypeHeader, "application/json");
    if (!_token.isEmpty()) req.setRawHeader("Authorization", "Bearer " + _token.toUtf8());
    QNetworkReply *reply = _net->post(req, QJsonDocument(body).toJson(QJsonDocument::Compact));
    connect(reply, &QNetworkReply::finished, this, [reply, cb]() {
        reply->deleteLater();
        const QJsonDocument doc = QJsonDocument::fromJson(reply->readAll());
        const QJsonObject   obj = doc.isObject() ? doc.object() : QJsonObject();
        if (reply->error() != QNetworkReply::NoError) {
            QString err = obj.value("message").toString();
            if (err.isEmpty()) err = reply->errorString();
            cb(false, obj, err); return;
        }
        if (!obj.value("success").toBool(true)) { cb(false, obj, obj.value("message").toString()); return; }
        cb(true, obj, {});
    });
}

void HelloGeoFlightManager::sendOtp(const QString &email) {
    _setState(Loading);
    _post("/send-otp", {{"email", email}}, [this](bool ok, const QJsonObject &, const QString &err) {
        if (ok) { _setState(Idle); emit otpSent(); } else { _setState(Error); _setError(err); }
    });
}

void HelloGeoFlightManager::verifyOtp(const QString &email, const QString &otp) {
    _setState(Loading);
    _post("/verify-otp", {{"email", email}, {"otp", otp}}, [this](bool ok, const QJsonObject &, const QString &err) {
        if (ok) { _setState(Idle); emit otpVerified(); } else { _setState(Error); _setError(err); }
    });
}

void HelloGeoFlightManager::registerUser(const QString &email, const QString &password,
    const QString &firstName, const QString &lastName, const QString &country)
{
    _setState(Loading);
    QJsonObject body{{"email",email},{"password",password},{"firstName",firstName},{"lastName",lastName},{"country",country}};
    _post("/register", body, [this, email, firstName, lastName](bool ok, const QJsonObject &, const QString &err) {
        if (ok) { _email=email; _firstName=firstName; _lastName=lastName; _setState(RequiresActivation); emit registrationComplete(); }
        else { _setState(Error); _setError(err); }
    });
}

void HelloGeoFlightManager::activateLicense(const QString &email, const QString &licenseKey) {
    _setState(Loading);
    _post("/activate", {{"email",email},{"licenseKey",licenseKey}}, [this](bool ok, const QJsonObject &resp, const QString &err) {
        if (ok) {
            _token = resp.value("token").toString();
            const QJsonObject u = resp.value("user").toObject();
            _email=u.value("email").toString(); _firstName=u.value("firstName").toString(); _lastName=u.value("lastName").toString();
            _save(); _setState(LoggedIn); emit activationSucceeded();
        } else { _setState(Error); _setError(err); }
    });
}

void HelloGeoFlightManager::login(const QString &email, const QString &password) {
    _setState(Loading);
    _post("/login", {{"email",email},{"password",password}}, [this](bool ok, const QJsonObject &resp, const QString &err) {
        if (ok) {
            _token = resp.value("token").toString();
            const QJsonObject u = resp.value("user").toObject();
            _email=u.value("email").toString(); _firstName=u.value("firstName").toString(); _lastName=u.value("lastName").toString();
            _save(); _setState(LoggedIn); emit loginSucceeded();
        } else {
            _setState(resp.value("requiresActivation").toBool(false) ? RequiresActivation : Error);
            _setError(err);
        }
    });
}

void HelloGeoFlightManager::logout() {
    _token.clear(); _email.clear(); _firstName.clear(); _lastName.clear();
    QSettings s; s.beginGroup("HGFlight"); s.remove({}); s.endGroup();
    _setState(Idle);
}

void HelloGeoFlightManager::_save() {
    QSettings s; s.beginGroup("HGFlight");
    s.setValue("token",_token); s.setValue("email",_email);
    s.setValue("first",_firstName); s.setValue("last",_lastName);
    s.endGroup();
}

void HelloGeoFlightManager::_load() {
    QSettings s; s.beginGroup("HGFlight");
    _token=s.value("token").toString(); _email=s.value("email").toString();
    _firstName=s.value("first").toString(); _lastName=s.value("last").toString();
    s.endGroup();
    _state = _token.isEmpty() ? Idle : LoggedIn;
}

void HelloGeoFlightManager::_setState(int st) { if (_state!=st){_state=st; emit authStateChanged();} }
void HelloGeoFlightManager::_setError(const QString &e) { if (_error!=e){_error=e; emit errorMessageChanged();} }
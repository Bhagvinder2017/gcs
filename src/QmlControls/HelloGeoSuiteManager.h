#pragma once
#include <QObject>
#include <QString>
#include <QJsonObject>
#include <QNetworkAccessManager>
#include <functional>

class HelloGeoSuiteManager : public QObject
{
    Q_OBJECT
    Q_PROPERTY(bool    isLoggedIn   READ isLoggedIn   NOTIFY authStateChanged)
    Q_PROPERTY(bool    isBusy       READ isBusy       NOTIFY authStateChanged)
    Q_PROPERTY(QString userName     READ userName     NOTIFY authStateChanged)
    Q_PROPERTY(QString errorMessage READ errorMessage NOTIFY errorMessageChanged)

public:
    explicit HelloGeoSuiteManager(QObject *parent = nullptr);
    static HelloGeoSuiteManager *instance();

    bool    isLoggedIn()   const { return _loggedIn; }
    bool    isBusy()       const { return _busy; }
    QString userName()     const { return _userName; }
    QString errorMessage() const { return _error; }

public slots:
    void login(const QString &email, const QString &password);
    void logout();

signals:
    void authStateChanged();
    void errorMessageChanged();
    void loginSucceeded();

private:
    void _save(); void _load();
    void _setError(const QString &e);

    static constexpr const char *kLoginUrl = "https://apiv2.hellogeo.world/api/v1/auth/client/login";
    QNetworkAccessManager *_net = nullptr;
    bool    _loggedIn = false;
    bool    _busy     = false;
    QString _userName, _userId, _accessToken, _refreshToken, _error;
};
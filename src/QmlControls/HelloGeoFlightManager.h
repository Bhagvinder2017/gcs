#pragma once
#include <QObject>
#include <QString>
#include <QJsonObject>
#include <QNetworkAccessManager>
#include <functional>

class HelloGeoFlightManager : public QObject
{
    Q_OBJECT
    Q_PROPERTY(bool    isLoggedIn   READ isLoggedIn   NOTIFY authStateChanged)
    Q_PROPERTY(bool    isBusy       READ isBusy       NOTIFY authStateChanged)
    Q_PROPERTY(QString userName     READ userName     NOTIFY authStateChanged)
    Q_PROPERTY(QString errorMessage READ errorMessage NOTIFY errorMessageChanged)

public:
    explicit HelloGeoFlightManager(QObject *parent = nullptr);
    static HelloGeoFlightManager *instance();

    enum AuthState { Idle=0, Loading=1, LoggedIn=2, RequiresActivation=3, Error=4 };
    Q_ENUM(AuthState)

    bool    isLoggedIn()   const { return _state == LoggedIn; }
    bool    isBusy()       const { return _state == Loading; }
    QString userName()     const { return (_firstName + " " + _lastName).trimmed().isEmpty() ? _email : (_firstName + " " + _lastName).trimmed(); }
    QString errorMessage() const { return _error; }
    int     authState()    const { return _state; }
    QString authToken()    const { return _token; }

public slots:
    void sendOtp(const QString &email);
    void verifyOtp(const QString &email, const QString &otp);
    void registerUser(const QString &email, const QString &password, const QString &firstName, const QString &lastName, const QString &country);
    void activateLicense(const QString &email, const QString &licenseKey);
    void login(const QString &email, const QString &password);
    void logout();

signals:
    void authStateChanged();
    void errorMessageChanged();
    void otpSent();
    void otpVerified();
    void registrationComplete();
    void activationSucceeded();
    void loginSucceeded();

private:
    void _post(const QString &path, const QJsonObject &body, std::function<void(bool, const QJsonObject &, const QString &)> cb);
    void _setState(int s);
    void _setError(const QString &e);
    void _save(); void _load();

    static constexpr const char *kBase = "https://metapi.hellogeo.world/api/gcs/auth";
    QNetworkAccessManager *_net = nullptr;
    int     _state = Idle;
    QString _token, _email, _firstName, _lastName, _error;
};
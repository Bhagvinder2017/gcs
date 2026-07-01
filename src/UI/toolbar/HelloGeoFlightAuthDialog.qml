/****************************************************************************
 * HelloGeo Flight - Login / Create Account popup
 ****************************************************************************/
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QGroundControl
import QGroundControl.Controls
import QGroundControl.Palette
import QGroundControl.ScreenTools

Popup {
    id:                 _root
    modal:              true
    focus:              true
    parent:             Overlay.overlay
    dim:                true
    anchors.centerIn:   parent
    width:              ScreenTools.defaultFontPixelWidth * 40
    padding:            0
    closePolicy:        Popup.CloseOnEscape | Popup.CloseOnPressOutside

    readonly property int sWelcome:   0
    readonly property int sLogin:     1
    readonly property int sOtpEmail:  2
    readonly property int sOtpVerify: 3
    readonly property int sDetails:   4
    readonly property int sActivate:  5
    readonly property int sConnected: 6

    property int    _screen:       QGroundControl.helloGeoFlight.isLoggedIn ? sConnected : sWelcome
    property string _pendingEmail: ""
    property real   _m:            ScreenTools.defaultFontPixelHeight

    QGCPalette { id: qgcPal; colorGroupEnabled: true }

    background: Rectangle {
        color: qgcPal.window; border.color: qgcPal.text; border.width: 1
        radius: ScreenTools.defaultFontPixelWidth / 2
    }

    onOpened: { _screen = QGroundControl.helloGeoFlight.isLoggedIn ? sConnected : sWelcome }

    Connections {
        target: QGroundControl.helloGeoFlight
        function onOtpSent()              { _screen = sOtpVerify }
        function onOtpVerified()          { _screen = sDetails }
        function onRegistrationComplete() { _screen = sActivate }
        function onActivationSucceeded()  { _screen = sConnected }
        function onLoginSucceeded()       { _screen = sConnected }
        function onAuthStateChanged() {
            if (QGroundControl.helloGeoFlight.authState === 3) _screen = sActivate
        }
    }

    contentItem: Flickable {
        implicitWidth:  _root.width
        implicitHeight: Math.min(_col.implicitHeight + _m * 2, 580)
        contentWidth:   width
        contentHeight:  _col.implicitHeight + _m * 2
        clip:           true

        ColumnLayout {
            id: _col
            x: _m; y: _m
            width:   parent.width - _m * 2
            spacing: ScreenTools.defaultFontPixelHeight * 0.6

            // Header
            RowLayout {
                Layout.fillWidth: true
                QGCColoredImage {
                    visible: _screen > sWelcome && _screen < sConnected
                    width: ScreenTools.defaultFontPixelHeight; height: width
                    sourceSize.height: height; source: "/qmlimages/ArrowLeft.svg"
                    color: qgcPal.text; fillMode: Image.PreserveAspectFit
                    QGCMouseArea { anchors.fill: parent; onClicked: {
                        if (_screen===sLogin||_screen===sOtpEmail) _screen=sWelcome
                        else if (_screen===sOtpVerify) _screen=sOtpEmail
                        else if (_screen===sDetails)   _screen=sOtpVerify
                        else if (_screen===sActivate)  _screen=sWelcome
                    }}
                }
                QGCLabel {
                    Layout.fillWidth: true; font.bold: true; color: qgcPal.text
                    font.pointSize: ScreenTools.mediumFontPointSize
                    text: { switch(_screen) {
                        case sLogin:     return qsTr("Log In")
                        case sOtpEmail:  return qsTr("Create Account")
                        case sOtpVerify: return qsTr("Verify Email")
                        case sDetails:   return qsTr("Your Details")
                        case sActivate:  return qsTr("Activate Account")
                        case sConnected: return qsTr("HelloGeo Flight")
                        default:         return qsTr("HelloGeo Flight")
                    }}
                }
                QGCColoredImage {
                    width: ScreenTools.defaultFontPixelHeight; height: width
                    sourceSize.height: height; source: "/qmlimages/XDelete.svg"
                    color: qgcPal.text; fillMode: Image.PreserveAspectFit
                    QGCMouseArea { anchors.fill: parent; onClicked: _root.close() }
                }
            }

            Rectangle { Layout.fillWidth: true; height: 1; color: qgcPal.windowShade }

            QGCLabel {
                visible: QGroundControl.helloGeoFlight.errorMessage.length > 0 && _screen !== sConnected
                text: QGroundControl.helloGeoFlight.errorMessage
                color: qgcPal.colorRed; wrapMode: Text.WordWrap; Layout.fillWidth: true
            }

            // WELCOME
            ColumnLayout {
                visible: _screen === sWelcome; Layout.fillWidth: true
                spacing: ScreenTools.defaultFontPixelHeight
                QGCLabel { text: qsTr("Log in or create a HelloGeo Flight account."); wrapMode: Text.WordWrap; color: qgcPal.text; Layout.fillWidth: true }
                QGCButton { Layout.fillWidth: true; text: qsTr("Log In");         onClicked: _screen = sLogin }
                QGCButton { Layout.fillWidth: true; text: qsTr("Create Account"); onClicked: _screen = sOtpEmail }
            }

            // LOGIN
            ColumnLayout {
                visible: _screen === sLogin; Layout.fillWidth: true
                spacing: ScreenTools.defaultFontPixelHeight * 0.5
                QGCLabel { text: qsTr("Email"); font.pointSize: ScreenTools.smallFontPointSize; color: qgcPal.text }
                QGCTextField { id: liEmail; Layout.fillWidth: true; placeholderText: qsTr("your@email.com"); inputMethodHints: Qt.ImhEmailCharactersOnly }
                QGCLabel { text: qsTr("Password"); font.pointSize: ScreenTools.smallFontPointSize; color: qgcPal.text }
                QGCTextField { id: liPass; Layout.fillWidth: true; placeholderText: qsTr("Password"); echoMode: liShow.checked ? TextInput.Normal : TextInput.Password }
                RowLayout { spacing: ScreenTools.defaultFontPixelWidth/2
                    QGCCheckBoxSlider { id: liShow }
                    QGCLabel { text: qsTr("Show password"); color: qgcPal.text }
                }
                QGCButton {
                    Layout.fillWidth: true
                    text: QGroundControl.helloGeoFlight.isBusy ? qsTr("Logging In...") : qsTr("Log In")
                    enabled: liEmail.text.length > 0 && liPass.text.length > 0 && !QGroundControl.helloGeoFlight.isBusy
                    onClicked: { _pendingEmail = liEmail.text.trim(); QGroundControl.helloGeoFlight.login(_pendingEmail, liPass.text) }
                }
                BusyIndicator { Layout.alignment: Qt.AlignHCenter; running: QGroundControl.helloGeoFlight.isBusy; visible: running }
            }

            // SIGNUP STEP 1: EMAIL
            ColumnLayout {
                visible: _screen === sOtpEmail; Layout.fillWidth: true
                spacing: ScreenTools.defaultFontPixelHeight * 0.5
                QGCLabel { text: qsTr("Enter your email — we'll send a verification code."); wrapMode: Text.WordWrap; color: qgcPal.text; Layout.fillWidth: true }
                QGCLabel { text: qsTr("Email"); font.pointSize: ScreenTools.smallFontPointSize; color: qgcPal.text }
                QGCTextField { id: suEmail; Layout.fillWidth: true; placeholderText: qsTr("your@email.com"); inputMethodHints: Qt.ImhEmailCharactersOnly }
                QGCButton {
                    Layout.fillWidth: true
                    text: QGroundControl.helloGeoFlight.isBusy ? qsTr("Sending...") : qsTr("Send Verification Code")
                    enabled: suEmail.text.length > 0 && !QGroundControl.helloGeoFlight.isBusy
                    onClicked: { _pendingEmail = suEmail.text.trim(); QGroundControl.helloGeoFlight.sendOtp(_pendingEmail) }
                }
                BusyIndicator { Layout.alignment: Qt.AlignHCenter; running: QGroundControl.helloGeoFlight.isBusy; visible: running }
            }

            // SIGNUP STEP 2: OTP
            ColumnLayout {
                visible: _screen === sOtpVerify; Layout.fillWidth: true
                spacing: ScreenTools.defaultFontPixelHeight * 0.5
                QGCLabel { text: qsTr("Enter the 6-digit code sent to %1").arg(_pendingEmail); wrapMode: Text.WordWrap; color: qgcPal.text; Layout.fillWidth: true }
                QGCTextField { id: otpField; Layout.fillWidth: true; placeholderText: qsTr("123456"); inputMethodHints: Qt.ImhDigitsOnly; maximumLength: 6 }
                QGCButton {
                    Layout.fillWidth: true
                    text: QGroundControl.helloGeoFlight.isBusy ? qsTr("Verifying...") : qsTr("Verify Code")
                    enabled: otpField.text.length === 6 && !QGroundControl.helloGeoFlight.isBusy
                    onClicked: QGroundControl.helloGeoFlight.verifyOtp(_pendingEmail, otpField.text)
                }
                QGCButton { Layout.fillWidth: true; text: qsTr("Resend Code"); enabled: !QGroundControl.helloGeoFlight.isBusy; onClicked: QGroundControl.helloGeoFlight.sendOtp(_pendingEmail) }
                BusyIndicator { Layout.alignment: Qt.AlignHCenter; running: QGroundControl.helloGeoFlight.isBusy; visible: running }
            }

            // SIGNUP STEP 3: DETAILS
            ColumnLayout {
                visible: _screen === sDetails; Layout.fillWidth: true
                spacing: ScreenTools.defaultFontPixelHeight * 0.5
                QGCLabel { text: qsTr("First Name"); font.pointSize: ScreenTools.smallFontPointSize; color: qgcPal.text }
                QGCTextField { id: dtFirst; Layout.fillWidth: true; placeholderText: qsTr("First name") }
                QGCLabel { text: qsTr("Last Name"); font.pointSize: ScreenTools.smallFontPointSize; color: qgcPal.text }
                QGCTextField { id: dtLast; Layout.fillWidth: true; placeholderText: qsTr("Last name") }
                QGCLabel { text: qsTr("Country"); font.pointSize: ScreenTools.smallFontPointSize; color: qgcPal.text }
                QGCTextField { id: dtCountry; Layout.fillWidth: true; text: qsTr("India"); placeholderText: qsTr("India") }
                QGCLabel { text: qsTr("Password"); font.pointSize: ScreenTools.smallFontPointSize; color: qgcPal.text }
                QGCTextField { id: dtPass; Layout.fillWidth: true; placeholderText: qsTr("Min 8 characters"); echoMode: dtShow.checked ? TextInput.Normal : TextInput.Password }
                RowLayout { spacing: ScreenTools.defaultFontPixelWidth/2
                    QGCCheckBoxSlider { id: dtShow }
                    QGCLabel { text: qsTr("Show password"); color: qgcPal.text }
                }
                QGCButton {
                    Layout.fillWidth: true
                    text: QGroundControl.helloGeoFlight.isBusy ? qsTr("Creating Account...") : qsTr("Create Account")
                    enabled: dtFirst.text.length>0 && dtLast.text.length>0 && dtPass.text.length>=8 && !QGroundControl.helloGeoFlight.isBusy
                    onClicked: QGroundControl.helloGeoFlight.registerUser(_pendingEmail, dtPass.text, dtFirst.text.trim(), dtLast.text.trim(), dtCountry.text.trim())
                }
                BusyIndicator { Layout.alignment: Qt.AlignHCenter; running: QGroundControl.helloGeoFlight.isBusy; visible: running }
            }

            // ACTIVATE
            ColumnLayout {
                visible: _screen === sActivate; Layout.fillWidth: true
                spacing: ScreenTools.defaultFontPixelHeight * 0.5
                QGCLabel { text: qsTr("Account created! Check your email for the license key."); wrapMode: Text.WordWrap; color: qgcPal.text; Layout.fillWidth: true }
                QGCLabel { text: qsTr("License Key"); font.pointSize: ScreenTools.smallFontPointSize; color: qgcPal.text }
                QGCTextField { id: actKey; Layout.fillWidth: true; placeholderText: qsTr("HGEO-XXXX-XXXX-XXXX") }
                QGCButton {
                    Layout.fillWidth: true
                    text: QGroundControl.helloGeoFlight.isBusy ? qsTr("Activating...") : qsTr("Activate Account")
                    enabled: actKey.text.length > 0 && !QGroundControl.helloGeoFlight.isBusy
                    onClicked: QGroundControl.helloGeoFlight.activateLicense(_pendingEmail, actKey.text.trim())
                }
                BusyIndicator { Layout.alignment: Qt.AlignHCenter; running: QGroundControl.helloGeoFlight.isBusy; visible: running }
            }

            // CONNECTED
            ColumnLayout {
                visible: _screen === sConnected; Layout.fillWidth: true
                spacing: ScreenTools.defaultFontPixelHeight * 0.5
                QGCLabel { text: qsTr("Logged in as"); color: qgcPal.text }
                QGCLabel { text: QGroundControl.helloGeoFlight.userName; font.bold: true; font.pointSize: ScreenTools.mediumFontPointSize; color: qgcPal.text }
                Rectangle { Layout.fillWidth: true; height: 1; color: qgcPal.windowShade }
                QGCButton { Layout.fillWidth: true; text: qsTr("Logout"); onClicked: { QGroundControl.helloGeoFlight.logout(); _root.close() } }
            }

            Item { height: _m / 2 }
        }
    }
}

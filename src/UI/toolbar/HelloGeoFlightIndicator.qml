/****************************************************************************
 * HelloGeo Flight - Toolbar indicator
 ****************************************************************************/
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QGroundControl
import QGroundControl.Controls
import QGroundControl.ScreenTools
import QGroundControl.Palette

Item {
    id:             control
    anchors.top:    parent.top
    anchors.bottom: parent.bottom
    width:          _row.width

    property bool showIndicator: true
    property var  mainWindow:    null  // injected by FlyViewToolBarIndicators

    // Helper — works whether mainWindow was injected or not
    function _showDrawer(component) {
        if (mainWindow) {
            mainWindow.showIndicatorDrawer(component, control)
        }
    }
    function _closeDrawer() {
        if (mainWindow) mainWindow.closeIndicatorDrawer()
    }

    QGCPalette { id: qgcPal }

    RowLayout {
        id:             _row
        anchors.top:    parent.top
        anchors.bottom: parent.bottom
        spacing:        ScreenTools.defaultFontPixelWidth

        // ---- LOGGED OUT: Login ----
        Item {
            visible:        !QGroundControl.helloGeoFlight.isLoggedIn
            width:          _loginRow.implicitWidth + ScreenTools.defaultFontPixelWidth
            height:         parent.height

            RowLayout {
                id:                 _loginRow
                anchors.centerIn:   parent
                spacing:            ScreenTools.defaultFontPixelWidth / 2

                QGCColoredImage {
                    width:              ScreenTools.defaultFontPixelHeight * 1.5
                    height:             width
                    sourceSize.height:  height
                    source:             "/qmlimages/Gps.svg"
                    fillMode:           Image.PreserveAspectFit
                    color:              qgcPal.buttonText
                }
                QGCLabel {
                    text:           qsTr("Login")
                    color:          qgcPal.buttonText
                    font.pointSize: ScreenTools.smallFontPointSize
                }
            }

            MouseArea {
                anchors.fill: parent
                onClicked:    control._showDrawer(flightAuthPage)
            }
        }

        // ---- LOGGED IN: User name ----
        Item {
            visible:        QGroundControl.helloGeoFlight.isLoggedIn
            width:          _userRow.implicitWidth + ScreenTools.defaultFontPixelWidth
            height:         parent.height

            RowLayout {
                id:                 _userRow
                anchors.centerIn:   parent
                spacing:            ScreenTools.defaultFontPixelWidth / 2

                QGCColoredImage {
                    width:              ScreenTools.defaultFontPixelHeight * 1.5
                    height:             width
                    sourceSize.height:  height
                    source:             "/qmlimages/Gps.svg"
                    fillMode:           Image.PreserveAspectFit
                    color:              qgcPal.colorGreen
                }
                QGCLabel {
                    text:           QGroundControl.helloGeoFlight.userName
                    color:          qgcPal.buttonText
                    font.pointSize: ScreenTools.smallFontPointSize
                }
            }

            MouseArea {
                anchors.fill: parent
                onClicked:    control._showDrawer(flightAuthPage)
            }
        }

        // ---- LOGGED IN: Connect with Suite ----
        Item {
            visible:        QGroundControl.helloGeoFlight.isLoggedIn
            width:          _suiteRow.implicitWidth + ScreenTools.defaultFontPixelWidth
            height:         parent.height

            RowLayout {
                id:                 _suiteRow
                anchors.centerIn:   parent
                spacing:            ScreenTools.defaultFontPixelWidth / 2

                QGCColoredImage {
                    width:              ScreenTools.defaultFontPixelHeight * 1.5
                    height:             width
                    sourceSize.height:  height
                    source:             "/qmlimages/Gps.svg"
                    fillMode:           Image.PreserveAspectFit
                    color:              QGroundControl.helloGeoSuite.isLoggedIn
                                            ? qgcPal.colorGreen : qgcPal.buttonText
                }
                QGCLabel {
                    text:           QGroundControl.helloGeoSuite.isLoggedIn
                                        ? QGroundControl.helloGeoSuite.userName
                                        : qsTr("Connect with Suite")
                    color:          qgcPal.buttonText
                    font.pointSize: ScreenTools.smallFontPointSize
                }
            }

            MouseArea {
                anchors.fill: parent
                onClicked:    control._showDrawer(suiteLoginPage)
            }
        }
    }

    // ------------------------------------------------------------------
    // HelloGeo Flight Auth Drawer
    // ------------------------------------------------------------------
    Component {
        id: flightAuthPage

        ToolIndicatorPage {
            showExpand: false

            contentComponent: ColumnLayout {
                id:      authContent
                spacing: ScreenTools.defaultFontPixelHeight * 0.6
                width:   ScreenTools.defaultFontPixelWidth * 35

                property string _screen:       "welcome"
                property string _pendingEmail: ""

                Connections {
                    target: QGroundControl.helloGeoFlight
                    function onOtpSent()              { authContent._screen = "otp" }
                    function onOtpVerified()          { authContent._screen = "details" }
                    function onRegistrationComplete() { authContent._screen = "activate" }
                    function onActivationSucceeded()  { control._closeDrawer() }
                    function onLoginSucceeded()       { control._closeDrawer() }
                    function onAuthStateChanged() {
                        if (QGroundControl.helloGeoFlight.authState === 3)
                            authContent._screen = "activate"
                    }
                }

                // ---- Logged In ----
                ColumnLayout {
                    visible:          QGroundControl.helloGeoFlight.isLoggedIn
                    Layout.fillWidth: true
                    spacing:          ScreenTools.defaultFontPixelHeight * 0.5

                    QGCLabel { text: qsTr("Logged in as"); color: qgcPal.text }
                    QGCLabel { text: QGroundControl.helloGeoFlight.userName; font.bold: true; font.pointSize: ScreenTools.mediumFontPointSize; color: qgcPal.text }
                    QGCButton {
                        Layout.fillWidth: true; text: qsTr("Logout")
                        onClicked: { QGroundControl.helloGeoFlight.logout(); control._closeDrawer() }
                    }
                }

                // ---- Welcome ----
                ColumnLayout {
                    visible:          !QGroundControl.helloGeoFlight.isLoggedIn && authContent._screen === "welcome"
                    Layout.fillWidth: true
                    spacing:          ScreenTools.defaultFontPixelHeight * 0.5

                    QGCLabel { text: qsTr("HelloGeo Flight Account"); font.bold: true; color: qgcPal.text }
                    QGCButton { Layout.fillWidth: true; text: qsTr("Log In");         onClicked: authContent._screen = "login" }
                    QGCButton { Layout.fillWidth: true; text: qsTr("Create Account"); onClicked: authContent._screen = "email" }
                }

                // ---- Login ----
                ColumnLayout {
                    visible:          authContent._screen === "login"
                    Layout.fillWidth: true
                    spacing:          ScreenTools.defaultFontPixelHeight * 0.4

                    QGCLabel { text: qsTr("Email"); font.pointSize: ScreenTools.smallFontPointSize; color: qgcPal.text }
                    QGCTextField { id: liEmail; Layout.fillWidth: true; placeholderText: qsTr("your@email.com"); inputMethodHints: Qt.ImhEmailCharactersOnly }
                    QGCLabel { text: qsTr("Password"); font.pointSize: ScreenTools.smallFontPointSize; color: qgcPal.text }
                    QGCTextField { id: liPass; Layout.fillWidth: true; placeholderText: qsTr("Password"); echoMode: liShow.checked ? TextInput.Normal : TextInput.Password }
                    RowLayout {
                        QGCCheckBoxSlider { id: liShow }
                        QGCLabel { text: qsTr("Show password"); color: qgcPal.text }
                    }
                    QGCLabel { visible: QGroundControl.helloGeoFlight.errorMessage.length > 0; text: QGroundControl.helloGeoFlight.errorMessage; color: qgcPal.colorRed; wrapMode: Text.WordWrap; Layout.fillWidth: true }
                    QGCButton {
                        Layout.fillWidth: true
                        text:    QGroundControl.helloGeoFlight.isBusy ? qsTr("Logging In...") : qsTr("Log In")
                        enabled: liEmail.text.length > 0 && liPass.text.length > 0 && !QGroundControl.helloGeoFlight.isBusy
                        onClicked: { authContent._pendingEmail = liEmail.text.trim(); QGroundControl.helloGeoFlight.login(authContent._pendingEmail, liPass.text) }
                    }
                    QGCButton { Layout.fillWidth: true; text: qsTr("← Back"); onClicked: authContent._screen = "welcome" }
                    BusyIndicator { Layout.alignment: Qt.AlignHCenter; running: QGroundControl.helloGeoFlight.isBusy; visible: running }
                }

                // ---- SignUp Step 1: Email ----
                ColumnLayout {
                    visible:          authContent._screen === "email"
                    Layout.fillWidth: true
                    spacing:          ScreenTools.defaultFontPixelHeight * 0.4

                    QGCLabel { text: qsTr("We'll send a verification code to your email."); wrapMode: Text.WordWrap; color: qgcPal.text; Layout.fillWidth: true }
                    QGCLabel { text: qsTr("Email"); font.pointSize: ScreenTools.smallFontPointSize; color: qgcPal.text }
                    QGCTextField { id: suEmail; Layout.fillWidth: true; placeholderText: qsTr("your@email.com"); inputMethodHints: Qt.ImhEmailCharactersOnly }
                    QGCLabel { visible: QGroundControl.helloGeoFlight.errorMessage.length > 0; text: QGroundControl.helloGeoFlight.errorMessage; color: qgcPal.colorRed; wrapMode: Text.WordWrap; Layout.fillWidth: true }
                    QGCButton {
                        Layout.fillWidth: true
                        text:    QGroundControl.helloGeoFlight.isBusy ? qsTr("Sending...") : qsTr("Send Verification Code")
                        enabled: suEmail.text.length > 0 && !QGroundControl.helloGeoFlight.isBusy
                        onClicked: { authContent._pendingEmail = suEmail.text.trim(); QGroundControl.helloGeoFlight.sendOtp(authContent._pendingEmail) }
                    }
                    QGCButton { Layout.fillWidth: true; text: qsTr("← Back"); onClicked: authContent._screen = "welcome" }
                    BusyIndicator { Layout.alignment: Qt.AlignHCenter; running: QGroundControl.helloGeoFlight.isBusy; visible: running }
                }

                // ---- SignUp Step 2: OTP ----
                ColumnLayout {
                    visible:          authContent._screen === "otp"
                    Layout.fillWidth: true
                    spacing:          ScreenTools.defaultFontPixelHeight * 0.4

                    QGCLabel { text: qsTr("Enter the 6-digit code sent to %1").arg(authContent._pendingEmail); wrapMode: Text.WordWrap; color: qgcPal.text; Layout.fillWidth: true }
                    QGCTextField { id: otpField; Layout.fillWidth: true; placeholderText: qsTr("123456"); inputMethodHints: Qt.ImhDigitsOnly; maximumLength: 6 }
                    QGCLabel { visible: QGroundControl.helloGeoFlight.errorMessage.length > 0; text: QGroundControl.helloGeoFlight.errorMessage; color: qgcPal.colorRed; wrapMode: Text.WordWrap; Layout.fillWidth: true }
                    QGCButton {
                        Layout.fillWidth: true
                        text:    QGroundControl.helloGeoFlight.isBusy ? qsTr("Verifying...") : qsTr("Verify Code")
                        enabled: otpField.text.length === 6 && !QGroundControl.helloGeoFlight.isBusy
                        onClicked: QGroundControl.helloGeoFlight.verifyOtp(authContent._pendingEmail, otpField.text)
                    }
                    QGCButton { Layout.fillWidth: true; text: qsTr("Resend Code"); onClicked: QGroundControl.helloGeoFlight.sendOtp(authContent._pendingEmail) }
                    BusyIndicator { Layout.alignment: Qt.AlignHCenter; running: QGroundControl.helloGeoFlight.isBusy; visible: running }
                }

                // ---- SignUp Step 3: Details ----
                ColumnLayout {
                    visible:          authContent._screen === "details"
                    Layout.fillWidth: true
                    spacing:          ScreenTools.defaultFontPixelHeight * 0.4

                    QGCLabel { text: qsTr("First Name"); font.pointSize: ScreenTools.smallFontPointSize; color: qgcPal.text }
                    QGCTextField { id: dtFirst; Layout.fillWidth: true; placeholderText: qsTr("First name") }
                    QGCLabel { text: qsTr("Last Name"); font.pointSize: ScreenTools.smallFontPointSize; color: qgcPal.text }
                    QGCTextField { id: dtLast; Layout.fillWidth: true; placeholderText: qsTr("Last name") }
                    QGCLabel { text: qsTr("Country"); font.pointSize: ScreenTools.smallFontPointSize; color: qgcPal.text }
                    QGCTextField { id: dtCountry; Layout.fillWidth: true; text: "India"; placeholderText: qsTr("Country") }
                    QGCLabel { text: qsTr("Password"); font.pointSize: ScreenTools.smallFontPointSize; color: qgcPal.text }
                    QGCTextField { id: dtPass; Layout.fillWidth: true; placeholderText: qsTr("Min 8 characters"); echoMode: dtShow.checked ? TextInput.Normal : TextInput.Password }
                    RowLayout {
                        QGCCheckBoxSlider { id: dtShow }
                        QGCLabel { text: qsTr("Show password"); color: qgcPal.text }
                    }
                    QGCLabel { visible: QGroundControl.helloGeoFlight.errorMessage.length > 0; text: QGroundControl.helloGeoFlight.errorMessage; color: qgcPal.colorRed; wrapMode: Text.WordWrap; Layout.fillWidth: true }
                    QGCButton {
                        Layout.fillWidth: true
                        text:    QGroundControl.helloGeoFlight.isBusy ? qsTr("Creating...") : qsTr("Create Account")
                        enabled: dtFirst.text.length > 0 && dtLast.text.length > 0 && dtPass.text.length >= 8 && !QGroundControl.helloGeoFlight.isBusy
                        onClicked: QGroundControl.helloGeoFlight.registerUser(authContent._pendingEmail, dtPass.text, dtFirst.text.trim(), dtLast.text.trim(), dtCountry.text.trim())
                    }
                    BusyIndicator { Layout.alignment: Qt.AlignHCenter; running: QGroundControl.helloGeoFlight.isBusy; visible: running }
                }

                // ---- Activate ----
                ColumnLayout {
                    visible:          authContent._screen === "activate"
                    Layout.fillWidth: true
                    spacing:          ScreenTools.defaultFontPixelHeight * 0.4

                    QGCLabel { text: qsTr("Account created! Check your email for the license key."); wrapMode: Text.WordWrap; color: qgcPal.text; Layout.fillWidth: true }
                    QGCLabel { text: qsTr("License Key"); font.pointSize: ScreenTools.smallFontPointSize; color: qgcPal.text }
                    QGCTextField { id: actKey; Layout.fillWidth: true; placeholderText: qsTr("HGEO-XXXX-XXXX-XXXX") }
                    QGCLabel { visible: QGroundControl.helloGeoFlight.errorMessage.length > 0; text: QGroundControl.helloGeoFlight.errorMessage; color: qgcPal.colorRed; wrapMode: Text.WordWrap; Layout.fillWidth: true }
                    QGCButton {
                        Layout.fillWidth: true
                        text:    QGroundControl.helloGeoFlight.isBusy ? qsTr("Activating...") : qsTr("Activate Account")
                        enabled: actKey.text.length > 0 && !QGroundControl.helloGeoFlight.isBusy
                        onClicked: QGroundControl.helloGeoFlight.activateLicense(authContent._pendingEmail, actKey.text.trim())
                    }
                    BusyIndicator { Layout.alignment: Qt.AlignHCenter; running: QGroundControl.helloGeoFlight.isBusy; visible: running }
                }
            }
        }
    }

    // ------------------------------------------------------------------
    // Suite Login Drawer
    // ------------------------------------------------------------------
    Component {
        id: suiteLoginPage

        ToolIndicatorPage {
            showExpand: false

            contentComponent: ColumnLayout {
                spacing: ScreenTools.defaultFontPixelHeight * 0.6
                width:   ScreenTools.defaultFontPixelWidth * 35

                Connections {
                    target: QGroundControl.helloGeoSuite
                    function onLoginSucceeded() { control._closeDrawer() }
                }

                // Logged in
                ColumnLayout {
                    visible:          QGroundControl.helloGeoSuite.isLoggedIn
                    Layout.fillWidth: true
                    spacing:          ScreenTools.defaultFontPixelHeight * 0.5

                    QGCLabel { text: qsTr("Connected as"); color: qgcPal.text }
                    QGCLabel { text: QGroundControl.helloGeoSuite.userName; font.bold: true; font.pointSize: ScreenTools.mediumFontPointSize; color: qgcPal.text }
                    QGCButton {
                        Layout.fillWidth: true; text: qsTr("Disconnect")
                        onClicked: { QGroundControl.helloGeoSuite.logout(); control._closeDrawer() }
                    }
                }

                // Login form
                ColumnLayout {
                    visible:          !QGroundControl.helloGeoSuite.isLoggedIn
                    Layout.fillWidth: true
                    spacing:          ScreenTools.defaultFontPixelHeight * 0.4

                    QGCLabel { text: qsTr("Connect with Suite"); font.bold: true; color: qgcPal.text }
                    QGCLabel { text: qsTr("Email"); font.pointSize: ScreenTools.smallFontPointSize; color: qgcPal.text }
                    QGCTextField { id: sEmail; Layout.fillWidth: true; placeholderText: qsTr("your@email.com"); inputMethodHints: Qt.ImhEmailCharactersOnly }
                    QGCLabel { text: qsTr("Password"); font.pointSize: ScreenTools.smallFontPointSize; color: qgcPal.text }
                    QGCTextField { id: sPass; Layout.fillWidth: true; placeholderText: qsTr("Password"); echoMode: sShow.checked ? TextInput.Normal : TextInput.Password }
                    RowLayout {
                        QGCCheckBoxSlider { id: sShow }
                        QGCLabel { text: qsTr("Show password"); color: qgcPal.text }
                    }
                    QGCLabel { visible: QGroundControl.helloGeoSuite.errorMessage.length > 0; text: QGroundControl.helloGeoSuite.errorMessage; color: qgcPal.colorRed; wrapMode: Text.WordWrap; Layout.fillWidth: true }
                    QGCButton {
                        Layout.fillWidth: true
                        text:    QGroundControl.helloGeoSuite.isBusy ? qsTr("Logging In...") : qsTr("Log In")
                        enabled: sEmail.text.length > 0 && sPass.text.length > 0 && !QGroundControl.helloGeoSuite.isBusy
                        onClicked: QGroundControl.helloGeoSuite.login(sEmail.text.trim(), sPass.text)
                    }
                    BusyIndicator { Layout.alignment: Qt.AlignHCenter; running: QGroundControl.helloGeoSuite.isBusy; visible: running }
                }
            }
        }
    }
}

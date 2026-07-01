/****************************************************************************
 * Connect with Suite - Simple login popup only (apiv2.hellogeo.world)
 * No signup here. Visible only after HelloGeo Flight login.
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
    width:              ScreenTools.defaultFontPixelWidth * 38
    padding:            0
    closePolicy:        Popup.CloseOnEscape | Popup.CloseOnPressOutside

    property real _m: ScreenTools.defaultFontPixelHeight

    QGCPalette { id: qgcPal; colorGroupEnabled: true }

    background: Rectangle {
        color: qgcPal.window; border.color: qgcPal.text; border.width: 1
        radius: ScreenTools.defaultFontPixelWidth / 2
    }

    onOpened: { emailField.text = ""; passwordField.text = "" }
    Connections { target: QGroundControl.helloGeoSuite; function onLoginSucceeded() { _root.close() } }

    contentItem: Item {
        implicitWidth:  _root.width
        implicitHeight: _col.implicitHeight + _m * 2

        ColumnLayout {
            id: _col; x: _m; y: _m
            width: parent.width - _m * 2
            spacing: ScreenTools.defaultFontPixelHeight * 0.6

            // Header
            RowLayout {
                Layout.fillWidth: true
                QGCLabel {
                    Layout.fillWidth: true; font.bold: true; color: qgcPal.text
                    font.pointSize: ScreenTools.mediumFontPointSize
                    text: QGroundControl.helloGeoSuite.isLoggedIn ? qsTr("HelloGeo Suite") : qsTr("Connect with Suite")
                }
                QGCColoredImage {
                    width: ScreenTools.defaultFontPixelHeight; height: width
                    sourceSize.height: height; source: "/qmlimages/XDelete.svg"
                    color: qgcPal.text; fillMode: Image.PreserveAspectFit
                    QGCMouseArea { anchors.fill: parent; onClicked: _root.close() }
                }
            }

            Rectangle { Layout.fillWidth: true; height: 1; color: qgcPal.windowShade }

            // Error
            QGCLabel {
                visible: QGroundControl.helloGeoSuite.errorMessage.length > 0 && !QGroundControl.helloGeoSuite.isLoggedIn
                text: QGroundControl.helloGeoSuite.errorMessage
                color: qgcPal.colorRed; wrapMode: Text.WordWrap; Layout.fillWidth: true
            }

            // Logged in
            ColumnLayout {
                visible: QGroundControl.helloGeoSuite.isLoggedIn; Layout.fillWidth: true
                spacing: ScreenTools.defaultFontPixelHeight * 0.5
                QGCLabel { text: qsTr("Connected as"); color: qgcPal.text }
                QGCLabel { text: QGroundControl.helloGeoSuite.userName; font.bold: true; font.pointSize: ScreenTools.mediumFontPointSize; color: qgcPal.text }
                Rectangle { Layout.fillWidth: true; height: 1; color: qgcPal.windowShade }
                QGCButton { Layout.fillWidth: true; text: qsTr("Disconnect"); onClicked: { QGroundControl.helloGeoSuite.logout(); _root.close() } }
            }

            // Login form
            ColumnLayout {
                visible: !QGroundControl.helloGeoSuite.isLoggedIn; Layout.fillWidth: true
                spacing: ScreenTools.defaultFontPixelHeight * 0.5
                QGCLabel { text: qsTr("Sign in to HelloGeo Suite"); color: qgcPal.text }
                QGCLabel { text: qsTr("Email"); font.pointSize: ScreenTools.smallFontPointSize; color: qgcPal.text }
                QGCTextField { id: emailField; Layout.fillWidth: true; placeholderText: qsTr("your@email.com"); inputMethodHints: Qt.ImhEmailCharactersOnly }
                QGCLabel { text: qsTr("Password"); font.pointSize: ScreenTools.smallFontPointSize; color: qgcPal.text }
                QGCTextField { id: passwordField; Layout.fillWidth: true; placeholderText: qsTr("Password"); echoMode: showPass.checked ? TextInput.Normal : TextInput.Password }
                RowLayout { spacing: ScreenTools.defaultFontPixelWidth/2
                    QGCCheckBoxSlider { id: showPass }
                    QGCLabel { text: qsTr("Show password"); color: qgcPal.text }
                }
                QGCButton {
                    Layout.fillWidth: true
                    text: QGroundControl.helloGeoSuite.isBusy ? qsTr("Logging In...") : qsTr("Log In")
                    enabled: emailField.text.length>0 && passwordField.text.length>0 && !QGroundControl.helloGeoSuite.isBusy
                    onClicked: QGroundControl.helloGeoSuite.login(emailField.text.trim(), passwordField.text)
                }
                BusyIndicator { Layout.alignment: Qt.AlignHCenter; running: QGroundControl.helloGeoSuite.isBusy; visible: running }
            }

            Item { height: _m / 2 }
        }
    }
}

/****************************************************************************
 * Shows "Connect with Suite" ONLY when user IS logged in to HelloGeo Flight.
 ****************************************************************************/
import QtQuick
import QtQuick.Layouts
import QGroundControl
import QGroundControl.Controls
import QGroundControl.ScreenTools
import QGroundControl.Palette

Item {
    id:             _root
    width:          _row.width
    anchors.top:    parent.top
    anchors.bottom: parent.bottom

    // Only visible after Flight login
    property bool showIndicator: QGroundControl.helloGeoFlight.isLoggedIn

    QGCPalette { id: qgcPal }
    HelloGeoSuiteLoginDialog { id: suiteDialog }

    RowLayout {
        id:             _row
        anchors.top:    parent.top
        anchors.bottom: parent.bottom
        spacing:        ScreenTools.defaultFontPixelWidth / 2

        QGCColoredImage {
            width:              height
            height:             ScreenTools.defaultFontPixelHeight * 1.5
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

    QGCMouseArea {
        anchors.fill: _row
        onClicked:    suiteDialog.open()
    }
}

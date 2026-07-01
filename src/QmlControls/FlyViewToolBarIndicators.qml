import QtQuick
import QGroundControl
import QGroundControl.ScreenTools
import QGroundControl.Toolbar

Row {
    id:                 indicatorRow
    anchors.top:        parent.top
    anchors.bottom:     parent.bottom
    anchors.margins:    _toolIndicatorMargins
    spacing:            ScreenTools.defaultFontPixelWidth * 1.75

    property var  _activeVehicle:           QGroundControl.multiVehicleManager.activeVehicle
    property real _toolIndicatorMargins:    ScreenTools.defaultFontPixelHeight * 0.66

    Repeater {
        id:     appRepeater
        model:  QGroundControl.corePlugin.toolBarIndicators
        Loader {
            anchors.top:    parent.top
            anchors.bottom: parent.bottom
            source:         modelData
            visible:        item ? item.showIndicator : false
            onLoaded: {
                // Inject mainWindow reference — needed for showIndicatorDrawer()
                if (item && typeof item.mainWindow !== "undefined") {
                    item.mainWindow = mainWindow
                }
            }
        }
    }

    Repeater {
        id:     toolIndicatorsRepeater
        model:  _activeVehicle ? _activeVehicle.toolIndicators : []
        Loader {
            anchors.top:    parent.top
            anchors.bottom: parent.bottom
            source:         modelData
            visible:        item ? item.showIndicator : false
        }
    }

    Repeater {
        model: _activeVehicle ? _activeVehicle.modeIndicators : []
        Loader {
            anchors.top:    parent.top
            anchors.bottom: parent.bottom
            source:         modelData
            visible:        item ? item.showIndicator : false
        }
    }
}

/****************************************************************************
 *
 * (c) 2009-2020 QGROUNDCONTROL PROJECT <http://www.qgroundcontrol.org>
 *
 * QGroundControl is licensed according to the terms in the file
 * COPYING.md in the root of the source code directory.
 *
 ****************************************************************************/

import QtQuick

import QGroundControl
import QGroundControl.Controls

PreFlightCheckButton {
    name:                   qsTr("Sound output")
    manualText:             qsTr("%1 audio output enabled. System audio output enabled, too?").arg(QGroundControl.appName)
    telemetryTextFailure:   qsTr("%1 audio output is disabled. Please enable it under application settings->general to hear audio warnings!").arg(QGroundControl.appName)
    telemetryFailure:       QGroundControl.settingsManager.appSettings.audioMuted.rawValue
}

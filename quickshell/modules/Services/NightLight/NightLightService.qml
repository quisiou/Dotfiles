/* quickshell/modules/Services/NightLight/NightLightService.qml */


pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

// Night light = a running hyprsunset. Stopping the process restores the screen.
Singleton {
    id: root

    property int temperature: 4000                  // Kelvin
    readonly property bool enabled: proc.running

    function setEnabled(on: bool): void {
        proc.running = on
    }

    Process {
        id: proc
        command: ["hyprsunset", "-t", String(root.temperature)]
    }
}

/* quickshell/shell/core/services/NightLightService.qml */


pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick
import qs.core.compositor
import qs.core.config

// Night light (change temperature). Stopping the process restores the screen.
Singleton {
    id: root

    property int temperature: Config.nightLight.temperature
    readonly property bool enabled: proc.running

    function setEnabled(on: bool): void {
        proc.running = on && proc.command.length > 0
    }

    Process {
        id: proc
        command: Compositor.nightLightCommand(root.temperature)
    }
}

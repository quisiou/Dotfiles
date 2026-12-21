/* quickshell/shell/singletons/services/AirplaneService.qml */


pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

// Airplane mode = every radio blocked by rfkill
Singleton {
    id: root

    property bool enabled: false

    function refresh() {
        query.running = true
    }

    function setEnabled(on: bool): void {
        root.enabled = on                 // optimistic, the rfkill event confirms it
        toggle.command = ["rfkill", on ? "block" : "unblock", "all"]
        toggle.running = true
    }

    Component.onCompleted: refresh()

    Process { id: toggle }

    Process {
        id: query
        command: ["rfkill", "-J"]

        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const list = JSON.parse(text).rfkilldevices ?? []
                    root.enabled = list.length > 0
                        && list.every(d => d.soft === "blocked" || d.hard === "blocked")
                } catch (e) {
                    console.warn("AirplaneService: could not parse rfkill output")
                }
            }
        }
    }

    // `rfkill event` prints a line every time something changes
    Process {
        running: true
        command: ["setpriv", "--pdeathsig", "TERM", "rfkill", "event"]
        stdout: SplitParser { onRead: root.refresh() }
    }
}

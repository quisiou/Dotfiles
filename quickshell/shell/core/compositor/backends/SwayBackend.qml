/* quickshell/shell/core/compositor/backends/SwayBackend.qml */


import QtQuick
import Quickshell
import Quickshell.I3
import Quickshell.Io

Backend {
    id: root

    function _rebuild() {
        const all = I3.workspaces.values
        root.workspaces = Array.from({ length: 10 }, (_, i) => {
            const ws = all.find(w => w.number === i + 1)
            return { id: i + 1, active: ws?.focused ?? false, exists: ws !== undefined }
        })
    }

    function activateWorkspace(id: int): void {
        I3.dispatch("workspace number " + id)
    }
    function refreshInfo(): void {
        outputsProc.running = true
        versionProc.running = true
    }
    function nightLightCommand(temperature: int): var {
        return ["gammastep", "-m", "wayland", "-O", String(temperature)]
    }
    function screenshotRegion(): void {
        Quickshell.execDetached(["sh", "-c",
            'r=$(slurp) || exit; f="${XDG_PICTURES_DIR:-$HOME}/$(date +%F-%H%M%S)_screenshot.png"; ' +
            'grim -g "$r" "$f" && wl-copy --type image/png < "$f" && notify-send -i "$f" "Screenshot saved" "$f"'])
    }

    Process {
        id: outputsProc
        command: ["swaymsg", "-r", "-t", "get_outputs"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const o = JSON.parse(text).find(o => o.active)
                    root.monitor = {
                        width: o.current_mode.width, height: o.current_mode.height,
                        refreshRate: o.current_mode.refresh / 1000,   // mHz
                        scale: o.scale, model: o.model,
                        vrr: o.adaptive_sync_status === "enabled",
                        bitDepth: null                                // not reported
                    }
                } catch (e) { console.warn("SwayBackend: bad outputs reply:", e) }
            }
        }
    }

    Process {
        id: versionProc
        command: ["swaymsg", "-r", "-t", "get_version"]
        stdout: StdioCollector {
            onStreamFinished: {
                try { root.version = JSON.parse(text).human_readable }
                catch (e) { console.warn("SwayBackend: bad version reply:", e) }
            }
        }
    }

    Connections {
        target: I3.workspaces
        function onValuesChanged() { Qt.callLater(root._rebuild) }
    }

    Connections {
        target: I3
        function onFocusedWorkspaceChanged() { Qt.callLater(root._rebuild) }
        function onRawEvent(event) {
            if (event.type !== "workspace") return
            Qt.callLater(root._rebuild)
            if (JSON.parse(event.data).change === "focus") root.workspaceSwitched()
        }
    }

    Component.onCompleted: _rebuild()
}

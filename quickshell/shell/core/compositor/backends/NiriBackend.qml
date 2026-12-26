/* quickshell/shell/core/compositor/backends/NiriBackend.qml */


import QtQuick
import Quickshell
import Quickshell.Io

Backend {
    id: root

    property var _all: []        // every workspace, as Niri reports it

    // Niri has its own list per monitor: show the focused monitor's
    function _rebuild() {
        const output = _all.find(w => w.is_focused)?.output
        root.workspaces = _all.filter(w => w.output === output)
            .sort((a, b) => a.idx - b.idx)
            .map(w => ({ id: w.idx, active: w.is_focused, exists: w.active_window_id !== null }))
    }

    function _handle(line) {
        const event = JSON.parse(line)

        if (event.WorkspacesChanged) {
            _all = event.WorkspacesChanged.workspaces
        } else if (event.WorkspaceActivated) {
            const { id, focused } = event.WorkspaceActivated
            const output = _all.find(w => w.id === id)?.output
            for (const w of _all) {
                if (w.output === output) w.is_active = w.id === id
                if (focused) w.is_focused = w.id === id
            }
        } else if (event.WorkspaceActiveWindowChanged) {
            const change = event.WorkspaceActiveWindowChanged
            const ws = _all.find(w => w.id === change.workspace_id)
            if (ws) ws.active_window_id = change.active_window_id
        } else return

        _rebuild()
        if (event.WorkspaceActivated?.focused) root.workspaceSwitched()
    }

    function activateWorkspace(id: int): void {
        Quickshell.execDetached(["niri", "msg", "action", "focus-workspace", String(id)])
    }
    function refreshInfo(): void {
        outputProc.running = true
        versionProc.running = true
    }
    function nightLightCommand(temperature: int): var {
        return ["gammastep", "-m", "wayland", "-O", String(temperature)]
    }
    function screenshotRegion(): void {     // built in, and notifies by itself
        Quickshell.execDetached(["niri", "msg", "action", "screenshot"])
    }
    function setScreenPower(on: bool): void {
        Quickshell.execDetached(["niri", "msg", "action", on ? "power-on-monitors" : "power-off-monitors"])
    }

    Process {
        id: outputProc
        command: ["niri", "msg", "--json", "focused-output"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const o = JSON.parse(text)
                    const mode = o.modes[o.current_mode]
                    root.monitor = {
                        width: mode.width, height: mode.height,
                        refreshRate: mode.refresh_rate / 1000,   // mHz
                        scale: o.logical.scale, model: o.model,
                        vrr: o.vrr_enabled, bitDepth: null
                    }
                } catch (e) { console.warn("NiriBackend: bad output reply:", e) }
            }
        }
    }

    Process {
        id: versionProc
        command: ["niri", "msg", "--json", "version"]
        stdout: StdioCollector {
            onStreamFinished: {
                try { root.version = JSON.parse(text).compositor }
                catch (e) { console.warn("NiriBackend: bad version reply:", e) }
            }
        }
    }

    Process {    // sends the full workspace list first, then changes
        command: ["setpriv", "--pdeathsig", "TERM", "niri", "msg", "--json", "event-stream"]
        running: true
        stdout: SplitParser { onRead: line => root._handle(line) }
    }
}

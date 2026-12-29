/* quickshell/shell/core/compositor/backends/HyprlandBackend.qml */


import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland

Backend {
    id: root
    panelAboveLock:     true
    blursBehindLock:    true

    readonly property var _modBits: ({
        "super":    64,
        "ctrl":     4,
        "alt":      8,
        "shift":    1
    })
    readonly property var _keyAliases: ({
        "mouse:272":    "mouse_left",
        "mouse:273":    "mouse_right",
        "mouse:274":    "mouse_middle",
        "mouse_up":     "scroll_up",
        "mouse_down":   "scroll_down"
    })

    function _findWs(id) {
        return Hyprland.workspaces.values.find(w => w.id === id) ?? null
    }

    function _rebuild() {
        root.workspaces = Array.from({ length: 10 }, (_, i) => {
            const ws = root._findWs(i + 1)
            return { id: i + 1, active: ws?.focused ?? false, exists: ws !== null }
        })
    }

    function _chord(b) {
        return {
            mods: Object.keys(_modBits).filter(m => b.modmask & _modBits[m]),
            key: _keyAliases[b.key.toLowerCase()] ?? b.key
        }
    }

    function _parseBinds(text) {
        let raw
        try { raw = JSON.parse(text) }
        catch (e) { console.warn("HyprlandBackend: invalid binds JSON:", e); return }

        const entry = {}     // submap name -> chord that enters it
        for (const b of raw) {
            const m = /^\[[^@\]]+?@(\w+)\]/.exec(b.description ?? "")
            if (m && b.submap === "") entry[m[1]] = _chord(b)
        }

        const list = []
        for (const b of raw) {
            const inSubmap = b.submap !== ""
            if (inSubmap && b.dispatcher.includes("submap")) continue

            const chords = [_chord(b)]
            if (inSubmap && b.submap_universal !== "true")
                chords.unshift(entry[b.submap] ?? { mods: [], key: "(" + b.submap + ")" })

            list.push({ chords: chords, description: b.description ?? "" })
        }
        root.binds = list
    }

    function activateWorkspace(id: int): void {
        const ws = _findWs(id)
        if (ws) ws.activate()
        else Hyprland.dispatch("hl.dsp.focus({ workspace = " + id + " })")
    }

    function refreshInfo(): void {
        monitorProc.running = true
        versionProc.running = true
    }

    function nightLightCommand(temperature: int): var {
        return ["hyprsunset", "-t", String(temperature)]
    }

    function screenshotRegion(): void {
        Quickshell.execDetached(["hyprshot", "-m", "region"])
    }
    function refreshPointer(): void {
        Quickshell.execDetached(["sh", "-c",
            'p=$(hyprctl cursorpos); x=${p%,*}; y=${p#*, }; ' +
            'for n in $((x+1)) $x; do hyprctl dispatch "hl.dsp.cursor.move({ x = $n, y = $y })"; done'])
    }

    Process {
        id: bindsProc
        command: ["hyprctl", "binds", "-j"]
        running: true
        stdout: StdioCollector { onStreamFinished: root._parseBinds(text) }
    }

    Process {
        id: monitorProc
        command: ["hyprctl", "monitors", "-j"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const m = JSON.parse(text)[0]
                    root.monitor = {
                        width: m.width, height: m.height,
                        refreshRate: m.refreshRate, scale: m.scale,
                        model: m.model ?? "", vrr: !!m.vrr,
                        bitDepth: (m.currentFormat ?? "").includes("2101010") ? 10 : 8
                    }
                } catch (e) { console.warn("HyprlandBackend: invalid monitors JSON:", e) }
            }
        }
    }

    Process {
        id: versionProc
        command: ["hyprctl", "version", "-j"]
        stdout: StdioCollector {
            onStreamFinished: {
                try { root.version = JSON.parse(text).version ?? "" }
                catch (e) { console.warn("HyprlandBackend: invalid version JSON:", e) }
            }
        }
    }

    Timer {
        id: bindsDebounce
        interval: 250
        onTriggered: bindsProc.running = true
    }

    Connections {
        target: Hyprland.workspaces
        function onValuesChanged() { root._rebuild() }
    }

    Connections {
        target: Hyprland
        function onFocusedWorkspaceChanged() { root._rebuild() }
        function onRawEvent(event) {
            if (event.name === "workspacev2")       root.workspaceSwitched()
            if (event.name === "configreloaded")    bindsDebounce.restart()
        }
    }

    Component.onCompleted: _rebuild()
}

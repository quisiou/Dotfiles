/* quickshell/modules/Services/Volume/VolumeService.qml */


pragma Singleton

import Quickshell
import Quickshell.Services.Pipewire
import QtQuick

Singleton {
    id: root

    readonly property var sink: Pipewire.defaultAudioSink
    readonly property real volume: sink?.audio?.volume ?? 0
    readonly property bool muted:  sink?.audio?.muted  ?? false

    property bool _settled: false

    signal osdRequested()

    PwObjectTracker { objects: root.sink ? [root.sink] : [] }

    // Re-arm the guard whenever the sink itself changes (startup, device
    // swap) — Pipewire.ready only means "initial sync is done", the sink's
    // own node can still renegotiate volume/mute shortly after that.
    onSinkChanged: {
        root._settled = false
        settleTimer.restart()
    }

    Connections {
        target: Pipewire
        function onReadyChanged() {
            if (Pipewire.ready) {
                root._settled = false
                settleTimer.restart()
            }
        }
    }

    Timer {
        id: settleTimer
        interval: 250
        onTriggered: root._settled = true
    }

    Connections {
        target: root.sink?.audio ?? null

        function onVolumeChanged() {
            if (!Pipewire.ready || !root._settled) return
            root.osdRequested()
        }

        function onMutedChanged() {
            if (!Pipewire.ready || !root._settled) return
            root.osdRequested()
        }
    }

    function setVolume(v: real): void {
        if (sink?.audio) sink.audio.volume = v
    }

    function toggleMute(): void {
        if (sink?.audio) sink.audio.muted = !sink.audio.muted
    }

    // ── Output devices ───────────────────────────────
    // The UI sets `listing` while the device list is visible. Only then are the
    // sinks bound, which is what makes their properties (bus, form factor) valid.
    property bool listing: false

    // Hardware sinks (not application streams), alphabetical
    readonly property var outputs: Pipewire.nodes.values
        .filter(n => n.audio && n.isSink && !n.isStream)
        .sort((a, b) => labelOf(a).toLowerCase().localeCompare(labelOf(b).toLowerCase()))

    PwObjectTracker { objects: root.listing ? root.outputs : [] }

    function labelOf(node): string {
        return node?.description || node?.nickname || node?.name || ""
    }

    function isDefault(node): bool {
        return !!node && !!sink && node.id === sink.id
    }

    // A hint to Pipewire: it may refuse if it can't use the node
    function setDefault(node): void {
        if (node) Pipewire.preferredDefaultAudioSink = node
    }

    // "bluetooth", "hdmi", "usb", "headphones" or "speaker"
    function kindOf(node): string {
        const ready = node?.ready                        // re-evaluate once the node is bound
        const name = (node?.name ?? "").toLowerCase()
        const desc = (node?.description ?? "").toLowerCase()

        if (name.startsWith("bluez")) return "bluetooth"
        if (name.includes("hdmi") || desc.includes("hdmi") || desc.includes("displayport"))
            return "hdmi"

        const p = ready ? node.properties : null
        if (p?.["device.bus"] === "usb") return "usb"
        const form = p?.["device.form-factor"] ?? ""
        if (form === "headphone" || form === "headset") return "headphones"
        return "speaker"
    }

    function subtitleOf(node): string {
        switch (kindOf(node)) {
        case "bluetooth":  return "Bluetooth"
        case "hdmi":       return "HDMI"
        case "usb":        return "USB"
        case "headphones": return "Headphones"
        default:           return "Built-in"
        }
    }
}

/* quickshell/shell/singletons/services/VolumeService.qml */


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

    // ── Audio devices ────────────────────────────────
    // The UI sets `listing` while the device list is visible. Only then are the
    // nodes bound, which is what makes their properties (bus, form factor) valid.
    property bool listing: false

    readonly property var source: Pipewire.defaultAudioSource

    // Default microphone. Bound always (cheap), so its mute state is valid outside the list.
    PwObjectTracker { objects: root.source ? [root.source] : [] }
    readonly property bool sourceMuted: source?.audio?.muted ?? false

    function toggleSourceMute(): void {
        if (source?.audio) source.audio.muted = !source.audio.muted
    }

    function _byLabel(a, b): int {
        return labelOf(a).toLowerCase().localeCompare(labelOf(b).toLowerCase())
    }

    // Hardware nodes (not application streams), alphabetical
    readonly property var outputs: Pipewire.nodes.values
        .filter(n => n.audio && n.isSink && !n.isStream).sort(_byLabel)
    readonly property var inputs: Pipewire.nodes.values
        .filter(n => n.audio && !n.isSink && !n.isStream).sort(_byLabel)

    PwObjectTracker {
        objects: root.listing ? root.outputs.concat(root.inputs, root.apps) : []
    }

    function labelOf(node): string {
        return node?.description || node?.nickname || node?.name || ""
    }

    function isDefault(node): bool {
        return !!node && (node.id === sink?.id || node.id === source?.id)
    }

    // A hint to Pipewire: it may refuse if it can't use the node
    function setDefault(node): void {
        if (!node) return
        if (node.isSink) Pipewire.preferredDefaultAudioSink = node
        else Pipewire.preferredDefaultAudioSource = node
    }

    // "bluetooth", "hdmi", "usb", "webcam", "headphones", "speaker" or "mic"
    function kindOf(node): string {
        const ready = node?.ready                        // re-evaluate once the node is bound
        const name = (node?.name ?? "").toLowerCase()
        const desc = (node?.description ?? "").toLowerCase()
        const isOutput = node?.isSink ?? true

        if (name.startsWith("bluez")) return "bluetooth"
        if (isOutput && (name.includes("hdmi") || desc.includes("hdmi") || desc.includes("displayport")))
            return "hdmi"

        const p = ready ? node.properties : null
        const form = p?.["device.form-factor"] ?? ""
        if (form === "webcam") return "webcam"
        if (p?.["device.bus"] === "usb") return "usb"
        if (isOutput) return (form === "headphone" || form === "headset") ? "headphones" : "speaker"
        return "mic"
    }

    function subtitleOf(node): string {
        switch (kindOf(node)) {
        case "bluetooth":  return "Bluetooth"
        case "hdmi":       return "HDMI"
        case "usb":        return "USB"
        case "webcam":     return "Webcam"
        case "headphones": return "Headphones"
        default:           return "Built-in"
        }
    }

    // ── Apps (mixer) ─────────────────────────────────
    // Playback streams linked into the default output. Tracked only while `listing`.
    PwNodeLinkTracker {
        id: appLinks
        node: root.listing ? root.sink : null
    }

    function _byApp(a, b): int {
        return appLabelOf(a).toLowerCase().localeCompare(appLabelOf(b).toLowerCase())
    }

    readonly property var apps: {
        const seen = new Set()
        const list = []
        for (const g of appLinks.linkGroups) {
            const n = g.source
            if (!n || !n.audio || !n.isStream || seen.has(n.id)) continue
            seen.add(n.id)
            list.push(n)
        }
        return list.sort(_byApp)
    }

    function appLabelOf(node): string {
        const ready = node?.ready                        // properties are valid once bound
        const p = ready ? node.properties : null
        return p?.["application.name"] || node?.description || node?.nickname || node?.name || ""
    }

    // Empty string when no icon can be found
    function appIconOf(node): string {
        const ready = node?.ready
        const p = ready ? node.properties : null

        // Nix wraps binaries as ".name-wrapped"
        const binary = (p?.["application.process.binary"] ?? "")
            .replace(/^\./, "").replace(/-wrapped$/, "")

        const names = [
            p?.["application.icon-name"],
            p?.["application.icon_name"],
            binary,
            p?.["application.name"]?.toLowerCase()
        ].filter(n => !!n)

        // 1. The name itself is an icon
        for (const n of names) {
            const path = Quickshell.iconPath(n, true)
            if (path !== "") return path
        }

        // 2. The desktop entry for the app knows its icon
        for (const n of names) {
            const icon = DesktopEntries.heuristicLookup(n)?.icon
            if (!icon) continue
            const path = Quickshell.iconPath(icon, true)
            if (path !== "") return path
        }
        return ""
    }

    function nodeVolume(node): real { return node?.audio?.volume ?? 0 }
    function nodeMuted(node): bool  { return node?.audio?.muted ?? false }

    function setNodeVolume(node, v: real): void {
        if (node?.audio) node.audio.volume = v
    }

    function toggleNodeMute(node): void {
        if (node?.audio) node.audio.muted = !node.audio.muted
    }
}

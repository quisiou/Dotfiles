/* quickshell/shell/core/theme/Icons.qml */


pragma Singleton

import QtQuick
import Quickshell
import qs.core.config

Singleton {
    id: root

    // Nerd font used for every glyph
    readonly property string font: Config.iconFont

    // ── SVG ─────────────────────────────────────────────────────────
    // Usage: Image { source: Icons.svg("bluetooth-paired") }
    // The name is the file name (without ".svg") in icons/
    readonly property string _svgDir: Quickshell.shellDir + "/icons/"

    function svg(name: string): string {
        return _svgDir + name + ".svg"
    }

    // ── Nerd font glyphs ────────────────────────────────────────────
    // Usage: Text { text: Icons.glyph("play") }
    readonly property var _glyphs: ({
        // Media
        "play":              "\uf04b",
        "pause":             "\uf04c",
        "media-previous":    "\udb81\udcae",
        "media-next":        "\udb81\udcad",
        "album-placeholder": "\udb81\udf5b",    // nf-md-music_off

        // Control center tabs
        "tab-dashboard":     "\udb81\udd6e",
        "tab-media":         "\udb83\udcb8",    // nf-md-playlist_music
        "tab-performance":   "\udb81\udcc5",
        "tab-system":        "\ue690",

        // System info
        "linux":             "\uf17c",
        "window":            "\uf2d0",
        "terminal":          "\uf120",
        "cube":              "\uf1b2",
        "cpu":               "\uf2db",
        "memory":            "\uf538",
        "gauge":             "\uf0e4",
        "storage":           "\uf0a0",
        "desktop":           "\uf108",
        "battery":           "\uf240",

        // Misc
        "clock":             "\uf017",
        "user":              "\uf007",
        "lock":              "\uf023",
        "lock-idle":         "\udb80\udf41",    // nf-md-lock_outline, lock pill with no message
        "image":             "\udb80\udee9",
        "clear-all":         "\udb82\ude7a",    // nf-md-trash_can_outline
        "chevron-left":      "\u2039",
        "chevron-right":     "\u203A",
        "close":             "\u2715",
        "refresh":           "\udb81\udc50",

        // Network, devices and quick settings
        "wifi":                "\udb81\udda9",
        "wifi-off":            "\udb81\uddaa",
        "bluetooth":           "\udb80\udcaf",
        "bluetooth-off":       "\udb80\udcb2",
        "airplane":            "\udb80\udc1d",
        "focus":               "\udb80\udf77",
        "night":               "\udb81\udd94",
        "power":               "\udb81\udcc5",    // same glyph as tab-performance
        "brightness":          "\udb81\udda8",
        "volume":              "\udb81\udd7e",
        "volume-off":          "\udb81\udd81",
        "camera":              "\udb80\udd00",
        "session":             "\udb81\udc25",
        "power-saver":         "\udb80\udf2a",    // power-<key> = PowerProfileService.modes[].key
        "power-balanced":      "\udb81\uddd1",
        "power-performance":   "\udb80\ude41",

        // Device kinds
        "headphones":          "\udb80\udecb",
        "speaker":             "\udb81\udcc3",
        "keyboard":            "\udb80\udf0c",
        "mouse":               "\udb80\udf7d",
        "gamepad":             "\udb80\ude97",
        "phone":               "\udb80\udd1c",
        "computer":            "\udb80\udf22",
        "monitor":             "\udb80\udf79",
        "printer":             "\udb81\udc2a",
        "usb":                 "\udb81\udd53",
        "webcam":              "\udb81\udd67",
        "microphone":          "\udb80\udf6c",
        "microphone-off":      "\udb80\udf6d",    // nf-md-microphone_off
        "music-note":          "\udb80\udf87",

        // Material Design variants of UI symbols
        "chevron-right-md":    "\udb80\udd42",
        "chevron-up-md":       "\udb80\udd43",
        "chevron-down-md":     "\udb80\udd40",
        "check-md":            "\udb80\udd2c",
        "close-md":            "\udb80\udd56",
        "lock-md":             "\udb80\udf3e",
        "more":                "\udb80\uddd8",
        "eye":                 "\udb81\uded0",
        "eye-off":             "\udb81\uded1",
        "delete":              "\udb80\uddb4",
        "plus":                "\udb81\udc15",

        // Arrows and marks
        "arrow-up":          "\u2191",
        "arrow-down":        "\u2193",
        "arrow-right":       "\u2192",
        "check":             "\u2713",

        // Distro logos
        "distro-nixos":      "\uf313",
        "distro-arch":       "\uf303",
        "distro-cachyos":    "\uf385",
        "distro-debian":     "\uf306",
        "distro-ubuntu":     "\uf31b",
        "distro-fedora":     "\uf30a",
        "distro-gentoo":     "\uf30d",
        "distro-alpine":     "\uf300",
        "distro-manjaro":    "\uf312",

        // Empty states
        "notifications-empty": "\udb82\ude91",
        "clipboard-empty":     "\udb85\ude1b"
    })

    // BlueZ icon name -> glyph
    function bluetoothDevice(iconName): string {
        const n = iconName ?? ""
        if (n.startsWith("audio-headset") || n.startsWith("audio-headphones")) return glyph("headphones")
        if (n.startsWith("audio-"))   return glyph("speaker")
        if (n === "input-keyboard")   return glyph("keyboard")
        if (n === "input-mouse")      return glyph("mouse")
        if (n === "input-gaming")     return glyph("gamepad")
        if (n === "phone")            return glyph("phone")
        if (n === "computer")         return glyph("computer")
        if (n === "video-display")    return glyph("monitor")
        if (n === "printer")          return glyph("printer")
        return glyph("bluetooth")
    }

    // Audio device kind (from VolumeService.kindOf) -> glyph
    function audioKind(kind): string {
        switch (kind) {
        case "bluetooth":
        case "headphones": return glyph("headphones")
        case "hdmi":       return glyph("monitor")
        case "usb":        return glyph("usb")
        case "webcam":     return glyph("webcam")
        case "mic":        return glyph("microphone")
        case "mic-off":    return glyph("microphone-off")
        case "app":        return glyph("music-note")
        default:           return glyph("speaker")
        }
    }

    function glyph(name: string): string {
        const g = _glyphs[name]
        if (g === undefined) {
            console.warn("Icons.glyph: unknown icon '" + name + "'")
            return "?"
        }
        return g
    }

    // Distro logo for an os-release id, generic Tux if unknown
    function distro(distroId: string): string {
        return _glyphs["distro-" + distroId] ?? _glyphs["linux"]
    }
}

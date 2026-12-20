/* quickshell/modules/Theme/Icon/Icons.qml */


pragma Singleton

import QtQuick
import Quickshell

Singleton {
    id: root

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

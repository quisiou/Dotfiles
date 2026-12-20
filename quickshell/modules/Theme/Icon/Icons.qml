/* quickshell/modules/Theme/Icon/Icons.qml */


pragma Singleton

import QtQuick
import Quickshell

Singleton {
    id: root

    // ── SVG ─────────────────────────────────────────────────────────
    // Usage: Image { source: Icons.svg("bluetooth-paired") }
    // The name is the file name (without ".svg") in shell/assets/icons/
    readonly property string _svgDir: Quickshell.shellDir + "/assets/icons/"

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
        "album-placeholder": "\udb81\udf5b",

        // Control center tabs
        "tab-dashboard":     "\udb81\udd6e",
        "tab-media":         "\udb83\udcb8",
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
        "lock-idle":         "\udb80\udf41",    // lock pill, no message
        "image":             "\udb80\udee9",
        "clear-all":         "\udb82\ude7a",
        "chevron-left":      "\u2039",
        "chevron-right":     "\u203A",
        "close":             "\u2715",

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
}

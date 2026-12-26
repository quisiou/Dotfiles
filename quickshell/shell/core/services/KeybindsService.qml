/* quickshell/shell/core/services/KeybindsService.qml */


pragma Singleton

import QtQuick
import Quickshell
import qs.core.compositor

Singleton {
    id: root

    readonly property var keybinds: _group(Compositor.binds)

    readonly property var _categoryRegex: /^\[([^@\]]+?)(?:@(\w+))?\]\s*(.*)$/
    readonly property var _modLabels: ({
        "super":    "Super",
        "ctrl":     "Ctrl",
        "alt":      "Alt",
        "shift":    "Shift"
    })
    readonly property var _keyNames: ({
        "mouse_left":   "Left Click",
        "mouse_right":  "Right Click",
        "mouse_middle": "Middle Click",
        "scroll_up":    "Scroll ↑",
        "scroll_down":  "Scroll ↓",
        "escape":       "Esc",
        "tab":          "Tab",
        "print":        "PrtSc",
        "return":       "Enter",
        "space":        "Space",
        "left":         "←",
        "right":        "→",
        "up":           "↑",
        "down":         "↓",
        "super_l":      "Super",
        "super_r":      "Super"
    })

    function _prettyKey(key) {
        const lower = key.toLowerCase()
        if (_keyNames[lower] !== undefined) return _keyNames[lower]
        if (lower.startsWith("xf86")) return key.slice(4)
        return key.length === 1 ? key.toUpperCase() : key
    }

    function _labels(chord) {
        const keys = chord.mods.map(m => _modLabels[m])
        const pretty = _prettyKey(chord.key)
        if (!keys.includes(pretty)) keys.push(pretty)
        return keys
    }

    function _group(binds) {
        const groups = {}
        for (const b of binds) {
            let key = []
            for (const chord of b.chords)
                key = key.concat(key.length ? ["›"] : [], _labels(chord))

            const m = _categoryRegex.exec(b.description)
            const category = m ? m[1].trim() : "Other"
            if (!groups[category]) groups[category] = []
            groups[category].push({ description: m ? m[3] : b.description, key: key })
        }
        return groups
    }
}

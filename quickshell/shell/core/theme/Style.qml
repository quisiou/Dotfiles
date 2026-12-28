/* quickshell/shell/core/theme/Style.qml */


pragma Singleton

import QtQuick
import Quickshell
import qs.core.config

Singleton {
    // ── Bar geometry ─────────────────────────────
    readonly property real  lipHeight:  32
    readonly property real  lipOverlap: 6
    readonly property real  pillHeight: 36
    readonly property real  pillGap:    6
    readonly property real  barRadius:  20

    // ── Animation durations (ms) ─────────────────
    readonly property real  _speed:     Math.max(0.1, Config.animation.speed)
    readonly property int   animFast:   Math.round(150 / _speed)
    readonly property int   animNormal: Math.round(200 / _speed)
    readonly property int   animSlow:   Math.round(400 / _speed)

    // ── Lip shape ────────────────────────────────
    readonly property real lipSlant: 20         // how far each side spreads out at the top; 0 = current shape
    readonly property real lipSlantRadius: 14   // roundness of the slanted corners
}

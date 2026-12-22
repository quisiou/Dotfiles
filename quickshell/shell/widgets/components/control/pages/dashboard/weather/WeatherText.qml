/* quickshell/shell/widgets/components/control/pages/dashboard/weather/WeatherText.qml */


import QtQuick

// ── Small building blocks ────────────────────────────────────
Text {
    property real s: 1
    property real fs: 10
    color: "#f2f5fa"
    font.pixelSize: Math.max(1, Math.round(fs * s))
}

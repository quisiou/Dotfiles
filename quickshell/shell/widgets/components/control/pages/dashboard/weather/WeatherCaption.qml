/* quickshell/shell/widgets/components/control/pages/dashboard/weather/WeatherCaption.qml */


import QtQuick

// Small spaced-out caption
Text {
    property real s: 1
    property real fs: 9
    color: "#b8c2cf"
    font.pixelSize: Math.max(1, Math.round(fs * s))
    font.letterSpacing: 0.8 * s
}

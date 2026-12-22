/* quickshell/shell/widgets/components/control/pages/dashboard/weather/WeatherBar.qml */


import QtQuick
import qs.singletons.theme

// Filled progress bar for a tile
Rectangle {
    property real s: 1
    property real ratio: 0
    property color fill: Colors.map["ACCENT"]

    anchors.left: parent.left
    anchors.right: parent.right
    anchors.leftMargin: 9 * s
    anchors.rightMargin: 9 * s
    anchors.bottom: parent.bottom
    anchors.bottomMargin: 20 * s
    height: Math.max(2, 4 * s)
    radius: height / 2
    color: "#33ffffff"

    Rectangle {
        width: parent.width * Math.max(0, Math.min(1, parent.ratio))
        height: parent.height
        radius: parent.radius
        color: parent.fill
    }
}

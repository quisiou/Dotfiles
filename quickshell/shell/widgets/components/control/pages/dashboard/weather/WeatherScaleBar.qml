/* quickshell/shell/widgets/components/control/pages/dashboard/weather/WeatherScaleBar.qml */


import QtQuick
import qs.singletons.theme

// Gradient scale with a marker (UV, pressure)
Rectangle {
    property real s: 1
    property real ratio: 0
    property color colorA: Colors.map["SUCCESS"]
    property color colorB: Colors.map["WARNING"]
    property color colorC: Colors.map["ERROR_LOW"]

    anchors.left: parent.left
    anchors.right: parent.right
    anchors.leftMargin: 9 * s
    anchors.rightMargin: 9 * s
    anchors.bottom: parent.bottom
    anchors.bottomMargin: 20 * s
    height: Math.max(2, 4 * s)
    radius: height / 2

    gradient: Gradient {
        orientation: Gradient.Horizontal
        GradientStop { position: 0.0; color: colorA }
        GradientStop { position: 0.5; color: colorB }
        GradientStop { position: 1.0; color: colorC }
    }

    Rectangle {
        x: parent.width * Math.max(0, Math.min(1, parent.ratio)) - width / 2
        y: -2 * parent.s
        width: Math.max(2, 3 * parent.s)
        height: parent.height + 4 * parent.s
        radius: width / 2
        color: "#f2f5fa"
    }
}

/* quickshell/shell/widgets/components/control/pages/dashboard/weather/WeatherBarKV.qml */


import QtQuick
import qs.singletons.theme

// label ..bar.. value
Item {
    property real s: 1
    property string k: ""
    property string v: ""
    property real ratio: 0
    property color fill: Colors.map["WARNING"]

    width: parent.width
    height: 14 * s

    WeatherText { s: parent.s; fs: 10; color: "#b8c2cf"; anchors.verticalCenter: parent.verticalCenter; text: parent.k }

    Rectangle {
        x: 38 * parent.s
        width: parent.width - 38 * parent.s - 36 * parent.s
        height: Math.max(2, 4 * parent.s)
        radius: height / 2
        anchors.verticalCenter: parent.verticalCenter
        color: "#33ffffff"

        Rectangle {
            width: parent.width * Math.max(0, Math.min(1, parent.parent.ratio))
            height: parent.height
            radius: parent.radius
            color: parent.parent.fill
        }
    }

    WeatherText { s: parent.s; fs: 10; anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter; text: parent.v }
}

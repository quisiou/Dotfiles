/* quickshell/shell/widgets/components/control/pages/dashboard/weather/WeatherKV.qml */


import QtQuick

// label ........ value
Item {
    property real s: 1
    property string k: ""
    property string v: ""

    width: parent.width
    height: 14 * s

    WeatherText { s: parent.s; fs: 10; color: "#b8c2cf"; anchors.verticalCenter: parent.verticalCenter; text: parent.k }
    WeatherText { s: parent.s; fs: 10; anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter; text: parent.v }
}

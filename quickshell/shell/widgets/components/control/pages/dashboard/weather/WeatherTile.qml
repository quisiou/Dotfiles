/* quickshell/shell/widgets/components/control/pages/dashboard/weather/WeatherTile.qml */


import QtQuick

// Value tile: caption, big value + unit, subtitle. Bars / compass are added as children.
Rectangle {
    id: tile
    property real s: 1
    property string label: ""
    property string value: ""
    property string unit: ""
    property string sub: ""

    color: "#73111823"
    radius: 10 * s

    WeatherCaption { x: 9 * tile.s; y: 8 * tile.s; s: tile.s; text: tile.label }

    WeatherText {
        id: val
        x: 9 * tile.s
        y: 20 * tile.s
        s: tile.s
        fs: 17
        font.weight: Font.Light
        text: tile.value
    }

    WeatherText {
        anchors.left: val.right
        anchors.leftMargin: 3 * tile.s
        anchors.baseline: val.baseline
        s: tile.s
        fs: 9
        color: "#b8c2cf"
        text: tile.unit
    }

    WeatherText {
        x: 9 * tile.s
        width: tile.width - 18 * tile.s
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 6 * tile.s
        s: tile.s
        fs: 9
        elide: Text.ElideRight
        color: "#b8c2cf"
        text: tile.sub
    }
}

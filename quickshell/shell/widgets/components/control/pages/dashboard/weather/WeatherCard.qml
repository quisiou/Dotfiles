/* quickshell/shell/widgets/components/control/pages/dashboard/weather/WeatherCard.qml */


import QtQuick

// Card with a caption; children are stacked in a column
Rectangle {
    id: card
    property real s: 1
    property string title: ""
    default property alias rows: list.data

    color: "#73111823"
    radius: 10 * s

    readonly property real naturalHeight: list.y + list.height + 12 * s
    height: naturalHeight

    WeatherCaption { x: 12 * card.s; y: 10 * card.s; s: card.s; text: card.title }

    Column {
        id: list
        x: 12 * card.s
        y: 28 * card.s
        width: card.width - 24 * card.s
        spacing: 7 * card.s
    }
}

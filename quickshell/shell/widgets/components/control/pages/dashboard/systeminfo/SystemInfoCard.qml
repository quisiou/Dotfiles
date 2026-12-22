/* quickshell/shell/widgets/components/control/pages/dashboard/systeminfo/SystemInfoCard.qml */


import QtQuick
import QtQuick.Layouts
import qs.singletons.theme

// ── Base card: icon + caption, children go below ──
Rectangle {
    id: card

    property real k: 1
    property string icon: ""
    property string label: ""
    property int gridRow: 0
    property int gridCol: 1
    property int span: 1
    property real w: 0
    property real h: 0
    property real bar: -1          // 0..1 draws a thin progress line on the bottom edge
    property color barColor: Colors.map["ACCENT_LOW"]
    default property alias content: body.data

    Layout.row: gridRow
    Layout.column: gridCol
    Layout.columnSpan: span
    Layout.fillWidth: false
    Layout.fillHeight: false
    Layout.preferredWidth: w
    Layout.preferredHeight: h

    radius: Math.round(10 * k)

    color: Qt.alpha(Colors.map["BG"], 0.5)
    border.width: 1
    border.color: Qt.alpha(Colors.map["FG"], 0.05)

    ColumnLayout {
        anchors.fill: parent
        anchors.leftMargin: Math.round(10 * card.k)
        anchors.rightMargin: Math.round(10 * card.k)
        anchors.topMargin: Math.round(8 * card.k)
        anchors.bottomMargin: Math.round(7 * card.k)
        spacing: 0

        RowLayout {
            Layout.fillWidth: true
            spacing: Math.round(5 * card.k)

            Text {
                text: card.icon
                font.pixelSize: Math.round(10 * card.k)
                color: Qt.alpha(Colors.map["ACCENT_LOW"], 0.75)
            }
            Text {
                text: card.label.toUpperCase()
                font.pixelSize: Math.round(9 * card.k)
                font.letterSpacing: 0.8 * card.k
                color: Colors.map["FG_MUTED"]
            }
        }

        ColumnLayout {
            id: body
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 0
        }
    }
}

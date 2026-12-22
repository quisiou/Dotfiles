/* quickshell/shell/widgets/components/control/pages/dashboard/systeminfo/SystemInfoTile.qml */


import QtQuick
import QtQuick.Layouts
import qs.singletons.theme
import qs.widgets.base

// ── Number tile: big value + unit, up to two muted lines at the bottom ──
SystemInfoCard {
    id: tile

    property string value: ""
    property string unit: ""
    property string sub1: ""
    property string sub2: ""
    property real valueSize: 17
    property bool live: false      // marquees only run while true
    property bool strong: false    // sub1 in the main text colour

    RowLayout {
        Layout.fillWidth: true
        Layout.topMargin: Math.round(2 * tile.k)
        spacing: Math.round(3 * tile.k)

        Text {
            Layout.minimumWidth: 0
            text: tile.value
            elide: Text.ElideRight
            font.pixelSize: Math.round(tile.valueSize * tile.k)
            font.weight: Font.Light
            color: Colors.map["FG"]
        }
        Text {
            visible: tile.unit !== ""
            text: tile.unit
            Layout.alignment: Qt.AlignBaseline
            Layout.minimumWidth: implicitWidth
            font.pixelSize: Math.round(9 * tile.k)
            color: Colors.map["FG_MUTED"]
        }
        Rectangle {
            visible: tile.bar >= 0
            Layout.fillWidth: true
            Layout.minimumWidth: 0
            Layout.leftMargin: Math.round(8 * tile.k)
            Layout.alignment: Qt.AlignVCenter
            Layout.preferredHeight: Math.max(2, Math.round(3 * tile.k))
            radius: height / 2
            color: Qt.alpha(Colors.map["FG"], 0.2)

            Rectangle {
                width: parent.width * Math.max(0, Math.min(1, tile.bar))
                height: parent.height
                radius: parent.radius
                color: tile.barColor
            }
        }
    }

    Item { Layout.fillHeight: true }

    Marquee {
        Layout.fillWidth: true
        visible: tile.sub1 !== ""
        running: tile.live
        text: tile.sub1
        font.pixelSize: Math.round(9 * tile.k)
        color: tile.strong ? Colors.map["FG"] : Colors.map["FG_MUTED"]
    }
    Marquee {
        Layout.fillWidth: true
        visible: tile.sub2 !== ""
        running: tile.live
        text: tile.sub2
        font.pixelSize: Math.round(9 * tile.k)
        color: Colors.map["FG_MUTED"]
    }
}

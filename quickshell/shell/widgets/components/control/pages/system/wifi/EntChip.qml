/* quickshell/shell/widgets/components/control/pages/system/wifi/EntChip.qml */


pragma ComponentBehavior: Bound

import QtQuick
import qs.singletons.theme

// Small selectable pill (presets, inner methods)
Rectangle {
    id: chip

    property string label: ""
    property bool selected: false
    signal clicked()

    readonly property var c: Colors.map

    implicitWidth: chipText.implicitWidth + 24
    implicitHeight: 28
    radius: 14
    color: selected ? c["ACCENT_LOW"] : c["BG_SELECTED"]
    Behavior on color { ColorAnimation { duration: 120 } }

    Text {
        id: chipText
        anchors.centerIn: parent
        text: chip.label
        font.pixelSize: 12
        color: chip.selected ? chip.c["BG_DEEP"] : chip.c["FG_MUTED"]
    }
    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: chip.clicked()
    }
}

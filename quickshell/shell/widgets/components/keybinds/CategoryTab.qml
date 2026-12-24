/* quickshell/shell/widgets/components/keybinds/CategoryTab.qml */


import QtQuick
import qs.singletons.theme

// One entry of the category rail: name on the left, number of binds on the right
Rectangle {
    id: tab

    property string label: ""
    property int count: 0
    property bool selected: false
    signal clicked()

    readonly property var c: Colors.map

    implicitHeight: 40
    radius: height / 2
    opacity: count === 0 ? 0.4 : 1
    color: selected ? c["ACCENT_LOW"]
         : hover.hovered ? c["BG_ACTIVE"] : c["BG_FOCUSED"]
    Behavior on color { ColorAnimation { duration: 120 } }

    Text {
        anchors { left: parent.left; leftMargin: 16; right: number.left; rightMargin: 8; verticalCenter: parent.verticalCenter }
        text: tab.label
        elide: Text.ElideRight
        font.pixelSize: 14
        font.weight: Font.Medium
        color: tab.selected ? tab.c["BG_DARK"] : tab.c["FG"]
    }
    Text {
        id: number
        anchors { right: parent.right; rightMargin: 16; verticalCenter: parent.verticalCenter }
        text: tab.count
        font.pixelSize: 12
        color: tab.selected ? tab.c["BG_DARK"] : tab.c["FG_MUTED"]
    }
    HoverHandler { id: hover; cursorShape: Qt.PointingHandCursor }
    TapHandler { onTapped: tab.clicked() }
}

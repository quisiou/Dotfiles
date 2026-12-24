/* quickshell/shell/widgets/components/keybinds/KeybindRow.qml */


pragma ComponentBehavior: Bound

import QtQuick
import qs.singletons.theme

// A row of the bind list: either a category header (header, count) or a bind (description, key[])
Item {
    id: row

    required property var modelData
    readonly property bool isHeader: modelData.header !== undefined
    readonly property var c: Colors.map

    height: isHeader ? 40 : 38

    Rectangle {
        anchors.fill: parent
        radius: height / 2
        visible: !row.isHeader && rowHover.hovered
        color: row.c["BG_ACTIVE"]
    }
    HoverHandler { id: rowHover }

    Row {
        visible: row.isHeader
        anchors { left: parent.left; leftMargin: 12; verticalCenter: parent.verticalCenter }
        spacing: 12
        Text {
            id: title
            text: row.modelData.header ?? ""
            font.pixelSize: 16
            font.weight: Font.Bold
            color: row.c["FG"]
        }
        Text {
            anchors.baseline: title.baseline
            text: row.modelData.count ?? ""
            font.pixelSize: 13
            color: row.c["FG_MUTED"]
        }
    }

    Text {
        visible: !row.isHeader
        anchors { left: parent.left; leftMargin: 12; right: keys.left; rightMargin: 12; verticalCenter: parent.verticalCenter }
        text: row.modelData.description ?? ""
        elide: Text.ElideRight
        font.pixelSize: 14
        color: row.c["FG"]
    }
    Row {
        id: keys
        anchors { right: parent.right; rightMargin: 8; verticalCenter: parent.verticalCenter }
        spacing: 4
        Repeater {
            model: row.modelData.key ?? []
            KeyCap {
                required property string modelData
                label: modelData
            }
        }
    }
}

/* quickshell/shell/widgets/components/keybinds/KeyCap.qml */


import QtQuick
import qs.singletons.theme

Item {
    id: cap
    property string label: ""
    readonly property bool isChain: label === Icons.glyph("chevron-right-md")   // submap separator

    implicitWidth: isChain ? text.implicitWidth : Math.max(28, Math.ceil(text.implicitWidth) + 14)
    implicitHeight: 24

    // Border: shows 1px on top and sides, 3px at the bottom
    Rectangle {
        anchors.fill: parent
        visible: !cap.isChain
        radius: 6
        color: Colors.map["DARK6"]
    }

    Rectangle {
        id: face
        anchors { fill: parent; margins: 1; bottomMargin: 3 }
        visible: !cap.isChain
        radius: 5
        color: Colors.map["BG_ACTIVE"]
    }

    Text {
        id: text
        anchors.centerIn: cap.isChain ? cap : face
        text: cap.label
        font.family: Icons.font      // JetBrainsMono Nerd Font
        font.pixelSize: 11
        font.weight: Font.DemiBold
        color: Colors.map[cap.isChain ? "ACCENT_DIM" : "FG"]
    }
}

/* quickshell/shell/widgets/components/keybinds/KeybindSearch.qml */


import QtQuick
import qs.singletons.theme

// Pill-shaped search field. It only reports what the user did; the menu decides what it means.
Rectangle {
    id: bar

    property alias text: input.text
    signal stepRequested(int delta)     // Up / Down: previous / next category
    signal pageRequested(int dir)       // PageUp / PageDown: -1 / +1
    signal closeRequested()             // Esc on an empty field

    function focusInput(): void { input.forceActiveFocus() }

    readonly property var c: Colors.map

    implicitHeight: 44
    radius: height / 2
    color: c["BG_DARKEST"]
    border.width: 1
    border.color: Qt.alpha(c["FG"], 0.09)

    TextInput {
        id: input
        anchors { fill: parent; leftMargin: 20; rightMargin: 20 }
        verticalAlignment: TextInput.AlignVCenter
        clip: true
        color: bar.c["FG"]
        font.pixelSize: 15

        Keys.onUpPressed: bar.stepRequested(-1)
        Keys.onDownPressed: bar.stepRequested(1)
        Keys.onEscapePressed: {
            if (text !== "") text = ""
            else bar.closeRequested()
        }
        Keys.onPressed: event => {
            if (event.key === Qt.Key_PageDown) bar.pageRequested(1)
            else if (event.key === Qt.Key_PageUp) bar.pageRequested(-1)
            else return
            event.accepted = true
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            visible: input.text === ""
            text: "Search by action or key"
            color: bar.c["FG_MUTED"]
            font.pixelSize: 15
        }
    }
}

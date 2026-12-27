/* quickshell/shell/modules/keybinds/KeybindSearch.qml */


import QtQuick
import qs.common

InputField {
    id: bar

    signal stepRequested(int delta)     // Up / Down: previous / next category
    signal pageRequested(int dir)       // PageUp / PageDown: -1 / +1
    signal closeRequested()             // Esc on an empty field

    hint: "Search by action or key"

    onKeyPressed: event => {
        if (event.key === Qt.Key_Up) stepRequested(-1)
        else if (event.key === Qt.Key_Down) stepRequested(1)
        else if (event.key === Qt.Key_PageUp) pageRequested(-1)
        else if (event.key === Qt.Key_PageDown) pageRequested(1)
        else if (event.key === Qt.Key_Escape) {
            if (text !== "") text = ""
            else closeRequested()
        } else return
        event.accepted = true
    }
}

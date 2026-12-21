/* quickshell/shell/widgets/components/control/pages/system/wifi/EntField.qml */


pragma ComponentBehavior: Bound

import QtQuick
import qs.singletons.theme

// Pill text field; `secret` adds a show/hide eye
Rectangle {
    id: fld

    property alias text: ti.text
    property alias input: ti
    property string hint: ""
    property bool secret: false
    property bool reveal: false
    property Item nextInput: null
    signal accepted()

    readonly property var c: Colors.map

    implicitHeight: 34
    radius: 17
    color: c["BG_DEEP"]
    border.width: 1
    border.color: ti.activeFocus ? c["ACCENT_LOW"]
                                 : Qt.tint(c["BG_FOCUSED"], Qt.alpha(c["FG"], 0.07))

    TextInput {
        id: ti
        anchors { fill: parent; leftMargin: 14; rightMargin: fld.secret ? 40 : 14 }
        verticalAlignment: TextInput.AlignVCenter
        echoMode: fld.secret && !fld.reveal ? TextInput.Password : TextInput.Normal
        passwordCharacter: "•"
        clip: true
        font.pixelSize: 13
        color: fld.c["FG"]
        selectionColor: fld.c["ACCENT_LOW"]
        selectedTextColor: fld.c["BG_DEEP"]
        KeyNavigation.tab: fld.nextInput
        onAccepted: fld.accepted()

        Text {
            visible: ti.text === ""
            anchors.verticalCenter: parent.verticalCenter
            text: fld.hint
            font.pixelSize: 13
            color: fld.c["FG_MUTED"]
        }
    }

    Item {
        visible: fld.secret
        anchors { right: parent.right; rightMargin: 6; verticalCenter: parent.verticalCenter }
        width: 28; height: 28

        Text {
            anchors.centerIn: parent
            text: Icons.glyph(fld.reveal ? "eye-off" : "eye")
            font.family: Icons.font
            font.pixelSize: 16
            color: fld.reveal ? fld.c["ACCENT_LOW"] : fld.c["FG_MUTED"]
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: { fld.reveal = !fld.reveal; ti.forceActiveFocus() }
        }
    }
}

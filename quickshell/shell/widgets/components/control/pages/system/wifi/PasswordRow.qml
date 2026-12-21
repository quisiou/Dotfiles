/* quickshell/shell/widgets/components/control/pages/system/wifi/PasswordRow.qml */


pragma ComponentBehavior: Bound

import QtQuick
import qs.singletons.theme

// Inline password prompt, shown right under a network that asked for one
Item {
    id: pw

    property string hint: "Password"
    signal submitted(string psk)
    signal cancelled()

    readonly property var c: Colors.map
    readonly property string iconFont: Icons.font
    readonly property bool valid: input.text.length >= 8        // WPA minimum
    property bool reveal: false

    function submit() {
        if (!valid) return
        pw.submitted(input.text)
        input.text = ""
    }

    Component.onCompleted: input.forceActiveFocus()

    Rectangle {
        anchors {
            left: parent.left; leftMargin: 60
            right: connectPill.left; rightMargin: 8
            verticalCenter: parent.verticalCenter
        }
        height: 34
        radius: 17
        color: pw.c["BG_DEEP"]
        border.width: 1
        border.color: input.activeFocus ? pw.c["ACCENT_LOW"]
                                        : Qt.tint(pw.c["BG_FOCUSED"], Qt.alpha(pw.c["FG"], 0.07))

        TextInput {
            id: input
            anchors { fill: parent; leftMargin: 14; rightMargin: 40 }
            verticalAlignment: TextInput.AlignVCenter
            echoMode: pw.reveal ? TextInput.Normal : TextInput.Password
            passwordCharacter: "•"
            clip: true
            font.pixelSize: 13
            color: pw.c["FG"]
            selectionColor: pw.c["ACCENT_LOW"]
            selectedTextColor: pw.c["BG_DEEP"]

            onAccepted: pw.submit()
            Keys.onEscapePressed: event => { event.accepted = true; pw.cancelled() }

            Text {
                visible: input.text === ""
                anchors.verticalCenter: parent.verticalCenter
                text: pw.hint
                font.pixelSize: 13
                color: pw.c["FG_MUTED"]
            }
        }

        Item {                                      // show / hide password
            anchors { right: parent.right; rightMargin: 6; verticalCenter: parent.verticalCenter }
            width: 28; height: 28

            Text {
                anchors.centerIn: parent
                text: Icons.glyph(pw.reveal ? "eye-off" : "eye")   // eye-off / eye
                font.family: pw.iconFont
                font.pixelSize: 16
                color: pw.reveal ? pw.c["ACCENT_LOW"] : pw.c["FG_MUTED"]
            }
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: { pw.reveal = !pw.reveal; input.forceActiveFocus() }
            }
        }
    }

    Rectangle {
        id: connectPill
        anchors { right: cancelButton.left; rightMargin: 6; verticalCenter: parent.verticalCenter }
        width: connectText.implicitWidth + 24
        height: 34
        radius: 17
        color: pw.valid ? pw.c["ACCENT_LOW"] : pw.c["BG_SELECTED"]
        Behavior on color { ColorAnimation { duration: 120 } }

        Text {
            id: connectText
            anchors.centerIn: parent
            text: "Connect"
            font.pixelSize: 13
            color: pw.valid ? pw.c["BG_DEEP"] : pw.c["FG_MUTED"]
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: pw.submit()
        }
    }

    Item {
        id: cancelButton
        anchors { right: parent.right; rightMargin: 18; verticalCenter: parent.verticalCenter }
        width: 28; height: 28

        Text {
            anchors.centerIn: parent
            text: Icons.glyph("close-md")         // nf-md-close
            font.family: pw.iconFont
            font.pixelSize: 16
            color: pw.c["FG_MUTED"]
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: pw.cancelled()
        }
    }
}

/* quickshell/shell/modules/control/pages/system/wifi/PasswordRow.qml */


pragma ComponentBehavior: Bound

import QtQuick
import qs.common
import qs.core.theme

// Inline password prompt, shown right under a network that asked for one
Item {
    id: pw

    property string hint: "Password"
    signal submitted(string psk)
    signal cancelled()

    readonly property var c: Colors.map
    readonly property string iconFont: Icons.font
    readonly property bool valid: field.text.length >= 8        // WPA minimum

    function submit() {
        if (!valid) return
        pw.submitted(field.text)
        field.text = ""
    }

    Component.onCompleted: field.focusInput()

    InputField {
        id: field
        anchors {
            left: parent.left; leftMargin: 60
            right: connectPill.left; rightMargin: 8
            verticalCenter: parent.verticalCenter
        }
        compact: true
        echoMode: TextInput.Password
        canHide: true
        hint: pw.hint

        onAccepted: pw.submit()
        onKeyPressed: event => {
            if (event.key !== Qt.Key_Escape) return
            event.accepted = true
            pw.cancelled()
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

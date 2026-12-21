/* quickshell/shell/widgets/components/control/pages/system/controls/SectionLabel.qml */


pragma ComponentBehavior: Bound

import QtQuick
import qs.singletons.theme

// Small muted section title, with an optional "Scanning" hint on the right
Item {
    id: lbl

    property string text: ""
    property bool busy: false

    readonly property var c: Colors.map
    readonly property string iconFont: Icons.font

    Text {
        anchors { left: parent.left; leftMargin: 16; verticalCenter: parent.verticalCenter }
        text: lbl.text
        font.pixelSize: 11
        font.letterSpacing: 0.8
        font.capitalization: Font.AllUppercase
        color: lbl.c["FG_MUTED"]
    }

    Row {
        visible: lbl.busy
        anchors { right: parent.right; rightMargin: 16; verticalCenter: parent.verticalCenter }
        spacing: 6

        Spinner {
            anchors.verticalCenter: parent.verticalCenter
            width: 12; height: 12
            thickness: 1.5
            color: lbl.c["FG_MUTED"]
            running: lbl.busy
        }

        Text {
            text: "Scanning"
            font.pixelSize: 12
            color: lbl.c["FG_MUTED"]
        }
    }
}

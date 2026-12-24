/* quickshell/shell/widgets/components/control/pages/system/wifi/PillButton.qml */


import QtQuick
import qs.singletons.theme

// Rounded text button used by the Wi-Fi forms.
// tone: "primary" (accent when `active`), "neutral" or "danger" (red, with a trash icon)
Rectangle {
    id: btn

    property string label: ""
    property string tone: "primary"
    property bool active: true            // primary only: false greys it out
    signal clicked()

    readonly property var c: Colors.map
    readonly property bool danger: tone === "danger"
    readonly property color fg: danger ? c["ANSI_RED"]
                              : tone === "neutral" ? c["FG_MUTED"]
                              : (active ? c["BG_DEEP"] : c["FG_MUTED"])

    implicitWidth: content.implicitWidth + 24
    implicitHeight: 34
    radius: 17
    color: danger ? Qt.alpha(c["ANSI_RED"], 0.15)
         : tone === "primary" && active ? c["ACCENT_LOW"]
         : c["BG_SELECTED"]
    Behavior on color { ColorAnimation { duration: 120 } }

    Row {
        id: content
        anchors.centerIn: parent
        spacing: 6

        Text {
            visible: btn.danger
            anchors.verticalCenter: parent.verticalCenter
            text: Icons.glyph("delete")
            font.family: Icons.font
            font.pixelSize: 14
            color: btn.fg
        }
        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: btn.label
            font.pixelSize: 13
            color: btn.fg
        }
    }
    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: btn.clicked()
    }
}

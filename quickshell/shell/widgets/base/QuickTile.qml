// quickshell/shell/widgets/base/QuickTile.qml


import QtQuick
import ElysianShell.Themes

// Pill with a round knob on the left.
//   - Tap the knob  -> toggled()
//   - Tap the rest  -> expandRequested()   (or toggled(), if not expandable)
Item {
    id: root

    property string icon: ""
    property string title: ""
    property string subtitle: ""
    property bool active: false
    property bool expandable: false

    signal toggled()
    signal expandRequested()

    implicitHeight: 54

    readonly property var _c: ActiveTheme.colors
    readonly property string _font: "JetBrainsMono Nerd Font"

    // Pill background
    Rectangle {
        anchors.fill: parent
        radius: height / 2
        color: body.containsMouse ? root._c["BG_ACTIVE"] : root._c["BG_FOCUSED"]
        border.width: 1
        border.color: Qt.alpha(root._c["FG"], 0.07)

        Behavior on color { ColorAnimation { duration: 120 } }
    }

    // Whole pill = "open details" area. Declared before the knob, so the knob sits above it
    MouseArea {
        id: body
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.expandable ? root.expandRequested() : root.toggled()
    }

    // Round toggle
    Rectangle {
        id: knob
        width: root.height - 8
        height: width
        radius: width / 2
        anchors {
            left: parent.left
            leftMargin: 4
            verticalCenter: parent.verticalCenter
        }

        color: root.active ? root._c["SUCCESS"] : root._c["BG_SELECTED"]
        scale: knobArea.pressed ? 0.9 : 1.0

        Behavior on color { ColorAnimation { duration: 150 } }
        Behavior on scale { NumberAnimation { duration: 90 } }

        Text {
            anchors.centerIn: parent
            text: root.icon
            font.family: root._font
            font.pixelSize: Math.round(knob.width * 0.45)
            color: root.active ? root._c["BG_DEEP"] : root._c["FG_MUTED"]

            Behavior on color { ColorAnimation { duration: 150 } }
        }

        MouseArea {
            id: knobArea
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.toggled()
        }
    }

    // Labels
    Column {
        anchors {
            left: knob.right
            leftMargin: 10
            right: chevron.visible ? chevron.left : parent.right
            rightMargin: 10
            verticalCenter: parent.verticalCenter
        }
        spacing: 0

        Text {
            width: parent.width
            text: root.title
            elide: Text.ElideRight
            font.pixelSize: 14
            font.bold: true
            color: root._c["FG"]
        }
        Text {
            width: parent.width
            text: root.subtitle
            visible: text !== ""
            elide: Text.ElideRight
            font.pixelSize: 12
            color: root._c["FG_MUTED"]
        }
    }

    Text {
        id: chevron
        visible: root.expandable
        anchors {
            right: parent.right
            rightMargin: 14
            verticalCenter: parent.verticalCenter
        }
        text: String.fromCodePoint(0xF0142)     // nf-md-chevron_right
        font.family: root._font
        font.pixelSize: 16
        color: root._c["FG_MUTED"]
    }
}

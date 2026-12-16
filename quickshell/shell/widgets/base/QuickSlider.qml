// quickshell/shell/widgets/base/QuickSlider.qml


import QtQuick
import ElysianShell.Themes

// Pill slider. The fill always covers at least the icon circle, so at 0 you
// still see a round green knob. Tap the icon -> iconClicked(), drag -> moved(v).
Item {
    id: root

    property string icon: ""
    property real value: 0              // 0..1
    property bool dimmed: false         // e.g. muted
    property bool expandable: false

    signal moved(real value)
    signal iconClicked()
    signal expandRequested()

    implicitHeight: 40

    readonly property var _c: ActiveTheme.colors
    readonly property string _font: "JetBrainsMono Nerd Font"

    readonly property real _span: Math.max(1, width - height)

    function _setFromX(x) {
        const v = Math.max(0, Math.min(1, (x - height / 2) / _span))
        root.moved(v)
    }

    // Track
    Rectangle {
        anchors.fill: parent
        radius: height / 2
        color: root._c["BG_FOCUSED"]
        border.width: 1
        border.color: Qt.alpha(root._c["FG"], 0.07)
    }

    // Fill
    Rectangle {
        height: parent.height
        width: root.height + Math.max(0, Math.min(1, root.value)) * root._span
        radius: height / 2
        color: root.dimmed ? Qt.alpha(root._c["SUCCESS"], 0.35) : root._c["SUCCESS"]

        Behavior on color { ColorAnimation { duration: 150 } }
    }

    // Drag anywhere on the track
    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onPressed: mouse => root._setFromX(mouse.x)
        onPositionChanged: mouse => { if (pressed) root._setFromX(mouse.x) }
    }

    // Icon (above the drag area so it gets its own click)
    Item {
        width: root.height
        height: root.height

        Text {
            anchors.centerIn: parent
            text: root.icon
            font.family: root._font
            font.pixelSize: Math.round(root.height * 0.4)
            color: root._c["BG_DEEP"]
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.iconClicked()
        }
    }

    // Chevron (only when expandable)
    Item {
        visible: root.expandable
        width: root.height
        height: root.height
        anchors.right: parent.right

        Text {
            anchors.centerIn: parent
            text: String.fromCodePoint(0xF0142)     // nf-md-chevron_right
            font.family: root._font
            font.pixelSize: 16
            color: root._c["FG_MUTED"]
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.expandRequested()
        }
    }
}

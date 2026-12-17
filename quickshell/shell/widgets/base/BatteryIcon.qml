/* quickshell/shell/widgets/base/BatteryIcon.qml */


import QtQuick
import ElysianShell.Themes

Row {
    id: root

    property real percent: 0                    // 0-100
    property bool charging: false
    property bool showPercent: false
    property color normalColor: ActiveTheme.colors["FG"]
    property color borderColor: ActiveTheme.colors["FG_MUTED"]

    readonly property color _fill:
        percent <= 20 ? ActiveTheme.colors["ERROR_HIGH"]
        : charging    ? ActiveTheme.colors["SUCCESS"]
        :               normalColor

    spacing: 1

    Rectangle {
        id: body
        implicitWidth: 25
        implicitHeight: 14
        anchors.verticalCenter: parent.verticalCenter
        radius: 4
        color: "transparent"
        border { width: 1.5; color: root.borderColor }
        clip: true

        // 1. Number for the empty part. Declared first so the (opaque) fill covers it.
        Text {
            id: labelEmpty
            visible: root.showPercent
            x: (body.width - width) / 2
            y: (body.height - height) / 2
            text: Math.round(root.percent)
            font.pixelSize: 8
            font.bold: true
            color: root.borderColor
        }

        // 2. Fill
        Rectangle {
            id: fill
            anchors { left: parent.left; top: parent.top; bottom: parent.bottom; margins: 2.5 }
            width: Math.max(0, (parent.width - 5) * root.percent / 100)
            radius: 2
            color: root._fill

            Behavior on width {
                NumberAnimation { duration: 200; easing.type: Easing.OutCubic }
            }
        }

        // 3. Same number, clipped to the fill's rectangle, in the background color
        Item {
            id: fillClip
            visible: root.showPercent
            x: fill.x; y: fill.y
            width: fill.width; height: fill.height
            clip: true

            Text {
                x: labelEmpty.x - fillClip.x
                y: labelEmpty.y - fillClip.y
                text: labelEmpty.text
                font: labelEmpty.font
                color: ActiveTheme.colors["BG"]
            }
        }
    }

    Rectangle {     // nub
        implicitWidth: 2
        implicitHeight: 6
        anchors.verticalCenter: parent.verticalCenter
        radius: 1
        color: root.borderColor
    }
}

/* quickshell/shell/modules/control/pages/system/controls/ListRow.qml */


pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import qs.core.theme

// Generic list row: icon badge, title, status, optional trailing bits, optional Forget.
// Click -> activated(). A ⋯ (when forgettable) turns into a Forget pill.
Item {
    id: row

    property string title: ""
    property string status: ""
    property string glyph: ""
    property string iconSource: ""          // optional SVG, tinted, replaces the glyph
    property bool highlighted: false        // e.g. connected
    property bool working: false
    property string trailingText: ""        // e.g. battery
    property bool lock: false
    property bool forgettable: false
    property bool iconTinted: true          // false for colored app icons
    property real slider: -1                // 0..1 shows a mini slider, < 0 hides it
    property bool sliderDimmed: false
    property bool statusAlert: false        // status line in red (e.g. Muted)
    property string actionGlyph: ""         // non-empty shows a round action button
    property bool actionAlert: false        // action button in red

    signal activated()
    signal forgetRequested()
    signal sliderMoved(real value)
    signal actionClicked()
    signal editRequested()
    property bool editable: false           // "…" opens the editor instead of the Forget pill
    property bool formOpen: false           // this row's edit form is showing

    readonly property var c: Colors.map
    readonly property string iconFont: Icons.font
    readonly property color _iconColor: highlighted ? c["BG_DEEP"] : c["FG_MUTED"]
    property bool menuOpen: false

    // Highlight, hover and click area: inset and rounded, like the launcher entries
    Item {
        id: hit
        anchors { fill: parent; leftMargin: 8; rightMargin: 8; topMargin: 1; bottomMargin: 1 }

        Rectangle {
            anchors.fill: parent
            radius: 12
            color: row.highlighted ? row.c["BG_ACTIVE"]
                 : hover.hovered ? Qt.alpha(row.c["BG_ACTIVE"], 0.5)
                 : "transparent"
            Behavior on color { ColorAnimation { duration: 120 } }
        }

        HoverHandler {
            id: hover
            onHoveredChanged: if (!hovered) row.menuOpen = false
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: { row.menuOpen = false; row.activated() }
        }
    }

    Rectangle {
        id: badge
        width: 32; height: 32; radius: 16
        anchors { left: parent.left; leftMargin: 16; verticalCenter: parent.verticalCenter }
        color: row.highlighted ? row.c["ACCENT_LOW"] : row.c["BG_SELECTED"]
        Behavior on color { ColorAnimation { duration: Style.animFast } }

        Text {
            anchors.centerIn: parent
            visible: row.iconSource === ""
            text: row.glyph
            font.family: row.iconFont
            font.pixelSize: 16
            color: row._iconColor
        }

        Image {
            anchors.centerIn: parent
            visible: row.iconSource !== ""
            source: row.iconSource
            sourceSize { width: 48; height: 48 }
            width: row.iconTinted ? 20 : 22
            height: width
            fillMode: Image.PreserveAspectFit
            smooth: true
            asynchronous: true

            layer.enabled: row.iconTinted
            layer.effect: MultiEffect {
                brightness: 1.0
                colorization: 1.0
                colorizationColor: row._iconColor
                Behavior on colorizationColor { ColorAnimation { duration: Style.animFast } }
            }
        }
    }

    Column {
        anchors {
            left: badge.right; leftMargin: 12
            right: trailing.left; rightMargin: 8
            verticalCenter: parent.verticalCenter
        }
        spacing: 0

        Text {
            width: parent.width
            text: row.title
            elide: Text.ElideRight
            font.pixelSize: 14
            color: row.c["FG"]
        }
        Text {
            width: parent.width
            visible: text !== ""
            text: row.status
            elide: Text.ElideRight
            font.pixelSize: 12
            color: row.statusAlert ? row.c["ANSI_RED"]
                 : row.highlighted ? row.c["ACCENT_LOW"] : row.c["FG_MUTED"]
        }
    }

    Row {
        id: trailing
        anchors { right: parent.right; rightMargin: 18; verticalCenter: parent.verticalCenter }
        spacing: 8

        Item {                              // mini slider
            visible: row.slider >= 0
            width: 120; height: 20
            anchors.verticalCenter: parent.verticalCenter

            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width; height: 6; radius: 3
                color: row.c["BG_SELECTED"]
            }
            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: Math.max(0, Math.min(1, row.slider)) * parent.width
                height: 6; radius: 3
                color: row.sliderDimmed ? Qt.alpha(row.c["ACCENT_LOW"], 0.35) : row.c["ACCENT_LOW"]
                Behavior on color { ColorAnimation { duration: Style.animFast } }
            }
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onPressed: mouse => row.sliderMoved(Math.max(0, Math.min(1, mouse.x / width)))
                onPositionChanged: mouse => { if (pressed) row.sliderMoved(Math.max(0, Math.min(1, mouse.x / width))) }
            }
        }

        Text {
            visible: row.trailingText !== ""
            anchors.verticalCenter: parent.verticalCenter
            text: row.trailingText
            font.pixelSize: 12
            color: row.c["FG_MUTED"]
        }

        Text {                              // lock
            visible: row.lock
            anchors.verticalCenter: parent.verticalCenter
            text: Icons.glyph("lock-md")     // nf-md-lock
            font.family: row.iconFont
            font.pixelSize: 14
            color: row.c["FG_MUTED"]
        }

        Spinner {
            visible: row.working
            anchors.verticalCenter: parent.verticalCenter
            width: 16; height: 16
            thickness: 2
            color: row.c["FG_MUTED"]
            running: row.working
        }

        Item {                              // ⋯ button
            visible: (row.forgettable || row.editable) && !row.working && !row.menuOpen
            width: 28; height: 28
            anchors.verticalCenter: parent.verticalCenter

            Text {
                anchors.centerIn: parent
                text: Icons.glyph("more")     // nf-md-dots_horizontal
                font.family: row.iconFont
                font.pixelSize: 18
                color: row.formOpen ? row.c["WARNING"] : row.c["FG_MUTED"]
            }
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: row.editable ? row.editRequested() : row.menuOpen = true
            }
        }

        Rectangle {                         // Forget pill
            visible: row.menuOpen
            width: forgetText.implicitWidth + 20
            height: 26; radius: 13
            anchors.verticalCenter: parent.verticalCenter
            color: Qt.alpha(row.c["ANSI_RED"], 0.15)

            Text {
                id: forgetText
                anchors.centerIn: parent
                text: "Forget"
                font.pixelSize: 12
                color: row.c["ANSI_RED"]
            }
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: { row.menuOpen = false; row.forgetRequested() }
            }
        }

        Rectangle {                         // action button
            visible: row.actionGlyph !== ""
            width: 28; height: 28; radius: 14
            anchors.verticalCenter: parent.verticalCenter
            color: row.actionAlert ? Qt.alpha(row.c["ANSI_RED"], 0.18) : row.c["BG_SELECTED"]
            Behavior on color { ColorAnimation { duration: 120 } }

            Text {
                anchors.centerIn: parent
                text: row.actionGlyph
                font.family: row.iconFont
                font.pixelSize: 16
                color: row.actionAlert ? row.c["ANSI_RED"] : row.c["FG_MUTED"]
            }
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: row.actionClicked()
            }
        }
    }
}

/* quickshell/shell/modules/control/pages/system/controls/QuickTile.qml */


pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import qs.core.theme

// Pill with a round knob. Knob -> switched(). Body -> expand (or switched(), if not expandable).
// While expanded, the knob gives way to a switch at the top right.
PillBlock {
    id: tile

    rowSpan: 4

    property string icon: ""
    property string iconSource: ""      // optional SVG, replaces the glyph
    property string title: ""
    property string subtitle: ""
    property bool active: false
    property bool knobLocked: false     // knob stays lit and ignores clicks
    readonly property bool _knobLit: active || knobLocked
    property bool expandable: false
    property bool hideHeaderWhenExpanded: false

    // Expanded tiles show a switch instead of the knob
    readonly property bool _compact: expandable && expanded
    readonly property real _inset: 7

    signal switched()

    Item {                              // header: keeps its size while the block grows
        id: tileHeader
        width: tile.width
        height: tile.collapsedHeight
        y: tile.hideHeaderWhenExpanded
            ? tile.row * (tile.grid.blockHeight + tile.grid.spacing) - tile.y
            : 0
        opacity: (tile.hideHeaderWhenExpanded && tile.expanded) ? 0 : 1
        visible: opacity > 0

        Behavior on opacity { NumberAnimation { duration: tile.animationDuration / 4 } }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: tile.expandable ? tile.toggle() : tile.switched()
        }

        Rectangle {
            id: knob
            width: tileHeader.height - 2 * tile._inset
            height: width
            radius: width / 2
            anchors { left: parent.left; leftMargin: tile._inset; verticalCenter: parent.verticalCenter }
            color: tile._knobLit ? tile.c["ACCENT_LOW"] : tile.c["BG_SELECTED"]
            scale: knobArea.pressed && !tile.knobLocked ? 0.9 : 1.0

            opacity: tile._compact ? 0 : 1
            visible: opacity > 0
            Behavior on opacity { NumberAnimation { duration: tile.animationDuration / 2 } }
            Behavior on color { ColorAnimation { duration: Style.animFast } }
            Behavior on scale { NumberAnimation { duration: 90 } }

            Text {
                anchors.centerIn: parent
                visible: tile.iconSource === ""
                text: tile.icon
                font.family: tile.iconFont
                font.pixelSize: Math.round(knob.width * 0.45)
                color: tile._knobLit ? tile.c["BG_DEEP"] : tile.c["FG_MUTED"]
                Behavior on color { ColorAnimation { duration: Style.animFast } }
            }

            Image {
                anchors.centerIn: parent
                visible: tile.iconSource !== ""
                source: tile.iconSource
                sourceSize { width: 48; height: 48 }
                width: Math.round(knob.width * 0.65)
                height: width
                fillMode: Image.PreserveAspectFit
                smooth: true
                asynchronous: true

                layer.enabled: true
                layer.effect: MultiEffect {
                    brightness: 1.0
                    colorization: 1.0
                    colorizationColor: tile._knobLit ? tile.c["BG_DEEP"] : tile.c["FG_MUTED"]
                    Behavior on colorizationColor { ColorAnimation { duration: Style.animFast } }
                }
            }

            MouseArea {
                id: knobArea
                anchors.fill: parent
                enabled: !tile._compact
                cursorShape: tile.knobLocked ? Qt.ArrowCursor : Qt.PointingHandCursor
                onClicked: if (!tile.knobLocked) tile.switched()
            }
        }

        Column {
            anchors {
                left: parent.left
                leftMargin: tile._compact ? 16 : knob.width + tile._inset + 10
                right: tile._compact ? headerSwitch.left
                                     : (chevron.visible ? chevron.left : parent.right)
                rightMargin: 10
                verticalCenter: parent.verticalCenter
            }
            spacing: 0

            Behavior on anchors.leftMargin {
                NumberAnimation { duration: tile.animationDuration; easing.type: Easing.OutCubic }
            }

            Text {
                width: parent.width
                text: tile.title
                elide: Text.ElideRight
                font.pixelSize: 14
                font.bold: true
                color: tile.c["FG"]
            }
            Text {
                width: parent.width
                text: tile.subtitle
                visible: text !== ""
                elide: Text.ElideRight
                font.pixelSize: 12
                color: tile.c["FG_MUTED"]
            }
        }

        Text {
            id: chevron
            visible: tile.expandable && !tile._compact
            anchors { right: parent.right; rightMargin: 14; verticalCenter: parent.verticalCenter }
            text: Icons.glyph("chevron-right-md")     // nf-md-chevron_right
            font.family: tile.iconFont
            font.pixelSize: 16
            color: tile.c["FG_MUTED"]
        }

        ToggleSwitch {
            id: headerSwitch
            anchors { right: parent.right; rightMargin: 16; verticalCenter: parent.verticalCenter }
            checked: tile.active
            onToggled: tile.switched()

            opacity: tile._compact ? 1 : 0
            visible: opacity > 0
            Behavior on opacity { NumberAnimation { duration: tile.animationDuration / 2 } }
        }
    }
}

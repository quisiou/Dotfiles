/* quickshell/shell/widgets/components/control/pages/system/tiles/PowerTile.qml */


pragma ComponentBehavior: Bound

import QtQuick
import qs.singletons.theme
import qs.singletons.services
import qs.widgets.components.control.pages.system.controls

QuickTile {
    id: tile
    icon: Icons.glyph("power")
    title: "Power mode"
    subtitle: PowerProfileService.label
    active: !PowerProfileService.balanced
    expandable: true
    hideHeaderWhenExpanded: true
    onSwitched: PowerProfileService.cycle()     // knob still cycles quickly

    // Picker geometry: the current mode stays exactly where the tile was
    readonly property real _pad: 6
    readonly property real _gap: 4
    readonly property int  _count: PowerProfileService.modes.length
    readonly property int  _balancedIndex: PowerProfileService.modes.findIndex(
                               m => m.profile === "balanced")
    readonly property int  _index: _balancedIndex >= 0 ? _balancedIndex
                                        : Math.floor(_count / 2)
    readonly property real _homeY: row * (tile.grid.blockHeight + tile.grid.spacing)
    readonly property real _p: expandedHeight > collapsedHeight
        ? Math.max(0, Math.min(1, (height - collapsedHeight) / (expandedHeight - collapsedHeight)))
        : 0

    cornerRadius: collapsedHeight / 2 + _pad
    scrimRadius: 16                             // keep the backdrop's quickGrid corners
    detailsTop: 0                               // rows start at the very top

    expandedX: column * (tile.grid.blockWidth + tile.grid.spacing)
    expandedWidth: tile.grid.blockWidth
    expandedHeight: _count * collapsedHeight + (_count - 1) * _gap + 2 * _pad
    expandedY: Math.max(0, Math.min(tile.grid.height - expandedHeight,
                   _homeY - _pad - _index * (collapsedHeight + _gap)))

    details: Item {
        anchors.fill: parent

        Column {
            anchors { fill: parent; margins: tile._pad }
            spacing: tile._gap

            Repeater {
                model: PowerProfileService.modes

                delegate: Item {
                    id: opt
                    required property var modelData
                    required property int index
                    readonly property bool selected: modelData.profile === PowerProfileService.current

                    width: parent.width
                    height: tile.collapsedHeight

                    readonly property real _slotY: tile.y + tile._pad
                        + index * (tile.collapsedHeight + tile._gap)

                    transform: Translate {
                        y: opt.selected ? (1 - tile._p) * (tile._homeY - opt._slotY) : 0
                    }

                    Rectangle {
                        anchors.fill: parent
                        radius: height / 2
                        color: opt.selected ? tile.c["BG_ACTIVE"]
                             : optHover.hovered ? Qt.alpha(tile.c["BG_ACTIVE"], 0.5)
                             : "transparent"
                        Behavior on color { ColorAnimation { duration: 120 } }
                    }

                    HoverHandler { id: optHover }

                    Rectangle {
                        id: optKnob
                        height: opt.height - 2 * tile._inset
                        width: height
                        radius: width / 2
                        anchors { left: parent.left; leftMargin: tile._inset; verticalCenter: parent.verticalCenter }
                        color: opt.selected ? tile.c["ACCENT_LOW"] : tile.c["BG_SELECTED"]
                        Behavior on color { ColorAnimation { duration: 150 } }

                        Text {
                            anchors.centerIn: parent
                            text: Icons.glyph("power-" + opt.modelData.key)
                            font.family: tile.iconFont
                            font.pixelSize: Math.round(optKnob.width * 0.45)
                            color: opt.selected ? tile.c["BG_DEEP"] : tile.c["FG_MUTED"]
                        }
                    }

                    Column {
                        anchors {
                            left: optKnob.right; leftMargin: 10
                            right: optCheck.left; rightMargin: 10
                            verticalCenter: parent.verticalCenter
                        }
                        spacing: 0
                        Text {
                            width: parent.width
                            text: opt.modelData.label
                            elide: Text.ElideRight
                            font.pixelSize: 14
                            font.bold: true
                            color: tile.c["FG"]
                        }
                        Text {
                            width: parent.width
                            text: opt.modelData.hint
                            elide: Text.ElideRight
                            font.pixelSize: 12
                            color: tile.c["FG_MUTED"]
                        }
                    }

                    Text {
                        id: optCheck
                        visible: opt.selected
                        anchors { right: parent.right; rightMargin: 16; verticalCenter: parent.verticalCenter }
                        text: Icons.glyph("check-md")         // nf-md-check
                        font.family: tile.iconFont
                        font.pixelSize: 18
                        color: tile.c["ACCENT_LOW"]
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            PowerProfileService.setProfile(opt.modelData.profile)
                            tile.collapse()
                        }
                    }
                }
            }
        }
    }
}

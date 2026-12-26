/* quickshell/shell/widgets/components/osd/WorkspaceOSD.qml */


pragma ComponentBehavior: Bound

import QtQuick
import qs.singletons.services
import qs.singletons.theme

Item {
    id: workspaceOsd
    property real horizontalPadding: 20
    property real barHeight: 32          // same as the collapsed clock (panel's lipHeight)

        readonly property int _radius: 15
    readonly property int _spacing: 10
    readonly property int _animDuration: 200   // must match MorphingContainer

    function _slotWidth(state) {
        if (!state?.visible) return 0
        return (state.active ? _radius * 3 : _radius) + _spacing
    }

    // Final width, not the animating one, so the pill animates once to its target
    implicitWidth: WorkspaceService.states.reduce((sum, s) => sum + _slotWidth(s), 0)
                   - _spacing + horizontalPadding * 2
    implicitHeight: barHeight

    Row {
        anchors.centerIn: parent

        Repeater {
            model: WorkspaceService.count   // a fixed number, so dots are never recreated

            Item {
                id: slot
                required property int index
                readonly property var state: WorkspaceService.states[index]

                width: workspaceOsd._slotWidth(state)
                height: workspaceOsd._radius

                Behavior on width { NumberAnimation {
                    duration: workspaceOsd._animDuration
                    easing.type: Easing.InOutCubic   // same curve as the pill
                }}

                Rectangle {
                    id: dot
                    anchors.centerIn: parent
                    anchors.alignWhenCentered: false
                    width: Math.max(0, slot.width - workspaceOsd._spacing)
                    height: Math.min(workspaceOsd._radius, width)
                    radius: Math.min(width, height) / 2
                    visible: width > 0
                    color: WorkspaceService.colorFor(slot.state?.active ?? false,
                                                     slot.state?.exists ?? false)
                    border.color: Colors.map["FG"]
                    border.width: mouse.containsMouse ? 2 : 0

                    Behavior on color { ColorAnimation { duration: workspaceOsd._animDuration } }

                    MouseArea {
                        id: mouse
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        hoverEnabled: true
                        onClicked: WorkspaceService.activate(slot.index + 1)
                    }
                }
            }
        }
    }
}

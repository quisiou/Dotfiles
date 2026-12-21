/* quickshell/shell/widgets/components/control/pages/system/controls/PillBlock.qml */


pragma ComponentBehavior: Bound

import QtQuick
import qs.singletons.theme
import "../../../../../base"

// A GridBlock that collapses as a capsule and morphs into a normal block when expanded.
// `details` holds the expanded content, shown under the header.
GridBlock {
    id: pill

    readonly property var c: Colors.map
    readonly property string iconFont: Icons.font
    property alias details: detailsArea.data
    property real detailsTop: collapsedHeight

    cornerRadius: 16
    expandInset: 0                      // cover the whole quickGrid, not quickGrid minus spacing
    scrimRadius: cornerRadius

    radius: expanded ? cornerRadius : collapsedHeight / 2
    Behavior on radius {
        enabled: pill._animate
        NumberAnimation { duration: pill.animationDuration; easing.type: Easing.OutCubic }
    }

    border.width: 1
    border.color: Qt.tint(c["BG_FOCUSED"], Qt.alpha(c["FG"], 0.07))

    color: (!expanded && hover.hovered) ? c["BG_ACTIVE"] : c["BG_FOCUSED"]
    Behavior on color { ColorAnimation { duration: 120 } }

    HoverHandler { id: hover }

    // Clicks in the expanded body must not fall through to the scrim
    MouseArea {
        anchors { fill: parent; topMargin: pill.detailsTop }
        enabled: pill.expanded
    }

    Item {
        id: detailsArea
        anchors { fill: parent; topMargin: pill.detailsTop }
        opacity: pill.expanded ? 1 : 0
        visible: opacity > 0
        Behavior on opacity { NumberAnimation { duration: pill.animationDuration / 2 } }
    }
}

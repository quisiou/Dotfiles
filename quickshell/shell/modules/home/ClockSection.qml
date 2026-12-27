/* quickshell/shell/modules/home/ClockSection.qml */


import Quickshell
import QtQuick
import qs.core.config
import qs.core.theme
import qs.common

Item {
    id: root

    property bool expanded: false
    property real clockPixelSize: 16
    property real expandedScale: 1.6
    property real gap: 2                       // clock <-> date when expanded
    property bool animate: true

    // Stable targets: depend only on `expanded`, never on animated values.
    // HomeView sizes itself from these.
    readonly property real expandedWidth:  clock.implicitWidth * expandedScale
    readonly property real expandedHeight: clock.implicitHeight * expandedScale
                                        + gap + dateText.implicitHeight
    readonly property real targetWidth:  clock.implicitWidth * (expanded ? expandedScale : 1)
    readonly property real targetHeight: clock.implicitHeight * (expanded ? expandedScale : 1)
                                         + (expanded ? gap + dateText.implicitHeight : 0)

    // Animated progress 0..1: the only animated thing, drives every visual below
    property real t: expanded ? 1 : 0
    Behavior on t { enabled: root.animate; NumberAnimation { duration: Style.animNormal; easing.type: Easing.InOutCubic } }
    readonly property real _s: 1 + (expandedScale - 1) * t

    // Live size: what the parent centers and what the click area follows
    implicitWidth:  clock.implicitWidth * _s
    implicitHeight: clock.implicitHeight * _s + t * (gap + dateText.implicitHeight)
    width:  implicitWidth
    height: implicitHeight

    SystemClock {
        id: today
        precision: SystemClock.Minutes
    }

    ClockText {
        id: clock
        pixelSize: root.clockPixelSize
        anchors.horizontalCenter: parent.horizontalCenter
        y: implicitHeight * (root._s - 1) / 2     // keeps the scaled glyphs' top edge at y = 0
        scale: root._s                            // grows from its center
    }

    Text {
        id: dateText
        anchors.horizontalCenter: parent.horizontalCenter
        y: clock.implicitHeight * root._s + root.gap * root.t
        visible: root.t > 0
        opacity: root.t
        text: Qt.formatDate(today.date, Config.clock.dateFormat)
        color: Colors.map["FG_MUTED"]
        font.pixelSize: 11
    }
}

/* quickshell/shell/widgets/components/control/pages/system/controls/ListBar.qml */


pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import qs.singletons.theme

// Scroll bar with the same look as the clipboard and notification lists, but always
// visible while the content overflows (not only while scrolling)
ScrollBar {
    id: bar

    readonly property real thickness: 9
    readonly property bool shown: size < 1.0

    policy: ScrollBar.AlwaysOn
    implicitWidth: thickness

    contentItem: Rectangle {
        implicitWidth: bar.thickness
        radius: width / 2
        color: bar.pressed ? Colors.map["ACCENT_LOW"]
             : bar.hovered ? Qt.alpha(Colors.map["FG"], 0.60)
             : Qt.alpha(Colors.map["FG"], 0.38)
        opacity: bar.shown ? 1 : 0

        Behavior on color   { ColorAnimation  { duration: 150; easing.type: Easing.InOutCubic } }
        Behavior on opacity { NumberAnimation { duration: 200; easing.type: Easing.InOutCubic } }
    }

    background: Rectangle {
        implicitWidth: bar.thickness
        radius: width / 2
        color: Qt.alpha(Colors.map["FG"], 0.06)
        opacity: bar.shown ? 1 : 0

        Behavior on opacity { NumberAnimation { duration: 200; easing.type: Easing.InOutCubic } }
    }
}

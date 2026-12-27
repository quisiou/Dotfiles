/* quickshell/shell/modules/control/pages/system/controls/ToggleSwitch.qml */


pragma ComponentBehavior: Bound

import QtQuick
import qs.core.theme

// Classic pill switch (Android/Ubuntu style)
Item {
    id: sw

    property bool checked: false
    signal toggled()

    readonly property var c: Colors.map

    implicitWidth: 46
    implicitHeight: 26
    width: implicitWidth
    height: implicitHeight

    Rectangle {
        anchors.fill: parent
        radius: height / 2
        color: sw.checked ? sw.c["ACCENT_LOW"] : sw.c["BG_SELECTED"]
        Behavior on color { ColorAnimation { duration: Style.animFast } }
    }

    Rectangle {
        width: sw.height - 6
        height: width
        radius: width / 2
        y: 3
        x: sw.checked ? sw.width - width - 3 : 3
        color: sw.checked ? sw.c["BG_DEEP"] : sw.c["FG_MUTED"]

        Behavior on x { NumberAnimation { duration: Style.animFast; easing.type: Easing.OutCubic } }
        Behavior on color { ColorAnimation { duration: Style.animFast } }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: sw.toggled()
    }
}

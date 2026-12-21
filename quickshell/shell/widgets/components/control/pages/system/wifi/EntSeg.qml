/* quickshell/shell/widgets/components/control/pages/system/wifi/EntSeg.qml */


pragma ComponentBehavior: Bound

import QtQuick
import qs.singletons.theme

// Segmented control. options: [[value, label], ...]
Rectangle {
    id: seg

    property var options: []
    property string current: ""
    signal picked(string value)

    readonly property var c: Colors.map

    implicitHeight: 34
    radius: 17
    color: c["BG_DEEP"]
    border.width: 1
    border.color: Qt.tint(c["BG_FOCUSED"], Qt.alpha(c["FG"], 0.07))

    Row {
        anchors { fill: parent; margins: 3 }
        spacing: 2

        Repeater {
            model: seg.options

            delegate: Rectangle {
                id: opt
                required property var modelData
                readonly property bool on: modelData[0] === seg.current

                width: (seg.width - 6 - (seg.options.length - 1) * 2) / seg.options.length
                height: parent.height
                radius: 14
                color: on ? seg.c["ACCENT_LOW"] : "transparent"

                Text {
                    anchors.centerIn: parent
                    text: opt.modelData[1]
                    font.pixelSize: 12
                    color: opt.on ? seg.c["BG_DEEP"] : seg.c["FG_MUTED"]
                }
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: seg.picked(opt.modelData[0])
                }
            }
        }
    }
}

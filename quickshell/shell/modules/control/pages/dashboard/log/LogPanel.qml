/* quickshell/shell/modules/control/pages/dashboard/log/LogPanel.qml */


pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import qs.core.theme
import qs.common

// Frame of the clipboard / notification logs: header with title, count and a clear button,
// the list of cards (standard scroll bar) and a big ghost icon while it is empty.
// The cards are whatever `delegate` says; they should be `cardWidth` wide.
Rectangle {
    id: root

    // Global UI size factor: 1 = default size, 0.8 = 80%, etc.
    // Scales fonts, icons, paddings, spacings and radii. Independent of the item's size.
    property real uiScale: 1
    function s(v) { return Math.round(v * uiScale) }

    property real padding: s(12)
    property string title: ""
    property int count: 0
    property string emptyIcon: ""          // Icons.glyph name of the ghost icon
    property alias model: list.model
    property alias delegate: list.delegate

    readonly property real cardWidth: list.width - list._gutter

    signal toggleRequested()               // click on the header
    signal clearRequested()                // click on the clear button

    clip: true
    color: "transparent"
    radius: s(12)

    Glass {
        anchors.fill: parent
        radius: root.radius
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: root.padding
        spacing: root.s(8)

        Rectangle {
            id: header
            Layout.fillWidth: true
            implicitHeight: headerRow.implicitHeight + root.s(12)
            radius: root.s(8)
            color: "transparent"

            // Declared before the content so the clear button's MouseArea stays on top.
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: root.toggleRequested()
            }

            RowLayout {
                id: headerRow
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                anchors.leftMargin: root.s(8)
                anchors.rightMargin: root.s(8)
                spacing: 10

                Text {
                    text: root.title
                    font.pixelSize: root.s(14)
                    font.bold: true
                    color: Colors.map["FG"]
                }
                Text {
                    text: root.count
                    font.pixelSize: root.s(12)
                    color: Colors.map["FG_MUTED"]
                }
                Item { Layout.fillWidth: true }

                Rectangle {
                    Layout.leftMargin: root.s(6)
                    Layout.preferredWidth: root.s(18)
                    Layout.preferredHeight: root.s(18)
                    radius: root.s(4)
                    color: clearArea.containsMouse ? Colors.map["ACCENT_LOW"] : "transparent"

                    Behavior on color { ColorAnimation { duration: Style.animFast; easing.type: Easing.InOutCubic } }

                    Text {
                        anchors.centerIn: parent
                        text: Icons.glyph("clear-all")
                        font.pixelSize: root.s(13)
                        color: clearArea.containsMouse ? Colors.map["BG"] : Colors.map["FG_MUTED"]

                        Behavior on color { ColorAnimation { duration: Style.animFast; easing.type: Easing.InOutCubic } }
                    }

                    MouseArea {
                        id: clearArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.clearRequested()
                    }
                }
            }
        }

        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true

            ListView {
                id: list
                // runs to the edge of the panel, so the scroll bar sits edgeGap from it
                anchors { fill: parent; rightMargin: -root.padding }
                clip: true
                spacing: root.s(6)
                boundsBehavior: Flickable.StopAtBounds

                readonly property int _animDuration: Style.animNormal
                readonly property real _gutter: bar.gutter

                ScrollBar.vertical: ListBar { id: bar; autoHide: true; thickness: root.s(9); edgeGap: root.s(8); rowGap: root.s(13) }

                add: Transition { NumberAnimation {
                    duration: list._animDuration
                    easing.type: Easing.OutCubic
                    properties: "y"
                } }
                remove: Transition {
                    ParallelAnimation {
                        NumberAnimation {
                            property: "x"
                            to: list.width
                            duration: Style.animNormal
                            easing.type: Easing.InCubic
                        }
                        NumberAnimation {
                            property: "opacity"
                            to: 0
                            duration: Style.animNormal
                        }
                    }
                }
                displaced: Transition {
                    NumberAnimation {
                        properties: "y"
                        duration: Style.animNormal
                        easing.type: Easing.OutCubic
                    }
                }
                move: Transition {
                    NumberAnimation {
                        properties: "y"
                        duration: list._animDuration
                        easing.type: Easing.OutCubic
                    }
                }
            }

            Text {
                anchors.centerIn: parent
                opacity: root.count === 0
                visible: opacity > 0
                text: Icons.glyph(root.emptyIcon)
                font.pixelSize: root.s(100)
                color: Colors.map["FG_GHOST"]

                Behavior on opacity { NumberAnimation { duration: Style.animNormal; easing.type: Easing.InOutCubic } }
            }
        }
    }
}

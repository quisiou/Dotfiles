/* quickshell/shell/modules/control/pages/dashboard/log/LogCard.qml */


pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.core.theme
import qs.common

// One entry of a log:
//
//   [leading]  label ........................ time  [x]
//              title                (optional, bold)
//              text                 (optional, wrapped, `maxLines` lines at most)
//              <anything declared inside the card goes below>
Rectangle {
    id: card

    property real uiScale: 1
    function s(v) { return Math.round(v * uiScale) }

    property string label: ""
    property string time: ""
    property string title: ""
    property string text: ""
    property int wrapMode: Text.WordWrap
    property int maxLines: 2
    property color textColor: Colors.map["FG_LIGHT"]
    property Component leading: null           // item to the left of everything (e.g. the app icon)
    default property alias extra: content.data

    signal clicked()
    signal closeRequested()

    // Hot while hovered, but not while the pointer is over the close button
    readonly property bool hot: area.containsMouse && !closeArea.containsMouse

    height: row.implicitHeight + s(16)
    radius: s(8)

    // Resting: dark glass. Hover: blue glass. Pressed: a bit stronger.
    color: area.pressed ? Qt.alpha(Colors.map["ACCENT"], 0.40)
         : hot ? Qt.alpha(Colors.map["ACCENT"], 0.30)
         : Qt.alpha(Colors.map["FG"], 0.07)

    Behavior on color { ColorAnimation { duration: Style.animFast; easing.type: Easing.InOutCubic } }

    // Glass finish on top of the color: tint, top highlight, hairline border.
    // Its strength rises on hover, so the highlight and the border brighten too.
    Glass {
        anchors.fill: parent
        radius: card.radius
        tint: card.hot ? 1.8 : 1.3

        Behavior on tint { NumberAnimation { duration: Style.animFast; easing.type: Easing.InOutCubic } }
    }

    MouseArea {
        id: area
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        hoverEnabled: true
        onClicked: card.clicked()
    }

    RowLayout {
        id: row
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        anchors.margins: card.s(8)
        spacing: card.s(8)

        Loader {
            Layout.alignment: Qt.AlignTop
            visible: item !== null
            sourceComponent: card.leading
        }

        ColumnLayout {
            id: content
            Layout.fillWidth: true
            spacing: 1

            RowLayout {
                Layout.fillWidth: true
                spacing: card.s(6)

                Text {
                    Layout.fillWidth: true
                    text: card.label
                    elide: Text.ElideRight
                    font.pixelSize: card.s(11)
                    color: Colors.map["FG_MUTED"]
                }

                Text {
                    visible: card.time !== ""
                    text: card.time
                    font.pixelSize: card.s(11)
                    color: Colors.map["FG_MUTED"]
                }

                Rectangle {
                    Layout.preferredWidth: card.s(18)
                    Layout.preferredHeight: card.s(18)
                    radius: card.s(4)
                    color: closeArea.containsMouse ? Colors.map["ACCENT_LOW"] : "transparent"

                    Behavior on color { ColorAnimation { duration: Style.animFast; easing.type: Easing.InOutCubic } }

                    Text {
                        anchors.centerIn: parent
                        text: Icons.glyph("close")
                        font.pixelSize: card.s(11)
                        color: closeArea.containsMouse ? Colors.map["BG"] : Colors.map["FG_MUTED"]

                        Behavior on color { ColorAnimation { duration: Style.animFast; easing.type: Easing.InOutCubic } }
                    }

                    MouseArea {
                        id: closeArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: card.closeRequested()
                    }
                }
            }

            Text {
                Layout.fillWidth: true
                visible: text !== ""
                text: card.title
                elide: Text.ElideRight
                font.pixelSize: card.s(13)
                font.bold: true
                color: Colors.map["FG"]
            }

            Text {
                Layout.fillWidth: true
                visible: text !== ""
                text: card.text
                wrapMode: card.wrapMode
                maximumLineCount: card.maxLines
                elide: Text.ElideRight
                font.pixelSize: card.s(12)
                color: card.textColor
            }
        }
    }
}

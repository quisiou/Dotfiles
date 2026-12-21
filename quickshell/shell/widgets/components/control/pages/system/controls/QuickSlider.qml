/* quickshell/shell/widgets/components/control/pages/system/controls/QuickSlider.qml */


pragma ComponentBehavior: Bound

import QtQuick
import qs.singletons.theme

// Pill slider. The fill always covers at least the icon circle.
// Icon -> iconClicked(), drag anywhere -> moved(v), chevron -> expand.
// Expanded: the slider moves inside the block, on its own track.
PillBlock {
    id: slider

    columnSpan: 2
    rowSpan: 3

    property string icon: ""
    property real value: 0              // 0..1
    property bool dimmed: false         // e.g. muted
    property bool expandable: false

    signal moved(real value)
    signal iconClicked()

    readonly property bool _compact: expandable && expanded
    property real _pad: _compact ? 8 : 0
    Behavior on _pad { NumberAnimation { duration: slider.animationDuration; easing.type: Easing.OutCubic } }

    detailsTop: collapsedHeight + 16    // header + its padding

    Item {
        id: sliderHeader
        x: slider._pad
        y: slider._pad
        width: slider.width - 2 * slider._pad
        height: slider.collapsedHeight

        readonly property real span: Math.max(1, width - height)

        function setFromX(x) {
            slider.moved(Math.max(0, Math.min(1, (x - height / 2) / span)))
        }

        Rectangle {                     // track, only visible while expanded
            anchors.fill: parent
            radius: height / 2
            color: slider.c["BG_SELECTED"]
            opacity: slider._compact ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: slider.animationDuration / 2 } }
        }

        Rectangle {                     // fill
            height: parent.height
            width: parent.height + Math.max(0, Math.min(1, slider.value)) * sliderHeader.span
            radius: height / 2
            color: slider.dimmed ? Qt.alpha(slider.c["ACCENT_LOW"], 0.35) : slider.c["ACCENT_LOW"]
            Behavior on color { ColorAnimation { duration: 150 } }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onPressed: mouse => sliderHeader.setFromX(mouse.x)
            onPositionChanged: mouse => { if (pressed) sliderHeader.setFromX(mouse.x) }
        }

        Item {                          // icon, above the drag area
            width: sliderHeader.height
            height: sliderHeader.height

            Text {
                anchors.centerIn: parent
                text: slider.icon
                font.family: slider.iconFont
                font.pixelSize: Math.round(sliderHeader.height * 0.4)
                color: slider.c["BG_DEEP"]
            }
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: slider.iconClicked()
            }
        }

        Text {                          // percentage, while expanded
            anchors { right: chevronButton.left; verticalCenter: parent.verticalCenter }
            opacity: slider._compact ? 1 : 0
            visible: opacity > 0
            text: Math.round(slider.value * 100) + "%"
            font.pixelSize: 12
            color: slider.c["FG_MUTED"]
            Behavior on opacity { NumberAnimation { duration: slider.animationDuration / 2 } }
        }

        Item {                          // chevron button
            id: chevronButton
            visible: slider.expandable
            width: sliderHeader.height
            height: sliderHeader.height
            anchors.right: parent.right

            Text {
                anchors.centerIn: parent
                text: Icons.glyph("chevron-right-md")
                font.family: slider.iconFont
                font.pixelSize: 16
                color: slider.c["FG_MUTED"]
                rotation: slider.expanded ? 90 : 0
                Behavior on rotation { NumberAnimation { duration: slider.animationDuration; easing.type: Easing.OutCubic } }
            }
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: slider.toggle()
            }
        }
    }
}

/* quickshell/shell/common/ListBar.qml */


import QtQuick
import QtQuick.Controls
import qs.core.theme

// The shell's scroll bar: thin pill, accent while dragged. Attach it with
// `ScrollBar.vertical: ListBar { id: bar }` and size the rows with `list.width - bar.gutter`.
//
//   autoHide: false -> visible whenever the content overflows (lists you browse)
//   autoHide: true  -> only while scrolling / hovered (long pages)
//
// Geometry, the same everywhere:  |  rows  <rowGap>  [bar]  <edgeGap> |  (edge of the list)
//   gutter = what the rows give up on the right
//   endInset = space kept free at both ends of the track (rounded corners)
ScrollBar {
    id: bar

    property real thickness: 9
    property real edgeGap: 8
    property real rowGap: 13           // visible gap row -> bar (rows that inset themselves by 8, like ListRow, pass 5)
    property real endInset: 0
    property real handleInset: 2       // handle sits this far inside the track, on every side
    property bool autoHide: false

    readonly property real gutter: edgeGap + thickness + rowGap
    readonly property bool shown: size < 1.0 && (!autoHide || active)

    policy: autoHide ? ScrollBar.AsNeeded : ScrollBar.AlwaysOn
    implicitWidth: thickness + edgeGap

    // Padding moves the handle, the insets move the track behind it
    leftPadding: handleInset;                    rightPadding: edgeGap + handleInset
    topPadding: endInset + handleInset;          bottomPadding: endInset + handleInset
    topInset: endInset;      bottomInset: endInset;      rightInset: edgeGap

    contentItem: Rectangle {
        implicitWidth: bar.thickness
        radius: width / 2
        color: bar.pressed ? Colors.map["ACCENT_LOW"]
             : bar.hovered ? Qt.alpha(Colors.map["FG"], 0.60)
             : Qt.alpha(Colors.map["FG"], 0.38)
        opacity: bar.shown ? 1 : 0

        Behavior on color   { ColorAnimation  { duration: Style.animFast; easing.type: Easing.InOutCubic } }
        Behavior on opacity { NumberAnimation { duration: Style.animNormal; easing.type: Easing.InOutCubic } }
    }

    background: Rectangle {
        implicitWidth: bar.thickness
        radius: width / 2
        color: Qt.alpha(Colors.map["FG"], 0.06)
        opacity: bar.shown ? 1 : 0

        Behavior on opacity { NumberAnimation { duration: Style.animNormal; easing.type: Easing.InOutCubic } }
    }
}

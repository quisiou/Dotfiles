/* quickshell/shell/widgets/components/control/pages/dashboard/systeminfo/SystemInfoRail.qml */


import QtQuick
import QtQuick.Layouts
import qs.singletons.theme

// ── Rotated group label on the left edge ──
Item {
    id: rail

    property real k: 1
    property real w: 0
    property real cellH: 0
    property real gap: 0
    property string label: ""
    property int gridRow: 0
    property int rows: 1

    Layout.row: gridRow
    Layout.column: 0
    Layout.rowSpan: rows
    Layout.fillWidth: false
    Layout.fillHeight: false
    Layout.preferredWidth: rail.w
    Layout.preferredHeight: rail.cellH * rows + rail.gap * (rows - 1)

    Text {
        anchors.centerIn: parent
        rotation: -90
        text: parent.label.toUpperCase()
        font.pixelSize: Math.round(9 * rail.k)
        font.letterSpacing: 1.2 * rail.k
        color: Colors.map["FG_MUTED"]
    }
}

/* quickshell/shell/widgets/components/control/pages/system/controls/Spinner.qml */


pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Shapes

// Ring spinner: a spinning arc whose length breathes, like the Windows 11 one
Item {
    id: sp

    property bool running: true
    property color color: "white"
    property real thickness: 2

    implicitWidth: 16
    implicitHeight: 16

    Shape {
        anchors.fill: parent
        layer.enabled: true                 // antialiasing
        layer.samples: 4

        ShapePath {
            strokeColor: sp.color
            strokeWidth: sp.thickness
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap

            PathAngleArc {
                id: arc
                centerX: sp.width / 2
                centerY: sp.height / 2
                radiusX: (sp.width - sp.thickness) / 2
                radiusY: (sp.height - sp.thickness) / 2
                startAngle: -90
                sweepAngle: 40
            }
        }
    }

    NumberAnimation {                       // the whole arc turns
        target: arc; property: "startAngle"
        from: -90; to: 270
        duration: 1200
        loops: Animation.Infinite
        running: sp.running && sp.visible
    }

    SequentialAnimation {                   // the arc grows, then shrinks
        loops: Animation.Infinite
        running: sp.running && sp.visible
        NumberAnimation { target: arc; property: "sweepAngle"; from: 40; to: 260; duration: 600; easing.type: Easing.InOutQuad }
        NumberAnimation { target: arc; property: "sweepAngle"; from: 260; to: 40; duration: 600; easing.type: Easing.InOutQuad }
    }
}

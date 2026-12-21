/* quickshell/shell/widgets/base/Icon.qml */


pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import qs.singletons.theme

// One icon: an SVG from icons/ or a Nerd Font glyph from Icons.
//   Icon { svg: "brightness"; size: 24 }
//   Icon { svg: "network-wired"; size: 22; tinted: true; color: Colors.map["FG"] }
//   Icon { glyph: "play"; size: 30; color: Colors.map["FG"] }
Item {
    id: root

    property string svg:   ""           // file name in icons/, without ".svg"
    property string glyph: ""           // key in Icons
    property real   size:  24
    property color  color: Colors.map["FG"]
    property bool   tinted: false       // SVG only: recolor the image with `color`
    property int    colorDuration: 0    // ms, 0 = no animation on colour changes
    property bool   asynchronous: true
    property int    rasterSize: 48      // SVG is rendered at this size, then scaled
    property string fontFamily: Icons.font

    implicitWidth:  size
    implicitHeight: size

    Image {
        anchors.fill: parent
        visible: root.svg !== ""
        source: root.svg !== "" ? Icons.svg(root.svg) : ""
        sourceSize: Qt.size(root.rasterSize, root.rasterSize)
        fillMode: Image.PreserveAspectFit
        smooth: true
        asynchronous: root.asynchronous

        layer.enabled: root.tinted
        layer.effect: MultiEffect {
            brightness: 1.0
            colorization: 1.0
            colorizationColor: root.color
            Behavior on colorizationColor {
                enabled: root.colorDuration > 0
                ColorAnimation { duration: root.colorDuration }
            }
        }
    }

    Text {
        anchors.centerIn: parent
        visible: root.glyph !== ""
        text: root.glyph !== "" ? Icons.glyph(root.glyph) : ""
        font.family: root.fontFamily
        font.pixelSize: root.size
        color: root.color
        Behavior on color {
            enabled: root.colorDuration > 0
            ColorAnimation { duration: root.colorDuration }
        }
    }
}

/* quickshell/shell/widgets/components/default/modules/MediaModule.qml */


import QtQuick
import Quickshell.Widgets
import qs.singletons.theme
import qs.singletons.services
import qs.widgets.base

Row {
    id: root
    spacing: 8
    clip: true

    property real textMaxWidth: 90
    property bool live: true            // false while the module can't be seen

    Text {
        text: Icons.glyph("album-placeholder")
        font.pixelSize: 32
        color: Colors.map["FG_MUTED"]
        visible: !MediaService.hasPlayer
        anchors.verticalCenter: parent.verticalCenter
    }

    ClippingRectangle {
        id: albumArtMask
        width: 32
        height: 32
        radius: width / 2
        color: "transparent"
        anchors.verticalCenter: parent.verticalCenter
        visible: MediaService.hasPlayer

        Image {
            id: albumArt
            anchors.fill: parent
            source: MediaService.artUrl
            sourceSize.width: 48
            sourceSize.height: 48
            fillMode: Image.PreserveAspectCrop   // fills the circle, no letterboxing gaps
            asynchronous: true

            property real currentRotation: 0
            rotation: currentRotation

            FrameAnimation {
                running: root.live && MediaService.hasPlayer && MediaService.isPlaying
                onTriggered: albumArt.currentRotation = (albumArt.currentRotation + frameTime * 60) % 360
            }
        }

        // the "donut hole" in the middle
        Rectangle {
            width: parent.width * 0.25
            height: width
            radius: width / 2
            anchors.centerIn: parent
            color: Colors.map["BG"]   // match whatever sits behind this widget
            border.color: Colors.map["FG_MUTED"]
            border.width: 1
            visible: MediaService.hasPlayer
        }
    }

    Column {
        width: root.textMaxWidth
        anchors.verticalCenter: parent.verticalCenter
        spacing: 1

        Marquee {
            width: parent.width - 10
            running: root.live
            text: MediaService.title || "Idle"
            color: Colors.map["FG"]
            font.bold: true
            font.pixelSize: 11
        }

        Text {
            width: parent.width
            text: MediaService.artist || "No media playing"
            color: Colors.map["FG_MUTED"]
            font.pixelSize: 10
            maximumLineCount: 1
            elide: Text.ElideRight
        }
    }
}

/* quickshell/shell/widgets/components/control/pages/media/MediaPage.qml */

import QtQuick
import qs.singletons.services

Item {
    id: root

    property string visualizerShape: "rect"
    property bool open: false           // the page is kept alive while not shown

    implicitWidth: 320
    implicitHeight: contentRow.implicitHeight

    anchors.fill: parent
    clip: true

    Keys.onSpacePressed: MediaService.toggle()

    // Called when opening a page
    function refresh() {
        open = true
        MediaService.tracking = true
        player.syncPosition()
    }

    // Called after completely switching to another page (animation finished)
    function leave() {
        open = false
        MediaService.tracking = false
    }

    Row {
        id: contentRow
        anchors.centerIn: parent
        spacing: 50

        MediaVisualizer {
            id: visualizer
            anchors.verticalCenter: parent.verticalCenter
            open: root.open
            shape: root.visualizerShape
        }

        MediaNowPlaying {
            id: player
            anchors.verticalCenter: parent.verticalCenter
            open: root.open
            maxWidth: Math.max(150, root.width - visualizer.width - contentRow.spacing - 24)
        }
    }
}

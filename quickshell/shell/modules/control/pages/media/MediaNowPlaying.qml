/* quickshell/shell/modules/control/pages/media/MediaNowPlaying.qml */


import QtQuick
import QtQuick.Layouts
import qs.core.theme
import qs.core.services
import qs.common

// Title, artist, progress bar and transport buttons
ColumnLayout {
    id: root

    property bool open: false             // the page is on screen

    // the page tells us how much room is left next to the visualizer
    property real maxWidth: 150
    width: Math.min(implicitWidth, maxWidth)

    spacing: 20

    ColumnLayout {
        id: textInfoColumn
        Layout.fillWidth: true
        spacing: 6

        Marquee {
            Layout.fillWidth: true
            running: root.open
            text: MediaService.title || "Idle"
            color: Colors.map["ACCENT_LOW"]
            font.pixelSize: 17
            font.bold: true
            centerWhenFits: true
        }

        Text {
            id: artistText
            Layout.fillWidth: true
            text: MediaService.artist || "No media playing"
            color: Colors.map["FG"]
            font.pixelSize: 13
            elide: Text.ElideRight
            horizontalAlignment: Text.AlignHCenter
        }

        Text {
            id: albumText
            Layout.fillWidth: true
            text: MediaService.album || "No media playing"
            color: Colors.map["FG_MUTED"]
            font.pixelSize: 13
            elide: Text.ElideRight
            horizontalAlignment: Text.AlignHCenter
            visible: MediaService.hasPlayer
        }
    }

    ColumnLayout {
        id: playerControls
        Layout.fillWidth: true
        spacing: 10
        visible: MediaService.hasPlayer

        // --- Progress bar with time labels ---
        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            Text {
                text: playerControls._formatTime(MediaService.position)
                color: Colors.map["FG_MUTED"]
                font.pixelSize: 11
            }

            SlideBar {
                id: progressBar
                Layout.fillWidth: true
                Layout.preferredWidth: 150
                Layout.preferredHeight: 6

                minValue: 0
                maxValue: MediaService.duration > 0 ? MediaService.duration : 1
                liveUpdate: false

                // Resync whenever MediaService reports a new position
                // (covers seeks, track changes, and the periodic 1s refresh)
                onSetValue: (newValue) => {
                    if (MediaService.canSeek) MediaService.seek(newValue)
                }

                Connections {
                    target: MediaService
                    function onPositionChanged() {
                        if (!progressBar.pressed) progressBar.value = MediaService.position
                    }
                }

                // Smoothly advance locally between MediaService refreshes
                Timer {
                    interval: 200
                    running: root.open && MediaService.isPlaying && !progressBar.pressed
                    repeat: true
                    onTriggered: {
                        progressBar.value = Math.min(
                            progressBar.value + interval / 1000,
                            progressBar.maxValue
                        )
                    }
                }
            }

            Text {
                text: playerControls._formatTime(MediaService.duration)
                color: Colors.map["FG_MUTED"]
                font.pixelSize: 11
            }
        }

        // --- Transport controls ---
        RowLayout {
            Layout.alignment: Qt.AlignHCenter
            spacing: 20

            // Previous
            Rectangle {
                id: previousButton
                Layout.preferredWidth: 36
                Layout.preferredHeight: 36
                radius: 18
                color: "transparent"
                opacity: MediaService.canPrev ? 1 : 0.4

                Behavior on color {
                    ColorAnimation { duration: Style.animFast; easing.type: Easing.InOutCubic }
                }

                Text {
                    anchors.centerIn: parent
                    text: Icons.glyph("media-previous")
                    font.pixelSize: 30
                    color: Colors.map["FG"]
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    enabled: MediaService.canPrev
                    hoverEnabled: true

                    onEntered:  previousButton.color = Colors.map["ACCENT_HIGH"].replace("#", "#40")
                    onExited:   previousButton.color = "transparent"
                    onClicked: MediaService.prev()
                }
            }

            // Play / Pause
            Rectangle {
                id: playPauseButton
                Layout.preferredWidth: 40
                Layout.preferredHeight: 40
                radius: Layout.preferredHeight / 2
                color: Colors.map["ACCENT_LOW"]
                opacity: MediaService.canToggle ? 1 : 0.4

                Behavior on color {
                    ColorAnimation { duration: Style.animFast; easing.type: Easing.InOutCubic }
                }

                Text {
                    anchors.centerIn: parent
                    text: MediaService.isPlaying ? Icons.glyph("pause") : Icons.glyph("play")
                    font.pixelSize: 25
                    color: Colors.map["BG"]
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    enabled: MediaService.canToggle
                    hoverEnabled: true

                    onEntered:  playPauseButton.color = Colors.map["ACCENT_HIGH"]
                    onExited:   playPauseButton.color = Colors.map["ACCENT_LOW"]
                    onClicked: MediaService.toggle()
                }
            }

            // Next
            Rectangle {
                id: nextButton
                Layout.preferredWidth: 36
                Layout.preferredHeight: 36
                radius: 18
                color: "transparent"
                opacity: MediaService.canNext ? 1 : 0.4

                Behavior on color {
                    ColorAnimation { duration: Style.animFast; easing.type: Easing.InOutCubic }
                }

                Text {
                    anchors.centerIn: parent
                    text: Icons.glyph("media-next")
                    font.pixelSize: 30
                    color: Colors.map["FG"]
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    enabled: MediaService.canNext
                    hoverEnabled: true

                    onEntered:  nextButton.color = Colors.map["ACCENT_HIGH"].replace("#", "#40")
                    onExited:   nextButton.color = "transparent"
                    onClicked: MediaService.next()
                }
            }
        }

        function _formatTime(seconds) {
            if (isNaN(seconds) || seconds < 0) return "0:00"
            const total = Math.floor(seconds)
            const m = Math.floor(total / 60)
            const s = total % 60
            return m + ":" + (s < 10 ? "0" + s : s)
        }
    }

    // Called by the page when it opens: jump the bar to the current position
    function syncPosition(): void { progressBar.value = MediaService.position }
}

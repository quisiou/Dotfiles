// quickshell/shell/common/ClockText.qml


import Quickshell
import QtQuick
import qs.core.config

Text {
    id: root

    property string timeFormat: Config.clock.timeFormat
    property real pixelSize: 16

    color: "white"
    font.bold: true
    text: Qt.formatTime(clock.date, root.timeFormat)
    font.pixelSize: pixelSize

    SystemClock {
        id: clock
        precision: root.timeFormat.includes("s") ? SystemClock.Seconds : SystemClock.Minutes
    }
}

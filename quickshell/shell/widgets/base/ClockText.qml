// quickshell/shell/widgets/base/ClockText.qml


import Quickshell
import QtQuick

Text {
    id: root

    property string timeFormat: "hh:mm"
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

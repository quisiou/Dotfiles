// quickshell/shell/widgets/base/Sparkline.qml


import QtQuick
import ElysianShell.Themes

// Several lines on one shared scale.
//   series: [ { values: [numbers, oldest first], color: "#rrggbb" }, ... ]
Item {
    id: root

    property var series: []
    property int points: 40             // samples that fill the full width
    property color background: ActiveTheme.colors["BG_ACTIVE"]

    onSeriesChanged: canvas.requestPaint()

    Rectangle {
        anchors.fill: parent
        radius: 14
        color: root.background
    }

    Canvas {
        id: canvas
        anchors.fill: parent
        anchors.margins: 8

        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()

        onPaint: {
            const ctx = getContext("2d")
            ctx.reset()

            let max = 1
            for (const s of root.series)
                for (const v of s.values) max = Math.max(max, v)
            max *= 1.15                     // headroom

            const step = width / (root.points - 1)
            ctx.lineWidth = 2
            ctx.lineJoin = "round"
            ctx.lineCap = "round"

            for (const s of root.series) {
                if (s.values.length < 2) continue
                ctx.strokeStyle = s.color
                ctx.beginPath()
                const offset = root.points - s.values.length    // grow in from the right
                s.values.forEach((v, i) => {
                    const x = (offset + i) * step
                    const y = 2 + (height - 4) * (1 - v / max)
                    if (i === 0) ctx.moveTo(x, y)
                    else ctx.lineTo(x, y)
                })
                ctx.stroke()
            }
        }
    }
}

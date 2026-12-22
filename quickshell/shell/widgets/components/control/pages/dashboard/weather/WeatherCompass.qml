/* quickshell/shell/widgets/components/control/pages/dashboard/weather/WeatherCompass.qml */


import QtQuick
import qs.singletons.theme

// Wind compass; `degrees` is where the wind comes FROM, the arrow points where it blows to
Canvas {
    property real degrees: 0
    property color ring: "#33ffffff"
    property color arrow: Colors.map["WARNING"]

    onDegreesChanged: requestPaint()
    onRingChanged: requestPaint()
    onArrowChanged: requestPaint()
    onWidthChanged: requestPaint()

    onPaint: {
        const ctx = getContext("2d")
        ctx.reset()
        if (width <= 0) return
        const cx = width / 2
        const r = cx - 1.5
        ctx.strokeStyle = ring
        ctx.lineWidth = 1.5
        ctx.beginPath()
        ctx.arc(cx, cx, r, 0, Math.PI * 2)
        ctx.stroke()
        ctx.save()
        ctx.translate(cx, cx)
        ctx.rotate((degrees + 180) * Math.PI / 180)
        ctx.fillStyle = arrow
        ctx.beginPath()
        ctx.moveTo(0, -r * 0.65)
        ctx.lineTo(r * 0.24, r * 0.32)
        ctx.lineTo(0, r * 0.12)
        ctx.lineTo(-r * 0.24, r * 0.32)
        ctx.closePath()
        ctx.fill()
        ctx.restore()
    }
}

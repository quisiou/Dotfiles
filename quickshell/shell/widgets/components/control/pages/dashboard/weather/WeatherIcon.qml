/* quickshell/shell/widgets/components/control/pages/dashboard/weather/WeatherIcon.qml */


import QtQuick
import qs.singletons.theme

Canvas {
    property int code: 0
    property bool day: true

    property color sunColor: Colors.map["WARNING"]
    property color moonColor: Colors.map["ACCENT_MUTED"]
    property color cloudColor: "#b8c2cf"
    property color rainColor: Colors.map["SECONDARY"]
    property color snowColor: "#f2f5fa"
    property color boltColor: Colors.map["WARNING_LOW"]

    implicitWidth: 24
    implicitHeight: 24

    onCodeChanged: requestPaint()
    onDayChanged: requestPaint()
    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()
    onSunColorChanged: requestPaint()
    onMoonColorChanged: requestPaint()
    onCloudColorChanged: requestPaint()
    onRainColorChanged: requestPaint()
    onSnowColorChanged: requestPaint()
    onBoltColorChanged: requestPaint()

    function precipKind() {
        if (code === 45 || code === 48) return "fog"
        if ((code >= 51 && code <= 67) || (code >= 80 && code <= 82)) return "rain"
        if ((code >= 71 && code <= 77) || code === 85 || code === 86) return "snow"
        if (code >= 95) return "storm"
        return ""
    }

    function drawSun(ctx, cx, cy, r) {
        ctx.fillStyle = sunColor
        ctx.strokeStyle = sunColor
        ctx.lineWidth = Math.max(1, width * 0.06)
        ctx.lineCap = "round"
        ctx.beginPath()
        ctx.arc(cx, cy, r * 0.62, 0, Math.PI * 2)
        ctx.fill()
        for (let i = 0; i < 8; i++) {
            const a = i * Math.PI / 4
            ctx.beginPath()
            ctx.moveTo(cx + Math.cos(a) * r * 0.88, cy + Math.sin(a) * r * 0.88)
            ctx.lineTo(cx + Math.cos(a) * r * 1.2, cy + Math.sin(a) * r * 1.2)
            ctx.stroke()
        }
    }

    function drawMoon(ctx, cx, cy, r) {
        ctx.fillStyle = moonColor
        ctx.beginPath()
        ctx.arc(cx, cy, r, 0, Math.PI * 2)
        ctx.fill()
        // carve the crescent out of the disc
        ctx.globalCompositeOperation = "destination-out"
        ctx.beginPath()
        ctx.arc(cx + r * 0.55, cy - r * 0.4, r * 0.85, 0, Math.PI * 2)
        ctx.fill()
        ctx.globalCompositeOperation = "source-over"
    }

    function drawCloud(ctx, x, y, w) {
        const yb = y + w * 0.55
        ctx.fillStyle = cloudColor
        ctx.beginPath()
        ctx.arc(x + w * 0.25, yb - w * 0.14, w * 0.14, 0, Math.PI * 2)
        ctx.fill()
        ctx.beginPath()
        ctx.arc(x + w * 0.47, yb - w * 0.24, w * 0.22, 0, Math.PI * 2)
        ctx.fill()
        ctx.beginPath()
        ctx.arc(x + w * 0.72, yb - w * 0.15, w * 0.15, 0, Math.PI * 2)
        ctx.fill()
        ctx.fillRect(x + w * 0.25, yb - w * 0.14, w * 0.47, w * 0.14)
    }

    function drawPrecip(ctx, kind, w) {
        const y0 = w * 0.66
        ctx.lineCap = "round"
        ctx.lineWidth = Math.max(1, w * 0.07)

        if (kind === "rain") {
            ctx.strokeStyle = rainColor
            for (let i = 0; i < 3; i++) {
                const x = w * (0.32 + i * 0.2)
                ctx.beginPath()
                ctx.moveTo(x, y0)
                ctx.lineTo(x - w * 0.06, y0 + w * 0.2)
                ctx.stroke()
            }
        } else if (kind === "snow") {
            ctx.fillStyle = snowColor
            for (let i = 0; i < 3; i++) {
                ctx.beginPath()
                ctx.arc(w * (0.32 + i * 0.2), y0 + w * 0.12 + (i % 2) * w * 0.1, w * 0.05, 0, Math.PI * 2)
                ctx.fill()
            }
        } else if (kind === "fog") {
            ctx.strokeStyle = cloudColor
            for (let i = 0; i < 2; i++) {
                ctx.beginPath()
                ctx.moveTo(w * 0.2, y0 + i * w * 0.15)
                ctx.lineTo(w * 0.8, y0 + i * w * 0.15)
                ctx.stroke()
            }
        } else if (kind === "storm") {
            ctx.fillStyle = boltColor
            ctx.beginPath()
            ctx.moveTo(w * 0.54, y0 - w * 0.04)
            ctx.lineTo(w * 0.38, y0 + w * 0.14)
            ctx.lineTo(w * 0.5, y0 + w * 0.14)
            ctx.lineTo(w * 0.44, y0 + w * 0.3)
            ctx.lineTo(w * 0.66, y0 + w * 0.08)
            ctx.lineTo(w * 0.54, y0 + w * 0.08)
            ctx.closePath()
            ctx.fill()
        }
    }

    onPaint: {
        const ctx = getContext("2d")
        ctx.reset()
        const w = width
        if (w <= 0) return

        const kind = precipKind()
        const partly = code === 2

        if (code <= 2) {
            const cx = partly ? w * 0.38 : w * 0.5
            const cy = partly ? w * 0.38 : w * 0.5
            const r = partly ? w * 0.24 : w * 0.28
            if (day) drawSun(ctx, cx, cy, r)
            else drawMoon(ctx, cx, cy, r * 1.15)
        }

        if (code === 2) {
            drawCloud(ctx, w * 0.30, w * 0.42, w * 0.66)
        } else if (code >= 3) {
            drawCloud(ctx, w * 0.10, kind === "" ? w * 0.28 : w * 0.12, w * 0.80)
        }

        if (kind !== "") drawPrecip(ctx, kind, w)
    }
}

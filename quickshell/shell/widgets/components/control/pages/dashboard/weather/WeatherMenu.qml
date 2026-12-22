/* quickshell/shell/widgets/components/control/pages/dashboard/weather/WeatherMenu.qml */


pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import qs.singletons.theme
import qs.singletons.services
import qs.widgets.base
import "WeatherFormat.js" as Format

// Weather block content.
//   collapsed (about 222 x 105 at the 768px design width): compact summary
//   expanded  (about 702 x 312): full panel, with a scrollable "more details" area
Item {
    id: root

    property bool active: true
    property bool expanded: false

    signal toggleRequested()

    // 1.0 at the expanded block size (702 wide), everything in the full view scales from it
    readonly property real s: Math.max(0.2, width / 702)
    // 1.0 at the collapsed block size (222 wide)
    readonly property real c: Math.max(0.2, width / 222)

    readonly property bool ready: WeatherService.loaded

    // ── Helpers ──────────────────────────────────────────────────
    function clr(name) { return Colors.map[name] }

    function cur(key, fallback) {
        const v = WeatherService.current[key]
        return (v === undefined || v === null) ? fallback : v
    }

    function dly(key, i, fallback) {
        const a = WeatherService.daily[key]
        return (a && a[i] !== undefined && a[i] !== null) ? a[i] : fallback
    }

    // ── Models ───────────────────────────────────────────────────
    readonly property var hourModel: {
        if (!WeatherService.loaded) return []
        const h = WeatherService.hourly
        const out = []
        for (let n = 0; n < 6; n++) {
            const i = WeatherService.hourIndex + n
            if (i >= h.time.length) break
            out.push({
                label: n === 0 ? "Now" : h.time[i].slice(11, 16),
                temp: Math.round(h.temperature_2m[i]),
                code: h.weather_code[i],
                day: h.is_day[i] === 1
            })
        }
        return out
    }

    readonly property var dayModel: {
        if (!WeatherService.loaded) return []
        const d = WeatherService.daily
        const n = d.time.length
        let lo = 1e9
        let hi = -1e9
        for (let i = 0; i < n; i++) {
            lo = Math.min(lo, d.temperature_2m_min[i])
            hi = Math.max(hi, d.temperature_2m_max[i])
        }
        const span = Math.max(1, hi - lo)
        const out = []
        for (let i = 0; i < n; i++) {
            const mn = d.temperature_2m_min[i]
            const mx = d.temperature_2m_max[i]
            out.push({
                name: i === 0 ? "Today" : Qt.formatDate(new Date(d.time[i] + "T12:00:00"), "ddd"),
                min: Math.round(mn),
                max: Math.round(mx),
                from: (mn - lo) / span,
                to: (mx - lo) / span
            })
        }
        return out
    }

    Glass {
        anchors.fill: parent
        radius: 12
        showTint: false
        tint: 1.8
    }

    // ═════════════════════════════════════════════════════════════
    //  BACKGROUND SCENE
    // ═════════════════════════════════════════════════════════════
    WeatherScene {
        anchors.fill: parent
        active: root.active
        expanded: root.expanded
        code: root.ready ? WeatherService.weatherCode : 0
        isDay: WeatherService.isDay
        moonPhase: root.dly("moon_phase", 0, 0.5)
        cloudCover: root.cur("cloud_cover", 0)
        windSpeed: WeatherService.windSpeed
        windDir: root.cur("wind_direction_10m", 270)
        sunriseMin: Format.minutesOf(root.dly("sunrise", 0, ""))
        sunsetMin: Format.minutesOf(root.dly("sunset", 0, ""))
        utcOffset: WeatherService.utcOffsetSeconds
        debugCycle: false
        debugSweep: false
    }

    // ═════════════════════════════════════════════════════════════
    //  COLLAPSED
    // ═════════════════════════════════════════════════════════════
    Item {
        id: compact
        anchors.fill: parent
        opacity: root.expanded ? 0 : 1
        visible: opacity > 0

        Behavior on opacity { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }

        WeatherText {
            id: cTemp
            x: 13 * root.c
            y: 7 * root.c
            s: root.c
            fs: 36
            font.weight: Font.Light
            text: root.ready ? Math.round(WeatherService.temperature) + "°" : "--"
        }

        WeatherText {
            x: 14 * root.c
            width: 150 * root.c
            anchors.top: cTemp.bottom
            anchors.topMargin: -3 * root.c
            s: root.c
            fs: 10
            elide: Text.ElideRight
            color: "#b8c2cf"
            text: root.ready
                  ? WeatherService.description + " · feels " + Math.round(WeatherService.feelsLike) + "°"
                  : (WeatherService.error !== "" ? WeatherService.error : "Loading…")
        }

        Row {
            x: 14 * root.c
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 9 * root.c
            spacing: 12 * root.c
            visible: root.ready

            WeatherText {
                s: root.c; fs: 10
                text: Math.round(root.dly("temperature_2m_max", 0, 0)) + "° / " + Math.round(root.dly("temperature_2m_min", 0, 0)) + "°"
            }
            WeatherText { s: root.c; fs: 10; color: Colors.map["ACCENT_MUTED"]; text: WeatherService.humidity + " %" }
            WeatherText { s: root.c; fs: 10; color: Colors.map["WARNING"]; text: WeatherService.windSpeed.toFixed(1) + " km/h" }
        }

        MouseArea {
            anchors.fill: parent
            enabled: !root.expanded
            cursorShape: Qt.PointingHandCursor
            onClicked: root.toggleRequested()
        }
    }

    // ═════════════════════════════════════════════════════════════
    //  EXPANDED
    // ═════════════════════════════════════════════════════════════
    Item {
        id: full
        anchors.fill: parent
        opacity: root.expanded ? 1 : 0
        visible: opacity > 0

        Behavior on opacity { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }

        // ── Header (fixed, does not scroll) ─────────────────────
        Item {
            id: header
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.leftMargin: 20 * root.s
            anchors.rightMargin: 14 * root.s
            anchors.topMargin: 16 * root.s
            height: 28 * root.s

            WeatherText {
                id: title
                anchors.verticalCenter: parent.verticalCenter
                s: root.s; fs: 15
                font.bold: true
                text: "Weather"
            }

            WeatherText {
                anchors.left: title.right
                anchors.leftMargin: 8 * root.s
                anchors.baseline: title.baseline
                s: root.s; fs: 11
                color: "#b8c2cf"
                text: WeatherService.city
            }

            MouseArea {
                anchors.left: title.left
                anchors.verticalCenter: title.verticalCenter
                width: title.width + 120 * root.s
                height: parent.height
                cursorShape: Qt.PointingHandCursor
                onClicked: root.toggleRequested()
            }

            Row {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                spacing: 8 * root.s

                WeatherText {
                    anchors.verticalCenter: parent.verticalCenter
                    s: root.s; fs: 10
                    color: WeatherService.error !== "" ? Colors.map["ERROR_LOW"] : "#b8c2cf"
                    text: WeatherService.error !== "" ? "offline"
                          : (root.ready ? "updated " + Qt.formatTime(WeatherService.lastUpdated, "HH:mm") : "loading…")
                }

                // Refresh button: same hover treatment as the notification log's clear button
                Rectangle {
                    width: Math.round(18 * root.s)
                    height: Math.round(18 * root.s)
                    radius: Math.round(4 * root.s)
                    color: refreshArea.containsMouse ? Colors.map["ACCENT_LOW"] : "transparent"

                    Behavior on color { ColorAnimation { duration: 150; easing.type: Easing.InOutCubic } }

                    Text {
                        anchors.centerIn: parent
                        text: Icons.glyph("refresh")
                        font.pixelSize: Math.max(1, Math.round(13 * root.s))
                        color: refreshArea.containsMouse ? "#10151c" : "#8d99a8"

                        Behavior on color { ColorAnimation { duration: 150; easing.type: Easing.InOutCubic } }
                    }

                    MouseArea {
                        id: refreshArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: WeatherService.refresh()
                    }
                }
            }
        }

        // ── Scrollable content ──────────────────────────────────
        Flickable {
            id: flick
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: header.bottom
            anchors.bottom: parent.bottom
            anchors.leftMargin: 20 * root.s
            anchors.rightMargin: 8 * root.s
            anchors.topMargin: 10 * root.s

            clip: true
            contentWidth: width
            contentHeight: body.height + 20 * root.s
            boundsBehavior: Flickable.StopAtBounds
            flickableDirection: Flickable.VerticalFlick

            // Draggable bar, same as the notification log
            ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }

            Column {
                id: body
                // leave a gutter on the right so the scroll bar never covers the cards
                width: flick.width - 12 * root.s
                spacing: 12 * root.s

                // ── First screen ────────────────────────────────
                Item {
                    id: topRow
                    width: parent.width
                    // slightly shorter than the viewport, so the "more details" caption peeks in
                    height: Math.max(120 * root.s, flick.height - 22 * root.s)

                    // Hero
                    Item {
                        id: hero
                        width: 140 * root.s
                        height: parent.height

                        WeatherCaption { s: root.s; text: "NOW" }

                        Column {
                            y: 18 * root.s
                            spacing: 0

                            WeatherText {
                                s: root.s; fs: 54
                                font.weight: Font.Light
                                text: root.ready ? Math.round(WeatherService.temperature) + "°" : "--"
                            }
                            WeatherText { s: root.s; fs: 13; text: root.ready ? WeatherService.description : "" }
                            WeatherText {
                                s: root.s; fs: 10
                                color: "#b8c2cf"
                                text: root.ready ? "Feels like " + WeatherService.feelsLike.toFixed(1) + "°" : ""
                            }
                        }

                        Column {
                            anchors.left: parent.left
                            anchors.bottom: parent.bottom
                            spacing: 2 * root.s
                            visible: root.ready

                            WeatherText {
                                s: root.s; fs: 11
                                text: "H " + root.dly("temperature_2m_max", 0, 0).toFixed(1) + "°"
                            }
                            WeatherText {
                                s: root.s; fs: 11
                                color: "#b8c2cf"
                                text: "L " + root.dly("temperature_2m_min", 0, 0).toFixed(1) + "°"
                            }
                        }
                    }

                    // Tiles + hourly strip
                    Item {
                        id: center
                        x: hero.width + 14 * root.s
                        width: parent.width - hero.width - 190 * root.s - 28 * root.s
                        height: parent.height

                        readonly property real gap: 8 * root.s
                        readonly property real tileW: (width - 2 * gap) / 3
                        readonly property real hourlyH: 62 * root.s
                        readonly property real tileH: (height - hourlyH - 2 * gap) / 2

                        WeatherTile {
                            x: 0; y: 0
                            width: center.tileW; height: center.tileH
                            s: root.s
                            label: "HUMIDITY"
                            value: root.ready ? String(WeatherService.humidity) : "--"
                            unit: "%"
                            sub: "Dew point " + Number(root.cur("dew_point_2m", 0)).toFixed(1) + "°"

                            WeatherBar { s: root.s; ratio: WeatherService.humidity / 100; fill: Colors.map["ACCENT_MUTED"] }
                        }

                        WeatherTile {
                            x: center.tileW + center.gap; y: 0
                            width: center.tileW; height: center.tileH
                            s: root.s
                            label: "WIND"
                            value: root.ready ? WeatherService.windSpeed.toFixed(1) : "--"
                            unit: "km/h"
                            sub: "Gusts " + Math.round(root.cur("wind_gusts_10m", 0)) + " · "
                                 + Format.compassName(root.cur("wind_direction_10m", 0))

                            WeatherCompass {
                                anchors.right: parent.right
                                anchors.rightMargin: 8 * root.s
                                y: 6 * root.s
                                width: 26 * root.s
                                height: 26 * root.s
                                degrees: root.cur("wind_direction_10m", 0)
                            }
                        }

                        WeatherTile {
                            x: 2 * (center.tileW + center.gap); y: 0
                            width: center.tileW; height: center.tileH
                            s: root.s
                            label: "PRESSURE"
                            value: root.ready ? Number(root.cur("pressure_msl", 0)).toFixed(1) : "--"
                            unit: "hPa"
                            sub: Format.pressureLabel(root.cur("pressure_msl", 0))

                            WeatherScaleBar {
                                s: root.s
                                ratio: Format.clamp01((root.cur("pressure_msl", 1013) - 980) / 60)
                                colorA: "#8d99a8"
                                colorB: Colors.map["ACCENT"]
                                colorC: Colors.map["ACCENT_MUTED"]
                            }
                        }

                        WeatherTile {
                            x: 0; y: center.tileH + center.gap
                            width: center.tileW; height: center.tileH
                            s: root.s
                            label: "UV · TODAY"
                            value: root.ready ? Number(root.dly("uv_index_max", 0, 0)).toFixed(1) : "--"
                            unit: Format.uvLabel(root.dly("uv_index_max", 0, 0))
                            sub: "Peak at midday"

                            WeatherScaleBar { s: root.s; ratio: Format.clamp01(root.dly("uv_index_max", 0, 0) / 11) }
                        }

                        WeatherTile {
                            x: center.tileW + center.gap; y: center.tileH + center.gap
                            width: center.tileW; height: center.tileH
                            s: root.s
                            label: "VISIBILITY"
                            value: root.ready ? (root.cur("visibility", 0) / 1000).toFixed(1) : "--"
                            unit: "km"
                            sub: Format.visibilityLabel(root.cur("visibility", 0) / 1000)
                        }

                        WeatherTile {
                            x: 2 * (center.tileW + center.gap); y: center.tileH + center.gap
                            width: center.tileW; height: center.tileH
                            s: root.s
                            label: "CLOUD COVER"
                            value: root.ready ? String(Math.round(root.cur("cloud_cover", 0))) : "--"
                            unit: "%"
                            sub: "Rain today " + Number(root.dly("precipitation_sum", 0, 0)).toFixed(1) + " mm"

                            WeatherBar { s: root.s; ratio: root.cur("cloud_cover", 0) / 100; fill: "#b8c2cf" }
                        }

                        // Next hours
                        Rectangle {
                            x: 0
                            y: 2 * (center.tileH + center.gap)
                            width: parent.width
                            height: center.hourlyH
                            radius: 10 * root.s
                            color: "#73111823"

                            WeatherCaption { x: 9 * root.s; y: 7 * root.s; s: root.s; text: "NEXT HOURS" }

                            Row {
                                id: hourRow
                                anchors.left: parent.left
                                anchors.right: parent.right
                                anchors.bottom: parent.bottom
                                anchors.leftMargin: 6 * root.s
                                anchors.rightMargin: 6 * root.s
                                anchors.bottomMargin: 5 * root.s
                                height: 36 * root.s

                                Repeater {
                                    model: root.hourModel

                                    delegate: Item {
                                        id: hcell
                                        required property var modelData

                                        width: hourRow.width / 6
                                        height: hourRow.height

                                        WeatherText {
                                            anchors.horizontalCenter: parent.horizontalCenter
                                            s: root.s; fs: 9
                                            color: "#b8c2cf"
                                            text: hcell.modelData.label
                                        }

                                        WeatherIcon {
                                            anchors.centerIn: parent
                                            width: 15 * root.s
                                            height: 15 * root.s
                                            code: hcell.modelData.code
                                            day: hcell.modelData.day
                                        }

                                        WeatherText {
                                            anchors.horizontalCenter: parent.horizontalCenter
                                            anchors.bottom: parent.bottom
                                            s: root.s; fs: 10
                                            text: hcell.modelData.temp + "°"
                                        }
                                    }
                                }
                            }
                        }
                    }

                    // 7 days
                    Rectangle {
                        id: daysCard
                        x: parent.width - width
                        width: 190 * root.s
                        height: parent.height
                        radius: 10 * root.s
                        color: "#73111823"

                        WeatherCaption { x: 12 * root.s; y: 10 * root.s; s: root.s; text: "7 DAYS" }

                        Column {
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.top: parent.top
                            anchors.leftMargin: 12 * root.s
                            anchors.rightMargin: 12 * root.s
                            anchors.topMargin: 28 * root.s

                            Repeater {
                                model: root.dayModel

                                delegate: Item {
                                    id: drow
                                    required property var modelData

                                    width: parent.width
                                    height: (daysCard.height - 36 * root.s) / 7

                                    WeatherText {
                                        width: 34 * root.s
                                        anchors.verticalCenter: parent.verticalCenter
                                        s: root.s; fs: 10
                                        color: "#b8c2cf"
                                        text: drow.modelData.name
                                    }

                                    WeatherText {
                                        x: 34 * root.s
                                        width: 24 * root.s
                                        anchors.verticalCenter: parent.verticalCenter
                                        horizontalAlignment: Text.AlignRight
                                        s: root.s; fs: 10
                                        color: "#b8c2cf"
                                        text: drow.modelData.min + "°"
                                    }

                                    Rectangle {
                                        id: dtrack
                                        x: 64 * root.s
                                        width: drow.width - 64 * root.s - 30 * root.s
                                        height: Math.max(2, 4 * root.s)
                                        radius: height / 2
                                        anchors.verticalCenter: parent.verticalCenter
                                        color: "#33ffffff"

                                        Rectangle {
                                            x: drow.modelData.from * dtrack.width
                                            width: Math.max(dtrack.height, (drow.modelData.to - drow.modelData.from) * dtrack.width)
                                            height: dtrack.height
                                            radius: dtrack.radius
                                            gradient: Gradient {
                                                orientation: Gradient.Horizontal
                                                GradientStop { position: 0.0; color: Colors.map["SUCCESS"] }
                                                GradientStop { position: 1.0; color: Colors.map["URGENT"] }
                                            }
                                        }
                                    }

                                    WeatherText {
                                        x: drow.width - 24 * root.s
                                        width: 24 * root.s
                                        anchors.verticalCenter: parent.verticalCenter
                                        s: root.s; fs: 10
                                        text: drow.modelData.max + "°"
                                    }
                                }
                            }
                        }
                    }
                }

                // ── Below the fold ──────────────────────────────
                WeatherCaption { s: root.s; text: "MORE DETAILS" }

                Row {
                    id: detailRow
                    width: parent.width
                    spacing: 8 * root.s

                    readonly property real cw: (width - 3 * spacing) / 4
                    readonly property real rowH: Math.max(sunCard.naturalHeight, windCard.naturalHeight,
                                      precipCard.naturalHeight, moonCard.naturalHeight)

                    WeatherCard {
                        id: sunCard
                        width: detailRow.cw
                        height: detailRow.rowH
                        s: root.s
                        title: "SUN"

                        WeatherKV { s: root.s; k: "Sunrise"; v: Format.hhmm(root.dly("sunrise", 0, "")) }
                        WeatherKV { s: root.s; k: "Sunset"; v: Format.hhmm(root.dly("sunset", 0, "")) }
                        WeatherKV { s: root.s; k: "Daylight"; v: Format.duration(root.dly("daylight_duration", 0, 0)) }
                    }

                    WeatherCard {
                        id: windCard
                        width: detailRow.cw
                        height: detailRow.rowH
                        s: root.s
                        title: "WIND ALOFT · km/h"

                        WeatherBarKV { s: root.s; k: "10 m"; v: Number(root.cur("wind_speed_10m", 0)).toFixed(1); ratio: root.cur("wind_speed_10m", 0) / 50 }
                        WeatherBarKV { s: root.s; k: "80 m"; v: Number(root.cur("wind_speed_80m", 0)).toFixed(1); ratio: root.cur("wind_speed_80m", 0) / 50 }
                        WeatherBarKV { s: root.s; k: "120 m"; v: Number(root.cur("wind_speed_120m", 0)).toFixed(1); ratio: root.cur("wind_speed_120m", 0) / 50 }
                        WeatherBarKV { s: root.s; k: "180 m"; v: Number(root.cur("wind_speed_180m", 0)).toFixed(1); ratio: root.cur("wind_speed_180m", 0) / 50 }
                    }

                    WeatherCard {
                        id: precipCard
                        width: detailRow.cw
                        height: detailRow.rowH
                        s: root.s
                        title: "PRECIPITATION"

                        WeatherKV { s: root.s; k: "Today"; v: Number(root.dly("precipitation_sum", 0, 0)).toFixed(1) + " mm" }
                        WeatherKV { s: root.s; k: "Wet hours"; v: root.dly("precipitation_hours", 0, 0) + " h" }
                        WeatherKV { s: root.s; k: "Chance"; v: root.dly("precipitation_probability_max", 0, 0) + " %" }
                    }

                    WeatherCard {
                        id: moonCard
                        width: detailRow.cw
                        height: detailRow.rowH
                        s: root.s
                        title: "MOON"

                        WeatherKV { s: root.s; k: "Phase"; v: Format.moonName(root.dly("moon_phase", 0, 0)) }
                        WeatherKV { s: root.s; k: "Rise"; v: Format.hhmm(root.dly("moonrise", 0, "")) }
                        WeatherKV { s: root.s; k: "Set"; v: Format.hhmm(root.dly("moonset", 0, "")) }
                    }
                }
            }
        }
    }
}

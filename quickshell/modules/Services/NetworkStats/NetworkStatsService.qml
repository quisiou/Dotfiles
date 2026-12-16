/* quickshell/modules/Services/NetworkStats/NetworkStatsService.qml */


pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

// Live traffic of the interface that carries the default route.
// Does nothing until `active` is true (the System page sets it while visible).
Singleton {
    id: root

    property bool active: false

    property string iface: ""
    property string ipAddress: ""

    property real rxRate: 0                 // bytes/s
    property real txRate: 0
    property var rxHistory: []              // bytes/s, oldest first
    property var txHistory: []
    readonly property int historySize: 40   // seconds of graph

    property real _lastRx: -1
    property real _lastTx: -1
    property real _lastTime: 0
    property int _tick: 0

    // [ "12.4", "Mb/s" ]
    function rateParts(bytesPerSec: real): var {
        const bits = bytesPerSec * 8
        if (bits >= 1e9) return [(bits / 1e9).toFixed(2), "Gb/s"]
        if (bits >= 1e6) return [(bits / 1e6).toFixed(1), "Mb/s"]
        return [(bits / 1e3).toFixed(0), "kb/s"]
    }

    function _reset() {
        rxRate = 0
        txRate = 0
        rxHistory = []
        txHistory = []
        _lastRx = -1
        _lastTx = -1
        _tick = 0
    }

    onActiveChanged: {
        if (active) {
            _reset()
            route.running = true
        }
    }

    Timer {
        interval: 1000
        repeat: true
        running: root.active
        onTriggered: {
            root._tick++
            if (root._tick % 10 === 0) route.running = true     // follow interface / IP changes
            if (root.iface !== "") dev.running = true
        }
    }

    // `ip -j -4 route get 1.1.1.1` -> [{ "dev": "wlan0", "prefsrc": "192.168.1.42", ... }]
    Process {
        id: route
        command: ["ip", "-j", "-4", "route", "get", "1.1.1.1"]

        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const r = JSON.parse(text)[0]
                    if (r.dev !== root.iface) {
                        root.iface = r.dev
                        root._lastRx = -1               // new device, restart the baseline
                    }
                    root.ipAddress = r.prefsrc ?? ""
                    dev.running = true                  // first sample right away
                } catch (e) {
                    root.iface = ""
                    root.ipAddress = ""
                }
            }
        }
    }

    Process {
        id: dev
        command: ["cat", "/proc/net/dev"]

        stdout: StdioCollector {
            onStreamFinished: {
                const line = text.split("\n").find(l => l.trim().startsWith(root.iface + ":"))
                if (!line) return

                const f = line.split(":")[1].trim().split(/\s+/)
                const rx = Number(f[0])
                const tx = Number(f[8])
                const now = Date.now()

                if (root._lastRx >= 0) {
                    const dt = (now - root._lastTime) / 1000
                    if (dt > 0) {
                        root.rxRate = Math.max(0, (rx - root._lastRx) / dt)
                        root.txRate = Math.max(0, (tx - root._lastTx) / dt)
                        root.rxHistory = root.rxHistory.concat([root.rxRate]).slice(-root.historySize)
                        root.txHistory = root.txHistory.concat([root.txRate]).slice(-root.historySize)
                    }
                }

                root._lastRx = rx
                root._lastTx = tx
                root._lastTime = now
            }
        }
    }
}

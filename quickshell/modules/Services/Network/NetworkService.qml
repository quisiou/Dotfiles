/* quickshell/modules/Services/Network/NetworkService.qml */


pragma Singleton

import Quickshell
import Quickshell.Io
import Quickshell.Networking
import QtQuick

// Link state comes from Quickshell.Networking (NetworkManager).
// Traffic stats only run while `active` (the System page sets it).
Singleton {
    id: root

    // ── Link state ───────────────────────────────────
    readonly property bool enabled: Networking.wifiEnabled

    function setEnabled(on: bool): void {
        if (connectionType === "ethernet") return      // same rule the C++ version had
        Networking.wifiEnabled = on
    }

    readonly property var _devices: Networking.devices.values

    // Wired wins over Wi-Fi when both are up
    readonly property var _wired: _devices.find(d => d.type === DeviceType.Wired && d.connected) ?? null
    readonly property var _wifi:  _devices.find(d => d.type === DeviceType.Wifi && d.connected)
                               ?? _devices.find(d => d.type === DeviceType.Wifi) ?? null

    readonly property var _activeDevice: _wired ?? (_wifi?.connected ? _wifi : null)

    // "wifi", "ethernet" or "none"
    readonly property string connectionType:
        _wired ? "ethernet" : (_wifi?.connected ? "wifi" : "none")

    readonly property var _network: connectionType === "wifi"
        ? (_wifi.networks.values.find(n => n.connected) ?? null) : null

    readonly property string ssid: _network?.name ?? ""
    readonly property int strength: Math.round((_network?.signalStrength ?? 0) * 100)   // 0-100

    // For the future network list / connect page: wifiDevice.networks.values,
    // wifiDevice.scannerEnabled, network.connect(), network.connectWithPsk(), network.forget() ...
    readonly property var wifiDevice: _wifi

    // ── Link speed (kbit/s) ──────────────────────────
    // Ethernet: from Quickshell. Wi-Fi: not in the API, sampled with `iw` while `active`.
    property int _wifiBitrate: 0
    readonly property int bitrate: connectionType === "ethernet"
        ? (_wired?.linkSpeed ?? 0) * 1000
        : _wifiBitrate

    // ── Traffic stats (only while `active`) ──────────
    property bool active: false

    readonly property string iface: _activeDevice?.name ?? ""
    property string ipAddress: ""

    property real rxRate: 0                     // bytes/s
    property real txRate: 0
    property var rxHistory: []                  // bytes/s, oldest first
    property var txHistory: []
    readonly property int historySize: 40       // seconds of graph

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
        _wifiBitrate = 0
    }

    function _runAddr() {
        addr.command = ["ip", "-j", "-4", "addr", "show", "dev", iface]
        addr.running = true
    }

    function _runLink() {
        link.command = ["iw", "dev", iface, "link"]
        link.running = true
    }

    function _sampleNow() {
        if (iface === "") return
        dev.running = true
        _runAddr()
        if (connectionType === "wifi") _runLink()
    }

    onActiveChanged: {
        if (active) { _reset(); _sampleNow() }
    }

    onIfaceChanged: {
        // new device: restart the baseline
        _lastRx = -1
        rxRate = 0
        txRate = 0
        ipAddress = ""
        _wifiBitrate = 0
        if (active) _sampleNow()
    }

    Timer {
        interval: 1000
        repeat: true
        running: root.active && root.iface !== ""
        onTriggered: {
            root._tick++
            dev.running = true
            if (root._tick % 10 === 0) root._runAddr()                                  // DHCP renewals
            if (root._tick % 5 === 0 && root.connectionType === "wifi") root._runLink() // rate adaptation
        }
    }

    // `ip -j -4 addr show dev wlan0` -> [{ "addr_info": [{ "local": "192.168.1.42", ... }] }]
    Process {
        id: addr
        stdout: StdioCollector {
            onStreamFinished: {
                try { root.ipAddress = JSON.parse(text)[0]?.addr_info?.[0]?.local ?? "" }
                catch (e) { root.ipAddress = "" }
            }
        }
    }

    // `iw dev wlan0 link` -> "... tx bitrate: 866.7 MBit/s ..."
    Process {
        id: link
        stdout: StdioCollector {
            onStreamFinished: {
                const m = text.match(/tx bitrate:\s*([\d.]+)\s*MBit\/s/)
                root._wifiBitrate = m ? Math.round(parseFloat(m[1]) * 1000) : 0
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

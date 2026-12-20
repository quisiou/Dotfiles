/* quickshell/modules/Services/Bluetooth/BluetoothService.qml */


pragma Singleton

import Quickshell
import Quickshell.Io
import Quickshell.Bluetooth
import QtQuick

Singleton {
    id: root

    // ── Adapter ──────────────────────────────────────
    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property bool available: adapter !== null          // an adapter exists
    readonly property bool enabled: adapter?.enabled ?? false
    readonly property bool blocked: adapter?.state === BluetoothAdapterState.Blocked   // rfkill / airplane

    function setEnabled(on: bool): void {
        if (adapter) adapter.enabled = on
    }

    // ── Devices ──────────────────────────────────────
    readonly property var _all: Bluetooth.devices.values

    // Paired, alphabetical
    readonly property var devices: _all
        .filter(d => d.paired)
        .sort((a, b) => (a.name || a.address).toLowerCase()
            .localeCompare((b.name || b.address).toLowerCase()))

    // Seen by the scan but not paired. Hidden: nameless devices, devices that report no
    // type (BLE gadgets), BLE twins of paired devices ("LE-<name>"), and repeated names
    // (rotating addresses). Order is discovery order, on purpose: rows must not jump.
    readonly property var discovered: {
        const pairedNames = new Set(devices.map(d => d.deviceName))
        const seen = new Set()
        return _all.filter(d => {
            if (d.paired || d.deviceName === "" || d.icon === "") return false
            if (pairedNames.has(d.deviceName.replace(/^LE-/, ""))) return false
            if (seen.has(d.deviceName)) return false
            seen.add(d.deviceName)
            return true
        })
    }

    readonly property var connectedDevices: devices.filter(d => d.connected)
    readonly property bool anyConnected: connectedCount > 0
    readonly property var connectedNames: connectedDevices.map(d => d.name || d.address)
    readonly property int connectedCount: connectedNames.length

    // Name of the SVG for the current state, see Icons.svg
    readonly property string iconName: {
        if (!enabled)      return "bluetooth-disabled"
        if (anyConnected)  return "bluetooth-paired"
        return "bluetooth-active"
    }

    // ── Scanning ─────────────────────────────────────
    // The UI sets `scanning` while the Bluetooth block is open.
    // The real scan also needs the adapter on, and pauses while a pairing or
    // connection is in flight (scanning during those makes them flaky).
    property bool scanning: false
    readonly property bool discovering: adapter?.discovering ?? false

    readonly property bool busy: _all.some(d =>
        d.pairing || d.state === BluetoothDeviceState.Connecting)

    Binding {
        target: root.adapter
        property: "discovering"
        value: root.scanning && root.enabled && !root.busy
        when: root.adapter !== null
        restoreMode: Binding.RestoreNone
    }

    // ── Actions ──────────────────────────────────────
    function toggle(device): void {
        if (!device) return
        if (device.connected) device.disconnect()
        else device.connect()
    }

    // The one action a row click does
    function activate(device): void {
        if (!device) return
        if (device.paired) toggle(device)
        else pairAndConnect(device)
    }

    // Pair, then trust and connect once the pairing went through
    property var _pending: null

    Connections {
        target: root._pending
        ignoreUnknownSignals: true

        function onPairedChanged() {
            const d = root._pending
            if (d && d.paired) {
                d.trusted = true            // let it reconnect on its own later
                connectLater.restart()
            }
        }
        function onPairingChanged() {
            const d = root._pending
            if (d && !d.pairing && !d.paired) root._pending = null    // failed or cancelled
        }
    }

    // Many devices connect on their own right after pairing. Wait a moment, then ask BlueZ
    // to bring the profiles up. (Quickshell's connect() can't be used here: right after
    // pairing the link is up, `connected` is true, and it refuses.)
    Timer {
        id: connectLater
        interval: 700
        onTriggered: {
            const d = root._pending
            root._pending = null
            if (d && d.paired) root._connectProfiles(d)
        }
    }

    Process { id: connector }

    function _connectProfiles(device): void {
        connector.command = ["bluetoothctl", "connect", device.address]
        connector.running = true
    }

    function pairAndConnect(device): void {
        if (!device || device.pairing) return
        _pending = device
        device.pair()
    }

    function forget(device): void {
        if (device) device.forget()
    }

    // One line of status for a row
    function statusOf(device): string {
        if (!device) return ""
        if (device.pairing) return "Pairing…"
        if (device.state === BluetoothDeviceState.Connecting) return "Connecting…"
        if (device.state === BluetoothDeviceState.Disconnecting) return "Disconnecting…"
        if (device.connected) return "Connected"
        return device.paired ? "Paired" : "Tap to pair"
    }

    // True while a pairing or a connection change is in flight
    function workingOf(device): bool {
        return !!device && (device.pairing
            || device.state === BluetoothDeviceState.Connecting
            || device.state === BluetoothDeviceState.Disconnecting)
    }
}

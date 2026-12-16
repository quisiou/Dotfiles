/* quickshell/modules/Services/Bluetooth/BluetoothService.qml */


pragma Singleton

import Quickshell
import Quickshell.Bluetooth
import QtQuick

Singleton {
    id: root

    // ── Adapter ──────────────────────────────────────
    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property bool available: adapter !== null
    readonly property bool enabled: adapter?.enabled ?? false
    readonly property bool blocked: adapter?.state === BluetoothAdapterState.Blocked   // rfkill / airplane

    function setEnabled(on: bool): void {
        if (adapter) adapter.enabled = on
    }

    // ── Devices ──────────────────────────────────────
    readonly property var devices: Bluetooth.devices.values
        .filter(d => d.paired)
        .sort((a, b) => (a.name || a.address).toLowerCase()
            .localeCompare((b.name || b.address).toLowerCase()))

    readonly property var connectedDevices: devices.filter(d => d.connected)
    readonly property bool anyConnected: connectedCount > 0
    readonly property var connectedNames: connectedDevices.map(d => d.name || d.address)
    readonly property int connectedCount: connectedNames.length

    function toggle(device): void {
        if (!device) return
        if (device.connected) device.disconnect()
        else device.connect()
    }
}

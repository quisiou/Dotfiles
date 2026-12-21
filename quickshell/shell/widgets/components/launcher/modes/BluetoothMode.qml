/* quickshell/shell/widgets/components/launcher/modes/BluetoothMode.qml */


import QtQuick
import Quickshell
import qs.singletons.services
import qs.singletons.theme

Item {
    id: root

    // ── Public API — mode descriptor (duck-typed, consumed by Launcher) ────
    readonly property string prefix:      "bluetooth"
    readonly property string label:       "Bluetooth"
    readonly property string placeholder: "Select device to toggle connection"
    readonly property string icon: Icons.svg("bluetooth-active")
    readonly property string displayMode: "items"

    // ── Public API — reactive entries ───────────────────────────────────────
    // Plain property (not a function): Launcher's Instantiator listens for
    // entriesChanged and calls refresh() automatically, so nothing external
    // needs to know when Bluetooth state changes.
    property var entries: BluetoothService.devices.map(dev => ({
        id:       "bt:" + dev.address,
        name:     dev.name,
        icon:     dev.icon ? Quickshell.iconPath(dev.icon) : "",
        comment:  dev.address + " · " + (dev.connected ? "Connected " + Icons.glyph("check") : "Disconnected"),
        stayOpen: true,
        action:   () => BluetoothService.toggle(dev)
    }))
}

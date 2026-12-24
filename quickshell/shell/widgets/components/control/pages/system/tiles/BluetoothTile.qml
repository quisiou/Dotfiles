/* quickshell/shell/widgets/components/control/pages/system/tiles/BluetoothTile.qml */


pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import Quickshell
import qs.singletons.theme
import qs.singletons.services
import qs.widgets.components.control.pages.system.controls
import qs.widgets.base

QuickTile {
    id: tile

    // ── State ───────────────────────────────────────

    readonly property string _btSubtitle: {
        if (!BluetoothService.enabled) return "Off"
        const names = BluetoothService.connectedNames
        if (names.length === 0) return "On"
        if (names.length === 1) return names[0]
        return names.length + " connected"
    }

    // Flat list for the Bluetooth block: labels and devices in one model
    readonly property var _btEntries: {
        if (!BluetoothService.enabled)
            return [{ key: "off", kind: "note", text: "Turn on Bluetooth to scan for devices" }]

        const out = [{ key: "h-paired", kind: "label", text: "Paired" }]
        for (const d of BluetoothService.devices)
            out.push({ key: d.address, kind: "device", device: d })
        if (BluetoothService.devices.length === 0)
            out.push({ key: "n-paired", kind: "note", text: "No paired devices" })

        out.push({ key: "h-avail", kind: "label", text: "Available" })
        for (const d of BluetoothService.discovered)
            out.push({ key: d.address, kind: "device", device: d })
        if (BluetoothService.discovered.length === 0)
            out.push({ key: "n-avail", kind: "note",
                       text: BluetoothService.scanning ? "Looking for devices…" : "No devices found" })
        return out
    }

    // ── View ────────────────────────────────────────
    icon: BluetoothService.enabled ? Icons.glyph("bluetooth") : Icons.glyph("bluetooth-off")
    iconSource: Icons.svg(BluetoothService.iconName)
    title: "Bluetooth"
    subtitle: tile._btSubtitle
    active: BluetoothService.enabled
    expandable: true
    onSwitched: BluetoothService.setEnabled(!BluetoothService.enabled)

    // Scan only while this block is open (collapse on tab switch covers leave())
    onExpandedChanged: BluetoothService.scanning = expanded

    details: Item {
        anchors.fill: parent

        ListView {
            id: btList
            anchors { fill: parent }
            clip: true
            boundsBehavior: Flickable.StopAtBounds

            ScrollBar.vertical: ListBar { id: btBar; endInset: 12; rowGap: 5 }    // rows inset themselves by 8

            // Identity by key: new devices are inserted without resetting the list
            model: ScriptModel {
                values: tile._btEntries
                objectProp: "key"
            }

            delegate: Item {
                id: entry
                required property var modelData

                width: btList.width - (btBar.shown ? btBar.gutter : 0)    // keep clear of the scroll bar
                height: modelData.kind === "device" ? 44
                      : modelData.kind === "label"  ? 32 : 36

                Loader {
                    anchors.fill: parent
                    sourceComponent: entry.modelData.kind === "device" ? deviceRow
                                   : entry.modelData.kind === "label"  ? sectionLabel
                                   : noteText
                }

                Component {
                    id: deviceRow
                    ListRow {
                        readonly property var d: entry.modelData.device
                        glyph: Icons.bluetoothDevice(d?.icon)
                        title: d ? (d.name || d.address) : ""
                        status: BluetoothService.statusOf(d)
                        highlighted: d?.connected ?? false
                        working: BluetoothService.workingOf(d)
                        trailingText: (highlighted && (d?.batteryAvailable ?? false))
                                      ? Math.round(d.battery * 100) + "%" : ""
                        forgettable: d?.paired ?? false
                        onActivated: BluetoothService.activate(d)
                        onForgetRequested: BluetoothService.forget(d)
                    }
                }
                Component {
                    id: sectionLabel
                    SectionLabel {
                        text: entry.modelData.text
                        busy: entry.modelData.key === "h-avail" && BluetoothService.scanning
                    }
                }
                Component {
                    id: noteText
                    Text {
                        leftPadding: 16
                        verticalAlignment: Text.AlignVCenter
                        text: entry.modelData.text
                        font.pixelSize: 13
                        color: tile.c["FG_MUTED"]
                    }
                }
            }
        }
    }
}

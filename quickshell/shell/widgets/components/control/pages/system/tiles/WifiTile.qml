/* quickshell/shell/widgets/components/control/pages/system/tiles/WifiTile.qml */


pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import Quickshell
import qs.singletons.theme
import qs.singletons.services
import qs.widgets.components.control.pages.system.controls
import qs.widgets.components.control.pages.system.wifi
import qs.widgets.base

QuickTile {
    id: tile

    // ── State ───────────────────────────────────────

    readonly property string _wifiSubtitle: {
        if (NetworkService.connectionType === "ethernet")   return "Ethernet"
        if (!NetworkService.enabled)                        return "Off"
        if (NetworkService.connectionType === "wifi")       return NetworkService.ssid
        return "Not connected"
    }

    // While a sign-in form is open the list is frozen, so nothing is rebuilt or reordered
    // under the form. It unfreezes as soon as the form closes.
    property var _frozenNetworks: null

    readonly property var _shownNetworks: _frozenNetworks ?? NetworkService.networks

    function _updateFreeze() {
        const open = NetworkService.promptFor !== null || NetworkService.adding
        _frozenNetworks = open ? NetworkService.networks.slice() : null
    }

    Connections {
        target: NetworkService
        function onPromptForChanged() { tile._updateFreeze() }
        function onAddingChanged() { tile._updateFreeze() }
    }

    property string _wifiTab: "nearby"      // "nearby" | "saved"

    // Saved tab: every saved profile. Those that are in the scan use the live network
    // (so connect, signal and disconnect work); the rest use the profile object.
    readonly property var _savedRows: {
        const scan = tile._shownNetworks
        const rows = []
        for (const p of NetworkService.savedProfiles) {
            const live = scan.find(n => n && n.name === p.ssid && p.name === p.ssid) ?? null
            rows.push(live ?? p)
        }
        return rows.sort((a, b) =>
            (Number(b.connected) - Number(a.connected))
            || (Number(!b.savedOnly) - Number(!a.savedOnly))
            || a.name.toLowerCase().localeCompare(b.name.toLowerCase()))
    }

    // Flat list for the Wi-Fi block
    readonly property var _wifiEntries: {
        if (!NetworkService.enabled)
            return [{ key: "off", kind: "note", text: "Turn on Wi-Fi to scan for networks" }]

        const out = []
        const saved = tile._wifiTab === "saved"
        for (const n of (saved ? tile._savedRows : tile._shownNetworks)) {
            if (!n) continue                    // a frozen network can disappear
            out.push({ key: saved ? "s-" + (n.uuid ?? n.name) : n.name,
                       kind: "network", network: n })

            if (NetworkService.promptFor === n) {
                const kind = NetworkService.promptKind(n)
                if (kind === "psk")
                    out.push({ key: (NetworkService.editing ? "pe-" : "pw-") + n.name,
                        kind: NetworkService.editing ? "pskedit" : "password", network: n })
                else if (kind === "eap" || kind === "leap")
                    out.push({ key: "eap-" + n.name, kind: "enterprise", network: n })
            }
        }

        if (out.length === 0)
            out.push({ key: "empty", kind: "note",
                       text: saved ? "No saved networks"
                           : NetworkService.scanning ? "Looking for networks…" : "No networks found" })

        out.push({ key: "add", kind: "add" })
        return out
    }

    // ── View ────────────────────────────────────────
    icon: NetworkService.enabled ? Icons.glyph("wifi") : Icons.glyph("wifi-off")
    iconSource: Icons.svg(NetworkService.iconName)
    title: "Network"
    subtitle: tile._wifiSubtitle
    active: NetworkService.enabled
    knobLocked: NetworkService.connectionType === "ethernet"
    expandable: true
    onSwitched: NetworkService.setEnabled(!NetworkService.enabled)

    // Scan only while this block is open
    onExpandedChanged: {
        NetworkService.scanning = expanded
        if (expanded) {
            tile._wifiTab = "nearby"
            NetworkService.refreshSaved()
        }
    }

    details: Item {
        anchors.fill: parent

        EntSeg {
            id: wifiTabs
            visible: NetworkService.enabled
            anchors { top: parent.top; left: parent.left; right: parent.right
                      topMargin: 2; leftMargin: 12; rightMargin: 12 }
            options: [["nearby", "Nearby"],
                      ["saved", "Saved (" + NetworkService.savedProfiles.length + ")"]]
            current: tile._wifiTab
            onPicked: value => {
                NetworkService.cancelPrompt()
                NetworkService.cancelAdd()
                tile._wifiTab = value
                Qt.callLater(() => wifiList.positionViewAtBeginning())
            }
        }

        ListView {
            id: wifiList
            anchors { fill: parent; topMargin: wifiTabs.visible ? 44 : 0 }
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            cacheBuffer: 100000     // short list: keep all rows alive so contentHeight is exact, not estimated

            ScrollBar.vertical: ListBar { id: wifiBar; endInset: 12; rowGap: 5 }    // rows inset themselves by 8

            model: ScriptModel {
                values: tile._wifiEntries
                objectProp: "key"
            }

            delegate: Item {
                id: wEntry
                required property var modelData

                // What the loaded row wants to be (forms size themselves)
                readonly property real _wanted: (entryLoader.item as Item)?.implicitHeight ?? 0

                width: wifiList.width - (wifiBar.shown ? wifiBar.gutter : 0)    // keep clear of the scroll bar
                height: modelData.kind === "network" ? 44
                      : modelData.kind === "password" ? 56
                      : (modelData.kind === "enterprise" || modelData.kind === "pskedit") ? _wanted
                      : modelData.kind === "add" ? (_wanted > 0 ? _wanted : 44)
                      : 36

                Loader {
                    id: entryLoader
                    anchors.fill: parent
                    sourceComponent: wEntry.modelData.kind === "network" ? networkRow
                                   : wEntry.modelData.kind === "password" ? passwordRow
                                   : wEntry.modelData.kind === "enterprise" ? enterpriseRow
                                   : wEntry.modelData.kind === "pskedit" ? pskEditRow
                                   : wEntry.modelData.kind === "add" ? addRow
                                   : wifiNote
                }

                Component {
                    id: networkRow
                    ListRow {
                        readonly property var n: wEntry.modelData.network
                        glyph: n?.savedOnly ? Icons.glyph("wifi-off") : Icons.glyph("wifi")
                        iconSource: n?.savedOnly ? ""
                            : Icons.svg(NetworkService.signalIconName(Math.round((n?.signalStrength ?? 0) * 100)))
                        title: n?.name ?? ""
                        status: NetworkService.statusOf(n)
                        highlighted: n?.connected ?? false
                        working: NetworkService.workingOf(n)
                        lock: NetworkService.secured(n)
                        forgettable: n?.known ?? false
                        editable: NetworkService.promptKind(n) !== ""
                        formOpen: NetworkService.promptFor === n
                        onEditRequested: NetworkService.promptFor === n
                                         ? NetworkService.cancelPrompt()
                                         : NetworkService.edit(n)
                        onActivated: NetworkService.activate(n)
                        onForgetRequested: NetworkService.forget(n)
                    }
                }
                Component {
                    id: passwordRow
                    PasswordRow {
                        hint: NetworkService.wrongPassword ? "Wrong password, try again" : "Password"
                        onSubmitted: psk => NetworkService.submitPassword(psk)
                        onCancelled: NetworkService.cancelPrompt()
                    }
                }
                Component {
                    id: enterpriseRow
                    EnterpriseRow {
                        kind: NetworkService.promptKind(wEntry.modelData.network)
                        wrong: NetworkService.wrongPassword
                        editing: NetworkService.editing
                        profile: NetworkService.profile
                        onSubmitted: cfg => NetworkService.submitEnterprise(cfg)
                        onCancelled: NetworkService.cancelPrompt()
                        onForgetRequested: NetworkService.forget(wEntry.modelData.network)
                    }
                }
                Component {
                    id: pskEditRow
                    PskEditRow {
                        profile: NetworkService.profile
                        onSubmitted: (psk, auto) => NetworkService.savePsk(psk, auto)
                        onCancelled: NetworkService.cancelPrompt()
                        onForgetRequested: NetworkService.forget(wEntry.modelData.network)
                    }
                }
                Component {
                    id: addRow
                    AddNetworkRow {
                        open: NetworkService.adding
                        busy: NetworkService.addBusy
                        error: NetworkService.addError
                        onToggled: NetworkService.adding ? NetworkService.cancelAdd()
                                                         : NetworkService.startAdd()
                        onSubmitted: cfg => NetworkService.addNetwork(cfg)
                    }
                }
                Component {
                    id: wifiNote
                    Text {
                        leftPadding: 16
                        verticalAlignment: Text.AlignVCenter
                        text: wEntry.modelData.text
                        font.pixelSize: 13
                        color: tile.c["FG_MUTED"]
                    }
                }
            }
        }

        // Bring the "Add network…" form into view once, when it opens
        Timer {
            id: scrollToAdd
            interval: 60
            onTriggered: wifiList.positionViewAtIndex(wifiList.count - 1, ListView.Beginning)
        }
        Connections {
            target: NetworkService
            function onAddingChanged() {
                if (NetworkService.adding) scrollToAdd.restart()
            }
        }
    }
}

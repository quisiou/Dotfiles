/* quickshell/shell/widgets/components/control/pages/SystemPage.qml */


pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import ElysianShell.Theme
import ElysianShell.Services
import "../../../base"
import "system/controls"
import "system/wifi"

Item {
    id: root

    // The page is as tall as its left quickGrid
    implicitHeight: quickGrid.implicitHeight

    signal sessionRequested()
    signal screenshotRequested()

    readonly property var _c: Colors.map
    readonly property real _leftWidth: (width - 14) * 0.565

    // ── Derived state ────────────────────────────────

    readonly property string _wifiSubtitle: {
        if (!NetworkService.enabled)                        return "Off"
        if (NetworkService.connectionType === "wifi")       return NetworkService.ssid
        if (NetworkService.connectionType === "ethernet")   return "Ethernet"
        return "Not connected"
    }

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
        function onPromptForChanged() { root._updateFreeze() }
        function onAddingChanged() { root._updateFreeze() }
    }

    property string _wifiTab: "nearby"      // "nearby" | "saved"

    // Saved tab: every saved profile. Those that are in the scan use the live network
    // (so connect, signal and disconnect work); the rest use the profile object.
    readonly property var _savedRows: {
        const scan = root._shownNetworks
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
        const saved = root._wifiTab === "saved"
        for (const n of (saved ? root._savedRows : root._shownNetworks)) {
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

    // Flat list for the sound block: Output, then Input
    readonly property var _audioEntries: {
        const out = [{ key: "h-out", kind: "label", text: "Output" }]
        for (const n of VolumeService.outputs)
            out.push({ key: "o-" + n.id, kind: "device", node: n })
        if (VolumeService.outputs.length === 0)
            out.push({ key: "n-out", kind: "note", text: "No output devices" })

        out.push({ key: "h-in", kind: "label", text: "Input" })
        for (const n of VolumeService.inputs)
            out.push({ key: "i-" + n.id, kind: "device", node: n })
        if (VolumeService.inputs.length === 0)
            out.push({ key: "n-in", kind: "note", text: "No input devices" })

        out.push({ key: "h-apps", kind: "label", text: "Apps" })
        for (const n of VolumeService.apps)
            out.push({ key: "a-" + n.id, kind: "app", node: n })
        if (VolumeService.apps.length === 0)
            out.push({ key: "n-apps", kind: "note", text: "Nothing is playing" })

        return out
    }

    // Called when opening a page
    function refresh() {
        NetworkService.active = true
    }

    // Called after completely switching to another page (animation finished)
    function leave() {
        NetworkService.active = false
        quickGrid.current?.collapseImmediately()     // never leave a block open behind
    }

    // Escape closes the open block first; otherwise it reaches the control center
    Keys.onEscapePressed: event => {
        event.accepted = quickGrid.current !== null
        quickGrid.collapseCurrent()
    }

    // ── Local components ─────────────────────────────

    // ── Enterprise Wi-Fi form ────────────────────────

    // ── Layout ───────────────────────────────────────

    RowLayout {
        anchors.fill: parent
        spacing: 14

        // ── Left: toggles + sliders, as one Grid ─────
        Grid {
            id: quickGrid

            Layout.fillWidth: false
            Layout.fillHeight: false
            Layout.preferredWidth: root._leftWidth
            Layout.maximumWidth: root._leftWidth
            Layout.alignment: Qt.AlignTop

            implicitWidth: root._leftWidth      // avoids a loop through blockWidth
            columns: 2
            rows: 18                            // 3 tile rows x 4 + 2 sliders x 3
            spacing: 10
            blockWidth: (width - spacing) / columns
            blockHeight: 6

            QuickTile {
                column: 0; row: 0
                icon: NetworkService.enabled ? Icons.glyph("wifi") : Icons.glyph("wifi-off")
                iconSource: Icons.svg(NetworkService.iconName)
                title: "Wi-Fi"
                subtitle: root._wifiSubtitle
                active: NetworkService.enabled
                expandable: true
                onSwitched: NetworkService.setEnabled(!NetworkService.enabled)

                // Scan only while this block is open
                onExpandedChanged: {
                    NetworkService.scanning = expanded
                    if (expanded) {
                        root._wifiTab = "nearby"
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
                        current: root._wifiTab
                        onPicked: value => {
                            NetworkService.cancelPrompt()
                            NetworkService.cancelAdd()
                            root._wifiTab = value
                            Qt.callLater(() => wifiList.positionViewAtBeginning())
                        }
                    }

                    ListView {
                        id: wifiList
                        anchors { fill: parent; topMargin: wifiTabs.visible ? 44 : 0 }
                        clip: true
                        boundsBehavior: Flickable.StopAtBounds
                        cacheBuffer: 100000     // short list: keep all rows alive so contentHeight is exact, not estimated

                        ScrollBar.vertical: ListBar {}

                        model: ScriptModel {
                            values: root._wifiEntries
                            objectProp: "key"
                        }

                        delegate: Item {
                            id: wEntry
                            required property var modelData

                            // What the loaded row wants to be (forms size themselves)
                            readonly property real _wanted: (entryLoader.item as Item)?.implicitHeight ?? 0

                            width: wifiList.width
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
                                    color: root._c["FG_MUTED"]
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

            QuickTile {
                column: 1; row: 0
                icon: Icons.glyph("focus")
                title: "Focus"
                subtitle: active ? "On" : "Off"
                active: NotificationService.dnd
                onSwitched: NotificationService.dnd = !NotificationService.dnd
            }

            QuickTile {
                column: 0; row: 4
                icon: BluetoothService.enabled ? Icons.glyph("bluetooth") : Icons.glyph("bluetooth-off")
                iconSource: Icons.svg(BluetoothService.iconName)
                title: "Bluetooth"
                subtitle: root._btSubtitle
                active: BluetoothService.enabled
                expandable: true
                onSwitched: BluetoothService.setEnabled(!BluetoothService.enabled)

                // Scan only while this block is open (collapse on tab switch covers leave())
                onExpandedChanged: BluetoothService.scanning = expanded

                details: Item {
                    anchors.fill: parent

                    ListView {
                        id: btList
                        anchors.fill: parent
                        clip: true
                        boundsBehavior: Flickable.StopAtBounds

                        ScrollBar.vertical: ListBar {}

                        // Identity by key: new devices are inserted without resetting the list
                        model: ScriptModel {
                            values: root._btEntries
                            objectProp: "key"
                        }

                        delegate: Item {
                            id: entry
                            required property var modelData

                            width: btList.width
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
                                    color: root._c["FG_MUTED"]
                                }
                            }
                        }
                    }
                }
            }

            QuickTile {
                column: 1; row: 4
                icon: Icons.glyph("night")
                title: "Night light"
                subtitle: active ? NightLightService.temperature + " K" : "Off"
                active: NightLightService.enabled
                onSwitched: NightLightService.setEnabled(!NightLightService.enabled)
            }

            QuickTile {
                column: 0; row: 8
                icon: Icons.glyph("airplane")
                iconSource: Icons.svg(active ? "airplane-mode-active" : "airplane-mode-disabled")
                title: "Airplane mode"
                subtitle: active ? "On" : "Off"
                active: AirplaneService.enabled
                onSwitched: AirplaneService.setEnabled(!AirplaneService.enabled)
            }

            QuickTile {
                id: powerTile
                column: 1; row: 8
                icon: Icons.glyph("power")
                title: "Power mode"
                subtitle: PowerProfileService.label
                active: !PowerProfileService.balanced
                expandable: true
                hideHeaderWhenExpanded: true
                onSwitched: PowerProfileService.cycle()     // knob still cycles quickly

                // Picker geometry: the current mode stays exactly where the tile was
                readonly property real _pad: 6
                readonly property real _gap: 4
                readonly property int  _count: PowerProfileService.modes.length
                readonly property int  _balancedIndex: PowerProfileService.modes.findIndex(
                                           m => m.profile === "balanced")
                readonly property int  _index: _balancedIndex >= 0 ? _balancedIndex
                                                    : Math.floor(_count / 2)
                readonly property real _homeY: row * (quickGrid.blockHeight + quickGrid.spacing)
                readonly property real _p: expandedHeight > collapsedHeight
                    ? Math.max(0, Math.min(1, (height - collapsedHeight) / (expandedHeight - collapsedHeight)))
                    : 0

                cornerRadius: collapsedHeight / 2 + _pad
                scrimRadius: 16                             // keep the backdrop's quickGrid corners
                detailsTop: 0                               // rows start at the very top

                expandedX: column * (quickGrid.blockWidth + quickGrid.spacing)
                expandedWidth: quickGrid.blockWidth
                expandedHeight: _count * collapsedHeight + (_count - 1) * _gap + 2 * _pad
                expandedY: Math.max(0, Math.min(quickGrid.height - expandedHeight,
                               _homeY - _pad - _index * (collapsedHeight + _gap)))

                details: Item {
                    anchors.fill: parent

                    Column {
                        anchors { fill: parent; margins: powerTile._pad }
                        spacing: powerTile._gap

                        Repeater {
                            model: PowerProfileService.modes

                            delegate: Item {
                                id: opt
                                required property var modelData
                                required property int index
                                readonly property bool selected: modelData.profile === PowerProfileService.current

                                width: parent.width
                                height: powerTile.collapsedHeight

                                readonly property real _slotY: powerTile.y + powerTile._pad
                                    + index * (powerTile.collapsedHeight + powerTile._gap)

                                transform: Translate {
                                    y: opt.selected ? (1 - powerTile._p) * (powerTile._homeY - opt._slotY) : 0
                                }

                                Rectangle {
                                    anchors.fill: parent
                                    radius: height / 2
                                    color: opt.selected ? powerTile.c["BG_ACTIVE"]
                                         : optHover.hovered ? Qt.alpha(powerTile.c["BG_ACTIVE"], 0.5)
                                         : "transparent"
                                    Behavior on color { ColorAnimation { duration: 120 } }
                                }

                                HoverHandler { id: optHover }

                                Rectangle {
                                    id: optKnob
                                    height: opt.height - 2 * powerTile._inset
                                    width: height
                                    radius: width / 2
                                    anchors { left: parent.left; leftMargin: powerTile._inset; verticalCenter: parent.verticalCenter }
                                    color: opt.selected ? powerTile.c["ACCENT_LOW"] : powerTile.c["BG_SELECTED"]
                                    Behavior on color { ColorAnimation { duration: 150 } }

                                    Text {
                                        anchors.centerIn: parent
                                        text: Icons.glyph("power-" + opt.modelData.key)
                                        font.family: powerTile.iconFont
                                        font.pixelSize: Math.round(optKnob.width * 0.45)
                                        color: opt.selected ? powerTile.c["BG_DEEP"] : powerTile.c["FG_MUTED"]
                                    }
                                }

                                Column {
                                    anchors {
                                        left: optKnob.right; leftMargin: 10
                                        right: optCheck.left; rightMargin: 10
                                        verticalCenter: parent.verticalCenter
                                    }
                                    spacing: 0
                                    Text {
                                        width: parent.width
                                        text: opt.modelData.label
                                        elide: Text.ElideRight
                                        font.pixelSize: 14
                                        font.bold: true
                                        color: powerTile.c["FG"]
                                    }
                                    Text {
                                        width: parent.width
                                        text: opt.modelData.hint
                                        elide: Text.ElideRight
                                        font.pixelSize: 12
                                        color: powerTile.c["FG_MUTED"]
                                    }
                                }

                                Text {
                                    id: optCheck
                                    visible: opt.selected
                                    anchors { right: parent.right; rightMargin: 16; verticalCenter: parent.verticalCenter }
                                    text: Icons.glyph("check-md")         // nf-md-check
                                    font.family: powerTile.iconFont
                                    font.pixelSize: 18
                                    color: powerTile.c["ACCENT_LOW"]
                                }

                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        PowerProfileService.setProfile(opt.modelData.profile)
                                        powerTile.collapse()
                                    }
                                }
                            }
                        }
                    }
                }
            }

            QuickSlider {
                column: 0; row: 12
                icon: Icons.glyph("brightness")
                value: BrightnessService.value
                onMoved: v => BrightnessService.setValue(Math.max(0.02, v))   // never go fully black
            }

            QuickSlider {
                column: 0; row: 15
                icon: VolumeService.muted ? Icons.glyph("volume-off") : Icons.glyph("volume")
                value: VolumeService.volume
                dimmed: VolumeService.muted
                expandable: true
                onMoved: v => VolumeService.setVolume(v)
                onIconClicked: VolumeService.toggleMute()

                // Track and bind the output devices only while this block is open
                onExpandedChanged: VolumeService.listing = expanded

                details: Item {
                    anchors.fill: parent

                    ListView {
                        id: audioList
                        anchors.fill: parent
                        clip: true
                        boundsBehavior: Flickable.StopAtBounds

                        ScrollBar.vertical: ListBar {}

                        model: ScriptModel {
                            values: root._audioEntries
                            objectProp: "key"
                        }

                        delegate: Item {
                            id: aEntry
                            required property var modelData

                            width: audioList.width
                            height: (modelData.kind === "device" || modelData.kind === "app") ? 44
                                  : modelData.kind === "label" ? 32 : 36

                            Loader {
                                anchors.fill: parent
                                sourceComponent: aEntry.modelData.kind === "device" ? audioRow
                                               : aEntry.modelData.kind === "app"    ? appRow
                                               : aEntry.modelData.kind === "label"  ? audioLabel
                                               : audioNote
                            }

                            Component {
                                id: audioRow
                                ListRow {
                                    readonly property var nd: aEntry.modelData.node
                                    readonly property bool isMic: !!nd && !nd.isSink
                                    readonly property bool isDef: VolumeService.isDefault(nd)
                                    readonly property bool micMuted: isMic && VolumeService.nodeMuted(nd)

                                    glyph: Icons.audioKind(micMuted ? "mic-off" : VolumeService.kindOf(nd))
                                    title: VolumeService.labelOf(nd)
                                    status: micMuted ? "Muted"
                                          : isDef ? "In use · " + VolumeService.subtitleOf(nd)
                                          : VolumeService.subtitleOf(nd)
                                    statusAlert: micMuted
                                    highlighted: isDef

                                    // Mute button: only on the microphone in use
                                    actionGlyph: (isMic && isDef) ? Icons.audioKind(micMuted ? "mic-off" : "mic") : ""
                                    actionAlert: micMuted
                                    onActionClicked: VolumeService.toggleNodeMute(nd)

                                    onActivated: VolumeService.setDefault(nd)
                                }
                            }
                            Component {
                                id: appRow
                                ListRow {
                                    readonly property var nd: aEntry.modelData.node
                                    glyph: Icons.audioKind("app")
                                    iconSource: VolumeService.appIconOf(nd)
                                    iconTinted: false
                                    title: VolumeService.appLabelOf(nd)
                                    status: VolumeService.nodeMuted(nd) ? "Muted" : ""
                                    slider: VolumeService.nodeVolume(nd)
                                    sliderDimmed: VolumeService.nodeMuted(nd)
                                    onSliderMoved: v => VolumeService.setNodeVolume(nd, v)
                                    onActivated: VolumeService.toggleNodeMute(nd)
                                }
                            }
                            Component {
                                id: audioLabel
                                SectionLabel { text: aEntry.modelData.text }
                            }
                            Component {
                                id: audioNote
                                Text {
                                    leftPadding: 16
                                    verticalAlignment: Text.AlignVCenter
                                    text: aEntry.modelData.text
                                    font.pixelSize: 13
                                    color: root._c["FG_MUTED"]
                                }
                            }
                        }
                    }
                }
            }
        }

        // ── Right: header buttons + network, dimmed while a block is open ──
        Item {
            id: rightArea
            Layout.fillWidth: true
            Layout.fillHeight: true

            ColumnLayout {
                anchors.fill: parent
                spacing: 10

                opacity: quickGrid.current ? 1 - quickGrid.current.scrimOpacity : 1
                Behavior on opacity { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }

                RowLayout {
                    Layout.fillWidth: true
                    Layout.fillHeight: false
                    Layout.preferredHeight: 40
                    spacing: 10

                    // Battery chip (status only)
                    Rectangle {
                        visible: BatteryService.hasBattery
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        radius: height / 2
                        color: root._c["BG_FOCUSED"]
                        border.width: 1
                        border.color: Qt.alpha(root._c["FG"], 0.07)

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 16
                            anchors.rightMargin: 16
                            spacing: 10

                            BatteryIcon {
                                percent: BatteryService.chargePercent
                                charging: BatteryService.charging
                            }

                            Text {
                                text: BatteryService.shortState
                                font.pixelSize: 13
                                color: root._c["FG_MUTED"]
                            }
                            Item { Layout.fillWidth: true }
                            Text {
                                text: BatteryService.chargePercent + "%"
                                font.pixelSize: 14
                                font.bold: true
                                color: root._c["FG"]
                            }
                        }
                    }
                    Item { visible: !BatteryService.hasBattery; Layout.fillWidth: true }

                    CircleButton {
                        Layout.preferredWidth: 40
                        Layout.preferredHeight: 40
                        icon: Icons.glyph("camera")
                        onClicked: root.screenshotRequested()
                    }
                    CircleButton {
                        Layout.preferredWidth: 40
                        Layout.preferredHeight: 40
                        icon: Icons.glyph("session")
                        iconColor: root._c["ANSI_RED"]
                        onClicked: root.sessionRequested()
                    }
                }

                NetworkCard {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                }
            }

            // Clicking the dimmed right side closes the open block
            MouseArea {
                anchors.fill: parent
                enabled: quickGrid.current !== null
                onClicked: quickGrid.collapseCurrent()
            }
        }
    }
}

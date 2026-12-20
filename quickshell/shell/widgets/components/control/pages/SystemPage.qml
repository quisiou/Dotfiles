/* quickshell/shell/widgets/components/control/pages/SystemPage.qml */


pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Effects
import QtQuick.Layouts
import QtQuick.Shapes
import Quickshell
import ElysianShell.Themes
import ElysianShell.Services
import "../../../base"

Item {
    id: root

    // The page is as tall as its left quickGrid
    implicitHeight: quickGrid.implicitHeight

    signal sessionRequested()
    signal screenshotRequested()

    readonly property var _c: ActiveTheme.colors
    readonly property real _leftWidth: (width - 14) * 0.565

    // Nerd Font (Material Design) glyphs, all in one place. If one shows as an
    // empty box, fix its code point here.
    readonly property var _i: ({
        wifi:         String.fromCodePoint(0xF05A9),
        wifiOff:      String.fromCodePoint(0xF05AA),
        bluetooth:    String.fromCodePoint(0xF00AF),
        bluetoothOff: String.fromCodePoint(0xF00B2),
        airplane:     String.fromCodePoint(0xF001D),
        focus:        String.fromCodePoint(0xF0377),
        night:        String.fromCodePoint(0xF0594),
        power:        String.fromCodePoint(0xF04C5),
        brightness:   String.fromCodePoint(0xF05A8),
        volume:       String.fromCodePoint(0xF057E),
        volumeOff:    String.fromCodePoint(0xF0581),
        camera:       String.fromCodePoint(0xF0100),
        session:      String.fromCodePoint(0xF0425),
        saver:        String.fromCodePoint(0xF032A),
        balanced:     String.fromCodePoint(0xF05D1),
        performance:  String.fromCodePoint(0xF0241)
    })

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

    // ── Icons (SVG) ──────────────────────────────────

    readonly property string _icons: Quickshell.shellDir + "/assets/icons/"

    function _signalIcon(percent) {
        if (percent === 0)  return _icons + "network-wireless-acquiring.svg"
        if (percent >= 80)  return _icons + "network-wireless-80.svg"
        if (percent >= 60)  return _icons + "network-wireless-60.svg"
        if (percent >= 40)  return _icons + "network-wireless-40.svg"
        return _icons + "network-wireless-20.svg"
    }

    readonly property string _wifiIcon: {
        if (NetworkService.connectionType === "ethernet") return _icons + "network-wired.svg"
        if (!NetworkService.enabled)                      return _icons + "network-wireless-offline.svg"
        return _signalIcon(NetworkService.strength)
    }

    readonly property string _btIcon: {
        if (!BluetoothService.enabled)      return _icons + "bluetooth-disabled.svg"
        if (BluetoothService.anyConnected)  return _icons + "bluetooth-paired.svg"
        return _icons + "bluetooth-active.svg"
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

    // BlueZ icon name -> Nerd Font glyph
    function _deviceGlyph(name) {
        const n = name ?? ""
        if (n.startsWith("audio-headset") || n.startsWith("audio-headphones"))
            return String.fromCodePoint(0xF02CB)    // headphones
        if (n.startsWith("audio-"))      return String.fromCodePoint(0xF04C3)    // speaker
        if (n === "input-keyboard")      return String.fromCodePoint(0xF030C)
        if (n === "input-mouse")         return String.fromCodePoint(0xF037D)
        if (n === "input-gaming")        return String.fromCodePoint(0xF0297)
        if (n === "phone")               return String.fromCodePoint(0xF011C)
        if (n === "computer")            return String.fromCodePoint(0xF0322)
        if (n === "video-display")       return String.fromCodePoint(0xF0379)
        if (n === "printer")             return String.fromCodePoint(0xF042A)
        return root._i.bluetooth
    }

    // Audio device kind (from VolumeService.kindOf) -> Nerd Font glyph
    function _audioGlyph(kind) {
        switch (kind) {
        case "bluetooth":
        case "headphones": return String.fromCodePoint(0xF02CB)    // headphones
        case "hdmi":       return String.fromCodePoint(0xF0379)    // monitor
        case "usb":        return String.fromCodePoint(0xF0553)    // usb
        case "webcam":     return String.fromCodePoint(0xF0567)    // webcam
        case "mic":        return String.fromCodePoint(0xF036C)    // microphone
        case "mic-off":    return String.fromCodePoint(0xF036D)    // microphone off
        case "app":        return String.fromCodePoint(0xF0387)    // music note
        default:           return String.fromCodePoint(0xF04C3)    // speaker
        }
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

    // A GridBlock that collapses as a capsule and morphs into a normal block when expanded.
    // `details` holds the expanded content, shown under the header.
    component PillBlock: GridBlock {
        id: pill

        readonly property var c: ActiveTheme.colors
        readonly property string iconFont: "JetBrainsMono Nerd Font"
        property alias details: detailsArea.data
        property real detailsTop: collapsedHeight

        cornerRadius: 16
        expandInset: 0                      // cover the whole quickGrid, not quickGrid minus spacing
        scrimRadius: cornerRadius

        radius: expanded ? cornerRadius : collapsedHeight / 2
        Behavior on radius {
            enabled: pill._animate
            NumberAnimation { duration: pill.animationDuration; easing.type: Easing.OutCubic }
        }

        border.width: 1
        border.color: Qt.tint(c["BG_FOCUSED"], Qt.alpha(c["FG"], 0.07))

        color: (!expanded && hover.hovered) ? c["BG_ACTIVE"] : c["BG_FOCUSED"]
        Behavior on color { ColorAnimation { duration: 120 } }

        HoverHandler { id: hover }

        // Clicks in the expanded body must not fall through to the scrim
        MouseArea {
            anchors { fill: parent; topMargin: pill.detailsTop }
            enabled: pill.expanded
        }

        Item {
            id: detailsArea
            anchors { fill: parent; topMargin: pill.detailsTop }
            opacity: pill.expanded ? 1 : 0
            visible: opacity > 0
            Behavior on opacity { NumberAnimation { duration: pill.animationDuration / 2 } }
        }
    }

    // Classic pill switch (Android/Ubuntu style)
    component ToggleSwitch: Item {
        id: sw

        property bool checked: false
        signal toggled()

        readonly property var c: ActiveTheme.colors

        implicitWidth: 46
        implicitHeight: 26
        width: implicitWidth
        height: implicitHeight

        Rectangle {
            anchors.fill: parent
            radius: height / 2
            color: sw.checked ? sw.c["ACCENT_LOW"] : sw.c["BG_SELECTED"]
            Behavior on color { ColorAnimation { duration: 150 } }
        }

        Rectangle {
            width: sw.height - 6
            height: width
            radius: width / 2
            y: 3
            x: sw.checked ? sw.width - width - 3 : 3
            color: sw.checked ? sw.c["BG_DEEP"] : sw.c["FG_MUTED"]

            Behavior on x { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }
            Behavior on color { ColorAnimation { duration: 150 } }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: sw.toggled()
        }
    }

    // Pill with a round knob. Knob -> switched(). Body -> expand (or switched(), if not expandable).
    // While expanded, the knob gives way to a switch at the top right.
    component QuickTile: PillBlock {
        id: tile

        rowSpan: 4

        property string icon: ""
        property string iconSource: ""      // optional SVG, replaces the glyph
        property string title: ""
        property string subtitle: ""
        property bool active: false
        property bool expandable: false
        property bool hideHeaderWhenExpanded: false

        // Expanded tiles show a switch instead of the knob
        readonly property bool _compact: expandable && expanded
        readonly property real _inset: 7

        signal switched()

        Item {                              // header: keeps its size while the block grows
            id: tileHeader
            width: tile.width
            height: tile.collapsedHeight
            y: tile.hideHeaderWhenExpanded
                ? tile.row * (tile.grid.blockHeight + tile.grid.spacing) - tile.y
                : 0
            opacity: (tile.hideHeaderWhenExpanded && tile.expanded) ? 0 : 1
            visible: opacity > 0

            Behavior on opacity { NumberAnimation { duration: tile.animationDuration / 4 } }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: tile.expandable ? tile.toggle() : tile.switched()
            }

            Rectangle {
                id: knob
                width: tileHeader.height - 2 * tile._inset
                height: width
                radius: width / 2
                anchors { left: parent.left; leftMargin: tile._inset; verticalCenter: parent.verticalCenter }
                color: tile.active ? tile.c["ACCENT_LOW"] : tile.c["BG_SELECTED"]
                scale: knobArea.pressed ? 0.9 : 1.0

                opacity: tile._compact ? 0 : 1
                visible: opacity > 0
                Behavior on opacity { NumberAnimation { duration: tile.animationDuration / 2 } }
                Behavior on color { ColorAnimation { duration: 150 } }
                Behavior on scale { NumberAnimation { duration: 90 } }

                Text {
                    anchors.centerIn: parent
                    visible: tile.iconSource === ""
                    text: tile.icon
                    font.family: tile.iconFont
                    font.pixelSize: Math.round(knob.width * 0.45)
                    color: tile.active ? tile.c["BG_DEEP"] : tile.c["FG_MUTED"]
                    Behavior on color { ColorAnimation { duration: 150 } }
                }

                Image {
                    anchors.centerIn: parent
                    visible: tile.iconSource !== ""
                    source: tile.iconSource
                    sourceSize { width: 48; height: 48 }
                    width: Math.round(knob.width * 0.65)
                    height: width
                    fillMode: Image.PreserveAspectFit
                    smooth: true
                    asynchronous: true

                    layer.enabled: true
                    layer.effect: MultiEffect {
                        brightness: 1.0
                        colorization: 1.0
                        colorizationColor: tile.active ? tile.c["BG_DEEP"] : tile.c["FG_MUTED"]
                        Behavior on colorizationColor { ColorAnimation { duration: 150 } }
                    }
                }

                MouseArea {
                    id: knobArea
                    anchors.fill: parent
                    enabled: !tile._compact
                    cursorShape: Qt.PointingHandCursor
                    onClicked: tile.switched()
                }
            }

            Column {
                anchors {
                    left: parent.left
                    leftMargin: tile._compact ? 16 : knob.width + tile._inset + 10
                    right: tile._compact ? headerSwitch.left
                                         : (chevron.visible ? chevron.left : parent.right)
                    rightMargin: 10
                    verticalCenter: parent.verticalCenter
                }
                spacing: 0

                Behavior on anchors.leftMargin {
                    NumberAnimation { duration: tile.animationDuration; easing.type: Easing.OutCubic }
                }

                Text {
                    width: parent.width
                    text: tile.title
                    elide: Text.ElideRight
                    font.pixelSize: 14
                    font.bold: true
                    color: tile.c["FG"]
                }
                Text {
                    width: parent.width
                    text: tile.subtitle
                    visible: text !== ""
                    elide: Text.ElideRight
                    font.pixelSize: 12
                    color: tile.c["FG_MUTED"]
                }
            }

            Text {
                id: chevron
                visible: tile.expandable && !tile._compact
                anchors { right: parent.right; rightMargin: 14; verticalCenter: parent.verticalCenter }
                text: String.fromCodePoint(0xF0142)     // nf-md-chevron_right
                font.family: tile.iconFont
                font.pixelSize: 16
                color: tile.c["FG_MUTED"]
            }

            ToggleSwitch {
                id: headerSwitch
                anchors { right: parent.right; rightMargin: 16; verticalCenter: parent.verticalCenter }
                checked: tile.active
                onToggled: tile.switched()

                opacity: tile._compact ? 1 : 0
                visible: opacity > 0
                Behavior on opacity { NumberAnimation { duration: tile.animationDuration / 2 } }
            }
        }
    }

    // Pill slider. The fill always covers at least the icon circle.
    // Icon -> iconClicked(), drag anywhere -> moved(v), chevron -> expand.
    // Expanded: the slider moves inside the block, on its own track.
    component QuickSlider: PillBlock {
        id: slider

        columnSpan: 2
        rowSpan: 3

        property string icon: ""
        property real value: 0              // 0..1
        property bool dimmed: false         // e.g. muted
        property bool expandable: false

        signal moved(real value)
        signal iconClicked()

        readonly property bool _compact: expandable && expanded
        property real _pad: _compact ? 8 : 0
        Behavior on _pad { NumberAnimation { duration: slider.animationDuration; easing.type: Easing.OutCubic } }

        detailsTop: collapsedHeight + 16    // header + its padding

        Item {
            id: sliderHeader
            x: slider._pad
            y: slider._pad
            width: slider.width - 2 * slider._pad
            height: slider.collapsedHeight

            readonly property real span: Math.max(1, width - height)

            function setFromX(x) {
                slider.moved(Math.max(0, Math.min(1, (x - height / 2) / span)))
            }

            Rectangle {                     // track, only visible while expanded
                anchors.fill: parent
                radius: height / 2
                color: slider.c["BG_SELECTED"]
                opacity: slider._compact ? 1 : 0
                Behavior on opacity { NumberAnimation { duration: slider.animationDuration / 2 } }
            }

            Rectangle {                     // fill
                height: parent.height
                width: parent.height + Math.max(0, Math.min(1, slider.value)) * sliderHeader.span
                radius: height / 2
                color: slider.dimmed ? Qt.alpha(slider.c["ACCENT_LOW"], 0.35) : slider.c["ACCENT_LOW"]
                Behavior on color { ColorAnimation { duration: 150 } }
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onPressed: mouse => sliderHeader.setFromX(mouse.x)
                onPositionChanged: mouse => { if (pressed) sliderHeader.setFromX(mouse.x) }
            }

            Item {                          // icon, above the drag area
                width: sliderHeader.height
                height: sliderHeader.height

                Text {
                    anchors.centerIn: parent
                    text: slider.icon
                    font.family: slider.iconFont
                    font.pixelSize: Math.round(sliderHeader.height * 0.4)
                    color: slider.c["BG_DEEP"]
                }
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: slider.iconClicked()
                }
            }

            Text {                          // percentage, while expanded
                anchors { right: chevronButton.left; verticalCenter: parent.verticalCenter }
                opacity: slider._compact ? 1 : 0
                visible: opacity > 0
                text: Math.round(slider.value * 100) + "%"
                font.pixelSize: 12
                color: slider.c["FG_MUTED"]
                Behavior on opacity { NumberAnimation { duration: slider.animationDuration / 2 } }
            }

            Item {                          // chevron button
                id: chevronButton
                visible: slider.expandable
                width: sliderHeader.height
                height: sliderHeader.height
                anchors.right: parent.right

                Text {
                    anchors.centerIn: parent
                    text: String.fromCodePoint(0xF0142)
                    font.family: slider.iconFont
                    font.pixelSize: 16
                    color: slider.c["FG_MUTED"]
                    rotation: slider.expanded ? 90 : 0
                    Behavior on rotation { NumberAnimation { duration: slider.animationDuration; easing.type: Easing.OutCubic } }
                }
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: slider.toggle()
                }
            }
        }
    }

    // Small muted section title, with an optional "Scanning" hint on the right
    component SectionLabel: Item {
        id: lbl

        property string text: ""
        property bool busy: false

        readonly property var c: ActiveTheme.colors
        readonly property string iconFont: "JetBrainsMono Nerd Font"

        Text {
            anchors { left: parent.left; leftMargin: 16; verticalCenter: parent.verticalCenter }
            text: lbl.text
            font.pixelSize: 11
            font.letterSpacing: 0.8
            font.capitalization: Font.AllUppercase
            color: lbl.c["FG_MUTED"]
        }

        Row {
            visible: lbl.busy
            anchors { right: parent.right; rightMargin: 16; verticalCenter: parent.verticalCenter }
            spacing: 6

            Spinner {
                anchors.verticalCenter: parent.verticalCenter
                width: 12; height: 12
                thickness: 1.5
                color: lbl.c["FG_MUTED"]
                running: lbl.busy
            }

            Text {
                text: "Scanning"
                font.pixelSize: 12
                color: lbl.c["FG_MUTED"]
            }
        }
    }

    // Ring spinner: a spinning arc whose length breathes, like the Windows 11 one
    component Spinner: Item {
        id: sp

        property bool running: true
        property color color: "white"
        property real thickness: 2

        implicitWidth: 16
        implicitHeight: 16

        Shape {
            anchors.fill: parent
            layer.enabled: true                 // antialiasing
            layer.samples: 4

            ShapePath {
                strokeColor: sp.color
                strokeWidth: sp.thickness
                fillColor: "transparent"
                capStyle: ShapePath.RoundCap

                PathAngleArc {
                    id: arc
                    centerX: sp.width / 2
                    centerY: sp.height / 2
                    radiusX: (sp.width - sp.thickness) / 2
                    radiusY: (sp.height - sp.thickness) / 2
                    startAngle: -90
                    sweepAngle: 40
                }
            }
        }

        NumberAnimation {                       // the whole arc turns
            target: arc; property: "startAngle"
            from: -90; to: 270
            duration: 1200
            loops: Animation.Infinite
            running: sp.running && sp.visible
        }

        SequentialAnimation {                   // the arc grows, then shrinks
            loops: Animation.Infinite
            running: sp.running && sp.visible
            NumberAnimation { target: arc; property: "sweepAngle"; from: 40; to: 260; duration: 600; easing.type: Easing.InOutQuad }
            NumberAnimation { target: arc; property: "sweepAngle"; from: 260; to: 40; duration: 600; easing.type: Easing.InOutQuad }
        }
    }

    // Scroll bar with the same look as the clipboard and notification lists, but always
    // visible while the content overflows (not only while scrolling)
    component ListBar: ScrollBar {
        id: bar

        readonly property real thickness: 9
        readonly property bool shown: size < 1.0

        policy: ScrollBar.AlwaysOn
        implicitWidth: thickness

        contentItem: Rectangle {
            implicitWidth: bar.thickness
            radius: width / 2
            color: bar.pressed ? ActiveTheme.colors["ACCENT_LOW"]
                 : bar.hovered ? Qt.alpha(ActiveTheme.colors["FG"], 0.60)
                 : Qt.alpha(ActiveTheme.colors["FG"], 0.38)
            opacity: bar.shown ? 1 : 0

            Behavior on color   { ColorAnimation  { duration: 150; easing.type: Easing.InOutCubic } }
            Behavior on opacity { NumberAnimation { duration: 200; easing.type: Easing.InOutCubic } }
        }

        background: Rectangle {
            implicitWidth: bar.thickness
            radius: width / 2
            color: Qt.alpha(ActiveTheme.colors["FG"], 0.06)
            opacity: bar.shown ? 1 : 0

            Behavior on opacity { NumberAnimation { duration: 200; easing.type: Easing.InOutCubic } }
        }
    }

    // Generic list row: icon badge, title, status, optional trailing bits, optional Forget.
    // Click -> activated(). A ⋯ (when forgettable) turns into a Forget pill.
    component ListRow: Item {
        id: row

        property string title: ""
        property string status: ""
        property string glyph: ""
        property string iconSource: ""          // optional SVG, tinted, replaces the glyph
        property bool highlighted: false        // e.g. connected
        property bool working: false
        property string trailingText: ""        // e.g. battery
        property bool lock: false
        property bool forgettable: false
        property bool iconTinted: true          // false for colored app icons
        property real slider: -1                // 0..1 shows a mini slider, < 0 hides it
        property bool sliderDimmed: false
        property bool statusAlert: false        // status line in red (e.g. Muted)
        property string actionGlyph: ""         // non-empty shows a round action button
        property bool actionAlert: false        // action button in red

        signal activated()
        signal forgetRequested()
        signal sliderMoved(real value)
        signal actionClicked()
        signal editRequested()
        property bool editable: false           // "…" opens the editor instead of the Forget pill
        property bool formOpen: false           // this row's edit form is showing

        readonly property var c: ActiveTheme.colors
        readonly property string iconFont: "JetBrainsMono Nerd Font"
        readonly property color _iconColor: highlighted ? c["BG_DEEP"] : c["FG_MUTED"]
        property bool menuOpen: false

        // Highlight, hover and click area: inset and rounded, like the launcher entries
        Item {
            id: hit
            anchors { fill: parent; leftMargin: 8; rightMargin: 8; topMargin: 1; bottomMargin: 1 }

            Rectangle {
                anchors.fill: parent
                radius: 12
                color: row.highlighted ? row.c["BG_ACTIVE"]
                     : hover.hovered ? Qt.alpha(row.c["BG_ACTIVE"], 0.5)
                     : "transparent"
                Behavior on color { ColorAnimation { duration: 120 } }
            }

            HoverHandler {
                id: hover
                onHoveredChanged: if (!hovered) row.menuOpen = false
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: { row.menuOpen = false; row.activated() }
            }
        }

        Rectangle {
            id: badge
            width: 32; height: 32; radius: 16
            anchors { left: parent.left; leftMargin: 16; verticalCenter: parent.verticalCenter }
            color: row.highlighted ? row.c["ACCENT_LOW"] : row.c["BG_SELECTED"]
            Behavior on color { ColorAnimation { duration: 150 } }

            Text {
                anchors.centerIn: parent
                visible: row.iconSource === ""
                text: row.glyph
                font.family: row.iconFont
                font.pixelSize: 16
                color: row._iconColor
            }

            Image {
                anchors.centerIn: parent
                visible: row.iconSource !== ""
                source: row.iconSource
                sourceSize { width: 48; height: 48 }
                width: row.iconTinted ? 20 : 22
                height: width
                fillMode: Image.PreserveAspectFit
                smooth: true
                asynchronous: true

                layer.enabled: row.iconTinted
                layer.effect: MultiEffect {
                    brightness: 1.0
                    colorization: 1.0
                    colorizationColor: row._iconColor
                    Behavior on colorizationColor { ColorAnimation { duration: 150 } }
                }
            }
        }

        Column {
            anchors {
                left: badge.right; leftMargin: 12
                right: trailing.left; rightMargin: 8
                verticalCenter: parent.verticalCenter
            }
            spacing: 0

            Text {
                width: parent.width
                text: row.title
                elide: Text.ElideRight
                font.pixelSize: 14
                color: row.c["FG"]
            }
            Text {
                width: parent.width
                visible: text !== ""
                text: row.status
                elide: Text.ElideRight
                font.pixelSize: 12
                color: row.statusAlert ? row.c["ANSI_RED"]
                     : row.highlighted ? row.c["ACCENT_LOW"] : row.c["FG_MUTED"]
            }
        }

        Row {
            id: trailing
            anchors { right: parent.right; rightMargin: 18; verticalCenter: parent.verticalCenter }
            spacing: 8

            Item {                              // mini slider
                visible: row.slider >= 0
                width: 120; height: 20
                anchors.verticalCenter: parent.verticalCenter

                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width; height: 6; radius: 3
                    color: row.c["BG_SELECTED"]
                }
                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: Math.max(0, Math.min(1, row.slider)) * parent.width
                    height: 6; radius: 3
                    color: row.sliderDimmed ? Qt.alpha(row.c["ACCENT_LOW"], 0.35) : row.c["ACCENT_LOW"]
                    Behavior on color { ColorAnimation { duration: 150 } }
                }
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onPressed: mouse => row.sliderMoved(Math.max(0, Math.min(1, mouse.x / width)))
                    onPositionChanged: mouse => { if (pressed) row.sliderMoved(Math.max(0, Math.min(1, mouse.x / width))) }
                }
            }

            Text {
                visible: row.trailingText !== ""
                anchors.verticalCenter: parent.verticalCenter
                text: row.trailingText
                font.pixelSize: 12
                color: row.c["FG_MUTED"]
            }

            Text {                              // lock
                visible: row.lock
                anchors.verticalCenter: parent.verticalCenter
                text: String.fromCodePoint(0xF033E)     // nf-md-lock
                font.family: row.iconFont
                font.pixelSize: 14
                color: row.c["FG_MUTED"]
            }

            Spinner {
                visible: row.working
                anchors.verticalCenter: parent.verticalCenter
                width: 16; height: 16
                thickness: 2
                color: row.c["FG_MUTED"]
                running: row.working
            }

            Item {                              // ⋯ button
                visible: (row.forgettable || row.editable) && !row.working && !row.menuOpen
                width: 28; height: 28
                anchors.verticalCenter: parent.verticalCenter

                Text {
                    anchors.centerIn: parent
                    text: String.fromCodePoint(0xF01D8)     // nf-md-dots_horizontal
                    font.family: row.iconFont
                    font.pixelSize: 18
                    color: row.formOpen ? row.c["WARNING"] : row.c["FG_MUTED"]
                }
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: row.editable ? row.editRequested() : row.menuOpen = true
                }
            }

            Rectangle {                         // Forget pill
                visible: row.menuOpen
                width: forgetText.implicitWidth + 20
                height: 26; radius: 13
                anchors.verticalCenter: parent.verticalCenter
                color: Qt.alpha(row.c["ANSI_RED"], 0.15)

                Text {
                    id: forgetText
                    anchors.centerIn: parent
                    text: "Forget"
                    font.pixelSize: 12
                    color: row.c["ANSI_RED"]
                }
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: { row.menuOpen = false; row.forgetRequested() }
                }
            }

            Rectangle {                         // action button
                visible: row.actionGlyph !== ""
                width: 28; height: 28; radius: 14
                anchors.verticalCenter: parent.verticalCenter
                color: row.actionAlert ? Qt.alpha(row.c["ANSI_RED"], 0.18) : row.c["BG_SELECTED"]
                Behavior on color { ColorAnimation { duration: 120 } }

                Text {
                    anchors.centerIn: parent
                    text: row.actionGlyph
                    font.family: row.iconFont
                    font.pixelSize: 16
                    color: row.actionAlert ? row.c["ANSI_RED"] : row.c["FG_MUTED"]
                }
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: row.actionClicked()
                }
            }
        }
    }

    // Inline password prompt, shown right under a network that asked for one
    component PasswordRow: Item {
        id: pw

        property string hint: "Password"
        signal submitted(string psk)
        signal cancelled()

        readonly property var c: ActiveTheme.colors
        readonly property string iconFont: "JetBrainsMono Nerd Font"
        readonly property bool valid: input.text.length >= 8        // WPA minimum
        property bool reveal: false

        function submit() {
            if (!valid) return
            pw.submitted(input.text)
            input.text = ""
        }

        Component.onCompleted: input.forceActiveFocus()

        Rectangle {
            anchors {
                left: parent.left; leftMargin: 60
                right: connectPill.left; rightMargin: 8
                verticalCenter: parent.verticalCenter
            }
            height: 34
            radius: 17
            color: pw.c["BG_DEEP"]
            border.width: 1
            border.color: input.activeFocus ? pw.c["ACCENT_LOW"]
                                            : Qt.tint(pw.c["BG_FOCUSED"], Qt.alpha(pw.c["FG"], 0.07))

            TextInput {
                id: input
                anchors { fill: parent; leftMargin: 14; rightMargin: 40 }
                verticalAlignment: TextInput.AlignVCenter
                echoMode: pw.reveal ? TextInput.Normal : TextInput.Password
                passwordCharacter: "•"
                clip: true
                font.pixelSize: 13
                color: pw.c["FG"]
                selectionColor: pw.c["ACCENT_LOW"]
                selectedTextColor: pw.c["BG_DEEP"]

                onAccepted: pw.submit()
                Keys.onEscapePressed: event => { event.accepted = true; pw.cancelled() }

                Text {
                    visible: input.text === ""
                    anchors.verticalCenter: parent.verticalCenter
                    text: pw.hint
                    font.pixelSize: 13
                    color: pw.c["FG_MUTED"]
                }
            }

            Item {                                      // show / hide password
                anchors { right: parent.right; rightMargin: 6; verticalCenter: parent.verticalCenter }
                width: 28; height: 28

                Text {
                    anchors.centerIn: parent
                    text: String.fromCodePoint(pw.reveal ? 0xF06D1 : 0xF06D0)   // eye-off / eye
                    font.family: pw.iconFont
                    font.pixelSize: 16
                    color: pw.reveal ? pw.c["ACCENT_LOW"] : pw.c["FG_MUTED"]
                }
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: { pw.reveal = !pw.reveal; input.forceActiveFocus() }
                }
            }
        }

        Rectangle {
            id: connectPill
            anchors { right: cancelButton.left; rightMargin: 6; verticalCenter: parent.verticalCenter }
            width: connectText.implicitWidth + 24
            height: 34
            radius: 17
            color: pw.valid ? pw.c["ACCENT_LOW"] : pw.c["BG_SELECTED"]
            Behavior on color { ColorAnimation { duration: 120 } }

            Text {
                id: connectText
                anchors.centerIn: parent
                text: "Connect"
                font.pixelSize: 13
                color: pw.valid ? pw.c["BG_DEEP"] : pw.c["FG_MUTED"]
            }
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: pw.submit()
            }
        }

        Item {
            id: cancelButton
            anchors { right: parent.right; rightMargin: 18; verticalCenter: parent.verticalCenter }
            width: 28; height: 28

            Text {
                anchors.centerIn: parent
                text: String.fromCodePoint(0xF0156)         // nf-md-close
                font.family: pw.iconFont
                font.pixelSize: 16
                color: pw.c["FG_MUTED"]
            }
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: pw.cancelled()
            }
        }
    }

    // ── Enterprise Wi-Fi form ────────────────────────

    // Pill text field; `secret` adds a show/hide eye
    component EntField: Rectangle {
        id: fld

        property alias text: ti.text
        property alias input: ti
        property string hint: ""
        property bool secret: false
        property bool reveal: false
        property Item nextInput: null
        signal accepted()

        readonly property var c: ActiveTheme.colors

        implicitHeight: 34
        radius: 17
        color: c["BG_DEEP"]
        border.width: 1
        border.color: ti.activeFocus ? c["ACCENT_LOW"]
                                     : Qt.tint(c["BG_FOCUSED"], Qt.alpha(c["FG"], 0.07))

        TextInput {
            id: ti
            anchors { fill: parent; leftMargin: 14; rightMargin: fld.secret ? 40 : 14 }
            verticalAlignment: TextInput.AlignVCenter
            echoMode: fld.secret && !fld.reveal ? TextInput.Password : TextInput.Normal
            passwordCharacter: "•"
            clip: true
            font.pixelSize: 13
            color: fld.c["FG"]
            selectionColor: fld.c["ACCENT_LOW"]
            selectedTextColor: fld.c["BG_DEEP"]
            KeyNavigation.tab: fld.nextInput
            onAccepted: fld.accepted()

            Text {
                visible: ti.text === ""
                anchors.verticalCenter: parent.verticalCenter
                text: fld.hint
                font.pixelSize: 13
                color: fld.c["FG_MUTED"]
            }
        }

        Item {
            visible: fld.secret
            anchors { right: parent.right; rightMargin: 6; verticalCenter: parent.verticalCenter }
            width: 28; height: 28

            Text {
                anchors.centerIn: parent
                text: String.fromCodePoint(fld.reveal ? 0xF06D1 : 0xF06D0)
                font.family: "JetBrainsMono Nerd Font"
                font.pixelSize: 16
                color: fld.reveal ? fld.c["ACCENT_LOW"] : fld.c["FG_MUTED"]
            }
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: { fld.reveal = !fld.reveal; ti.forceActiveFocus() }
            }
        }
    }

    // Segmented control. options: [[value, label], ...]
    component EntSeg: Rectangle {
        id: seg

        property var options: []
        property string current: ""
        signal picked(string value)

        readonly property var c: ActiveTheme.colors

        implicitHeight: 34
        radius: 17
        color: c["BG_DEEP"]
        border.width: 1
        border.color: Qt.tint(c["BG_FOCUSED"], Qt.alpha(c["FG"], 0.07))

        Row {
            anchors { fill: parent; margins: 3 }
            spacing: 2

            Repeater {
                model: seg.options

                delegate: Rectangle {
                    id: opt
                    required property var modelData
                    readonly property bool on: modelData[0] === seg.current

                    width: (seg.width - 6 - (seg.options.length - 1) * 2) / seg.options.length
                    height: parent.height
                    radius: 14
                    color: on ? seg.c["ACCENT_LOW"] : "transparent"

                    Text {
                        anchors.centerIn: parent
                        text: opt.modelData[1]
                        font.pixelSize: 12
                        color: opt.on ? seg.c["BG_DEEP"] : seg.c["FG_MUTED"]
                    }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: seg.picked(opt.modelData[0])
                    }
                }
            }
        }
    }

    // Small selectable pill (presets, inner methods)
    component EntChip: Rectangle {
        id: chip

        property string label: ""
        property bool selected: false
        signal clicked()

        readonly property var c: ActiveTheme.colors

        implicitWidth: chipText.implicitWidth + 24
        implicitHeight: 28
        radius: 14
        color: selected ? c["ACCENT_LOW"] : c["BG_SELECTED"]
        Behavior on color { ColorAnimation { duration: 120 } }

        Text {
            id: chipText
            anchors.centerIn: parent
            text: chip.label
            font.pixelSize: 12
            color: chip.selected ? chip.c["BG_DEEP"] : chip.c["FG_MUTED"]
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: chip.clicked()
        }
    }

    // Section label
    component EntLabel: Text {
        font.pixelSize: 11
        color: ActiveTheme.colors["FG_MUTED"]
    }

    // The sign-in form itself. kind: "eap" (WPA/WPA2 Enterprise) or "leap"
    component EnterpriseRow: Item {
        id: ep

        property string kind: "eap"
        property bool wrong: false
        signal submitted(var cfg)
        signal cancelled()

        readonly property var c: ActiveTheme.colors
        readonly property string iconFont: "JetBrainsMono Nerd Font"

        // Same inner methods nmtui offers
        readonly property var eapOptions: [["peap", "PEAP"], ["ttls", "TTLS"],
                                           ["pwd", "PWD"], ["tls", "TLS"]]
        readonly property var caOptions: [["system", "System"], ["file", "Path…"],
                                          ["none", "Don’t check"]]
        readonly property var innerOptions: ({
            peap: [["mschapv2", "MSCHAPv2"], ["md5", "MD5"], ["gtc", "GTC"]],
            ttls: [["pap", "PAP"], ["mschap", "MSCHAP"], ["mschapv2", "MSCHAPv2"],
                   ["mschapv2-noeap", "MSCHAPv2 (no EAP)"], ["chap", "CHAP"],
                   ["md5", "MD5"], ["gtc", "GTC"]]
        })

        property string eap: "peap"
        property string inner: "mschapv2"
        property string ca: "none"
        property bool advanced: false

        property bool editing: false
        property bool autoconnect: true
        property bool embedded: false           // used inside the "Add network" form
        property var profile: null
        signal forgetRequested()

        function applyProfile(): void {
            const p = profile
            if (!p) return
            if (eapOptions.some(o => o[0] === p.eap)) {
                eap = p.eap
                inner = p.inner !== "" ? p.inner : (innerOptions[p.eap]?.[0]?.[0] ?? "")
            }
            user.text = p.identity
            pass.text = p.password
            keyPass.text = p.keyPassword
            anon.text = p.anonymous
            ca = p.ca
            caPath.text = p.caPath
            certPath.text = p.clientCert
            keyPath.text = p.privateKey
            autoconnect = p.autoconnect
            advanced = !presetPeap && !presetTtls || ca !== "none" || p.anonymous !== ""
        }
        onProfileChanged: applyProfile()

        readonly property bool isEap: kind === "eap"
        readonly property bool isTls: isEap && eap === "tls"
        readonly property bool hasInner: isEap && (eap === "peap" || eap === "ttls")
        readonly property bool presetPeap: eap === "peap" && inner === "mschapv2"
        readonly property bool presetTtls: eap === "ttls" && inner === "pap"

        readonly property bool valid: {
            if (user.text.length === 0) return false
            if (isTls) {
                if (certPath.text.length === 0 || keyPath.text.length === 0) return false
            } else if (pass.text.length === 0 && !editing) return false
            if (isEap && eap !== "pwd" && ca === "file" && caPath.text.length === 0) return false
            return true
        }

        function setEap(m: string): void {
            eap = m
            const l = innerOptions[m]
            if (l && !l.some(o => o[0] === inner)) inner = l[0][0]
        }

        function config(): var {
            return {
                kind: kind, eap: eap, inner: inner,
                identity: user.text, password: pass.text, anonymous: anon.text,
                ca: ca, caPath: caPath.text,
                clientCert: certPath.text, privateKey: keyPath.text,
                keyPassword: keyPass.text, autoconnect: autoconnect
            }
        }

        function focusUser(): void { user.input.forceActiveFocus() }

        function submit(): void {
            if (!valid) return
            ep.submitted(config())
            pass.text = ""
            keyPass.text = ""
        }

        implicitHeight: col.implicitHeight + 12

        Component.onCompleted: { applyProfile(); if (!ep.embedded) user.input.forceActiveFocus() }
        Keys.onEscapePressed: event => { event.accepted = true; ep.cancelled() }

        ColumnLayout {
            id: col
            anchors {
                left: parent.left; leftMargin: ep.embedded ? 0 : 60
                right: parent.right; rightMargin: ep.embedded ? 0 : 18
                top: parent.top; topMargin: ep.embedded ? 0 : 2
            }
            spacing: 8

            // Presets
            Flow {
                visible: ep.isEap
                Layout.fillWidth: true
                Layout.preferredHeight: childrenRect.height
                spacing: 6

                EntChip {
                    label: "PEAP · MSCHAPv2"
                    selected: ep.presetPeap
                    onClicked: { ep.eap = "peap"; ep.inner = "mschapv2" }
                }
                EntChip {
                    label: "TTLS · PAP"
                    selected: ep.presetTtls
                    onClicked: { ep.eap = "ttls"; ep.inner = "pap" }
                }
                EntChip {
                    label: "Custom"
                    selected: !ep.presetPeap && !ep.presetTtls
                    onClicked: ep.advanced = true
                }
            }

            // Main fields
            EntField {
                id: user
                Layout.fillWidth: true
                hint: ep.wrong ? "Wrong credentials, try again"
                               : (ep.isTls ? "Identity" : "Username")
                nextInput: ep.isTls ? certPath.input : pass.input
                onAccepted: nextInput.forceActiveFocus()
            }
            EntField {
                id: pass
                visible: !ep.isTls
                Layout.fillWidth: true
                hint: ep.editing ? "Password (leave empty to keep)" : "Password"
                secret: true
                onAccepted: ep.submit()
            }
            EntField {
                id: certPath
                visible: ep.isTls
                Layout.fillWidth: true
                hint: "Client certificate path"
                nextInput: keyPath.input
                onAccepted: keyPath.input.forceActiveFocus()
            }
            EntField {
                id: keyPath
                visible: ep.isTls
                Layout.fillWidth: true
                hint: "Private key path"
                nextInput: keyPass.input
                onAccepted: keyPass.input.forceActiveFocus()
            }
            EntField {
                id: keyPass
                visible: ep.isTls
                Layout.fillWidth: true
                hint: "Key password (optional)"
                secret: true
                onAccepted: ep.submit()
            }

            // Advanced toggle
            Item {
                visible: ep.isEap
                Layout.fillWidth: true
                Layout.preferredHeight: 24

                Row {
                    anchors { left: parent.left; leftMargin: 6; verticalCenter: parent.verticalCenter }
                    spacing: 4

                    Text {
                        text: "Advanced"
                        font.pixelSize: 12
                        color: ep.advanced ? ep.c["ACCENT_LOW"] : ep.c["FG_MUTED"]
                    }
                    Text {
                        text: String.fromCodePoint(ep.advanced ? 0xF0143 : 0xF0140)
                        font.family: ep.iconFont
                        font.pixelSize: 14
                        color: ep.advanced ? ep.c["ACCENT_LOW"] : ep.c["FG_MUTED"]
                    }
                }
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: ep.advanced = !ep.advanced
                }
            }

            // Advanced options
            ColumnLayout {
                visible: ep.isEap && ep.advanced
                Layout.fillWidth: true
                spacing: 6

                EntLabel { text: "EAP METHOD"; Layout.leftMargin: 14; Layout.topMargin: 4 }
                EntSeg {
                    Layout.fillWidth: true
                    options: ep.eapOptions
                    current: ep.eap
                    onPicked: value => ep.setEap(value)
                }

                EntLabel {
                    visible: ep.hasInner
                    text: "INNER AUTHENTICATION"
                    Layout.leftMargin: 14; Layout.topMargin: 6
                }
                Flow {
                    visible: ep.hasInner
                    Layout.fillWidth: true
                    Layout.preferredHeight: childrenRect.height
                    spacing: 6

                    Repeater {
                        model: ep.innerOptions[ep.eap] ?? []

                        delegate: EntChip {
                            required property var modelData
                            label: modelData[1]
                            selected: modelData[0] === ep.inner
                            onClicked: ep.inner = modelData[0]
                        }
                    }
                }

                EntLabel {
                    visible: ep.hasInner
                    text: "ANONYMOUS IDENTITY"
                    Layout.leftMargin: 14; Layout.topMargin: 6
                }
                EntField {
                    id: anon
                    visible: ep.hasInner
                    Layout.fillWidth: true
                    hint: "Optional"
                    onAccepted: ep.submit()
                }

                EntLabel {
                    visible: ep.eap !== "pwd"
                    text: "CA CERTIFICATE"
                    Layout.leftMargin: 14; Layout.topMargin: 6
                }
                EntSeg {
                    visible: ep.eap !== "pwd"
                    Layout.fillWidth: true
                    options: ep.caOptions
                    current: ep.ca
                    onPicked: value => ep.ca = value
                }
                EntField {
                    id: caPath
                    visible: ep.eap !== "pwd" && ep.ca === "file"
                    Layout.fillWidth: true
                    hint: "Path to CA certificate"
                    onAccepted: ep.submit()
                }
            }

            // Connect automatically (saved networks only)
            RowLayout {
                visible: ep.editing && !ep.embedded
                Layout.fillWidth: true
                Layout.topMargin: 2
                spacing: 12

                Column {
                    Layout.fillWidth: true
                    spacing: 0

                    Text {
                        text: "Connect automatically"
                        font.pixelSize: 13
                        color: ep.c["FG"]
                    }
                    Text {
                        text: "Join it whenever it’s in range"
                        font.pixelSize: 12
                        color: ep.c["FG_MUTED"]
                    }
                }
                ToggleSwitch {
                    checked: ep.autoconnect
                    onToggled: ep.autoconnect = !ep.autoconnect
                }
            }

            // Buttons
            RowLayout {
                visible: !ep.embedded
                Layout.fillWidth: true
                Layout.topMargin: 4
                spacing: 8

                Rectangle {
                    visible: ep.editing
                    implicitWidth: epForget.implicitWidth + 24
                    implicitHeight: 34
                    radius: 17
                    color: Qt.alpha(ep.c["ANSI_RED"], 0.15)

                    Row {
                        id: epForget
                        anchors.centerIn: parent
                        spacing: 6

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: String.fromCodePoint(0xF01B4)
                            font.family: ep.iconFont
                            font.pixelSize: 14
                            color: ep.c["ANSI_RED"]
                        }
                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: "Forget"
                            font.pixelSize: 13
                            color: ep.c["ANSI_RED"]
                        }
                    }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: ep.forgetRequested()
                    }
                }

                Item { Layout.fillWidth: true }

                Rectangle {
                    implicitWidth: cancelLabel.implicitWidth + 24
                    implicitHeight: 34
                    radius: 17
                    color: ep.c["BG_SELECTED"]

                    Text {
                        id: cancelLabel
                        anchors.centerIn: parent
                        text: "Cancel"
                        font.pixelSize: 13
                        color: ep.c["FG_MUTED"]
                    }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: ep.cancelled()
                    }
                }
                Rectangle {
                    implicitWidth: connectLabel.implicitWidth + 24
                    implicitHeight: 34
                    radius: 17
                    color: ep.valid ? ep.c["ACCENT_LOW"] : ep.c["BG_SELECTED"]
                    Behavior on color { ColorAnimation { duration: 120 } }

                    Text {
                        id: connectLabel
                        anchors.centerIn: parent
                        text: ep.editing ? "Save" : "Connect"
                        font.pixelSize: 13
                        color: ep.valid ? ep.c["BG_DEEP"] : ep.c["FG_MUTED"]
                    }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: ep.submit()
                    }
                }
            }
        }
    }

    // Saved password-only network: shows the saved password (hidden until the eye is
    // pressed), lets you change it, or forget the network
    component PskEditRow: Item {
        id: pe

        property var profile: null
        signal submitted(string psk, bool autoconnect)
        signal cancelled()
        signal forgetRequested()

        readonly property var c: ActiveTheme.colors
        readonly property string iconFont: "JetBrainsMono Nerd Font"
        readonly property string saved: profile?.psk ?? ""
        readonly property bool savedAuto: profile?.autoconnect ?? true

        property bool auto: true
        readonly property bool pwChanged: field.text !== saved && field.text.length >= 8
        readonly property bool autoChanged: profile !== null && auto !== savedAuto
        readonly property bool valid: pwChanged || autoChanged

        function submit(): void {
            if (valid) pe.submitted(pwChanged ? field.text : "", auto)
        }

        onProfileChanged: {
            field.text = profile?.psk ?? ""
            auto = profile?.autoconnect ?? true
        }

        implicitHeight: col.implicitHeight + 12

        Component.onCompleted: field.input.forceActiveFocus()
        Keys.onEscapePressed: event => { event.accepted = true; pe.cancelled() }

        ColumnLayout {
            id: col
            anchors {
                left: parent.left; leftMargin: 60
                right: parent.right; rightMargin: 18
                top: parent.top; topMargin: 2
            }
            spacing: 8

            EntField {
                id: field
                Layout.fillWidth: true
                hint: "Password"
                secret: true
                onAccepted: pe.submit()
            }

            Text {
                visible: pe.profile !== null && pe.saved === ""
                Layout.fillWidth: true
                leftPadding: 6
                wrapMode: Text.WordWrap
                text: "The saved password can’t be read. You can still set a new one."
                font.pixelSize: 12
                color: pe.c["FG_MUTED"]
            }

            RowLayout {
                Layout.fillWidth: true
                Layout.topMargin: 2
                spacing: 12

                Column {
                    Layout.fillWidth: true
                    spacing: 0

                    Text {
                        text: "Connect automatically"
                        font.pixelSize: 13
                        color: pe.c["FG"]
                    }
                    Text {
                        text: "Join it whenever it’s in range"
                        font.pixelSize: 12
                        color: pe.c["FG_MUTED"]
                    }
                }
                ToggleSwitch {
                    checked: pe.auto
                    onToggled: pe.auto = !pe.auto
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                Rectangle {
                    implicitWidth: peForget.implicitWidth + 24
                    implicitHeight: 34
                    radius: 17
                    color: Qt.alpha(pe.c["ANSI_RED"], 0.15)

                    Row {
                        id: peForget
                        anchors.centerIn: parent
                        spacing: 6

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: String.fromCodePoint(0xF01B4)     // nf-md-delete
                            font.family: pe.iconFont
                            font.pixelSize: 14
                            color: pe.c["ANSI_RED"]
                        }
                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: "Forget"
                            font.pixelSize: 13
                            color: pe.c["ANSI_RED"]
                        }
                    }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: pe.forgetRequested()
                    }
                }

                Item { Layout.fillWidth: true }

                Rectangle {
                    implicitWidth: peCancel.implicitWidth + 24
                    implicitHeight: 34
                    radius: 17
                    color: pe.c["BG_SELECTED"]

                    Text {
                        id: peCancel
                        anchors.centerIn: parent
                        text: "Cancel"
                        font.pixelSize: 13
                        color: pe.c["FG_MUTED"]
                    }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: pe.cancelled()
                    }
                }
                Rectangle {
                    implicitWidth: peSave.implicitWidth + 24
                    implicitHeight: 34
                    radius: 17
                    color: pe.valid ? pe.c["ACCENT_LOW"] : pe.c["BG_SELECTED"]
                    Behavior on color { ColorAnimation { duration: 120 } }

                    Text {
                        id: peSave
                        anchors.centerIn: parent
                        text: "Save"
                        font.pixelSize: 13
                        color: pe.valid ? pe.c["BG_DEEP"] : pe.c["FG_MUTED"]
                    }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: pe.submit()
                    }
                }
            }
        }
    }

    // "Add network…": last row of the Wi-Fi list. Opens a form for hidden networks and
    // networks that aren't in range.
    component AddNetworkRow: Item {
        id: an

        property bool open: false
        property bool busy: false
        property string error: ""
        signal toggled()
        signal submitted(var cfg)

        readonly property var c: ActiveTheme.colors

        property string sec: "wpa2"
        property bool hidden: true

        readonly property var secOptions: [["open", "Open"], ["wpa2", "WPA2"],
                                           ["wpa3", "WPA3"], ["eap", "Enterprise"]]
        readonly property bool isEap: sec === "eap"
        readonly property bool isPsk: sec === "wpa2" || sec === "wpa3"

        readonly property bool valid: {
            if (busy || ssid.text.trim().length === 0) return false
            if (isPsk) return pass.text.length >= 8
            if (isEap) return enterprise.valid
            return true
        }

        function submit(): void {
            if (!valid) return
            const cfg = isEap ? enterprise.config() : { password: pass.text }
            cfg.ssid = ssid.text.trim()
            cfg.sec = sec
            cfg.hidden = hidden
            an.submitted(cfg)
        }

        // A fresh form every time it opens
        onOpenChanged: {
            if (!open) return
            ssid.text = ""
            pass.text = ""
            sec = "wpa2"
            hidden = true
            ssid.input.forceActiveFocus()
        }

        implicitHeight: 44 + (open ? formCol.implicitHeight + 12 : 0)

        Keys.onEscapePressed: event => {
            event.accepted = true
            if (open) an.toggled()
        }

        ListRow {
            id: header
            anchors { left: parent.left; right: parent.right; top: parent.top }
            height: 44
            glyph: String.fromCodePoint(0xF0415)        // nf-md-plus
            title: "Add network…"
            status: "Hidden, or not in range"
            highlighted: an.open
            working: an.busy
            onActivated: an.toggled()
        }

        ColumnLayout {
            id: formCol
            visible: an.open
            anchors {
                left: parent.left; leftMargin: 60
                right: parent.right; rightMargin: 18
                top: header.bottom; topMargin: 2
            }
            spacing: 8

            EntField {
                id: ssid
                Layout.fillWidth: true
                hint: "Network name (SSID)"
                onAccepted: {
                    if (an.isPsk) pass.input.forceActiveFocus()
                    else if (an.isEap) enterprise.focusUser()
                    else an.submit()
                }
            }

            EntLabel { text: "SECURITY"; Layout.leftMargin: 14; Layout.topMargin: 4 }
            EntSeg {
                Layout.fillWidth: true
                options: an.secOptions
                current: an.sec
                onPicked: value => an.sec = value
            }

            EntField {
                id: pass
                visible: an.isPsk
                Layout.fillWidth: true
                hint: "Password"
                secret: true
                onAccepted: an.submit()
            }

            Text {
                visible: an.sec === "open"
                Layout.leftMargin: 6
                text: "No password needed."
                font.pixelSize: 12
                color: an.c["FG_MUTED"]
            }

            EnterpriseRow {
                id: enterprise
                visible: an.isEap
                Layout.fillWidth: true
                embedded: true
                kind: "eap"
                onCancelled: an.toggled()
            }

            RowLayout {
                Layout.fillWidth: true
                Layout.topMargin: 4
                spacing: 12

                Column {
                    Layout.fillWidth: true
                    spacing: 0

                    Text {
                        text: "Hidden network"
                        font.pixelSize: 13
                        color: an.c["FG"]
                    }
                    Text {
                        text: "It doesn’t broadcast its name"
                        font.pixelSize: 12
                        color: an.c["FG_MUTED"]
                    }
                }
                ToggleSwitch {
                    checked: an.hidden
                    onToggled: an.hidden = !an.hidden
                }
            }

            Text {
                visible: an.error !== ""
                Layout.fillWidth: true
                wrapMode: Text.WordWrap
                text: an.error
                font.pixelSize: 12
                color: an.c["ANSI_RED"]
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                Item { Layout.fillWidth: true }

                Rectangle {
                    implicitWidth: anCancel.implicitWidth + 24
                    implicitHeight: 34
                    radius: 17
                    color: an.c["BG_SELECTED"]

                    Text {
                        id: anCancel
                        anchors.centerIn: parent
                        text: "Cancel"
                        font.pixelSize: 13
                        color: an.c["FG_MUTED"]
                    }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: an.toggled()
                    }
                }
                Rectangle {
                    implicitWidth: anConnect.implicitWidth + 24
                    implicitHeight: 34
                    radius: 17
                    color: an.valid ? an.c["ACCENT_LOW"] : an.c["BG_SELECTED"]
                    Behavior on color { ColorAnimation { duration: 120 } }

                    Text {
                        id: anConnect
                        anchors.centerIn: parent
                        text: an.busy ? "Connecting…" : "Connect"
                        font.pixelSize: 13
                        color: an.valid ? an.c["BG_DEEP"] : an.c["FG_MUTED"]
                    }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: an.submit()
                    }
                }
            }
        }
    }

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
                icon: NetworkService.enabled ? root._i.wifi : root._i.wifiOff
                iconSource: root._wifiIcon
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
                                    glyph: n?.savedOnly ? root._i.wifiOff : root._i.wifi
                                    iconSource: n?.savedOnly ? ""
                                                : root._signalIcon(Math.round((n?.signalStrength ?? 0) * 100))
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
                icon: root._i.focus
                title: "Focus"
                subtitle: active ? "On" : "Off"
                active: NotificationService.dnd
                onSwitched: NotificationService.dnd = !NotificationService.dnd
            }

            QuickTile {
                column: 0; row: 4
                icon: BluetoothService.enabled ? root._i.bluetooth : root._i.bluetoothOff
                iconSource: root._btIcon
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
                                    glyph: root._deviceGlyph(d?.icon)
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
                icon: root._i.night
                title: "Night light"
                subtitle: active ? NightLightService.temperature + " K" : "Off"
                active: NightLightService.enabled
                onSwitched: NightLightService.setEnabled(!NightLightService.enabled)
            }

            QuickTile {
                column: 0; row: 8
                icon: root._i.airplane
                iconSource: root._icons + (active ? "airplane-mode-active.svg" : "airplane-mode-disabled.svg")
                title: "Airplane mode"
                subtitle: active ? "On" : "Off"
                active: AirplaneService.enabled
                onSwitched: AirplaneService.setEnabled(!AirplaneService.enabled)
            }

            QuickTile {
                id: powerTile
                column: 1; row: 8
                icon: root._i.power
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
                                        text: root._i[opt.modelData.key]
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
                                    text: String.fromCodePoint(0xF012C)         // nf-md-check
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
                icon: root._i.brightness
                value: BrightnessService.value
                onMoved: v => BrightnessService.setValue(Math.max(0.02, v))   // never go fully black
            }

            QuickSlider {
                column: 0; row: 15
                icon: VolumeService.muted ? root._i.volumeOff : root._i.volume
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

                                    glyph: root._audioGlyph(micMuted ? "mic-off" : VolumeService.kindOf(nd))
                                    title: VolumeService.labelOf(nd)
                                    status: micMuted ? "Muted"
                                          : isDef ? "In use · " + VolumeService.subtitleOf(nd)
                                          : VolumeService.subtitleOf(nd)
                                    statusAlert: micMuted
                                    highlighted: isDef

                                    // Mute button: only on the microphone in use
                                    actionGlyph: (isMic && isDef) ? root._audioGlyph(micMuted ? "mic-off" : "mic") : ""
                                    actionAlert: micMuted
                                    onActionClicked: VolumeService.toggleNodeMute(nd)

                                    onActivated: VolumeService.setDefault(nd)
                                }
                            }
                            Component {
                                id: appRow
                                ListRow {
                                    readonly property var nd: aEntry.modelData.node
                                    glyph: root._audioGlyph("app")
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
                        icon: root._i.camera
                        onClicked: root.screenshotRequested()
                    }
                    CircleButton {
                        Layout.preferredWidth: 40
                        Layout.preferredHeight: 40
                        icon: root._i.session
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

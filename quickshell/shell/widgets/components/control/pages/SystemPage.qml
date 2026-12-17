/* quickshell/shell/widgets/components/control/pages/SystemPage.qml */


import QtQuick
import QtQuick.Layouts
import ElysianShell.Themes
import ElysianShell.Services
import "../../../base"

Item {
    id: root

    // The page is as tall as its left column (like the Media page). To match the
    // Dashboard instead, use 378 and give the two sliders Layout.fillHeight.
    implicitHeight: leftColumn.implicitHeight

    signal sessionRequested()
    signal screenshotRequested()

    readonly property var _c: ActiveTheme.colors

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
        session:      String.fromCodePoint(0xF0425)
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

    // Called when opening a page
    function refresh() {
        NetworkService.active = true
    }

    // Called after completely switching to another page (animation finished)
    function leave() {
        NetworkService.active = false
    }

    RowLayout {
        anchors.fill: parent
        spacing: 14

        // ── Left: toggles + sliders ──────────────────
        ColumnLayout {
            id: leftColumn

            // Nested layouts default to fillWidth/fillHeight = true, so say what we mean
            Layout.fillWidth: false
            Layout.fillHeight: true
            Layout.preferredWidth: (root.width - 14) * 0.565
            Layout.maximumWidth: (root.width - 14) * 0.565
            Layout.alignment: Qt.AlignTop
            spacing: 10

            GridLayout {
                Layout.fillWidth: true
                Layout.fillHeight: false
                columns: 2
                columnSpacing: 10
                rowSpacing: 10

                QuickTile {
                    Layout.fillWidth: true
                    icon: NetworkService.enabled ? root._i.wifi : root._i.wifiOff
                    title: "Wi-Fi"
                    subtitle: root._wifiSubtitle
                    active: NetworkService.enabled
                    expandable: true
                    onToggled: NetworkService.setEnabled(!NetworkService.enabled)
                    onExpandRequested: console.log("TODO: expand Wi-Fi")
                }

                QuickTile {
                    Layout.fillWidth: true
                    icon: root._i.focus
                    title: "Focus"
                    subtitle: active ? "On" : "Off"
                    active: NotificationService.dnd
                    onToggled: NotificationService.dnd = !NotificationService.dnd
                }

                QuickTile {
                    Layout.fillWidth: true
                    icon: BluetoothService.enabled ? root._i.bluetooth : root._i.bluetoothOff
                    title: "Bluetooth"
                    subtitle: root._btSubtitle
                    active: BluetoothService.enabled
                    expandable: true
                    onToggled: BluetoothService.setEnabled(!BluetoothService.enabled)
                    onExpandRequested: console.log("TODO: expand Bluetooth")
                }

                QuickTile {
                    Layout.fillWidth: true
                    icon: root._i.night
                    title: "Night light"
                    subtitle: active ? NightLightService.temperature + " K" : "Off"
                    active: NightLightService.enabled
                    onToggled: NightLightService.setEnabled(!NightLightService.enabled)
                }

                QuickTile {
                    Layout.fillWidth: true
                    icon: root._i.airplane
                    title: "Airplane mode"
                    subtitle: active ? "On" : "Off"
                    active: AirplaneService.enabled
                    onToggled: AirplaneService.setEnabled(!AirplaneService.enabled)
                }

                QuickTile {
                    Layout.fillWidth: true
                    icon: root._i.power
                    title: "Power mode"
                    subtitle: PowerProfileService.label
                    active: !PowerProfileService.balanced
                    expandable: true
                    onToggled: PowerProfileService.cycle()
                    onExpandRequested: console.log("TODO: expand power mode")
                }
            }

            QuickSlider {
                Layout.fillWidth: true
                Layout.topMargin: 4
                icon: root._i.brightness
                value: BrightnessService.value
                onMoved: v => BrightnessService.setValue(Math.max(0.02, v))   // never go fully black
            }

            QuickSlider {
                Layout.fillWidth: true
                icon: VolumeService.muted ? root._i.volumeOff : root._i.volume
                value: VolumeService.volume
                dimmed: VolumeService.muted
                expandable: true
                onMoved: v => VolumeService.setVolume(v)
                onIconClicked: VolumeService.toggleMute()
                onExpandRequested: console.log("TODO: expand sound")
            }
        }

        // ── Right: header buttons + network ──────────
        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 10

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
    }
}

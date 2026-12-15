/* quickshell/shell/widgets/components/control/pages/SystemPage.qml */


import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Bluetooth
import Quickshell.Services.UPower
import ElysianShell.Themes
import ElysianShell.Services
import "../../../base"

Item {
    id: root

    // Same height as the Dashboard (20 rows * 7.5 + 19 * 12), so the control
    // center does not resize when you switch tabs.
    implicitHeight: 378

    readonly property var _c: ActiveTheme.colors
    readonly property string _font: "JetBrainsMono Nerd Font"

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
        bell:         String.fromCodePoint(0xF009C)
    })

    // ── Derived state ────────────────────────────────

    readonly property var _bt: Bluetooth.defaultAdapter
    readonly property bool _btOn: _bt?.enabled ?? false

    readonly property string _wifiSubtitle: {
        if (!NetworkService.enabled)                        return "Off"
        if (NetworkService.connectionType === "wifi")       return NetworkService.ssid
        if (NetworkService.connectionType === "ethernet")   return "Ethernet"
        return "Not connected"
    }

    readonly property string _btSubtitle: {
        if (!_btOn)                                 return "Off"
        const n = BluetoothDeviceModel.connectedCount
        if (n === 0)                                return "On"
        if (n === 1)                                return BluetoothDeviceModel.connectedNames[0]
        return n + " connected"
    }

    readonly property string _powerSubtitle: {
        switch (PowerProfiles.profile) {
            case PowerProfile.PowerSaver:   return "Power saver"
            case PowerProfile.Performance:  return "Performance"
            default:                        return "Balanced"
        }
    }

    function _nextProfile() {
        switch (PowerProfiles.profile) {
            case PowerProfile.PowerSaver:
                return PowerProfile.Balanced
            case PowerProfile.Balanced:
                return PowerProfiles.hasPerformanceProfile ? PowerProfile.Performance
                                                           : PowerProfile.PowerSaver
            default:
                return PowerProfile.PowerSaver
        }
    }

    // Called when opening a page
    function refresh() {
        AirplaneService.refresh()
    }

    // Called after completely switching to another page (animation finished)
    function leave() {}

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 8

        // ── Header: clock + battery ──────────────────
        RowLayout {
            Layout.fillWidth: true
            Layout.preferredHeight: 24
            Layout.leftMargin: 6
            Layout.rightMargin: 6
            spacing: 8

            Text {
                text: Qt.formatTime(clock.date, "hh:mm")
                font.pixelSize: 15
                font.bold: true
                color: root._c["FG"]
            }

            Item { Layout.fillWidth: true }

            Text {
                visible: BatteryService.hasBattery
                text: BatteryService.shortState
                font.pixelSize: 12
                color: root._c["FG_MUTED"]
            }
            Text {
                visible: BatteryService.hasBattery
                text: BatteryService.chargePercent + "%"
                font.pixelSize: 12
                font.bold: true
                color: root._c["FG"]
            }

            // Little battery icon
            Item {
                visible: BatteryService.hasBattery
                Layout.preferredWidth: 26
                Layout.preferredHeight: 12

                Rectangle {
                    id: shell
                    width: 23; height: parent.height
                    radius: 3
                    color: "transparent"
                    border.width: 1
                    border.color: root._c["FG_MUTED"]

                    Rectangle {
                        x: 2; y: 2
                        height: parent.height - 4
                        width: Math.max(0, (parent.width - 4) * BatteryService.chargePercent / 100)
                        radius: 1.5
                        color: BatteryService.chargePercent <= 20 ? root._c["ERROR_HIGH"]
                                                                  : root._c["FG"]
                    }
                }
                Rectangle {          // battery nub
                    x: 24; anchors.verticalCenter: parent.verticalCenter
                    width: 2; height: 5; radius: 1
                    color: root._c["FG_MUTED"]
                }
            }
        }

        // ── Toggles: 2 columns x 3 rows ──────────────
        GridLayout {
            Layout.fillWidth: true
            columns: 2
            columnSpacing: 10
            rowSpacing: 8

            QuickTile {
                Layout.fillWidth: true
                icon: NetworkService.enabled ? root._i.wifi : root._i.wifiOff
                title: "Wi-Fi"
                subtitle: root._wifiSubtitle
                active: NetworkService.enabled
                expandable: true
                onToggled: NetworkService.enabled = !NetworkService.enabled
                onExpandRequested: console.log("TODO: expand Wi-Fi")
            }

            // Assumes showNotifications is your "do not disturb" switch
            QuickTile {
                Layout.fillWidth: true
                icon: root._i.focus
                title: "Focus"
                subtitle: active ? "On" : "Off"
                active: !NotificationService.showNotifications
                onToggled: NotificationService.showNotifications = !NotificationService.showNotifications
            }

            QuickTile {
                Layout.fillWidth: true
                icon: root._btOn ? root._i.bluetooth : root._i.bluetoothOff
                title: "Bluetooth"
                subtitle: root._btSubtitle
                active: root._btOn
                expandable: true
                onToggled: { if (root._bt) root._bt.enabled = !root._bt.enabled }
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
                subtitle: root._powerSubtitle
                active: PowerProfiles.profile !== PowerProfile.Balanced
                expandable: true
                onToggled: PowerProfiles.profile = root._nextProfile()
                onExpandRequested: console.log("TODO: expand power mode")
            }
        }

        // ── Sliders ──────────────────────────────────
        QuickSlider {
            Layout.fillWidth: true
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

        // ── Bottom area ──────────────────────────────
        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            radius: 26
            color: root._c["BG_FOCUSED"]
            border.width: 1
            border.color: Qt.alpha(root._c["FG"], 0.07)

            readonly property int count: NotificationService.history.length

            Column {
                anchors.centerIn: parent
                spacing: 4

                Rectangle {
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: 36; height: 36; radius: 18
                    color: root._c["BG_SELECTED"]

                    Text {
                        anchors.centerIn: parent
                        text: root._i.bell
                        font.family: root._font
                        font.pixelSize: 17
                        color: root._c["FG_MUTED"]
                    }
                }
                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: parent.parent.count === 0 ? "All caught up"
                                                    : parent.parent.count + " notifications"
                    font.pixelSize: 13
                    font.bold: true
                    color: root._c["FG"]
                }
                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: parent.parent.count === 0 ? "Nothing new" : "Open the Dashboard to read them"
                    font.pixelSize: 11
                    color: root._c["FG_MUTED"]
                }
            }
        }
    }
}

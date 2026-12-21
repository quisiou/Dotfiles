/* quickshell/shell/widgets/components/control/pages/SystemPage.qml */

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.singletons.theme
import qs.singletons.services
import qs.widgets.base
import qs.widgets.components.control.pages.system.controls
import qs.widgets.components.control.pages.system.tiles

Item {
    id: root

    // The page is as tall as its left quickGrid
    implicitHeight: quickGrid.implicitHeight

    signal sessionRequested()
    signal screenshotRequested()

    readonly property var _c: Colors.map
    readonly property real _leftWidth: (width - 14) * 0.565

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

            WifiTile { column: 0; row: 0 }

            QuickTile {
                column: 1; row: 0
                icon: Icons.glyph("focus")
                title: "Focus"
                subtitle: active ? "On" : "Off"
                active: NotificationService.dnd
                onSwitched: NotificationService.dnd = !NotificationService.dnd
            }

            BluetoothTile { column: 0; row: 4 }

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

            PowerTile { column: 1; row: 8 }

            QuickSlider {
                column: 0; row: 12
                icon: Icons.glyph("brightness")
                value: BrightnessService.value
                onMoved: v => BrightnessService.setValue(Math.max(0.02, v))   // never go fully black
            }

            SoundSlider { column: 0; row: 15 }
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

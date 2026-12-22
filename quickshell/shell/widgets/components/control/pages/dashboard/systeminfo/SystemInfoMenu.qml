// quickshell/shell/widgets/components/control/pages/dashboard/systeminfo/SystemInfoMenu.qml

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell.Widgets
import qs.singletons.theme
import qs.singletons.services
import qs.widgets.base

Item {
    id: root

    property bool expanded: false
    signal toggleRequested()

    // 1.0 at the collapsed size (300 x 105) and at the expanded size
    readonly property real c: Math.max(0.2, Math.min(width / 300, height / 105))
    readonly property real e: Math.max(0.2, Math.min(width / 660, height / 312))
    function s(v)  { return Math.round(v * c) }
    function se(v) { return Math.round(v * e) }

    // ── Expanded grid geometry: rail + 4 columns x 3 rows ──
    readonly property real gap: se(8)
    readonly property real railW: se(14)
    readonly property real gridW: width - 2 * se(16)
    readonly property real gridH: height - 2 * se(16) - se(42) - se(10)
    readonly property real cellW: (gridW - railW - 4 * gap) / 4
    readonly property real cellH: (gridH - 2 * gap) / 3
    function spanW(n) { return cellW * n + gap * (n - 1) }

    function cap(str) { return str ? str.charAt(0).toUpperCase() + str.slice(1) : "" }

    function healthColor(h) {
        const green  = Qt.color(Colors.map["SUCCESS"])
        const yellow = Qt.color(Colors.map["WARNING"])
        const red    = Qt.color(Colors.map["ERROR_LOW"])
        const hi = 90, mid = 65, lo = 40   // fully green at or above hi, yellow at mid, red at or below lo

        const mix = (a, b, t) => Qt.rgba(a.r + (b.r - a.r) * t,
                                         a.g + (b.g - a.g) * t,
                                         a.b + (b.b - a.b) * t, 1)

        if (h >= hi)  return green
        if (h >= mid) return mix(green, yellow, (hi - h) / (hi - mid))
        if (h >= lo)  return mix(yellow, red, (mid - h) / (mid - lo))
        return red
    }

    // 0 = collapsed, 1 = expanded. Drives the avatar morph and the crossfade.
    property real t: expanded ? 1 : 0
    Behavior on t { NumberAnimation { duration: 250; easing.type: Easing.OutCubic } }
    function mix(a, b) { return a + (b - a) * t }

    // Refresh uptime only while the card is open
    Timer {
        running: root.expanded
        interval: 60000
        repeat: true
        triggeredOnStart: true
        onTriggered: SystemInfoService.refreshUptime()
    }

    onExpandedChanged: if (expanded) SystemInfoService.loadDetails()

    // ── Background + click ───────────────────────────
    Glass {
        anchors.fill: parent
        radius: 12
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.toggleRequested()
    }

    // ── Collapsed text (fades out) ───────────────────
    ColumnLayout {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.leftMargin: root.s(14 + 58 + 12)
        anchors.rightMargin: root.s(14)
        anchors.verticalCenter: parent.verticalCenter
        spacing: 0
        opacity: Math.max(0, 1 - root.t * 2)
        visible: opacity > 0

        Text {
            Layout.fillWidth: true
            text: SystemInfoService.user
            font.pixelSize: root.s(15)
            font.bold: true
            color: Colors.map["FG"]
            elide: Text.ElideRight
        }
        Text {
            Layout.fillWidth: true
            text: SystemInfoService.hostname
            font.pixelSize: root.s(11)
            color: Colors.map["FG_MUTED"]
            elide: Text.ElideRight
        }
        Text {
            Layout.fillWidth: true
            Layout.topMargin: root.s(6)
            text: SystemInfoService.wm
            font.pixelSize: root.s(12)
            color: Colors.map["FG"]
            elide: Text.ElideRight
        }
        Text {
            Layout.fillWidth: true
            text: "Linux " + SystemInfoService.kernel
            font.pixelSize: root.s(11)
            color: Colors.map["FG_MUTED"]
            elide: Text.ElideRight
        }
    }

    // ── Expanded content (fades in) ──────────────────
    ColumnLayout {
        anchors.fill: parent
        anchors.margins: root.se(16)
        spacing: 0
        opacity: Math.max(0, root.t * 2 - 1)
        visible: opacity > 0

        // Header: the avatar (drawn below) sits at its left
        Item {
            Layout.fillWidth: true
            Layout.preferredHeight: root.se(42)

            ColumnLayout {
                anchors.left: parent.left
                anchors.leftMargin: root.se(42 + 12)
                anchors.right: uptimeChip.left
                anchors.rightMargin: root.se(12)
                anchors.verticalCenter: parent.verticalCenter
                spacing: 0

                Text {
                    Layout.fillWidth: true
                    text: SystemInfoService.hostname
                    font.pixelSize: root.se(26)
                    font.weight: Font.Light
                    color: Colors.map["FG"]
                    elide: Text.ElideRight
                }
                Text {
                    Layout.fillWidth: true
                    text: SystemInfoService.user
                    font.pixelSize: root.se(11)
                    color: Colors.map["FG_MUTED"]
                    elide: Text.ElideRight
                }
            }

            Rectangle {
                id: uptimeChip
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                width: chipRow.implicitWidth + root.se(24)
                height: root.se(26)
                radius: root.se(8)
                color: Qt.alpha(Colors.map["FG"], 0.05)
                border.width: 1
                border.color: Qt.alpha(Colors.map["FG"], 0.08)

                Row {
                    id: chipRow
                    anchors.centerIn: parent
                    spacing: root.se(6)
                    Text {
                        text: Icons.glyph("clock")
                        font.pixelSize: root.se(12)
                        color: Colors.map["ACCENT_LOW"]
                    }
                    Text {
                        text: "up " + SystemInfoService.uptime
                        font.pixelSize: root.se(12)
                        color: Colors.map["FG"]
                    }
                }
            }
        }

        // Tile grid: column 0 is the rail, columns 1 to 4 are the tiles
        GridLayout {
            Layout.topMargin: root.se(10)
            Layout.fillWidth: true
            Layout.fillHeight: true
            columns: 5
            columnSpacing: root.gap
            rowSpacing: root.gap

            SystemInfoRail { label: "Software"; gridRow: 0; rows: 1; k: root.e; w: root.railW; cellH: root.cellH; gap: root.gap }
            SystemInfoRail { label: "Hardware"; gridRow: 1; rows: 2; k: root.e; w: root.railW; cellH: root.cellH; gap: root.gap }

            // ── Row 0: software ──
            SystemInfoTile {
                live: root.expanded
                k: root.e; gridRow: 0; gridCol: 1; w: root.spanW(1); h: root.cellH
                icon: Icons.glyph("linux"); label: "System"
                value: SystemInfoService.osLabel
                       || (SystemInfoService.osName || "").split(" ")[0]
                unit: SystemInfoService.osVersion
                sub1: SystemInfoService.kernel !== "" ? "Linux " + SystemInfoService.kernel : ""
            }
            SystemInfoTile {
                live: root.expanded
                k: root.e; gridRow: 0; gridCol: 2; w: root.spanW(1); h: root.cellH
                icon: Icons.glyph("window"); label: "Graphic env"
                value: SystemInfoService.wm
                unit: SystemInfoService.wmVersion !== "" ? "v" + SystemInfoService.wmVersion : ""
                sub1: root.cap(SystemInfoService.session)
            }
            SystemInfoTile {
                live: root.expanded
                k: root.e; gridRow: 0; gridCol: 3; w: root.spanW(1); h: root.cellH
                icon: Icons.glyph("terminal"); label: "Shell"
                value: SystemInfoService.loginShell
                unit: SystemInfoService.loginShellVersion !== ""
                      ? "v" + SystemInfoService.loginShellVersion : ""
                sub1: SystemInfoService.terminal !== ""
                      ? SystemInfoService.terminal
                        + (SystemInfoService.terminalVersion !== ""
                           ? " v" + SystemInfoService.terminalVersion : "")
                      : ""
                strong: true
            }
            SystemInfoTile {
                live: root.expanded
                k: root.e; gridRow: 0; gridCol: 4; w: root.spanW(1); h: root.cellH
                icon: Icons.glyph("cube"); label: "Rendering"
                value: SystemInfoService.panelScale
                unit: "scale"
                sub1: SystemInfoService.renderer
                sub2: SystemInfoService.panelVrr !== ""
                      ? "VRR " + SystemInfoService.panelVrr.toLowerCase()
                        + " · " + SystemInfoService.panelDepth : ""
            }

            // ── Row 1: CPU, memory, GPU ──
            SystemInfoTile {
                live: root.expanded
                k: root.e; gridRow: 1; gridCol: 1; w: root.spanW(1); h: root.cellH
                icon: Icons.glyph("cpu"); label: "CPU"
                value: SystemInfoService.cpuCores > 0
                       ? SystemInfoService.cpuCores : SystemInfoService.cpuThreads
                unit: (SystemInfoService.cpuCores > 0
                       ? "c / " + SystemInfoService.cpuThreads + "t" : "threads")
                      + (SystemInfoService.cpuBoost !== ""
                         ? " · max " + SystemInfoService.cpuBoost : "")
                sub1: SystemInfoService.cpuModel
                strong: true
                sub2: SystemInfoService.cpuInfo
            }
            SystemInfoTile {
                live: root.expanded
                k: root.e; gridRow: 1; gridCol: 2; w: root.spanW(1); h: root.cellH
                icon: Icons.glyph("memory"); label: "Memory"
                value: SystemInfoService.ramGb
                unit: "GB"
                sub1: SystemInfoService.swapText
            }
            SystemInfoCard {
                k: root.e; gridRow: 1; gridCol: 3; span: 2; w: root.spanW(2); h: root.cellH
                icon: Icons.glyph("gauge"); label: "GPU"

                RowLayout {
                    Layout.fillWidth: true
                    Layout.topMargin: Math.round(3 * root.e)
                    spacing: root.se(12)

                    Repeater {
                        model: SystemInfoService.gpuRows

                        ColumnLayout {
                            id: gpu
                            required property var modelData
                            Layout.fillWidth: true
                            Layout.preferredWidth: 1
                            Layout.minimumWidth: 0
                            Layout.alignment: Qt.AlignTop
                            spacing: 0

                            Text {
                                text: gpu.modelData.k
                                font.pixelSize: root.se(9)
                                color: Colors.map["ACCENT_LOW"]
                            }
                            Marquee {
                                Layout.fillWidth: true
                                running: root.expanded
                                text: gpu.modelData.v
                                font.pixelSize: root.se(12)
                                color: Colors.map["FG"]
                            }
                            Marquee {
                                Layout.fillWidth: true
                                visible: !!gpu.modelData.sub
                                running: root.expanded
                                text: gpu.modelData.sub ?? ""
                                font.pixelSize: root.se(9)
                                color: Colors.map["FG_MUTED"]
                            }
                        }
                    }
                }

                Item { Layout.fillHeight: true }
            }

            // ── Row 2: storage, panel, battery ──
            SystemInfoTile {
                live: root.expanded
                k: root.e; gridRow: 2; gridCol: 1; span: 2; w: root.spanW(2); h: root.cellH
                icon: Icons.glyph("storage"); label: "Storage"
                value: SystemInfoService.storageValue
                unit: SystemInfoService.storageUnit
                sub1: SystemInfoService.storageModel
                strong: true
                sub2: SystemInfoService.storageInfo
            }
            SystemInfoTile {
                live: root.expanded
                // Takes the battery's column when there is no battery
                k: root.e; gridRow: 2; gridCol: 3
                span: BatteryService.hasBattery ? 1 : 2
                w: root.spanW(span); h: root.cellH
                icon: Icons.glyph("desktop"); label: "Panel"
                value: SystemInfoService.panelRes
                valueSize: 16
                sub1: SystemInfoService.panelHz
                      + (SystemInfoService.panelSize !== "" ? " · " + SystemInfoService.panelSize : "")
                sub2: SystemInfoService.panelModel
            }
            SystemInfoTile {
                live: root.expanded
                visible: BatteryService.hasBattery
                k: root.e; gridRow: 2; gridCol: 4; w: root.spanW(1); h: root.cellH
                icon: Icons.glyph("battery"); label: "Battery"
                value: BatteryService.healthKnown
                       ? String(BatteryService.healthPercent) : String(BatteryService.chargePercent)
                unit: BatteryService.healthKnown ? "% health" : "% charge"
                bar: BatteryService.healthKnown ? BatteryService.healthPercent / 100 : -1
                barColor: root.healthColor(BatteryService.healthPercent)
                sub1: BatteryService.name
                strong: true
                sub2: BatteryService.detail
            }
        }
    }

    // ── Avatar + distro badge: one item that moves between states ──
    Item {
        id: avatarBox

        readonly property real size: root.mix(root.s(58), root.se(42))

        width: size
        height: size
        x: root.mix(root.s(14), root.se(16))
        y: root.mix((root.height - size) / 2, root.se(16))

        ClippingRectangle {
            anchors.fill: parent
            radius: width / 2
            color: Qt.alpha(Colors.map["ACCENT_LOW"], 0.15)
            border.width: 1
            border.color: Qt.alpha(Colors.map["FG"], 0.12)

            Image {
                id: avatar
                anchors.fill: parent
                source: SystemInfoService.avatarSource
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                visible: status === Image.Ready
            }
            Text {
                anchors.centerIn: parent
                visible: avatar.status !== Image.Ready
                text: Icons.glyph("user")
                font.pixelSize: avatarBox.size * 0.48
                color: Colors.map["ACCENT_LOW"]
            }
        }

        Rectangle {
            width: avatarBox.size * 0.33
            height: width
            radius: width / 2
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.rightMargin: -1
            anchors.bottomMargin: -1
            color: Colors.map["BG_FOCUSED"]
            border.width: 1
            border.color: Qt.alpha(Colors.map["FG"], 0.12)

            Text {
                anchors.centerIn: parent
                text: Icons.distro(SystemInfoService.distroId)
                font.pixelSize: parent.width * 0.58
                color: Colors.map["ACCENT_LOW"]
            }
        }
    }
}

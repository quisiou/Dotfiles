// quickshell/shell/widgets/base/NetworkCard.qml


import QtQuick
import QtQuick.Layouts
import ElysianShell.Themes
import ElysianShell.Services

Rectangle {
    id: root

    readonly property var _c: ActiveTheme.colors

    readonly property bool _wifi:   NetworkService.connectionType === "wifi"
    readonly property bool _online: NetworkService.enabled && NetworkService.connectionType !== "none"

    readonly property string _signalLabel: {
        const s = NetworkService.strength
        if (s >= 80) return "Excellent"
        if (s >= 60) return "Good"
        if (s >= 40) return "Fair"
        return "Weak"
    }

    radius: 24
    color: _c["BG_FOCUSED"]
    border.width: 1
    border.color: Qt.alpha(_c["FG"], 0.07)

    // "12.4 Mb/s" with a small, muted unit
    component Stat: ColumnLayout {
        property string label: ""
        property string arrow: ""
        property color arrowColor: "white"
        property real rate: 0
        readonly property var parts: NetworkStatsService.rateParts(rate)

        Layout.fillWidth: true
        Layout.fillHeight: false
        spacing: 0

        Text {
            textFormat: Text.RichText
            text: '<font color="' + parent.arrowColor + '">' + parent.arrow + '</font> ' + parent.label
            font.pixelSize: 11
            color: ActiveTheme.colors["FG_MUTED"]
        }
        Text {
            textFormat: Text.RichText
            text: parent.parts[0] + ' <span style="font-size:11px; color:' + ActiveTheme.colors["FG_MUTED"] + '">'
                  + parent.parts[1] + '</span>'
            font.pixelSize: 22
            font.weight: Font.Medium
            color: ActiveTheme.colors["FG"]
        }
    }

    component InfoRow: RowLayout {
        property string label: ""
        property string value: ""

        Layout.fillWidth: true
        Layout.fillHeight: false

        Text { text: parent.label; font.pixelSize: 12; color: ActiveTheme.colors["FG_MUTED"] }
        Item { Layout.fillWidth: true }
        Text { text: parent.value; font.pixelSize: 12; color: ActiveTheme.colors["FG"] }
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 14
        spacing: 10

        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: false

            Text {
                text: "Network"
                font.pixelSize: 14
                font.bold: true
                color: root._c["FG"]
            }
            Item { Layout.fillWidth: true }
            Text {
                text: !root._online ? "Offline"
                    : root._wifi    ? NetworkService.ssid
                    :                 "Ethernet"
                font.pixelSize: 12
                color: root._c["FG_MUTED"]
            }
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: false
            spacing: 10

            Stat {
                label: "Download"; arrow: "↓"; arrowColor: root._c["SUCCESS"]
                rate: NetworkStatsService.rxRate
            }
            Stat {
                label: "Upload"; arrow: "↑"; arrowColor: root._c["ANSI_BLUE"]
                rate: NetworkStatsService.txRate
            }
        }

        Sparkline {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.minimumHeight: 40
            points: NetworkStatsService.historySize
            series: [
                { values: NetworkStatsService.rxHistory, color: root._c["SUCCESS"] },
                { values: NetworkStatsService.txHistory, color: root._c["ANSI_BLUE"] }
            ]
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: false
            spacing: 2

            InfoRow {
                visible: root._wifi
                label: "Signal"
                value: root._signalLabel + " · " + NetworkService.strength + "%"
            }
            InfoRow {
                label: "Link speed"
                value: root._online && NetworkService.bitrate > 0
                       ? Math.round(NetworkService.bitrate / 1000) + " Mb/s" : "—"
            }
            InfoRow {
                label: "IP address"
                value: NetworkStatsService.ipAddress !== "" ? NetworkStatsService.ipAddress : "—"
            }
        }
    }
}

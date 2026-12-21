// quickshell/shell/widgets/base/NetworkCard.qml


import QtQuick
import QtQuick.Layouts
import qs.singletons.theme
import qs.singletons.services
import qs.widgets.components.control.pages.system.controls

Rectangle {
    id: root

    readonly property var _c: Colors.map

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
        readonly property var parts: NetworkService.rateParts(rate)

        Layout.fillWidth: true
        Layout.fillHeight: false
        spacing: 0

        Text {
            textFormat: Text.RichText
            text: '<font color="' + parent.arrowColor + '">' + parent.arrow + '</font> ' + parent.label
            font.pixelSize: 11
            color: Colors.map["FG_MUTED"]
        }
        Text {
            textFormat: Text.RichText
            text: parent.parts[0] + ' <span style="font-size:11px; color:' + Colors.map["FG_MUTED"] + '">'
                  + parent.parts[1] + '</span>'
            font.pixelSize: 22
            font.weight: Font.Medium
            color: Colors.map["FG"]
        }
    }

    component InfoRow: RowLayout {
        property string label: ""
        property string value: ""

        Layout.fillWidth: true
        Layout.fillHeight: false

        Text { text: parent.label; font.pixelSize: 12; color: Colors.map["FG_MUTED"] }
        Item { Layout.fillWidth: true }
        Text { text: parent.value; font.pixelSize: 12; color: Colors.map["FG"] }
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
                label: "Download"; arrow: Icons.glyph("arrow-down"); arrowColor: root._c["SUCCESS"]
                rate: NetworkService.rxRate
            }
            Stat {
                label: "Upload"; arrow: Icons.glyph("arrow-up"); arrowColor: root._c["ANSI_BLUE"]
                rate: NetworkService.txRate
            }
        }

        Sparkline {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.minimumHeight: 40
            points: NetworkService.historySize
            series: [
                { values: NetworkService.rxHistory, color: root._c["SUCCESS"] },
                { values: NetworkService.txHistory, color: root._c["ANSI_BLUE"] }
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
                value: NetworkService.ipAddress !== "" ? NetworkService.ipAddress : "—"
            }
        }
    }
}

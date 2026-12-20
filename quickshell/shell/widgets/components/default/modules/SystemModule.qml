/* quickshell/shell/widgets/components/default/modules/SystemModule.qml */


import QtQuick
import Quickshell
import ElysianShell.Services
import ElysianShell.Theme
import "../../../base"

Row {
    id: root
    spacing: 6

    // Shown only while the default microphone is muted
    Text {
        visible: VolumeService.sourceMuted
        anchors.verticalCenter: parent.verticalCenter
        text: String.fromCodePoint(0xF036D)         // nf-md-microphone_off
        font.family: "JetBrainsMono Nerd Font"
        font.pixelSize: 20
        color: Colors.map["ANSI_RED"]
    }

    Image {
        id: volumeIcon
        anchors.verticalCenter: parent.verticalCenter
        source: Icons.svg(VolumeService.muted ? "audio-volume-muted" : "audio-volume-high")
        sourceSize {
            width:  48
            height: 48
        }
        width:  24
        height: 24
        fillMode: Image.PreserveAspectFit
        smooth: true
        asynchronous: true
    }

    // Shown only while Bluetooth is on and at least one device is connected
    Image {
        visible: BluetoothService.enabled && BluetoothService.anyConnected
        anchors.verticalCenter: parent.verticalCenter
        source: Icons.svg("bluetooth-paired")
        sourceSize {
            width:  48
            height: 48
        }
        width:  24
        height: 24
        fillMode: Image.PreserveAspectFit
        smooth: true
        asynchronous: true
    }

    Image {
        id: networkIcon
        anchors.verticalCenter: parent.verticalCenter
        source: Icons.svg(NetworkService.iconName)
        sourceSize {
            width:  48
            height: 48
        }
        width:  24
        height: 24
        fillMode: Image.PreserveAspectFit
        smooth: true
        asynchronous: true
    }

    BatteryIcon {
        anchors.verticalCenter: parent.verticalCenter
        percent: BatteryService.chargePercent
        charging: BatteryService.charging
        showPercent: true
        normalColor: Colors.map["ACCENT_LOW"]
        borderColor: Colors.map["FG"]
    }
}

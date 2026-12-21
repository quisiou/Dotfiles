/* quickshell/shell/widgets/components/default/modules/SystemModule.qml */


import QtQuick
import qs.singletons.services
import qs.singletons.theme
import qs.widgets.base

Row {
    id: root
    spacing: 6

    // Shown only while the default microphone is muted
    Icon {
        visible: VolumeService.sourceMuted
        anchors.verticalCenter: parent.verticalCenter
        glyph: "microphone-off"
        size: 20
        color: Colors.map["ANSI_RED"]
    }

    Icon {
        anchors.verticalCenter: parent.verticalCenter
        svg: VolumeService.muted ? "audio-volume-muted" : "audio-volume-high"
        size: 24
    }

    // Shown only while Bluetooth is on and at least one device is connected
    Icon {
        visible: BluetoothService.enabled && BluetoothService.anyConnected
        anchors.verticalCenter: parent.verticalCenter
        svg: "bluetooth-paired"
        size: 24
    }

    Icon {
        anchors.verticalCenter: parent.verticalCenter
        svg: NetworkService.iconName
        size: 24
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

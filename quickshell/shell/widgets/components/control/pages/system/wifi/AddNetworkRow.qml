/* quickshell/shell/widgets/components/control/pages/system/wifi/AddNetworkRow.qml */


pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.singletons.theme
import qs.widgets.components.control.pages.system.controls

// "Add network…": last row of the Wi-Fi list. Opens a form for hidden networks and
// networks that aren't in range.
Item {
    id: an

    property bool open: false
    property bool busy: false
    property string error: ""
    signal toggled()
    signal submitted(var cfg)

    readonly property var c: Colors.map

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
        glyph: Icons.glyph("plus")        // nf-md-plus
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

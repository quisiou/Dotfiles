/* quickshell/shell/widgets/components/control/pages/system/wifi/EnterpriseRow.qml */


pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.singletons.theme
import qs.widgets.components.control.pages.system.controls

// The sign-in form itself. kind: "eap" (WPA/WPA2 Enterprise) or "leap"
Item {
    id: ep

    property string kind: "eap"
    property bool wrong: false
    signal submitted(var cfg)
    signal cancelled()

    readonly property var c: Colors.map
    readonly property string iconFont: Icons.font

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
                    text: Icons.glyph(ep.advanced ? "chevron-up-md" : "chevron-down-md")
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
                        text: Icons.glyph("delete")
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

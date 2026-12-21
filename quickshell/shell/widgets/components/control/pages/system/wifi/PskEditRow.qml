/* quickshell/shell/widgets/components/control/pages/system/wifi/PskEditRow.qml */


pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.singletons.theme
import qs.widgets.components.control.pages.system.controls

// Saved password-only network: shows the saved password (hidden until the eye is
// pressed), lets you change it, or forget the network
Item {
    id: pe

    property var profile: null
    signal submitted(string psk, bool autoconnect)
    signal cancelled()
    signal forgetRequested()

    readonly property var c: Colors.map
    readonly property string iconFont: Icons.font
    readonly property string saved: profile?.psk ?? ""
    readonly property bool savedAuto: profile?.autoconnect ?? true

    property bool auto: true
    readonly property bool pwChanged: field.text !== saved && field.text.length >= 8
    readonly property bool autoChanged: profile !== null && auto !== savedAuto
    readonly property bool valid: pwChanged || autoChanged

    function submit(): void {
        if (valid) pe.submitted(pwChanged ? field.text : "", auto)
    }

    onProfileChanged: {
        field.text = profile?.psk ?? ""
        auto = profile?.autoconnect ?? true
    }

    implicitHeight: col.implicitHeight + 12

    Component.onCompleted: field.input.forceActiveFocus()
    Keys.onEscapePressed: event => { event.accepted = true; pe.cancelled() }

    ColumnLayout {
        id: col
        anchors {
            left: parent.left; leftMargin: 60
            right: parent.right; rightMargin: 18
            top: parent.top; topMargin: 2
        }
        spacing: 8

        EntField {
            id: field
            Layout.fillWidth: true
            hint: "Password"
            secret: true
            onAccepted: pe.submit()
        }

        Text {
            visible: pe.profile !== null && pe.saved === ""
            Layout.fillWidth: true
            leftPadding: 6
            wrapMode: Text.WordWrap
            text: "The saved password can’t be read. You can still set a new one."
            font.pixelSize: 12
            color: pe.c["FG_MUTED"]
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.topMargin: 2
            spacing: 12

            Column {
                Layout.fillWidth: true
                spacing: 0

                Text {
                    text: "Connect automatically"
                    font.pixelSize: 13
                    color: pe.c["FG"]
                }
                Text {
                    text: "Join it whenever it’s in range"
                    font.pixelSize: 12
                    color: pe.c["FG_MUTED"]
                }
            }
            ToggleSwitch {
                checked: pe.auto
                onToggled: pe.auto = !pe.auto
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            Rectangle {
                implicitWidth: peForget.implicitWidth + 24
                implicitHeight: 34
                radius: 17
                color: Qt.alpha(pe.c["ANSI_RED"], 0.15)

                Row {
                    id: peForget
                    anchors.centerIn: parent
                    spacing: 6

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: Icons.glyph("delete")     // nf-md-delete
                        font.family: pe.iconFont
                        font.pixelSize: 14
                        color: pe.c["ANSI_RED"]
                    }
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: "Forget"
                        font.pixelSize: 13
                        color: pe.c["ANSI_RED"]
                    }
                }
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: pe.forgetRequested()
                }
            }

            Item { Layout.fillWidth: true }

            Rectangle {
                implicitWidth: peCancel.implicitWidth + 24
                implicitHeight: 34
                radius: 17
                color: pe.c["BG_SELECTED"]

                Text {
                    id: peCancel
                    anchors.centerIn: parent
                    text: "Cancel"
                    font.pixelSize: 13
                    color: pe.c["FG_MUTED"]
                }
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: pe.cancelled()
                }
            }
            Rectangle {
                implicitWidth: peSave.implicitWidth + 24
                implicitHeight: 34
                radius: 17
                color: pe.valid ? pe.c["ACCENT_LOW"] : pe.c["BG_SELECTED"]
                Behavior on color { ColorAnimation { duration: 120 } }

                Text {
                    id: peSave
                    anchors.centerIn: parent
                    text: "Save"
                    font.pixelSize: 13
                    color: pe.valid ? pe.c["BG_DEEP"] : pe.c["FG_MUTED"]
                }
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: pe.submit()
                }
            }
        }
    }
}

/* quickshell/shell/common/InputField.qml */


import QtQuick
import qs.core.theme

Rectangle {
    id: root

    property alias text: field.text
    property alias input: field
    property string hint: ""
    property int echoMode: TextInput.Normal
    property bool canHide: false                // offer an eye when the text is hidden
    property bool reveal: false
    property bool compact: false                // smaller, for forms
    property Item nextInput: null               // Tab target
    property var forwardTo: []                  // items that see keys before the field does
    property string chip: ""                    // tag shown before the text
    property color textColor: Colors.map["FG"]

    signal accepted()
    signal keyPressed(var event)          // set event.accepted to consume it

    function focusInput(): void { field.forceActiveFocus() }

    readonly property var c: Colors.map
    readonly property bool _hasEye: canHide && echoMode !== TextInput.Normal
    readonly property real _padding: compact ? 14 : 20
    readonly property int _fontSize: compact ? 13 : 15

    implicitHeight: compact ? 34 : 44
    radius: height / 2
    color: c["BG_DARKEST"]
    border.width: 1
    border.color: field.activeFocus ? c["ACCENT_LOW"] : Qt.alpha(c["FG"], 0.09)

    Behavior on border.color { ColorAnimation { duration: Style.animFast } }

    TextInput {
        id: field
        anchors {
            fill: parent
            leftMargin: root.chip !== "" ? chipBox.width + 18 : root._padding
            rightMargin: root._hasEye ? 40 : root._padding
        }
        verticalAlignment: TextInput.AlignVCenter
        clip: true
        color: root.textColor
        selectionColor: root.c["ACCENT_LOW"]
        selectedTextColor: root.c["BG_DEEP"]
        font.pixelSize: root._fontSize
        echoMode: root._hasEye && root.reveal ? TextInput.Normal : root.echoMode
        passwordCharacter: "•"
        KeyNavigation.tab: root.nextInput
        onAccepted: root.accepted()

        Keys.priority: Keys.BeforeItem
        Keys.forwardTo: root.forwardTo
        Keys.onPressed: event => root.keyPressed(event)

        Text {
            anchors.verticalCenter: parent.verticalCenter
            visible: field.text === ""
            text: root.hint
            color: root.c["FG_MUTED"]
            font.pixelSize: root._fontSize
        }
    }

    Item {
        visible: root._hasEye
        anchors { right: parent.right; rightMargin: 6; verticalCenter: parent.verticalCenter }
        width: 28; height: 28

        Text {
            anchors.centerIn: parent
            text: Icons.glyph(root.reveal ? "eye-off" : "eye")
            font.family: Icons.font
            font.pixelSize: 16
            color: root.reveal ? root.c["ACCENT_LOW"] : root.c["FG_MUTED"]
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: { root.reveal = !root.reveal; root.focusInput() }
        }
    }

    Rectangle {
        id: chipBox
        visible: root.chip !== ""
        anchors { left: parent.left; leftMargin: 9; verticalCenter: parent.verticalCenter }
        width: chipText.implicitWidth + 20
        height: parent.height - 18
        radius: height / 2
        color: root.c["ACCENT_DIM"]

        Text {
            id: chipText
            anchors.centerIn: parent
            text: root.chip
            color: root.c["FG"]
            font.pixelSize: 12
            font.weight: Font.Medium
        }
    }
}

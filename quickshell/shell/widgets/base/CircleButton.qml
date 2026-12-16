// quickshell/shell/widgets/base/CircleButton.qml


import QtQuick
import ElysianShell.Themes

// Round one-shot button (screenshot, power...)
Rectangle {
    id: root

    property string icon: ""
    property color iconColor: ActiveTheme.colors["FG"]

    signal clicked()

    implicitWidth: 44
    implicitHeight: 44
    radius: width / 2

    color: area.containsMouse ? ActiveTheme.colors["BG_ACTIVE"] : ActiveTheme.colors["BG_FOCUSED"]
    border.width: 1
    border.color: Qt.alpha(ActiveTheme.colors["FG"], 0.07)
    scale: area.pressed ? 0.92 : 1.0

    Behavior on color { ColorAnimation { duration: 120 } }
    Behavior on scale { NumberAnimation { duration: 90 } }

    Text {
        anchors.centerIn: parent
        text: root.icon
        font.family: "JetBrainsMono Nerd Font"
        font.pixelSize: Math.round(root.height * 0.42)
        color: root.iconColor
    }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}

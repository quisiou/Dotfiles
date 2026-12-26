/* quickshell/shell/widgets/Windows/NotificationDisplay.qml */


import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import Quickshell.Wayland
import qs.singletons.theme
import qs.singletons.services
import qs.widgets.components.notification

Variants {
    model: Quickshell.screens

    // qmllint disable uncreatable-type
    PanelWindow {
    // qmllint enable uncreatable-type
        required property var modelData
        screen: modelData

        color:          "transparent"
        focusable:      false
        visible:        NotificationService.notifications.length > 0
        implicitWidth:  380
        implicitHeight: column.implicitHeight + 20

        WlrLayershell.layer:         WlrLayer.Overlay
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
        WlrLayershell.namespace:     "notification-display"
        exclusionMode:               ExclusionMode.Ignore

        anchors.top:   true
        anchors.right: true

        ColumnLayout {
            id: column
            anchors {
                top:         parent.top
                right:       parent.right
                topMargin:   12
                rightMargin: 12
            }
            width:   360
            spacing: 8

            Repeater {
                model: ScriptModel {
                    values:     NotificationService.notifications
                    objectProp: "seqId"
                }

                delegate: NotificationCard {}
            }
        }
    }
}

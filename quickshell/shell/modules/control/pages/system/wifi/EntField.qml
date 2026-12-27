/* quickshell/shell/modules/control/pages/system/wifi/EntField.qml */


import QtQuick
import qs.common

// InputField preset for the Wi-Fi forms; `secret` hides the text and adds the eye
InputField {
    property bool secret: false

    compact: true
    echoMode: secret ? TextInput.Password : TextInput.Normal
    canHide: secret
}

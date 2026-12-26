/* quickshell/shell/singletons/services/LockService.qml */


pragma Singleton

import Quickshell
import Quickshell.Services.Pam
import QtQuick

Singleton {
    id: root

    readonly property bool busy: pam.active

    signal succeeded()
    signal failed()

    // Returns false if authentication couldn't be started
    function authenticate(password: string): bool {
        if (busy) return false
        _password = password
        const started = pam.start()
        if (!started) _password = ""
        return started
    }

    property string _password: ""

    PamContext {
        id: pam
        onPamMessage: if (responseRequired) respond(root._password)
        onCompleted: (result) => {
            root._password = ""
            if (result === PamResult.Success) root.succeeded()
            else root.failed()
        }
        onError: (error) => console.log("PAM error:", error)
    }
}

/* quickshell/shell/singletons/services/AuthService.qml */


pragma Singleton

import Quickshell
import Quickshell.Services.Polkit

Singleton {
    id: root

    readonly property bool active: agent.isActive
    readonly property var  flow:   agent.flow

    function submit(password: string): void {
        if (flow) flow.submit(password)
    }

    function cancel(): void {
        if (flow) flow.cancelAuthenticationRequest()
    }

    PolkitAgent { id: agent }
}

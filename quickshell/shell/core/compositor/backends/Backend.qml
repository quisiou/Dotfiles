/* quickshell/shell/core/compositor/backends/Backend.qml */


import QtQuick
import Quickshell

// The interface every backend follows. Also the fallback: it does nothing.
Scope {
    property var workspaces: []          // [{ id, active, exists }]
    signal workspaceSwitched()

    function activateWorkspace(id: int): void {
        console.warn("Compositor: activateWorkspace is not supported")
    }
}

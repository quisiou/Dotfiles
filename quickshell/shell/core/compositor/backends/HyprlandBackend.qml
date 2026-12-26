/* quickshell/shell/core/compositor/backends/HyprlandBackend.qml */


import QtQuick
import Quickshell.Hyprland

Backend {
    id: root

    function _find(id) {
        return Hyprland.workspaces.values.find(w => w.id === id) ?? null
    }

    function _rebuild() {
        root.workspaces = Array.from({ length: 10 }, (_, i) => {
            const ws = root._find(i + 1)
            return { id: i + 1, active: ws?.focused ?? false, exists: ws !== null }
        })
    }

    function activateWorkspace(id: int): void {
        const ws = _find(id)
        if (ws) ws.activate()
        else Hyprland.dispatch("hl.dsp.focus({ workspace = " + id + " })")
    }

    Connections {
        target: Hyprland.workspaces
        function onValuesChanged() { root._rebuild() }
    }

    Connections {
        target: Hyprland
        function onFocusedWorkspaceChanged() { root._rebuild() }
        function onRawEvent(event) {
            if (event.name === "workspacev2") root.workspaceSwitched()
        }
    }

    Component.onCompleted: _rebuild()
}

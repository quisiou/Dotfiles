/* quickshell/shell/core/compositor/Compositor.qml */


pragma Singleton

import QtQuick
import Quickshell
import qs.core.compositor.backends

Singleton {
    id: root

    readonly property string _backendName:
          Quickshell.env("HYPRLAND_INSTANCE_SIGNATURE") ? "HyprlandBackend"
        : "Backend"            // add more backends

    readonly property var backend: loader.item
    readonly property var workspaces: backend?.workspaces ?? []
    readonly property var binds: backend?.binds ?? []

    signal workspaceSwitched()

    function activateWorkspace(id: int): void { backend?.activateWorkspace(id) }

    LazyLoader {
        id: loader
        source: "backends/" + root._backendName + ".qml"
        active: true
    }

    Connections {
        target: root.backend
        function onWorkspaceSwitched() { root.workspaceSwitched() }
    }
}

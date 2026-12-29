/* quickshell/shell/core/compositor/Compositor.qml */


pragma Singleton

import QtQuick
import Quickshell
import qs.core.compositor.backends

Singleton {
    id: root

    readonly property string _backendName:
          Quickshell.env("NIRI_SOCKET")                 ? "NiriBackend"
        : Quickshell.env("SWAYSOCK")                    ? "SwayBackend"
        : Quickshell.env("HYPRLAND_INSTANCE_SIGNATURE") ? "HyprlandBackend"
        : "Backend"            // add more backends

    readonly property var backend:          loader.item
    readonly property var workspaces:       backend?.workspaces ?? []
    readonly property var binds:            backend?.binds ?? []
    readonly property var monitor:          backend?.monitor ?? null
    readonly property string version:       backend?.version ?? ""
    readonly property bool panelAboveLock:  backend?.panelAboveLock ?? false
    readonly property bool blursBehindLock: backend?.blursBehindLock ?? false

    signal workspaceSwitched()

    function activateWorkspace(id: int): void {
        backend?.activateWorkspace(id)
    }
    function refreshInfo(): void {
        backend?.refreshInfo()
    }
    function nightLightCommand(temperature: int): var {
        return backend?.nightLightCommand(temperature) ?? []
    }
    function screenshotRegion(): void {
        backend?.screenshotRegion()
    }
    function setScreenPower(on: bool): void {
        backend?.setScreenPower(on)
    }
    function refreshPointer(): void {
        backend?.refreshPointer()
    }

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

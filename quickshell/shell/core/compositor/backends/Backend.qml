/* quickshell/shell/core/compositor/backends/Backend.qml */


import QtQuick
import Quickshell

// The interface every backend follows. Also the fallback: it does nothing.
Scope {
    property var workspaces:        []      // [{ id, active, exists }]
    property var binds:             []      // [{ chords: [{ mods, key }], description }]
    property var monitor:           null    // { width, height, refreshRate, scale, model, vrr, bitDepth }
    property string version:        ""
    property bool panelAboveLock:   false
    property bool blursBehindLock:  false

    signal workspaceSwitched()

    function activateWorkspace(id: int): void {
        console.warn("Compositor: activateWorkspace is not supported")
    }
    function refreshInfo(): void {}
    function nightLightCommand(temperature: int): var {
        return []       // empty = unsupported
    }
    function screenshotRegion(): void {
        console.warn("Compositor: screenshots are not supported")
    }
    function setScreenPower(on: bool): void {
        Quickshell.execDetached(["wlopm", on ? "--on" : "--off", "*"])
    }
    function refreshPointer(): void {}
}

/* quickshell/shell/shell.qml */


import QtQuick
import Quickshell
import Quickshell.Io
import qs.widgets.windows as Windows
import qs.singletons.services
import qs.singletons.theme

ShellRoot {
    id: root

    // ── Typed proxies for loaded menu items ─────────────────────────────
    readonly property Windows.TrayMenu      trayMenu:       trayMenuLoader.item         as Windows.TrayMenu
    readonly property Windows.QuickAppsMenu quickAppsMenu:  quickAppsMenuLoader.item    as Windows.QuickAppsMenu
    readonly property Windows.ControlMenu   controlMenu:    controlMenuLoader.item      as Windows.ControlMenu

    Component.onCompleted: {
        NotificationService.fallbackIcon = Icons.svg("notification-bell")
        TrayService.init()
    }

    Loader {
        id: trayMenuLoader
        active: false
        source: "widgets/windows/TrayMenu.qml"
        visible: false

        onItemChanged: {
            let menu = item as Windows.TrayMenu
            if (menu) menu.menuClosed.connect(() => trayMenuLoader.active = false)
        }
    }

    Loader {
        id: quickAppsMenuLoader
        active: false
        source: "widgets/windows/QuickAppsMenu.qml"
        visible: false

        onItemChanged: {
            let menu = item as Windows.QuickAppsMenu
            if (menu) menu.menuClosed.connect(() => quickAppsMenuLoader.active = false)
        }
    }

    Loader {
        active: true
        source: "widgets/windows/NotificationDisplay.qml"
    }

    Loader {
        id: controlMenuLoader
        active: true
        source: "widgets/windows/ControlMenu.qml"
    }


    function closeOtherMenus(exceptLoader) {
        if (exceptLoader !== controlMenuLoader)
            root.controlMenu.reset()
        if (exceptLoader !== trayMenuLoader && root.trayMenu?.visible)
            root.trayMenu.closeMenu()
        if (exceptLoader !== quickAppsMenuLoader && root.quickAppsMenu?.visible)
            root.quickAppsMenu.closeMenu()
    }

    IpcHandler {
        target: "toggleTrayMenu"
        function handle(): void {
            if (!trayMenuLoader.active)
                trayMenuLoader.active = true
            if (!root.trayMenu) return
            if (!root.trayMenu.visible) {
                root.closeOtherMenus(trayMenuLoader)
                root.trayMenu.openMenu()
            }
            else {
                root.trayMenu.closeMenu()
            }
        }
    }

    IpcHandler {
        target: "toggleQuickAppsMenu"
        function handle(): void {
            if (!quickAppsMenuLoader.active)
                quickAppsMenuLoader.active = true
            if (!root.quickAppsMenu) return
            if (!root.quickAppsMenu.visible) {
                root.closeOtherMenus(quickAppsMenuLoader)
                root.quickAppsMenu.openMenu()
            }
            else {
                root.quickAppsMenu.closeMenu()
            }
        }
    }

    IpcHandler {
        target: "controlMenu"
        function toggleLauncher(): void {
            root.closeOtherMenus(controlMenuLoader)
            root.controlMenu.toggleLauncher()
        }
        function toggleSessionMenu(): void {
            root.closeOtherMenus(controlMenuLoader)
            root.controlMenu.toggleSessionMenu()
        }
        function toggleKeybinds(): void {
            root.closeOtherMenus(controlMenuLoader)
            root.controlMenu.toggleKeybinds()
        }
        function lockSession(): void {
            root.closeOtherMenus(controlMenuLoader)
            root.controlMenu.lockSession()
        }
        function reset(): void {
            root.closeOtherMenus(controlMenuLoader)
            root.controlMenu.reset()
        }
        function askPass(prompt: string, pipe: string): void {
            root.closeOtherMenus(controlMenuLoader)
            root.controlMenu.askPass(prompt, pipe)
        }
        function openControlTab(tabName: string): void {
            root.closeOtherMenus(controlMenuLoader)
            root.controlMenu.openControlTab(tabName)
        }
    }
}

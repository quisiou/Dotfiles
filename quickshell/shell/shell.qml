/* quickshell/shell/shell.qml */


import QtQuick
import Quickshell
import Quickshell.Io
import qs.windows as Windows
import qs.core.services
import qs.core.theme

ShellRoot {
    id: root

    // ── Typed proxies for loaded menu items ─────────────────────────────
    readonly property Windows.TrayMenu      trayMenu:       trayMenuLoader.item         as Windows.TrayMenu
    readonly property Windows.QuickAppsMenu quickAppsMenu:  quickAppsMenuLoader.item    as Windows.QuickAppsMenu
    readonly property Windows.TopBar   topBar:    topBarLoader.item      as Windows.TopBar

    Component.onCompleted: {
        SystemInfoService.loadDetails()
        NotificationService.fallbackIcon = Icons.svg("notification-bell")
        TrayService.init()
    }

    Loader {
        id: trayMenuLoader
        active: false
        source: "windows/TrayMenu.qml"
        visible: false

        onItemChanged: {
            let menu = item as Windows.TrayMenu
            if (menu) menu.menuClosed.connect(() => trayMenuLoader.active = false)
        }
    }

    Loader {
        id: quickAppsMenuLoader
        active: false
        source: "windows/QuickAppsMenu.qml"
        visible: false

        onItemChanged: {
            let menu = item as Windows.QuickAppsMenu
            if (menu) menu.menuClosed.connect(() => quickAppsMenuLoader.active = false)
        }
    }

    Loader {
        active: true
        source: "windows/NotificationDisplay.qml"
    }

    Loader {
        id: topBarLoader
        active: true
        source: "windows/TopBar.qml"
    }

    function closeOtherMenus(exceptLoader) {
        if (exceptLoader !== topBarLoader)
            root.topBar.reset()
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
            root.closeOtherMenus(topBarLoader)
            root.topBar.toggleLauncher()
        }
        function toggleSessionMenu(): void {
            root.closeOtherMenus(topBarLoader)
            root.topBar.toggleSessionMenu()
        }
        function toggleKeybinds(): void {
            root.closeOtherMenus(topBarLoader)
            root.topBar.toggleKeybinds()
        }
        function lockSession(): void {
            root.closeOtherMenus(topBarLoader)
            root.topBar.lockSession()
        }
        function reset(): void {
            root.closeOtherMenus(topBarLoader)
            root.topBar.reset()
        }
        function askPass(prompt: string, pipe: string): void {
            root.closeOtherMenus(topBarLoader)
            root.topBar.askPass(prompt, pipe)
        }
        function openControlTab(tabName: string): void {
            root.closeOtherMenus(topBarLoader)
            root.topBar.openControlTab(tabName)
        }
        function togglePeek(): void {
            root.topBar?.togglePeek()
        }
    }
}

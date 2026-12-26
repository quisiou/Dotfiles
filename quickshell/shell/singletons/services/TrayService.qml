/* quickshell/shell/singletons/services/TrayService.qml */


pragma Singleton

import Quickshell
import Quickshell.Services.SystemTray

Singleton {
    id: root

    readonly property var items: SystemTray.items

    // Called once from shell.qml so the tray is set up at startup
    function init(): void {}

    function activate(item: var): void {
        if (!item.onlyMenu) item.activate()
    }
}

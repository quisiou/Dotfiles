/* quickshell/modules/Services/Screenshot/ScreenshotService.qml */


pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

// Drag a region -> saved to ~/Pictures/Screenshots and copied to the clipboard.
// Needs: grim, slurp, wl-clipboard, libnotify. Change the script to taste.
Singleton {
    id: root

    function captureRegion(): void {
        region.running = true
    }

    Process {
        id: region
        command: [ "hyprshot", "-m", "region" ]
    }
}

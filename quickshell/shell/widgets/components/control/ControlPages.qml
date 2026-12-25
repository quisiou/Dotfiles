/* quickshell/shell/widgets/components/control/ControlPages.qml */

// The pages of the control center, its tab list and the region screenshot started from the
// System page. Pages are created the first time their tab is shown and kept afterwards
// (TabView re-parents them), so they are created under this item and never destroyed.

pragma ComponentBehavior: Bound

import Quickshell.Io
import QtQuick
import qs.singletons.theme
import qs.widgets.components.control.pages.dashboard
import qs.widgets.components.control.pages.media
import qs.widgets.components.control.pages.performance
import qs.widgets.components.control.pages.system

Item {
    id: root

    signal sessionRequested()           // the System page asks for the session menu
    signal closeRequested()             // the control center must close (before a screenshot)

    property int currentIndex: 0

    readonly property var tabs: [
        { name: "Dashboard",    icon: Icons.glyph("tab-dashboard"),   page: () => root._page(0) },
        { name: "Media",        icon: Icons.glyph("tab-media"),       page: () => root._page(1) },
        { name: "Performance",  icon: Icons.glyph("tab-performance"), page: () => root._page(2) },
        { name: "System",       icon: Icons.glyph("tab-system"),      page: () => root._page(3) }
    ]

    // Select a tab by name (unknown name: the first one)
    function openTab(tabName: string): void {
        const idx = root.tabs.findIndex(t => t.name === tabName)
        root.currentIndex = idx >= 0 ? idx : 0
    }

    Component { id: dashboardPageComponent;   DashboardPage   { visible: false } }
    Component { id: mediaPageComponent;       MediaPage       { visible: false } }
    Component { id: performancePageComponent; PerformancePage { visible: false } }
    Component {
        id: systemPageComponent
        SystemPage {
            visible: false

            onSessionRequested: root.sessionRequested()
            onScreenshotRequested: {
                root.closeRequested()           // close the control center first
                screenshotTimer.restart()
            }
        }
    }

    readonly property var _pageComponents: [
        dashboardPageComponent, mediaPageComponent, performancePageComponent, systemPageComponent
    ]
    property var _pages: [null, null, null, null]       // filled one by one, never replaced

    // The page of tab i, built on first request and kept afterwards
    function _page(i) {
        if (!_pages[i]) {
            _pages[i] = _pageComponents[i].createObject(root)
            if (!_pages[i]) console.warn("Control center: could not create page", i)
        }
        return _pages[i]
    }

    Timer {
        id: screenshotTimer
        interval: 500                       // let the pill finish closing
        onTriggered: regionScreenshotProc.running = true
    }

    Process {
        id: regionScreenshotProc
        command: [ "hyprshot", "-m", "region" ]
    }
}

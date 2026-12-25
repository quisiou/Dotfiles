/* quickshell/shell/widgets/ControlMenu.qml */


pragma ComponentBehavior: Bound

import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.Polkit
import QtQuick
import qs.singletons.services
import qs.singletons.theme
import qs.widgets.base
import qs.widgets.components.auth
import qs.widgets.components.control
import qs.widgets.components.control.pages.dashboard
import qs.widgets.components.control.pages.media
import qs.widgets.components.control.pages.performance
import qs.widgets.components.control.pages.system
import qs.widgets.components.default
import qs.widgets.components.keybinds
import qs.widgets.components.lock
import qs.widgets.components.launcher
import qs.widgets.components.launcher.modes
import qs.widgets.components.session
import qs.widgets.components.osd

// qmllint disable uncreatable-type
PanelWindow {
// qmllint enable uncreatable-type
    id: panwin
    readonly property int topbarHeight: 40

    readonly property real lipHeight: 32
    readonly property real pillHeight: 36
    readonly property real pillGap: 6
    readonly property real lipOverlap: 6

    // The container is a pill only while it is the lock UI
    readonly property bool isPill: root.pillWidget === "lock"

    exclusiveZone: lipHeight - lipOverlap
    exclusionMode: ExclusionMode.Normal

    implicitWidth: screen.width
    implicitHeight: screen.height

    WlrLayershell.layer: root.pillWidget !== "default" ? WlrLayer.Overlay : WlrLayer.Top
    WlrLayershell.keyboardFocus: root.pillWidget === "default"
        || root.pillWidget === "volume"
        || root.pillWidget === "brightness"
        || root.pillWidget === "workspace"
        || root.pillWidget === "lock"
            ? WlrKeyboardFocus.None
            : WlrKeyboardFocus.Exclusive
    WlrLayershell.namespace: "elysian-top-bar"

    mask: Region { item: root }

    anchors { top: true; right: true; left: true }
    color: "transparent"

    focusable: true

    // ── Content ───────────────────────────────────────────────────────────────
    MorphingContainer {
        id: root
        isPill: panwin.isPill
        pillMorphDuration: lockScreen.pillMorphMs
        readonly property int _defaultClockPixelSize: 16

        DefaultMenu {
            id: defaultMenu
            anchors.fill: parent
            barHeight: panwin.lipHeight
            clockPixelSize: root._defaultClockPixelSize
            mouseEnabled: root.pillWidget === "default"

            onDashboardTabRequested: root.openControlTab("Dashboard")
            onSystemTabRequested: root.openControlTab("System")
            onMediaTabRequested: root.openControlTab("Media")
        }

        defaultItem: defaultMenu

        readonly property int _menuHideTimer: 1000

        property string pillWidget: "default"
        property var _entries: []

        property var authQueue: []
        readonly property bool authBusy: pillWidget === "auth" || pillWidget === "auth-askpass"
        property bool lastAskpassFailed: false
        property bool _askpassPendingResult: false

        function requestAuth(entry) {
            authQueue.push(entry)
            _processAuthQueue()
        }

        function _processAuthQueue() {
            if (authBusy || authQueue.length === 0 || lockScreen.isLocked) return
            var next = authQueue.shift()
            if (next.type === "polkit") {
                pillWidget = "auth"
            } else if (next.type === "askpass") {
                askpassSettleTimer.stop()
                root.lastAskpassFailed = root._askpassPendingResult
                root._askpassPendingResult = false
                askpassFlow.start(next.prompt, next.pipe)
                pillWidget = "auth-askpass"
            }
        }

        anchors {
            top: parent.top
            topMargin: panwin.pillGap * root.detach
            horizontalCenter: parent.horizontalCenter
        }
        color: Colors.map["BG"]
        cornerRadius: panwin.topbarHeight / 2

        // ── Public API ────────────────────────────────────────────────────────────
        function toggleLauncher(): void {
            if (pillWidget === "auth" || lockScreen.isLocked) return
            pillWidget = pillWidget === "launcher" ? "default" : "launcher"
        }
        function toggleSessionMenu(): void {
            if (pillWidget === "auth" || lockScreen.isLocked) return
            pillWidget = pillWidget === "session" ? "default" : "session"
        }
        function toggleKeybinds(): void {
            if (pillWidget === "auth" || lockScreen.isLocked) return
            pillWidget = pillWidget === "keybinds" ? "default" : "keybinds"
        }
        function lockSession(): void {
            if (pillWidget === "auth" || lockScreen.isLocked) return
            pillWidget = "lock"
            lockScreen.lock()
        }
        function reset(): void {
            if (pillWidget === "auth" || lockScreen.isLocked) return
            pillWidget = "default"
        }
        function askPass(prompt: string, pipe: string): void {
            root.requestAuth({ type: "askpass", prompt: prompt, pipe: pipe })
        }
        function openControlTab(tabName: string): void {
            const idx = root._controlCenterTabs.findIndex(t => t.name === tabName)
            root._controlCenterCurrentIndex = idx >= 0 ? idx : 0
            root.pillWidget = "control"
        }

        // Back to the lip: collapse it instantly (no visible shrinking) unless the pointer really is
        // inside the footprint the expanded lip will have (still reported by
        // defaultMenu's implicit size here, because `expanded` hasn't changed yet).
        function _settleHoverOnDefault(): void {
            if (!defaultMenu.expanded) return
            const p = pillHoverHandler.point.scenePosition
            const halfW = defaultMenu.implicitWidth / 2
            const cx = panwin.width / 2
            const inside = p.x >= cx - halfW && p.x <= cx + halfW
                        && p.y >= 0 && p.y <= defaultMenu.implicitHeight
            if (!inside) defaultMenu.collapseNow()
        }

        BluetoothMode  { id: bluetoothMode }
        WallpaperMode  { id: wallpaperMode }
        ColorThemeMode { id: colorThemeMode }
        readonly property var _launchModes: [bluetoothMode, wallpaperMode, colorThemeMode]

        function _rebuildEntries() {     // App entries
            root._entries = DesktopEntries.applications.values
                .filter(app => !app.noDisplay)
                .map(app => ({
                    id:      app.id ?? app.name,
                    name:    app.name,
                    icon:    app.icon ? "image://icon/" + app.icon : "",
                    comment: app.comment ?? "",
                    action:  (function(a) { return () => a.execute() })(app)
                }))
                .sort((a, b) => a.name.localeCompare(b.name))
        }

        // Control center pages: created the first time the control center opens, then kept
        Component { id: dashboardPageComponent;   DashboardPage   { visible: false } }
        Component { id: mediaPageComponent;       MediaPage       { visible: false } }
        Component { id: performancePageComponent; PerformancePage { visible: false } }
        Component {
            id: systemPageComponent
            SystemPage {
                visible: false

                onSessionRequested: root.toggleSessionMenu()
                onScreenshotRequested: {
                    root.reset()                    // close the control center first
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

        property int _controlCenterCurrentIndex: 0
        readonly property var _controlCenterTabs: [
            { name: "Dashboard",    icon: Icons.glyph("tab-dashboard"),   page: () => root._page(0) },
            { name: "Media",        icon: Icons.glyph("tab-media"),       page: () => root._page(1) },
            { name: "Performance",  icon: Icons.glyph("tab-performance"), page: () => root._page(2) },
            { name: "System",       icon: Icons.glyph("tab-system"),      page: () => root._page(3) }
        ]

        PolkitAgent {
            id: polkitAgent
            onIsActiveChanged: {
                if (isActive) {
                    if (!lockScreen.isLocked) root.requestAuth({ type: "polkit" })
                } else {
                    // flow disappeared (cancelled/timed out) — drop it if still queued,
                    // or clear the screen if it was the one showing
                    root.authQueue = root.authQueue.filter(e => e.type !== "polkit")
                    if (root.pillWidget === "auth") {
                        root.pillWidget = "default"
                        Qt.callLater(root._processAuthQueue)
                    }
                }
            }
        }

        AskpassFlow { id: askpassFlow }

        // Volume, brightness and workspace OSDs share one hide timer: only one is ever on screen
        readonly property var _osdKinds: ["volume", "brightness", "workspace"]

        Timer {
            id: osdTimer
            interval: root._menuHideTimer
            onTriggered: if (root._osdKinds.includes(root.pillWidget)) root.pillWidget = "default"
        }

        // Show an OSD unless something else owns the pill (or the lip is expanded under the pointer)
        function _showOsd(kind: string): void {
            if ((pillWidget === "default" && defaultMenu.expanded)
                || !["default", ..._osdKinds].includes(pillWidget)) return

            pillWidget = kind
            if (pillHoverHandler.hovered) osdTimer.stop()
            else osdTimer.restart()
        }

        Timer {
            id: askpassSettleTimer
            interval: 3000
            onTriggered: root._askpassPendingResult = false
        }

        Connections { target: VolumeService;     function onOsdRequested()       { root._showOsd("volume") } }
        Connections { target: BrightnessService; function onBrightnessChanged()  { root._showOsd("brightness") } }
        Connections { target: WorkspaceService;  function onSwitched()           { root._showOsd("workspace") } }

        Connections {
            target: askpassFlow
            function onSubmitted() {
                root._askpassPendingResult = true
                askpassSettleTimer.restart()
            }
        }

        // ── Possible Menus ────────────────────────────────────────────────────────
        Component {     // Volume OSD
            id: volumeOsdComponent
            SliderOsd {
                barHeight: panwin.lipHeight
                iconSource: Icons.svg(VolumeService.muted ? "audio-volume-muted" : "audio-volume-high")
                value: VolumeService.volume
                onValueSet: (v) => VolumeService.setVolume(v)
            }
        }
        Component {     // Brightness OSD
            id: brightnessOsdComponent
            SliderOsd {
                barHeight: panwin.lipHeight
                iconSource: Icons.svg("brightness")
                value: BrightnessService.value
                minValue: 0.02  // This matches window manager's keybind min limit
                onValueSet: (v) => BrightnessService.setValue(v)
            }
        }
        Component {     // Launcher
            id: launcherComponent
            Launcher {
                id: launcher

                entries:      root._entries
                launchModes:  root._launchModes

                Connections {
                    target: DesktopEntries
                    function onApplicationsChanged() { root._rebuildEntries() }
                }

                // ── Hooks ─────────────────────────────────────────────────────────────────
                onCloseRequested: root.pillWidget = "default"
                Component.onCompleted: {
                    root._rebuildEntries()
                    Qt.callLater(launcher.forceInputFocus)

                    wallpaperMode.rescan()
                    colorThemeMode.rescan()
                }
            }
        }
        Component {     // Workspace OSD
            id: workspaceOsdComponent
            WorkspaceOSD { barHeight: panwin.lipHeight }
        }
        Component {     // Session menu
            id: sessionComponent
            SessionMenu {
                id: sessionMenu
                cornerRadius: root.cornerRadius

                onResetRequested: root.reset()
                onLockRequested: root.lockSession()
            }
        }
        Component {     // Authentication (Polkit)
            id: authComponent
            Authenticator {
                id: authItem
                // qmllint disable unresolved-type
                flow: polkitAgent.flow
                // qmllint enable unresolved-type
                Connections {
                    target: authItem.flow
                    function onIsCompletedChanged() {
                        if (authItem.flow.isCompleted) {
                            root.pillWidget = "default"
                            Qt.callLater(root._processAuthQueue)
                        }
                    }
                    function onIsResponseRequiredChanged() {
                        if (authItem.flow.isResponseRequired && authItem.flow.failed) authItem.authFailed()
                    }
                }
                onAuthSubmitRequested: (passwd) => { if (authItem.flow) authItem.flow.submit(passwd) }
                onAuthCancelRequested: {
                    if (authItem.flow) authItem.flow.cancelAuthenticationRequest()
                    root.pillWidget = "default"
                    Qt.callLater(root._processAuthQueue)
                }
            }
        }
        Component {     // Authentication (ssh / sudo)
            id: authAskpassComponent
            Authenticator {
                id: authAskpassItem
                flow: askpassFlow
                showError: root.lastAskpassFailed
                Connections {
                    target: askpassFlow
                    function onIsCompletedChanged() {
                        if (askpassFlow.isCompleted) {
                            root.pillWidget = "default"
                            Qt.callLater(root._processAuthQueue)
                        }
                    }
                }
                onAuthSubmitRequested: (passwd) => askpassFlow.submit(passwd)
                onAuthCancelRequested: {
                    askpassFlow.cancelAuthenticationRequest()
                    root.pillWidget = "default"
                    Qt.callLater(root._processAuthQueue)
                }
            }
        }
        Component {     // Control center
            id: controlComponent
            ControlCenter {
                tabs: root._controlCenterTabs
                currentIndex: root._controlCenterCurrentIndex
                settled: !root._morphing

                onTabChanged: (newIndex) => { root._controlCenterCurrentIndex = newIndex }
                onCloseRequested: root.pillWidget = "default"
            }
        }
        Component {     // Lock (password pill, display only)
            id: lockComponent
            LockPill {
                id: lockPill
                password: lockScreen.passwordText
                busy: lockScreen.busy || lockScreen.unlocking
                message: lockScreen.errorVisible ? lockScreen.errorMessage : ""
                barHeight: panwin.pillHeight
                animDuration: root._animDuration
                easingType: root._easingType

                Connections {
                    target: lockScreen
                    function onAuthFailed() { lockPill.flashError() }
                }
            }
        }
        Component {
            id: keybindsComponent
            KeybindsMenu {
                onCloseRequested: root.pillWidget = "default"
            }
        }

        // What each pillWidget value shows ("default" shows nothing: the lip itself)
        readonly property var _widgetComponents: ({
            "volume": volumeOsdComponent,   "brightness": brightnessOsdComponent,
            "workspace": workspaceOsdComponent, "launcher": launcherComponent,
            "session": sessionComponent,    "keybinds": keybindsComponent,
            "control": controlComponent,    "lock": lockComponent,
            "auth": authComponent,          "auth-askpass": authAskpassComponent
        })

        onPillWidgetChanged: {
            if (lockScreen.isLocked && !lockScreen.unlocking && pillWidget !== "lock") {
                pillWidget = "lock"
                return
            }

            if (pillWidget === "default") {
                root.content = null
                root._settleHoverOnDefault()
            }
            else {
                root.content = root._widgetComponents[pillWidget] ?? root.content
            }
        }
        Component.onCompleted: root.content = null

        HoverHandler {
            id: pillHoverHandler
            onHoveredChanged: {
                defaultMenu.expanded = hovered
                if (root._osdKinds.includes(root.pillWidget)) {
                    if (hovered) osdTimer.stop()
                    else osdTimer.restart()
                }
            }
        }
    }

    LockScreen { id: lockScreen }

    Connections {
        target: lockScreen
        function onUnlockingChanged() {
            if (lockScreen.unlocking) root.pillWidget = "default"     // pill reshapes back to the lip
        }
        function onIsLockedChanged() {
            if (!lockScreen.isLocked) {
                if (root.pillWidget === "lock") root.pillWidget = "default"   // unlocked by another path
                root._processAuthQueue()
            }
        }
    }

    function toggleLauncher(): void { root.toggleLauncher() }
    function toggleSessionMenu(): void { root.toggleSessionMenu() }
    function toggleKeybinds(): void { root.toggleKeybinds() }
    function lockSession(): void { root.lockSession() }
    function reset(): void { root.reset() }
    function askPass(prompt: string, pipe: string): void { root.askPass(prompt, pipe) }
    function openControlTab(tabName: string): void { root.openControlTab(tabName) }
}

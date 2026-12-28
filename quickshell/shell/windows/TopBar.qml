/* quickshell/shell/windows/TopBar.qml */


pragma ComponentBehavior: Bound

import Quickshell
import Quickshell.Wayland
import QtQuick
import qs.core.compositor
import qs.core.config
import qs.core.services
import qs.core.theme
import qs.common
import qs.modules.auth
import qs.modules.control
import qs.modules.home
import qs.modules.keybinds
import qs.modules.lock
import qs.modules.launcher
import qs.modules.launcher.modes
import qs.modules.session
import qs.modules.osd

// qmllint disable uncreatable-type
PanelWindow {
// qmllint enable uncreatable-type
    id: panwin


    // The container is a pill only while it is the lock UI
    readonly property bool isPill: root.pillWidget === "lock"

    exclusiveZone: Style.lipHeight - Style.lipOverlap
    exclusionMode: ExclusionMode.Normal

    implicitWidth: screen.width
    implicitHeight: screen.height

    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: root.keyPeek || root.focusPulse ? WlrKeyboardFocus.Exclusive
        :   root.pillWidget === "default"
        ||  root.pillWidget === "volume"
        ||  root.pillWidget === "brightness"
        ||  root.pillWidget === "workspace"
        ||  root.pillWidget === "lock"
            ? WlrKeyboardFocus.None
            : WlrKeyboardFocus.Exclusive
    WlrLayershell.namespace: "elysian-top-bar"

    mask: Region {
        x: root.x - root._slant
        y: root.y
        width: root.width + root._slant * 2
        height: !root.tucked ? root.height : (Config.fullscreen.hoverReveal ? 2 : 0)
    }

    anchors { top: true; right: true; left: true }
    color: "transparent"

    focusable: true

    // ── Content ───────────────────────────────────────────────────────────────
    MorphingContainer {
        id: root
        isPill: panwin.isPill
        pillMorphDuration: lockScreen.pillMorphMs
        readonly property int _defaultClockPixelSize: 16

        // ── Fullscreen drawer ────────────────────────
        property bool fullscreenActive: false
        property bool peek: false
        property bool keyPeek: false     // shown by keybind: holds keyboard focus to free the pointer
        property bool focusPulse: false   // briefly takes focus so an application drops its pointer lock
        readonly property bool tucked: fullscreenActive && pillWidget === "default" && !peek

        reveal: tucked ? 0 : 1

        readonly property bool _windowFullscreen: {
            const w = ToplevelManager.activeToplevel
            return !!w && w.activated && w.fullscreen
                && w.screens.some(s => s.name === panwin.screen?.name)
        }
        on_WindowFullscreenChanged: fsSettle.restart()
        onFullscreenActiveChanged: {
            peek = false
            keyPeek = false
            if (fullscreenActive && Config.fullscreen.focusPulse) pulseStart.restart()
        }

        // Menus take focus from the window, so only re-check while at rest
        Timer {
            id: fsSettle
            interval: Config.fullscreen.settleDelayMs
            onTriggered: if (root.pillWidget === "default" && !root.keyPeek && !root.focusPulse)
                root.fullscreenActive = root._windowFullscreen
        }
        Timer {
            id: peekTimer
            interval: Config.fullscreen.revealDelayMs
            onTriggered: root.peek = true
        }
        Timer {
            id: tuckTimer
            interval: 600
            onTriggered: if (!root.keyPeek) root.peek = false
        }
        Timer {
            id: pulseStart
            interval: 500      // let the application settle first
            onTriggered: if (root.pillWidget === "default" && !root.keyPeek) {
                root.focusPulse = true
                pulseEnd.restart()
            }
        }
        Timer {
            id: pulseEnd
            interval: 50
            onTriggered: { root.focusPulse = false; fsSettle.restart() }
        }

        HomeView {
            id: homeView
            anchors.fill: parent
            clockPixelSize: root._defaultClockPixelSize
            mouseEnabled: root.pillWidget === "default"

            onDashboardTabRequested: root.openControlTab("Dashboard")
            onSystemTabRequested: root.openControlTab("System")
            onMediaTabRequested: root.openControlTab("Media")
        }

        defaultItem: homeView

        readonly property int _menuHideTimer: Config.osd.hideDelayMs

        property string pillWidget: "default"
        property var _entries: []

        anchors {
            top: parent.top
            topMargin: Style.pillGap * root.detach
            horizontalCenter: parent.horizontalCenter
        }
        color: Colors.map["BG"]
        cornerRadius: Style.barRadius
        opacity: lockScreen.isLocked && !Compositor.blursBehindLock ? 0 : 1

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
            if (!Compositor.panelAboveLock) homeView.collapseNow()
            pillWidget = "lock"
            lockScreen.lock()
        }
        function reset(): void {
            if (pillWidget === "auth" || lockScreen.isLocked) return
            pillWidget = "default"
        }
        function askPass(prompt: string, pipe: string): void {
            authCoordinator.askPass(prompt, pipe)
        }
        function openControlTab(tabName: string): void {
            controlPages.openTab(tabName)
            root.pillWidget = "control"
        }
        // Fullscreen: show the expanded home from the keyboard, for when an application holds the pointer
        function togglePeek(): void {
            if (!fullscreenActive || pillWidget !== "default") return
            tuckTimer.stop()
            peek = !peek
            keyPeek = peek
            homeView.expanded = peek
            if (!peek) fsSettle.restart()
        }

        // Is the pointer where the collapsed lip is (or is about to be)?
        function _overExpanded(): bool {
            const p = pillHoverHandler.point.scenePosition
            return Math.abs(p.x - panwin.width / 2) <= homeView.expandedWidth / 2
                && p.y >= 0 && p.y <= homeView.expandedHeight
        }

        function _settleHoverOnDefault(): void {
            if (!homeView.expanded) return
            if (!pillHoverHandler.hovered || !_overExpanded()) homeView.collapseNow()
        }

        function _syncHover(): void {
            if (!pillHoverHandler.hovered) {
                homeView.expanded = false
                return
            }
            // While shrinking back, only the collapsed area counts
            if (pillWidget === "default" && _morphing && !_overExpanded()) return

            // In fullscreen, show the collapsed lip first; expand once the pointer moves into it
            if (fullscreenActive && pillWidget === "default"
                    && (!peek || pillHoverHandler.point.scenePosition.y < 8)) return

            homeView.expanded = true
        }

        WallpaperMode  { id: wallpaperMode }
        ColorThemeMode { id: colorThemeMode }
        readonly property var _launchModes: [wallpaperMode, colorThemeMode]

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

        // Control center pages, tabs and screenshot (created lazily, kept afterwards)
        ControlPages {
            id: controlPages
            onSessionRequested: root.toggleSessionMenu()
            onCloseRequested: root.reset()
        }

        // Authentication requests (polkit, ssh/sudo askpass): queue, flows and the two pills
        AuthCoordinator {
            id: authCoordinator
            pillWidget: root.pillWidget
            locked: lockScreen.isLocked
            onShowRequested: (widget) => root.pillWidget = widget
            onReleaseRequested: root.pillWidget = "default"
        }

        // Volume, brightness and workspace OSDs share one hide timer: only one is ever on screen
        readonly property var _osdKinds: ["volume", "brightness", "workspace"]

        Timer {
            id: osdTimer
            interval: root._menuHideTimer
            onTriggered: if (root._osdKinds.includes(root.pillWidget)) root.pillWidget = "default"
        }

        // Show an OSD unless something else owns the pill (or the lip is expanded under the pointer)
        function _showOsd(kind: string): void {
            if ((pillWidget === "default" && homeView.expanded)
                || !["default", ..._osdKinds].includes(pillWidget)) return

            pillWidget = kind
            if (pillHoverHandler.hovered) osdTimer.stop()
            else osdTimer.restart()
        }

        Connections { target: VolumeService;     function onOsdRequested()       { root._showOsd("volume") } }
        Connections { target: BrightnessService; function onBrightnessChanged()  { root._showOsd("brightness") } }
        Connections { target: WorkspaceService;  function onSwitched()           { root._showOsd("workspace") } }

        // ── Possible Menus ────────────────────────────────────────────────────────
        Component {     // Volume OSD
            id: volumeOsdComponent
            SliderOsd {
                iconSource: Icons.svg(VolumeService.muted ? "audio-volume-muted" : "audio-volume-high")
                value: VolumeService.volume
                onValueSet: (v) => VolumeService.setVolume(v)
            }
        }
        Component {     // Brightness OSD
            id: brightnessOsdComponent
            SliderOsd {
                iconSource: Icons.svg("brightness")
                value: BrightnessService.value
                minValue: Config.brightness.minimum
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
            WorkspaceOSD {}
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
        Component {     // Control center
            id: controlComponent
            ControlCenter {
                tabs: controlPages.tabs
                currentIndex: controlPages.currentIndex
                settled: !root._morphing

                onTabChanged: (newIndex) => { controlPages.currentIndex = newIndex }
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
            "auth": authCoordinator.polkitPill, "auth-askpass": authCoordinator.askpassPill
        })

        onPillWidgetChanged: {
            if (lockScreen.isLocked && !lockScreen.unlocking && pillWidget !== "lock") {
                pillWidget = "lock"
                return
            }

            if (pillWidget !== "default") keyPeek = false

            if (pillWidget === "default") {
                fsSettle.restart()
                if (peek && !pillHoverHandler.hovered) tuckTimer.restart()   // nothing else would tuck it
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
            margin: root._slant
            onPointChanged: root._syncHover()
            onHoveredChanged: {
                root._syncHover()
                if (root._osdKinds.includes(root.pillWidget)) {
                    if (hovered) osdTimer.stop()
                    else osdTimer.restart()
                }
                if (hovered) {
                    tuckTimer.stop()
                    if (root.tucked) peekTimer.restart()
                } else {
                    peekTimer.stop()
                    if (root.peek) tuckTimer.restart()
                }
            }
        }
    }

    LockScreen { id: lockScreen; lipWidth: homeView.implicitWidth }

    Connections {
        target: lockScreen
        function onUnlockingChanged() {
            if (lockScreen.unlocking) root.pillWidget = "default"     // pill reshapes back to the lip
        }
        function onIsLockedChanged() {
            if (!lockScreen.isLocked) {
                if (root.pillWidget === "lock") root.pillWidget = "default"   // unlocked by another path
                authCoordinator.process()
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
    function togglePeek(): void { root.togglePeek() }
}

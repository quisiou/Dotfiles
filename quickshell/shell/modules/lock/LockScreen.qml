/* quickshell/shell/modules/lock/LockScreen.qml */


pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import qs.core.compositor
import qs.core.services
import qs.core.theme
import qs.common

Item {
    id: root
    property string passwordText: ""
    property string errorMessage: ""
    property bool errorVisible: false
    property real secondsTillBlackOut: 30
    property bool isLocked: false
    property bool unlocking: false                  // correct password, waiting for the pill to reshape
    readonly property bool busy: LockService.busy

    property real tintAlpha: 0.35
    property int  blurFadeMs: 400                   // keep equal to Hyprland's layer fade
    property int  pillMorphMs: 300
    property bool _blurOn: false

    property real lipWidth: 80
    property real lipHeight: 32

    property var _wakeAnchor: null
    readonly property string _shotDir: Quickshell.env("XDG_RUNTIME_DIR")

    signal authFailed()

    function lock() {
        errorVisible = false
        errorMessage = ""
        passwordText = ""
        unlocking = false
        _blurOn = true
        if (Compositor.blursBehindLock)
            sessionLock.locked = true
        else
            snapshotDelay.restart()
        sessionLock.blackedOut = false
        isLocked = true
        idleTimer.restart()
    }
    function unlock() {
        idleTimer.stop()
        unlockTimer.stop()
        _blurOn = false
        sessionLock.locked = false
        isLocked = false
        unlocking = false
        passwordText = ""
        Quickshell.execDetached(["sh", "-c", 'rm -f "$1"/lock-*.ppm', "sh", _shotDir])
    }

    Process {
        id: snapshot
        command: ["sh", "-c",
            'umask 077; d=$1; shift; for o; do timeout 1 grim -t ppm -o "$o" "$d/lock-$o.ppm"; done',
            "sh", root._shotDir, ...Quickshell.screens.map(s => s.name)]
        onExited: sessionLock.locked = true     // lock even if the capture failed
    }

    Connections {
        target: LockService

        function onSucceeded() {
            root.unlocking = true          // panel reshapes the pill back to a lip
            root._blurOn = false           // blur fades out meanwhile
            unlockTimer.restart()
        }

        function onFailed() {
            root.passwordText = ""
            root.authFailed()
        }
    }

    Timer { id: unlockTimer; interval: Math.max(root.pillMorphMs, root.blurFadeMs) + 20; onTriggered: root.unlock() }

    Timer { id: snapshotDelay; interval: 50; onTriggered: snapshot.running = true }

    function tryUnlock() {
        if (busy || unlocking || passwordText.length === 0) return
        errorVisible = false
        if (!LockService.authenticate(passwordText)) {
            errorMessage = "Couldn't start authentication"
            errorVisible = true
        }
    }

    Timer {
        id: idleTimer
        interval: root.secondsTillBlackOut * 1000
        onTriggered: {
            if (!sessionLock.locked) return
            root._wakeAnchor = null
            sessionLock.blackedOut = true
            Compositor.setScreenPower(false)
        }
    }

    function resetIdle(reason) {
        if (!sessionLock.locked) return
        if (sessionLock.blackedOut) {
            console.log("wake:", reason)
            sessionLock.blackedOut = false
            Compositor.setScreenPower(true)
        }
        idleTimer.restart()
    }

    // Empty fullscreen layer. Hyprland blurs whatever is behind it (layer rule).
    Variants {
        model: Quickshell.screens

        PanelWindow {
            required property var modelData
            screen: modelData
            visible: root._blurOn && Compositor.blursBehindLock

            anchors { top: true; bottom: true; left: true; right: true }
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "elysian-lock-blur"
            color: Qt.rgba(0, 0, 0, root.tintAlpha)
            mask: Region {}
        }
    }

    WlSessionLock {
        id: sessionLock
        property bool blackedOut: false
        onLockedChanged: if (!locked) root.isLocked = false

        // Transparent shell: satisfies the protocol and carries the clock. The pill lives in the panel.
        WlSessionLockSurface {
            id: surface
            color: "transparent"

            Item {
                id: sessionItem
                anchors.fill: parent
                focus: true

                property bool shown: false
                Timer { running: true; interval: 30; onTriggered: sessionItem.shown = true }

                Item {
                    id: backdrop
                    anchors.fill: parent
                    visible: !Compositor.blursBehindLock

                    property real amount: sessionItem.shown && !root.unlocking ? 1 : 0
                    Behavior on amount { NumberAnimation { duration: root.blurFadeMs; easing.type: Easing.InOutQuad } }

                    Image {
                        anchors.fill: parent
                        cache: false
                        source: backdrop.visible && surface.screen
                            ? "file://" + root._shotDir + "/lock-" + surface.screen.name + ".ppm" : ""
                        layer.enabled: backdrop.amount > 0
                        layer.effect: MultiEffect {
                            autoPaddingEnabled: false
                            blurEnabled: true
                            blurMax: 48
                            blur: backdrop.amount
                        }
                    }
                    Rectangle { anchors.fill: parent; color: "black"; opacity: root.tintAlpha * backdrop.amount }
                }

                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    propagateComposedEvents: true
                    onPositionChanged: (mouse) => {
                        if (sessionLock.blackedOut) {
                            if (!root._wakeAnchor) { root._wakeAnchor = Qt.point(mouse.x, mouse.y); return }
                            if (Math.hypot(mouse.x - root._wakeAnchor.x, mouse.y - root._wakeAnchor.y) < 10) return
                        }
                        root.resetIdle("mouse-move")
                    }
                    onPressed: (mouse) => {
                        root.resetIdle("mouse-press")
                        passwordInput.forceActiveFocus()
                        mouse.accepted = false
                    }
                }

                // Hidden input: the lock surface is what Hyprland gives keyboard focus to.
                // The pill in the panel just displays what is typed here.
                TextInput {
                    id: passwordInput
                    width: 1; height: 1; opacity: 0
                    focus: true
                    echoMode: TextInput.Password
                    readOnly: root.busy || root.unlocking
                    text: root.passwordText
                    onTextChanged: {
                        root.passwordText = text
                        if (text.length > 0) root.errorVisible = false
                        root.resetIdle("typing")
                    }
                    onAccepted: root.tryUnlock()
                    Keys.onEscapePressed: root.passwordText = ""
                    Component.onCompleted: forceActiveFocus()
                }

                ClockText {
                    anchors.centerIn: parent
                    pixelSize: 64
                    opacity: sessionItem.shown && !root.unlocking && !sessionLock.blackedOut ? 1 : 0
                    Behavior on opacity { NumberAnimation { duration: root.blurFadeMs; easing.type: Easing.InOutQuad } }
                }

                MorphingContainer {
                    id: lockShape
                    visible: !Compositor.panelAboveLock

                    readonly property bool raised: sessionItem.shown && !root.unlocking

                    isPill: raised                      // drives the flares, corners and detach
                    content: raised ? lockPillComponent : null
                    defaultItem: emptyLip
                    pillMorphDuration: root.pillMorphMs
                    cornerRadius: 20
                    color: Colors.map["BG"]

                    anchors { top: parent.top; topMargin: 6 * detach; horizontalCenter: parent.horizontalCenter }

                    Item {
                        id: emptyLip
                        implicitWidth: root.lipWidth
                        implicitHeight: root.lipHeight
                    }

                    Component {
                        id: lockPillComponent
                        LockPill {
                            id: pill
                            password: root.passwordText
                            busy: root.busy || root.unlocking
                            message: root.errorVisible ? root.errorMessage : ""

                            Connections {
                                target: root
                                function onAuthFailed() { pill.flashError() }
                            }
                        }
                    }
                }
            }
        }
    }
}

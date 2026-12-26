/* quickshell/shell/widgets/components/auth/AuthCoordinator.qml */


pragma ComponentBehavior: Bound

import qs.singletons.services
import QtQuick

Item {
    id: root

    // ── Inputs ────────────────────────────────────────────────────────────────
    property string pillWidget: "default"       // what the pill shows now
    property bool locked: false                 // screen locked: polkit rejected, askpass waits

    // ── Outputs ───────────────────────────────────────────────────────────────
    signal showRequested(string widget)         // "auth" (polkit) or "auth-askpass"
    signal releaseRequested()                   // back to the lip

    // ── Public API ────────────────────────────────────────────────────────────
    // entry: { type: "polkit" } or { type: "askpass", prompt, pipe }
    function request(entry) {
        _queue.push(entry)
        process()
    }

    function askPass(prompt: string, pipe: string): void {
        request({ type: "askpass", prompt: prompt, pipe: pipe })
    }

    // Show the next queued request if the pill is free (also called when the screen unlocks)
    function process() {
        if (_busy || _queue.length === 0 || locked) return
        var next = _queue.shift()
        if (next.type === "polkit") {
            showRequested("auth")
        } else if (next.type === "askpass") {
            settleTimer.stop()
            _lastAskpassFailed = _askpassPendingResult
            _askpassPendingResult = false
            askpassFlow.start(next.prompt, next.pipe)
            showRequested("auth-askpass")
        }
    }

    readonly property Component polkitPill: Component {
        Authenticator {
            id: authItem
            flow: AuthService.flow

            Connections {
                target: authItem.flow
                function onIsCompletedChanged() {
                    if (authItem.flow.isCompleted) root._release()
                }
                function onIsResponseRequiredChanged() {
                    if (authItem.flow.isResponseRequired && authItem.flow.failed) authItem.authFailed()
                }
            }
            onAuthSubmitRequested: (passwd) => AuthService.submit(passwd)
            onAuthCancelRequested: {
                AuthService.cancel()
                root._release()
            }
        }
    }

    readonly property Component askpassPill: Component {
        Authenticator {
            id: authAskpassItem
            flow: askpassFlow
            showError: root._lastAskpassFailed
            Connections {
                target: askpassFlow
                function onIsCompletedChanged() {
                    if (askpassFlow.isCompleted) root._release()
                }
            }
            onAuthSubmitRequested: (passwd) => askpassFlow.submit(passwd)
            onAuthCancelRequested: {
                askpassFlow.cancelAuthenticationRequest()
                root._release()
            }
        }
    }

    // ── Internals ─────────────────────────────────────────────────────────────
    property var _queue: []
    readonly property bool _busy: pillWidget === "auth" || pillWidget === "auth-askpass"

    // The previous askpass attempt was rejected (the new prompt came right after a submit)
    property bool _lastAskpassFailed: false
    property bool _askpassPendingResult: false

    // Free the pill, then show whatever is waiting
    function _release() {
        releaseRequested()
        Qt.callLater(process)
    }

    Connections {
        target: AuthService

        function onActiveChanged() {
            if (AuthService.active) {
                if (root.locked) Qt.callLater(AuthService.cancel)
                else root.request({ type: "polkit" })
            } else {
                // flow disappeared (cancelled/timed out): drop it if still queued,
                // or clear the screen if it was the one showing
                root._queue = root._queue.filter(e => e.type !== "polkit")
                if (root.pillWidget === "auth") root._release()
            }
        }
    }

    AskpassFlow { id: askpassFlow }

    Timer {
        id: settleTimer
        interval: 3000
        onTriggered: root._askpassPendingResult = false
    }

    Connections {
        target: askpassFlow
        function onSubmitted() {
            root._askpassPendingResult = true
            settleTimer.restart()
        }
    }
}

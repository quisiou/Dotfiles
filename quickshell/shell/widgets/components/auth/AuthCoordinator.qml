/* quickshell/shell/widgets/components/auth/AuthCoordinator.qml */

// Everything about authentication requests shown on the pill: the polkit agent, the askpass flow
// (ssh / sudo), the queue that serialises them, and the pills themselves (polkitPill, askpassPill).
// The owner tells it what the pill currently shows and whether the screen is locked, and obeys
// showRequested / releaseRequested. Nothing is shown while the screen is locked; the queue is
// resumed with process() when it unlocks.

pragma ComponentBehavior: Bound

import Quickshell.Services.Polkit
import QtQuick

Item {
    id: root

    // ── Inputs ────────────────────────────────────────────────────────────────
    property string pillWidget: "default"       // what the pill shows now
    property bool locked: false                 // screen locked: auth requests wait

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
            // qmllint disable unresolved-type
            flow: polkitAgent.flow
            // qmllint enable unresolved-type
            Connections {
                target: authItem.flow
                function onIsCompletedChanged() {
                    if (authItem.flow.isCompleted) root._release()
                }
                function onIsResponseRequiredChanged() {
                    if (authItem.flow.isResponseRequired && authItem.flow.failed) authItem.authFailed()
                }
            }
            onAuthSubmitRequested: (passwd) => { if (authItem.flow) authItem.flow.submit(passwd) }
            onAuthCancelRequested: {
                if (authItem.flow) authItem.flow.cancelAuthenticationRequest()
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

    PolkitAgent {
        id: polkitAgent
        onIsActiveChanged: {
            if (isActive) {
                if (!root.locked) root.request({ type: "polkit" })
            } else {
                // flow disappeared (cancelled/timed out) — drop it if still queued,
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

/* quickshell/shell/modules/launcher/Launcher.qml */


pragma ComponentBehavior: Bound

import QtQml
import QtQuick
import QtQuick.Layouts
import qs.common
import qs.core.theme

Rectangle {
    id: root

    // ── Public API — inputs ──────────────────────────────────────────
    property var    entries:      []
    property var    launchModes:  []
    property string actionPrefix: "/"

    // ── Public API — outputs (read-only, exposed for convenience) ─────
    readonly property var filteredEntries: _filteredEntries
    readonly property int currentIndex:    _currentIndex
    readonly property var activeMode: {
        const text   = searchField.text
        const prefix = root.actionPrefix
        if (!text.startsWith(prefix)) return null
        const rest = text.slice(prefix.length)
        return root.launchModes.find(
            m => rest === m.prefix + " " || rest.startsWith(m.prefix + " ")) ?? null
    }
    readonly property bool wrapNavigation: root.activeMode?.displayMode === "carousel"

    // ── Signals ───────────────────────────────────────────────────────
    signal closeRequested()
    signal activated(var entry)

    // ── Internal state ───────────────────────────────────────────────
    property var _filteredEntries: []
    property int _currentIndex:    0

    property int padding: 20

    implicitWidth:  launcher.implicitWidth  + padding * 2
    implicitHeight: launcher.implicitHeight + padding * 2

    color: "transparent"

    // ── Public functions ───────────────────────────────────────────────
    function forceInputFocus() {
        searchField.focusInput()
        root._currentIndex = 0
    }
    function clearInput() { searchField.text = "" }
    function refresh()    { filterDebounce.restart() }

    // ── Filtering ─────────────────────────────────────────────────────
    Timer {
        id: filterDebounce
        interval: 50
        repeat: false
        onTriggered: root._filteredEntries = root._computeFilteredEntries()
    }

    Instantiator {
        model: root.launchModes
        delegate: Connections {
            required property var modelData
            target: modelData
            function onEntriesChanged() { root.refresh() }
        }
    }

    function _normalizeEntry(e) {
        return e.id !== undefined ? e : Object.assign({}, e, { id: e.name })
    }

    function _computeFilteredEntries() {
        const text   = searchField.text
        const prefix = root.actionPrefix
        let result = []

        if (text.startsWith(prefix)) {
            const rest = text.slice(prefix.length).toLowerCase()
            const matchedMode = root.launchModes.find(
                m => rest === "" || m.prefix.startsWith(rest) || rest.startsWith(m.prefix + " "))

            const modePrefix = matchedMode ? prefix + matchedMode.prefix + " " : ""

            if (matchedMode && text.startsWith(modePrefix)) {
                const q = text.slice(modePrefix.length).toLowerCase()
                const modeEntries = typeof matchedMode.entries === "function"
                    ? matchedMode.entries() : matchedMode.entries
                result = q
                    ? modeEntries.filter(e =>
                        e.name.toLowerCase().includes(q) ||
                        (e.comment ?? "").toLowerCase().includes(q))
                    : modeEntries
            } else {
                result = root.launchModes
                    .filter(m => rest === "" || m.prefix.startsWith(rest) || m.label.toLowerCase().startsWith(rest))
                    .map(m => ({
                        id:           "mode:" + m.prefix,
                        name:         m.label,
                        icon:         m.icon,
                        comment:      "Type " + prefix + m.prefix + " to browse",
                        isModeEntry:  true,
                        fallbackText: root.actionPrefix,
                        modePrefix:   prefix + m.prefix + " ",
                        stayOpen:     true,
                        action:       () => { searchField.text = prefix + m.prefix + " " }
                    }))
            }
        } else {
            const q = text.toLowerCase()
            result = q
                ? root.entries.filter(e =>
                    e.name.toLowerCase().includes(q) ||
                    (e.comment ?? "").toLowerCase().includes(q))
                : root.entries
        }

        return result.map(root._normalizeEntry)
    }

    // ── Navigation ────────────────────────────────────────────────────
    function _navigatePrev() {
        const count = root._filteredEntries.length
        if (count === 0) return
        const next = root.wrapNavigation
            ? (root._currentIndex - 1 + count) % count
            : Math.max(0, root._currentIndex - 1)
        root._currentIndex = next
        entryView.positionAt(next)
    }
    function _navigateNext() {
        const count = root._filteredEntries.length
        if (count === 0) return
        const next = root.wrapNavigation
            ? (root._currentIndex + 1) % count
            : Math.min(count - 1, root._currentIndex + 1)
        root._currentIndex = next
        entryView.positionAt(next)
    }
    function _activateCurrent() {
        const entry = root._filteredEntries[root._currentIndex]
        if (!entry) return
        root.activated(entry)
        if (!(entry.stayOpen ?? false)) root.closeRequested()
    }

    onEntriesChanged: refresh()
    onActivated:      (entry) => entry.action()
    Component.onCompleted: _filteredEntries = _computeFilteredEntries()

    // Shared key handling — both inputs forward here so Return/Up/Down/Escape
    // behave identically regardless of which one currently has focus.
    Item {
        id: keyHandler
        Keys.onReturnPressed: root._activateCurrent()
        Keys.onEscapePressed: root.closeRequested()
        Keys.onUpPressed:     root._navigatePrev()
        Keys.onDownPressed:   root._navigateNext()
        Keys.onLeftPressed:   root._navigatePrev()
        Keys.onRightPressed:  root._navigateNext()
    }

    Rectangle {
        id: launcher

        implicitWidth:  contentColumn.implicitWidth
        implicitHeight: contentColumn.implicitHeight

        color: "transparent"
        clip: true

        anchors.centerIn: parent

        // ── Layout ────────────────────────────────────────────────────────
        ColumnLayout {
            id: contentColumn
            spacing: 20

            // ── Search input row ─────────────────────────────────────────
            Item {
                Layout.fillWidth: true
                Layout.preferredHeight: searchField.implicitHeight

                InputField {
                    id: searchField
                    anchors.fill: parent
                    visible: root.activeMode === null
                    hint: "Search apps  ·  type " + root.actionPrefix + " for commands"
                    textColor: text.startsWith(root.actionPrefix) ? Colors.map["ACCENT_DIM"] : Colors.map["FG"]
                    forwardTo: [keyHandler]

                    onVisibleChanged: if (visible) focusInput()
                    onTextChanged: {
                        root._currentIndex = 0
                        filterDebounce.restart()
                    }
                    onKeyPressed: event => {
                        if (event.key === Qt.Key_Tab) {
                            const entry = root._filteredEntries[root._currentIndex]
                            if (entry?.isModeEntry) text = entry.modePrefix
                        } else if (event.key === Qt.Key_Backspace && text === root.actionPrefix) {
                            text = ""
                        } else return
                        event.accepted = true
                    }
                }

                InputField {
                    id: modeField
                    anchors.fill: parent
                    visible: root.activeMode !== null
                    chip: root.activeMode?.label ?? ""
                    hint: root.activeMode?.placeholder ?? ("Search " + chip + "...")
                    forwardTo: [keyHandler]

                    property string modePrefixText: root.activeMode
                        ? (root.actionPrefix + root.activeMode.prefix + " ")
                        : ""

                    onVisibleChanged: if (visible) focusInput()
                    onModePrefixTextChanged: {
                        if (root.activeMode === null) return
                        const full = searchField.text
                        text = full.startsWith(modePrefixText) ? full.slice(modePrefixText.length) : ""
                    }
                    onTextChanged: if (root.activeMode !== null) searchField.text = modePrefixText + text
                    onKeyPressed: event => {
                        if (event.key !== Qt.Key_Backspace || text !== "") return
                        searchField.text = root.actionPrefix
                        event.accepted = true
                    }
                }
            }

            // ── Results ──────────────────────────────────────────────────
            EntryView {
                id: entryView
                Layout.alignment: Qt.AlignHCenter
                model:        root._filteredEntries
                currentIndex: root._currentIndex
                displayMode:  root.activeMode?.displayMode ?? "items"
                onActivated:      (entry) => root.activated(entry)
                onCloseRequested: root.closeRequested()
            }
        }
    }
}

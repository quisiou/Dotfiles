/* quickshell/shell/widgets/components/keybinds/KeybindsMenu.qml */


pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import qs.singletons.services
import qs.singletons.theme
import qs.widgets.base

// Cheat sheet of the Hyprland binds: search on top, categories on the left, binds on the right
Item {
    id: root
    signal closeRequested()

    implicitWidth: 808
    implicitHeight: 440

    readonly property var c: Colors.map
    property string category: ""         // picked while browsing
    property string searchCategory: ""   // picked while searching, "" = all
    readonly property string query: search.text.trim().toLowerCase()
    readonly property bool searching: query !== ""
    readonly property var names: Object.keys(KeybindsService.keybinds)
    readonly property string activeCategory: searching ? searchCategory
        : names.includes(category) ? category : (names[0] ?? "")

    // category -> binds that match the search
    readonly property var matches: {
        const q = query.replace(/\s*\+\s*/g, " ")    // "super+q" works too
        const out = {}
        for (const n of names)
            out[n] = KeybindsService.keybinds[n].filter(b => !q
                || b.description.toLowerCase().includes(q)
                || b.key.join(" ").toLowerCase().includes(q))
        return out
    }

    // left rail: one entry per category (plus "All results" while searching)
    readonly property var railModel: {
        const items = Object.keys(matches).map(n => ({ id: n, label: n, count: matches[n].length }))
        if (!searching) return items
        const total = items.reduce((sum, i) => sum + i.count, 0)
        return [{ id: "", label: "All results", count: total }].concat(items)
    }

    // right list: a header followed by its binds, for each category shown
    readonly property var rows: {
        const shown = activeCategory ? [activeCategory] : names
        let out = []
        for (const n of shown) {
            const list = matches[n] ?? []
            if (list.length)
                out = out.concat([{ header: n, count: list.length }], list)
        }
        return out
    }

    function select(id) {
        if (searching) searchCategory = id
        else category = id
    }
    function step(delta) {
        const ids = railModel.filter(i => !searching || i.count > 0).map(i => i.id)
        if (!ids.length) return
        const next = ids.indexOf(activeCategory) + delta
        const id = ids[Math.max(0, Math.min(ids.length - 1, next))]
        select(id)
        rail.positionViewAtIndex(railModel.findIndex(i => i.id === id), ListView.Contain)
    }
    function scroll(delta) {
        const end = list.originY + list.contentHeight - list.height
        list.contentY = Math.max(list.originY, Math.min(end, list.contentY + delta))
    }

    Component.onCompleted: Qt.callLater(search.focusInput)

    KeybindSearch {
        id: search
        anchors { top: parent.top; left: parent.left; right: parent.right; margins: 20 }

        onTextChanged: root.searchCategory = ""
        onStepRequested: delta => root.step(delta)
        onPageRequested: dir => root.scroll(dir * list.height * 0.8)
        onCloseRequested: root.closeRequested()
    }

    ListView {
        id: rail
        anchors { top: search.bottom; left: parent.left; bottom: parent.bottom; margins: 20; topMargin: 12 }
        width: 198      // 176 for the tabs once the bar's gutter is taken
        spacing: 6
        clip: true
        model: root.railModel
        ScrollBar.vertical: ListBar { id: railBar }

        delegate: CategoryTab {
            id: tab
            required property var modelData

            width: ListView.view.width - (railBar.shown ? railBar.gutter : 0)
            label: modelData.label
            count: modelData.count
            selected: modelData.id === root.activeCategory
            onClicked: root.select(modelData.id)
        }
    }

    Rectangle {
        anchors { top: rail.top; bottom: rail.bottom; left: rail.right; leftMargin: 12; right: search.right }
        radius: 16
        color: root.c["BG_FOCUSED"]

        Glass { anchors.fill: parent; radius: 16 }

        ListView {
            id: list
            anchors { fill: parent; margins: 8; rightMargin: 0 }
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            model: root.rows
            ScrollBar.vertical: ListBar { id: listBar }

            delegate: KeybindRow {
                width: ListView.view.width - (listBar.shown ? listBar.gutter : 0)
            }
        }

        Text {
            anchors.centerIn: parent
            visible: root.rows.length === 0
            text: root.searching ? "No keybinds match “" + search.text.trim() + "”" : "No keybinds found"
            font.pixelSize: 15
            color: root.c["FG_MUTED"]
        }
    }
}

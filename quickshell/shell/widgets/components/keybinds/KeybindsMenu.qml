/* quickshell/shell/widgets/components/keybinds/KeybindsMenu.qml */


pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import qs.singletons.services
import qs.singletons.theme
import qs.widgets.base
import qs.widgets.components.control.pages.system.controls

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

    readonly property var matches: {
        const q = query.replace(/\s*\+\s*/g, " ")    // "super+q" works too
        const out = {}
        for (const n of names)
            out[n] = KeybindsService.keybinds[n].filter(b => !q
                || b.description.toLowerCase().includes(q)
                || b.key.join(" ").toLowerCase().includes(q))
        return out
    }

    readonly property var railModel: {
        const items = Object.keys(matches).map(n => ({ id: n, label: n, count: matches[n].length }))
        if (!searching) return items
        const total = items.reduce((sum, i) => sum + i.count, 0)
        return [{ id: "", label: "All results", count: total }].concat(items)
    }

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

    Component.onCompleted: Qt.callLater(search.forceActiveFocus)

    // ── Search ───────────────────────────────────────────────
    Rectangle {
        id: searchBar
        anchors { top: parent.top; left: parent.left; right: parent.right; margins: 20 }
        height: 44
        radius: height / 2
        color: root.c["BG_DARKEST"]
        border.width: 1
        border.color: Qt.alpha(root.c["FG"], 0.09)

        TextInput {
            id: search
            anchors { fill: parent; leftMargin: 20; rightMargin: 20 }
            verticalAlignment: TextInput.AlignVCenter
            clip: true
            color: root.c["FG"]
            font.pixelSize: 15

            onTextChanged: root.searchCategory = ""
            Keys.onUpPressed: root.step(-1)
            Keys.onDownPressed: root.step(1)
            Keys.onEscapePressed: {
                if (text !== "") text = ""
                else root.closeRequested()
            }
            Keys.onPressed: event => {
                if (event.key === Qt.Key_PageDown) root.scroll(list.height * 0.8)
                else if (event.key === Qt.Key_PageUp) root.scroll(-list.height * 0.8)
                else return
                event.accepted = true
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter
                visible: search.text === ""
                text: "Search by action or key"
                color: root.c["FG_MUTED"]
                font.pixelSize: 15
            }
        }
    }

    // ── Category rail ────────────────────────────────────────
    ListView {
        id: rail
        anchors { top: searchBar.bottom; left: parent.left; bottom: parent.bottom; margins: 20; topMargin: 12 }
        width: 190
        spacing: 6
        clip: true
        model: root.railModel
        ScrollBar.vertical: ListBar { id: railBar }

        delegate: Rectangle {
            id: tab
            required property var modelData
            readonly property bool selected: modelData.id === root.activeCategory

            width: ListView.view.width - (railBar.shown ? 14 : 0)
            height: 40
            radius: height / 2
            opacity: modelData.count === 0 ? 0.4 : 1
            color: selected ? root.c["ACCENT_LOW"]
                 : hover.hovered ? root.c["BG_ACTIVE"] : root.c["BG_FOCUSED"]
            Behavior on color { ColorAnimation { duration: 120 } }

            Text {
                anchors { left: parent.left; leftMargin: 16; right: count.left; rightMargin: 8; verticalCenter: parent.verticalCenter }
                text: tab.modelData.label
                elide: Text.ElideRight
                font.pixelSize: 14
                font.weight: Font.Medium
                color: tab.selected ? root.c["BG_DARK"] : root.c["FG"]
            }
            Text {
                id: count
                anchors { right: parent.right; rightMargin: 16; verticalCenter: parent.verticalCenter }
                text: tab.modelData.count
                font.pixelSize: 12
                color: tab.selected ? root.c["BG_DARK"] : root.c["FG_MUTED"]
            }
            HoverHandler { id: hover; cursorShape: Qt.PointingHandCursor }
            TapHandler { onTapped: root.select(tab.modelData.id) }
        }
    }

    // ── Bind list ────────────────────────────────────────────
    Rectangle {
        anchors { top: rail.top; bottom: rail.bottom; left: rail.right; leftMargin: 12; right: searchBar.right }
        radius: 16
        color: root.c["BG_FOCUSED"]

        Glass { anchors.fill: parent; radius: 16 }

        ListView {
            id: list
            anchors { fill: parent; margins: 8 }
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            model: root.rows
            ScrollBar.vertical: ListBar {}

            delegate: Item {
                id: row
                required property var modelData
                readonly property bool isHeader: modelData.header !== undefined

                width: ListView.view.width - 14      // room for the scroll bar
                height: isHeader ? 40 : 38

                Rectangle {
                    anchors.fill: parent
                    radius: height / 2
                    visible: !row.isHeader && rowHover.hovered
                    color: root.c["BG_ACTIVE"]
                }
                HoverHandler { id: rowHover }

                Row {
                    visible: row.isHeader
                    anchors { left: parent.left; leftMargin: 12; verticalCenter: parent.verticalCenter }
                    spacing: 12
                    Text {
                        text: row.modelData.header ?? ""
                        font.pixelSize: 16
                        font.weight: Font.Bold
                        color: root.c["FG"]
                    }
                    Text {
                        anchors.baseline: parent.children[0].baseline
                        text: row.modelData.count ?? ""
                        font.pixelSize: 13
                        color: root.c["FG_MUTED"]
                    }
                }

                Text {
                    visible: !row.isHeader
                    anchors { left: parent.left; leftMargin: 12; right: keys.left; rightMargin: 12; verticalCenter: parent.verticalCenter }
                    text: row.modelData.description ?? ""
                    elide: Text.ElideRight
                    font.pixelSize: 14
                    color: root.c["FG"]
                }
                Row {
                    id: keys
                    anchors { right: parent.right; rightMargin: 8; verticalCenter: parent.verticalCenter }
                    spacing: 4
                    Repeater {
                        model: row.modelData.key ?? []
                        KeyCap {
                            required property string modelData
                            label: modelData
                        }
                    }
                }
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

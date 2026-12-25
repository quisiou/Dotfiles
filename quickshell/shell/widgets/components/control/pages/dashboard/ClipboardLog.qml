/* quickshell/shell/widgets/components/control/pages/dashboard/ClipboardLog.qml */


pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell.Widgets
import qs.singletons.theme
import qs.singletons.services
import qs.widgets.components.control.pages.dashboard.log

LogPanel {
    id: root

    title: "Clipboard"
    count: entries.length
    emptyIcon: "clipboard-empty"

    property var entries: []   // newest first: { id, kind, text, meta, thumb }

    ListModel { id: listModel }

    function _sig(e) { return (e.kind ?? "text") + "\u0000" + (e.text ?? "") + "\u0000" + (e.meta ?? "") }

    function _sync() {
        const incoming = root.entries
        const keys = new Set(incoming.map(e => e.id))

        const existing = new Set()
        for (let i = 0; i < listModel.count; i++)
            existing.add(listModel.get(i).entryId)
        // entries that aren't in the model yet
        const fresh = incoming.filter(e => !existing.has(e.id))

        // Rows whose id is gone. If a new entry has the same content, the service
        // re-created it (id changed on copy), so reuse the row instead of removing it.
        for (let i = listModel.count - 1; i >= 0; i--) {
            const row = listModel.get(i)
            if (keys.has(row.entryId))
                continue
            const f = fresh.findIndex(e => root._sig(e) === root._sig({
                kind: row.kind, text: row.text, meta: row.meta }))
            if (f >= 0) {
                listModel.setProperty(i, "entryId", fresh[f].id)
                listModel.setProperty(i, "thumb", fresh[f].thumb ?? "")
                fresh.splice(f, 1)
            } else {
                listModel.remove(i)
            }
        }

        // Put every row in the incoming order: move existing rows, insert new ones
        for (let i = 0; i < incoming.length; i++) {
            const e = incoming[i]
            if (i < listModel.count && listModel.get(i).entryId === e.id)
                continue

            let j = -1
            for (let k = i + 1; k < listModel.count; k++) {
                if (listModel.get(k).entryId === e.id) { j = k; break }
            }

            if (j >= 0) {
                listModel.move(j, i, 1)
            } else {
                listModel.insert(i, {
                    entryId: e.id,
                    kind:    e.kind ?? "text",
                    text:    e.text ?? "",
                    meta:    e.meta ?? "",
                    thumb:   e.thumb ?? ""
                })
            }
        }
    }

    onEntriesChanged: _sync()
    Component.onCompleted: _sync()

    model: listModel
    onClearRequested: ClipboardService.clearHistory()

    delegate: LogCard {
        id: card
        required property var model

        uiScale: root.uiScale
        width: root.cardWidth

        label: model.kind === "image" ? Icons.glyph("image") + "  " + model.meta : "Text"
        text: model.kind === "text" ? model.text : ""
        textColor: Colors.map["FG"]
        wrapMode: Text.WrapAnywhere
        maxLines: 3

        onClicked: ClipboardService.copy(model.entryId)
        onCloseRequested: ClipboardService.remove(model.entryId)

        ClippingRectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: root.s(110)
            Layout.topMargin: root.s(4)
            visible: card.model.kind === "image"
            radius: root.s(6)
            color: Colors.map["BG"]

            Image {
                anchors.fill: parent
                anchors.margins: root.s(2)
                source: card.model.kind === "image" ? card.model.thumb : ""
                fillMode: Image.PreserveAspectFit
                sourceSize: Qt.size(root.s(480), root.s(240))
                smooth: true
                asynchronous: true
            }
        }
    }
}

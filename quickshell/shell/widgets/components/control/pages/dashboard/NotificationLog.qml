/* quickshell/shell/widgets/components/control/pages/dashboard/NotificationLog.qml */


pragma ComponentBehavior: Bound

import QtQuick
import Quickshell.Widgets
import qs.singletons.theme
import qs.singletons.services
import qs.widgets.components.control.pages.dashboard.log

LogPanel {
    id: root

    title: "Notifications"
    count: entries.length
    emptyIcon: "notifications-empty"

    property var entries: []   // newest first: { time, app, summary, body, icon }

    ListModel { id: listModel }

    function _sync() {
        const incoming = root.entries
        const keys = new Set(incoming.map(e => e.time))

        // remove rows that are gone (back to front so indices stay valid)
        for (let i = listModel.count - 1; i >= 0; i--) {
            if (!keys.has(listModel.get(i).time))
                listModel.remove(i)
        }

        // insert rows that are new, keeping the incoming order
        for (let i = 0; i < incoming.length; i++) {
            const e = incoming[i]
            if (i < listModel.count && listModel.get(i).time === e.time) {
                // row exists: pick up a changed icon (e.g. the saved avatar)
                if (listModel.get(i).icon !== (e.icon ?? ""))
                    listModel.setProperty(i, "icon", e.icon ?? "")
                continue
            }
            listModel.insert(i, {
                time:    e.time    ?? "",
                app:     e.app     ?? "",
                summary: e.summary ?? "",
                body:    e.body    ?? "",
                icon:    e.icon    ?? ""
            })
        }
    }

    onEntriesChanged: _sync()
    Component.onCompleted: _sync()

    function formatTime(iso) {
        const d = new Date(iso)
        if (isNaN(d.getTime()))
            return ""
        const time = Qt.formatTime(d, "HH:mm")
        if (d.toDateString() === new Date().toDateString())
            return time
        return Qt.formatDate(d, "dd MMM") + " " + time
    }

    model: listModel
    onClearRequested: NotificationService.clearHistory()

    delegate: LogCard {
        id: card
        required property var model

        uiScale: root.uiScale
        width: root.cardWidth

        label: model.app
        time: root.formatTime(model.time)
        title: model.summary
        text: model.body
        maxLines: 2

        onClicked: NotificationService.invokeDefault(model.time)
        onCloseRequested: NotificationService.removeHistory(model.time)

        leading: Component {
            ClippingRectangle {
                implicitWidth: root.s(28)
                implicitHeight: root.s(28)
                radius: width / 2
                color: card.model.icon !== "" && iconImg.status === Image.Ready
                    ? "transparent"
                    : Colors.map["ACCENT_LOW"]

                Image {
                    id: iconImg
                    anchors.fill: parent
                    source: card.model.icon
                    fillMode: Image.PreserveAspectCrop
                    sourceSize: Qt.size(width * 1.5, height * 1.5)
                    smooth: true
                    asynchronous: true
                    visible: card.model.icon !== "" && status === Image.Ready
                }

                Text {
                    anchors.centerIn: parent
                    visible: !iconImg.visible
                    text: (card.model.app || "?").charAt(0).toUpperCase()
                    font.pixelSize: root.s(13)
                    font.bold: true
                    color: Colors.map["BG"]
                }
            }
        }
    }
}

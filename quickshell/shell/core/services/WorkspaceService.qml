/* quickshell/shell/core/services/WorkspaceService.qml */


pragma Singleton

import QtQuick
import Quickshell
import qs.core.compositor
import qs.core.config
import qs.core.theme

Singleton {
    id: root

    readonly property int minIndicators: Config.workspaces.minIndicators
    readonly property int count: states.length
    signal switched()

    readonly property var states: {
        const list = Compositor.workspaces
        const activeIndex = list.findIndex(w => w.active)
        return list.map((w, i) => ({
            id: w.id, active: w.active, exists: w.exists,
            visible: i <= activeIndex || i < root.minIndicators
        }))
    }

    function colorFor(active, exists) {
        return active ? Colors.map["SECONDARY"]
             : exists ? Colors.map["WARNING"]
             :          Colors.map["FG_HINT"]
    }

    function activate(workspaceId) { Compositor.activateWorkspace(workspaceId) }

    Connections {
        target: Compositor
        function onWorkspaceSwitched() { root.switched() }
    }
}

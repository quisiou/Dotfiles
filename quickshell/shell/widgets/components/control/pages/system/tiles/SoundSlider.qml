/* quickshell/shell/widgets/components/control/pages/system/tiles/SoundSlider.qml */


pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import Quickshell
import qs.singletons.theme
import qs.singletons.services
import qs.widgets.components.control.pages.system.controls
import qs.widgets.base

QuickSlider {
    id: tile

    // ── State ───────────────────────────────────────

    // Flat list for the sound block: Output, then Input
    readonly property var _audioEntries: {
        const out = [{ key: "h-out", kind: "label", text: "Output" }]
        for (const n of VolumeService.outputs)
            out.push({ key: "o-" + n.id, kind: "device", node: n })
        if (VolumeService.outputs.length === 0)
            out.push({ key: "n-out", kind: "note", text: "No output devices" })

        out.push({ key: "h-in", kind: "label", text: "Input" })
        for (const n of VolumeService.inputs)
            out.push({ key: "i-" + n.id, kind: "device", node: n })
        if (VolumeService.inputs.length === 0)
            out.push({ key: "n-in", kind: "note", text: "No input devices" })

        out.push({ key: "h-apps", kind: "label", text: "Apps" })
        for (const n of VolumeService.apps)
            out.push({ key: "a-" + n.id, kind: "app", node: n })
        if (VolumeService.apps.length === 0)
            out.push({ key: "n-apps", kind: "note", text: "Nothing is playing" })

        return out
    }

    // ── View ────────────────────────────────────────
    icon: VolumeService.muted ? Icons.glyph("volume-off") : Icons.glyph("volume")
    value: VolumeService.volume
    dimmed: VolumeService.muted
    expandable: true
    onMoved: v => VolumeService.setVolume(v)
    onIconClicked: VolumeService.toggleMute()

    // Track and bind the output devices only while this block is open
    onExpandedChanged: VolumeService.listing = expanded

    details: Item {
        anchors.fill: parent

        ListView {
            id: audioList
            anchors { fill: parent }
            clip: true
            boundsBehavior: Flickable.StopAtBounds

            ScrollBar.vertical: ListBar { id: audioBar; endInset: 12; rowGap: 5 }    // rows inset themselves by 8

            model: ScriptModel {
                values: tile._audioEntries
                objectProp: "key"
            }

            delegate: Item {
                id: aEntry
                required property var modelData

                width: audioList.width - (audioBar.shown ? audioBar.gutter : 0)    // keep clear of the scroll bar
                height: (modelData.kind === "device" || modelData.kind === "app") ? 44
                      : modelData.kind === "label" ? 32 : 36

                Loader {
                    anchors.fill: parent
                    sourceComponent: aEntry.modelData.kind === "device" ? audioRow
                                   : aEntry.modelData.kind === "app"    ? appRow
                                   : aEntry.modelData.kind === "label"  ? audioLabel
                                   : audioNote
                }

                Component {
                    id: audioRow
                    ListRow {
                        readonly property var nd: aEntry.modelData.node
                        readonly property bool isMic: !!nd && !nd.isSink
                        readonly property bool isDef: VolumeService.isDefault(nd)
                        readonly property bool micMuted: isMic && VolumeService.nodeMuted(nd)

                        glyph: Icons.audioKind(micMuted ? "mic-off" : VolumeService.kindOf(nd))
                        title: VolumeService.labelOf(nd)
                        status: micMuted ? "Muted"
                              : isDef ? "In use · " + VolumeService.subtitleOf(nd)
                              : VolumeService.subtitleOf(nd)
                        statusAlert: micMuted
                        highlighted: isDef

                        // Mute button: only on the microphone in use
                        actionGlyph: (isMic && isDef) ? Icons.audioKind(micMuted ? "mic-off" : "mic") : ""
                        actionAlert: micMuted
                        onActionClicked: VolumeService.toggleNodeMute(nd)

                        onActivated: VolumeService.setDefault(nd)
                    }
                }
                Component {
                    id: appRow
                    ListRow {
                        readonly property var nd: aEntry.modelData.node
                        glyph: Icons.audioKind("app")
                        iconSource: VolumeService.appIconOf(nd)
                        iconTinted: false
                        title: VolumeService.appLabelOf(nd)
                        status: VolumeService.nodeMuted(nd) ? "Muted" : ""
                        slider: VolumeService.nodeVolume(nd)
                        sliderDimmed: VolumeService.nodeMuted(nd)
                        onSliderMoved: v => VolumeService.setNodeVolume(nd, v)
                        onActivated: VolumeService.toggleNodeMute(nd)
                    }
                }
                Component {
                    id: audioLabel
                    SectionLabel { text: aEntry.modelData.text }
                }
                Component {
                    id: audioNote
                    Text {
                        leftPadding: 16
                        verticalAlignment: Text.AlignVCenter
                        text: aEntry.modelData.text
                        font.pixelSize: 13
                        color: tile.c["FG_MUTED"]
                    }
                }
            }
        }
    }
}

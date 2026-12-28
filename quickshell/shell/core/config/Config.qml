/* quickshell/shell/core/config/Config.qml */


pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property alias          iconFont:   adapter.iconFont
    property alias          avatar:     adapter.avatar
    readonly property alias clock:      adapter.clock
    readonly property alias lock:       adapter.lock
    readonly property alias nightLight: adapter.nightLight
    readonly property alias brightness: adapter.brightness
    readonly property alias osd:        adapter.osd
    readonly property alias workspaces: adapter.workspaces
    readonly property alias weather:    adapter.weather
    readonly property alias wallpaper:  adapter.wallpaper
    readonly property alias animation:  adapter.animation
    readonly property alias fullscreen: adapter.fullscreen

    // Resolved paths (the JSON keeps them as written)
    readonly property string wallpaperDir:     _path(adapter.wallpaper.directory)
    readonly property string defaultWallpaper: _path(adapter.wallpaper.initial)
    readonly property string avatarPath:       _path(adapter.avatar)

    function save(): void { file.writeAdapter() }

    function _path(p: string): string {
        if (p.startsWith("/")) return p
        if (p.startsWith("~/")) return Quickshell.env("HOME") + p.slice(1)
        return Quickshell.env("ELYSIAN_DOTS_HOME") + "/" + p
    }

    FileView {
        id: file
        path: Quickshell.shellPath("config.json")
        blockLoading: true
        watchChanges: true
        onFileChanged: reload()

        JsonAdapter {
            id: adapter

            property string     iconFont:   "JetBrainsMono Nerd Font"
            property string     avatar:     "pfp.png"

            property JsonObject clock:      JsonObject {
                property string timeFormat:         "hh:mm"
                property string dateFormat:         "ddd, MMM d"
            }
            property JsonObject lock:       JsonObject {
                property int    screenOffSeconds:   30
                property real   tint: 0.35
            }
            property JsonObject nightLight: JsonObject {
                property int    temperature:        4000
            }
            property JsonObject brightness: JsonObject {
                property real   minimum:            0.02
            }
            property JsonObject osd:        JsonObject {
                property int    hideDelayMs:        1000
            }
            property JsonObject workspaces: JsonObject {
                property int    minIndicators:      5
            }
            property JsonObject weather:    JsonObject {
                property int    refreshMinutes:     30
                property var    latitude:           null
                property var    longitude:          null
                property string city:               ""
            }
            property JsonObject wallpaper:  JsonObject {
                property string directory:          "wallpapers"
                property string initial:            "wallpapers/Leshy.jpg"
            }
            property JsonObject animation:  JsonObject {
                property real   speed:              1.0    // 2 = twice as fast
            }
            property JsonObject fullscreen: JsonObject {
                property bool   hoverReveal:        true
                property int    revealDelayMs:      250
                property int    settleDelayMs:      100    // Delay before lip draws in/out on fullscreen
                property bool   focusPulse:         false
            }
        }
    }
}

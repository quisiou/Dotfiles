/* quickshell/modules/Services/PowerProfile/PowerProfileService.qml */


pragma Singleton

import Quickshell
import Quickshell.Services.UPower
import QtQuick

// power-profiles-daemon, reached through Quickshell's UPower module.
Singleton {
    id: root

    readonly property string label: {
        switch (PowerProfiles.profile) {
            case PowerProfile.PowerSaver:   return "Power saver"
            case PowerProfile.Performance:  return "Performance"
            default:                        return "Balanced"
        }
    }

    readonly property int current: PowerProfiles.profile
    readonly property bool balanced: PowerProfiles.profile === PowerProfile.Balanced

    // What the picker lists, top to bottom. Performance only exists on some machines.
    readonly property var modes: {
        const list = [
            { profile: PowerProfile.PowerSaver, key: "saver",    label: "Power saver", hint: "Battery first" },
            { profile: PowerProfile.Balanced,   key: "balanced", label: "Balanced",    hint: "Default" }
        ]
        if (PowerProfiles.hasPerformanceProfile)
            list.push({ profile: PowerProfile.Performance, key: "performance", label: "Performance", hint: "Max speed" })
        return list
    }

    function setProfile(profile): void {
        PowerProfiles.profile = profile
    }

    // saver -> balanced -> performance (only if this machine has it) -> saver
    function cycle(): void {
        switch (PowerProfiles.profile) {
            case PowerProfile.PowerSaver:
                PowerProfiles.profile = PowerProfile.Balanced
                break
            case PowerProfile.Balanced:
                PowerProfiles.profile = PowerProfiles.hasPerformanceProfile
                    ? PowerProfile.Performance : PowerProfile.PowerSaver
                break
            default:
                PowerProfiles.profile = PowerProfile.PowerSaver
        }
    }
}

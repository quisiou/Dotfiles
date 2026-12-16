/* quickshell/modules/Services/Performance/PerformanceService.qml */


pragma Singleton
pragma ComponentBehavior: Bound

import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    id: root
    property bool active: false

    property real cpuPerc: 0
    property real cpuTemp: 0
    property real memUsed: 0
    property real memTotal: 0
    property real diskUsed: 0
    property real diskTotal: 0
    property real gpuPerc: 0
    property real gpuTemp: 0

    component Probe: Process {
        id: p
        property string name
        signal sample(var data)
        running: root.active
        stdout: SplitParser {
            onRead: line => {
                try {
                    const d = JSON.parse(line)
                    if (d.error) { console.warn("PerformanceService:", p.name, d.error); return }
                    p.sample(d)
                } catch (e) {
                    console.warn("PerformanceService:", p.name, "parse failed:", line)
                }
            }
        }
    }

    Probe {
        name: "cpu"
        command: [Quickshell.shellDir + "/bin/daemon_cpu_info", "1000"]
        onSample: d => {
            root.cpuPerc = d.perc
            root.cpuTemp = d.temp
        }
    }
    Probe {
        name: "mem"
        command: [Quickshell.shellDir + "/bin/daemon_mem_info", "1000"]
        onSample: d => {
            root.memUsed = d.used
            root.memTotal = d.total
        }
    }
    Probe {
        name: "disk"
        command: [Quickshell.shellDir + "/bin/daemon_disk_info", "1000"]
        onSample: d => {
            root.diskUsed = d.used
            root.diskTotal = d.total
        }
    }
    Probe {
        name: "gpu"
        command: [Quickshell.shellDir + "/bin/daemon_gpu_info", "1000"]
        onSample: d => {
            root.gpuPerc = d.perc
            root.gpuTemp = d.temp
        }
    }
}

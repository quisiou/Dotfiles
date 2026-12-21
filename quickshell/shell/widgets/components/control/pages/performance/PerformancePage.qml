/* quickshell/shell/widgets/components/control/pages/PerformancePage.qml */


import QtQuick
import QtQuick.Layouts
import qs.singletons.services
import qs.widgets.base

Item {
    id: root
    implicitWidth: compRow.implicitWidth + 20
    implicitHeight: compRow.implicitHeight + 40

    // Called when opening a page
    function refresh() { PerformanceService.active = true }

    // Called after completely switching to another page (animation finished)
    function leave() { PerformanceService.active = false }

    RowLayout {
        id: compRow
        anchors.fill: parent
        spacing: 20

        Item {
            id: cpuGroup
            Layout.preferredWidth: cpuRing.implicitWidth
            Layout.preferredHeight: cpuRing.implicitHeight
            Layout.alignment: Qt.AlignCenter

            FillMeter {
                id: cpuFill
                running: PerformanceService.active
                anchors.centerIn: parent
                width: 120
                height: 120
                infoSubTextFormat: (value, displayValue) => { return "CPU usage" }
                minValue: 0
                value: PerformanceService.cpuPerc
                maxValue: 100
            }

            RingMeter {
                id: cpuRing
                anchors.fill: parent
                minValue: 30
                value: PerformanceService.cpuTemp
                maxValue: 95
                ringRadius: cpuFill.width / 2 + 15
                infoSubTextFormat: (value, displayValue) => { return "Temp" }
            }
        }

        Item {
            id: memGroup
            Layout.preferredWidth: diskRing.implicitWidth
            Layout.preferredHeight: diskRing.implicitHeight
            Layout.alignment: Qt.AlignCenter

            FillMeter {
                id: memFill
                running: PerformanceService.active
                anchors.centerIn: parent
                width: 160
                height: 160
                infoSubTextFormat: (value, displayValue) => { return "RAM usage" }
                minValue: 0
                value: PerformanceService.memUsed
                maxValue: PerformanceService.memTotal
            }

            RingMeter {
                id: diskRing
                anchors.fill: parent
                minValue: 0
                value: PerformanceService.diskUsed
                maxValue: PerformanceService.diskTotal
                ringRadius: memFill.width / 2 + 15
                infoTextFormat: (value, displayValue) => { return Math.round(displayValue * 100) + "%" }
                infoSubTextFormat: (value, displayValue) => { return "Disk usage" }
            }
        }

        Item {
            id: gpuGroup
            Layout.preferredWidth: gpuRing.implicitWidth
            Layout.preferredHeight: gpuRing.implicitHeight
            Layout.alignment: Qt.AlignCenter

            FillMeter {
                id: gpuFill
                running: PerformanceService.active
                anchors.centerIn: parent
                width: 120
                height: 120
                infoSubTextFormat: (value, displayValue) => { return "GPU usage" }
                minValue: 0
                value: PerformanceService.gpuPerc
                maxValue: 100
            }

            RingMeter {
                id: gpuRing
                anchors.fill: parent
                minValue: 30
                value: PerformanceService.gpuTemp
                maxValue: 95
                ringRadius: gpuFill.width / 2 + 15
                infoSubTextFormat: (value, displayValue) => { return "Temp" }
            }
        }
    }
}

/* quickshell/shell/widgets/components/osd/SliderOsd.qml */


import QtQuick
import qs.singletons.theme
import qs.widgets.base

// Icon + slider shown in the pill for the volume and brightness OSDs
Item {
    id: osd

    property string iconSource: ""
    property real value: 0
    property real minValue: 0
    property real maxValue: 1
    signal valueSet(real value)         // the user dragged / clicked the bar

    readonly property real horizontalPadding: 14
    property real barHeight: 32          // same as the collapsed clock (panel's lipHeight)
    property real iconSize: 16

    implicitWidth:  row.implicitWidth + horizontalPadding * 2
    implicitHeight: barHeight

    Row {
        id: row
        anchors.centerIn: parent
        spacing: 6

        Image {
            anchors.verticalCenter: parent.verticalCenter
            source: osd.iconSource
            sourceSize { width: 48; height: 48 }
            width: osd.iconSize
            height: osd.iconSize
            fillMode: Image.PreserveAspectFit
            smooth: true
        }

        SlideBar {
            anchors.verticalCenter: parent.verticalCenter
            value: osd.value
            minValue: osd.minValue
            maxValue: osd.maxValue
            onSetValue: (v) => osd.valueSet(v)
        }
    }
}

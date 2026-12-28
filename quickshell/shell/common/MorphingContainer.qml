/* quickshell/shell/common/MorphingContainer.qml */


import qs.core.theme
import QtQuick
import QtQuick.Effects
import QtQuick.Shapes

Item {
    id: root

    readonly property int _animDuration: Style.animNormal
    readonly property int _fadeDuration: _animDuration / 2
    readonly property var _easingType: Easing.InOutCubic

    property Component content: null
    property Item defaultItem: null

    property string _activeSlot: "default"   // "A" | "B" | "default"
    property bool _lastHeapWasA: true

    readonly property Item item: {
        switch (_activeSlot) {
            case "A": return loaderA.item as Item
            case "B": return loaderB.item as Item
            default:  return defaultItem
        }
    }

    property real cornerRadius: 20
    property bool isPill: false                 // TARGET shape: false = lip, true = pill
    property int  pillMorphDuration: 300
    property real earPhase: 0.25

    property var  color: "#000000"

    property real reveal: 1      // 1 = normal shape, 0 = flat against the screen edge
    Behavior on reveal { NumberAnimation { duration: Style.animNormal; easing.type: Easing.InOutCubic } }

    // 0 = lip, 1 = pill. Animated, so the shape morphs instead of snapping.
    property real _p: isPill ? 1 : 0
    Behavior on _p { NumberAnimation { duration: root.pillMorphDuration; easing.type: Easing.OutCubic } }

    readonly property real _earK: Math.max(0, 1 - _p / earPhase)                  // 1 -> 0 over p in [0, earPhase]
    readonly property real detach: Math.max(0, (_p - earPhase) / (1 - earPhase))

    readonly property real _pillR: Math.min(cornerRadius, width / 2, height / 2)
    readonly property real _brLip: Math.min(cornerRadius, width / 2, 3 * height / 5)
    readonly property real _trLip: Math.min(cornerRadius, width / 2, Math.max(height - _brLip, 0))

    // Clamp so radii can never exceed half the box, and top+bottom can't exceed full height
    readonly property real _br:    _brLip + (_pillR - _brLip) * _p   // bottom corners
    readonly property real _ear:   _trLip * _earK                    // concave top radius
    readonly property real _round: _pillR * detach                   // convex top radius
    readonly property real _tr:    _ear + _round                     // only one is non-zero at a time

    property bool _morphing: false

    // ── Trapezoid lip: full at lip height, gone at twice that ──
    readonly property real _slantT: Math.max(0, Math.min(1, 2 - height / Style.lipHeight)) * _earK
    readonly property real _slant: Style.lipSlant * _slantT
    readonly property real _len: Math.max(1, Math.hypot(_slant, height))
    readonly property real _ux: _slant / _len       // direction of the side
    readonly property real _uy: height / _len

    // corner sizes, shrunk if they don't fit on the side
    readonly property real _a0: _tr + (Style.lipSlantRadius * _earK - _tr) * _slantT
    readonly property real _b0: _br + (Style.lipSlantRadius - _br) * _slantT
    readonly property real _fit: Math.min(1, _len / Math.max(1, _a0 + _b0))
    readonly property real _a: _a0 * _fit
    readonly property real _b: _b0 * _fit

    // left side: top corner S -> E, bottom corner BS -> (_b, height)
    readonly property real _k: 0.5523
    readonly property real _sx: -_slant + (_round > 0 ? _a : -_a)
    readonly property real _ex: -_slant + _a * _ux
    readonly property real _ey: _a * _uy
    readonly property real _bsx: -_b * _ux
    readonly property real _bsy: height - _b * _uy
    readonly property real _c1x: _sx + _k * (-_slant - _sx)
    readonly property real _c2x: _ex + _k * (-_slant - _ex)
    readonly property real _c2y: _ey * (1 - _k)
    readonly property real _d1x: _bsx * (1 - _k)
    readonly property real _d1y: _bsy + _k * (height - _bsy)
    readonly property real _d2x: _b * (1 - _k)

    onContentChanged: {
        _morphing = true
        if (content === null) {
            _activeSlot = "default"
        } else {
            const incoming = _lastHeapWasA ? loaderB : loaderA
            incoming.sourceComponent = content
            _activeSlot = _lastHeapWasA ? "B" : "A"   // moved up, same value as `incoming`
            _lastHeapWasA = !_lastHeapWasA            // toggle last
        }
    }

    onDefaultItemChanged: {
        if (defaultItem) {
            defaultItem.parent = contentClip
            defaultItem.opacity = Qt.binding(() => root._activeSlot === "default" ? 1 : 0)
            defaultItem.enabled = Qt.binding(() => root._activeSlot === "default")
        }
    }

    width:  item ? item.implicitWidth  : width
    height: item ? item.implicitHeight : height

    Behavior on width  { NumberAnimation {
        id: widthAnim
        duration: root._animDuration
        easing.type: root._easingType
    }}
    Behavior on height { NumberAnimation {
        id: heightAnim
        duration: root._animDuration
        easing.type: root._easingType
    }}

    function _checkFinished() {
        if (_morphing && !widthAnim.running && !heightAnim.running)
            _morphing = false
    }

    Connections { target: widthAnim;  function onRunningChanged() { root._checkFinished() } }
    Connections { target: heightAnim; function onRunningChanged() { root._checkFinished() } }

    RectangularShadow {
        id: rectShadow

        // In lip mode, push the shadow's rounded top off screen
        readonly property real overshoot: root._br * (1 - root.detach)

        x: -root._slant / 2
        y: -overshoot
        width: root.width + root._slant
        height: root.height + overshoot

        opacity: root.reveal
        transform: Scale { yScale: root.reveal; origin.y: -rectShadow.y }

        radius: root._br
        blur: 22
        spread: 0
        offset.y: 3
        color: "#000000"
    }

    Shape {
        id: background
        anchors.fill: parent
        antialiasing: true
        preferredRendererType: Shape.CurveRenderer // smoother arcs, Qt 6.6+
        transform: Scale { yScale: root.reveal }

        ShapePath {
            fillColor: root.color
            strokeWidth: 0
            startX: root._sx
            startY: 0

            PathLine { x: root.width - root._sx; y: 0 }
            PathCubic {      // top right
                control1X: root.width - root._c1x; control1Y: 0
                control2X: root.width - root._c2x; control2Y: root._c2y
                x: root.width - root._ex; y: root._ey
            }
            PathLine { x: root.width - root._bsx; y: root._bsy }
            PathCubic {      // bottom right
                control1X: root.width - root._d1x; control1Y: root._d1y
                control2X: root.width - root._d2x; control2Y: root.height
                x: root.width - root._b; y: root.height
            }
            PathLine { x: root._b; y: root.height }
            PathCubic {      // bottom left
                control1X: root._d2x; control1Y: root.height
                control2X: root._d1x; control2Y: root._d1y
                x: root._bsx; y: root._bsy
            }
            PathLine { x: root._ex; y: root._ey }
            PathCubic {      // top left
                control1X: root._c2x; control1Y: root._c2y
                control2X: root._c1x; control2Y: 0
                x: root._sx; y: 0
            }
        }
    }

    Item {
        id: contentClip
        anchors.fill: parent
        clip: true
        opacity: Math.max(0, root.reveal * 2 - 1)

        Loader {
            id: loaderA
            anchors.fill: parent
            opacity: root._activeSlot === "A" ? 1 : 0
            Behavior on opacity {
                NumberAnimation {
                    id: fadeAnimA
                    duration: root._fadeDuration
                    easing.type: root._easingType
                    onRunningChanged: if (!running && loaderA.opacity === 0) loaderA.sourceComponent = null
                }
            }
        }
        Loader {
            id: loaderB
            anchors.fill: parent
            opacity: root._activeSlot === "B" ? 1 : 0
            Behavior on opacity {
                NumberAnimation {
                    id: fadeAnimB
                    duration: root._fadeDuration
                    easing.type: root._easingType
                    onRunningChanged: if (!running && loaderB.opacity === 0) loaderB.sourceComponent = null
                }
            }
        }
    }
}

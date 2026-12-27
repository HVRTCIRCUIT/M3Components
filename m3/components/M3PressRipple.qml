import QtQuick
import m3

Item {
    id: ripple
    anchors.fill: parent

    required property Item sourceItem
    required property bool pressed
    required property color rippleColor
    property bool centered: false

    readonly property Rectangle surface: parent
    property real centerX: width / 2
    property real centerY: height / 2
    property real progress: 0
    property real layerOpacity: 0

    readonly property real maxRadius: {
        const dx = Math.max(centerX, width - centerX)
        const dy = Math.max(centerY, height - centerY)
        return Math.sqrt(dx * dx + dy * dy)
    }

    property vector4d surfaceCorners: Qt.vector4d(0, 0, 0, 0)

    function updateSurfaceCorners() {
        if (!surface) {
            surfaceCorners = Qt.vector4d(0, 0, 0, 0)
            return
        }

        const limit = Math.min(width, height) / 2
        surfaceCorners = Qt.vector4d(
            Math.min(limit, surface.topRightRadius),
            Math.min(limit, surface.bottomRightRadius),
            Math.min(limit, surface.topLeftRadius),
            Math.min(limit, surface.bottomLeftRadius)
        )
    }

    onWidthChanged: Qt.callLater(updateSurfaceCorners)
    onHeightChanged: Qt.callLater(updateSurfaceCorners)
    onSurfaceChanged: Qt.callLater(updateSurfaceCorners)
    Component.onCompleted: Qt.callLater(updateSurfaceCorners)

    Connections {
        target: ripple.surface
        function onRadiusChanged() { Qt.callLater(ripple.updateSurfaceCorners) }
        function onTopRightRadiusChanged() { Qt.callLater(ripple.updateSurfaceCorners) }
        function onBottomRightRadiusChanged() { Qt.callLater(ripple.updateSurfaceCorners) }
        function onTopLeftRadiusChanged() { Qt.callLater(ripple.updateSurfaceCorners) }
        function onBottomLeftRadiusChanged() { Qt.callLater(ripple.updateSurfaceCorners) }
    }

    function setOrigin() {
        if (!centered && pointer.active) {
            const origin = mapFromItem(sourceItem, pointer.point.pressPosition.x, pointer.point.pressPosition.y)
            centerX = origin.x
            centerY = origin.y
        } else {
            centerX = width / 2
            centerY = height / 2
        }
    }

    PointHandler {
        id: pointer
        parent: ripple.sourceItem
        onActiveChanged: {
            if (active && ripple.pressed)
                ripple.setOrigin()
        }
    }

    onPressedChanged: {
        if (pressed) {
            fade.stop()
            grow.stop()
            setOrigin()
            progress = 0
            layerOpacity = 0.10
            grow.start()
        } else if (layerOpacity > 0) {
            fade.restart()
        }
    }

    NumberAnimation {
        id: grow
        target: ripple
        property: "progress"
        to: 1
        duration: MotionTokens.standard.fastSpatial.duration
        easing.type: Easing.BezierSpline
        easing.bezierCurve: MotionTokens.standard.fastSpatial.curve
    }

    NumberAnimation {
        id: fade
        target: ripple
        property: "layerOpacity"
        to: 0
        duration: MotionTokens.standard.fastEffects.duration
        easing.type: Easing.BezierSpline
        easing.bezierCurve: MotionTokens.standard.fastEffects.curve
    }

    ShaderEffect {
        id: shader
        anchors.fill: parent
        visible: ripple.layerOpacity > 0

        readonly property color rippleColor: ripple.rippleColor
        readonly property vector4d corners: ripple.surfaceCorners
        readonly property vector2d size: Qt.vector2d(width, height)
        readonly property vector2d center: Qt.vector2d(ripple.centerX, ripple.centerY)
        readonly property real radius: ripple.maxRadius * Math.max(0, ripple.progress)
        readonly property real layerOpacity: ripple.layerOpacity

        fragmentShader: "../assets/shaders/press-ripple.frag.qsb"

    }
}

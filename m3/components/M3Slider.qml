import QtQuick
import QtQuick.Controls
import m3

Slider {
    id: root
    implicitWidth: 260
    implicitHeight: M3Tokens.slider.handleHeight
    value: 0.5
    stepSize: Math.abs(to - from) / 10
    snapMode: Slider.SnapOnRelease

    readonly property real gap: M3Tokens.spacing.space75
    readonly property real restingHandleWidth: M3Tokens.slider.handleWidth
    readonly property real handleWidth: pressed ? M3Tokens.slider.pressedHandleWidth : restingHandleWidth

    property real animatedPos: 0
    property bool positionReady: false
    readonly property real displayedPosition: Math.max(0, Math.min(1, animatedPos))

    function syncVisualPosition() {
        animatedPos = visualPosition
    }

    Component.onCompleted: {
        syncVisualPosition()
        positionReady = true
    }

    // Defer the update until Slider and the pointer handler finish the event
    onVisualPositionChanged: Qt.callLater(syncVisualPosition)

    PointHandler {
        id: pointer
        property bool dragging: false

        onPointChanged: {
            if (active && !dragging && Math.abs(point.position.x - point.pressPosition.x) >= 2)
                dragging = true
        }
        onActiveChanged: {
            if (!active)
                dragging = false
        }
    }

    Behavior on animatedPos {
        enabled: root.positionReady && !pointer.dragging
        NumberAnimation {
            duration: MotionTokens.standard.fastSpatial.duration
            easing.type: Easing.BezierSpline
            easing.bezierCurve: MotionTokens.standard.fastSpatial.curve
        }
    }

    background: Item {
        id: track
        x: root.leftPadding
        y: root.topPadding + (root.availableHeight - height) / 2
        width: root.availableWidth
        height: M3Tokens.slider.trackHeight

        readonly property real handleX: sliderHandle.x - x + handleShape.x

        Rectangle {
            id: activeTrack
            height: M3Tokens.slider.trackHeight
            anchors.left: parent.left
            width: Math.max(0, track.handleX - root.gap)
            color: M3Palette.primary

            topLeftRadius: M3Tokens.fullCorner(height)
            topRightRadius: M3Tokens.slider.insideCorner
            bottomLeftRadius: M3Tokens.fullCorner(height)
            bottomRightRadius: M3Tokens.slider.insideCorner
        }

        Rectangle {
            id: inactiveTrack
            height: M3Tokens.slider.trackHeight
            anchors.right: parent.right
            width: Math.max(0, track.width - track.handleX - handleShape.width - root.gap)
            color: M3Palette.secondaryContainer

            topLeftRadius: M3Tokens.slider.insideCorner
            topRightRadius: M3Tokens.fullCorner(height)
            bottomLeftRadius: M3Tokens.slider.insideCorner
            bottomRightRadius: M3Tokens.fullCorner(height)
        }

    }

    handle: Item {
        id: sliderHandle
        x: root.leftPadding + root.displayedPosition * Math.max(0, root.availableWidth - width)
        y: root.topPadding + (root.availableHeight - height) / 2
        width: root.restingHandleWidth
        height: M3Tokens.slider.handleHeight

        Rectangle {
            id: handleShape
            anchors.centerIn: parent
            width: root.handleWidth
            height: parent.height
            radius: M3Tokens.fullCorner(width)
            color: M3Palette.primary

            Behavior on width {
                NumberAnimation {
                    duration: MotionTokens.standard.fastSpatial.duration
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: MotionTokens.standard.fastSpatial.curve
                }
            }
        }
    }
}

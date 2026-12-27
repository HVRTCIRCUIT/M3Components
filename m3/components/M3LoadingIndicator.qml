import QtQuick
import m3

Item {
    id: root
    implicitWidth: Math.max(M3Tokens.loading.containerSize, baseSize, pulseSize)
    implicitHeight: implicitWidth

    property bool running: true
    property real speed: 1.0
    property real baseSize: M3Tokens.loading.activeSize
    property real pulseSize: baseSize * 1.10
    property int spinPeriod: 4666
    property int morphInterval: 650
    property real morphRotation: 90
    property color color: M3Palette.primary

    readonly property real speedFactor: speed > 0 ? speed : 1
    readonly property int cycleDuration: Math.max(1, Math.round(morphInterval / speedFactor))
    readonly property int morphDuration: Math.min(cycleDuration, Math.max(1, Math.round(MotionTokens.expressive.defaultSpatial.duration / speedFactor)))
    readonly property int spinDuration: Math.max(1, Math.round(spinPeriod / speedFactor))

    function pulseOffset(seconds) {
        // Critically damped unit-mass spring from scale 0.99 with initial velocity 5
        const omega = Math.sqrt(300)
        const slope = 5 - 0.01 * omega
        const peakTime = 5 / (omega * slope)
        const peak = (-0.01 + slope * peakTime) * Math.exp(-omega * peakTime)
        return (-0.01 + slope * seconds) * Math.exp(-omega * seconds) / peak
    }

    QtObject {
        id: motion
        property int shapeIndex: 0
        property real progress: 0
        property real pulsePhase: 0
        property real shapeRotation: root.morphRotation
        property real globalRotation: 0
    }

    ShaderEffect {
        id: glyph
        anchors.centerIn: parent
        width: Math.min(root.width, root.height)
        height: width
        readonly property real pulseSeconds: motion.pulsePhase * root.morphInterval / 1000
        readonly property real pulseExtra: root.running ? root.pulseOffset(pulseSeconds) * (root.pulseSize - root.baseSize) : 0
        scale: root.implicitWidth > 0 ? (root.baseSize + pulseExtra) / root.implicitWidth : 0
        rotation: motion.globalRotation + motion.shapeRotation + root.morphRotation * motion.progress
        visible: contourTexture.status === Image.Ready
        readonly property color fillColor: root.color
        readonly property vector2d profileDimensions: Qt.vector2d(contourTexture.sourceSize.width,
                                                                   contourTexture.sourceSize.height)
        readonly property real morphProgress: motion.progress
        readonly property int shapeIndex: motion.shapeIndex

        property Image profileTexture: Image {
            id: contourTexture
            source: "../assets/shaders/loading-contours.png"
            visible: false
            smooth: false
        }

        fragmentShader: "../assets/shaders/loading-morph.frag.qsb"
    }

    SequentialAnimation {
        running: root.running
        paused: !root.visible || root.speed <= 0
        loops: Animation.Infinite

        ParallelAnimation {
            SequentialAnimation {
                NumberAnimation {
                    target: motion
                    property: "progress"
                    from: 0
                    to: 1
                    duration: root.morphDuration
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: MotionTokens.expressive.defaultSpatial.curve
                }

                PauseAnimation {
                    duration: root.cycleDuration - root.morphDuration
                }
            }

            NumberAnimation {
                target: motion
                property: "pulsePhase"
                from: 0
                to: 1
                duration: root.cycleDuration
                easing.type: Easing.Linear
            }
        }

        ScriptAction {
            script: {
                motion.shapeIndex = (motion.shapeIndex + 1) % Math.max(1, contourTexture.sourceSize.height)
                motion.shapeRotation = (motion.shapeRotation + root.morphRotation) % 360
                motion.progress = 0
            }
        }
    }

    NumberAnimation {
        target: motion
        property: "globalRotation"
        from: 0
        to: 360
        duration: root.spinDuration
        running: root.running
        paused: !root.visible || root.speed <= 0
        loops: Animation.Infinite
    }

    onRunningChanged: {
        if (!running) {
            motion.shapeIndex = 0
            motion.progress = 0
            motion.shapeRotation = root.morphRotation
            motion.globalRotation = 0
            motion.pulsePhase = 0
        }
    }
}

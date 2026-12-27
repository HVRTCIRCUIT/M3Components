import QtQuick
import QtQuick.Shapes
import QtQuick.Templates as T
import m3

T.ProgressBar {
    id: root

    enum Type { Flat, Wave }

    property int type: M3LinearProgressIndicator.Flat
    property real thickness: M3Tokens.progress.thickness
    property real gap: M3Tokens.spacing.space50
    property color indicatorColor: M3Palette.primary
    property color trackColor: M3Palette.secondaryContainer

    Behavior on thickness {
        NumberAnimation {
            duration: MotionTokens.expressive.fastSpatial.duration
            easing.type: Easing.BezierSpline
            easing.bezierCurve: MotionTokens.expressive.fastSpatial.curve
        }
    }

    property real waveFactor: type === M3LinearProgressIndicator.Wave ? 1 : 0
    Behavior on waveFactor {
        NumberAnimation {
            duration: MotionTokens.expressive.fastSpatial.duration
            easing.type: Easing.BezierSpline
            easing.bezierCurve: MotionTokens.expressive.fastSpatial.curve
        }
    }

    implicitWidth: 260
    implicitHeight: M3Tokens.spacing.space150
    padding: 0

    QtObject {
        id: motion

        property real firstHead: 0
        property real firstTail: 0
        property real secondHead: 0
        property real secondTail: 0
        property real wavePhase: 0
        property real displayedPosition: root.position

        Behavior on displayedPosition {
            enabled: !root.indeterminate
            NumberAnimation {
                duration: MotionTokens.standard.fastEffects.duration
                easing.type: Easing.BezierSpline
                easing.bezierCurve: MotionTokens.standard.fastEffects.curve
            }
        }
    }

    component EdgeMotion: SequentialAnimation {
        id: edgeMotion

        required property string edge
        required property int startDelay
        required property int travelDuration

        PauseAnimation { duration: edgeMotion.startDelay }

        NumberAnimation {
            target: motion
            property: edgeMotion.edge
            from: 0
            to: 1
            duration: edgeMotion.travelDuration
            easing.type: Easing.BezierSpline
            easing.bezierCurve: [0.3, 0, 0.8, 0.15, 1, 1]
        }
    }

    // M3 linear indeterminate timing: the second tail ends the 1750 ms cycle
    SequentialAnimation {
        running: root.visible && root.indeterminate
        loops: Animation.Infinite

        ScriptAction {
            script: {
                motion.firstHead = 0
                motion.firstTail = 0
                motion.secondHead = 0
                motion.secondTail = 0
            }
        }

        ParallelAnimation {
            EdgeMotion { edge: "firstHead"; startDelay: 0; travelDuration: 1000 }
            EdgeMotion { edge: "firstTail"; startDelay: 250; travelDuration: 1000 }
            EdgeMotion { edge: "secondHead"; startDelay: 650; travelDuration: 850 }
            EdgeMotion { edge: "secondTail"; startDelay: 900; travelDuration: 850 }
        }
    }

    NumberAnimation {
        target: motion
        property: "wavePhase"
        from: 0
        to: 1
        duration: root.indeterminate ? 500 : 1000
        running: root.visible && root.type === M3LinearProgressIndicator.Wave
                 && (root.indeterminate || motion.displayedPosition > 0)
        loops: Animation.Infinite
    }

    component ActiveSegment: Item {
        id: segment

        readonly property bool drawWave: root.waveFactor > 0.001 && width > track.heightOfStroke

        height: track.height
        visible: width > 0

        Rectangle {
            visible: !segment.drawWave
            width: parent.width
            height: track.heightOfStroke
            anchors.verticalCenter: parent.verticalCenter
            radius: M3Tokens.fullCorner(height)
            color: root.indicatorColor
        }

        ShaderEffect {
            id: waveShader
            anchors.fill: parent
            visible: segment.drawWave && GraphicsInfo.api !== GraphicsInfo.Software
            fragmentShader: "../assets/shaders/linear-progress-wave.frag.qsb"

            property color waveColor: root.indicatorColor
            property size waveSize: Qt.size(width, height)
            property real strokeWidth: track.heightOfStroke
            property real waveAmplitude: track.waveAmplitude
            property real wavelength: track.wavelength
            property real phase: 2 * Math.PI * (motion.wavePhase + segment.x / wavelength)
        }

        Shape {
            id: waveFallback
            anchors.fill: parent
            visible: segment.drawWave && (!waveShader.visible || waveShader.status === ShaderEffect.Error)
            preferredRendererType: Shape.CurveRenderer

            ShapePath {
                strokeColor: root.indicatorColor
                strokeWidth: track.heightOfStroke
                capStyle: ShapePath.RoundCap
                fillColor: "transparent"

                PathSvg {
                    path: waveFallback.visible ? track.wavePath(segment.x, segment.width) : ""
                }
            }
        }
    }

    contentItem: Item {
        id: track

        readonly property real heightOfStroke: Math.max(0, Math.min(root.thickness, height))
        readonly property real trackGap: Math.max(0, root.gap)
        readonly property bool firstActive: first.width > 0
        readonly property bool secondActive: second.width > 0
        readonly property real firstStart: secondActive ? second.x : first.x
        readonly property real lastEnd: firstActive ? first.x + first.width : second.x + second.width
        readonly property real remainingX: firstActive || secondActive ? Math.min(width, lastEnd + trackGap) : 0
        readonly property real waveAmplitude: Math.min(M3Tokens.progress.waveAmplitude, (height - heightOfStroke) / 2) * root.waveFactor
        readonly property real wavelength: root.indeterminate ? M3Tokens.progress.indeterminateWavelength : M3Tokens.progress.wavelength

        transform: Scale {
            origin.x: track.width / 2
            xScale: root.mirrored ? -1 : 1
        }

        function wavePath(segmentX, segmentWidth) {
            const amplitude = waveAmplitude
            const frequency = 2 * Math.PI / wavelength
            const phase = 2 * Math.PI * motion.wavePhase + segmentX * frequency
            const left = heightOfStroke / 2
            const right = segmentWidth - left
            const waveY = x => height / 2 + amplitude * Math.sin(x * frequency + phase)
            const slope = x => amplitude * frequency * Math.cos(x * frequency + phase)

            // Cubic sections share tangents so the wave stays smooth at the joins
            let d = "M " + left + " " + waveY(left)
            for (let x = left; x < right;) {
                const next = Math.min(right, x + wavelength / 4)
                const third = (next - x) / 3
                d += " C " + (x + third) + " " + (waveY(x) + third * slope(x))
                     + " " + (next - third) + " " + (waveY(next) - third * slope(next))
                     + " " + next + " " + waveY(next)
                x = next
            }
            return d
        }

        component TrackSection: Rectangle {
            visible: width > 0
            height: track.heightOfStroke
            anchors.verticalCenter: parent.verticalCenter
            radius: M3Tokens.fullCorner(height)
            color: root.trackColor
        }

        TrackSection {
            width: track.firstActive || track.secondActive
                   ? Math.max(0, track.firstStart - track.trackGap) : 0
        }

        TrackSection {
            x: second.x + second.width + track.trackGap
            width: track.firstActive && track.secondActive
                   ? Math.max(0, first.x - track.trackGap - x) : 0
        }

        TrackSection {
            x: track.remainingX
            width: track.width - x
        }

        ActiveSegment {
            id: first
            x: root.indeterminate ? track.width * motion.firstTail : 0
            width: root.indeterminate ? Math.max(0, track.width * motion.firstHead - x) : track.width * motion.displayedPosition
        }

        ActiveSegment {
            id: second
            x: track.width * motion.secondTail
            width: root.indeterminate ? Math.max(0, track.width * motion.secondHead - x) : 0
        }

        Rectangle {
            anchors.right: parent.right
            anchors.rightMargin: Math.max(0, (track.heightOfStroke - width) / 2)
            anchors.verticalCenter: parent.verticalCenter
            width: M3Tokens.progress.stopSize
            height: width
            radius: M3Tokens.fullCorner(width)
            visible: !root.indeterminate && track.width - track.remainingX >= width + 2 * anchors.rightMargin
            color: root.indicatorColor
        }
    }
}

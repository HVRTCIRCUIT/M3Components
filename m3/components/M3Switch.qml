import QtQuick
import QtQuick.Controls.Basic
import m3

Switch {
    id: root
    implicitWidth: M3Tokens.switchControl.trackWidth
    implicitHeight: M3Tokens.switchControl.trackHeight

    property real thumbProgress: checked ? 1 : 0
    property real pressProgress: down ? 1 : 0

    Behavior on thumbProgress {
        NumberAnimation {
            duration: MotionTokens.expressive.fastSpatial.duration
            easing.type: Easing.BezierSpline
            easing.bezierCurve: MotionTokens.expressive.fastSpatial.curve
        }
    }

    Behavior on pressProgress {
        NumberAnimation {
            duration: MotionTokens.expressive.fastSpatial.duration
            easing.type: Easing.BezierSpline
            easing.bezierCurve: MotionTokens.expressive.fastSpatial.curve
        }
    }

    indicator: Rectangle {
        implicitWidth: M3Tokens.switchControl.trackWidth
        implicitHeight: M3Tokens.switchControl.trackHeight
        anchors.centerIn: parent
        radius: M3Tokens.fullCorner(height)

        color: root.checked ? M3Palette.primary : M3Palette.surfaceContainerHighest
        border.width: root.checked ? 0 : M3Tokens.switchControl.outlineWidth
        border.color: M3Palette.outline

        Behavior on color {
            ColorAnimation {
                duration: MotionTokens.expressive.fastEffects.duration
            }
        }

        Rectangle {
            id: thumb
            readonly property real uncheckedSize: M3Tokens.switchControl.uncheckedHandle
            readonly property real checkedSize: M3Tokens.switchControl.checkedHandle
            readonly property real pressedSize: M3Tokens.switchControl.pressedHandle

            readonly property real baseSize: uncheckedSize + (checkedSize - uncheckedSize) * root.thumbProgress

            readonly property real currentSize: baseSize + (pressedSize - baseSize) * root.pressProgress

            readonly property real uncheckedX: (parent.height - currentSize) / 2
            readonly property real checkedX: parent.width - currentSize - (parent.height - currentSize) / 2

            width: currentSize
            height: currentSize
            radius: M3Tokens.fullCorner(width)
            y: (parent.height - height) / 2
            x: uncheckedX + (checkedX - uncheckedX) * root.thumbProgress

            color: root.checked ? M3Palette.onPrimary : M3Palette.outline

            Behavior on color {
                ColorAnimation {
                    duration: MotionTokens.expressive.fastEffects.duration
                }
            }
        }
    }
}

import QtQuick
import QtQuick.Templates as T
import m3

T.ToolTip {
    id: root

    enum Type { SingleLine, Multiline }
    property int type: M3PlainTooltip.SingleLine
    readonly property m3TextStyle textStyle: M3Typography.baseline.bodySmall
    readonly property bool multiline: type === M3PlainTooltip.Multiline

    horizontalPadding: 8
    verticalPadding: 4
    spacing: 10
    delay: 500
    timeout: -1
    font: textStyle.font

    implicitWidth: multiline
            ? Math.min(200, Math.ceil(metrics.advanceWidth) + leftPadding + rightPadding)
            : Math.ceil(metrics.advanceWidth) + leftPadding + rightPadding
    implicitHeight: Math.max(textStyle.lineHeight, label.implicitHeight)
                    + topPadding + bottomPadding

    x: parent ? (parent.width - width) / 2 : 0
    y: - height - 4

    TextMetrics {
        id: metrics
        font: root.font
        text: root.text
    }

    contentItem: Text {
        id: label
        text: root.text
        font: root.font
        color: M3Palette.inverseOnSurface
        textFormat: Text.PlainText
        wrapMode: root.multiline ? Text.Wrap : Text.NoWrap
        horizontalAlignment: root.multiline ? Text.AlignTop : Text.AlignVCenter
        verticalAlignment: root.multiline ? Text.AlignTop : Text.AlignVCenter
        lineHeightMode: Text.FixedHeight
        lineHeight: root.textStyle.lineHeight
    }

    background: Rectangle {
        radius: M3Tokens.shape.extraSmall
        color: M3Palette.inverseSurface
    }


    transformOrigin: T.Popup.Top

    enter: Transition {
        NumberAnimation {
            property: "scale"
            from: 0.8
            to: 1.0
            duration: MotionTokens.expressive.fastSpatial.duration
            easing.type: Easing.BezierSpline
            easing.bezierCurve: MotionTokens.expressive.fastSpatial.curve
        }
        NumberAnimation {
            property: "opacity"
            from: 0.0
            to: 1.0
            duration: MotionTokens.standard.fastEffects.duration
            easing.type: Easing.BezierSpline
            easing.bezierCurve: MotionTokens.standard.fastEffects.curve
        }
    }

    exit: Transition {
        NumberAnimation {
            property: "scale"
            to: 0.8
            duration: MotionTokens.expressive.fastSpatial.duration
            easing.type: Easing.BezierSpline
            easing.bezierCurve: MotionTokens.expressive.fastSpatial.curve
        }
        NumberAnimation {
            property: "opacity"
            to: 0.0
            duration: MotionTokens.standard.fastEffects.duration
            easing.type: Easing.BezierSpline
            easing.bezierCurve: MotionTokens.standard.fastEffects.curve
        }

    }

}

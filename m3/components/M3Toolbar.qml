pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Templates as T
import m3

T.Control {
    id: root

    enum Configuration { Floating }
    enum Orientation { Horizontal, Vertical }
    enum ColorVariant { Standard, Vibrant }

    property int configuration: M3Toolbar.Floating
    property int orientation: M3Toolbar.Vertical
    property int colorVariant: M3Toolbar.Standard
    default property list<M3ToolbarButton> buttons

    readonly property bool vertical: orientation === M3Toolbar.Vertical
    readonly property color foreground: colorVariant === M3Toolbar.Vibrant
                                        ? M3Palette.onPrimaryContainer : M3Palette.onSurfaceVariant

    readonly property int targetHorizontalPadding: vertical ? 8 : 4
    readonly property int targetVerticalPadding: vertical ? 4 : 8

    implicitWidth: implicitContentWidth + 2 * targetHorizontalPadding
    implicitHeight: implicitContentHeight + 2 * targetVerticalPadding

    horizontalPadding: targetHorizontalPadding
    verticalPadding: targetVerticalPadding

    readonly property point firstButtonCenter: Qt.point(leftPadding + 20, topPadding + 20)

    background: Rectangle {
        radius: M3Tokens.fullCorner(Math.min(width, height))
        color: root.colorVariant === M3Toolbar.Vibrant ? M3Palette.primaryContainer : M3Palette.surfaceContainer
    }

    contentItem: Grid {
        columns: root.vertical ? 1 : Math.max(1, frames.count)
        spacing: 2

        move: Transition {
            NumberAnimation {
                properties: "x,y"
                duration: MotionTokens.expressive.fastSpatial.duration
                easing.type: Easing.BezierSpline
                easing.bezierCurve: MotionTokens.expressive.fastSpatial.curve
            }
        }

        Repeater {
            id: frames
            model: root.buttons

            delegate: Item {
                id: frame
                required property M3ToolbarButton modelData
                width: 40
                height: 40

                Binding {
                    target: frame.modelData
                    property: "parent"
                    value: frame
                }

                Binding {
                    target: frame.modelData
                    property: "foreground"
                    value: root.foreground
                    when: !frame.modelData.transparentChecked
                }
            }
        }
    }

    Behavior on implicitWidth {
        NumberAnimation {
            duration: MotionTokens.expressive.fastSpatial.duration
            easing.type: Easing.BezierSpline
            easing.bezierCurve: MotionTokens.expressive.fastSpatial.curve
        }
    }

    Behavior on implicitHeight {
        NumberAnimation {
            duration: MotionTokens.expressive.fastSpatial.duration
            easing.type: Easing.BezierSpline
            easing.bezierCurve: MotionTokens.expressive.fastSpatial.curve
        }
    }

    Behavior on horizontalPadding {
        NumberAnimation {
            duration: MotionTokens.expressive.fastSpatial.duration
            easing.type: Easing.BezierSpline
            easing.bezierCurve: MotionTokens.expressive.fastSpatial.curve
        }
    }

    Behavior on verticalPadding {
        NumberAnimation {
            duration: MotionTokens.expressive.fastSpatial.duration
            easing.type: Easing.BezierSpline
            easing.bezierCurve: MotionTokens.expressive.fastSpatial.curve
        }
    }


}

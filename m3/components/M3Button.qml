import QtQuick
import QtQuick.Templates as T
import m3

T.Button {
    id: root

    enum Variant { Filled, Reveal, Transparent }
    enum Shape { Round, Square }
    enum GroupPosition { Single, Leading, Middle, Trailing }

    property int variant: M3Button.Filled
    property int shape: M3Button.Round
    readonly property m3TextStyle labelStyle: M3Typography.baseline.labelLarge
    property int groupPosition: M3Button.Single
    property string iconGlyph: ""
    property bool iconFilled: false
    property bool showIcon: true
    property bool showText: true
    property bool selected: checked
    property bool tooltipDismissed: false

    property bool tooltipEnabled: false
    property string tooltipText: ""
    property int tooltipType: M3PlainTooltip.SingleLine

    readonly property bool revealing: variant === M3Button.Reveal && (hovered || visualFocus)
    readonly property bool hasLabel: text.length > 0
    readonly property bool hasGlyph: showIcon && iconGlyph.length > 0
    property real revealProgress: revealing ? 1 : 0
    readonly property real revealAmount: Math.max(0, Math.min(1, revealProgress))
    readonly property real labelAmount: !hasLabel ? 0
                                       : showText ? 1 : hasGlyph ? revealAmount : 0
    readonly property real glyphAmount: !hasGlyph ? 0
                                       : variant !== M3Button.Reveal
                                       || !showText
                                       || !hasLabel ? 1 : revealAmount
    readonly property bool labelVisible: labelAmount > 0
    readonly property bool glyphVisible: glyphAmount > 0
    readonly property bool transparentChecked: variant === M3Button.Transparent && checkable && checked
    property color foreground: transparentChecked ? M3Palette.onPrimary
                                                                    : variant === M3Button.Reveal || variant === M3Button.Transparent
                                                                    ? M3Palette.onSurfaceVariant
                                                                    : selected
                                                                    ? M3Palette.onSecondary : M3Palette.onPrimary

    implicitHeight: M3Tokens.button.height
    implicitWidth: Math.max(implicitHeight, implicitContentWidth + leftPadding + rightPadding)
    padding: 0
    verticalPadding: M3Tokens.spacing.space75
    horizontalPadding: M3Tokens.spacing.space150 * labelAmount
    hoverEnabled: true

    font: labelStyle.font

    Behavior on revealProgress {
        NumberAnimation {
            duration: MotionTokens.standard.fastSpatial.duration
            easing.type: Easing.BezierSpline
            easing.bezierCurve: MotionTokens.standard.fastSpatial.curve
        }
    }

    onPressedChanged: {
        if (pressed)
            tooltipDismissed = true
    }

    onHoveredChanged: {
        if (!hovered)
            tooltipDismissed = false
    }

    M3PlainTooltip {
        parent: root
        type: root.tooltipType
        text: root.tooltipText
        visible: root.tooltipEnabled && root.enabled && root.hovered
                 && !root.pressed && !root.tooltipDismissed
                 && root.tooltipText.length > 0
    }

    contentItem: Item {
        implicitWidth: contents.implicitWidth
        implicitHeight: Math.max(root.labelStyle.lineHeight, label.implicitHeight,
                                 root.hasGlyph ? M3Tokens.button.iconSize : 0)
        clip: true

        Row {
            id: contents
            anchors.centerIn: parent
            spacing: M3Tokens.spacing.space50 * Math.min(root.glyphAmount, root.labelAmount)

            Item {
                width: glyph.implicitWidth * root.glyphAmount
                height: root.availableHeight
                opacity: root.glyphAmount
                clip: true

                M3Symbol {
                    id: glyph
                    anchors.verticalCenter: parent.verticalCenter
                    text: root.iconGlyph
                    font.pixelSize: M3Tokens.button.iconSize
                    filled: root.iconFilled
                    color: root.foreground
                }
            }

            Item {
                width: label.implicitWidth * root.labelAmount
                height: root.availableHeight
                opacity: root.labelAmount
                clip: true

                Text {
                    id: label
                    anchors.verticalCenter: parent.verticalCenter
                    text: root.text
                    font: root.font
                    color: root.foreground
                }
            }
        }
    }

    background: Rectangle {
        id: surface

        readonly property real roundCorner: M3Tokens.fullCorner(height)
        readonly property real singleCorner: root.pressed ? M3Tokens.shape.small
                                                            : root.variant === M3Button.Transparent
                                                            ? (root.transparentChecked ? M3Tokens.shape.medium : roundCorner)
                                                            : (root.shape === M3Button.Square) !== root.selected
                                                            ? M3Tokens.shape.medium : roundCorner
        readonly property bool useSingleCorner: root.groupPosition === M3Button.Single
                                                || (root.variant === M3Button.Transparent && root.checkable)

        property real leftCorner: useSingleCorner ? singleCorner
                                : root.pressed
                                || root.groupPosition === M3Button.Leading
                                ? roundCorner
                                : M3Tokens.shape.extraSmall

        property real rightCorner: useSingleCorner ? singleCorner
                                : root.pressed
                                || root.groupPosition === M3Button.Trailing
                                ? roundCorner
                                : M3Tokens.shape.extraSmall

        topLeftRadius: leftCorner
        bottomLeftRadius: leftCorner
        topRightRadius: rightCorner
        bottomRightRadius: rightCorner
        readonly property color revealColor: Qt.rgba(root.foreground.r, root.foreground.g,
                                                               root.foreground.b, 0.08 * fillOpacity)
        readonly property color transparentHoverColor: Qt.rgba(root.foreground.r, root.foreground.g,
                                                               root.foreground.b, 0.08 * fillOpacity)
        property real fillOpacity: root.hovered ? 1 : 0
        color: root.transparentChecked ? M3Palette.primary
                                : root.variant === M3Button.Transparent ? transparentHoverColor
                                : root.variant === M3Button.Reveal
                                ? Qt.rgba(revealColor.r, revealColor.g,revealColor.b, revealColor.a * fillOpacity)
                                : root.selected ? M3Palette.secondary : M3Palette.primary

        Rectangle {
            anchors.fill: parent
            visible: root.transparentChecked && surface.fillOpacity > 0
            color: surface.transparentHoverColor
            topLeftRadius: surface.topLeftRadius
            bottomLeftRadius: surface.bottomLeftRadius
            topRightRadius: surface.topRightRadius
            bottomRightRadius: surface.bottomRightRadius
        }

        M3PressRipple {
            sourceItem: root
            pressed: root.pressed
            rippleColor: root.variant === M3Button.Reveal && root.hovered
                            ? M3Palette.onSecondaryContainer : root.foreground
        }

        Behavior on fillOpacity {
            enabled: root.variant === M3Button.Reveal || root.variant === M3Button.Transparent
            NumberAnimation { duration: MotionTokens.expressive.fastEffects.duration }
        }

        Behavior on leftCorner {
            NumberAnimation {
                duration: MotionTokens.expressive.fastSpatial.duration
                easing.type: Easing.BezierSpline
                easing.bezierCurve: MotionTokens.expressive.fastSpatial.curve
            }
        }

        Behavior on rightCorner {
            NumberAnimation {
                duration: MotionTokens.expressive.fastSpatial.duration
                easing.type: Easing.BezierSpline
                easing.bezierCurve: MotionTokens.expressive.fastSpatial.curve
            }
        }
    }
}

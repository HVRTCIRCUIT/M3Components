import QtQuick
import QtQuick.Controls
import m3

Item {
    id: root
    implicitWidth: splitMode ? combo.width + rightBtn.width + buttonRow.spacing
                             : Math.max(103, leftBtn.width + combo.width + rightBtn.width + 2 * buttonRow.spacing)

    property bool splitMode: false
    property bool openOnLabelClick: false
    property bool showIcon: false
    property string iconGlyph: ""
    property bool iconFilled: false
    property bool showPopupIcons: false
    property var popupIcons: []
    property list<bool> popupIconFills: []
    property bool leftAlignPopup: true

    readonly property m3TextStyle labelStyle: M3Typography.baseline.labelLarge
    readonly property real iconSize: M3Tokens.button.iconSize
    readonly property real iconGap: M3Tokens.spacing.space50
    readonly property string labelIconGlyph: showPopupIcons ? popupIconAt(combo.currentIndex) : iconGlyph
    readonly property real labelIconWidth: splitMode && showIcon && labelIconGlyph.length > 0 ? iconSize + iconGap : 0

    function popupIconFilledAt(index: int): bool {
        return index >= 0 && index < popupIconFills.length && popupIconFills[index]
    }

    function popupIconAt(index) {
        if (!showPopupIcons || index < 0 || index >= combo.count)
            return ""
        if (popupIcons && index < popupIcons.length)
            return popupIcons[index] || ""
        return iconGlyph
    }
    signal clicked()
    implicitHeight: M3Tokens.button.height

    //HoverHandler { id: rootHover }
    property alias model: combo.model
    property alias currentIndex: combo.currentIndex
    property alias currentText: combo.currentText
    property alias currentValue: combo.currentValue

    Row {
        id: buttonRow
        anchors.fill: parent
        spacing: M3Tokens.spacing.space25

        Item {
            id: leftBtn
            visible: !root.splitMode
            width: root.height
            height: parent.height

            Rectangle {
                anchors.fill: parent
                color: M3Palette.primary
                topLeftRadius: M3Tokens.fullCorner(height)
                bottomLeftRadius: M3Tokens.fullCorner(height)

                M3PressRipple {
                    sourceItem: leftArea
                    pressed: leftArea.pressed
                    rippleColor: M3Palette.onPrimary
                }

                topRightRadius: leftHover.hovered && root.currentIndex > 0 ? M3Tokens.shape.small : M3Tokens.shape.extraSmall
                bottomRightRadius: leftHover.hovered && root.currentIndex > 0 ? M3Tokens.shape.small : M3Tokens.shape.extraSmall
                Behavior on topRightRadius {
                    NumberAnimation {
                        duration: MotionTokens.expressive.defaultSpatial.duration
                        easing.type: Easing.BezierSpline
                        easing.bezierCurve: MotionTokens.expressive.defaultSpatial.curve
                    }
                }

                Behavior on bottomRightRadius {
                    NumberAnimation {
                        duration: MotionTokens.expressive.defaultSpatial.duration
                        easing.type: Easing.BezierSpline
                        easing.bezierCurve: MotionTokens.expressive.defaultSpatial.curve
                    }
                }
            }

            Text {
                anchors.centerIn: parent
                text: ""
                color: M3Palette.onPrimary
                font.family: M3Typography.materialSymbolsRounded
                font.pixelSize: root.iconSize
            }

            MouseArea {
                id: leftArea
                anchors.fill: parent
                hoverEnabled: true
                //cursorShape: Qt.PointingHandCursor
                onClicked: combo.decrementCurrentIndex()
            }
            HoverHandler {
                id: leftHover
            }
        }

        ComboBox {
            id: combo
            implicitWidth: Math.max(37, textMetrics.advanceWidth + leftPadding + rightPadding + root.labelIconWidth)
            implicitHeight: parent.height
            model: ["1×", "2×", "3×", "4×", "100×", "1000×", "100000×", "10000000×"]
            leftPadding: M3Tokens.spacing.space150
            rightPadding: root.splitMode ? M3Tokens.spacing.space125 : leftPadding
            focusPolicy: root.splitMode ? Qt.NoFocus : Qt.StrongFocus

            Behavior on implicitWidth {
                NumberAnimation {
                    duration: MotionTokens.expressive.fastSpatial.duration
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: MotionTokens.expressive.fastSpatial.curve
                }
            }


            TextMetrics {
                id: textMetrics
                font: currTextItem.font
                text: combo.displayText
            }

            property int previousIndex: -1
            property int direction: 1

            Component.onCompleted: {
                previousIndex = currentIndex
                contentContainer.currText = textAt(currentIndex)
            }

            onCurrentIndexChanged: {
                if (currentIndex === previousIndex) return;

                if (previousIndex < 0) {
                    previousIndex = currentIndex;
                    contentContainer.currText = textAt(currentIndex);
                    return;
                }

                direction = currentIndex > previousIndex ? 1 : -1;

                contentContainer.prevText = textAt(previousIndex);
                contentContainer.currText = textAt(currentIndex);
                previousIndex = currentIndex;

                contentContainer.startAnim();
            }

            indicator: Item {}

            background: Rectangle {
                radius: comboHover.hovered ? M3Tokens.shape.small : M3Tokens.shape.extraSmall
                topLeftRadius: root.splitMode ? M3Tokens.fullCorner(height) : radius
                bottomLeftRadius: root.splitMode ? M3Tokens.fullCorner(height) : radius
                color: M3Palette.primary

                M3PressRipple {
                    sourceItem: root.splitMode ? labelAction : combo
                    pressed: root.splitMode ? labelAction.pressed : combo.pressed
                    rippleColor: M3Palette.onPrimary
                }

                Behavior on radius {
                    NumberAnimation {
                        duration: MotionTokens.expressive.defaultSpatial.duration
                        easing.type: Easing.BezierSpline
                        easing.bezierCurve: MotionTokens.expressive.defaultSpatial.curve
                    }
                }
            }

            contentItem: Item {
                id: contentContainer
                clip: true

                property alias prevText: prevTextItem.text
                property alias currText: currTextItem.text
                function startAnim() { switchAnim.restart() }

                M3Symbol {
                    visible: root.labelIconWidth > 0
                    width: root.iconSize
                    height: parent.height
                    text: root.labelIconGlyph
                    font.pixelSize: root.iconSize
                    filled: root.showPopupIcons ? root.popupIconFilledAt(combo.currentIndex) : root.iconFilled
                    color: M3Palette.onPrimary
                    verticalAlignment: Text.AlignVCenter
                    horizontalAlignment: Text.AlignHCenter
                }

                Text {
                    id: prevTextItem
                    x: root.labelIconWidth
                    width: Math.max(0, parent.width - x)
                    height: parent.height
                    font: root.labelStyle.font
                    color: M3Palette.onPrimary
                    verticalAlignment: Text.AlignVCenter
                    horizontalAlignment: root.splitMode ? Text.AlignLeft : Text.AlignHCenter
                    opacity: 0
                }

                Text {
                    id: currTextItem
                    x: root.labelIconWidth
                    width: Math.max(0, parent.width - x)
                    height: parent.height
                    text: combo.displayText
                    font: root.labelStyle.font
                    color: M3Palette.onPrimary
                    verticalAlignment: Text.AlignVCenter
                    horizontalAlignment: root.splitMode ? Text.AlignLeft : Text.AlignHCenter
                }

                ParallelAnimation {
                    id: switchAnim
                    property real shift: 12

                    NumberAnimation {
                        target: prevTextItem
                        property: "y"
                        from: 0
                        to: -switchAnim.shift * combo.direction
                        duration: MotionTokens.expressive.fastSpatial.duration
                        easing.type: Easing.BezierSpline
                        easing.bezierCurve: MotionTokens.expressive.fastSpatial.curve
                    }

                    NumberAnimation {
                        target: prevTextItem
                        property: "opacity"
                        from: 1
                        to: 0
                        duration: MotionTokens.standard.fastEffects.duration
                        easing.type: Easing.BezierSpline
                        easing.bezierCurve: MotionTokens.standard.fastEffects.curve
                    }

                    NumberAnimation {
                        target: currTextItem
                        property: "y"
                        from: switchAnim.shift * combo.direction
                        to: 0
                        duration: MotionTokens.expressive.fastSpatial.duration
                        easing.type: Easing.BezierSpline
                        easing.bezierCurve: MotionTokens.expressive.fastSpatial.curve
                    }

                    NumberAnimation {
                        target: currTextItem
                        property: "opacity"
                        from: 0
                        to: 1
                        duration: MotionTokens.standard.fastEffects.duration
                        easing.type: Easing.BezierSpline
                        easing.bezierCurve: MotionTokens.standard.fastEffects.curve
                    }
                }
            }

            popup: Popup {
                id: customPopup
                parent: root.splitMode ? root : combo
                closePolicy: Popup.CloseOnEscape | (root.splitMode
                            ? Popup.CloseOnPressOutsideParent : Popup.CloseOnPressOutside)
                y: combo.height + M3Tokens.spacing.space50
                x: (root.splitMode ? root.width : combo.width + buttonRow.spacing + rightBtn.width) - width
                width: Math.max(root.width, 103, widestText + leftPadding + rightPadding + 2 * rowHorizontalPadding)

                readonly property real iconLabelGap: M3Tokens.spacing.space100
                readonly property real rowHorizontalPadding: M3Tokens.spacing.space150
                property real widestText: 0
                property bool expanded: false

                onAboutToShow: {
                    expanded = true
                    let widest = 0
                    for (let i = 0; i < combo.count; ++i) {
                        const textWidth = popupFontMetrics.advanceWidth(combo.textAt(i))
                        const iconWidth = root.popupIconAt(i).length > 0 ? root.iconSize + customPopup.iconLabelGap : 0
                        widest = Math.max(widest, textWidth + iconWidth)
                    }
                    widestText = Math.ceil(widest)
                }
                onAboutToHide: expanded = false

                function toggleMenu() {
                    if (expanded)
                        close()
                    else
                        open()
                }

                FontMetrics {
                    id: popupFontMetrics
                    font: currTextItem.font
                }
                padding: M3Tokens.spacing.space50
                clip: false
                opacity: 0.0

                readonly property real rowHeight: root.implicitHeight
                readonly property real rowGap: M3Tokens.spacing.space50
                readonly property real fullContentHeight: combo.count * rowHeight + Math.max(0, combo.count - 1) * rowGap
                readonly property real closedScaleY: 0.65
                property real revealScaleY: closedScaleY

                implicitHeight: topPadding + fullContentHeight + bottomPadding

                enter: Transition {
                    ParallelAnimation {
                        NumberAnimation {
                            property: "opacity"
                            to: 1.0
                            duration: MotionTokens.expressive.fastEffects.duration
                            easing.type: Easing.BezierSpline
                            easing.bezierCurve: MotionTokens.expressive.fastEffects.curve
                        }
                        NumberAnimation {
                            target: customPopup
                            property: "revealScaleY"
                            to: 1.0
                            duration: MotionTokens.expressive.fastSpatial.duration
                            easing.type: Easing.BezierSpline
                            easing.bezierCurve: MotionTokens.expressive.fastSpatial.curve
                        }
                    }
                }

                exit: Transition {
                    ParallelAnimation {
                        NumberAnimation {
                            property: "opacity"
                            to: 0.0
                            duration: MotionTokens.standard.defaultEffects.duration
                            easing.type: Easing.InOutSine
                        }
                        NumberAnimation {
                            target: customPopup
                            property: "revealScaleY"
                            to: customPopup.closedScaleY
                            duration: MotionTokens.standard.defaultEffects.duration
                            easing.type: Easing.InOutSine
                        }
                    }
                }

                background: Rectangle {
                    color: M3Palette.surfaceContainer
                    radius: M3Tokens.shape.small
                    transform: Scale { yScale: customPopup.revealScaleY }
                }

                contentItem: ListView {
                    clip: false
                    implicitHeight: customPopup.fullContentHeight
                    spacing: customPopup.rowGap
                    interactive: false
                    model: combo.delegateModel
                    currentIndex: combo.highlightedIndex

                    transform: Scale {
                        // Use the popup's top edge as the pivot, above the padding
                        origin.y: -customPopup.topPadding
                        yScale: customPopup.revealScaleY
                    }
                }
            }


            delegate: ItemDelegate {
                id: itemDelegate
                width: ListView.view.width
                height: customPopup.rowHeight
                padding: 0
                horizontalPadding: customPopup.rowHorizontalPadding
                hoverEnabled: true
                highlighted: combo.highlightedIndex === index

                property bool isSelected: combo.currentIndex === index
                property bool isFirst: index === 0
                property bool isLast: index === combo.count - 1

                property color foreground: isSelected ? M3Palette.onPrimary
                                           : hovered ? M3Palette.onSecondaryContainer : M3Palette.onSurface

                Behavior on foreground {
                    ColorAnimation {
                        duration: MotionTokens.standard.defaultEffects.duration
                    }
                }

                contentItem: Item {
                    M3Symbol {
                        id: rowIcon
                        visible: text.length > 0
                        width: root.iconSize
                        height: parent.height
                        text: root.popupIconAt(index)
                        font.pixelSize: root.iconSize
                        filled: root.popupIconFilledAt(index)
                        color: itemDelegate.foreground
                        verticalAlignment: Text.AlignVCenter
                        horizontalAlignment: Text.AlignHCenter
                    }

                    Text {
                        x: rowIcon.visible ? root.iconSize + customPopup.iconLabelGap : 0
                        width: Math.max(0, parent.width - x)
                        height: parent.height
                        text: modelData
                        font: root.labelStyle.font
                        color: itemDelegate.foreground
                        horizontalAlignment: root.leftAlignPopup ? Text.AlignLeft : Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                }

                background: Rectangle {
                    color: itemDelegate.isSelected ? M3Palette.primary
                           : itemDelegate.hovered ? M3Palette.secondaryContainer : M3Palette.surfaceContainer

                    radius: M3Tokens.shape.extraSmall

                    M3PressRipple {
                        sourceItem: itemDelegate
                        pressed: itemDelegate.pressed
                        rippleColor: itemDelegate.foreground
                    }

                    Behavior on color {
                        ColorAnimation {
                            duration: MotionTokens.standard.defaultEffects.duration
                        }
                    }
                }
            }



            AbstractButton {
                id: labelAction
                anchors.fill: parent
                visible: root.splitMode
                focusPolicy: Qt.StrongFocus
                Accessible.name: combo.currentText
                onClicked: {
                    if (root.openOnLabelClick)
                        customPopup.toggleMenu()
                    else
                        root.clicked()
                }
            }

            HoverHandler { id: comboHover }
        }

        Item {
            id: rightBtn
            width: root.splitMode ? M3Tokens.button.arrowSize + 2 * M3Tokens.button.arrowPadding : root.height
            height: parent.height

            Rectangle {
                anchors.fill: parent
                color: M3Palette.primary
                readonly property bool rounded: (root.splitMode && customPopup.expanded)
                                                                || (rightHover.hovered
                                                                && (root.splitMode
                                                                || root.currentIndex
                                                                < combo.count - 1))
                radius: M3Tokens.fullCorner(height)
                topLeftRadius: rounded ? M3Tokens.shape.small : M3Tokens.shape.extraSmall
                bottomLeftRadius: rounded ? M3Tokens.shape.small : M3Tokens.shape.extraSmall

                M3PressRipple {
                    sourceItem: root.splitMode ? arrowAction : rightArea
                    pressed: root.splitMode ? arrowAction.pressed : rightArea.pressed
                    rippleColor: M3Palette.onPrimary
                }

                Behavior on topLeftRadius {
                    NumberAnimation {
                        duration: MotionTokens.expressive.defaultSpatial.duration
                        easing.type: Easing.BezierSpline
                        easing.bezierCurve: MotionTokens.expressive.defaultSpatial.curve
                    }
                }

                Behavior on bottomLeftRadius {
                    NumberAnimation {
                        duration: MotionTokens.expressive.defaultSpatial.duration
                        easing.type: Easing.BezierSpline
                        easing.bezierCurve: MotionTokens.expressive.defaultSpatial.curve
                    }
                }
            }

            Text {
                anchors.centerIn: parent
                text: root.splitMode ? "" : ""
                color: M3Palette.onPrimary
                font.family: M3Typography.materialSymbolsRounded
                font.pixelSize: root.splitMode ? M3Tokens.button.arrowSize : root.iconSize
                rotation: root.splitMode && customPopup.expanded ? 180 : 0

                Behavior on rotation {
                    NumberAnimation {
                        duration: MotionTokens.expressive.fastSpatial.duration
                        easing.type: Easing.BezierSpline
                        easing.bezierCurve: MotionTokens.expressive.fastSpatial.curve
                    }
                }
            }

            MouseArea {
                id: rightArea
                anchors.fill: parent
                visible: !root.splitMode
                hoverEnabled: true
                //cursorShape: Qt.PointingHandCursor
                onClicked: combo.incrementCurrentIndex()
            }

            AbstractButton {
                id: arrowAction
                anchors.fill: parent
                visible: root.splitMode
                focusPolicy: Qt.StrongFocus
                Accessible.name: qsTr("Options")
                onClicked: customPopup.toggleMenu()
            }

            HoverHandler {
                id: rightHover
            }
        }
    }
}

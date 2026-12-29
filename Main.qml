import QtQuick
import QtQuick.Layouts
import QtQuick.Controls.Basic
import m3

ApplicationWindow {
    id: window
    width: 1200
    height: 800
    minimumWidth: 200
    minimumHeight: 250
    visible: true
    title: qsTr("Hello World")
    color: M3Palette.surface
    font.family: M3Typography.family

    header: Rectangle {
        implicitHeight: M3Tokens.spacing.space800
        color: M3Palette.surfaceContainer

        Flickable {
            id: toolbarView
            anchors.fill: parent
            contentWidth: toolbarRow.width + 2 * M3Tokens.spacing.space200
            contentHeight: height
            flickableDirection: Flickable.HorizontalFlick
            boundsBehavior: Flickable.StopAtBounds
            interactive: contentWidth > width
            clip: true

            RowLayout {
                id: toolbarRow
                x: Math.max(M3Tokens.spacing.space200, (toolbarView.width - width) / 2)
                y: (toolbarView.height - height) / 2
                spacing: M3Tokens.spacing.space150

                ButtonGroup {
                    id: colorGroup
                }

                Repeater {
                    model: ["#FFB3B6", "#FFB869", "#97CBFF", "#F7ADFD", "#A0D57B", "#8BD8C1", "#6750A4"]

                    delegate: Button {
                        id: colorBtn
                        width: 39
                        height: 39
                        Layout.preferredWidth: 39
                        Layout.preferredHeight: 39
                        Layout.alignment: Qt.AlignVCenter
                        checkable: true
                        checked: index === 0
                        ButtonGroup.group: colorGroup

                        background: Rectangle {
                            readonly property real recRadius: M3Tokens.shape.large

                            radius: colorBtn.checked ? recRadius : width / 2
                            color: modelData

                            M3PressRipple {
                                sourceItem: colorBtn
                                pressed: colorBtn.pressed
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
                        onClicked: M3Palette.seed = modelData
                    }
                }

                M3Switch {
                    Layout.alignment: Qt.AlignVCenter
                    checked: M3Palette.dark
                    onToggled: M3Palette.dark = checked
                }

                M3SelectButton {
                    id: styleSelect
                    Layout.alignment: Qt.AlignVCenter

                    readonly property var styleOptions: [
                        { label: "Rain", value: M3Palette.Rainbow },
                        { label: "Vibr", value: M3Palette.Vibrant },
                        { label: "Expr", value: M3Palette.Expressive },
                        { label: "Sprz", value: M3Palette.Spritz },
                        { label: "Frui", value: M3Palette.FruitSalad },
                        { label: "Mono", value: M3Palette.Monochromatic },
                        { label: "Tona", value: M3Palette.TonalSpot }
                    ]
                    property bool ready: false

                    model: styleOptions.map(option => option.label)
                    currentIndex: styleOptions.findIndex(option => option.value === M3Palette.style)
                    Component.onCompleted: ready = true
                    onCurrentIndexChanged: {
                        if (ready && currentIndex >= 0)
                            M3Palette.style = styleOptions[currentIndex].value
                    }
                }
            }
        }
    }

    ColumnLayout {
        anchors.centerIn: parent
        spacing: M3Tokens.spacing.space300

        RowLayout {
            Layout.alignment: Qt.AlignHCenter
            spacing: M3Tokens.spacing.space150

            M3Button {
                text: qsTr("Label")
                //checkable: true
                iconGlyph: ""
                iconFilled: false
            }

            M3Button {
                text: qsTr("Square")
                shape: M3Button.Square
                iconGlyph: ""
            }

            M3Button {
                text: qsTr("32 px")
                iconGlyph: ""
            }

            M3Button {
                text: qsTr("Favorite")
                showText: false
            }

            M3Button {
                shape: M3Button.Square
                showText: false
            }

            M3Button {
                text: qsTr("Setting")
                variant: M3Button.Reveal
            }

            M3Button {
                text: qsTr("Favorite")
                showText: false
                variant: M3Button.Reveal
            }

            M3Button {
                variant: M3Button.Transparent
                iconGlyph: ""
                checkable: true
            }
        }

        M3ButtonGroup {
            Layout.alignment: Qt.AlignHCenter
            model: [qsTr("Label 1"), qsTr("Label 2"), { text: qsTr("Label 3"), showIcon: false }]
        }

        M3StepperButton {
            Layout.alignment: Qt.AlignHCenter
        }

        M3Toolbar {
            id: demoToolbar
            Layout.alignment: Qt.AlignHCenter

            orientation: M3Toolbar.Horizontal
            colorVariant: M3Toolbar.Standard

            M3ToolbarButton {
                iconGlyph: ""
                tooltipEnabled: true
                tooltipText: qsTr("Switch orientation")
                onClicked: demoToolbar.orientation = demoToolbar.vertical
                           ? M3Toolbar.Horizontal : M3Toolbar.Vertical
            }

            M3ToolbarButton {
                iconGlyph: ""
                tooltipEnabled: true
                tooltipText: qsTr("Switch color variant")
                onClicked: demoToolbar.colorVariant = demoToolbar.colorVariant === M3Toolbar.Standard
                           ? M3Toolbar.Vibrant : M3Toolbar.Standard
            }

            M3ToolbarButton {
                checkable: true
                iconGlyph: ""
                iconFilled: checked
                tooltipEnabled: true
                tooltipText: qsTr("Show Original")
            }
        }

        M3SplitButton {
            Layout.alignment: Qt.AlignHCenter
            showIcon: true
            showPopupIcons: true
            popupIcons: ["", "", ""]
            popupIconFills: [false, false, true]
        }

        M3SelectButton {
            Layout.alignment: Qt.AlignHCenter
        }

        M3Slider {
            id: amoutSlider
            Layout.alignment: Qt.AlignHCenter
        }
        Text {
            Layout.alignment: Qt.AlignHCenter
            text: Math.round(amoutSlider.value * 100) + "%"
            color: M3Palette.onSurface
            font: M3Typography.baseline.bodyLarge.font
        }

        M3Switch {
            id: waveSwitch
            Layout.alignment: Qt.AlignHCenter
        }

        M3StepperButton {
            id: proggressStepper
            Layout.alignment: Qt.AlignHCenter

            model: ["4", "8"]
        }

        ColumnLayout {
            Layout.alignment: Qt.AlignHCenter
            spacing: M3Tokens.spacing.space100

            M3LinearProgressIndicator {
                type: waveSwitch.checked ? M3LinearProgressIndicator.Wave : M3LinearProgressIndicator.Flat
                thickness: Number(proggressStepper.currentText) || 4
                value: amoutSlider.value
            }

            M3LinearProgressIndicator {
                type: waveSwitch.checked ? M3LinearProgressIndicator.Wave : M3LinearProgressIndicator.Flat
                thickness: Number(proggressStepper.currentText) || 4
                indeterminate: true
            }
        }

        M3LoadingIndicator {
            Layout.alignment: Qt.AlignHCenter
        }
    }
}

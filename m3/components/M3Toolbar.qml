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
    property var actions: []

    readonly property bool vertical: orientation === M3Toolbar.Vertical
    readonly property color foreground: colorVariant === M3Toolbar.Vibrant
                                        ? M3Palette.onPrimaryContainer : M3Palette.onSurfaceVariant

    implicitWidth: implicitContentWidth + leftPadding + rightPadding
    implicitHeight: implicitContentHeight + topPadding + bottomPadding

    horizontalPadding: vertical ? 8 : 4
    verticalPadding: vertical ? 4 : 8

    readonly property point firstButtonCenter: Qt.point(leftPadding + 20, topPadding + 20)

    background: Rectangle {
        radius: M3Tokens.fullCorner(Math.min(width, height))
        color: root.colorVariant === M3Toolbar.Vibrant ? M3Palette.primaryContainer : M3Palette.surfaceContainer
    }

    contentItem: Grid {
        columns: root.vertical ? 1 : Math.max(1, buttons.count)
        spacing: 2

        Repeater {
            id: buttons
            model: root.actions

            delegate: Item {
                required property var modelData
                width: 40
                height: 40

                M3Button {
                    anchors.centerIn: parent
                    width: 32
                    height: 32
                    variant: M3Button.Transparent
                    foreground: root.foreground
                    showText: false
                    iconGlyph: modelData.iconGlyph
                    onClicked: {
                        if (typeof modelData.trigger === "function")
                            modelData.trigger()

                    }
                }
            }
        }
    }
}

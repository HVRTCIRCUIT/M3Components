import QtQuick
import m3

Row {
    id: root

    property var model: []
    property string iconGlyph: ""
    property bool iconFilled: false
    property bool showIcon: true

    signal clicked(int index)

    spacing: M3Tokens.spacing.space25

    Repeater {
        id: segments
        model: root.model

        delegate: M3Button {
            required property int index
            required property var modelData

            readonly property var entry: typeof modelData === "string" ? { text: modelData } : modelData
            text: entry.text ?? ""
            iconGlyph: entry.iconGlyph ?? root.iconGlyph
            iconFilled: entry.iconFilled ?? root.iconFilled
            showIcon: entry.showIcon ?? root.showIcon
            showText: entry.showText ?? true
            groupPosition: segments.count <= 1 ? M3Button.Single
                            : index === 0 ? M3Button.Leading
                            : index === segments.count - 1 ? M3Button.Trailing : M3Button.Middle
            onClicked: root.clicked(index)
        }
    }
}

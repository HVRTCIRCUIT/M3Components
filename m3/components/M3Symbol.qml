import QtQuick
import m3

Text {
    property bool filled: false

    font.family: M3Typography.materialSymbolsRounded
    font.variableAxes: ({ "FILL": filled ? 1 : 0 })
    // The distance-field renderer leaves seams inside overlapping filled contours
    font.hintingPreference: Font.PreferNoHinting
    renderType:Text.NativeRendering //filled ? Text.NativeRendering : Text.QtRendering //
}

import QtQuick

Text {
    property real corpo: 17
    font.family: "Inter"
    font.pixelSize: corpo
    font.weight: 500
    font.letterSpacing: corpo < 20 ? 0 : -0.012 * corpo
    renderType: Text.NativeRendering
    textFormat: Text.PlainText
    elide: Text.ElideRight
}

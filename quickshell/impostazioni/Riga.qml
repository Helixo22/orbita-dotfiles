import QtQuick
import qs.core
import qs.ui

// Riga con titolo, spiegazione e un controllo a destra
Item {
    id: root
    property string titolo
    property string nota
    property string d
    property bool prima: false
    default property alias controllo: destra.data
    width: parent ? parent.width : 0
    readonly property bool sotto: width - testi.x - destra.width - 24 < 150 && destra.width > 120
    height: sotto ? testi.height + destra.height + 40 : Math.max(64, testi.height + 24)
    Rectangle { visible: !root.prima; width: parent.width; height: Tema.px; color: Tema.t.filo }
    Icona { visible: root.d !== ""; anchors.verticalCenter: parent.verticalCenter; lato: 21; d: root.d; colore: Tema.t.tenue }
    Column {
        id: testi
        x: root.d !== "" ? 36 : 0
        y: root.sotto ? 14 : (parent.height - height) / 2
        width: parent.width - x - (root.sotto ? 0 : destra.width + 24)
        spacing: 2
        Testo { width: parent.width; corpo: 17; color: Tema.t.testo; text: root.titolo }
        Testo { width: parent.width; corpo: 15; font.weight: 400; color: Tema.t.tenue; text: root.nota; visible: text !== ""; wrapMode: Text.Wrap; elide: Text.ElideNone }
    }
    Row { id: destra; x: root.sotto ? testi.x : parent.width - width; y: root.sotto ? testi.y + testi.height + 12 : (parent.height - height) / 2; spacing: 10 }
}

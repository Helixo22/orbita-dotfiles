import QtQuick
import qs.core
import qs.ui

// Struttura comune a ricerca, appunti ed emoji: campo in alto, risultati sotto
Item {
    id: root
    property alias testo: campo.text
    property string suggerimento: "Search"
    property string nota                    // a destra del campo
    property string d: Icone.cerca
    readonly property bool stretta: width < 500
    default property alias contenuto: sotto.data
    signal conferma()
    signal sposta(int dx, int dy)
    signal elimina()
    function pronto() { campo.text = ""; campo.forceActiveFocus(); }
    Component.onCompleted: campo.forceActiveFocus()

    Icona { x: root.stretta ? 24 : 30; y: root.stretta ? 30 : 28; lato: root.stretta ? 22 : 26; d: root.d }
    TextInput {
        id: campo
        x: root.stretta ? 60 : 74; width: parent.width - x - 24 - (nt.visible ? nt.width + 16 : 0); height: 82
        focus: true
        verticalAlignment: TextInput.AlignVCenter
        font { family: "Inter"; pixelSize: root.stretta ? 21 : 26; weight: 500; letterSpacing: -.2 }
        color: Tema.i.testo
        selectionColor: Tema.i.accento; selectedTextColor: Tema.i.suAccento
        clip: true; selectByMouse: true
        renderType: TextInput.NativeRendering
        Accessible.name: root.suggerimento
        Keys.onPressed: e => {
            e.accepted = true;
            if (e.key === Qt.Key_Down || e.key === Qt.Key_Tab) root.sposta(0, 1);
            else if (e.key === Qt.Key_Up || e.key === Qt.Key_Backtab) root.sposta(0, -1);
            else if (e.key === Qt.Key_PageDown) root.sposta(0, 6);
            else if (e.key === Qt.Key_PageUp) root.sposta(0, -6);
            else if (e.key === Qt.Key_Right && campo.cursorPosition === campo.length) root.sposta(1, 0);
            else if (e.key === Qt.Key_Left && campo.length === 0) root.sposta(-1, 0);
            else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) root.conferma();
            else if (e.key === Qt.Key_Delete && campo.cursorPosition === campo.length) root.elimina();
            else e.accepted = false;
        }
        Testo { anchors.fill: parent; verticalAlignment: Text.AlignVCenter; corpo: root.stretta ? 21 : 26; color: Tema.i.tenue; text: root.suggerimento; visible: campo.length === 0 }
    }
    Testo { id: nt; visible: text !== ""; anchors.right: parent.right; anchors.rightMargin: 30; height: 82; width: Math.min(implicitWidth, 280); verticalAlignment: Text.AlignVCenter; corpo: 16; color: Tema.i.tenue; text: root.nota }
    Rectangle { y: 82; width: parent.width; height: Tema.px; color: Tema.i.filo }
    Item { id: sotto; x: 14; y: 97; width: parent.width - 28; height: parent.height - 111; clip: true }
}

import QtQuick
import QtQuick.Controls.Basic
import Quickshell
import Quickshell.Io
import qs.core
import qs.ui

Item {
    id: root
    property var note: []
    property int scelta: 0
    property bool lato: false
    property bool caricando: false

    function mostra(i) { scelta = Math.max(0, Math.min(note.length - 1, i)); caricando = true; area.text = note[scelta]?.testo ?? ""; caricando = false; area.forceActiveFocus(); area.cursorPosition = area.length; }
    function aggiorna() { if (!note[scelta] || note[scelta].testo === area.text) return; const c = note.slice(); c[scelta] = { testo: area.text, data: Date.now() }; note = c; }
    function scrivi() { file.setText(JSON.stringify(note.filter(n => n.testo.trim()))); }
    function nuova() { aggiorna(); note = [{ testo: "", data: Date.now() }].concat(note.filter(n => n.testo.trim())); mostra(0); }
    function togli(i) { aggiorna(); const c = note.slice(); c.splice(i, 1); note = c.length ? c : [{ testo: "", data: Date.now() }]; mostra(Math.min(i, note.length - 1)); scrivi(); }

    Component.onDestruction: if (attesa.running) { aggiorna(); scrivi(); }
    FileView {
        id: file
        property bool pronto: false
        path: Quickshell.env("HOME") + "/.local/share/orbita/note.json"
        printErrors: false
        blockWrites: true
        onLoaded: {
            if (pronto) return;
            pronto = true;
            try { root.note = JSON.parse(text()); } catch (e) { root.note = []; }
            if (root.note.length) root.mostra(0); else root.nuova();
        }
        onLoadFailed: if (!pronto) { pronto = true; root.nuova(); }
    }
    Timer { id: attesa; interval: 600; onTriggered: { root.aggiorna(); root.scrivi(); } }

    Item {
        width: root.lato ? root.width : 270; height: root.lato ? 300 : parent.height
        Testo { x: 28; y: 28; corpo: 26; font.weight: 600; color: Tema.i.testo; text: "Notes" }
        TastoIcona { anchors.right: parent.right; anchors.rightMargin: 14; y: 20; nome: "New note"; d: Icone.piu; lato: 20; raggio: 14; onClic: root.nuova() }
        Elenco {
            x: 14; y: 84; width: parent.width - 28; height: parent.height - 98
            spacing: 4
            highlight: null
            model: root.note
            delegate: Tasto {
                id: r
                required property var modelData
                required property int index
                width: ListView.view.width; height: 60; raggio: 18
                base: index === root.scelta ? Tema.i.scelto : "transparent"
                nome: titolo.text
                onClic: { root.aggiorna(); root.mostra(index); }
                Column {
                    x: 14; width: parent.width - 28 - (cest.visible ? 34 : 0); anchors.verticalCenter: parent.verticalCenter; spacing: 1
                    Testo { id: titolo; width: parent.width; font.weight: 600; color: Tema.i.testo; text: r.modelData.testo.trim().split("\n")[0] || "New note" }
                    Testo { width: parent.width; corpo: 15; color: Tema.i.tenue; text: Sistema.lingua.toString(new Date(r.modelData.data), "d MMM, HH:mm") }
                }
                TastoIcona { id: cest; visible: r.index === root.scelta; anchors { right: parent.right; rightMargin: 10; verticalCenter: parent.verticalCenter } width: 34; height: 34; raggio: 11; lato: 17; nome: "Delete note"; d: Icone.cestino; onClic: root.togli(r.index) }
            }
        }
    }
    Rectangle { x: root.lato ? 0 : 270; y: root.lato ? 300 : 0; width: root.lato ? parent.width : Tema.px; height: root.lato ? Tema.px : parent.height; color: Tema.i.filo }
    ScrollView {
        x: root.lato ? 0 : 271; y: root.lato ? 301 : 0; width: parent.width - x; height: parent.height - y
        ScrollBar.horizontal.policy: ScrollBar.AlwaysOff
        TextArea {
            id: area
            padding: root.lato ? 24 : 30; topPadding: root.lato ? 20 : 28
            wrapMode: TextEdit.Wrap
            textFormat: TextEdit.PlainText
            placeholderText: "Write here. It saves by itself."
            placeholderTextColor: Tema.i.tenue
            color: Tema.i.testo
            selectionColor: Tema.i.accento; selectedTextColor: Tema.i.suAccento
            font { family: "Inter"; pixelSize: 18; weight: 500 }
            background: null
            onTextChanged: if (!root.caricando) attesa.restart()
            Keys.onPressed: e => { if (e.key === Qt.Key_N && (e.modifiers & Qt.ControlModifier)) { root.nuova(); e.accepted = true; } }
        }
    }
}

import QtQuick
import Quickshell
import Quickshell.Io
import qs.core
import qs.ui

Ricerca {
    id: root
    suggerimento: "Search clipboard"
    d: Icone.appunti
    property var voci: []
    property bool letto: false
    property bool miniature: false
    readonly property string dir: Quickshell.env("XDG_RUNTIME_DIR") + "/orbita-appunti"
    readonly property var trovati: { const q = testo.toLowerCase().trim(); return q ? voci.filter(v => v.testo.toLowerCase().includes(q)) : voci; }
    onTestoChanged: lista.currentIndex = 0
    onSposta: (dx, dy) => lista.sposta(dy)
    onConferma: usa(trovati[lista.currentIndex])
    onElimina: togli(trovati[lista.currentIndex])
    function usa(v) { if (!v) return; Sistema.script("orbita-appunti", ["copia", v.id]); Stato.chiudi(); }
    function togli(v) { if (!v) return; const i = lista.currentIndex; Sistema.script("orbita-appunti", ["elimina", v.id]); voci = voci.filter(x => x.id !== v.id); lista.currentIndex = Math.max(0, Math.min(i, trovati.length - 1)); }

    Process {
        command: ["cliphist", "list"]; running: true
        stdout: StdioCollector {
            onStreamFinished: {
                root.voci = text.split("\n").filter(r => r).slice(0, 300).map(r => {
                    const t = r.indexOf("\t"), c = r.slice(t + 1), m = c.match(/^\[\[ binary data (.+?) (\w+) (\d+x\d+) \]\]$/);
                    return { id: r.slice(0, t), testo: m ? "Image " + m[3].replace("x", " × ") : c.trim(), nota: m ? m[1] : "", img: !!m };
                });
                root.letto = true;
                const im = root.voci.filter(v => v.img).slice(0, 24).map(v => v.id);
                if (im.length) { mini.command = [Sistema.bin + "/orbita-appunti", "miniature"].concat(im); mini.running = true; }
            }
        }
    }
    Process { id: mini; onExited: root.miniature = true }
    Testo { anchors.centerIn: parent; visible: root.letto && root.trovati.length === 0; color: Tema.i.tenue; text: root.voci.length ? "No results" : "What you copy shows up here" }
    Elenco {
        id: lista
        anchors.fill: parent
        model: root.trovati
        delegate: Tasto {
            id: r
            required property var modelData
            width: ListView.view.width; height: root.stretta && !modelData.img && modelData.testo.length > 34 ? 72 : 56; raggio: 18
            activeFocusOnTab: false
            nome: modelData.testo
            onClic: root.usa(modelData)
            Foto { visible: r.modelData.img; x: 18; anchors.verticalCenter: parent.verticalCenter; width: 62; height: 40; radius: 11; d: Icone.immagine; src: r.modelData.img && root.miniature ? "file://" + root.dir + "/" + r.modelData.id + ".png" : "" }
            Testo { x: r.modelData.img ? 98 : 18; width: parent.width - x - (nota.visible ? 130 : 18); anchors.verticalCenter: parent.verticalCenter; corpo: root.stretta ? 16 : 18; wrapMode: root.stretta ? Text.Wrap : Text.NoWrap; maximumLineCount: root.stretta ? 2 : 1; color: Tema.i.testo; text: r.modelData.testo }
            Testo { id: nota; visible: text !== ""; anchors { right: parent.right; rightMargin: 18; verticalCenter: parent.verticalCenter } corpo: 16; color: Tema.i.tenue; text: r.modelData.nota }
        }
    }
}

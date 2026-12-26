import QtQuick
import Quickshell.Io
import qs.core
import qs.ui

Ricerca {
    id: root
    suggerimento: "Search emoji"
    nota: stretta ? "" : trovati[griglia.currentIndex]?.[1] ?? ""
    d: Icone.faccina
    property var tutte: []
    property var trovati: []
    function filtra() {
        const q = testo.toLowerCase().trim(), u = Opz.usi || {};
        if (q) trovati = tutte.filter(e => q.split(/\s+/).every(p => e[1].includes(p) || e[2].includes(p)));
        else trovati = tutte.filter(e => u["e:" + e[0]]).sort((a, b) => u["e:" + b[0]] - u["e:" + a[0]]).slice(0, 20).concat(tutte);
        griglia.currentIndex = 0;
    }
    onTestoChanged: filtra()
    onSposta: (dx, dy) => { if (trovati.length) griglia.currentIndex = Math.max(0, Math.min(griglia.count - 1, griglia.currentIndex + dx + dy * griglia.colonne)); }
    onConferma: usa(trovati[griglia.currentIndex])
    function usa(e) {
        if (!e) return;
        Sistema.esegui(["wl-copy", "--", e[0]]);
        Stato.chiudi();
        const u = Object.assign({}, Opz.usi); u["e:" + e[0]] = (u["e:" + e[0]] || 0) + 1; Opz.usi = u;
    }
    FileView { path: Qt.resolvedUrl("../assets/emoji.json").toString().replace("file://", ""); onLoaded: { root.tutte = JSON.parse(text()); root.filtra(); } }
    GridView {
        id: griglia
        anchors.fill: parent
        readonly property int colonne: root.stretta ? 6 : 10
        cellWidth: Math.floor(width / colonne); cellHeight: 66
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        highlightMoveDuration: Tema.anima ? 120 : 0
        highlight: Rectangle { radius: 18; color: Tema.i.scelto }
        model: root.trovati
        delegate: Tasto {
            id: em
            required property var modelData
            width: griglia.cellWidth; height: griglia.cellHeight; raggio: 18
            activeFocusOnTab: false
            nome: modelData[1]
            onClic: root.usa(modelData)
            Text { anchors.centerIn: parent; text: em.modelData[0]; font { family: "Noto Color Emoji"; pixelSize: 32 } }
        }
    }
    Testo { anchors.centerIn: parent; visible: root.tutte.length > 0 && root.trovati.length === 0; color: Tema.i.tenue; text: "No emoji with that name" }
}

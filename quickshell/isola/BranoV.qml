import QtQuick
import qs.core
import qs.ui

// Musica nella sidebar: la copertina in alto sfuma verso il titolo
Item {
    id: root
    readonly property real sotto: height - 152
    Component.onCompleted: Media.osservatori++
    Component.onDestruction: Media.osservatori--
    Sfuma { verticale: true; lunga: root.sotto + 24 }
    Testo { x: 20; y: root.sotto; width: 224; corpo: 19; font.weight: 600; color: Tema.i.testo; text: Media.titolo }
    Testo { x: 20; y: root.sotto + 26; width: 224; corpo: 15; color: Tema.i.tenue; text: Media.artista }
    Cursore { x: 20; y: root.sotto + 52; width: 224; nome: "Track position"; pieno: Tema.i.accento; valore: Media.avanzamento; attivo: Media.durata > 0; onMosso: v => Media.vai(v) }
    Trasporto { y: root.sotto + 84; anchors.horizontalCenter: parent.horizontalCenter; spacing: 14; lato: 22 }
}

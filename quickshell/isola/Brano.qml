import QtQuick
import qs.core
import qs.ui

// Musica dalla barra: la copertina a sinistra sfuma nel pannello
Item {
    id: root
    readonly property real a: 222
    readonly property real l: width - a - 24
    Component.onCompleted: Media.osservatori++
    Component.onDestruction: Media.osservatori--
    Sfuma { lunga: 236 }
    Testo { x: root.a; y: 22; width: root.l; corpo: 20; font.weight: 600; color: Tema.i.testo; text: Media.titolo }
    Testo { x: root.a; y: 49; width: root.l; corpo: 15; color: Tema.i.tenue; text: Media.artista }
    Cursore { x: root.a; y: 77; width: root.l; nome: "Track position"; pieno: Tema.i.accento; valore: Media.avanzamento; attivo: Media.durata > 0; onMosso: v => Media.vai(v) }
    Trasporto { x: root.a + (root.l - width) / 2; y: 110; spacing: 14; lato: 20 }
}

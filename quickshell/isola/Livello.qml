import QtQuick
import qs.core
import qs.ui

// Volume, microfono e luminosità: le stesse barre piene del pannello
Column {
    leftPadding: 16; topPadding: 16; spacing: 6
    Component.onCompleted: Luce.prepara()
    CursorePieno { percento: true; nome: "Volume"; d: Suono.icona; valore: Suono.muto ? 0 : Suono.volume; onMosso: v => Suono.imposta(v); onTocco: Suono.alternaMuto() }
    CursorePieno { percento: true; nome: "Microphone"; d: Icone.microfono; valore: Suono.ingresso?.audio?.muted ? 0 : Suono.microfono; onMosso: v => Suono.impostaMic(v); onTocco: { if (Suono.ingresso?.audio) Suono.ingresso.audio.muted = !Suono.ingresso.audio.muted; } }
    CursorePieno { percento: true; nome: "Brightness"; d: Icone.sole; attivo: Luce.disponibile; valore: Luce.valore; onMosso: v => Luce.imposta(v) }
}

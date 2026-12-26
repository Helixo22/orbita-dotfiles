import QtQuick
import qs.core
import qs.ui

Row {
    spacing: 12
    leftPadding: 14; topPadding: 14
    Component.onCompleted: Luce.prepara()
    CursorePieno { verticale: true; nome: "Volume"; d: Icone.volume; valore: Suono.muto ? 0 : Suono.volume; onMosso: v => Suono.imposta(v) }
    CursorePieno { verticale: true; nome: "Microphone"; d: Icone.microfono; valore: Suono.ingresso?.audio?.muted ? 0 : Suono.microfono; onMosso: v => Suono.impostaMic(v) }
    CursorePieno { verticale: true; nome: "Brightness"; d: Icone.sole; attivo: Luce.disponibile; valore: Luce.valore; onMosso: v => Luce.imposta(v) }
}

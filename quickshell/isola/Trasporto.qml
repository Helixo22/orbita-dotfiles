import QtQuick
import qs.core
import qs.ui

Row {
    id: root
    property real lato: 26
    spacing: 26
    TastoIcona { anchors.verticalCenter: parent.verticalCenter; nome: "Previous"; raggio: 16; d: Icone.precedente; lato: root.lato; attivo: Media.lettore?.canGoPrevious ?? false; onClic: Media.indietro() }
    TastoIcona { width: 52; height: 52; nome: "Play or pause"; raggio: 18; d: Media.suona ? Icone.pausa : Icone.play; lato: root.lato + 10; attivo: Media.lettore !== null; onClic: Media.alterna() }
    TastoIcona { anchors.verticalCenter: parent.verticalCenter; nome: "Next"; raggio: 16; d: Icone.successivo; lato: root.lato; attivo: Media.lettore?.canGoNext ?? false; onClic: Media.avanti() }
}

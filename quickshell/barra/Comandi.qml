import QtQuick
import qs.core
import qs.ui

// I comandi della barra in tre gruppi: muoversi, stato del PC, sessione.
// La puntina compare solo quando serve: a schermo intero, o se la barra è già fissata.
Grid {
    id: root
    property bool verticale: false
    property bool pieno: false
    property string monitor
    columns: verticale ? 1 : 20
    horizontalItemAlignment: Grid.AlignHCenter
    verticalItemAlignment: Grid.AlignVCenter

    component Voce: TastoIcona { width: root.verticale ? Tema.s(38) : 40; height: 38; raggio: 12; lato: 20; sopra: Tema.i.scelto; colore: hover ? Tema.i.testo : Tema.i.tenue }
    component Stacco: Item {
        width: root.verticale ? 38 : 10; height: root.verticale ? 10 : 38
    }

    Voce { nome: "Overview"; d: Icone.griglia; onClic: Stato.alterna("panoramica", root.monitor) }
    Voce { nome: "Search"; d: Icone.cerca; onClic: Stato.alterna("cerca", root.monitor) }
    Stacco {}
    Voce {
        id: avvisi
        readonly property int quanti: Avvisi.lista.length
        nome: (Opz.nonDisturbare ? "Do not disturb, " : "") + (quanti ? quanti + " notifications" : "No notifications")
        d: Opz.nonDisturbare ? Icone.luna : Icone.campana
        onClic: Stato.alterna("centro", root.monitor)
        Rectangle {
            x: Tema.s(parent.width / 2 + 2); y: Tema.s(3)
            width: Math.max(height, Tema.s(cifra.implicitWidth + 7)); height: Tema.s(17); radius: 6
            color: Tema.i.accento
            opacity: avvisi.quanti ? 1 : 0; scale: avvisi.quanti ? 1 : .6
            Behavior on opacity { enabled: Tema.anima; NumberAnimation { duration: 160 } }
            Behavior on scale { enabled: Tema.anima; NumberAnimation { duration: 220; easing.type: Easing.BezierSpline; easing.bezierCurve: Tema.morbida } }
            Testo { id: cifra; x: Tema.s((parent.width - width) / 2); y: Tema.s((parent.height - height) / 2); corpo: 12.5; font.weight: 600; font.features: ({ "tnum": 1 }); elide: Text.ElideNone; color: Tema.i.suAccento; text: avvisi.quanti > 9 ? "9+" : Math.max(1, avvisi.quanti) }
        }
    }
    Voce { nome: Sistema.rete ? "Wi-Fi, " + Sistema.rete.name : Sistema.cavo ? "Wired network" : "Network"; d: Sistema.iconaRete; onClic: Stato.apriImpostazioni("Network") }
    Voce {
        // rotella: volume su e giù
        nome: "Sound, " + Math.round(Suono.volume * 100) + "%"; d: Suono.icona
        onClic: Stato.alterna("audio", root.monitor)
        WheelHandler { onWheel: e => { Suono.imposta(Suono.volume + (e.angleDelta.y > 0 ? .05 : -.05)); Stato.mostra("volume", 1200); } }
    }
    Stacco {}
    Voce { visible: root.pieno || Opz.fissa; nome: Opz.fissa ? "Unpin from fullscreen" : "Keep visible in fullscreen"; d: Icone.puntina; colore: Opz.fissa || hover ? Tema.i.testo : Tema.i.tenue; base: Opz.fissa ? Tema.i.scelto : "transparent"; onClic: Opz.fissa = !Opz.fissa }
    Voce { nome: "Session"; d: Icone.spegni; onClic: Stato.alterna("sessione", root.monitor) }
}

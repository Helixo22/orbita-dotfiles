import QtQuick
import qs.core
import qs.ui

// Avviso del tasto volume: una striscia grande quanto l'isola, niente di più
Tasto {
    id: root
    property bool lato: false
    raggio: 17; sopra: "transparent"
    nome: "Volume " + Math.round(Suono.volume * 100) + "%"
    onClic: Stato.apri("audio")
    readonly property real v: Suono.muto ? 0 : Math.min(1, Suono.volume)
    WheelHandler { onWheel: e => Suono.imposta(Suono.volume + (e.angleDelta.y > 0 ? .05 : -.05)) }
    Icona { x: root.lato ? 14 : 18; y: root.lato ? root.height - 34 : 14; lato: 20; d: Suono.icona; colore: Suono.muto ? Tema.i.tenue : Tema.i.testo }
    Rectangle {
        x: root.lato ? 21 : 51; y: root.lato ? 42 : 21
        width: root.lato ? 6 : root.width - 51 - 58; height: root.lato ? root.height - 42 - 46 : 6
        radius: 3; color: Tema.i.pista
        Rectangle {
            id: pieno
            property real f: root.v
            Behavior on f { enabled: Tema.anima; NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }
            y: root.lato ? parent.height - height : 0
            width: root.lato ? 6 : Math.max(6, parent.width * f); height: root.lato ? Math.max(6, parent.height * f) : 6
            radius: 3; color: Tema.i.accento
        }
    }
    Testo {
        x: root.lato ? 0 : root.width - 54; y: root.lato ? 13 : 0
        width: root.lato ? 48 : 38; height: root.lato ? 20 : 48
        horizontalAlignment: root.lato ? Text.AlignHCenter : Text.AlignRight; verticalAlignment: Text.AlignVCenter
        corpo: 16; font.weight: 600; font.features: ({ "tnum": 1 }); color: Tema.i.testo; text: Math.round(root.v * 100)
    }
}

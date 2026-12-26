import QtQuick
import qs.core
import qs.ui

// Isola nella sidebar, tutta dritta: copertina con la durata (o orologio), ore, minuti, data, barrette
Item {
    id: root
    property bool musica: false
    property bool vivo: true
    property string monitor
    Tasto {
        width: 48; height: 48; sopra: "transparent"
        nome: root.musica ? "Open now playing, " + Media.app : "Open the control panel"
        onClic: Stato.alterna(root.musica ? "media" : "centro", root.monitor)
        CopertinaQuadro { visible: root.musica; x: 4; y: 4; vivo: root.vivo }
        Orologio { visible: !root.musica; x: 5; y: 5 }
    }
    Tasto {
        y: 48
        width: 48; height: parent.height - y - (root.musica ? 36 : 6); sopra: "transparent"
        nome: "Open the control panel, " + Qt.formatDateTime(Sistema.ora, "HH:mm")
        onClic: Stato.alterna("centro", root.monitor)
        component Riga: Testo { x: Tema.s((48 - width) / 2); verticalAlignment: Text.AlignVCenter; font.features: ({ "tnum": 1 }) }
        Item {
            y: Tema.s((parent.height - height) / 2)
            width: 48; height: Opz.data ? 65 : 42
            Riga { y: 0; height: 21; corpo: 20; font.weight: 600; color: Tema.i.testo; text: Qt.formatDateTime(Sistema.ora, "HH") }
            Riga { y: 21; height: 21; corpo: 20; font.weight: 600; color: Tema.i.testo; text: Qt.formatDateTime(Sistema.ora, "mm") }
            Riga { visible: Opz.data; y: 49; height: 16; corpo: 13; color: root.musica && Media.copertina !== "" ? Tema.i.suTinta : Tema.i.tenue; text: Sistema.lingua.toString(Sistema.ora, "dd/MM") }
        }
    }
    Tasto {
        visible: root.musica
        y: parent.height - 38; width: 48; height: 38; sopra: "transparent"
        nome: "Open now playing"
        onClic: Stato.alterna("media", root.monitor)
        Livelli { vivo: root.vivo; anchors.centerIn: parent }
    }
}

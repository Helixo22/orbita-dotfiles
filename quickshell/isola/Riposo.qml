import QtQuick
import qs.core
import qs.ui

// Isola compatta della barra. Mentre suona: copertina con la durata, titolo, ora e barrette.
// A riposo: orologio, ora e data. Tra un elemento e l'altro c'è sempre lo stesso spazio.
Item {
    id: root
    property bool musica: false
    property bool vivo: true
    property string monitor
    property real spazio: 14
    property real inizio: 57
    property real fine: 18
    readonly property real corpo: 16
    function menu() { Stato.alterna("centro", monitor); }
    function brano() { Stato.alterna("media", monitor); }

    // tutto apre il pannello, tranne copertina e barrette che aprono la musica
    Tasto { anchors.fill: parent; sopra: "transparent"; nome: "Open the control panel, " + ora.text + (root.musica ? ", " + Media.titolo : ""); onClic: root.menu() }
    Tasto {
        width: 46; height: 48; sopra: "transparent"
        nome: root.musica ? "Open now playing, " + Media.app : "Open the control panel"
        onClic: root.musica ? root.brano() : root.menu()
        CopertinaQuadro { visible: root.musica; x: 4; y: 4; vivo: root.vivo }
        Orologio { visible: !root.musica; x: 5; y: 5 }
    }
    Testo {
        visible: root.musica
        x: Tema.s(root.inizio); width: ora.x - x - root.spazio + 2; height: root.height
        verticalAlignment: Text.AlignVCenter; corpo: root.corpo; color: Tema.i.testo; text: Media.titolo
    }
    Testo {
        id: ora
        x: Tema.s(root.musica ? barre.x - root.spazio - width : root.inizio); height: root.height
        verticalAlignment: Text.AlignVCenter; corpo: root.corpo; font.weight: 600; font.features: ({ "tnum": 1 }); elide: Text.ElideNone
        color: Tema.i.testo; text: Qt.formatDateTime(Sistema.ora, "HH:mm")
    }
    Testo {
        visible: Opz.data && !root.musica
        x: Tema.s(ora.x + ora.width + 10); height: root.height
        verticalAlignment: Text.AlignVCenter; corpo: root.corpo; font.features: ({ "tnum": 1 }); elide: Text.ElideNone
        color: Tema.i.tenue; text: Sistema.lingua.toString(Sistema.ora, "dd/MM")
    }
    Livelli {
        id: barre
        visible: root.musica; vivo: root.vivo
        x: Tema.s(root.width - width - root.fine); y: Tema.s((root.height - height) / 2)
    }
    Tasto {
        visible: root.musica
        x: barre.x - 7; width: root.width - x; height: 48; sopra: "transparent"
        nome: "Open now playing"
        onClic: root.brano()
    }
}

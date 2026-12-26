import QtQuick
import qs.core
import qs.ui

Item {
    id: root
    property bool lato: false
    Rectangle { x: root.lato ? 18 : 20; y: 18; width: 12; height: 12; radius: 6; color: Tema.i.accento }
    Testo { visible: !root.lato; x: 44; anchors.verticalCenter: parent.verticalCenter; color: Tema.i.testo; font.weight: 600; text: "Recording" }
    Testo {
        x: root.lato ? 0 : ferma.x - width - 12
        y: root.lato ? 44 : (parent.height - height) / 2
        width: root.lato ? 48 : implicitWidth; horizontalAlignment: Text.AlignHCenter
        corpo: root.lato ? 14 : 17; color: Tema.i.testo; font.weight: 600; font.features: ({ "tnum": 1 }); text: Media.tempo(Registra.secondi)
    }
    Tasto {
        id: ferma
        x: root.lato ? 9 : parent.width - 41
        y: root.lato ? parent.height - 39 : 9
        width: 30; height: 30; raggio: 10; base: Tema.i.scelto
        nome: "Stop recording"
        onClic: Registra.ferma()
        Rectangle { anchors.centerIn: parent; width: 11; height: 11; radius: 3; color: Tema.i.testo }
    }
}

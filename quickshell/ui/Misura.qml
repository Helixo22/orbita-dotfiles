import QtQuick
import qs.core

// Una misura del PC su una riga. Il numero si colora solo quando è alta.
Row {
    id: root
    property real valore: 0
    property string testo
    property string nome
    property real soglia: .85
    spacing: 6
    Testo { corpo: 15; color: Tema.i.tenue; text: root.nome }
    Testo { corpo: 15; font.weight: 600; font.features: ({ "tnum": 1 }); color: root.valore >= root.soglia ? Tema.i.accento : Tema.i.testo; text: root.testo }
}

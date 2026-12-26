import QtQuick
import qs.core
import qs.ui

// Scheda breve della sidebar: cuffie e modalità prestazioni
Item {
    id: root
    property string d
    property string titolo
    property string nota
    property bool acceso: true
    Rectangle {
        x: 18; y: 18; width: 48; height: 48; radius: 16
        color: root.acceso ? Tema.i.accento : Tema.i.pista
        Icona { anchors.centerIn: parent; lato: 24; d: root.d; colore: root.acceso ? Tema.i.suAccento : Tema.i.testo }
    }
    Testo { x: 18; y: 80; width: 150; font.weight: 600; color: Tema.i.testo; text: root.titolo }
    Testo { x: 18; y: 103; width: 150; corpo: 15; color: Tema.i.tenue; text: root.nota; wrapMode: Text.Wrap; maximumLineCount: 2 }
}

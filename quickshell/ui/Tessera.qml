import QtQuick
import qs.core

// Quadratino neutro con icona a linea, per le voci che non hanno un'icona propria
Rectangle {
    id: root
    property string tipo: "neutra"
    property string d
    property real lato: 40
    width: lato; height: lato
    radius: lato * .3
    color: Tema.i.tessera
    Icona { anchors.centerIn: parent; d: root.d; lato: root.lato * .58; colore: Tema.i.testo }
}

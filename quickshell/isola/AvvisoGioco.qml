import QtQuick
import qs.core
import qs.ui

Item {
    Rectangle {
        x: 14; anchors.verticalCenter: parent.verticalCenter
        width: 44; height: 44; radius: 14
        color: Gioco.attivo ? Tema.i.accento : Tema.i.pista
        Icona { anchors.centerIn: parent; d: Icone.gioco; colore: Gioco.attivo ? Tema.i.suAccento : Tema.i.testo }
    }
    Column {
        x: 74; anchors.verticalCenter: parent.verticalCenter
        Testo { corpo: 18; font.weight: 600; color: Tema.i.testo; text: Gioco.attivo ? "Performance mode" : "Normal mode" }
        Testo { color: Tema.i.tenue; text: Gioco.attivo ? "Effects off, GameMode on" : "Effects and wallpaper are back" }
    }
}

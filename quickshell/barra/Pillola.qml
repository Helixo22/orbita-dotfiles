import QtQuick
import QtQuick.Effects
import qs.core

// Blocco dello stesso materiale dell'isola, ad angoli arrotondati
Rectangle {
    radius: 17   // concentrico: 12 della selezione + 5 di margine
    color: Tema.i.fondo
    border { width: 1; color: Tema.i.bordo }
    RectangularShadow { z: -1; anchors.fill: parent; visible: !Tema.gioco; radius: parent.radius; offset.y: 8; blur: 22; color: Tema.i.ombra }
}

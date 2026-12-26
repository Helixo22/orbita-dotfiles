import QtQuick
import qs.core
import qs.ui

Tasto {
    id: root
    property alias testo: t.text
    width: t.implicitWidth + 32; height: 40; raggio: 12
    base: Tema.t.scelto; sopra: Tema.t.scelto
    nome: testo
    Testo { id: t; anchors.centerIn: parent; corpo: 15; color: Tema.t.testo }
}

import QtQuick
import qs.core
import qs.ui

// Livello sottile con icona che silenzia e percentuale
Item {
    id: root
    property string d
    property string nome
    property real valore: 0
    property bool toccabile: true
    signal mosso(real v)
    signal tocco()
    width: parent ? parent.width : 0; height: 36
    Tasto { x: -7; y: 1; width: 34; height: 34; raggio: 11; attivo: root.toccabile; opacity: 1; sopra: Tema.i.scelto; nome: "Mute " + root.nome; onClic: root.tocco(); Icona { anchors.centerIn: parent; lato: 20; d: root.d; colore: Tema.i.tenue } }
    Cursore { x: 38; y: 4; width: parent.width - 38 - 64; nome: root.nome; pieno: Tema.i.accento; valore: root.valore; onMosso: v => root.mosso(v) }
    Testo { anchors.right: parent.right; height: parent.height; verticalAlignment: Text.AlignVCenter; corpo: 15; font.features: ({ "tnum": 1 }); color: Tema.i.tenue; text: Math.round(root.valore * 100) + "%" }
}

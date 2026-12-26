import QtQuick
import qs.core
import qs.ui

// Riga con cursore e valore leggibile
Riga {
    id: root
    property real valore: 0
    property string testo: Math.round(valore * 100) + "%"
    property bool attivo: true
    signal mosso(real v)
    Cursore { anchors.verticalCenter: parent.verticalCenter; width: Math.max(110, Math.min(236, root.width - 130)); nome: root.titolo; attivo: root.attivo; pista: Tema.t.pista; pieno: Tema.t.testo; valore: root.valore; onMosso: v => root.mosso(v) }
    Testo { anchors.verticalCenter: parent.verticalCenter; width: 66; horizontalAlignment: Text.AlignRight; font.features: ({ "tnum": 1 }); color: Tema.t.tenue; text: root.testo }
}

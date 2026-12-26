import QtQuick
import qs.core
import qs.ui

Item {
    id: root
    // copia: il contenuto resta leggibile durante la dissolvenza
    property var n: Avvisi.ultima
    property string titolo: ""
    property string corpo: ""
    property string img: ""
    function copia() { if (!n) return; titolo = n.summary || n.appName; corpo = n.body.replace(/<[^>]*>/g, "").replace(/\s+/g, " "); img = Avvisi.immagine(n); }
    onNChanged: { copia(); if (n) x = 0; }
    Component.onCompleted: copia()
    opacity: 1 - Math.min(1, x / (width * .8))
    Scorri { anima: Tema.anima; onVia: { const n = root.n; if (n) n.dismiss(); Stato.finisci(); } }
    MouseArea { anchors.fill: parent; onClicked: { if (root.n) root.n.dismiss(); else Stato.finisci(); } }
    Foto {
        id: f
        readonly property bool larga: proporzione > 1.2 || proporzione < .83
        x: 18; anchors.verticalCenter: parent.verticalCenter
        width: larga ? 92 : 60; height: 60; radius: 14
        src: root.img; d: Icone.pillola; ritaglia: larga
    }
    Column {
        anchors { left: f.right; leftMargin: 18; right: apri.visible ? apri.left : parent.right; rightMargin: 18; verticalCenter: parent.verticalCenter }
        spacing: 2
        Testo { width: parent.width; corpo: 18; font.weight: 600; color: Tema.i.testo; text: root.titolo }
        Testo { width: parent.width; color: Tema.i.tenue; text: root.corpo; visible: text !== "" }
    }
    Tasto {
        id: apri
        readonly property var az: Avvisi.azione(root.n)
        visible: az !== null
        anchors { right: parent.right; rightMargin: 24; verticalCenter: parent.verticalCenter }
        width: Math.min(150, et.implicitWidth + 40); height: 46; raggio: 15; base: Tema.i.scelto
        nome: et.text
        onClic: { const n = root.n; az.invoke(); if (n && !n.resident) n.dismiss(); Stato.finisci(); }
        Testo { id: et; anchors.centerIn: parent; width: Math.min(implicitWidth, 118); corpo: 16; font.weight: 600; color: Tema.i.testo; text: Avvisi.etichetta(apri.az) }
    }
}

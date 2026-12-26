import QtQuick
import qs.core
import qs.ui

// Notifica nella sidebar: scheda verticale, alta quanto serve al testo
Item {
    id: root
    // copia: il contenuto resta leggibile durante la dissolvenza
    property var n: Avvisi.ultima
    property string titolo: ""
    property string corpo: ""
    property string app: ""
    property string img: ""
    function copia() { if (!n) return; titolo = n.summary || n.appName; app = n.appName; corpo = n.body.replace(/<[^>]*>/g, "").trim(); img = Avvisi.immagine(n); }
    onNChanged: { copia(); if (n) x = 0; }
    Component.onCompleted: copia()
    readonly property bool grande: prova.status === Image.Ready && (prova.implicitWidth > prova.implicitHeight * 1.2 || prova.implicitHeight > prova.implicitWidth * 1.2)
    Binding { target: Stato; property: "altoAvviso"; value: Math.round(col.height + 28); when: root.titolo !== "" }
    Image { id: prova; visible: false; source: root.img; asynchronous: true; sourceSize: root.img.startsWith("image://icon/") ? Qt.size(128, 128) : Qt.size(0, 260) }
    opacity: 1 - Math.min(1, x / (width * .8))
    Scorri { anima: Tema.anima; onVia: { const n = root.n; if (n) n.dismiss(); Stato.finisci(); } }
    MouseArea { anchors.fill: parent; onClicked: { if (root.n) root.n.dismiss(); else Stato.finisci(); } }
    Column {
        id: col
        x: 14; y: 14; width: 220; spacing: 14
        Foto { visible: root.grande; width: 220; height: 124; radius: 18; src: root.img; d: Icone.immagine; proporzioneAlta: prova.implicitHeight > prova.implicitWidth }
        Row {
            visible: !root.grande
            spacing: 12
            Foto { width: 40; height: 40; radius: 13; src: root.img; d: Icone.pillola }
            Testo { width: 164; anchors.verticalCenter: parent.verticalCenter; corpo: 15; color: Tema.i.tenue; text: root.app }
        }
        Column {
            x: 6; width: 208; spacing: 3
            Testo { width: parent.width; font.weight: 600; color: Tema.i.testo; text: root.titolo; wrapMode: Text.Wrap; maximumLineCount: 2 }
            Testo { width: parent.width; corpo: 15; color: Tema.i.tenue; text: root.corpo; visible: text !== ""; wrapMode: Text.Wrap; maximumLineCount: 4 }
        }
        Tasto {
            id: apri
            readonly property var az: Avvisi.azione(root.n)
            property string ultimo: ""
            onAzChanged: if (az) ultimo = Avvisi.etichetta(az)
            Component.onCompleted: if (az) ultimo = Avvisi.etichetta(az)
            visible: ultimo !== ""
            width: 220; height: 44; raggio: 16; base: Tema.i.scelto
            nome: ultimo
            onClic: { const n = root.n; if (az) az.invoke(); if (n && !n.resident) n.dismiss(); Stato.finisci(); }
            Testo { anchors.centerIn: parent; width: Math.min(implicitWidth, 190); corpo: 16; font.weight: 600; color: Tema.i.testo; text: apri.ultimo }
        }
    }
}

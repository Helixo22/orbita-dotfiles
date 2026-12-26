import QtQuick
import Quickshell.Widgets
import qs.core

// Copertina del brano. Se manca mostra l'icona dell'app che sta suonando;
// se c'è, l'app resta riconoscibile nel distintivo in basso a destra.
Item {
    id: root
    property real lato: 64
    property real raggio: lato * .27
    property bool distintivo: false
    readonly property bool conFoto: Media.copertina !== "" && foto.pronta
    width: lato; height: lato
    Foto { id: foto; anchors.fill: parent; radius: root.raggio; src: Media.copertina; visible: root.conFoto || Media.icona === ""; d: Icone.nota }
    ClippingRectangle {
        anchors.fill: parent; radius: root.raggio; color: "transparent"
        visible: !root.conFoto && Media.icona !== ""
        // leggermente più grande della sagoma: gli angoli propri dell'icona non si vedono
        IconaNitida { anchors.centerIn: parent; lato: root.lato * (Media.icona.includes("/assets/app/") ? 1 : 1.12); source: Media.icona }
    }
    Rectangle {
        readonly property real m: Math.max(15, root.lato * .36)
        visible: root.distintivo && root.conFoto && Media.icona !== ""
        x: root.lato - m * .72; y: root.lato - m * .72
        width: m; height: m; radius: m * .34
        color: "#0B0E16"
        IconaNitida { anchors.centerIn: parent; lato: parent.m * .8; source: Media.icona }
    }
}

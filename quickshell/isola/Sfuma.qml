import QtQuick
import QtQuick.Effects
import Quickshell.Widgets
import qs.core
import qs.ui

// La copertina riempie un lato del pannello e sfuma nel fondo.
// Senza copertina fa lo stesso il logo dell'app che suona, in grande.
ClippingRectangle {
    id: root
    property bool verticale: false
    property real lunga: 236                 // quanto è larga (o alta) l'immagine
    readonly property bool foto: Media.copertina !== "" && img.status === Image.Ready
    anchors { fill: parent; margins: Tema.px }
    radius: 33; color: "transparent"
    Item {
        id: quadro
        width: root.verticale ? root.width : root.lunga; height: root.verticale ? root.lunga : root.height
        visible: false
        layer.enabled: true
        Rectangle { anchors.fill: parent; color: Tema.scuro ? "#1C1D22" : "#E4E7ED" }
        IconaNitida { anchors.centerIn: parent; opacity: root.foto ? 0 : 1; lato: Math.max(quadro.width, quadro.height) * 1.06; sourceSize: Qt.size(512, 512); source: Media.icona }
        Image { id: img; anchors.fill: parent; source: Media.copertina; sourceSize: Qt.size(0, 520); asynchronous: true; fillMode: Image.PreserveAspectCrop; opacity: root.foto ? 1 : 0 }
    }
    Rectangle {
        id: velo
        width: quadro.width; height: quadro.height
        visible: false
        layer.enabled: true
        gradient: Gradient {
            orientation: root.verticale ? Gradient.Vertical : Gradient.Horizontal
            GradientStop { position: 0; color: "#FF000000" }
            GradientStop { position: .42; color: "#FF000000" }
            GradientStop { position: .72; color: "#66000000" }
            GradientStop { position: 1; color: "#00000000" }
        }
    }
    MultiEffect {
        width: quadro.width; height: quadro.height
        source: quadro
        maskEnabled: true; maskSource: velo
        maskThresholdMin: .5; maskSpreadAtMin: 1
        autoPaddingEnabled: false
    }
}

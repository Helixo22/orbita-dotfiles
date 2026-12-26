import QtQuick
import Quickshell.Widgets
import qs.core

// Immagine con angoli tondi e segnaposto
ClippingRectangle {
    id: root
    property alias src: img.source
    property string d: Icone.nota
    property bool ritaglia: true
    property bool proporzioneAlta: false   // immagini strette e alte: niente riduzione in altezza
    readonly property bool pronta: img.status === Image.Ready
    readonly property real proporzione: img.implicitHeight > 0 ? img.implicitWidth / img.implicitHeight : 1
    color: img.status === Image.Ready ? "transparent" : Tema.i.scelto
    Icona { anchors.centerIn: parent; visible: img.status !== Image.Ready; d: root.d; lato: root.height * .46; colore: Tema.i.tenue }
    Image {
        id: img
        anchors.fill: parent
        asynchronous: true
        fillMode: root.ritaglia ? Image.PreserveAspectCrop : Image.PreserveAspectFit
        sourceSize: String(source).startsWith("image://icon/") ? Qt.size(root.height * 2, root.height * 2) : Qt.size(0, root.proporzioneAlta ? 0 : root.height * 2)
        opacity: status === Image.Ready ? 1 : 0
        Behavior on opacity { enabled: Tema.anima; NumberAnimation { duration: 200 } }
    }
}

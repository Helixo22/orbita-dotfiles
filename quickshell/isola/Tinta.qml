import QtQuick
import QtQuick.Effects
import qs.core

// Colori della copertina nel fondo dell'isola. Riempie la forma che la contiene, qualunque misura abbia
Item {
    id: root
    property bool attiva: false
    anchors.fill: parent
    opacity: attiva && tinta.status === Image.Ready && !Tema.gioco ? (Tema.scuro ? .34 : .28) : 0
    visible: opacity > 0
    Behavior on opacity { enabled: Tema.anima; NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
    MultiEffect {
        anchors { fill: parent; margins: -40 }
        source: tinta
        blurEnabled: true; blur: 1; blurMax: 40; saturation: .25; autoPaddingEnabled: false
    }
    Image { id: tinta; anchors { fill: parent; margins: -40 } visible: false; source: Media.copertina; sourceSize: Qt.size(120, 120); asynchronous: true; fillMode: Image.PreserveAspectCrop }
}

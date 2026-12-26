import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.core

// Sfondo statico: serve solo in modalità prestazioni, quando quello animato è fermo
PanelWindow {
    required property var modelData
    screen: modelData
    visible: Gioco.attivo
    color: "#0A101F"
    anchors { top: true; bottom: true; left: true; right: true }
    exclusiveZone: Tema.ignora
    mask: Region {}
    WlrLayershell.namespace: "orbita-sfondo"
    WlrLayershell.layer: WlrLayer.Background
    Image { anchors.fill: parent; source: Gioco.attivo ? Tema.sfondo("") : ""; fillMode: Image.PreserveAspectCrop; asynchronous: true; sourceSize.height: parent.height }
}

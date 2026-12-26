import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.core

// Superficie trasparente sotto l'isola aperta: un clic fuori la chiude
PanelWindow {
    required property var modelData
    screen: modelData
    visible: Stato.aperto !== "" && Stato.aperto !== "panoramica"
    color: "transparent"
    anchors { top: true; bottom: true; left: true; right: true }
    exclusiveZone: Tema.ignora
    WlrLayershell.namespace: "orbita-fuori"
    WlrLayershell.layer: WlrLayer.Top
    MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons; onPressed: Stato.chiudi() }
}

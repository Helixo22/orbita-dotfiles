import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.core

// Attenua lo schermo poco prima del blocco automatico
PanelWindow {
    id: win
    required property var modelData
    screen: modelData
    visible: Stato.velo || v.opacity > 0
    color: "transparent"
    anchors { top: true; bottom: true; left: true; right: true }
    exclusiveZone: Tema.ignora
    mask: Region {}
    WlrLayershell.namespace: "orbita-velo"
    WlrLayershell.layer: WlrLayer.Overlay
    Rectangle { id: v; anchors.fill: parent; color: "black"; opacity: Stato.velo ? .6 : 0; Behavior on opacity { id: bo; NumberAnimation { duration: bo.targetValue > .1 ? 1200 : 180 } } }
}

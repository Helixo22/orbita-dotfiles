import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.core

// Bordo sensibile a schermo intero: il mouse lì richiama barra e isola.
// Assente in modalità prestazioni, per non disturbare i giochi.
PanelWindow {
    id: win
    required property var modelData
    readonly property bool lato: modelData.height > modelData.width
    screen: modelData
    visible: Stato.barra && !Opz.fissa && !Gioco.attivo && Sistema.pieno(modelData.name)
    color: "transparent"
    anchors { top: true; left: true; right: !lato; bottom: lato }
    implicitWidth: 3; implicitHeight: 3
    exclusiveZone: Tema.ignora
    WlrLayershell.namespace: "orbita-bordo"
    WlrLayershell.layer: WlrLayer.Overlay
    onVisibleChanged: if (!visible) Stato.copri(modelData.name)
    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.NoButton
        onContainsMouseChanged: if (containsMouse) sosta.restart(); else sosta.stop()
    }
    Timer { id: sosta; interval: 110; onTriggered: Stato.svela(win.modelData.name) }
}

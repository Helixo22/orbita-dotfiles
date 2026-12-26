import QtQuick
import qs.core

// Contenuto dell'isola a misura fissa: entra in dissolvenza mentre l'isola cambia forma
Item {
    id: root
    property bool attiva: false
    property bool tieni: false       // resta in memoria dopo la prima apertura
    property bool usata: false
    default property Component corpo
    anchors.horizontalCenter: parent ? parent.horizontalCenter : undefined
    opacity: 0
    visible: opacity > 0 || attiva
    enabled: attiva

    function passa() {
        entra.stop(); esci.stop();
        if (attiva) usata = true;
        if (!Tema.anima) { opacity = attiva ? 1 : 0; sposta.y = 0; }
        else if (attiva) entra.start();
        else esci.start();
    }
    // i pannelli pesanti si preparano a shell ferma, così la prima apertura è fluida
    Timer { running: root.tieni && !root.usata; interval: 2500; onTriggered: root.usata = true }
    onAttivaChanged: passa()
    Component.onCompleted: if (attiva) { usata = true; opacity = 1; }

    transform: Translate { id: sposta }
    SequentialAnimation {
        id: entra
        ScriptAction { script: if (root.opacity < .02) sposta.y = -8 }   // se stava ancora uscendo riparte da dov'è
        PauseAnimation { duration: root.opacity > .02 ? 0 : 110 }
        ParallelAnimation {
            NumberAnimation { target: root; property: "opacity"; to: 1; duration: 220; easing.type: Easing.OutCubic }
            NumberAnimation { target: sposta; property: "y"; to: 0; duration: 340; easing.type: Easing.BezierSpline; easing.bezierCurve: Tema.morbida }
        }
    }
    NumberAnimation { id: esci; target: root; property: "opacity"; to: 0; duration: 90; easing.type: Easing.OutCubic }
    Loader {
        anchors.fill: parent
        focus: true
        asynchronous: !root.attiva
        active: root.visible || (root.tieni && root.usata)
        sourceComponent: root.corpo
    }
}

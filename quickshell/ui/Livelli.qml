import QtQuick
import qs.core

// Le quattro barrette della musica. Un solo timer a 20 Hz invece di quattro
// animazioni alla frequenza del monitor: stessa resa, molti meno frame.
Row {
    id: root
    property bool vivo: true
    property bool attivo: vivo && Media.suona && Tema.anima && visible
    property real fase: 0
    readonly property var alte: [11, 18, 8, 14]
    readonly property var ritmo: [.52, .38, .6, .45]
    height: 20
    // larghezze e altezze in pixel interi e pari: barre sempre nitide e centrate
    readonly property real larga: Math.max(2, Math.round(3 * Tema.scala)) / Tema.scala
    function alta(h) { return Math.max(4, 2 * Math.round(h * Tema.scala / 2)) / Tema.scala; }
    spacing: larga
    Repeater {
        model: 4
        Rectangle {
            required property int index
            readonly property real onda: .725 + .275 * Math.sin(Math.PI * root.fase / root.ritmo[index] + index * 1.7)
            anchors.verticalCenter: parent.verticalCenter
            width: root.larga; radius: width / 2
            height: root.alta(Media.suona ? root.alte[index] * (root.attivo ? onda : 1) : 4)
            color: Tema.i.accento
        }
    }
    Timer { interval: 50; repeat: true; running: root.attivo; onTriggered: root.fase += .05 }
}

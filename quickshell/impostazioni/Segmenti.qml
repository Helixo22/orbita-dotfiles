import QtQuick
import qs.core
import qs.ui

// Scelta tra poche opzioni, con l'indicatore che scorre
Rectangle {
    id: root
    property var voci: []
    property int scelta: 0
    signal scelto(int i)
    readonly property real passo: 84
    width: voci.length * passo + 8; height: 42; radius: 12
    color: Tema.t.fondino
    Rectangle {
        x: 4 + root.scelta * root.passo; y: 4; width: root.passo; height: 34; radius: 8
        visible: root.scelta >= 0
        color: Tema.t.testo
        Behavior on x { enabled: Tema.anima; NumberAnimation { duration: 240; easing.type: Easing.BezierSpline; easing.bezierCurve: Tema.morbida } }
    }
    Row {
        x: 4; y: 4
        Repeater {
            model: root.voci
            Tasto {
                id: s
                required property string modelData
                required property int index
                width: root.passo; height: 34; raggio: 8; sopra: index === root.scelta ? "transparent" : Tema.t.scelto
                nome: modelData
                onClic: root.scelto(index)
                Testo { anchors.centerIn: parent; corpo: 15; color: s.index === root.scelta ? Tema.t.inverso : Tema.t.tenue; text: s.modelData; Behavior on color { enabled: Tema.anima; ColorAnimation { duration: 160 } } }
            }
        }
    }
}

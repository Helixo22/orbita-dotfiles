import QtQuick
import qs.core

Tasto {
    id: root
    property bool acceso: false
    implicitWidth: 52
    implicitHeight: 30
    raggio: 10
    base: acceso ? Tema.t.testo : Tema.t.pista
    sopra: "transparent"
    Accessible.role: Accessible.CheckBox
    Accessible.checked: acceso
    Rectangle {
        y: 4; width: 22; height: 22; radius: 6
        x: root.acceso ? 26 : 4
        color: root.acceso ? Tema.t.inverso : Tema.scuro ? Tema.t.tenue : "#FFFFFF"
        Behavior on x { enabled: Tema.anima; NumberAnimation { duration: 200; easing.type: Easing.BezierSpline; easing.bezierCurve: Tema.morbida } }
        Behavior on color { enabled: Tema.anima; ColorAnimation { duration: 160 } }
    }
}

import QtQuick
import qs.core

// Orologio a lancette: ore chiare, minuti nel colore d'accento
Rectangle {
    id: root
    width: 38; height: 38; radius: 19
    color: Tema.i.scheda
    border { width: 1; color: Tema.i.pista }
    antialiasing: true
    readonly property int m: Sistema.ora.getMinutes()
    readonly property int h: Sistema.ora.getHours() % 12
    component Lancetta: Rectangle {
        property real gradi: 0
        property real lunga: 10
        x: 19 - width / 2; y: 19 - lunga
        width: 3; height: lunga + width / 2; radius: width / 2
        antialiasing: true
        transform: Rotation {
            origin.x: width / 2; origin.y: lunga; angle: gradi
            Behavior on angle { enabled: Tema.anima; RotationAnimation { duration: 420; direction: RotationAnimation.Shortest; easing.type: Easing.BezierSpline; easing.bezierCurve: Tema.mollaA } }
        }
    }
    Repeater {
        model: 4
        Rectangle { required property int index; x: 18.25; y: 3.5; width: 1.5; height: 3; radius: .75; color: Tema.i.spento; antialiasing: true; transform: Rotation { origin.x: .75; origin.y: 15.5; angle: index * 90 } }
    }
    Lancetta { gradi: (root.h + root.m / 60) * 30; lunga: 8.5; color: Tema.i.testo }
    Lancetta { gradi: root.m * 6; lunga: 13; width: 2.4; color: Tema.i.accento }
    Rectangle { anchors.centerIn: parent; width: 4; height: 4; radius: 2; color: Tema.i.testo; antialiasing: true }
}

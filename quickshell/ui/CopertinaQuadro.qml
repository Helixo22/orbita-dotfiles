import QtQuick
import QtQuick.Shapes
import qs.core

// Copertina con la durata: il contorno segue la forma dell'icona e si riempie dall'alto, in senso orario
Item {
    id: root
    property bool vivo: true
    width: 40; height: 40
    Copertina { x: 5; y: 5; lato: 30; raggio: 8 }
    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        component Giro: ShapePath {
            strokeWidth: 2.5; fillColor: "transparent"; capStyle: ShapePath.RoundCap
            PathSvg { path: "M20 1.25H27A11.75 11.75 0 0 1 38.75 13V27A11.75 11.75 0 0 1 27 38.75H13A11.75 11.75 0 0 1 1.25 27V13A11.75 11.75 0 0 1 13 1.25H20" }
        }
        Giro { strokeColor: Tema.i.pista }
        Giro {
            strokeColor: Media.durata > 0 ? Tema.i.accento : "transparent"
            trim.end: Math.max(.002, Media.avanzamento)
            Behavior on trim.end { enabled: Tema.anima && root.vivo; NumberAnimation { duration: 300; easing.type: Easing.OutCubic } }
        }
    }
    Timer { interval: 1500; repeat: true; triggeredOnStart: true; running: root.visible && Media.suona && Media.osservatori === 0; onTriggered: Media.lettore?.positionChanged() }
}

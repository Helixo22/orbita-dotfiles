import QtQuick
import QtQuick.Effects
import Quickshell.Widgets
import qs.core

// Il corpo dell'isola con la sua molla, il vetro e l'ombra.
// "lato": nasce dal bordo sinistro (monitor verticale) invece che dall'alto.
Item {
    id: root
    property real larga: 236
    property real alta: 48
    property real tonda: 24
    property bool piena: false
    property bool lato: false
    property bool nuda: false      // solo il contenuto: sotto c'è già l'altra superficie, bordo e fondo si raddoppierebbero
    property real pieno: piena ? 1 : 0
    Behavior on pieno { enabled: Tema.anima; NumberAnimation { duration: 260 } }
    function misto(a, b, t) { return Qt.rgba(a.r + (b.r - a.r) * t, a.g + (b.g - a.g) * t, a.b + (b.b - a.b) * t, a.a + (b.a - a.a) * t); }
    property bool tinta: false     // colori della copertina nel fondo
    default property alias contenuto: dentro.data
    readonly property alias area: corpo

    RectangularShadow {
        anchors.fill: corpo
        visible: !Tema.gioco && !root.nuda
        radius: corpo.radius
        offset.y: root.piena ? 18 : 10
        blur: root.piena ? 50 : 26
        color: Tema.i.ombra
    }
    // ritaglia anche gli angoli e disegna il bordo sopra il contenuto, in ogni momento dell'animazione
    ClippingRectangle {
        id: corpo
        contentUnderBorder: true; contentInsideBorder: false
        x: root.lato ? Tema.s(12) : (parent.width - width) / 2
        y: root.lato ? (parent.height - height) / 2 : Tema.s(12)
        width: root.larga; height: root.alta; radius: root.tonda
        color: root.nuda ? "transparent" : root.misto(Tema.i.fondo, Tema.i.fondoAperto, root.pieno)
        border { width: 1; color: root.nuda ? "transparent" : Tema.i.bordo }
        Behavior on width { enabled: Tema.anima; NumberAnimation { duration: 460; easing.type: Easing.BezierSpline; easing.bezierCurve: Tema.mollaL } }
        Behavior on height { enabled: Tema.anima; NumberAnimation { duration: 460; easing.type: Easing.BezierSpline; easing.bezierCurve: Tema.mollaA } }
        Behavior on radius { enabled: Tema.anima; NumberAnimation { duration: 400; easing.type: Easing.OutCubic } }
        Item { anchors.fill: parent; visible: !root.nuda; Tinta { attiva: root.tinta } }
        Item { id: dentro; anchors.fill: parent }
    }
}

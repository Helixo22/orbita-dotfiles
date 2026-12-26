import QtQuick
import Quickshell.Widgets
import qs.core

// Livello pieno, orizzontale o verticale: l'icona cambia colore dove il pieno la copre
ClippingRectangle {
    id: root
    property bool verticale: false
    property real valore: 0
    property string d
    property string nome
    property bool attivo: true
    property bool percento: false
    property real locale: 0
    readonly property real v: Math.max(0, Math.min(1, area.pressed ? locale : valore))
    readonly property real ix: verticale ? 11 : 13
    readonly property real iy: verticale ? height - 33 : (height - 20) / 2
    signal mosso(real v)
    signal tocco()
    width: verticale ? 44 : 312; height: verticale ? 168 : 40; radius: 16
    color: verticale ? Tema.i.scelto : Tema.i.schedaForte
    opacity: attivo ? 1 : .42
    activeFocusOnTab: attivo
    Accessible.role: Accessible.Slider
    Accessible.name: nome
    Keys.onLeftPressed: mosso(Math.max(0, valore - .05))
    Keys.onRightPressed: mosso(Math.min(1, valore + .05))

    Icona { x: root.ix; y: root.iy; lato: root.verticale ? 22 : 20; d: root.d; colore: Tema.i.testo }
    component Cento: Testo { visible: root.percento; anchors { right: parent.right; rightMargin: 14 } height: root.height; verticalAlignment: Text.AlignVCenter; corpo: 14; font.weight: 600; font.features: ({ "tnum": 1 }); text: Math.round(root.v * 100) + "%" }
    Cento { color: Tema.i.tenue; opacity: root.v < .84 ? 1 : 0 }
    Item {
        id: pieno
        property real f: root.v
        Behavior on f { enabled: Tema.anima && !area.pressed; NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
        y: root.verticale ? root.height - height : 0
        width: root.verticale ? root.width : root.width * f
        height: root.verticale ? root.height * f : root.height
        clip: true
        Rectangle { anchors.fill: parent; color: Tema.i.accento }
        Cento { color: Tema.i.suAccento; opacity: root.v < .84 ? 0 : 1 }
        Icona { x: root.ix; y: root.iy - pieno.y; lato: root.verticale ? 22 : 20; d: root.d; colore: Tema.i.suAccento }
    }
    MouseArea {
        id: area
        anchors.fill: parent
        enabled: root.attivo
        preventStealing: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        cursorShape: Qt.PointingHandCursor
        function usa(m) { root.locale = Math.max(0, Math.min(1, root.verticale ? 1 - m.y / height : m.x / width)); root.mosso(root.locale); }
        onPressed: m => { if (m.button === Qt.RightButton) { root.locale = root.valore; root.tocco(); } else usa(m); }
        onPositionChanged: m => { if (pressedButtons & Qt.LeftButton) usa(m); }
        onWheel: r => root.mosso(Math.max(0, Math.min(1, root.valore + (r.angleDelta.y > 0 ? .05 : -.05))))
    }
}

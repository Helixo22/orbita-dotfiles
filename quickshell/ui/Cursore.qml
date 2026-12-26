import QtQuick
import qs.core

Item {
    id: root
    property real valore: 0
    property color pista: Tema.i.pista
    property color pieno: Tema.i.testo
    property string nome
    property bool attivo: true
    property real locale: 0
    readonly property real v: Math.max(0, Math.min(1, area.pressed ? locale : valore))
    signal mosso(real v)

    implicitHeight: 28
    opacity: attivo ? 1 : .42
    activeFocusOnTab: attivo
    Accessible.role: Accessible.Slider
    Accessible.name: nome
    Keys.onLeftPressed: mosso(Math.max(0, valore - .05))
    Keys.onRightPressed: mosso(Math.min(1, valore + .05))

    Rectangle { y: 11; width: parent.width; height: 6; radius: 3; color: root.pista }
    Rectangle { y: 11; width: pomo.x + 9; height: 6; radius: 3; color: root.pieno }
    Rectangle {
        id: pomo
        y: 5; width: 18; height: 18; radius: 9
        x: root.v * root.width - 9
        color: "#FFFFFF"
        border { width: root.activeFocus ? 2 : 1; color: root.activeFocus ? Tema.i.accento : Qt.rgba(0, 0, 0, .12) }
        scale: area.pressed ? 1.18 : area.containsMouse ? 1.08 : 1
        Behavior on scale { enabled: Tema.anima; NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
    }
    MouseArea {
        id: area
        anchors.fill: parent
        anchors.leftMargin: -9; anchors.rightMargin: -9
        enabled: root.attivo
        hoverEnabled: true
        preventStealing: true
        cursorShape: Qt.PointingHandCursor
        function usa(m) { root.locale = Math.max(0, Math.min(1, (m.x - 9) / root.width)); root.mosso(root.locale); }
        onPressed: m => usa(m)
        onPositionChanged: m => { if (pressed) usa(m); }
        onWheel: r => root.mosso(Math.max(0, Math.min(1, root.valore + (r.angleDelta.y > 0 ? .05 : -.05))))
    }
}

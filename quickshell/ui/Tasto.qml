import QtQuick
import qs.core

// Base di ogni elemento cliccabile: area, tastiera, hover e pressione
Item {
    id: root
    property color base: "transparent"
    property color sopra: Tema.i.pista
    property real raggio: 12
    property bool attivo: true
    property string nome
    property alias hover: area.containsMouse
    default property alias contenuto: dentro.data
    signal clic()

    activeFocusOnTab: attivo
    Accessible.role: Accessible.Button
    Accessible.name: nome
    Accessible.onPressAction: clic()
    Keys.onReturnPressed: clic()
    Keys.onSpacePressed: clic()
    opacity: attivo ? 1 : .42

    Rectangle {
        anchors.fill: parent
        radius: root.raggio
        color: root.base
        Behavior on color { enabled: Tema.anima; ColorAnimation { duration: 200 } }
        Rectangle {
            anchors.fill: parent
            radius: parent.radius
            color: root.sopra
            opacity: area.pressed ? .9 : area.containsMouse ? .5 : 0
            Behavior on opacity { enabled: Tema.anima; NumberAnimation { duration: 130 } }
        }
        Rectangle {
            anchors.fill: parent; anchors.margins: -2
            radius: parent.radius + 2
            color: "transparent"
            border { width: 2; color: Tema.i.accento }
            visible: root.activeFocus
        }
    }
    MouseArea {
        id: area
        anchors.fill: parent
        enabled: root.attivo
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clic()
    }
    // sopra l'area, così i tasti annidati ricevono il loro clic
    Item {
        id: dentro
        anchors.fill: parent
        scale: area.pressed && Tema.anima ? .95 : 1
        Behavior on scale { enabled: Tema.anima; NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
    }
}

import QtQuick
import qs.core
import qs.ui

Item {
    Icona { x: 22; anchors.verticalCenter: parent.verticalCenter; lato: 30; d: Icone.cuffie }
    Column {
        x: 68; width: 190; anchors.verticalCenter: parent.verticalCenter
        Testo { width: parent.width; corpo: 18; font.weight: 600; color: Tema.i.testo; text: Sistema.cuffieNome || "Headphones" }
        Testo { color: Tema.i.tenue; text: "Connected" }
    }
    Row {
        visible: Sistema.cuffieCarica >= 0
        anchors { right: parent.right; rightMargin: 26; verticalCenter: parent.verticalCenter }
        spacing: 10
        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: 44; height: 8; radius: 4; color: Tema.i.pista
            Rectangle { width: parent.width * Math.max(0, Sistema.cuffieCarica); height: 8; radius: 4; color: Tema.i.accento }
        }
        Testo { font.weight: 600; color: Tema.i.testo; text: Math.round(Sistema.cuffieCarica * 100) + "%" }
    }
}

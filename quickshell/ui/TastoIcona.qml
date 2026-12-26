import QtQuick
import qs.core

Tasto {
    id: root
    property string d
    property real lato: 22
    property color colore: Tema.i.testo
    implicitWidth: 48
    implicitHeight: 48
    Icona { anchors.centerIn: parent; d: root.d; lato: root.lato; colore: root.colore }
}

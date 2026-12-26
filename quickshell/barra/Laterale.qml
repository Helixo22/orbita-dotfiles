import QtQuick
import qs.core
import qs.ui

// Sidebar dei monitor verticali: due capsule dello stesso materiale dell'isola,
// una in alto e una in basso. L'isola resta al centro.
Item {
    id: root
    property int attiva: 1
    property string monitor
    property bool pieno: false
    readonly property alias alto: su
    readonly property alias basso: giu

    component Capsula: Pillola { x: Tema.s(12); width: Tema.s(48) }

    Capsula {
        id: su
        height: aree.height + Tema.s(10)
        y: Tema.s(12)

        Aree { id: aree; x: Tema.s(5); y: Tema.s(5); verticale: true; attiva: root.attiva }
    }

    Capsula {
        id: giu
        height: Tema.s(voci.height + 10)
        y: root.height - height - Tema.s(12)
        Comandi { id: voci; x: Tema.s(5); y: Tema.s(5); verticale: true; pieno: root.pieno; monitor: root.monitor }
    }
}

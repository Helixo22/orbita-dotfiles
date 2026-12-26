import QtQuick
import qs.core
import qs.ui

Item {
    id: root
    readonly property var voci: [
        { n: "Lock", d: Icone.blocca, c: ["loginctl", "lock-session"] },
        { n: "Sleep", d: Icone.luna, c: ["systemctl", "suspend"] },
        { n: "Log out", d: Icone.esci, c: ["hyprctl", "dispatch", "hl.dsp.exit()"] },
        { n: "Restart", d: Icone.riavvia, c: ["systemctl", "reboot"] },
        { n: "Shut down", d: Icone.spegni, c: ["systemctl", "poweroff"] }
    ]
    property int scelto: 0
    property bool lato: false
    focus: true
    Component.onCompleted: forceActiveFocus()
    Keys.onLeftPressed: scelto = (scelto + 4) % 5
    Keys.onRightPressed: scelto = (scelto + 1) % 5
    Keys.onUpPressed: scelto = (scelto + 4) % 5
    Keys.onDownPressed: scelto = (scelto + 1) % 5
    Keys.onReturnPressed: usa(scelto)
    function usa(i) { Stato.chiudi(); Sistema.esegui(voci[i].c); }
    Grid {
        anchors.centerIn: parent
        columns: root.lato ? 1 : 5
        rowSpacing: root.lato ? 12 : 0
        Repeater {
            model: root.voci
            Item {
                id: v
                required property var modelData
                required property int index
                width: root.lato ? 92 : 128; height: root.lato ? 74 : 90
                Tasto {
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: root.lato ? 52 : 60; height: width; raggio: root.lato ? 18 : 20
                    activeFocusOnTab: false
                    base: root.scelto === v.index ? Tema.i.testo : Tema.i.schedaForte; sopra: "transparent"
                    nome: v.modelData.n
                    onHoverChanged: if (hover) root.scelto = v.index
                    onClic: root.usa(v.index)
                    Icona { anchors.centerIn: parent; lato: root.lato ? 23 : 26; d: v.modelData.d; colore: root.scelto === v.index ? Tema.i.inverso : Tema.i.testo }
                }
                Testo { y: root.lato ? 57 : 70; anchors.horizontalCenter: parent.horizontalCenter; corpo: root.lato ? 13 : 16; font.weight: 600; color: root.scelto === v.index ? Tema.i.testo : Tema.i.tenue; text: v.modelData.n }
            }
        }
    }
}

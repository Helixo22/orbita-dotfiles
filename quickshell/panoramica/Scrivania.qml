import QtQuick
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.core
import qs.ui

// Miniatura di un desktop, con le finestre al loro posto
Item {
    id: root
    property int n: 1
    property var mon: null
    property real rapporto: .2          // pixel della miniatura per pixel vero
    property real tondo: 14
    property bool scelta: false
    property bool attiva: false         // cattura le finestre
    readonly property var area: Hyprland.workspaces.values.find(w => w.id === n) ?? null
    readonly property bool vuota: !area || area.toplevels.values.length === 0

    Foto { anchors.fill: parent; radius: root.tondo; src: Tema.sfondo(""); d: Icone.immagine; visible: !root.vuota || root.tondo > 20
        Repeater {
            model: root.area ? root.area.toplevels : null
            Item {
                id: f
                required property var modelData
                readonly property var g: modelData.lastIpcObject ?? ({})
                x: ((g.at?.[0] ?? 0) - (root.mon?.x ?? 0)) * root.rapporto
                y: ((g.at?.[1] ?? 0) - (root.mon?.y ?? 0)) * root.rapporto
                width: Math.max(6, (g.size?.[0] ?? 0) * root.rapporto)
                height: Math.max(6, (g.size?.[1] ?? 0) * root.rapporto)
                visible: g.at !== undefined
                Rectangle { anchors.fill: parent; radius: 6; color: Tema.t.pieno; border { width: 1; color: Tema.t.filo } }
                // un solo fotogramma: la panoramica non registra di continuo
                ScreencopyView { anchors.fill: parent; captureSource: root.attiva ? f.modelData.wayland : null; live: false }
            }
        }
    }
    Rectangle {
        anchors.fill: parent; radius: root.tondo; color: "transparent"
        border { width: root.scelta ? 3 : 1; color: root.scelta ? Tema.t.accento : Tema.t.bordo }
    }
    Testo { anchors.centerIn: parent; visible: root.vuota; corpo: root.tondo > 20 ? 26 : 20; font.weight: 600; color: Tema.t.tenue; text: root.tondo > 20 ? "Empty desktop" : root.n }
}

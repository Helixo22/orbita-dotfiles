import QtQuick
import Quickshell.Hyprland
import qs.core
import qs.ui

// I monitor collegati, nella loro posizione vera, con le finestre aperte adesso.
// Tema, accento, trasparenza, angoli e bordi si vedono qui mentre si regolano.
Rectangle {
    id: root
    readonly property var schermi: Hyprland.monitors.values.map(m => {
        const o = m.lastIpcObject ?? {}, g = (o.transform ?? 0) % 2 === 1, s = m.scale || 1;
        return { m: m, x: m.x, y: m.y, w: (g ? m.height : m.width) / s, h: (g ? m.width : m.height) / s };
    }).filter(s => s.w > 0 && s.h > 0)
    readonly property real x0: Math.min(...schermi.map(s => s.x))
    readonly property real y0: Math.min(...schermi.map(s => s.y))
    readonly property real larghi: Math.max(...schermi.map(s => s.x + s.w)) - x0
    readonly property real alti: Math.max(...schermi.map(s => s.y + s.h)) - y0
    readonly property real k: schermi.length ? Math.min((width - 96) / larghi, (height - 56) / alti) : 0
    height: Math.min(392, width * .5)
    radius: 16
    color: Tema.t.fondino
    Component.onCompleted: { Hyprland.refreshMonitors(); Hyprland.refreshToplevels(); }
    Timer { interval: 1500; repeat: true; running: root.visible; onTriggered: Hyprland.refreshToplevels() }

    Item {
        anchors.centerIn: parent
        width: root.larghi * root.k; height: root.alti * root.k
        Repeater {
            model: root.schermi
            Item {
                id: sch
                required property var modelData
                readonly property bool alto: modelData.h > modelData.w
                x: (modelData.x - root.x0) * root.k; y: (modelData.y - root.y0) * root.k
                width: modelData.w * root.k; height: modelData.h * root.k
                Rectangle { anchors.fill: parent; anchors.margins: 2; radius: 12; color: "#08090C"; border { width: 1; color: Tema.scuro ? Qt.rgba(1, 1, 1, .16) : Qt.rgba(0, 0, 0, .3) } }
                Foto { id: vista; anchors.fill: parent; anchors.margins: 7; radius: 7; src: Tema.sfondo(); d: Icone.immagine }
                Item {
                    anchors.fill: vista
                    clip: true
                    readonly property real kx: width / sch.modelData.w
                    readonly property real ky: height / sch.modelData.h
                    id: piano
                    // la barra in alto, o la sidebar sul monitor verticale
                    Repeater {
                        model: [[0, .16], [.5, .15], [1, .12]]
                        Rectangle {
                            radius: 3; color: Tema.i.fondo; border { width: Tema.px; color: Tema.i.bordo }
                            required property var modelData
                            readonly property real lunga: (sch.alto ? piano.height : piano.width) * modelData[1]
                            readonly property real inizio: 4 + ((sch.alto ? piano.height : piano.width) - 8 - lunga) * modelData[0]
                            readonly property real spessa: Math.max(7, 42 * piano.ky)
                            x: sch.alto ? 3 : inizio; y: sch.alto ? inizio : 3
                            width: sch.alto ? spessa : lunga; height: sch.alto ? lunga : spessa
                        }
                    }
                    Repeater {
                        model: sch.modelData.m.activeWorkspace?.toplevels.values ?? []
                        Rectangle {
                            id: fin
                            required property var modelData
                            readonly property var o: modelData.lastIpcObject ?? {}
                            readonly property bool pronta: !!o.at && !!o.size
                            visible: pronta && !o.hidden
                            x: pronta ? (o.at[0] - sch.modelData.x) * piano.kx : 0; y: pronta ? (o.at[1] - sch.modelData.y) * piano.ky : 0
                            width: pronta ? o.size[0] * piano.kx : 0; height: pronta ? o.size[1] * piano.ky : 0
                            radius: Math.min(Tema.raggioFinestre * .5, height / 4)
                            color: Tema.scuro ? Qt.rgba(23/255, 26/255, 34/255, Tema.alfa(.42, .94)) : Qt.rgba(1, 1, 1, Tema.alfa(.46, .94))
                            border { width: Opz.bordo * .75 + .5; color: modelData.activated ? Tema.t.accento : Tema.scuro ? Qt.rgba(1, 1, 1, .2) : Qt.rgba(18/255, 24/255, 38/255, .2) }
                            Behavior on radius { enabled: Tema.anima; NumberAnimation { duration: 160 } }
                            Behavior on color { enabled: Tema.anima; ColorAnimation { duration: 200 } }
                            IconaApp { anchors.centerIn: parent; visible: parent.height > 44 && parent.width > 44; lato: 26; finestra: fin.modelData }
                        }
                    }
                }
            }
        }
    }
}

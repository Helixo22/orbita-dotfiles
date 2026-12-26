import QtQuick
import Quickshell.Hyprland
import qs.core
import qs.ui

// Desktop, in riga o in colonna. Solo numeri: quello attivo si apre e mostra le app che contiene
Item {
    id: root
    property bool verticale: false
    property int attiva: 1
    readonly property int base: attiva > 5 && attiva <= 10 ? 6 : 1
    readonly property int scelta: attiva - base
    readonly property bool dentro: scelta >= 0 && scelta < 5
    readonly property int massimo: 5
    readonly property real chiuso: Tema.s(38)
    readonly property real passo: Tema.s(29)     // un'icona e il suo spazio
    readonly property real vuoto: verticale ? 0 : Tema.s(2)
    // le misure finali si sanno subito: numeri e riquadro si muovono con la stessa curva e restano uniti
    readonly property int icone: Math.min(massimo, Sistema.appDi(area(attiva)).length)
    readonly property real aperto: chiuso + (icone ? icone * passo + Tema.s(3) : 0)
    function area(n) { return Hyprland.workspaces.values.find(w => w.id === n)?.toplevels.values ?? []; }

    width: verticale ? chiuso : griglia.width
    height: verticale ? griglia.height : chiuso
    component Molle: NumberAnimation { duration: 320; easing.type: Easing.BezierSpline; easing.bezierCurve: Tema.morbida }

    Rectangle {
        id: riquadro
        property real inizio: root.scelta * (root.chiuso + root.vuoto)
        property real lungo: root.aperto
        Behavior on inizio { enabled: Tema.anima; Molle {} }
        Behavior on lungo { enabled: Tema.anima; Molle {} }
        visible: root.dentro
        x: root.verticale ? 0 : inizio; y: root.verticale ? inizio : 0
        width: root.verticale ? root.chiuso : lungo; height: root.verticale ? lungo : root.chiuso
        radius: 12
        color: Tema.i.scelto
    }
    Grid {
        id: griglia
        columns: root.verticale ? 1 : 5
        spacing: root.vuoto
        Repeater {
            model: 5
            Tasto {
                id: ws
                required property int index
                readonly property int n: root.base + index
                readonly property bool on: n === root.attiva
                readonly property var app: Sistema.appDi(root.area(n))
                readonly property bool piena: app.length > 0
                property real lungo: on ? root.aperto : root.chiuso
                Behavior on lungo { enabled: Tema.anima; Molle {} }
                width: root.verticale ? root.chiuso : lungo
                height: root.verticale ? lungo : root.chiuso
                raggio: 12; sopra: on ? "transparent" : Tema.i.scelto
                nome: "Workspace " + n + (piena ? "" : ", empty")
                onClic: Hyprland.dispatch("hl.dsp.focus({ workspace = " + n + " })")
                Testo {
                    // centrato sui pixel veri, non su quelli logici
                    x: Tema.s((root.chiuso - width) / 2); y: Tema.s((root.chiuso - height) / 2)
                    font.weight: 600; font.features: ({ "tnum": 1 })
                    color: ws.on ? Tema.i.testo : ws.piena || ws.hover ? Tema.i.tenue : Tema.i.spento
                    opacity: ws.on || ws.piena || ws.hover ? 1 : .75
                    text: ws.n
                    Behavior on color { enabled: Tema.anima; ColorAnimation { duration: 180 } }
                }
                Repeater {
                    model: ws.app.slice(0, root.massimo)
                    Tasto {
                        id: ap
                        required property var modelData
                        required property int index
                        readonly property real posto: root.chiuso - Tema.s(3) + index * root.passo
                        x: root.verticale ? 0 : posto; y: root.verticale ? posto : 0
                        width: root.verticale ? root.chiuso : root.passo; height: root.verticale ? root.passo : root.chiuso
                        raggio: 9; sopra: "transparent"; activeFocusOnTab: ws.on
                        nome: Sistema.nomeApp(modelData)
                        enabled: ws.on
                        opacity: ws.on ? 1 : 0; visible: opacity > 0
                        Behavior on opacity { enabled: Tema.anima; NumberAnimation { duration: ws.on ? 240 : 90; easing.type: Easing.OutCubic } }
                        onClic: Hyprland.dispatch("hl.dsp.focus({ window = \"address:0x" + modelData.address + "\" })")
                        IconaApp {
                            x: Tema.s((parent.width - width) / 2); y: Tema.s((parent.height - height) / 2); lato: Tema.s(24)
                            finestra: ap.modelData
                            scale: !ws.on ? .7 : ap.hover ? 1.08 : 1
                            Behavior on scale { enabled: Tema.anima; NumberAnimation { duration: 240; easing.type: Easing.OutCubic } }
                        }
                    }
                }
            }
        }
    }
    WheelHandler { onWheel: e => Hyprland.dispatch("hl.dsp.focus({ workspace = \"" + (e.angleDelta.y > 0 ? "e-1" : "e+1") + "\" })") }
}

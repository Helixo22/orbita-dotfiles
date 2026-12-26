pragma Singleton
import QtQuick
import Quickshell

// Colori, misure e curve presi dal progetto "Hyprland · Orbita"
Singleton {
    id: root
    readonly property bool scuro: Opz.scuro
    readonly property bool gioco: Gioco.attivo
    function s(v) { return Math.round(v * scala) / scala; }   // allinea ai pixel veri: niente bordi sfocati
    readonly property real px: 1 / scala   // un pixel vero dello schermo
    readonly property real scala: Number(Quickshell.env("QT_SCALE_FACTOR")) || 1   // la imposta bin/orbita
    // -1 = ignora gli spazi riservati; sotto scala 1 Quickshell lo troncherebbe a 0
    readonly property int ignora: scala < 1 ? -2 : -1
    readonly property bool anima: !gioco && !Opz.animazioniRidotte

    readonly property var accenti: [
        { nome: "Coral", d: "#FF9F7C", dSu: "#30110A", l: "#BF4322", lSu: "#FFFFFF" },
        { nome: "Blue",     d: "#8DB4FF", dSu: "#0A1D45", l: "#2A5FCC", lSu: "#FFFFFF" },
        { nome: "Green",   d: "#8ADBB4", dSu: "#06291A", l: "#1C7550", lSu: "#FFFFFF" },
        { nome: "Amber",   d: "#FFCD75", dSu: "#332000", l: "#875500", lSu: "#FFFFFF" },
        { nome: "Red", d: "#FF7A7A", dSu: "#330A0A", l: "#C22B2B", lSu: "#FFFFFF" },
        { nome: "Pink", d: "#FF9EC4", dSu: "#360A1E", l: "#B32A66", lSu: "#FFFFFF" },
        { nome: "Purple", d: "#C0A2FF", dSu: "#1E0C45", l: "#6B3FC9", lSu: "#FFFFFF" },
        { nome: "Cyan", d: "#7FDDEB", dSu: "#04282E", l: "#0F6C7D", lSu: "#FFFFFF" },
        { nome: "Grey", d: "#D5DBE8", dSu: "#161B27", l: "#4A5468", lSu: "#FFFFFF" }
    ]
    // i nuovi stanno in coda per non cambiare la scelta già salvata; qui l'ordine in cui si vedono
    readonly property var ordineAccenti: [4, 0, 3, 2, 7, 1, 6, 5, 8]
    readonly property var acc: accenti[Math.max(0, Math.min(accenti.length - 1, Opz.accento))]

    // più "vetro" = più trasparente; in modalità prestazioni tutto opaco
    function alfa(min, max) { return gioco ? 1 : max - (max - min) * Opz.vetro; }

    // Superfici fuori dall'isola: seguono il tema
    readonly property QtObject t: QtObject {
        readonly property color vetro: root.scuro ? Qt.rgba(24/255, 31/255, 48/255, root.alfa(.22, .7)) : Qt.rgba(1, 1, 1, root.alfa(.3, .76))
        readonly property color finestra: root.scuro ? Qt.rgba(17/255, 19/255, 24/255, root.alfa(.88, .99)) : Qt.rgba(250/255, 250/255, 252/255, root.alfa(.88, .99))
        readonly property color fondino: root.scuro ? Qt.rgba(1, 1, 1, .045) : Qt.rgba(18/255, 24/255, 38/255, .055)
        readonly property color inverso: root.scuro ? "#14161C" : "#FFFFFF"
        readonly property color pieno: root.scuro ? "#141A29" : "#FAFBFD"
        readonly property color velo: root.scuro ? Qt.rgba(8/255, 12/255, 22/255, root.gioco ? .94 : .5) : Qt.rgba(225/255, 234/255, 247/255, root.gioco ? .96 : .55)
        readonly property color bordo: root.scuro ? Qt.rgba(1, 1, 1, .13) : Qt.rgba(1, 1, 1, .8)
        readonly property color filo: root.scuro ? Qt.rgba(1, 1, 1, .13) : Qt.rgba(18/255, 24/255, 38/255, .13)
        readonly property color testo: root.scuro ? "#F3F5FA" : "#121826"
        readonly property color tenue: root.scuro ? "#A9B3C8" : "#4D576C"
        readonly property color pista: root.scuro ? Qt.rgba(1, 1, 1, .19) : Qt.rgba(18/255, 24/255, 38/255, .15)
        readonly property color scelto: root.scuro ? Qt.rgba(1, 1, 1, .15) : Qt.rgba(18/255, 24/255, 38/255, .09)
        readonly property color accento: root.scuro ? root.acc.d : root.acc.l
        readonly property color suAccento: root.scuro ? root.acc.dSu : root.acc.lSu
        readonly property color ombra: root.scuro ? Qt.rgba(0, 0, 0, .32) : Qt.rgba(25/255, 40/255, 80/255, .16)
    }
    // Barra, isola e pannelli. In chiaro sono vetro: lo sfondo si vede, i pannelli aperti sono più pieni
    readonly property QtObject i: QtObject {
        function ink(a) { return Qt.rgba(18/255, 24/255, 38/255, a); }
        function luce(a) { return Qt.rgba(1, 1, 1, a); }
        readonly property color fondo: root.scuro ? Qt.rgba(7/255, 9/255, 15/255, root.gioco ? 1 : .94) : luce(root.gioco ? 1 : .66)
        readonly property color fondoAperto: root.scuro ? Qt.rgba(7/255, 9/255, 15/255, root.gioco ? 1 : .94) : luce(root.gioco ? 1 : .86)
        readonly property color bordo: root.scuro ? luce(.17) : luce(.85)
        readonly property color filo: root.scuro ? luce(.13) : ink(.13)
        readonly property color testo: root.scuro ? "#F3F5FA" : "#121826"
        readonly property color tenue: root.scuro ? "#A9B3C8" : "#3D475B"
        readonly property color spento: root.scuro ? "#6B7690" : "#5E6880"
        readonly property color suTinta: root.scuro ? "#DDE2EC" : "#242D40"
        readonly property color pista: root.scuro ? luce(.19) : ink(.17)
        readonly property color scelto: root.scuro ? luce(.15) : ink(.11)
        readonly property color scheda: root.scuro ? luce(.065) : ink(.055)
        readonly property color schedaForte: root.scuro ? luce(.1) : ink(.09)
        readonly property color tessera: root.scuro ? "#2A2E39" : "#DFE3EA"
        readonly property color inverso: root.scuro ? "#0B0E16" : "#FFFFFF"
        readonly property color ombra: root.scuro ? Qt.rgba(0, 0, 0, .32) : Qt.rgba(25/255, 40/255, 80/255, .2)
        readonly property color accento: root.scuro ? root.acc.d : root.acc.l
        readonly property color suAccento: root.scuro ? root.acc.dSu : root.acc.lSu
    }
    // Curve del design: molla in larghezza, più contenuta in altezza
    readonly property var mollaL: [.28, 1.28, .42, 1, 1, 1]
    readonly property var mollaA: [.28, 1.18, .42, 1, 1, 1]
    readonly property var morbida: [.22, 1, .36, 1, 1, 1]
    readonly property int raggioFinestre: Math.round((6 + Opz.angoli * 32) * scala)

    function sfondo(nome) { return Qt.resolvedUrl("../assets/sfondi/" + (nome || Opz.sfondo) + (scuro ? "-scuro" : "-chiaro") + ".jpg"); }
}

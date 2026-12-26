import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import qs.core

// Due superfici: una piccola sempre presente (ora, musica, registrazione) e una
// grande che esiste solo mentre qualcosa è aperto. A riposo si ridisegna
// pochissimo e in apertura nessuna finestra deve cambiare misura.
Scope {
    id: root
    required property var modelData
    readonly property bool lato: modelData.height > modelData.width
    readonly property bool mia: Stato.schermo === modelData.name
    readonly property string pannello: mia && Stato.aperto !== "panoramica" ? Stato.aperto : ""
    readonly property string modo: pannello || (mia ? Stato.lampo : "")
    readonly property bool grande: modo !== ""
    readonly property string compatta: Registra.attiva && mia ? "rec" : Media.suona && Opz.musica ? "musica" : "riposo"
    readonly property real largMax: modelData.width - (lato ? 24 : 28)
    readonly property var misure: Object.assign({
        media: [470, 174, 34], audio: [344, 164, 30], volume: [268, 48, 17], notifica: [520, 96, 38], cuffie: [400, 72, 36], gioco: [420, 72, 36],
        sessione: [700, 156, 44], cerca: [740, 558, 40], appunti: [740, 558, 40], emoji: [740, 558, 40], note: [860, 558, 40],
        centro: [1000, 452, 36]
    }, lato ? {   // nella sidebar le forme sono verticali
        volume: [48, 188, 17], media: [264, Media.copertina !== "" ? 392 : 336, 34], audio: [184, 196, 30], notifica: [248, Stato.altoAvviso, 30],
        centro: [368, (Luce.disponibile ? 896 : 860) + 62 * Math.max(1, Math.min(4, Avvisi.lista.length)), 36], cerca: [400, 860, 38], appunti: [400, 860, 38], emoji: [400, 860, 38], note: [400, 900, 38],
        cuffie: [184, 156, 30], gioco: [184, 156, 30], sessione: [92, 446, 32]
    } : {})
    readonly property var piccola: lato
        ? ({ riposo: [48, Stato.altezzaLato(modelData.name), 17], musica: [48, Stato.altezzaLato(modelData.name), 17], rec: [48, 126, 17] })[compatta]
        : ({ riposo: [Tema.s(57 + mo.advanceWidth + (Opz.data ? 10 + md.advanceWidth : 0) + 18), 48, 17], musica: [Tema.s(57 + Math.min(240, Math.ceil(mt.advanceWidth) + 2) + 12 + mo.advanceWidth + 14 + 7 * Math.max(2, Math.round(3 * Tema.scala)) / Tema.scala + 18), 48, 17], rec: [356, 48, 17] })[compatta]
    TextMetrics { id: mt; font { family: "Inter"; pixelSize: 16; weight: 500 } text: Media.titolo }
    TextMetrics { id: mo; font { family: "Inter"; pixelSize: 16; weight: 600; features: ({ "tnum": 1 }) } text: "00:00" }
    TextMetrics { id: md; font { family: "Inter"; pixelSize: 16; weight: 500; features: ({ "tnum": 1 }) } text: "00/00" }

    // La superficie grande compare già identica alla piccola. Solo quando ha
    // disegnato davvero il primo fotogramma la piccola si nasconde e parte la molla.
    readonly property bool pieno: Sistema.pieno(modelData.name)
    readonly property bool svelata: pieno && Stato.svelato === modelData.name
    readonly property bool fuori: pieno && !svelata && !Opz.fissa
    property bool inVista: false
    property bool pronta: false
    readonly property bool distesa: pronta && grande
    readonly property var misura: distesa ? misure[modo] : piccola
    onGrandeChanged: { if (grande) { stringi.stop(); if (!inVista) { inVista = true; parti.restart(); } } else stringi.restart(); }
    Timer { id: parti; interval: 160; onTriggered: root.pronta = true }   // ripiego
    Timer { id: stringi; interval: Tema.anima ? 480 : 1; onTriggered: { parti.stop(); root.pronta = false; root.inVista = false; } }

    PanelWindow {
        screen: root.modelData
        color: "transparent"
        anchors { top: !root.lato; left: root.lato }
        exclusiveZone: Tema.ignora
        implicitWidth: root.lato ? 104 : 520; implicitHeight: root.lato ? 330 : 104
        visible: Stato.barra
        mask: Region { item: root.fuori ? null : fp.area }
        WlrLayershell.namespace: "orbita-isola"
        WlrLayershell.layer: root.pieno && fp.opacity > 0 ? WlrLayer.Overlay : WlrLayer.Top
        Forma {
            id: fp
            anchors.fill: parent
            lato: root.lato
            // sparisce sotto quella grande e, a schermo intero, scivola via con la barra
            opacity: root.pronta || root.fuori ? 0 : 1
            Behavior on opacity { enabled: Tema.anima && !root.pronta && !root.inVista; NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
            property real via: root.fuori ? -64 : 0
            Behavior on via { enabled: Tema.anima; NumberAnimation { duration: 340; easing.type: Easing.BezierSpline; easing.bezierCurve: Tema.morbida } }
            transform: Translate { x: root.lato ? fp.via : 0; y: root.lato ? 0 : fp.via }
            HoverHandler { enabled: root.svelata; onHoveredChanged: Stato.tocca(hovered) }
            larga: root.piccola[0]; alta: root.piccola[1]; tonda: root.piccola[2]
            tinta: root.compatta === "musica"
            Vista { attiva: root.lato && root.compatta !== "rec"; width: 48; height: root.piccola[1]; RiposoV { monitor: root.modelData.name; musica: root.compatta === "musica"; vivo: !root.fuori && !root.inVista } }
            Vista { attiva: !root.lato && root.compatta === "riposo"; width: root.piccola[0]; height: root.piccola[1]; Riposo { monitor: root.modelData.name;} }
            Vista { attiva: !root.lato && root.compatta === "musica"; width: root.piccola[0]; height: root.piccola[1]; Riposo { monitor: root.modelData.name; musica: true; vivo: !root.fuori && !root.inVista } }
            Vista { attiva: root.compatta === "rec"; width: root.piccola[0]; height: root.piccola[1]; Rec { lato: root.lato } }
        }
    }

    PanelWindow {
        screen: root.modelData
        color: "transparent"
        anchors { top: !root.lato; left: root.lato }
        exclusiveZone: Tema.ignora
        implicitWidth: Math.min(root.modelData.width, 1220); implicitHeight: root.lato ? Math.min(root.modelData.height, 1680) : 680
        visible: root.inVista
        mask: Region { item: fg.area }
        WlrLayershell.namespace: "orbita-isola"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: root.pannello !== "" ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
        Forma {
            id: fg
            anchors.fill: parent
            Connections {
                target: fg.Window.window
                enabled: root.inVista && !root.pronta
                function onFrameSwapped() { if (!subito.running) subito.start(); }
            }
            Timer { id: subito; interval: 17; onTriggered: if (root.inVista) root.pronta = true }
            lato: root.lato
            piena: root.distesa
            nuda: !root.pronta
            tinta: root.compatta === "musica" && !root.distesa
            larga: Math.min(root.largMax, root.misura[0]); alta: root.misura[1]; tonda: root.misura[2]
            FocusScope {
                anchors.fill: parent
                focus: true
                Keys.onEscapePressed: Stato.chiudi()
                HoverHandler { onHoveredChanged: Stato.trattieni(hovered) }
                Vista { attiva: !root.lato && !root.distesa && root.compatta !== "rec"; width: root.piccola[0]; height: root.piccola[1]; Riposo { monitor: root.modelData.name; musica: root.compatta === "musica"; vivo: false } }
                Vista { attiva: root.lato && !root.distesa && root.compatta !== "rec"; width: 48; height: root.piccola[1]; RiposoV { monitor: root.modelData.name; musica: root.compatta === "musica"; vivo: false } }
                component Breve: Vista { property string nome; property bool verticale: false; attiva: root.distesa && root.modo === nome && root.lato === verticale; width: root.misure[nome][0]; height: root.misure[nome][1] }
                Breve { nome: "media"; Brano {} }
                Breve { nome: "audio"; Livello {} }
                Breve { nome: "volume"; Volume {} }
                Breve { nome: "volume"; verticale: true; Volume { lato: true } }
                Breve { nome: "notifica"; Avviso {} }
                Breve { nome: "cuffie"; Cuffie {} }
                Breve { nome: "gioco"; AvvisoGioco {} }
                Breve { nome: "sessione"; Sessione {} }
                Breve { nome: "media"; verticale: true; BranoV {} }
                Breve { nome: "audio"; verticale: true; LivelloV {} }
                Breve { nome: "notifica"; verticale: true; AvvisoV {} }
                Breve { nome: "cuffie"; verticale: true; SchedaV { d: Icone.cuffie; titolo: Sistema.cuffieNome || "Headphones"; nota: Sistema.cuffieCarica >= 0 ? "Connected, " + Math.round(Sistema.cuffieCarica * 100) + "%" : "Connected" } }
                Breve { nome: "gioco"; verticale: true; SchedaV { d: Icone.gioco; acceso: Gioco.attivo; titolo: Gioco.attivo ? "Performance on" : "Back to normal"; nota: Gioco.attivo ? "Effects off, GameMode active" : "Effects and wallpaper are back" } }
                Breve { nome: "sessione"; verticale: true; Sessione { lato: true } }
                Vista { attiva: root.distesa && root.modo === "centro"; tieni: true; width: root.misure.centro[0]; height: root.misure.centro[1]; Centro { lato: root.lato } }
                Vista { attiva: root.distesa && root.modo === "cerca"; tieni: true; width: root.misure.cerca[0]; height: root.misure.cerca[1]; Cerca { lato: root.lato; aperta: root.distesa && root.modo === "cerca" } }
                Vista { attiva: root.distesa && root.modo === "appunti"; width: root.misure.appunti[0]; height: root.misure.appunti[1]; Appunti {} }
                Vista { attiva: root.distesa && root.modo === "emoji"; width: root.misure.emoji[0]; height: root.misure.emoji[1]; Emoji {} }
                Vista { attiva: root.distesa && root.modo === "note"; width: root.misure.note[0]; height: root.misure.note[1]; Note { lato: root.lato } }
            }
        }
    }
}

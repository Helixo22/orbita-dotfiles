import QtQuick
import qs.core
import qs.ui

// Pannello: una sola superficie divisa da fili sottili.
// Dalla barra tre colonne, dalla sidebar una sotto l'altra.
Item {
    id: root
    property bool lato: false
    readonly property bool guarda: visible
    property bool contato: false
    function conta(si) { if (si === contato) return; contato = si; const n = si ? 1 : -1; Media.osservatori += n; Risorse.osservatori += n; }
    onGuardaChanged: conta(guarda)
    Component.onCompleted: { conta(guarda); Luce.prepara(); }
    Component.onDestruction: conta(false)
    property int spostamento: 0
    onEnabledChanged: spostamento = 0
    readonly property date mese: new Date(Sistema.ora.getFullYear(), Sistema.ora.getMonth() + spostamento, 1)

    // posizioni: colonne in orizzontale, pile in verticale
    readonly property real yAvvisi: lato ? stato.y + 46 : 0
    component Filo: Rectangle { color: Tema.i.filo; height: Tema.px }

    // Notifiche
    Item {
        id: avv
        readonly property bool vuoto: Avvisi.lista.length === 0
        x: 0; y: root.yAvvisi
        width: root.lato ? root.width : 316; height: root.height - y
        Testo { x: 24; y: 24; corpo: 17; font.weight: 600; color: Tema.i.testo; text: Opz.nonDisturbare ? "Do not disturb" : "Notifications" }
        TastoIcona {
            x: parent.width - 54; y: 17; width: 34; height: 34; raggio: 11; lato: 18
            nome: Opz.nonDisturbare ? "Turn off do not disturb" : "Turn on do not disturb"
            d: Opz.nonDisturbare ? Icone.luna : Icone.campana
            base: Opz.nonDisturbare ? Tema.i.accento : "transparent"; sopra: Tema.i.scelto; colore: Opz.nonDisturbare ? Tema.i.suAccento : Tema.i.tenue
            onClic: Opz.nonDisturbare = !Opz.nonDisturbare
        }
        Tasto {
            visible: !avv.vuoto
            x: parent.width - 62 - width; y: 17; width: pul.implicitWidth + 20; height: 34; raggio: 11; sopra: Tema.i.scelto
            nome: "Clear all notifications"
            onClic: Avvisi.pulisci()
            Testo { id: pul; anchors.centerIn: parent; corpo: 15; color: Tema.i.tenue; text: "Clear" }
        }
        Testo {
            x: 24; y: 72; corpo: 15; color: Tema.i.tenue; text: "Nothing new"
            opacity: avv.vuoto ? 1 : 0
            Behavior on opacity { enabled: Tema.anima; NumberAnimation { duration: 200 } }
        }
        ListView {
            x: 12; y: 62; width: parent.width - 24; height: parent.height - y - 12
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            model: Avvisi.lista.slice().reverse()
            delegate: Tasto {
                id: av
                required property var modelData
                required property int index
                width: ListView.view.width; height: 62; raggio: 14; sopra: Tema.i.scelto
                nome: modelData?.summary ?? ""
                onClic: { const n = modelData, a = Avvisi.azione(n); if (a) a.invoke(); if (n) n.dismiss(); }
                opacity: 1 - Math.min(1, x / (width * .8))
                Scorri { cosa: av; anima: Tema.anima; onVia: if (av.modelData) av.modelData.dismiss() }
                Filo { visible: av.index > 0; x: 12; width: parent.width - 24 }
                Foto { x: 12; y: 13; width: 36; height: 36; radius: 11; src: Avvisi.immagine(av.modelData); d: Icone.campana }
                Column {
                    x: 60; width: parent.width - 72; anchors.verticalCenter: parent.verticalCenter
                    Testo { width: parent.width; corpo: 15; font.weight: 600; color: Tema.i.testo; text: av.modelData?.summary ?? "" }
                    Testo { width: parent.width; corpo: 14; color: Tema.i.tenue; text: (av.modelData?.body || av.modelData?.appName || "").replace(/<[^>]*>/g, "").replace(/\s+/g, " ") }
                }
            }
        }
    }

    // Calendario
    Item {
        id: cal
        x: root.lato ? 0 : 317; y: root.lato ? destra.y + destra.height + 21 : 0
        width: root.lato ? root.width : 342; height: root.lato ? 296 : 360
        readonly property real passo: (width - 40) / 7
        Tasto {
            x: 14; y: 17; width: tm.implicitWidth + 20; height: 34; raggio: 11; sopra: root.spostamento ? Tema.i.scelto : "transparent"
            nome: "Back to today"
            onClic: root.spostamento = 0
            Testo { id: tm; x: 10; anchors.verticalCenter: parent.verticalCenter; corpo: 17; font.weight: 600; color: Tema.i.testo; text: Sistema.lingua.toString(root.spostamento ? root.mese : Sistema.ora, !root.spostamento ? "dddd d MMMM" : root.mese.getFullYear() === Sistema.ora.getFullYear() ? "MMMM" : "MMMM yyyy") }
        }
        TastoIcona { x: parent.width - 86; y: 17; width: 34; height: 34; raggio: 11; lato: 16; colore: Tema.i.tenue; nome: "Previous month"; d: Icone.sinistra; onClic: root.spostamento-- }
        TastoIcona { x: parent.width - 52; y: 17; width: 34; height: 34; raggio: 11; lato: 16; colore: Tema.i.tenue; nome: "Next month"; d: Icone.destra; onClic: root.spostamento++ }
        Grid {
            x: 20; y: 64; columns: 7
            Repeater {
                model: ["M", "T", "W", "T", "F", "S", "S"]
                Testo { required property string modelData; width: cal.passo; height: 28; corpo: 14; horizontalAlignment: Text.AlignHCenter; color: Tema.i.spento; text: modelData }
            }
            Repeater {
                id: gg
                readonly property int righe: Math.ceil(((root.mese.getDay() + 6) % 7 + new Date(root.mese.getFullYear(), root.mese.getMonth() + 1, 0).getDate()) / 7)
                model: 7 * righe
                Item {
                    id: c
                    required property int index
                    readonly property date g: new Date(root.mese.getFullYear(), root.mese.getMonth(), 1 - (root.mese.getDay() + 6) % 7 + index)
                    readonly property bool fuori: g.getMonth() !== root.mese.getMonth()
                    readonly property bool oggi: g.toDateString() === Sistema.ora.toDateString()
                    width: cal.passo; height: (root.lato ? 200 : 260) / Math.max(5, gg.righe)
                    Rectangle { anchors.centerIn: parent; width: 38; height: Math.min(34, parent.height); radius: 11; visible: c.oggi; color: Tema.i.accento }
                    Testo { anchors.centerIn: parent; corpo: 15.5; font.weight: c.oggi ? 600 : 500; font.features: ({ "tnum": 1 }); color: c.oggi ? Tema.i.suAccento : c.fuori ? Tema.i.spento : c.index % 7 > 4 ? Tema.i.tenue : Tema.i.testo; text: c.g.getDate() }
                }
            }
        }
        WheelHandler { onWheel: e => root.spostamento += e.angleDelta.y > 0 ? -1 : 1 }
    }

    // Sistema: un clic apre btop
    Tasto {
        id: stato
        x: cal.x + 12; y: root.lato ? cal.y + cal.height + 22 : root.height - 68; width: cal.width - 24; height: 44; raggio: 14; sopra: Tema.i.scelto
        nome: "Open system monitor"
        onClic: { Stato.chiudi(); Sistema.esegui(["kitty", "-e", "btop"]); }
        Misura { x: 12; anchors.verticalCenter: parent.verticalCenter; nome: "CPU"; valore: Risorse.cpu; testo: Math.round(Risorse.cpu * 100) + "%" }
        Misura { anchors.centerIn: parent; nome: "Memory"; valore: Risorse.memoria; testo: Math.round(Risorse.memoria * 100) + "%" }
        Misura { x: parent.width - width - 12; anchors.verticalCenter: parent.verticalCenter; soglia: .8; nome: "Temp"; valore: Risorse.gradi / 100; testo: Risorse.gradi > 0 ? Math.round(Risorse.gradi) + "°" : "n/a" }
    }

    // Musica, comandi rapidi, livelli
    Column {
        id: destra
        x: root.lato ? 24 : 684; y: 24
        width: root.width - x - 24
        spacing: 0
        Item {
            width: parent.width; height: 158
            Copertina { lato: 60; raggio: 15 }
            Testo { x: 76; y: 8; width: parent.width - 76; corpo: 17; font.weight: 600; color: Tema.i.testo; text: Media.titolo }
            Testo { x: 76; y: 32; width: parent.width - 76; corpo: 15; color: Tema.i.tenue; text: Media.artista }
            Cursore { y: 72; width: parent.width; nome: "Track position"; pista: Tema.i.pista; pieno: Tema.i.accento; valore: Media.avanzamento; attivo: Media.durata > 0; onMosso: v => Media.vai(v) }
            Trasporto { y: 102; anchors.horizontalCenter: parent.horizontalCenter; spacing: 16; lato: 20 }
        }
        Item { width: 1; height: 14 }
        Filo { width: parent.width }
        Item { width: 1; height: 18 }
        Item {
            id: rapidi
            width: parent.width; height: 74
            property int sotto: -1
            readonly property var voci: [
                { n: "Wi-Fi", d: Sistema.wifiAttivo ? Icone.wifi : Icone.wifiSpento, on: Sistema.wifiAttivo && !!Sistema.wifi, c: !!Sistema.wifi, s: !Sistema.wifi ? "not found" : !Sistema.wifiAttivo ? "off" : Sistema.rete?.name ?? "on", f: () => Sistema.alternaWifi() },
                { n: "Bluetooth", d: Icone.bluetooth, on: Sistema.btAttivo, c: !!Sistema.bt, s: !Sistema.bt ? "not found" : Sistema.btAttivo ? "on" : "off", f: () => Sistema.alternaBt() },
                { n: "Night light", d: Icone.luna, on: Opz.luceNotte, c: true, s: Opz.luceNotte ? "on" : "off", f: () => Opz.luceNotte = !Opz.luceNotte },
                { n: "Caffeine", d: Icone.tazza, on: Sistema.caffeina, c: true, s: Sistema.caffeina ? "on" : "off", f: () => Sistema.caffeina = !Sistema.caffeina },
                { n: "Performance", d: Icone.gioco, on: Gioco.attivo, c: true, s: Gioco.attivo ? "on" : "off", f: () => Gioco.alterna() },
                { n: "Theme", d: Icone.tema, on: false, c: true, s: Opz.scuro ? "dark" : "light", f: () => Opz.scuro = !Opz.scuro }
            ]
            Repeater {
                model: 6
                Tasto {
                    id: tg
                    required property int index
                    readonly property var v: rapidi.voci[index]
                    x: index * (rapidi.width - width) / 5; width: 46; height: 46; raggio: 14
                    base: v.on ? Tema.i.accento : Tema.i.schedaForte; sopra: v.on ? "transparent" : Tema.i.scelto
                    attivo: v.c
                    nome: v.n + ", " + v.s
                    onClic: v.f()
                    Icona { anchors.centerIn: parent; lato: 21; d: tg.v.d; colore: tg.v.on ? Tema.i.suAccento : Tema.i.testo }
                    HoverHandler { onHoveredChanged: if (hovered) rapidi.sotto = tg.index; else if (rapidi.sotto === tg.index) rapidi.sotto = -1 }
                }
            }
            // nome e stato di quello sotto il mouse; altrimenti la rete
            Testo {
                readonly property var v: rapidi.voci[Math.max(0, rapidi.sotto)]
                y: 55; width: parent.width; corpo: 14; color: Tema.i.tenue; text: v.n + ", " + v.s
            }
        }
        Item { width: 1; height: 14 }
        Filo { width: parent.width }
        Item { width: 1; height: 10 }
        RigaLivello { nome: "Volume"; d: Suono.icona; valore: Suono.muto ? 0 : Suono.volume; onMosso: v => Suono.imposta(v); onTocco: Suono.alternaMuto() }
        RigaLivello { nome: "Microphone"; d: Suono.ingresso?.audio?.muted ? Icone.microfonoMuto : Icone.microfono; valore: Suono.ingresso?.audio?.muted ? 0 : Suono.microfono; onMosso: v => Suono.impostaMic(v); onTocco: { if (Suono.ingresso?.audio) Suono.ingresso.audio.muted = !Suono.ingresso.audio.muted; } }
        RigaLivello { visible: Luce.disponibile; nome: "Brightness"; d: Icone.sole; toccabile: false; valore: Luce.valore; onMosso: v => Luce.imposta(v) }
    }

    // Fili tra le parti
    Rectangle { visible: !root.lato; x: 316; width: Tema.px; height: parent.height; color: Tema.i.filo }
    Rectangle { visible: !root.lato; x: 659; width: Tema.px; height: parent.height; color: Tema.i.filo }
    Filo { visible: !root.lato; x: cal.x + 24; width: cal.width - 48; y: root.height - 82 }
    Filo { visible: root.lato; x: 24; width: parent.width - 48; y: cal.y - 4 }
    Filo { visible: root.lato; x: 24; width: parent.width - 48; y: stato.y - 9 }
    Filo { visible: root.lato; x: 24; width: parent.width - 48; y: avv.y + 5 }
}

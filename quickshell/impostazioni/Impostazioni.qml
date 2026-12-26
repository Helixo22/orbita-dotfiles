import QtQuick
import Quickshell
import Quickshell.Io
import qs.core
import qs.ui

FloatingWindow {
    id: win
    title: "Orbita Settings"
    color: Tema.t.finestra
    implicitWidth: 1350
    implicitHeight: 850
    minimumSize: Qt.size(420, 360)
    // affiancata in uno spazio stretto: la colonna a sinistra mostra solo le icone
    readonly property bool stretta: width < 900
    readonly property real colonna: stretta ? 64 : 264
    onVisibleChanged: if (!visible) Stato.impostazioni = false

    readonly property var sezioni: [
        { n: "Appearance", d: Icone.pennello, c: aspetto },
        { n: "Island", d: Icone.pillola, c: isola },
        { n: "Notifications", d: Icone.campana, c: avvisi },
        { n: "Display", d: Icone.sole, c: schermo },
        { n: "Sound", d: Icone.volume, c: audio },
        { n: "Network", d: Icone.wifi, c: rete },
        { n: "Performance", d: Icone.gioco, c: prestazioni },
        { n: "Shortcuts", d: Icone.tastiera, c: tasti }
    ]
    readonly property var corrente: sezioni.find(s => s.n === Stato.sezione) ?? sezioni[0]
    function gira(p) { const i = sezioni.indexOf(corrente); Stato.sezione = sezioni[(i + p + sezioni.length) % sezioni.length].n; }

    Item {
        anchors.fill: parent
        focus: true
        Keys.onEscapePressed: Stato.impostazioni = false
        Keys.onDownPressed: win.gira(1)
        Keys.onUpPressed: win.gira(-1)

        Rectangle { width: win.colonna; height: parent.height; color: Tema.scuro ? Qt.rgba(0, 0, 0, .22) : Qt.rgba(18/255, 24/255, 38/255, .035) }
        Testo { visible: !win.stretta; x: 28; y: 28; corpo: 19; font.weight: 600; color: Tema.t.testo; text: "Settings" }
        Item {
            x: win.stretta ? 10 : 14; y: win.stretta ? 20 : 72; width: win.colonna - 2 * x; height: win.sezioni.length * 44
            Rectangle {
                width: parent.width; height: 42; radius: 12; color: Tema.t.scelto
                y: win.sezioni.indexOf(win.corrente) * 44
                Behavior on y { enabled: Tema.anima; NumberAnimation { duration: 240; easing.type: Easing.BezierSpline; easing.bezierCurve: Tema.morbida } }
            }
            Repeater {
                model: win.sezioni
                Tasto {
                    id: voce
                    required property var modelData
                    required property int index
                    readonly property bool on: modelData.n === win.corrente.n
                    y: index * 44; width: parent.width; height: 42; raggio: 12; sopra: Tema.t.scelto
                    nome: modelData.n
                    onClic: Stato.sezione = modelData.n
                    Icona { x: win.stretta ? 11 : 14; anchors.verticalCenter: parent.verticalCenter; lato: 21; d: voce.modelData.d; colore: voce.on ? Tema.t.testo : Tema.t.tenue }
                    Testo { visible: !win.stretta; x: 48; anchors.verticalCenter: parent.verticalCenter; corpo: 16.5; color: voce.on ? Tema.t.testo : Tema.t.tenue; text: voce.modelData.n }
                }
            }
        }
        Rectangle { x: win.colonna; width: Tema.px; height: parent.height; color: Tema.t.filo }
        Flickable {
            id: scorri
            x: win.colonna + 1; width: parent.width - x; height: parent.height
            contentHeight: col.height + 80
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            Column {
                id: col
                x: (scorri.width - width) / 2; y: 32; width: Math.min(1240, scorri.width - (win.stretta ? 40 : 96))
                spacing: 24
                Testo { corpo: 33; font.weight: 600; color: Tema.t.testo; text: win.corrente.n }
                Loader {
                    id: pagina
                    width: parent.width
                    sourceComponent: win.corrente.c
                    onLoaded: { scorri.contentY = 0; if (Tema.anima) entra.restart(); }
                    transform: Translate { id: sp }
                    ParallelAnimation {
                        id: entra
                        NumberAnimation { target: pagina; property: "opacity"; from: 0; to: 1; duration: 240; easing.type: Easing.OutCubic }
                        NumberAnimation { target: sp; property: "y"; from: 14; to: 0; duration: 380; easing.type: Easing.BezierSpline; easing.bezierCurve: Tema.morbida }
                    }
                }
            }
        }
        Rectangle {
            visible: scorri.contentHeight > scorri.height
            x: parent.width - 9; width: 4; radius: 2; color: Tema.t.pista
            y: 8 + (parent.height - 16) * scorri.visibleArea.yPosition; height: (parent.height - 16) * scorri.visibleArea.heightRatio
        }
    }

    Component {
        id: aspetto
        Column {
            spacing: 32
            Anteprima { width: parent.width }
            Colonne {
            Gruppo {
                Riga { prima: true; titolo: "Mode"; nota: "Also kitty and GTK apps"; Segmenti { voci: ["Dark", "Light"]; scelta: Opz.scuro ? 0 : 1; onScelto: i => Opz.scuro = i === 0 } }
                Riga {
                    titolo: "Accent"; nota: Tema.acc.nome
                    Repeater {
                        model: Tema.ordineAccenti
                        Tasto {
                            id: ac
                            required property int modelData
                            readonly property var tinta: Tema.accenti[modelData]
                            width: 28; height: 28; raggio: 9; base: Opz.scuro ? tinta.d : tinta.l; sopra: Tema.t.scelto
                            nome: tinta.nome
                            onClic: Opz.accento = modelData
                            Rectangle { anchors.fill: parent; anchors.margins: -4; radius: 13; color: "transparent"; border { width: 2; color: Tema.t.testo } opacity: Opz.accento === ac.modelData ? 1 : 0; scale: Opz.accento === ac.modelData ? 1 : .8; Behavior on opacity { enabled: Tema.anima; NumberAnimation { duration: 140 } } Behavior on scale { enabled: Tema.anima; NumberAnimation { duration: 260; easing.type: Easing.BezierSpline; easing.bezierCurve: Tema.mollaA } } }
                        }
                    }
                }
                RigaValore { titolo: "Translucency"; valore: Opz.vetro; onMosso: v => Opz.vetro = v }
            }
            Gruppo {
                RigaValore { prima: true; titolo: "Corner radius"; valore: Opz.angoli; testo: Tema.raggioFinestre + " px"; onMosso: v => Opz.angoli = v }
                Riga { titolo: "Border"; Segmenti { voci: ["Thin", "Medium", "Thick"]; scelta: Opz.bordo - 1; onScelto: i => Opz.bordo = i + 1 } }
                Riga { titolo: "Bar and panel size"; nota: "The shell restarts for a second"; Segmenti { readonly property var v: [.8, .85, .9]; voci: ["Small", "Medium", "Large"]; scelta: v.findIndex(x => Math.abs(x - Opz.scala) < .01); onScelto: i => { if (i === scelta) return; Opz.scala = v[i]; riavvia.start(); } } }
            }
            }
            Timer { id: riavvia; interval: 700; onTriggered: Sistema.script("orbita", ["riavvia"]) }
        }
    }
    Component {
        id: isola
        Colonne {
            Gruppo {
                titolo: "At rest"
                Riga { prima: true; titolo: "Now playing"; nota: "Cover, progress and title beside the clock"; Interruttore { nome: "Now playing"; acceso: Opz.musica; onClic: Opz.musica = !Opz.musica } }
                Riga { titolo: "Date"; nota: "Shown with the time"; Interruttore { nome: "Date"; acceso: Opz.data; onClic: Opz.data = !Opz.data } }
                Riga { titolo: "Keep visible in fullscreen"; nota: "When off, touch the screen edge to bring it back"; Interruttore { nome: "Keep visible in fullscreen"; acceso: Opz.fissa; onClic: Opz.fissa = !Opz.fissa } }
                Riga { titolo: "Tray icons"; nota: "Background apps, on the horizontal bar"; Interruttore { nome: "Tray icons"; acceso: Opz.tray; onClic: Opz.tray = !Opz.tray } }
            }
            Gruppo {
                titolo: "Try it"
                Riga {
                    prima: true; titolo: "Open for a moment"
                    Pulsante { testo: "Music"; onClic: Stato.mostra("media", 3500) }
                    Pulsante { testo: "Volume"; onClic: Stato.mostra("audio", 3500) }
                    Pulsante { testo: "Headphones"; onClic: Stato.mostra("cuffie", 3500) }
                }
            }
        }
    }
    Component {
        id: avvisi
        Colonne {
            Gruppo {
            titolo: "Behaviour"
            Riga { prima: true; titolo: "Do not disturb"; nota: "The control panel keeps them for later"; Interruttore { nome: "Do not disturb"; acceso: Opz.nonDisturbare; onClic: Opz.nonDisturbare = !Opz.nonDisturbare } }
            Riga { titolo: "Stay on screen"; nota: "Hover a notification to keep it open"; Segmenti { readonly property var v: [3, 5, 8]; voci: ["3 s", "5 s", "8 s"]; scelta: v.indexOf(Opz.durataAvvisi); onScelto: i => Opz.durataAvvisi = v[i] } }
            }
            Gruppo {
            titolo: "Try it"
            Riga { prima: true; titolo: "Test notification"; Pulsante { testo: "Send"; onClic: Sistema.esegui(["notify-send", "-a", "Orbita", "Test notification", "This is how notifications look"]) } }
            }
        }
    }
    Component {
        id: schermo
        Column {
            spacing: 32
            Component.onCompleted: Luce.prepara()
            Colonne {
            Gruppo {
                titolo: "Light"
                RigaValore { prima: true; titolo: "Brightness"; nota: Luce.disponibile ? "Monitors that support DDC/CI" : Luce.cercato ? "Looking for a supported monitor" : ""; attivo: Luce.disponibile; valore: Luce.valore; onMosso: v => Luce.imposta(v) }
                Riga { titolo: "Night light"; nota: "Warmer colours"; Interruttore { nome: "Night light"; acceso: Opz.luceNotte; onClic: Opz.luceNotte = !Opz.luceNotte } }
                RigaValore { titolo: "Colour temperature"; attivo: Opz.luceNotte; valore: (Opz.temperatura - 2500) / 3500; testo: Opz.temperatura + " K"; onMosso: v => Opz.temperatura = Math.round((2500 + v * 3500) / 100) * 100 }
            }
            Gruppo {
                titolo: "Wallpaper"
                Riga { prima: true; titolo: "Animated wallpaper"; nota: "Managed by wp-penguin"; Pulsante { testo: "Open"; onClic: Sistema.esegui(["wp-penguin"]) } }
            }
            }
            Column {
                width: parent.width; spacing: 14
                Testo { corpo: 16; color: Tema.t.tenue; text: "Lock screen and performance mode" }
                Row {
                    spacing: 18
                    Repeater {
                        model: ["orbita", "onde", "dalia"]
                        Tasto {
                            id: sf
                            required property string modelData
                            readonly property string etichetta: ({ orbita: "Orbit", onde: "Waves", dalia: "Dahlia" })[modelData]
                            width: (col.width - 36) / 3; height: width * .5625 + 34; raggio: 20; sopra: "transparent"
                            nome: etichetta
                            onClic: Opz.sfondo = modelData
                            Foto { id: ft; width: parent.width; height: parent.width * .5625; radius: 20; src: Tema.sfondo(sf.modelData); d: Icone.immagine }
                            Rectangle { anchors.fill: ft; radius: 20; color: "transparent"; border { width: 3; color: Tema.t.testo } opacity: Opz.sfondo === sf.modelData ? 1 : sf.hover ? .4 : 0; Behavior on opacity { enabled: Tema.anima; NumberAnimation { duration: 140 } } }
                            Testo { anchors.bottom: parent.bottom; corpo: 16; color: Tema.t.testo; text: sf.etichetta }
                        }
                    }
                }
            }
        }
    }
    Component {
        id: audio
        Colonne {
            Gruppo {
                titolo: "Levels"
                RigaValore { prima: true; d: Icone.volume; titolo: "Output"; nota: Suono.uscita ? Suono.nome(Suono.uscita) : "No device"; valore: Suono.muto ? 0 : Suono.volume; onMosso: v => Suono.imposta(v) }
                RigaValore { d: Icone.microfono; titolo: "Microphone"; nota: Suono.ingresso ? Suono.nome(Suono.ingresso) : "No device"; attivo: !!Suono.ingresso; valore: Suono.microfono; onMosso: v => Suono.impostaMic(v) }
            }
            Gruppo {
                titolo: "Output device"
                Repeater {
                    model: Suono.uscite
                    Tasto {
                        id: us
                        required property int index
                        required property var modelData
                        readonly property bool on: modelData === Suono.uscita
                        width: parent.width; height: 52; raggio: 12; sopra: Tema.t.fondino
                        nome: Suono.nome(modelData)
                        onClic: Suono.scegli(modelData)
                        Rectangle { visible: us.index > 0; width: parent.width; height: Tema.px; color: Tema.t.filo }
                        Icona { x: 0; anchors.verticalCenter: parent.verticalCenter; lato: 22; colore: us.on ? Tema.t.testo : Tema.t.tenue; d: /head|cuffi|pro x/i.test(us.nome) ? Icone.cuffie : Icone.volume }
                        Testo { x: 36; width: parent.width - 120; anchors.verticalCenter: parent.verticalCenter; color: Tema.t.testo; text: us.nome }
                        Testo { anchors { right: parent.right; rightMargin: 0; verticalCenter: parent.verticalCenter } corpo: 15; color: Tema.t.tenue; text: us.on ? "In use" : "" }
                    }
                }
            }
        }
    }
    Component {
        id: rete
        Colonne {
            Gruppo {
                titolo: "Connections"
                Riga { prima: true; d: Icone.cavo; titolo: "Wired"; nota: Sistema.cavo ? "Connected" : "Not connected" }
                Riga { d: Icone.wifi; titolo: "Wi-Fi"; nota: !Sistema.wifi ? "No Wi-Fi adapter" : !Sistema.wifiAttivo ? "Off" : Sistema.rete ? "Connected to " + Sistema.rete.name : "On"; Interruttore { nome: "Wi-Fi"; attivo: !!Sistema.wifi; acceso: Sistema.wifiAttivo && !!Sistema.wifi; onClic: Sistema.alternaWifi() } }
                Riga { d: Icone.bluetooth; titolo: "Bluetooth"; nota: !Sistema.bt ? "No Bluetooth adapter" : Sistema.btAttivo ? "On" : "Off"; Interruttore { nome: "Bluetooth"; attivo: !!Sistema.bt; acceso: Sistema.btAttivo; onClic: Sistema.alternaBt() } }
            }
            Gruppo {
                titolo: "Wi-Fi networks"
                Repeater {
                    model: Sistema.wifi && Sistema.wifiAttivo ? Sistema.wifi.networks.values.filter(n => n.known || n.connected) : []
                    Tasto {
                        id: rt
                        required property int index
                        required property var modelData
                        width: parent.width; height: 52; raggio: 12; sopra: Tema.t.fondino
                        nome: modelData.name
                        onClic: modelData.connected ? modelData.disconnect() : modelData.connect()
                        Rectangle { visible: rt.index > 0; width: parent.width; height: Tema.px; color: Tema.t.filo }
                        Icona { x: 0; anchors.verticalCenter: parent.verticalCenter; lato: 22; colore: rt.modelData.connected ? Tema.t.testo : Tema.t.tenue; d: Icone.wifi }
                        Testo { x: 36; width: parent.width - 160; anchors.verticalCenter: parent.verticalCenter; color: Tema.t.testo; text: rt.modelData.name }
                        Testo { anchors { right: parent.right; rightMargin: 0; verticalCenter: parent.verticalCenter } corpo: 15; color: Tema.t.tenue; text: rt.modelData.stateChanging ? "One moment…" : rt.modelData.connected ? (rt.hover ? "Disconnect" : "Connected") : rt.hover ? "Connect" : "" }
                    }
                }
                Riga { titolo: "Join another network"; nota: "Opens nmtui in the terminal"; Pulsante { testo: "Open"; onClic: Sistema.esegui(["kitty", "-e", "nmtui"]) } }
            }
        }
    }
    Component {
        id: prestazioni
        Colonne {
            Gruppo {
                titolo: "Mode"
                Riga { prima: true; titolo: "Performance mode"; nota: "Super + Shift + G"; Interruttore { nome: "Performance mode"; acceso: Gioco.attivo; onClic: Gioco.alterna() } }
                Riga { titolo: "Turn on with games"; nota: "When a Steam game or gamescope opens"; Interruttore { nome: "Turn on with games"; acceso: Opz.giocoAuto; onClic: Opz.giocoAuto = !Opz.giocoAuto } }
                Riga { titolo: "Reduce motion"; nota: "Glass and shadows stay"; Interruttore { nome: "Reduce motion"; acceso: Opz.animazioniRidotte; onClic: Opz.animazioniRidotte = !Opz.animazioniRidotte } }
            }
            Gruppo {
                titolo: "What it changes"
                Repeater {
                    model: [["Blur, shadows and animations", "On", "Off"], ["Animated wallpaper", "Running", "Stopped"], ["GameMode", "Idle", "Active"], ["Power profile", "Yours", "Performance"]]
                    Riga { id: cz; required property var modelData; required property int index; prima: index === 0; height: 54; titolo: modelData[0]; Testo { corpo: 16; color: Gioco.attivo ? Tema.t.testo : Tema.t.tenue; text: cz.modelData[Gioco.attivo ? 2 : 1] } }
                }
            }
        }
    }
    Component {
        id: tasti
        Column {
            id: tc
            property var gruppi: []
            readonly property bool larga: width >= 1040
            // due colonne equilibrate: ogni gruppo va in quella più corta
            readonly property var colonne: {
                if (!larga) return [gruppi];
                const c = [[], []], h = [0, 0];
                for (const g of gruppi) { const i = h[0] <= h[1] ? 0 : 1; c[i].push(g); h[i] += g.v.length + 1.2; }
                return c;
            }
            // lette da Hyprland, quindi sempre uguali a keybinds.lua
            Process {
                running: true
                command: ["hyprctl", "binds", "-j"]
                stdout: StdioCollector {
                    onStreamFinished: {
                        const g = {}, nomi = { left: "←", right: "→", up: "↑", down: "↓", RETURN: "Enter", SPACE: "Space", grave: "`", ESCAPE: "Esc", COMMA: ",", PERIOD: "." };
                        for (const b of JSON.parse(text)) {
                            const p = (b.description || "").split("|");
                            if (p.length < 2) continue;
                            let k = p[2] ? p[2].split(" + ") : [[64, "Super"], [4, "Ctrl"], [8, "Alt"], [1, "Shift"]].filter(m => b.modmask & m[0]).map(m => m[1]).concat([nomi[b.key] || b.key]);
                            k = k.map(x => ({ SUPER: "Super", SHIFT: "Shift", CTRL: "Ctrl", ALT: "Alt" })[x] || x);
                            (g[p[0]] = g[p[0]] || []).push({ nome: p[1], tasti: k });
                        }
                        tc.gruppi = Object.keys(g).map(n => ({ n: n, v: g[n] }));
                    }
                }
            }
            Row { spacing: 64
            Repeater { model: tc.colonne
            Column { id: cl; required property var modelData; width: tc.larga ? (tc.width - 64) / 2 : tc.width; spacing: 32
            Repeater {
                model: cl.modelData
                Gruppo {
                    id: gr
                    required property var modelData
                    titolo: modelData.n
                    Repeater {
                        model: gr.modelData.v
                        Riga {
                            id: kb
                            required property var modelData
                            required property int index
                            prima: index === 0; height: 48
                            titolo: modelData.nome
                            Row {
                                spacing: 6
                                Repeater {
                                    model: kb.modelData.tasti
                                    Rectangle { id: kk; required property string modelData; width: Math.max(34, kt.implicitWidth + 20); height: 30; radius: 7; color: Tema.t.fondino; border { width: Tema.px; color: Tema.t.filo } Testo { id: kt; anchors.centerIn: parent; corpo: 14; color: Tema.t.tenue; text: kk.modelData } }
                                }
                            }
                        }
                    }
                }
            }
            }
            }
            }
        }
    }
}

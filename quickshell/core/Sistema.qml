pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import Quickshell.Networking
import Quickshell.Bluetooth

// Rete, Bluetooth, luce notte, caffeina, orologio e aspetto delle altre app
Singleton {
    id: root
    readonly property string bin: Quickshell.shellPath("../bin")
    readonly property alias ora: orologio.date
    readonly property var lingua: Qt.locale("en_GB")
    property bool caffeina: false

    readonly property var wifi: Networking.devices.values.find(d => d.type === DeviceType.Wifi) ?? null
    readonly property var cavo: Networking.devices.values.find(d => d.type === DeviceType.Wired && d.connected) ?? null
    readonly property bool wifiAttivo: Networking.wifiEnabled
    readonly property var rete: wifi ? (wifi.networks.values.find(n => n.connected) ?? null) : null
    readonly property string iconaRete: !rete ? (cavo ? Icone.cavo : Icone.wifiSpento) : rete.signalStrength > .6 ? Icone.wifi : rete.signalStrength > .3 ? Icone.wifiMedio : Icone.wifiBasso
    readonly property var bt: Bluetooth.defaultAdapter
    readonly property bool btAttivo: bt?.enabled ?? false

    function alternaWifi() { Networking.wifiEnabled = !Networking.wifiEnabled; }
    function alternaBt() { if (bt) bt.enabled = !bt.enabled; }
    function esegui(cmd) { Quickshell.execDetached(cmd); }
    // app ridisegnate per restare leggibili anche piccole
    readonly property var ridisegnate: ({ zen: "zen" })
    function tessera(id) { const f = ridisegnate[id]; return f ? String(Qt.resolvedUrl("../assets/app/" + f + ".svg")) : ""; }
    // icone che Qt disegnerebbe con un quadrato nero: bin/orbita-icone le converte in PNG
    readonly property string cache: (Quickshell.env("XDG_CACHE_HOME") || Quickshell.env("HOME") + "/.cache") + "/orbita/icone"
    property var convertite: ({})
    Process {
        running: true
        command: [root.bin + "/orbita-icone"]
        stdout: StdioCollector { onStreamFinished: { const c = {}; for (const n of text.trim().split("\n")) if (n) c[n] = true; root.convertite = c; } }
    }
    // icona del tema, con ripieghi se il nome non esiste
    function icona(n) { return convertite[n] ? "file://" + cache + "/" + n + ".png" : Quickshell.iconPath(n || "", true) || Quickshell.iconPath("application-x-executable", true) || Quickshell.iconPath("application-default-icon", true); }
    // il conteggio rende la ricerca reattiva: si ripete quando le app finiscono di caricarsi
    function voce(id) { return id && DesktopEntries.applications.values.length ? DesktopEntries.heuristicLookup(id) : null; }
    function voceApp(t) { return voce(t?.wayland?.appId); }
    function mia(t) { return t?.wayland?.appId === "org.quickshell"; }
    function nomeApp(t) { return mia(t) ? "Settings" : voceApp(t)?.name || t?.title || ""; }
    function iconaApp(t) { return mia(t) ? icona("preferences-system") : tessera(t?.wayland?.appId) || icona(voceApp(t)?.icon || t?.wayland?.appId); }
    // una finestra per ogni app tra quelle date: se un'app ne ha più d'una, l'ultima usata
    function appDi(l) {
        const g = {}, ordine = [];
        for (const t of l) { const k = t?.wayland?.appId || t?.address || ""; if (!g[k]) { g[k] = []; ordine.push(k); } g[k].push(t); }
        return ordine.map(k => ultima(g[k]));
    }
    // l'ultima finestra usata tra quelle date
    function ultima(l) { return l.find(x => x.activated) ?? [...l].sort((a, b) => (a.lastIpcObject?.focusHistoryID ?? 99) - (b.lastIpcObject?.focusHistoryID ?? 99))[0] ?? null; }
    // schermo intero vero (video, giochi), non la semplice massimizzazione
    function pieno(monitor) {
        const a = Hyprland.monitors.values.find(m => m.name === monitor)?.activeWorkspace;
        return !!a && a.hasFullscreen && a.toplevels.values.some(t => t.wayland?.fullscreen);
    }
    function script(nome, args) { Quickshell.execDetached([bin + "/" + nome].concat(args || [])); }

    SystemClock { id: orologio; precision: SystemClock.Minutes }
    Connections { target: Opz; function onTemperaturaChanged() { if (Opz.luceNotte) tinta.restart(); } }
    Timer { id: tinta; interval: 250; onTriggered: { notte.running = false; notte.running = Qt.binding(() => Opz.luceNotte); } }
    Process { id: notte; command: ["hyprsunset", "-t", String(Opz.temperatura)]; running: Opz.luceNotte }

    // Hyprland: stesso codice per l'applicazione immediata e per il prossimo avvio
    function esa(c, a) { return "rgba(" + String(c).slice(-6) + a + ")"; }
    readonly property string bordi: `border_size = ${Opz.bordo}, col = { active_border = { colors = { "${esa(Tema.t.accento, "ff")}", "${esa(Tema.t.accento, "59")}" }, angle = 45 }, inactive_border = "${Opz.scuro ? "rgba(ffffff38)" : "rgba(12182638)"}" }`
    function luaNormale() {
        const s = Opz.scuro;
        return `hl.config({ general = { gaps_in = 4, gaps_out = 10, ${bordi} }, `
            + `decoration = { rounding = ${Tema.raggioFinestre}, inactive_opacity = 0.96, blur = { enabled = true, size = 6, passes = 3, vibrancy = 0.22, noise = 0.012 }, shadow = { enabled = true, range = 20, render_power = 3, color = "${s ? "rgba(00000052)" : "rgba(19285029)"}" } }, `
            + `animations = { enabled = ${Opz.animazioniRidotte ? "false" : "true"} } })`;
    }
    readonly property string luaGioco: `hl.config({ general = { gaps_in = 2, gaps_out = 4, ${bordi} }, decoration = { rounding = 0, inactive_opacity = 1.0, blur = { enabled = false }, shadow = { enabled = false } }, animations = { enabled = false } })`

    function applicaHypr() { esegui(["hyprctl", "eval", Gioco.attivo ? luaGioco : luaNormale()]); }
    function applicaTutto() {
        hyprFile.setText("-- Generato da Orbita, non modificare\n" + luaNormale() + "\n");
        applicaHypr();
        script("orbita-tema", [Opz.scuro ? "scuro" : "chiaro", String(Tema.t.accento), String(Tema.t.suAccento), (1 - (1 - .5) * Opz.vetro - .1).toFixed(2), Opz.sfondo]);
    }
    FileView { id: hyprFile; path: Opz.cartella + "/hypr.lua"; printErrors: false }
    Timer { id: ritardo; interval: 250; onTriggered: root.applicaTutto() }
    Connections {
        target: Opz
        function onScuroChanged() { ritardo.restart(); }
        function onAccentoChanged() { ritardo.restart(); }
        function onVetroChanged() { ritardo.restart(); }
        function onAngoliChanged() { ritardo.restart(); }
        function onSfondoChanged() { ritardo.restart(); }
        function onBordoChanged() { ritardo.restart(); }
        function onAnimazioniRidotteChanged() { ritardo.restart(); }
    }
    Connections {
        target: Hyprland
        function onRawEvent(e) { if (e.name === "configreloaded" && Gioco.attivo) root.applicaHypr(); else if (e.name === "activewindowv2" || e.name === "movewindowv2") storia.restart(); }
    }
    Timer { id: storia; interval: 120; onTriggered: Hyprland.refreshToplevels() }
    // Cuffie Bluetooth collegate
    property string cuffieNome: ""
    property real cuffieCarica: -1
    Instantiator {
        model: Bluetooth.devices
        delegate: Connections {
            required property var modelData
            target: modelData
            function onConnectedChanged() {
                if (!modelData.connected || !String(modelData.icon).includes("audio")) return;
                root.cuffieNome = modelData.name;
                root.cuffieCarica = Qt.binding(() => modelData.batteryAvailable ? modelData.battery : -1);
                Stato.mostra("cuffie", 3200);
            }
        }
    }
    Component.onCompleted: ritardo.restart()
}

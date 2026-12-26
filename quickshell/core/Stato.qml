pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Hyprland

// Cosa mostra l'isola, e su quale monitor
Singleton {
    id: root
    property string aperto: ""        // pannello aperto dall'utente
    property string lampo: ""         // attività che appare e se ne va da sola
    property string schermo: Hyprland.focusedMonitor?.name ?? ""
    property bool impostazioni: false
    property string sezione: "Appearance"
    property bool barra: true
    property bool velo: false         // attenuazione prima del blocco

    // A schermo intero: monitor su cui barra e isola sono state richiamate col mouse
    property string svelato: ""
    property int sopra: 0             // superfici della barra sotto il mouse
    function svela(m) { svelato = m; nascondi.interval = 1600; nascondi.restart(); }
    function copri(m) { if (svelato === m) { svelato = ""; nascondi.stop(); } }
    function tocca(si) { sopra = Math.max(0, sopra + (si ? 1 : -1)); nascondi.interval = 650; if (sopra > 0) nascondi.stop(); else if (svelato !== "") nascondi.restart(); }
    onApertoChanged: if (aperto === "" && svelato !== "" && sopra === 0) nascondi.restart()
    Timer { id: nascondi; interval: 650; onTriggered: { if (root.aperto !== "") return; root.svelato = ""; } }
    property real altoAvviso: 200    // la notifica verticale dice quanto è alta
    // altezza dell'isola compatta nella sidebar: ora, con o senza musica
    function altezzaLato(monitor) {
        if (Registra.attiva && schermo === monitor) return 126;
        return (Media.suona && Opz.musica ? 152 : 104) + (Opz.data ? 24 : 0);
    }
    function apri(nome, monitor) {
        schermo = monitor || Hyprland.focusedMonitor?.name || schermo;
        fine.stop(); lampo = "";
        aperto = nome;
    }
    function chiudi() { aperto = ""; }
    function alterna(nome, monitor) { aperto === nome ? chiudi() : apri(nome, monitor); }
    function mostra(nome, ms) {
        if (aperto !== "") return;
        schermo = Hyprland.focusedMonitor?.name || schermo;
        lampo = nome;
        fine.interval = ms; fine.restart();
    }
    function trattieni(si) { if (lampo === "") return; if (si) fine.stop(); else fine.restart(); }
    function finisci() { fine.stop(); lampo = ""; }
    function apriImpostazioni(sez) { if (sez) sezione = sez; chiudi(); impostazioni = true; }
    Timer { id: fine; onTriggered: root.lampo = "" }
}

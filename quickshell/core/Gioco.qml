pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland

// Modalità prestazioni: spegne gli effetti, ferma lo sfondo animato,
// chiede GameMode e il profilo energetico "performance".
Singleton {
    id: root
    readonly property bool attivo: Opz.gioco || automatico
    readonly property bool giocoAperto: Hyprland.toplevels.values.some(t => /^(steam_app_|gamescope)/.test(t.wayland?.appId ?? ""))
    readonly property bool automatico: Opz.giocoAuto && giocoAperto
    property bool avviato: false

    function alterna() { Opz.gioco = !Opz.gioco; }

    // gamemoded -r tiene GameMode attivo finché il processo vive
    Process { command: ["gamemoded", "-r"]; running: root.attivo }

    onAttivoChanged: {
        if (!avviato) return;
        Sistema.applicaHypr();
        Sistema.script("orbita-gioco", [attivo ? "on" : "off"]);
        if (Stato.aperto === "") Stato.mostra("gioco", 2200);
    }
    Component.onCompleted: {
        avviato = true;
        if (attivo) Sistema.script("orbita-gioco", ["on"]);
    }
}

//@ pragma UseQApplication
//@ pragma Env QS_NO_RELOAD_POPUP=1
//@ pragma Env QSG_RENDER_LOOP=threaded
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import qs.core
import qs.barra
import qs.isola
import qs.panoramica
import qs.impostazioni

ShellRoot {
    id: root
    Variants { model: Quickshell.screens; Barra {} }
    Variants { model: Quickshell.screens; Isola {} }
    Variants { model: Quickshell.screens; Fuori {} }
    Variants { model: Quickshell.screens; Bordo {} }
    Variants { model: Quickshell.screens; Fondo {} }
    Variants { model: Quickshell.screens; Panoramica {} }
    Variants { model: Quickshell.screens; Velo {} }
    LazyLoader { active: Stato.impostazioni; Impostazioni {} }

    // tiene vivi i servizi che lavorano anche a pannelli chiusi
    readonly property var servizi: [Sistema.ora, Gioco.attivo, Avvisi.lista, Suono.volume]

    IpcHandler {
        target: "orbita"
        function apri(nome: string): void { Stato.alterna(nome); }
        function chiudi(): void { Stato.chiudi(); }
        function impostazioni(sezione: string): void { if (Stato.impostazioni && Stato.sezione === sezione) Stato.impostazioni = false; else Stato.apriImpostazioni(sezione); }
        function prestazioni(): void { Gioco.alterna(); }
        function tema(): void { Opz.scuro = !Opz.scuro; }
        function registra(): void { Registra.alterna(); }
        function barra(): void { Stato.barra = !Stato.barra; }
        function velo(si: bool): void { Stato.velo = si; }
        function prova(nome: string): void { Stato.mostra(nome, 3500); }
        function stato(): string { return JSON.stringify({ aperto: Stato.aperto, lampo: Stato.lampo, schermo: Stato.schermo, prestazioni: Gioco.attivo, scuro: Opz.scuro, luce: Luce.disponibile, brano: Media.titolo }); }
    }
}

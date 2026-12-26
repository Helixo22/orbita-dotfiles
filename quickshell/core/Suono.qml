pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Pipewire

Singleton {
    id: root
    readonly property var uscita: Pipewire.defaultAudioSink
    readonly property var ingresso: Pipewire.defaultAudioSource
    readonly property var uscite: Pipewire.nodes.values.filter(n => n.isSink && !n.isStream && n.audio)
    readonly property real volume: uscita?.audio?.volume ?? 0
    readonly property bool muto: uscita?.audio?.muted ?? false
    readonly property string icona: muto ? Icone.volumeMuto : volume > .5 ? Icone.volume : volume > .02 ? Icone.volumeBasso : Icone.volumeZero
    readonly property real microfono: ingresso?.audio?.volume ?? 0
    property bool interno: false      // cambio fatto dalla shell: niente avviso
    property bool pronto: false

    PwObjectTracker { objects: [root.uscita, root.ingresso].filter(n => n) }

    function imposta(v) { if (!uscita?.audio) return; interno = true; quiete.restart(); uscita.audio.muted = false; uscita.audio.volume = Math.max(0, Math.min(1, v)); }
    function impostaMic(v) { if (ingresso?.audio) { ingresso.audio.muted = false; ingresso.audio.volume = Math.max(0, Math.min(1, v)); } }
    function alternaMuto() { if (uscita?.audio) uscita.audio.muted = !uscita.audio.muted; }
    function scegli(n) { Pipewire.preferredDefaultAudioSink = n; }
    function nome(n) { return n.nickname || n.description || n.name; }

    function avvisa() { if (pronto && !interno) Stato.mostra("volume", 1500); }
    onVolumeChanged: avvisa()
    onMutoChanged: avvisa()
    onUscitaChanged: { pronto = false; assesta.restart(); }
    Timer { id: quiete; interval: 500; onTriggered: root.interno = false }
    Timer { id: assesta; interval: 1500; running: true; onTriggered: root.pronto = true }
}

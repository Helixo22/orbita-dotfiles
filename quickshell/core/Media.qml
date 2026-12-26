pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Mpris

Singleton {
    id: root
    readonly property var lettore: {
        const l = Mpris.players.values.filter(p => p.trackTitle);
        return l.find(p => p.isPlaying) ?? l.find(p => p.dbusName === ultimo) ?? l[0] ?? null;
    }
    property string ultimo: ""     // chi suonava per ultimo resta in vista anche in pausa
    onSuonaChanged: if (suona) ultimo = lettore.dbusName
    // l'app che suona, es. Zen Browser (si presenta come "Mozilla zen")
    readonly property var voce: lettore ? Sistema.voce(lettore.desktopEntry || lettore.identity) : null
    readonly property string app: voce?.name ?? lettore?.identity ?? ""
    readonly property string icona: lettore ? Sistema.tessera(lettore.desktopEntry) || Quickshell.iconPath(voce?.icon || lettore.desktopEntry || "", true) : ""
    readonly property bool suona: lettore?.isPlaying ?? false
    readonly property string titolo: lettore?.trackTitle || "Nothing playing"
    readonly property string artista: lettore ? [lettore.trackArtist, app].filter((x, i, a) => x && a.indexOf(x) === i).join(" · ") : "Play something"
    readonly property string copertina: lettore?.trackArtUrl ?? ""
    readonly property real durata: lettore?.lengthSupported ? lettore.length : 0
    readonly property real posizione: lettore?.positionSupported ? lettore.position : 0
    readonly property real avanzamento: durata > 0 ? Math.min(1, posizione / durata) : 0
    property int osservatori: 0   // quante viste mostrano la posizione

    function tempo(s) { s = Math.max(0, Math.floor(s)); return Math.floor(s / 60) + ":" + String(s % 60).padStart(2, "0"); }
    function vai(f) { if (lettore?.canSeek && durata > 0) lettore.position = f * durata; }
    function alterna() { if (lettore?.canTogglePlaying) lettore.togglePlaying(); }
    function avanti() { if (lettore?.canGoNext) lettore.next(); }
    function indietro() { if (lettore?.canGoPrevious) lettore.previous(); }

    // MPRIS non notifica la posizione: la si rilegge solo se qualcuno la guarda
    Timer { interval: 500; repeat: true; running: root.osservatori > 0 && root.suona; onTriggered: root.lettore?.positionChanged() }
}

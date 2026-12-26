pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Notifications

Singleton {
    id: root
    readonly property var lista: server.trackedNotifications.values
    property var ultima: null

    function pulisci() { for (const n of [...lista]) n.dismiss(); }
    function azione(n) { return n?.actions.find(a => a.identifier === "default") ?? n?.actions[0] ?? null; }
    function etichetta(a) { return !a || a.identifier === "default" || !a.text ? "Open" : a.text; }
    function immagine(n) {
        const i = n ? (n.image || (n.appIcon ? Quickshell.iconPath(n.appIcon, true) : "")) : "";
        // i file veri vanno letti come file: il caricatore di icone li renderebbe minuscoli
        const f = i.replace(/^image:\/\/icon\/(?=\/)/, "file://");
        return f.startsWith("/") ? "file://" + f : f;
    }

    NotificationServer {
        id: server
        keepOnReload: true
        bodySupported: true
        actionsSupported: true
        imageSupported: true
        persistenceSupported: true
        onNotification: n => {
            n.tracked = !n.transient || !Opz.nonDisturbare;
            // la conferma di qualcosa che hai appena fatto (screenshot, registrazione) si vede sempre
            const mia = n.appName === "Orbita" && n.hints["x-orbita-azione"];
            if (Opz.nonDisturbare && !mia && n.urgency !== NotificationUrgency.Critical) return;
            root.ultima = n;
            Stato.mostra("notifica", n.expireTimeout > 0 ? Math.max(2500, n.expireTimeout) : Opz.durataAvvisi * 1000);
        }
    }
    Connections {
        target: root.ultima
        function onClosed() { root.ultima = null; if (Stato.lampo === "notifica") Stato.finisci(); }
    }
}

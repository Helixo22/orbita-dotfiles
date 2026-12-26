import QtQuick
import Quickshell
import Quickshell.Io
import qs.core
import qs.ui
import "../core/calcolo.js" as Calcolo

Ricerca {
    id: root
    property bool aperta: false
    property bool lato: false
    onApertaChanged: if (aperta) { pronto(); lista.currentIndex = 0; lista.positionViewAtBeginning(); }
    onSposta: (dx, dy) => lista.sposta(dy)
    onConferma: usa(trovati[lista.currentIndex])
    onTestoChanged: { lista.currentIndex = 0; file = []; ricerca.running = false; attesa.restart(); }

    readonly property var strumenti: [
        { nome: "Overview", tipo: "Tool", d: Icone.griglia, tessera: "neutra", f: () => Stato.apri("panoramica") },
        { nome: "Settings", tipo: "Tool", d: Icone.ingranaggio, tessera: "impostazioni", f: () => Stato.apriImpostazioni("") },
        { nome: "Take screenshot", tipo: "Tool", d: Icone.schermata, tessera: "neutra", f: () => Sistema.script("orbita-schermata", ["area"]) },
        { nome: Registra.attiva ? "Stop recording" : "Record screen", tipo: "Tool", d: Icone.registra, tessera: "neutra", f: () => Registra.alterna() },
        { nome: "Clipboard", tipo: "Tool", d: Icone.appunti, tessera: "neutra", f: () => Stato.apri("appunti") },
        { nome: "Notes", tipo: "Tool", d: Icone.documento, tessera: "neutra", f: () => Stato.apri("note") },
        { nome: "Emoji", tipo: "Tool", d: Icone.faccina, tessera: "neutra", f: () => Stato.apri("emoji") },
        { nome: "Performance mode", tipo: "Tool", d: Icone.gioco, tessera: "verde", f: () => Gioco.alterna() },
        { nome: "Animated wallpaper", tipo: "Tool", d: Icone.immagine, tessera: "file", f: () => Sistema.esegui(["wp-penguin"]) },
        { nome: "Session", tipo: "Tool", d: Icone.spegni, tessera: "neutra", f: () => Stato.apri("sessione") }
    ]
    readonly property var conto: Calcolo.calcola(testo)
    // file per nome, cercati quando smetti di scrivere
    property var file: []
    Timer { id: attesa; interval: 180; onTriggered: { const q = root.testo.trim(); if (q.length < 3 || root.conto !== null) return; ricerca.running = false; ricerca.command = ["sh", "-c", 'timeout 2 find "$HOME" -mindepth 1 -maxdepth 5 \\( -name ".*" -o -name node_modules -o -name target -o -name __pycache__ \\) -prune -o -iname "*$1*" -printf "%y%p\\n" 2>/dev/null | head -12', "cerca", q.replace(/[\\*?\[\]]/g, "\\$&")]; ricerca.running = true; } }
    Process {
        id: ricerca
        stdout: StdioCollector {
            onStreamFinished: root.file = text.split("\n").filter(x => x).map(x => {
                const dir = x[0] === "d", p = x.slice(1), nome = p.slice(p.lastIndexOf("/") + 1), su = p.slice(0, p.lastIndexOf("/"));
                return { nome: nome, tipo: su === Quickshell.env("HOME") ? "Home" : su.slice(su.lastIndexOf("/") + 1), tessera: dir ? "file" : "neutra", f: () => Sistema.esegui(["xdg-open", p]),
                    d: dir ? Icone.cartella : /\.(png|jpe?g|webp|gif|svg|avif)$/i.test(nome) ? Icone.immagine : /\.(mp3|flac|ogg|opus|wav|m4a)$/i.test(nome) ? Icone.nota : Icone.documento };
            })
        }
    }
    readonly property var app: DesktopEntries.applications.values.filter(a => !a.noDisplay)
    function piatto(s) { return (s || "").toLowerCase().normalize("NFD").replace(/[\u0300-\u036f]/g, ""); }
    function punti(nome, altro, q) {
        const n = piatto(nome);
        if (n === q) return 100;
        if (n.startsWith(q)) return 80;
        if (n.split(/[\s\-_.]+/).some(p => p.startsWith(q))) return 60;
        if (n.includes(q)) return 40;
        return piatto(altro).includes(q) ? 20 : 0;
    }
    readonly property var trovati: {
        const q = piatto(testo).trim(), usi = Opz.usi || {}, r = [];
        for (const a of app) {
            const p = q ? punti(a.name, (a.genericName || "") + " " + (a.keywords || []).join(" "), q) : 1;
            if (p > 0) r.push({ id: a.id, nome: a.name, tipo: "App", icona: a.icon, voce: a, p: p + Math.min(15, usi[a.id] || 0) });
        }
        for (const s of strumenti) {
            const p = q ? punti(s.nome, "", q) : 0.5;
            if (p > 0) r.push(Object.assign({ p: p }, s));
        }
        if (conto !== null) r.length = 0;
        r.sort((a, b) => b.p - a.p || a.nome.localeCompare(b.nome));
        if (conto !== null) r.unshift({ conto: true, nome: Calcolo.scrivi(conto), tipo: "Enter to copy", f: () => Sistema.esegui(["wl-copy", "--", Calcolo.scrivi(conto)]) });
        for (const x of file) r.push(x);
        if (q) r.push({ nome: "Search the web for “" + testo.trim() + "”", tipo: "Web", d: Icone.web, tessera: "file", f: () => Qt.openUrlExternally("https://duckduckgo.com/?q=" + encodeURIComponent(testo.trim())) });
        return q ? r.slice(0, 80) : r;
    }
    function usa(r) {
        if (!r) return;
        const f = r.f, v = r.voce;
        if (v) { const u = Object.assign({}, Opz.usi); u[r.id] = (u[r.id] || 0) + 1; Opz.usi = u; }
        Stato.chiudi();
        if (v) v.execute(); else f();
    }
    component Figura: Loader {
        id: fig
        property var voce
        property real lato: 40
        sourceComponent: voce?.voce ? iconaApp : tessera
        Component {
            id: iconaApp
            Item {
                implicitWidth: fig.lato; implicitHeight: fig.lato
                IconaNitida { id: im; lato: fig.lato; source: Sistema.tessera(fig.voce?.id) || Sistema.icona(fig.voce?.icona) }
                Tessera { visible: im.status === Image.Error || String(im.source) === ""; lato: fig.lato; d: Icone.griglia }
            }
        }
        Component { id: tessera; Tessera { lato: fig.lato; tipo: fig.voce?.tessera ?? "neutra"; d: fig.voce?.d ?? "" } }
    }
    Elenco {
        id: lista
        anchors.fill: parent
        model: root.trovati
        delegate: Tasto {
            id: r
            required property var modelData
            width: ListView.view.width; height: modelData.conto ? 96 : 56; raggio: 18
            activeFocusOnTab: false
            nome: modelData.nome
            onClic: root.usa(modelData)
            Column {
                visible: !!r.modelData.conto
                x: 20; width: parent.width - 40; anchors.verticalCenter: parent.verticalCenter
                Testo { width: parent.width; corpo: 15; color: Tema.i.tenue; text: root.testo.trim() + " =" }
                Testo { width: parent.width; corpo: 36; font.weight: 600; font.features: ({ "tnum": 1 }); color: Tema.i.testo; text: r.modelData.conto ? r.modelData.nome : "" }
            }
            Figura { visible: !r.modelData.conto; x: root.lato ? 12 : 18; anchors.verticalCenter: parent.verticalCenter; voce: r.modelData }
            Testo { visible: !r.modelData.conto; x: root.lato ? 66 : 76; width: parent.width - x - (tipo.visible ? tipo.width + 30 : 16); anchors.verticalCenter: parent.verticalCenter; corpo: 19; font.weight: 600; color: Tema.i.testo; text: r.modelData.nome }
            Testo { id: tipo; visible: !root.lato; anchors { right: parent.right; rightMargin: 18; verticalCenter: parent.verticalCenter } corpo: 16; color: Tema.i.tenue; text: r.modelData.tipo === "App" ? "" : r.modelData.tipo }
        }
    }
}

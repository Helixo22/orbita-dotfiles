pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Luminosità dei monitor via DDC/CI. Si interroga l'hardware solo alla prima apertura.
Singleton {
    id: root
    property var bus: []
    property real valore: 0
    property int massimo: 100
    readonly property bool disponibile: bus.length > 0
    property bool cercato: false
    property int inviato: -1

    function prepara() { if (!cercato) { cercato = true; cerca.running = true; } }
    function imposta(v) { valore = Math.max(0, Math.min(1, v)); invia.restart(); }

    Process {
        id: cerca
        command: ["sh", "-c", "ddcutil detect --brief 2>/dev/null | awk '/^Display/{ok=1} /^Invalid/{ok=0} /I2C bus/&&ok{sub(/.*i2c-/,\"\"); print}' | while read -r b; do echo \"$b $(ddcutil --bus \"$b\" getvcp 10 --brief 2>/dev/null)\"; done"]
        stdout: StdioCollector {
            onStreamFinished: {
                const righe = text.trim().split("\n").map(r => r.match(/^(\d+) VCP 10 C (\d+) (\d+)/)).filter(m => m);
                if (!righe.length) return;
                root.massimo = Number(righe[0][3]) || 100;
                root.valore = Number(righe[0][2]) / root.massimo;
                root.bus = righe.map(m => m[1]);
            }
        }
    }
    Timer {
        id: invia
        interval: 90
        onTriggered: {
            if (scrivi.running) { restart(); return; }
            const v = Math.round(root.valore * root.massimo);
            if (v === root.inviato || !root.disponibile) return;
            root.inviato = v;
            scrivi.command = ["sh", "-c", root.bus.map(b => `ddcutil --bus ${b} --noverify setvcp 10 ${v}`).join("; ")];
            scrivi.running = true;
        }
    }
    Process { id: scrivi }
}

pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Processore, memoria e temperatura. Si leggono solo mentre il pannello è aperto.
Singleton {
    id: root
    property int osservatori: 0
    property real cpu: 0
    property real memoria: 0
    property real gradi: 0
    property string sensore: ""
    property var prima: null

    function leggi() {
        stat.reload(); mem.reload();
        if (sensore) temp.reload();
    }
    Timer { interval: 1500; repeat: true; triggeredOnStart: true; running: root.osservatori > 0; onTriggered: root.leggi() }
    FileView {
        id: stat
        path: "/proc/stat"
        onLoaded: {
            const n = text().split("\n")[0].trim().split(/\s+/).slice(1).map(Number), tot = n.slice(0, 8).reduce((a, b) => a + b, 0), fermo = n[3] + n[4];
            if (root.prima && tot > root.prima.tot) root.cpu = 1 - (fermo - root.prima.fermo) / (tot - root.prima.tot);
            root.prima = { tot: tot, fermo: fermo };
        }
    }
    FileView {
        id: mem
        path: "/proc/meminfo"
        onLoaded: { const t = text(), v = k => Number(t.match(new RegExp(k + ":\\s+(\\d+)"))[1]); root.memoria = 1 - v("MemAvailable") / v("MemTotal"); }
    }
    FileView { id: temp; path: root.sensore; onLoaded: root.gradi = Number(text()) / 1000 }
    Process {
        running: true
        command: ["sh", "-c", "for h in /sys/class/hwmon/*; do case $(cat $h/name) in k10temp|coretemp|zenpower) echo $h/temp1_input; break;; esac; done"]
        stdout: StdioCollector { onStreamFinished: root.sensore = text.trim() }
    }
}

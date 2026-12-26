pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland

Singleton {
    id: root
    readonly property bool attiva: proc.running
    property int secondi: 0
    property string file: ""

    function alterna() { attiva ? ferma() : avvia(); }
    function ferma() { proc.signal(2); }
    function avvia() {
        file = Quickshell.env("HOME") + "/Videos/Registrazioni/" + Qt.formatDateTime(new Date(), "yyyy-MM-dd-HHmmss") + ".mp4";
        secondi = 0;
        proc.command = ["sh", "-c", 'mkdir -p "$(dirname "$2")"; exec gpu-screen-recorder -w "$1" -f 60 -a default_output -o "$2"', "rec", Hyprland.focusedMonitor.name, file];
        proc.running = true;
    }
    Process { id: proc; onExited: Sistema.script("orbita-avviso-file", ["Recording saved", root.file]) }
    Timer { interval: 1000; repeat: true; running: root.attiva; onTriggered: root.secondi++ }
}

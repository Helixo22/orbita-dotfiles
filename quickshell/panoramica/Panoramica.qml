import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import qs.core
import qs.ui

// Il desktop scelto in grande, gli altri in fila sotto
PanelWindow {
    id: win
    required property var modelData
    readonly property bool aperta: Stato.aperto === "panoramica" && Stato.schermo === modelData.name
    readonly property var mon: Hyprland.monitors.values.find(m => m.name === modelData.name) ?? null
    readonly property int attiva: mon?.activeWorkspace?.id ?? 1
    readonly property int base: attiva > 5 && attiva <= 10 ? 6 : 1
    property real mostra: aperta ? 1 : 0
    property int scelta: attiva
    Behavior on mostra { id: bm; enabled: Tema.anima; NumberAnimation { duration: bm.targetValue > .5 ? 340 : 180; easing.type: Easing.BezierSpline; easing.bezierCurve: Tema.morbida } }
    onApertaChanged: if (aperta) { Hyprland.refreshMonitors(); Hyprland.refreshToplevels(); scelta = attiva; }

    screen: modelData
    visible: aperta || mostra > 0
    color: "transparent"
    anchors { top: true; bottom: true; left: true; right: true }
    exclusiveZone: Tema.ignora
    WlrLayershell.namespace: "orbita-panoramica"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: aperta ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    function vai(n) { Stato.chiudi(); Hyprland.dispatch("hl.dsp.focus({ workspace = " + n + " })"); }
    function gira(p) { scelta = base + (scelta - base + p + 5) % 5; }

    Rectangle {
        anchors.fill: parent
        color: Tema.t.velo
        opacity: win.mostra
        focus: true
        Keys.onPressed: e => {
            if (e.key === Qt.Key_Escape) Stato.chiudi();
            else if (e.key === Qt.Key_Right || e.key === Qt.Key_Tab || e.key === Qt.Key_Down) win.gira(1);
            else if (e.key === Qt.Key_Left || e.key === Qt.Key_Backtab || e.key === Qt.Key_Up) win.gira(-1);
            else if (e.key === Qt.Key_Return || e.key === Qt.Key_Space) win.vai(win.scelta);
            else if (e.key >= Qt.Key_1 && e.key <= Qt.Key_5) win.vai(win.base + e.key - Qt.Key_1);
        }
        MouseArea { anchors.fill: parent; onClicked: Stato.chiudi(); onWheel: r => win.gira(r.angleDelta.y > 0 ? -1 : 1) }
    }

    Loader {
        anchors.fill: parent
        active: win.visible
        sourceComponent: Item {
            id: scena
            readonly property real forma: win.width / win.height
            readonly property real ga: win.height * .62
            readonly property real gl: ga * forma
            readonly property real pa: win.height * .11
            readonly property real pl: pa * forma
            opacity: win.mostra
            // le cinque versioni grandi stanno una sull'altra: cambiare scelta è solo una dissolvenza
            Item {
                id: grande
                width: scena.gl; height: scena.ga
                x: (parent.width - width) / 2
                y: (parent.height - height - scena.pa - 104) / 2
                scale: .95 + .05 * win.mostra
                Repeater {
                    model: 5
                    Scrivania {
                        required property int index
                        readonly property bool mia: win.scelta === win.base + index
                        anchors.fill: parent
                        n: win.base + index; mon: win.mon; tondo: 26; scelta: true
                        rapporto: scena.gl / (win.width * Tema.scala)
                        attiva: win.visible
                        opacity: mia ? 1 : 0; visible: opacity > 0
                        scale: mia ? 1 : .97
                        Behavior on opacity { enabled: Tema.anima; NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
                        Behavior on scale { enabled: Tema.anima; NumberAnimation { duration: 260; easing.type: Easing.BezierSpline; easing.bezierCurve: Tema.morbida } }
                    }
                }
                TapHandler { onTapped: win.vai(win.scelta) }
                HoverHandler { cursorShape: Qt.PointingHandCursor }
            }
            Testo {
                y: grande.y + grande.height + 18
                anchors.horizontalCenter: parent.horizontalCenter
                width: Math.min(implicitWidth, scena.gl)
                corpo: 18; font.weight: 600; color: Tema.t.testo
                text: { const t = Hyprland.workspaces.values.find(w => w.id === win.scelta)?.toplevels.values ?? []; return t.length ? [...new Set(t.map(x => Sistema.nomeApp(x)))].join(", ") : "Desktop " + win.scelta; }
            }
            Row {
                y: grande.y + grande.height + 62
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 16
                Repeater {
                    model: 5
                    Item {
                        id: v
                        required property int index
                        readonly property int n: win.base + index
                        width: scena.pl; height: scena.pa + 28
                        opacity: win.scelta === n ? 1 : .8
                        Scrivania { id: mini; width: scena.pl; height: scena.pa; n: v.n; mon: win.mon; tondo: 14; rapporto: scena.pl / (win.width * Tema.scala); scelta: win.scelta === v.n; attiva: win.visible }
                        Testo { y: scena.pa + 8; anchors.horizontalCenter: parent.horizontalCenter; visible: !mini.vuota; corpo: 15; font.weight: 600; color: win.scelta === v.n ? Tema.t.testo : Tema.t.tenue; text: v.n }
                        HoverHandler { cursorShape: Qt.PointingHandCursor; onHoveredChanged: if (hovered) win.scelta = v.n }
                        TapHandler { onTapped: win.vai(v.n) }
                    }
                }
            }
        }
    }
}

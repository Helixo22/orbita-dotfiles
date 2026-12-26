import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Widgets
import Quickshell.Services.SystemTray
import qs.core
import qs.ui

// Barra in alto sui monitor orizzontali, laterale a sinistra su quelli verticali
PanelWindow {
    id: win
    required property var modelData
    readonly property bool verticale: modelData.height > modelData.width
    readonly property var mon: Hyprland.monitors.values.find(m => m.name === modelData.name) ?? null
    readonly property int attiva: mon?.activeWorkspace?.id ?? 1

    screen: modelData
    color: "transparent"
    anchors { top: true; left: true; right: !verticale; bottom: verticale }
    // più grande dei blocchi, così l'ombra sfuma tutta; clic e spazio riservato restano quelli della striscia
    implicitHeight: 104
    implicitWidth: 104
    exclusiveZone: 60
    visible: Stato.barra
    // a schermo intero scivola via; lo spazio resta riservato, così le finestre non saltano
    readonly property bool pieno: Sistema.pieno(modelData.name)
    readonly property bool svelata: pieno && Stato.svelato === modelData.name
    readonly property bool fuori: pieno && !svelata && !Opz.fissa
    mask: fuori ? vuota : svelata ? tutta : aree_
    Region { id: vuota }
    Region { id: tutta; item: striscia }
    Item { id: striscia; width: win.verticale ? 76 : win.width; height: win.verticale ? win.height : 62 }
    Region { id: aree_; item: win.verticale ? laterale.alto : sinistra; Region { item: win.verticale ? laterale.basso : destra } }
    WlrLayershell.namespace: "orbita-barra"
    WlrLayershell.layer: pieno && scena.opacity > 0 ? WlrLayer.Overlay : WlrLayer.Top

    IdleInhibitor { window: win; enabled: Sistema.caffeina }

    Item {
        id: scena
        anchors.fill: parent
        opacity: win.fuori ? 0 : 1
        visible: opacity > 0
        Behavior on opacity { enabled: Tema.anima; NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
        transform: Translate {
            x: win.verticale ? scena.via : 0; y: win.verticale ? 0 : scena.via
        }
        property real via: win.fuori ? -64 : 0
        Behavior on via { enabled: Tema.anima; NumberAnimation { duration: 340; easing.type: Easing.BezierSpline; easing.bezierCurve: Tema.morbida } }
        HoverHandler { enabled: win.svelata; onHoveredChanged: Stato.tocca(hovered) }

        Laterale { id: laterale; pieno: win.pieno; anchors.fill: parent; visible: win.verticale; attiva: win.attiva; monitor: win.modelData.name }

        Pillola {
            id: sinistra
            x: Tema.s(14); y: Tema.s(12)
            visible: !win.verticale
            width: aree.width + Tema.s(10)
            height: Tema.s(48)
            Aree { id: aree; x: Tema.s(5); y: Tema.s(5); attiva: win.attiva }
        }

        Pillola {
            id: destra
            x: win.verticale ? Tema.s(14) : win.width - width - Tema.s(14)
            visible: !win.verticale
            y: win.verticale ? win.height - height - Tema.s(16) : Tema.s(12)
            width: Tema.s(gruppo.width + 10)
            height: Tema.s(48)
            Row {
                id: gruppo
                x: 5; y: 5
                Row {
                    visible: !win.verticale && Opz.tray && SystemTray.items.values.length > 0
                    leftPadding: 6; rightPadding: 6
                    Repeater {
                        model: !win.verticale && Opz.tray ? SystemTray.items : null
                        Item {
                            id: tr
                            required property var modelData
                            width: 30; height: 40
                            IconImage { anchors.centerIn: parent; implicitSize: 19; asynchronous: true; mipmap: true; source: tr.modelData.icon }
                            MouseArea {
                                anchors.fill: parent
                                acceptedButtons: Qt.LeftButton | Qt.RightButton
                                cursorShape: Qt.PointingHandCursor
                                onClicked: m => {
                                    if (m.button === Qt.LeftButton && !tr.modelData.onlyMenu) tr.modelData.activate();
                                    else if (tr.modelData.hasMenu) { const q = tr.mapToItem(null, 0, 46); tr.modelData.display(win, q.x, q.y); }
                                }
                            }
                        }
                    }
                }
                Comandi { monitor: win.modelData.name; pieno: win.pieno }
            }
        }
    }
}

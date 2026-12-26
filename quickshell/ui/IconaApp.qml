import QtQuick
import qs.core

// Icona di una finestra: tessera per le nostre Impostazioni e quando l'app non ne ha una
Item {
    id: root
    property var finestra: null
    property real lato: 28
    readonly property bool mia: Sistema.mia(finestra)
    width: lato; height: lato
    IconaNitida { id: im; lato: root.lato; source: root.finestra && !root.mia ? Sistema.iconaApp(root.finestra) : "" }
    Tessera {
        visible: !root.finestra || root.mia || String(im.source) === "" || im.status === Image.Error
        lato: root.lato
        tipo: root.mia ? "impostazioni" : root.finestra ? "neutra" : "scrivania"
        d: root.mia ? Icone.ingranaggio : root.finestra ? Icone.griglia : Icone.casa
    }
}

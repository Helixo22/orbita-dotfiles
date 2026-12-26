pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Impostazioni salvate in ~/.config/orbita/impostazioni.json
Singleton {
    id: root
    readonly property string cartella: Quickshell.env("HOME") + "/.config/orbita"
    readonly property alias pronte: file.letto
    property alias scuro: dati.scuro
    property alias accento: dati.accento
    property alias vetro: dati.vetro
    property alias angoli: dati.angoli
    property alias sfondo: dati.sfondo
    property alias musica: dati.musica
    property alias data: dati.data
    property alias tray: dati.tray
    property alias gioco: dati.gioco
    property alias giocoAuto: dati.giocoAuto
    property alias animazioniRidotte: dati.animazioniRidotte
    property alias luceNotte: dati.luceNotte
    property alias nonDisturbare: dati.nonDisturbare
    property alias fissa: dati.fissa
    property alias scala: dati.scala
    property alias bordo: dati.bordo
    property alias temperatura: dati.temperatura
    property alias durataAvvisi: dati.durataAvvisi
    property alias usi: dati.usi

    FileView {
        id: file
        property bool letto: false
        path: root.cartella + "/impostazioni.json"
        blockLoading: true
        printErrors: false
        onLoaded: letto = true
        onLoadFailed: letto = true
        onAdapterUpdated: salva.restart()
        JsonAdapter {
            id: dati
            property bool scuro: true
            property int accento: 0
            property real vetro: 0.34
            property real angoli: 0.5
            property string sfondo: "orbita"
            property bool musica: true
            property bool data: true
            property bool tray: false
            property bool gioco: false
            property bool giocoAuto: false
            property bool animazioniRidotte: false
            property bool luceNotte: false
            property bool nonDisturbare: false
            property bool fissa: false
            property real scala: 0.85
            property int bordo: 2
            property int temperatura: 4200
            property int durataAvvisi: 5
            property var usi: ({})
        }
    }
    Timer { id: salva; interval: 400; onTriggered: file.writeAdapter() }
}

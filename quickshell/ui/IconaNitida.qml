import QtQuick

// Icona di un'app: si chiede grande e si rimpicciolisce bene, così resta nitida anche a 16 pixel
Image {
    property real lato: 28
    width: lato; height: lato
    sourceSize: Qt.size(128, 128)
    fillMode: Image.PreserveAspectFit
    asynchronous: true
    mipmap: true
    smooth: true
}

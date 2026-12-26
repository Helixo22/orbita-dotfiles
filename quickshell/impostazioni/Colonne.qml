import QtQuick

// Gruppi affiancati quando c'è spazio, uno sotto l'altro quando non c'è
Grid {
    readonly property bool larga: width >= 1040
    readonly property real cella: larga ? (width - columnSpacing) / 2 : width
    width: parent ? parent.width : 0
    columns: larga ? 2 : 1
    columnSpacing: 64
    rowSpacing: 36
}

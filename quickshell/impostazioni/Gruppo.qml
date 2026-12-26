import QtQuick
import qs.core
import qs.ui

// Righe collegate, separate da un filo, con titolo opzionale
Column {
    id: root
    property string titolo
    default property alias righe: dentro.data
    width: parent ? parent.cella ?? parent.width : 0
    spacing: 4
    Testo { visible: root.titolo !== ""; height: 28; corpo: 16; color: Tema.t.tenue; text: root.titolo }
    Column { id: dentro; width: parent.width }
}

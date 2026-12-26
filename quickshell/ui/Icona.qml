import QtQuick
import QtQuick.Shapes
import qs.core

// Tracciato SVG 256x256 disegnato dalla GPU, nitido a ogni misura
Item {
    id: root
    property string d
    property color colore: Tema.i.testo
    property real lato: 22
    implicitWidth: lato
    implicitHeight: lato
    Shape {
        width: 256; height: 256
        scale: root.lato / 256
        transformOrigin: Item.TopLeft
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeWidth: -1
            fillColor: root.colore
            fillRule: ShapePath.WindingFill
            PathSvg { path: root.d }
        }
    }
}

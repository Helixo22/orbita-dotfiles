import QtQuick
import qs.core

ListView {
    id: root
    clip: true
    boundsBehavior: Flickable.StopAtBounds
    highlightMoveDuration: Tema.anima ? 130 : 0
    highlightMoveVelocity: -1
    highlightResizeDuration: 0
    highlight: Rectangle { radius: 18; color: Tema.i.scelto }
    function sposta(n) { currentIndex = Math.max(0, Math.min(count - 1, currentIndex + n)); }
}

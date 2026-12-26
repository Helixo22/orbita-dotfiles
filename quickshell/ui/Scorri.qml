import QtQuick

// Trascina a destra per togliere: oltre 70 px esce, altrimenti torna al suo posto
DragHandler {
    id: root
    property Item cosa: parent
    property bool anima: true
    signal via()
    target: cosa
    acceptedButtons: Qt.LeftButton
    yAxis.enabled: false
    xAxis.minimum: 0
    onActiveChanged: {
        if (active) { torna.stop(); return; }
        if (cosa.x > 70) { if (anima) esci.start(); else fine(); }
        else if (anima) torna.start(); else cosa.x = 0;
    }
    function fine() { via(); }
    property NumberAnimation torna: NumberAnimation { target: root.cosa; property: "x"; to: 0; duration: 260; easing.type: Easing.OutCubic }
    property NumberAnimation esci: NumberAnimation { target: root.cosa; property: "x"; to: root.cosa ? root.cosa.width + 40 : 400; duration: 170; easing.type: Easing.OutCubic; onFinished: root.fine() }
}

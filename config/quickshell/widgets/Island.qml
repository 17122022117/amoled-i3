import QtQuick
import qs

// A floating pill. Children go in a row.
Rectangle {
    id: root
    default property alias content: row.data
    property alias spacing: row.spacing
    property int pad: 12
    property bool clickable: false
    property bool active: false
    signal clicked()
    signal scrolled(int step)
    signal middleClicked()
    signal rightClicked()
    implicitHeight: Theme.barHeight
    implicitWidth: row.implicitWidth + pad * 2
    radius: height / 2
    color: clickable && area.containsMouse || active ? Theme.hover : Theme.bg
    border.width: 1
    border.color: active ? Theme.dim : Theme.border
    Behavior on color { ColorAnimation { duration: Theme.anim } }
    MouseArea {
        id: area
        anchors.fill: parent
        enabled: root.clickable
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
        cursorShape: root.clickable ? Qt.PointingHandCursor : Qt.ArrowCursor
        onClicked: e => e.button === Qt.MiddleButton ? root.middleClicked() : e.button === Qt.RightButton ? root.rightClicked() : root.clicked()
        onWheel: w => root.scrolled(w.angleDelta.y > 0 ? 1 : -1)
    }
    Row { id: row; anchors.centerIn: parent; height: parent.height; spacing: 8 }
}

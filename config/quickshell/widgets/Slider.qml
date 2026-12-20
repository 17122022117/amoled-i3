import QtQuick
import qs

Item {
    id: root
    property real value: 0
    property bool dimmed: false
    property bool live: true       // false: report only on release
    signal moved(real value)
    implicitHeight: 18
    readonly property real shown: area.pressed ? area.drag01 : Math.max(0, Math.min(1, value))
    Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width; height: 6; radius: 3; color: Theme.track
        Rectangle { width: Math.max(height, parent.width * root.shown); height: parent.height; radius: 3; color: root.dimmed ? Theme.dim : Theme.accent }
    }
    Rectangle {
        visible: area.containsMouse || area.pressed
        width: 14; height: 14; radius: 7; color: Theme.accent
        anchors.verticalCenter: parent.verticalCenter
        x: (parent.width - width) * root.shown
    }
    MouseArea {
        id: area
        property real drag01: 0
        anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
        function at(x) { drag01 = Math.max(0, Math.min(1, x / width)) }
        onPressed: e => { at(e.x); if (root.live) root.moved(drag01) }
        onPositionChanged: e => { if (pressed) { at(e.x); if (root.live) root.moved(drag01) } }
        onReleased: if (!root.live) root.moved(drag01)
        onWheel: w => root.moved(Math.max(0, Math.min(1, root.value + (w.angleDelta.y > 0 ? 0.05 : -0.05))))
    }
}

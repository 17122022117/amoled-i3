import QtQuick
import qs

Rectangle {
    id: root
    property alias icon: glyph.text
    property alias iconSize: glyph.font.pixelSize
    property color iconColor: Theme.text
    property bool filled: false
    signal clicked()
    implicitWidth: 28; implicitHeight: 28
    radius: height / 2
    opacity: enabled ? 1 : 0.3
    color: filled ? Theme.accent : area.containsMouse ? Theme.hover : "transparent"
    Behavior on color { ColorAnimation { duration: Theme.anim } }
    Icon { id: glyph; anchors.centerIn: parent; color: root.filled ? Theme.accentText : root.iconColor }
    MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.clicked() }
}

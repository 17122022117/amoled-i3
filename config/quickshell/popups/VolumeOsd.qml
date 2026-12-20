import QtQuick
import Quickshell
import qs
import qs.services
import qs.widgets

PopupWindow {
    id: root
    required property var bar
    anchor.window: bar
    anchor.rect.x: (bar.width - width) / 2
    anchor.rect.y: -24
    anchor.edges: Edges.Top | Edges.Left
    anchor.gravity: Edges.Top | Edges.Right
    implicitWidth: 280; implicitHeight: 48
    color: "transparent"
    Connections { target: Audio; function onChanged() { if (Ui.open !== "media") { root.visible = true; hide.restart() } } }
    Timer { id: hide; interval: 1200; onTriggered: root.visible = false }
    Rectangle {
        anchors.fill: parent; radius: height / 2; color: Theme.bg; border { width: 1; color: Theme.border }
        Icon { id: ic; x: 16; height: parent.height; font.pixelSize: 20; text: Audio.iconFor(Audio.volume, Audio.muted) }
        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            x: 50; width: 160; height: 6; radius: 3; color: Theme.track
            Rectangle {
                width: parent.width * Math.min(1, Audio.volume); height: 6; radius: 3; color: Audio.muted ? Theme.dim : Theme.accent
                Behavior on width { NumberAnimation { duration: 80 } }
            }
        }
        Txt { anchors { right: parent.right; rightMargin: 18 } height: parent.height; text: Math.round(Audio.volume * 100) + "%" }
    }
}

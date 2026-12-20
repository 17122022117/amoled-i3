import QtQuick
import Quickshell
import qs
import qs.services
import qs.widgets

// Dictation: two voice waves on a small dot-matrix display
PopupWindow {
    id: root
    required property var bar
    anchor.window: bar
    anchor.rect.x: (bar.width - width) / 2
    anchor.rect.y: -14
    anchor.edges: Edges.Top | Edges.Left
    anchor.gravity: Edges.Top | Edges.Right
    implicitWidth: 264; implicitHeight: 64
    color: "transparent"
    readonly property bool wanted: Voice.recording || Voice.busy || Voice.message !== ""
    visible: wanted || scene.opacity > 0

    Item {
        id: scene
        anchors.fill: parent
        opacity: root.wanted ? 1 : 0
        scale: root.wanted ? 1 : 0.85
        Behavior on opacity { NumberAnimation { duration: 260 } }
        Behavior on scale { NumberAnimation { duration: 320; easing.type: Easing.OutCubic } }

        Rectangle {
            anchors.centerIn: parent
            width: 248; height: 52; radius: 18
            color: Theme.bg
            border { width: 1; color: "#2a2a2a" }

            DotWave {
                anchors.centerIn: parent
                width: 220; height: 36
                visible: root.visible && Voice.message === ""
                bars: Voice.recording ? Voice.bars : []
                level: Voice.recording ? Voice.gate : 0
                busy: Voice.busy ? 1 : 0
            }
            // Only problems are put into words
            Txt {
                anchors.centerIn: parent
                visible: Voice.message !== ""
                text: Voice.message; color: Theme.dim
            }
        }
    }
}

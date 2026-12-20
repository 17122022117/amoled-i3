import QtQuick
import Quickshell
import qs
import qs.services
import qs.widgets

Popup {
    id: root
    name: "power"
    boxWidth: 240
    spacing: 4
    property string armed: ""
    onVisibleChanged: armed = ""
    Timer { running: root.armed !== ""; interval: 3000; onTriggered: root.armed = "" }
    Repeater {
        model: [
            { label: "Log out", icon: Theme.icon.logout, cmd: ["i3-msg", "exit"] },
            { label: "Reboot", icon: Theme.icon.restart, cmd: ["systemctl", "reboot"] },
            { label: "Shut down", icon: Theme.icon.power, cmd: ["systemctl", "poweroff"] }
        ]
        Rectangle {
            id: row
            required property var modelData
            readonly property bool armed: root.armed === modelData.label
            width: parent.width; height: 40; radius: 12
            color: armed ? Theme.urgent : area.containsMouse ? Theme.hover : "transparent"
            Behavior on color { ColorAnimation { duration: Theme.anim } }
            Icon { x: 12; height: parent.height; text: row.modelData.icon; color: row.armed ? Theme.accentText : Theme.text }
            Txt { x: 42; height: parent.height; text: row.armed ? "Click again" : row.modelData.label; color: row.armed ? Theme.accentText : Theme.text }
            MouseArea {
                id: area
                anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                onClicked: {
                    if (!row.armed) { root.armed = row.modelData.label; return }
                    Ui.open = ""
                    Quickshell.execDetached(row.modelData.cmd)
                }
            }
        }
    }
}

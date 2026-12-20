import QtQuick
import Quickshell
import qs
import qs.services
import qs.widgets

Popup {
    name: "notifications"
    boxWidth: 400
    Item {
        width: parent.width; height: 28
        Txt { text: "Notifications"; font.bold: true; font.pixelSize: 14; height: parent.height }
        Row {
            anchors.right: parent.right; spacing: 6
            IconButton { icon: Notifs.dnd ? Theme.icon.bellOff : Theme.icon.bell; filled: Notifs.dnd; onClicked: Notifs.dnd = !Notifs.dnd }
            IconButton { icon: Theme.icon.clear; enabled: Notifs.all.length > 0; onClicked: Notifs.clear() }
        }
    }
    Txt { visible: Notifs.dnd; text: "Do not disturb is on"; color: Theme.dim }
    Txt { visible: !Notifs.all.length; width: parent.width; height: 60; horizontalAlignment: Text.AlignHCenter; text: "Nothing here"; color: Theme.dim }
    Flickable {
        visible: Notifs.all.length > 0
        width: parent.width; height: Math.min(list.implicitHeight, 600)
        contentHeight: list.implicitHeight; clip: true; boundsBehavior: Flickable.StopAtBounds
        Column {
            id: list
            width: parent.width; spacing: 8
            Repeater {
                model: ScriptModel { values: Notifs.all }
                NotifCard { required property var modelData; n: modelData; width: parent.width; onCloseClicked: modelData.dismiss() }
            }
        }
    }
}

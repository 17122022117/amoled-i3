import QtQuick
import Quickshell
import Quickshell.Widgets
import Quickshell.Services.Notifications
import qs
import qs.services

Rectangle {
    id: root
    required property var n
    property bool toast: false
    signal closeClicked()
    readonly property bool critical: n?.urgency === NotificationUrgency.Critical
    readonly property string pic: n?.image || (n?.appIcon ? Quickshell.iconPath(n.appIcon, true) : "")
    readonly property bool hovered: hover.hovered
    implicitHeight: col.implicitHeight + 24
    radius: toast ? Theme.radius : 12
    color: toast ? Theme.bg : Theme.raised
    border { width: 1; color: critical ? Theme.urgent : Theme.border }
    HoverHandler { id: hover }
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: e => {
            const a = root.n?.actions.find(a => a.identifier === "default")
            if (e.button === Qt.LeftButton && a) { a.invoke(); Ui.open = "" }
            else root.closeClicked()
        }
    }
    ClippingRectangle {
        id: img
        visible: root.pic !== ""
        x: 12; y: 12; width: visible ? 40 : 0; height: 40; radius: 8; color: "transparent"
        Image { anchors.fill: parent; source: root.pic; fillMode: Image.PreserveAspectCrop; asynchronous: true; sourceSize: Qt.size(80, 80) }
    }
    Column {
        id: col
        x: img.visible ? 64 : 12; y: 12
        width: root.width - x - 12
        spacing: 4
        Item {
            width: parent.width; height: 18
            Txt { width: parent.width - 80; text: root.n?.appName || "Notification"; color: Theme.dim; font.pixelSize: 11 }
            Txt { anchors { right: parent.right; rightMargin: 26 } text: root.n ? Notifs.timeOf(root.n) : ""; color: Theme.dim; font.pixelSize: 11 }
            IconButton { anchors { right: parent.right; verticalCenter: parent.verticalCenter } width: 20; height: 20; iconSize: 13; icon: Theme.icon.close; onClicked: root.closeClicked() }
        }
        Txt { width: parent.width; text: root.n?.summary ?? ""; font.bold: true; wrapMode: Text.Wrap; maximumLineCount: 2 }
        Txt {
            visible: text !== ""
            width: parent.width; text: root.n?.body ?? ""; textFormat: Text.StyledText
            color: "#c8c8c8"; linkColor: Theme.text; wrapMode: Text.Wrap; maximumLineCount: root.toast ? 4 : 8
        }
        Flow {
            width: parent.width; spacing: 6; topPadding: 4
            visible: acts.count > 0
            Repeater {
                id: acts
                model: root.n?.actions.filter(a => a.identifier !== "default") ?? []
                Rectangle {
                    id: act
                    required property var modelData
                    width: Math.min(label.implicitWidth + 24, 200); height: 26; radius: 13
                    color: actArea.containsMouse ? Theme.accent : Theme.hover
                    Txt { id: label; anchors.centerIn: parent; width: Math.min(implicitWidth, 176); text: act.modelData.text; color: actArea.containsMouse ? Theme.accentText : Theme.text }
                    MouseArea { id: actArea; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: act.modelData.invoke() }
                }
            }
        }
    }
}

import QtQuick
import Quickshell
import qs
import qs.services
import qs.widgets

PopupWindow {
    id: root
    required property var bar
    anchor.window: bar
    anchor.rect.x: bar.width - Theme.edge - width
    anchor.rect.y: bar.height - bar.screen.height + Theme.edge     // top right of the screen
    anchor.edges: Edges.Top | Edges.Left
    anchor.gravity: Edges.Bottom | Edges.Right
    anchor.adjustment: PopupAdjustment.None
    implicitWidth: 380
    implicitHeight: Math.max(1, col.implicitHeight)
    color: "transparent"
    visible: Notifs.toasts.length > 0
    Column {
        id: col
        width: parent.width; spacing: 8
        Repeater {
            model: ScriptModel { values: Notifs.toasts }
            NotifCard {
                id: card
                required property var modelData
                n: modelData
                toast: true
                width: parent.width
                onCloseClicked: Notifs.hideToast(modelData)
                Timer {
                    running: !card.hovered && !card.critical
                    interval: card.n && card.n.expireTimeout > 0 ? Math.max(2000, card.n.expireTimeout) : 6000
                    onTriggered: Notifs.hideToast(card.modelData)
                }
                NumberAnimation on opacity { from: 0; to: 1; duration: Theme.anim }
            }
        }
    }
}

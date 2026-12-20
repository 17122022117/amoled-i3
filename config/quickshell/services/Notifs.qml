pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Notifications

Singleton {
    id: root
    property alias dnd: saved.dnd
    readonly property var all: server.trackedNotifications.values.slice().reverse()
    property var toasts: []
    property var times: ({})

    function hideToast(n) {
        toasts = toasts.filter(t => t !== n)
        if (n && n.transient) n.expire()
    }
    function clear() { for (const n of all.slice()) n.dismiss() }
    function timeOf(n) { return times[n.id] ?? "" }

    NotificationServer {
        id: server
        keepOnReload: true
        bodySupported: true
        bodyMarkupSupported: true
        actionsSupported: true
        imageSupported: true
        persistenceSupported: true
        onNotification: n => {
            n.tracked = true
            root.times[n.id] = Qt.formatTime(new Date(), "HH:mm")
            n.closed.connect(() => { root.toasts = root.toasts.filter(t => t !== n) })
            if (!n.lastGeneration && (!root.dnd || n.urgency === NotificationUrgency.Critical))
                root.toasts = root.toasts.filter(t => t !== n).concat([n]).slice(-4)
            const old = server.trackedNotifications.values
            if (old.length > 50) old[0].expire()
        }
    }
    FileView {
        path: Quickshell.statePath("notifications.json")
        printErrors: false
        onAdapterUpdated: writeAdapter()
        JsonAdapter { id: saved; property bool dnd: false }
    }
}

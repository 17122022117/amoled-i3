pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.I3

Singleton {
    id: root
    property string title: ""
    property string mode: "default"
    readonly property var workspaces: I3.workspaces.values.slice().sort((a, b) => a.number - b.number)

    I3IpcListener {
        subscriptions: ["window", "workspace", "mode"]
        onIpcEvent: e => {
            const d = JSON.parse(e.data)
            if (e.type === "mode") root.mode = d.change
            else if (e.type === "window" && (d.change === "focus" || d.change === "title")) {
                if (d.container.focused) root.title = d.container.name ?? ""
            } else if (e.type === "workspace" || d.change === "close") tree.running = true
        }
    }
    Process {
        id: tree
        running: true
        command: ["sh", "-c", "i3-msg -t get_tree | jq -r 'first(.. | objects | select(.focused==true)) | if .window then .name else \"\" end'"]
        stdout: StdioCollector { onStreamFinished: root.title = text.trim() }
    }
}

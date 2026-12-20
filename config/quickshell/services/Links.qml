pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Pending updates (needs checkupdates from pacman-contrib) and whether OBS is running
Singleton {
    id: root
    property bool obs: false
    property int updates: 0

    Timer { interval: 15000; running: true; repeat: true; triggeredOnStart: true; onTriggered: check.running = true }
    Timer { interval: 3600000; running: true; repeat: true; triggeredOnStart: true; onTriggered: upd.running = true }
    Process { id: check; command: ["pgrep", "-x", "obs"]; onExited: code => root.obs = code === 0 }
    Process {
        id: upd
        command: ["sh", "-c", "command -v checkupdates >/dev/null && checkupdates 2>/dev/null | wc -l || echo 0"]
        stdout: StdioCollector { onStreamFinished: root.updates = Number(text) || 0 }
    }
}

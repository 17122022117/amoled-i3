pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// A Windows VM shown with Looking Glass. Hidden where libvirt or the VM is missing.
// State comes from libvirt events, so nothing polls.
Singleton {
    id: root
    readonly property string vm: "win11"   // libvirt name
    property bool present: false
    property bool on: false
    property bool stopping: false
    property bool armed: false           // right-click once to arm, again to shut down
    readonly property bool starting: opener.running && !on
    readonly property bool busy: starting || stopping

    function open() { armed = false; if (!opener.running && !stopping) opener.running = true }
    function stop() {
        if (!on || stopping) return
        if (!armed) { armed = true; return }
        armed = false
        stopping = true
        Quickshell.execDetached([Quickshell.shellPath("scripts/vm.sh"), "stop", vm])
    }
    onOnChanged: if (!on) { stopping = false; armed = false }

    Timer { running: root.armed; interval: 3000; onTriggered: root.armed = false }
    Timer {
        running: root.stopping; interval: 90000
        onTriggered: {
            root.stopping = false
            Quickshell.execDetached([Quickshell.shellPath("scripts/vm.sh"), "stuck", vm])
        }
    }
    Process { id: opener; command: [Quickshell.shellPath("scripts/vm.sh"), "open", root.vm]; onExited: state.running = true }
    Process {
        id: state
        command: ["sh", "-c", "LC_ALL=C virsh -c qemu:///system domstate \"$1\" 2>/dev/null", "vm", root.vm]
        stdout: StdioCollector {
            onStreamFinished: {
                const s = text.trim()
                root.present = s !== ""
                root.on = s !== "" && s !== "shut off" && s !== "crashed"
            }
        }
    }
    Process {
        id: events
        running: true
        command: ["sh", "-c", "command -v virsh >/dev/null || exit 3; exec stdbuf -oL virsh -q -c qemu:///system event --domain \"$1\" --event lifecycle --loop", "vm", root.vm]
        onStarted: state.running = true
        stdout: SplitParser { onRead: { state.running = false; state.running = true } }
        onExited: code => { if (code !== 3) retry.start() }
    }
    // libvirtd restarted
    Timer { id: retry; interval: 30000; onTriggered: events.running = true }
}

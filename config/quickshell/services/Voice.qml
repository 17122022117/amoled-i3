pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire
import qs.services

// Dictation through voxtype. Idle on a PC where voxtype isn't installed.
// Tap the key to start and again to stop. Held instead, the text appears on release.
Singleton {
    id: root
    readonly property string dir: Quickshell.env("XDG_RUNTIME_DIR") + "/voxtype/"
    readonly property string bin: Quickshell.env("HOME") + "/.local/bin/voxtype"
    readonly property int count: 16
    property bool installed: false
    property string state: "idle"        // idle, recording, transcribing
    readonly property bool recording: state === "recording" || state === "streaming"
    readonly property bool busy: state === "transcribing"
    property var bars: []
    property string message: ""

    property bool mine: false            // this press started the recording
    property double pressedAt: 0
    property double releasedAt: 0

    function press() {
        // i3 repeats the binding while the key is held
        if (keys.running || Date.now() - releasedAt < 80) return
        pressedAt = Date.now()
        mine = !recording
        if (!installed) { say("voxtype is not installed"); return }
        keys.running = true
        if (mine) run("start")
    }
    // Ends when the keys are physically up, in whichever order they are let go.
    // Stopping only then also keeps Super from turning typed text into shortcuts.
    Process {
        id: keys
        command: [Quickshell.shellPath("scripts/wait-keys-up.py")]
        onExited: {
            root.releasedAt = Date.now()
            if (!root.mine || root.releasedAt - root.pressedAt > 400) root.run("stop")
        }
    }
    function cancel() { if (installed) run("cancel") }
    function say(t) { message = t; clear.restart() }

    // One at a time and in order, so a quick release can't overtake its press
    property var queue: []
    function run(what) { queue = queue.concat([what]); next() }
    function next() {
        if (cmd.running || !queue.length) return
        cmd.command = [root.bin, "record", queue[0]]
        queue = queue.slice(1)
        cmd.running = true
    }
    Process {
        id: cmd
        stderr: StdioCollector { id: err }
        onExited: code => {
            if (code !== 0) { console.warn("voxtype:", err.text); root.say("Dictation isn't running") }
            root.next()
        }
    }

    onRecordingChanged: if (recording) { message = ""; bars = []; gate = 0 }
    onStateChanged: if (state === "idle") outcome.reload()
    Timer { id: clear; interval: 1600; onTriggered: root.message = "" }

    Process { running: true; command: ["test", "-x", root.bin]; onExited: code => root.installed = code === 0 }
    FileView {
        id: stateFile
        path: root.installed ? root.dir + "state" : ""
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: root.state = text().trim() || "idle"
        onLoadFailed: root.state = "idle"
    }
    // The file doesn't exist until the daemon is up
    Timer { interval: 3000; repeat: true; running: root.installed && !stateFile.loaded; onTriggered: stateFile.reload() }
    FileView {
        id: outcome
        path: root.installed ? root.dir + "outcome.json" : ""
        preload: false
        printErrors: false
        onLoaded: {
            let o
            try { o = JSON.parse(text()) } catch (e) { return }
            if (Date.now() - o.at_ms > 3000) return
            const text_ = { no_speech: "No speech heard", too_short: "Too short", empty: "No speech heard",
                no_input: "The microphone is silent", error: "Transcription failed", output_failed: "Couldn't type the text" }[o.outcome]
            if (text_) root.say(text_)
        }
    }
    // cava's auto gain makes silence look loud, so scale the bars by the real
    // level: nothing below -60 dB, full height from -28 dB
    property real gate: 0
    PwNodePeakMonitor {
        id: mic
        node: Audio.source
        enabled: root.recording
        onPeakChanged: {
            const g = Math.max(0, Math.min(1, (20 * Math.log10(Math.max(peak, 1e-6)) + 60) / 32))
            root.gate = g > root.gate ? root.gate + (g - root.gate) * 0.6 : root.gate + (g - root.gate) * 0.12
        }
    }
    Process {
        running: root.recording && !!Audio.source
        command: [Quickshell.shellPath("scripts/mic-spectrum.sh"), Audio.source?.name ?? "auto", String(root.count)]
        stdout: SplitParser { onRead: line => root.bars = line.split(";").slice(0, root.count).map(n => Number(n) / 100 * root.gate) }
    }
}

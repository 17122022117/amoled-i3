pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Pipewire
import qs

Singleton {
    id: root
    readonly property PwNode sink: Pipewire.defaultAudioSink
    readonly property PwNode source: Pipewire.defaultAudioSource
    readonly property real volume: sink?.audio?.volume ?? 0
    readonly property bool muted: sink?.audio?.muted ?? false
    readonly property var sinks: Pipewire.nodes.values.filter(n => n.audio && n.isSink && !n.isStream)
    readonly property var streams: Pipewire.nodes.values.filter(n => n.audio && n.isSink && n.isStream)

    signal changed()   // the volume or mute really changed: show the OSD
    property bool armed: false

    function iconFor(v, m) {
        return m || v <= 0 ? Theme.icon.volOff : v < 0.34 ? Theme.icon.volLow : v < 0.67 ? Theme.icon.volMid : Theme.icon.volHigh
    }
    function set(node, v) { if (node?.audio) node.audio.volume = Math.max(0, Math.min(Math.max(1, node.audio.volume), v)) }
    function toggleMute(node) { if (node?.audio) node.audio.muted = !node.audio.muted }
    function choose(node) { Pipewire.preferredDefaultAudioSink = node }
    function label(n) { return n ? (n.description || n.nickname || n.name) : "No output" }

    PwObjectTracker { objects: [root.sink, root.source].concat(root.sinks ?? [], root.streams ?? []).filter(n => n) }

    // Ignore the changes caused by startup or by switching outputs.
    onSinkChanged: { armed = false; arm.restart() }
    Timer { id: arm; interval: 1000; running: true; onTriggered: root.armed = true }
    onVolumeChanged: if (armed) changed()
    onMutedChanged: if (armed) changed()
}

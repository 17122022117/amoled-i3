pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import qs.services

// CPU, RAM and network come from /proc every 2 s. GPU, disk and temperature
// are only read while the dashboard is open.
Singleton {
    id: root
    readonly property bool detailed: Ui.open === "dashboard"
    readonly property int keep: 60

    property real cpu: 0
    property real memUsed: 0
    property real memTotal: 1
    property real rx: 0
    property real tx: 0
    property string iface: ""
    property string ip: ""
    property string load: ""
    property real temp: 0
    property string tempPath: ""
    property var gpu: null
    property var disk: null

    property var cpuHist: []
    property var memHist: []
    property var rxHist: []
    property var txHist: []
    property var gpuHist: []

    property var lastCpu: null
    property var lastNet: null

    function push(list, v) { return list.concat([v]).slice(-keep) }
    function rate(b) {
        if (b < 1024) return "0K"
        if (b < 1048576) return Math.round(b / 1024) + "K"
        return (b / 1048576).toFixed(b < 10485760 ? 1 : 0) + "M"
    }
    function gib(b) { return (b / 1073741824).toFixed(1) }

    Timer {
        interval: 2000; running: true; repeat: true; triggeredOnStart: true
        onTriggered: {
            statFile.reload(); memFile.reload(); netFile.reload()
            if (root.detailed) { loadFile.reload(); if (root.tempPath) tempFile.reload() }
        }
    }
    Timer { interval: 15000; running: true; repeat: true; triggeredOnStart: true; onTriggered: route.running = true }
    onDetailedChanged: {
        if (!detailed) return
        df.running = true
        loadFile.reload()
        if (tempPath) tempFile.reload()
    }

    FileView {
        id: statFile; path: "/proc/stat"
        onLoaded: {
            const f = text().split("\n")[0].trim().split(/\s+/).slice(1, 9).map(Number)
            const idle = f[3] + f[4], total = f.reduce((a, b) => a + b, 0)
            if (root.lastCpu && total > root.lastCpu.total) {
                root.cpu = 1 - (idle - root.lastCpu.idle) / (total - root.lastCpu.total)
                root.cpuHist = root.push(root.cpuHist, root.cpu)
            }
            root.lastCpu = { idle: idle, total: total }
        }
    }
    FileView {
        id: memFile; path: "/proc/meminfo"
        onLoaded: {
            const t = text()
            const get = k => Number(t.match(new RegExp(k + ":\\s+(\\d+)"))[1]) * 1024
            root.memTotal = get("MemTotal")
            root.memUsed = root.memTotal - get("MemAvailable")
            root.memHist = root.push(root.memHist, root.memUsed / root.memTotal)
        }
    }
    FileView {
        id: netFile; path: "/proc/net/dev"
        onLoaded: {
            const line = text().split("\n").find(l => l.trim().startsWith(root.iface + ":"))
            if (!root.iface || !line) { root.rx = root.tx = 0; root.lastNet = null; return }
            const f = line.split(":")[1].trim().split(/\s+/).map(Number)
            const now = Date.now(), p = root.lastNet
            if (p && p.iface === root.iface && now > p.t) {
                root.rx = Math.max(0, (f[0] - p.rx) * 1000 / (now - p.t))
                root.tx = Math.max(0, (f[8] - p.tx) * 1000 / (now - p.t))
                root.rxHist = root.push(root.rxHist, root.rx)
                root.txHist = root.push(root.txHist, root.tx)
            }
            root.lastNet = { iface: root.iface, rx: f[0], tx: f[8], t: now }
        }
    }
    FileView { id: loadFile; path: "/proc/loadavg"; onLoaded: root.load = text().split(" ").slice(0, 3).join("  ") }
    FileView { id: tempFile; path: root.tempPath; printErrors: false; onLoaded: root.temp = Number(text()) / 1000 }

    Process {
        id: route
        command: ["ip", "-4", "route", "get", "1.1.1.1"]   // local lookup, sends nothing
        stdout: StdioCollector {
            onStreamFinished: {
                root.iface = (text.match(/dev (\S+)/) ?? ["", ""])[1]
                root.ip = (text.match(/src (\S+)/) ?? ["", ""])[1]
            }
        }
    }
    Process {
        running: true
        command: ["sh", "-c", "for h in /sys/class/hwmon/*; do case \"$(cat $h/name)\" in k10temp|zenpower|coretemp) echo $h/temp1_input;; esac; done"]
        stdout: StdioCollector { onStreamFinished: root.tempPath = text.trim().split("\n")[0] }
    }
    Process {
        id: df
        command: ["df", "-B1", "--output=used,size", "/"]
        stdout: StdioCollector {
            onStreamFinished: {
                const f = text.trim().split("\n").pop().trim().split(/\s+/).map(Number)
                root.disk = { used: f[0], total: f[1] }
            }
        }
    }
    Process {
        running: root.detailed
        command: ["nvidia-smi", "--query-gpu=utilization.gpu,temperature.gpu,memory.used,memory.total", "--format=csv,noheader,nounits", "-l", "2"]
        stdout: SplitParser {
            onRead: line => {
                const f = line.split(",").map(Number)
                if (f.length < 4 || isNaN(f[0])) return
                root.gpu = { util: f[0] / 100, temp: f[1], used: f[2] * 1048576, total: f[3] * 1048576 }
                root.gpuHist = root.push(root.gpuHist, root.gpu.util)
            }
        }
    }
}

import QtQuick
import Quickshell
import qs
import qs.services
import qs.widgets

Popup {
    id: root
    name: "dashboard"
    boxWidth: 640

    component Card: Rectangle {
        id: card
        property string icon: ""
        property string title: ""
        property string value: ""
        property string detail: ""
        property alias values: graph.values
        property alias second: graph.second
        property alias max: graph.max
        width: 188; height: 112; radius: 12
        color: Theme.raised
        border { width: 1; color: Theme.border }
        Icon { x: 12; y: 10; height: 18; text: card.icon; color: Theme.dim }
        Txt { x: 34; y: 10; height: 18; text: card.title; color: Theme.dim }
        Txt { anchors { right: parent.right; rightMargin: 12 } y: 10; height: 18; text: card.value; font.bold: true }
        Txt { x: 12; y: 32; width: parent.width - 24; text: card.detail; color: Theme.dim; font.pixelSize: 11 }
        Graph { id: graph; x: 12; y: 54; width: parent.width - 24; height: 46 }
    }
    component Meter: Rectangle {
        id: meter
        property string icon: ""
        property string title: ""
        property string value: ""
        property real level: 0
        width: 188; height: 56; radius: 12
        color: Theme.raised
        border { width: 1; color: Theme.border }
        Icon { x: 12; y: 10; height: 18; text: meter.icon; color: Theme.dim }
        Txt { x: 34; y: 10; height: 18; text: meter.title; color: Theme.dim }
        Txt { anchors { right: parent.right; rightMargin: 12 } y: 10; height: 18; text: meter.value }
        Rectangle {
            x: 12; y: 38; width: parent.width - 24; height: 6; radius: 3; color: Theme.track
            Rectangle { width: parent.width * Math.max(0, Math.min(1, meter.level)); height: 6; radius: 3; color: meter.level > 0.9 ? Theme.urgent : Theme.accent }
        }
    }

    Grid {
        columns: 3; spacing: 22; columnSpacing: 22; rowSpacing: 12
        Card { icon: Theme.icon.cpu; title: "CPU"; value: Math.round(Sys.cpu * 100) + "%"; detail: "load " + Sys.load; values: Sys.cpuHist }
        Card {
            icon: Theme.icon.gpu; title: "GPU"; values: Sys.gpuHist
            value: Sys.gpu ? Math.round(Sys.gpu.util * 100) + "%" : "…"
            detail: Sys.gpu ? Sys.gib(Sys.gpu.used) + " / " + Sys.gib(Sys.gpu.total) + " GiB" : ""
        }
        Card { icon: Theme.icon.ram; title: "RAM"; value: Math.round(Sys.memUsed / Sys.memTotal * 100) + "%"; detail: Sys.gib(Sys.memUsed) + " / " + Sys.gib(Sys.memTotal) + " GiB"; values: Sys.memHist }
        Meter { icon: Theme.icon.temp; title: "CPU"; value: Math.round(Sys.temp) + "°C"; level: Sys.temp / 100 }
        Meter { icon: Theme.icon.temp; title: "GPU"; value: Sys.gpu ? Math.round(Sys.gpu.temp) + "°C" : "…"; level: Sys.gpu ? Sys.gpu.temp / 100 : 0 }
        Meter { icon: Theme.icon.disk; title: "Disk"; value: Sys.disk ? Math.round(Sys.disk.used / Sys.disk.total * 100) + "%" : "…"; level: Sys.disk ? Sys.disk.used / Sys.disk.total : 0 }
    }

    Row {
        width: parent.width; spacing: 22
        Rectangle {
            width: 293; height: 248; radius: 12; color: Theme.raised; border { width: 1; color: Theme.border }
            Icon { x: 12; y: 12; height: 18; text: Theme.icon.net; color: Theme.dim }
            Txt { x: 34; y: 12; height: 18; text: Sys.iface || "offline" }
            Txt { anchors { right: parent.right; rightMargin: 12 } y: 12; height: 18; text: Sys.ip; color: Theme.dim }
            Txt { x: 12; y: 40; height: 18; text: Theme.icon.down + " " + Sys.rate(Sys.rx) + "B/s"; font.bold: true }
            Txt { x: 150; y: 40; height: 18; text: Theme.icon.up + " " + Sys.rate(Sys.tx) + "B/s"; color: Theme.dim }
            Graph { x: 12; y: 70; width: parent.width - 24; height: 166; values: Sys.rxHist; second: Sys.txHist; max: 0 }
        }
        Rectangle {
            id: cal
            width: 293; height: 248; radius: 12; color: Theme.raised; border { width: 1; color: Theme.border }
            property int offset: 0
            SystemClock { id: clock; precision: SystemClock.Hours; enabled: root.visible }
            readonly property date today: clock.date
            readonly property date first: new Date(today.getFullYear(), today.getMonth() + offset, 1)
            readonly property int lead: (first.getDay() + 6) % 7      // weeks start on Monday
            Connections { target: root; function onVisibleChanged() { cal.offset = 0 } }
            WheelHandler { onWheel: e => cal.offset += e.angleDelta.y > 0 ? -1 : 1 }
            IconButton { x: 8; y: 8; icon: Theme.icon.left; onClicked: cal.offset-- }
            Txt { y: 8; width: parent.width; height: 28; horizontalAlignment: Text.AlignHCenter; text: Qt.formatDate(cal.first, "MMMM yyyy"); font.bold: true }
            IconButton { anchors { right: parent.right; rightMargin: 8 } y: 8; icon: Theme.icon.right; onClicked: cal.offset++ }
            Grid {
                x: 12; y: 42; columns: 7
                Repeater {
                    model: ["Mo", "Tu", "We", "Th", "Fr", "Sa", "Su"]
                    Txt { required property string modelData; width: 38; height: 26; text: modelData; color: Theme.dim; horizontalAlignment: Text.AlignHCenter; font.pixelSize: 11 }
                }
                Repeater {
                    model: 42
                    Item {
                        id: cell
                        required property int index
                        readonly property date d: new Date(cal.first.getFullYear(), cal.first.getMonth(), index - cal.lead + 1)
                        readonly property bool now: d.toDateString() === cal.today.toDateString()
                        width: 38; height: 28
                        Rectangle { visible: cell.now; anchors.centerIn: parent; width: 26; height: 26; radius: 13; color: Theme.accent }
                        Txt {
                            anchors.centerIn: parent; text: cell.d.getDate(); font.bold: cell.now
                            color: cell.now ? Theme.accentText : cell.d.getMonth() === cal.first.getMonth() ? Theme.text : "#3a3a3a"
                        }
                    }
                }
            }
        }
    }
}

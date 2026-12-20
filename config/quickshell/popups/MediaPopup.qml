import QtQuick
import Quickshell
import Quickshell.Widgets
import qs
import qs.services
import qs.widgets

Popup {
    id: root
    name: "media"
    boxWidth: 400

    readonly property var p: Media.player
    function time(s) { s = Math.max(0, Math.floor(s)); return Math.floor(s / 60) + ":" + String(s % 60).padStart(2, "0") }
    // MPRIS doesn't announce position; ask for it while visible
    Timer { interval: 1000; repeat: true; running: root.visible && (root.p?.isPlaying ?? false); onTriggered: root.p.positionChanged() }

    Row {
        visible: Media.active
        width: parent.width; spacing: 14
        ClippingRectangle {
            width: 96; height: 96; radius: 12; color: Theme.hover
            Icon { anchors.centerIn: parent; text: Theme.icon.music; font.pixelSize: 36; color: Theme.dim }
            Image { anchors.fill: parent; source: root.p?.trackArtUrl ?? ""; fillMode: Image.PreserveAspectCrop; asynchronous: true; sourceSize: Qt.size(192, 192) }
        }
        Column {
            width: parent.width - 110; spacing: 4
            Txt { width: parent.width; text: Media.title; font.bold: true; font.pixelSize: 14 }
            Txt { width: parent.width; text: Media.artist || (root.p?.identity ?? ""); color: Theme.dim }
            Row {
                spacing: 8; topPadding: 8
                IconButton { width: 36; height: 36; iconSize: 20; icon: Theme.icon.prev; enabled: root.p?.canGoPrevious ?? false; onClicked: root.p.previous() }
                IconButton { width: 36; height: 36; iconSize: 20; filled: true; icon: root.p?.isPlaying ? Theme.icon.pause : Theme.icon.play; enabled: root.p?.canTogglePlaying ?? false; onClicked: root.p.togglePlaying() }
                IconButton { width: 36; height: 36; iconSize: 20; icon: Theme.icon.next; enabled: root.p?.canGoNext ?? false; onClicked: root.p.next() }
            }
        }
    }
    Row {
        visible: Media.active && (root.p?.lengthSupported ?? false) && root.p.length > 0
        width: parent.width; spacing: 8
        Txt { width: 44; text: root.time(root.p?.position ?? 0); color: Theme.dim }
        Slider {
            width: parent.width - 104; live: false
            enabled: root.p?.canSeek ?? false
            value: root.p && root.p.length > 0 ? root.p.position / root.p.length : 0
            onMoved: v => root.p.position = v * root.p.length
        }
        Txt { width: 44; text: root.time(root.p?.length ?? 0); color: Theme.dim; horizontalAlignment: Text.AlignRight }
    }
    Rectangle { visible: Media.active; width: parent.width; height: 1; color: Theme.border }

    component Level: Row {
        id: lv
        property var node
        property string onIcon: ""
        property string offIcon: ""
        readonly property real vol: node?.audio?.volume ?? 0
        readonly property bool muted: node?.audio?.muted ?? false
        width: parent.width; spacing: 8
        IconButton {
            icon: lv.onIcon ? (lv.muted ? lv.offIcon : lv.onIcon) : Audio.iconFor(lv.vol, lv.muted)
            iconColor: lv.muted ? Theme.dim : Theme.text
            onClicked: Audio.toggleMute(lv.node)
        }
        Slider { anchors.verticalCenter: parent.verticalCenter; width: parent.width - 84; value: lv.vol; dimmed: lv.muted; onMoved: v => Audio.set(lv.node, v) }
        Txt { anchors.verticalCenter: parent.verticalCenter; width: 40; text: Math.round(lv.vol * 100) + "%"; horizontalAlignment: Text.AlignRight }
    }

    Level { node: Audio.sink }
    Level { node: Audio.source; visible: !!Audio.source; onIcon: Theme.icon.mic; offIcon: Theme.icon.micOff }

    Txt { text: "Output"; color: Theme.dim }
    Column {
        width: parent.width; spacing: 2
        Repeater {
            model: ScriptModel { values: Audio.sinks }
            Rectangle {
                id: out
                required property var modelData
                readonly property bool current: modelData === Audio.sink
                width: parent.width; height: 30; radius: 10
                color: current || outArea.containsMouse ? Theme.hover : "transparent"
                Txt { x: 10; height: parent.height; width: parent.width - 44; text: Audio.label(out.modelData); color: out.current ? Theme.text : Theme.dim }
                Icon { visible: out.current; text: Theme.icon.check; anchors { right: parent.right; rightMargin: 10; verticalCenter: parent.verticalCenter } }
                MouseArea { id: outArea; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: Audio.choose(out.modelData) }
            }
        }
    }

    Txt { visible: Audio.streams.length > 0; text: "Apps"; color: Theme.dim }
    Flickable {
        visible: Audio.streams.length > 0
        width: parent.width; height: Math.min(apps.implicitHeight, 260)
        contentHeight: apps.implicitHeight; clip: true; boundsBehavior: Flickable.StopAtBounds
        Column {
            id: apps
            width: parent.width; spacing: 6
            Repeater {
                model: ScriptModel { values: Audio.streams }
                Column {
                    id: app
                    required property var modelData
                    width: parent.width
                    Txt { width: parent.width; leftPadding: 6; text: app.modelData.properties["application.name"] || Audio.label(app.modelData) }
                    Level { node: app.modelData }
                }
            }
        }
    }
}

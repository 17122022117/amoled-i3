import QtQuick
import Quickshell
import Quickshell.Widgets
import Quickshell.Services.SystemTray
import qs
import qs.services
import qs.widgets

PanelWindow {
    id: bar
    anchors { left: true; right: true; bottom: true }
    implicitHeight: Theme.barHeight + 10
    color: "transparent"

    Row {
        id: left
        x: Theme.edge
        spacing: 8
        Island {
            pad: 5
            spacing: 4
            Repeater {
                model: ScriptModel { values: Wm.workspaces }
                Rectangle {
                    id: ws
                    required property var modelData
                    anchors.verticalCenter: parent.verticalCenter
                    width: modelData.focused ? 36 : 22; height: 22; radius: 11
                    color: modelData.urgent ? Theme.urgent : modelData.focused ? Theme.accent : wsArea.containsMouse ? Theme.hover : "transparent"
                    Behavior on width { NumberAnimation { duration: Theme.anim; easing.type: Easing.OutCubic } }
                    Behavior on color { ColorAnimation { duration: Theme.anim } }
                    Txt {
                        anchors.centerIn: parent
                        text: ws.modelData.name
                        font.bold: ws.modelData.focused
                        color: ws.modelData.focused || ws.modelData.urgent ? Theme.accentText : Theme.dim
                    }
                    MouseArea {
                        id: wsArea
                        anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                        onClicked: Quickshell.execDetached([Quickshell.shellPath("scripts/ws-toggle"), String(ws.modelData.number)])
                    }
                }
            }
        }
        Island {
            visible: Wm.mode !== "default"
            color: Theme.accent
            Txt { text: Wm.mode; color: Theme.accentText; font.bold: true; height: parent.height }
        }
    }

    Row {
        id: center
        // The focused window is what's playing (a YouTube tab, say): one title is enough
        function plain(t) { return t.toLowerCase().replace(/[^\p{L}\p{N}]/gu, "") }
        readonly property bool same: Media.active && plain(Media.title).length > 2 && plain(Wm.title).includes(plain(Media.title))
        // Centered, but never under the side islands
        readonly property real room: right.x - 16 - (left.x + left.width + 16)
        x: Math.max(left.x + left.width + 16, Math.min(right.x - 16 - width, (bar.width - width) / 2))
        spacing: 8
        Island {
            visible: Wm.title !== "" && !center.same
            Txt { text: Wm.title; height: parent.height; width: Math.min(implicitWidth, Media.active ? 240 : 420, center.room - 40) }
        }
        Island {
            visible: Media.active
            clickable: true
            active: Ui.open === "media"
            onClicked: Ui.toggle("media")
            onMiddleClicked: Media.player?.togglePlaying()
            Icon { text: Media.player?.isPlaying ? Theme.icon.music : Theme.icon.pause; height: parent.height; font.pixelSize: 14 }
            Txt { text: Media.title; height: parent.height; width: Math.min(implicitWidth, center.same ? Math.min(420, center.room - 70) : 220) }
        }
    }

    Row {
        id: right
        x: bar.width - width - Theme.edge
        spacing: 8
        // First in the row: its width changes, and this way nothing else moves
        Island {
            spacing: 9
            clickable: true
            active: Ui.open === "dashboard"
            onClicked: Ui.toggle("dashboard")
            component Stat: Row {
                property alias icon: i.text
                property alias text: t.text
                height: parent.height; spacing: 3
                Icon { id: i; color: Theme.dim; height: parent.height; font.pixelSize: 14 }
                Txt { id: t; height: parent.height }
            }
            Stat { icon: Theme.icon.down; text: Sys.iface ? Sys.rate(Sys.rx) : "off" }
            Stat { icon: Theme.icon.up; text: Sys.iface ? Sys.rate(Sys.tx) : "off" }
            Stat { icon: Theme.icon.cpu; text: Math.round(Sys.cpu * 100) + "%" }
            Stat { icon: Theme.icon.ram; text: Math.round(Sys.memUsed / Sys.memTotal * 100) + "%" }
        }
        Island {
            visible: tray.count > 0
            spacing: 10
            Repeater {
                id: tray
                model: SystemTray.items
                Item {
                    id: item
                    required property var modelData
                    readonly property string glyph: TrayIcons.glyph(modelData)
                    anchors.verticalCenter: parent.verticalCenter
                    implicitWidth: 16; implicitHeight: 16
                    Icon { anchors.centerIn: parent; visible: item.glyph !== ""; text: item.glyph; color: TrayIcons.dim(item.modelData) ? Theme.dim : Theme.text }
                    IconImage { anchors.fill: parent; visible: item.glyph === ""; source: item.glyph === "" ? item.modelData.icon : "" }
                    MouseArea {
                        anchors.fill: parent; anchors.margins: -4
                        cursorShape: Qt.PointingHandCursor
                        acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                        onClicked: e => {
                            const m = item.modelData
                            if (e.button === Qt.MiddleButton) m.secondaryActivate()
                            else if (e.button === Qt.LeftButton && !m.onlyMenu) m.activate()
                            else if (m.hasMenu) Ui.showTray(m, item.mapToItem(null, 8, 0).x)
                        }
                        onWheel: w => item.modelData.scroll(w.angleDelta.y, false)
                    }
                }
            }
        }
        Island {
            visible: Links.obs || Links.updates > 0
            spacing: 10
            Icon { visible: Links.obs; text: Theme.icon.record; color: Theme.urgent; height: parent.height }
            Row {
                visible: Links.updates > 0
                height: parent.height; spacing: 4
                Icon { text: Theme.icon.pkg; height: parent.height }
                Txt { text: Links.updates; height: parent.height }
            }
        }
        Island {
            visible: Vm.present
            pad: 9
            clickable: true
            onClicked: Vm.open()
            onRightClicked: Vm.stop()
            // Drawn, not a font glyph, so it is sharp and exactly centered
            Grid {
                id: win
                anchors.verticalCenter: parent.verticalCenter
                columns: 2; spacing: 2
                Repeater {
                    model: 4
                    Rectangle { width: 6; height: 6; color: Vm.armed ? Theme.urgent : Vm.on || Vm.busy ? Theme.text : Theme.dim }
                }
                SequentialAnimation on opacity {
                    running: Vm.busy
                    loops: Animation.Infinite
                    onStopped: win.opacity = 1
                    NumberAnimation { to: 0.25; duration: 700; easing.type: Easing.InOutSine }
                    NumberAnimation { to: 1; duration: 700; easing.type: Easing.InOutSine }
                }
            }
        }
        Island {
            clickable: true
            active: Ui.open === "media"
            onClicked: Ui.toggle("media")
            onMiddleClicked: Audio.toggleMute(Audio.sink)
            onScrolled: s => Audio.set(Audio.sink, Audio.volume + s * 0.05)
            Icon { text: Audio.iconFor(Audio.volume, Audio.muted); color: Audio.muted ? Theme.dim : Theme.text; height: parent.height }
            Txt { text: Math.round(Audio.volume * 100) + "%"; color: Audio.muted ? Theme.dim : Theme.text; height: parent.height }
        }
        Island {
            clickable: true
            active: Ui.open === "notifications"
            onClicked: Ui.toggle("notifications")
            onMiddleClicked: Notifs.dnd = !Notifs.dnd
            Icon { text: Notifs.dnd ? Theme.icon.bellOff : Theme.icon.bell; color: Notifs.dnd || !Notifs.all.length ? Theme.dim : Theme.text; height: parent.height }
            Txt { visible: Notifs.all.length > 0; text: Notifs.all.length; height: parent.height }
        }
        Island {
            clickable: true
            onClicked: Ui.toggle("dashboard")
            SystemClock { id: clock; precision: SystemClock.Seconds }
            Txt { text: Qt.formatDateTime(clock.date, "ddd d MMM"); color: Theme.dim; height: parent.height }
            Txt { text: Qt.formatDateTime(clock.date, "HH:mm:ss"); font.bold: true; height: parent.height }
        }
        Island {
            pad: 8
            clickable: true
            active: Ui.open === "power"
            onClicked: Ui.toggle("power")
            Icon { text: Theme.icon.power; height: parent.height }
        }
    }
}

// Desktop shell for i3/X11
import QtQuick
import Quickshell
import Quickshell.Io
import qs
import qs.bar
import qs.popups
import qs.services

ShellRoot {
    id: root
    readonly property var mainScreen: Quickshell.screens.find(s => s.name === Theme.monitor) ?? Quickshell.screens[0] ?? null

    Variants {
        model: root.mainScreen ? [root.mainScreen] : []
        Scope {
            id: scope
            required property var modelData
            Bar { id: bar; screen: scope.modelData }
            MediaPopup { bar: bar }
            NotificationPopup { bar: bar }
            DashboardPopup { bar: bar }
            PowerPopup { bar: bar }
            TrayMenu { bar: bar }
            Toasts { bar: bar }
            VolumeOsd { bar: bar }
            VoiceOverlay { bar: bar }
        }
    }

    // qs ipc call ui toggle media|notifications|dashboard|power
    IpcHandler {
        target: "ui"
        function toggle(name: string): void { Ui.toggle(name) }
        function close(): void { Ui.open = "" }
        function dnd(): void { Notifs.dnd = !Notifs.dnd }
        function clear(): void { Notifs.clear() }
    }

    // Bound in i3 to press and release of Mod+x
    IpcHandler {
        target: "voice"
        function press(): void { Voice.press() }
        function cancel(): void { Voice.cancel() }
    }
}

pragma Singleton
import QtQuick
import Quickshell

// Which popup is open. Only one at a time.
Singleton {
    property string open: ""
    property var trayItem: null
    property real trayX: 0

    function toggle(name) {
        open = open === name ? "" : name
    }
    function showTray(item, x) {
        if (open === "tray" && trayItem === item) { open = ""; return }
        open = ""
        trayItem = item
        trayX = x
        open = "tray"
    }
}

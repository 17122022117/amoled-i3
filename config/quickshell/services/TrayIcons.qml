pragma Singleton
import QtQuick
import Quickshell
import qs

// Draws known tray icons in the shell's own style. Anything not listed here
// keeps the icon its app provides.
Singleton {
    function glyph(item) {
        const id = (item.id + " " + item.title).toLowerCase(), icon = String(item.icon)
        if (id.includes("openrgb")) return Theme.icon.rgb
        if (id.includes("blueman"))
            return icon.includes("disabled") ? Theme.icon.btOff : icon.includes("active") ? Theme.icon.btOn : Theme.icon.bt
        if (id.includes("nm-applet")) {
            if (icon.includes("vpn")) return Theme.icon.vpn
            if (icon.includes("no-connection")) return Theme.icon.netOff
            const wifi = icon.match(/nm-signal-(\d+)/)
            return wifi ? Theme.icon["wifi" + Math.round(Number(wifi[1]) / 25)] : Theme.icon.net
        }
        return ""
    }
    function dim(item) { return /disabled|no-connection|connecting/.test(String(item.icon)) }
}

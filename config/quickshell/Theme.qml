pragma Singleton
import QtQuick
import Quickshell

Singleton {
    readonly property string monitor: ""     // e.g. "DP-1" (see xrandr); empty = first monitor

    readonly property color bg: "#000000"
    readonly property color raised: "#0a0a0a"
    readonly property color hover: "#1a1a1a"
    readonly property color border: "#1f1f1f"
    readonly property color track: "#262626"
    readonly property color text: "#ffffff"
    readonly property color dim: "#7a7a7a"
    readonly property color accent: "#ffffff"
    readonly property color accentText: "#000000"
    readonly property color urgent: "#ff4d4d"

    readonly property string font: "InputMono Nerd Font"
    readonly property int size: 12
    readonly property int radius: 16
    readonly property int edge: 15      // lines up with the i3 gaps
    readonly property int barHeight: 32
    readonly property int anim: 160

    // Material Design icons from the Nerd Font
    readonly property var icon: {
        const c = {
            volHigh: 0xF057E, volLow: 0xF057F, volMid: 0xF0580, volOff: 0xF0581,
            mic: 0xF036C, micOff: 0xF036D, speaker: 0xF04C3,
            bell: 0xF009A, bellOff: 0xF009B, power: 0xF0425, restart: 0xF0709, logout: 0xF0343,
            play: 0xF040A, pause: 0xF03E4, next: 0xF04AD, prev: 0xF04AE, music: 0xF0387,
            cpu: 0xF0EE0, ram: 0xF035B, gpu: 0xF08AE, disk: 0xF02CA, temp: 0xF050F,
            down: 0xF0045, up: 0xF005D, net: 0xF0200, pkg: 0xF03D3, pc: 0xF0379, clip: 0xF0147,
            record: 0xF044A, close: 0xF0156, bt: 0xF00AF, btOff: 0xF00B2, btOn: 0xF00B1, netOff: 0xF0202, vpn: 0xF0582,
            wifi0: 0xF092F, wifi1: 0xF091F, wifi2: 0xF0922, wifi3: 0xF0925, wifi4: 0xF0928, rgb: 0xF03D8, left: 0xF0141, right: 0xF0142, check: 0xF012C, clear: 0xF05E9, windows: 0xF05B3
        }
        const out = {}
        for (const k in c) out[k] = String.fromCodePoint(c[k])
        return out
    }
}

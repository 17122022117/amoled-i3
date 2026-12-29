pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Mpris

Singleton {
    readonly property string preferred: "fooyin"    // wins over other players in the same state
    readonly property var players: {
        const all = [...Mpris.players.values], mine = p => p.dbusName.includes(preferred)
        return all.filter(mine).concat(all.filter(p => !mine(p)))
    }
    readonly property MprisPlayer player: players.find(p => p.isPlaying) ?? players.find(p => p.trackTitle) ?? null
    readonly property bool active: player !== null && !!player.trackTitle
    readonly property string title: player?.trackTitle ?? ""
    readonly property string artist: player?.trackArtist ?? ""
}

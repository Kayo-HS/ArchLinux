import Quickshell
import Quickshell.Services.Mpris
import QtQuick

// Acha o player do YouTube Music entre os players MPRIS
Scope {
    id: root

    // Se o seu app tiver outro nome (veja com "playerctl -l"), inclua aqui
    readonly property var names: /ytm|youtube.?music/i

    readonly property var player:
        Mpris.players.values.find(p =>
            names.test([p.dbusName, p.identity, p.desktopEntry].join(" "))
        ) ?? null

    // Só conta como disponível quando há uma música carregada
    readonly property bool available: player !== null && player.trackTitle !== ""
    readonly property bool playing: available && player.isPlaying
    readonly property string title: available ? player.trackTitle : ""
    readonly property string artist: available ? (player.trackArtist || "Artista desconhecido") : ""

    function toggle() {
        if (player && player.canTogglePlaying)
            player.togglePlaying()
    }

    function next() {
        if (player && player.canGoNext)
            player.next()
    }

    function previous() {
        if (player && player.canGoPrevious)
            player.previous()
    }
}

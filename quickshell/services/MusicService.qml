import Quickshell
import Quickshell.Io
import Quickshell.Services.Mpris
import QtQuick

// Player do YouTube Music (via MPRIS) que continua na barra mesmo com o app
// fechado: lembra a última música e, ao dar play, abre o app e toca.
Scope {
    id: root

    // Se o seu app tiver outro nome ("playerctl -l")
    readonly property var names: /ytm|youtube.?music/i

    // Comando que abre o YouTube Music (o mesmo do keybinds.lua)
    readonly property var launchCommand: ["ytmdesktop2"]

    readonly property string appName: "YOUTUBE MUSIC"

    // true = o player fica sempre na barra, mesmo sem nenhuma música lembrada
    readonly property bool persistent: true

    // ---- Estado real do player (só existe com o app aberto) ----
    readonly property var player:
        Mpris.players.values.find(p =>
            names.test([p.dbusName, p.identity, p.desktopEntry].join(" "))
        ) ?? null

    // App aberto e com uma música carregada
    readonly property bool live: player !== null && player.trackTitle !== ""

    // Última música lembrada ({ title, artist, artUrl })
    property var saved: ({})

    // Abrindo o app depois de um clique no play
    property bool launching: false
    property bool pendingPlay: false

    // ---- O que a interface usa ----
    readonly property bool available: live || persistent
    readonly property bool playing: live && player.isPlaying
    readonly property bool canControl: live

    readonly property string title:
        live ? player.trackTitle : (saved.title || "YouTube Music")

    readonly property string artist:
        live ? (player.trackArtist || "Artista desconhecido")
            : (saved.artist || "Aperte play para abrir")

    readonly property string artUrl:
        live ? (player.trackArtUrl ?? "") : (saved.artUrl || "")

    function toggle() {
        // App aberto e com música: play/pause normal
        if (live) {
            if (player.canTogglePlaying)
                player.togglePlaying()
            return
        }

        if (launching)
            return

        launching = true
        pendingPlay = true
        giveUp.restart()

        if (player === null)
            Quickshell.execDetached(launchCommand)      // app fechado: abre
        else if (player.canPlay)
            player.play()                               // app aberto, sem faixa
    }

    function next() {
        if (live && player.canGoNext)
            player.next()
    }

    function previous() {
        if (live && player.canGoPrevious)
            player.previous()
    }

    // ---- Depois de abrir o app: espera assentar e dá play ----
    onLiveChanged: {
        if (!live)
            return

        if (pendingPlay)
            settle.restart()
        else
            launching = false
    }

    Timer {
        id: settle

        interval: 1200

        onTriggered: {
            if (root.player && !root.player.isPlaying && root.player.canPlay)
                root.player.play()

            root.pendingPlay = false
            root.launching = false
            giveUp.stop()
        }
    }

    // Desiste se o app não aparecer em 20 segundos
    Timer {
        id: giveUp

        interval: 20000

        onTriggered: {
            root.pendingPlay = false
            root.launching = false
        }
    }

    // ---- Lembra a última música ----
    readonly property string liveTitle: live ? player.trackTitle : ""
    readonly property string liveArtist: live ? player.trackArtist : ""
    readonly property string liveArt: live ? (player.trackArtUrl ?? "") : ""

    onLiveTitleChanged: saveTimer.restart()
    onLiveArtistChanged: saveTimer.restart()
    onLiveArtChanged: saveTimer.restart()

    // Espera um pouco: título, artista e capa chegam em momentos diferentes
    Timer {
        id: saveTimer

        interval: 700
        onTriggered: root.save()
    }

    function save() {
        if (!live)
            return

        const data = {
            title: player.trackTitle,
            artist: player.trackArtist || "",
            artUrl: player.trackArtUrl ?? ""
        }

        saved = data
        store.setText(JSON.stringify(data))
    }

    FileView {
        id: store

        path: Quickshell.env("HOME") + "/.cache/archrice/last-track.json"
        printErrors: false

        onLoaded: {
            try { root.saved = JSON.parse(text()) } catch (e) {}
        }
    }

    // Garante que a pasta de cache existe
    Process {
        running: true
        command: ["mkdir", "-p", Quickshell.env("HOME") + "/.cache/archrice"]
    }
}

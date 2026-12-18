import Quickshell
import Quickshell.Io
import Quickshell.Services.Mpris
import QtQuick

// Player do YouTube Music (via MPRIS) que continua na barra mesmo com o app
// fechado: lembra a última música e, ao dar play, abre o app e toca.
Scope {
    id: root

    // Se o seu app tiver outro nome (veja com "playerctl -l"), inclua aqui
    readonly property var names: /ytm|youtube.?music/i

    // Nome do processo do app, para saber se ele está aberto mesmo sem MPRIS
    readonly property string processPattern: "ytmdesktop|youtube-music|youtube_music"

    // Comando que abre o YouTube Music (o mesmo do seu keybinds.lua)
    readonly property var launchCommand: ["ytmdesktop2"]

    readonly property string appName: "YOUTUBE MUSIC"

    // true = o player fica sempre na barra, mesmo sem nenhuma música lembrada
    readonly property bool persistent: true

    // ---- Estado real do app ----
    function matches(p) {
        if (names.test([p.dbusName, p.identity, p.desktopEntry].join(" ")))
            return true

        // YouTube Music aberto no navegador (a aba expõe a URL no MPRIS)
        const url = p.metadata ? String(p.metadata["xesam:url"] ?? "") : ""
        return url.includes("music.youtube.com")
    }

    readonly property var player:
        Mpris.players.values.find(p => matches(p)) ?? null

    // App aberto e registrado no MPRIS (mesmo sem música carregada)
    readonly property bool connected: player !== null

    // App aberto e com uma música carregada
    readonly property bool live: connected && player.trackTitle !== ""

    // O processo do app existe (checado com pgrep enquanto não há player)
    property bool appRunning: false

    // App aberto por qualquer critério
    readonly property bool appOpen: connected || appRunning

    // Última música lembrada ({ title, artist, artUrl })
    property var saved: ({})

    // Abrindo o app depois de um clique no play
    property bool launching: false
    property bool pendingPlay: false

    // ---- O que a interface usa ----
    readonly property bool available: live || persistent
    readonly property bool playing: live && player.isPlaying
    readonly property bool canControl: connected

    readonly property string title:
        live ? player.trackTitle : (saved.title || "YouTube Music")

    readonly property string artist:
        live ? (player.trackArtist || "Artista desconhecido")
             : (saved.artist || (appOpen ? "Abra uma música no app" : "Aperte play para abrir"))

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

        // App aberto, com player no MPRIS mas sem faixa: manda tocar
        if (connected) {
            if (player.canPlay)
                player.play()
            else if (player.canTogglePlaying)
                player.togglePlaying()

            launching = true
            pendingPlay = true
            giveUp.restart()
            return
        }

        // App já está rodando mas ainda não aparece no MPRIS: não abre outro
        if (appRunning)
            return

        // App fechado: abre e toca assim que aparecer
        launching = true
        pendingPlay = true
        giveUp.restart()
        Quickshell.execDetached(launchCommand)
    }

    function next() {
        if (connected && player.canGoNext)
            player.next()
    }

    function previous() {
        if (connected && player.canGoPrevious)
            player.previous()
    }

    // ---- Depois de abrir o app: espera assentar e dá play ----
    onConnectedChanged: {
        if (connected && pendingPlay)
            settle.restart()
    }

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

    // ---- O processo do app existe? (só confere enquanto não há player) ----
    Process {
        id: appCheck

        command: ["pgrep", "-fi", root.processPattern]
        onExited: (code, status) => root.appRunning = (code === 0)
    }

    Timer {
        interval: 3000
        repeat: true
        running: !root.connected
        triggeredOnStart: true

        onTriggered: if (!appCheck.running) appCheck.running = true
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

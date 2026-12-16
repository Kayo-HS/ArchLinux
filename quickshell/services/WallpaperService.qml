pragma Singleton

import Quickshell
import Quickshell.Io
import Qt.labs.folderlistmodel
import QtQuick

// Lista os wallpapers, gera miniaturas dos vídeos e aplica o escolhido.
// O backend continua sendo o changewallpaper.sh (swww / mpvpaper / wal).
Singleton {
    id: root

    readonly property string home: Quickshell.env("HOME")
    readonly property string wallDir: home + "/.config/archrice/wallpapers"
    readonly property string cacheDir: home + "/.cache/archrice/wall-thumbs"
    readonly property string script: home + "/.config/archrice/scripts/changewallpaper.sh"

    // Seletor aberto?
    property bool open: false

    // Wallpaper atual (lido de ~/.cache/current_wallpaper)
    property string currentPath: ""

    // Miniaturas de vídeo prontas?
    property bool thumbsReady: false
    property int thumbsRev: 0

    property alias model: folderModel
    readonly property int count: folderModel.count

    function isVideo(name) {
        return /\.(mp4|mkv|webm|mov)$/i.test(name)
    }

    function thumbFor(name) {
        return cacheDir + "/" + name + ".jpg"
    }

    function nameAt(i) {
        return i >= 0 && i < folderModel.count ? folderModel.get(i, "fileName") : ""
    }

    function indexOfCurrent() {
        for (let i = 0; i < folderModel.count; i++) {
            if (folderModel.get(i, "filePath") === currentPath)
                return i
        }
        return Math.max(0, Math.floor(folderModel.count / 2))
    }

    function toggle() { open = !open }

    function refreshThumbs() {
        if (!thumbProc.running)
            thumbProc.running = true
    }

    function apply(path) {
        if (!path || applyProc.running)
            return

        currentPath = path
        applyProc.command = ["bash", script, path]
        applyProc.running = true
        open = false
    }

    Component.onCompleted: refreshThumbs()

    // Pasta de wallpapers
    FolderListModel {
        id: folderModel

        folder: "file://" + root.wallDir
        nameFilters: ["*.jpg", "*.jpeg", "*.png", "*.webp", "*.mp4", "*.mkv", "*.webm", "*.mov"]
        caseSensitive: false
        showDirs: false
        sortField: FolderListModel.Name
    }

    // Wallpaper atual
    FileView {
        path: root.home + "/.cache/current_wallpaper"
        watchChanges: true

        onFileChanged: reload()
        onLoaded: root.currentPath = text().trim()
    }

    // Extrai um frame de cada vídeo (só os que ainda não têm miniatura)
    Process {
        id: thumbProc

        command: [
            "bash", "-c",
            'mkdir -p "$2"; for f in "$1"/*; do case "${f,,}" in *.mp4|*.mkv|*.webm|*.mov) ' +
            't="$2/$(basename "$f").jpg"; if [ ! -s "$t" ]; then ' +
            'ffmpeg -v error -ss 3 -i "$f" -frames:v 1 -vf scale=-2:480 -y "$t" 2>/dev/null; ' +
            '[ -s "$t" ] || ffmpeg -v error -i "$f" -frames:v 1 -vf scale=-2:480 -y "$t" 2>/dev/null; ' +
            'fi;; esac; done',
            "_", root.wallDir, root.cacheDir
        ]

        onExited: {
            root.thumbsReady = true
            root.thumbsRev++
        }
    }

    // Aplica o wallpaper e regera as cores
    Process {
        id: applyProc
    }
}

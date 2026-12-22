pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

// Histórico da área de transferência (estilo Win + V).
// Usa wl-clipboard para observar e o cliphist para guardar o histórico.
//   sudo pacman -S wl-clipboard cliphist
Singleton {
    id: root

    readonly property string home: Quickshell.env("HOME")
    readonly property string thumbDir: home + "/.cache/archrice/clip-thumbs"

    // Guardar também o que você seleciona com o mouse (seleção primária).
    // Gera bastante entrada; ponha false para guardar só o Ctrl+C.
    readonly property bool watchPrimary: true

    // Colar automaticamente depois de escolher (precisa do wtype).
    // Em terminais o Ctrl+V pode não funcionar, por isso vem desligado.
    readonly property bool autoPaste: false

    readonly property int maxItems: 30

    property bool open: false

    // [{ id, raw, preview, isImage, info }]
    property var items: []

    // Posição do mouse (coordenadas globais do Hyprland); -1 = desconhecida
    property real cursorX: -1
    property real cursorY: -1

    // Sobe quando as miniaturas de imagem ficam prontas
    property int thumbsRev: 0

    function toggle() {
        if (open)
            open = false
        else
            show()
    }

    // Lê o histórico, depois a posição do mouse, e só então abre
    function show() {
        if (!listProc.running)
            listProc.running = true
    }

    function refresh() {
        if (!listProc.running)
            listProc.running = true
    }

    function parse(text) {
        const out = []

        for (const line of text.split("\n")) {
            const tab = line.indexOf("\t")
            if (tab < 0)
                continue

            const preview = line.slice(tab + 1)
            const m = preview.match(/^\[\[ binary data (\S+ \S+) (\w+) (\d+x\d+) \]\]$/i)

            out.push({
                id: line.slice(0, tab),
                raw: line,
                preview: preview.trim().replace(/\s+/g, " "),
                isImage: m !== null,
                info: m ? m[3] + " · " + m[1] : ""
            })

            if (out.length >= maxItems)
                break
        }

        items = out

        // Miniaturas das imagens
        const ids = out.filter(i => i.isImage).map(i => i.id)
        if (ids.length > 0 && !thumbProc.running) {
            thumbProc.command = [
                "bash", "-c",
                'd="$1"; shift; mkdir -p "$d"; find "$d" -type f -mtime +7 -delete 2>/dev/null; ' +
                'for id in "$@"; do [ -s "$d/$id" ] || cliphist decode "$id" > "$d/$id" 2>/dev/null; done',
                "_", thumbDir, ...ids
            ]
            thumbProc.running = true
        }
    }

    function parseCursor(text) {
        try {
            const p = JSON.parse(text)
            cursorX = p.x
            cursorY = p.y
        } catch (e) {
            const n = text.match(/-?\d+(\.\d+)?/g)
            if (n && n.length >= 2) {
                cursorX = Number(n[0])
                cursorY = Number(n[1])
            } else {
                cursorX = -1
                cursorY = -1
            }
        }
    }

    // Copia o item de volta para a área de transferência
    function copy(item) {
        if (!item || copyProc.running)
            return

        open = false

        copyProc.command = [
            "bash", "-c",
            autoPaste
                ? 'cliphist decode "$1" | wl-copy; sleep 0.2; wtype -M ctrl -k v -m ctrl'
                : 'cliphist decode "$1" | wl-copy',
            "_", item.id
        ]
        copyProc.running = true
    }

    function remove(item) {
        if (!item || removeProc.running)
            return

        removeProc.command = [
            "bash", "-c", 'printf "%s\\n" "$1" | cliphist delete', "_", item.raw
        ]
        removeProc.running = true
    }

    function wipe() {
        if (!wipeProc.running)
            wipeProc.running = true
    }

    // ---- Observadores: guardam tudo que for copiado ----
    Process {
        running: true
        command: ["wl-paste", "--watch", "cliphist", "store"]
    }

    Process {
        running: root.watchPrimary
        command: ["wl-paste", "--primary", "--watch", "cliphist", "store"]
    }

    // ---- Lista, posição do mouse e ações ----
    Process {
        id: listProc

        command: ["cliphist", "list"]

        stdout: StdioCollector {
            onStreamFinished: {
                root.parse(text)

                // Só abre depois de saber onde está o mouse
                if (!root.open && !cursorProc.running)
                    cursorProc.running = true
            }
        }
    }

    Process {
        id: cursorProc

        command: ["hyprctl", "cursorpos", "-j"]

        stdout: StdioCollector {
            onStreamFinished: {
                root.parseCursor(text)
                root.open = true
            }
        }
    }

    Process { id: copyProc }

    Process {
        id: removeProc
        onExited: root.refresh()
    }

    Process {
        id: wipeProc
        command: ["cliphist", "wipe"]
        onExited: root.refresh()
    }

    Process {
        id: thumbProc
        onExited: root.thumbsRev++
    }
}

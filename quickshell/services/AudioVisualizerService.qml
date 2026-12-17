pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

// Espectro de áudio para o player, via cava (PipeWire).
// Só roda enquanto "active" for true (popup aberto e música tocando).
// Se o cava não estiver instalado, cai numa animação simulada.
Singleton {
    id: root

    readonly property int count: 16

    // Ligado/desligado pelo PlayerPopup
    property bool active: false

    // Valores de 0 a 1, do grave (índice 0) ao agudo
    property var bars: []

    // Média das barras (0 a 1), usada para a luz "respirar" com a música
    property real level: 0

    property bool cavaOk: true
    property bool gotData: false
    property real phase: 0

    function feed(line) {
        const p = line.split(";").filter(s => s !== "").map(Number)
        if (p.length < root.count)
            return

        gotData = true

        const out = p.slice(0, count).map(v => Math.pow(Math.min(1, v / 1000), 0.8))
        bars = out
        level = out.reduce((a, b) => a + b, 0) / out.length
    }

    onActiveChanged: {
        if (!active) {
            bars = []
            level = 0
        }
    }

    Process {
        id: cava

        running: root.active && root.cavaOk

        command: [
            "bash", "-c",
            'printf "%s\\n" "$1" > "$2"; exec cava -p "$2"',
            "_",
            ["[general]", "bars = 16", "framerate = 30",
            "[input]", "method = pipewire", "source = auto",
            "[output]", "method = raw", "raw_target = /dev/stdout",
            "data_format = ascii", "ascii_max_range = 1000",
            "bar_delimiter = 59", "frame_delimiter = 10"].join("\n"),
            "/tmp/archrice-player-cava.conf"
        ]

        stdout: SplitParser {
            onRead: data => root.feed(data)
        }

        onRunningChanged: if (running) root.gotData = false

        // Saiu sem mandar nenhum dado enquanto devia rodar: cava ausente ou com erro
        onExited: (code, status) => {
            if (root.active && !root.gotData)
                root.cavaOk = false
        }
    }

    // Animação simulada (só quando o cava não funciona)
    Timer {
        interval: 60
        repeat: true
        running: root.active && !root.cavaOk

        onTriggered: {
            root.phase += 0.18

            const out = []
            for (let i = 0; i < root.count; i++) {
                out.push(0.25 + 0.55
                    * Math.abs(Math.sin(root.phase * (1 + i * 0.07) + i * 0.9))
                    * (1 - i / root.count * 0.5))
            }

            root.bars = out
            root.level = out.reduce((a, b) => a + b, 0) / out.length
        }
    }
}

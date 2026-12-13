import Quickshell
import Quickshell.Io
import QtQuick

Scope {
    id: root

    // Uso de CPU em % (0 a 100)
    property int usage: 0

    // O /proc/stat guarda tempos acumulados desde que o PC ligou.
    // Pra saber o uso "agora" comparamos a leitura atual com a anterior.
    property real previousTotal: 0
    property real previousIdle: 0

    // O FileView lê o arquivo de forma assíncrona: o reload() só pede a
    // leitura, e o conteúdo novo chega no onLoaded. Chamar text() logo
    // depois do reload() devolveria o conteúdo da leitura anterior.
    FileView {
        id: statFile

        path: "/proc/stat"

        onLoaded: root.parse(text())
    }

    Timer {
        interval: 2000
        running: true
        repeat: true
        triggeredOnStart: true

        onTriggered: statFile.reload()
    }

    function parse(content) {
        // Primeira linha: "cpu  user nice system idle iowait irq softirq steal ..."
        const firstLine = content.split("\n")[0]

        const values = firstLine
            .trim()
            .split(/\s+/)
            .slice(1)
            .map(Number)

        if (values.length < 8)
            return

        // idle + iowait = CPU parada
        const idle = values[3] + values[4]

        // soma de tudo o que a CPU fez (user até steal)
        const total = values
            .slice(0, 8)
            .reduce((sum, value) => sum + value, 0)

        const totalDiff = total - root.previousTotal
        const idleDiff = idle - root.previousIdle

        // Na primeira leitura ainda não temos com o que comparar
        if (root.previousTotal > 0 && totalDiff > 0)
            root.usage = Math.round((totalDiff - idleDiff) / totalDiff * 100)

        root.previousTotal = total
        root.previousIdle = idle
    }
}

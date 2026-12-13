import Quickshell
import Quickshell.Io
import QtQuick

Scope {
    id: root

    // Valores em kB, do jeito que o /proc/meminfo entrega
    property real totalKb: 0
    property real usedKb: 0

    property real swapTotalKb: 0
    property real swapFreeKb: 0
    readonly property real swapTotalGb: swapTotalKb / 1024 / 1024
    readonly property real swapUsedGb: (swapTotalKb - swapFreeKb) / 1024 / 1024

    // Uso de memória em % (0 a 100)
    readonly property int usage:
        totalKb > 0 ? Math.round(usedKb / totalKb * 100) : 0

    // Em GB, caso queira mostrar "4.2G" na barra
    readonly property real usedGb: usedKb / 1024 / 1024
    readonly property real totalGb: totalKb / 1024 / 1024

    // O FileView lê o arquivo de forma assíncrona: o reload() só pede a
    // leitura, e o conteúdo novo chega no onLoaded.
    FileView {
        id: meminfoFile

        path: "/proc/meminfo"

        onLoaded: root.parse(text())
    }

    Timer {
        interval: 2000
        running: true
        repeat: true
        triggeredOnStart: true

        onTriggered: meminfoFile.reload()
    }

    function parse(content) {
        const total = content.match(/MemTotal:\s+(\d+)/)
        const available = content.match(/MemAvailable:\s+(\d+)/)

        if (!total || !available)
            return

        // Em uso = total - disponível (o "disponível" já conta cache como livre,
        // igual o htop e o free fazem)
        const swapTotal = content.match(/SwapTotal:\s+(\d+)/)
        const swapFree = content.match(/SwapFree:\s+(\d+)/)
        root.swapTotalKb = swapTotal ? Number(swapTotal[1]) : 0
        root.swapFreeKb = swapFree ? Number(swapFree[1]) : 0

        root.totalKb = Number(total[1])
        root.usedKb = root.totalKb - Number(available[1])
    }
}

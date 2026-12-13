import Quickshell
import Quickshell.Services.Pipewire
import QtQuick

QtObject {
    id: root

    // Saída de áudio padrão (alto-falante, fone...)
    readonly property var sink: Pipewire.defaultAudioSink

    // Saídas de áudio disponíveis
    readonly property var outputs:
        Pipewire.nodes.values.filter(
            node => node.isSink && !node.isStream && node.audio !== null
        )

    function setOutput(node) {
        Pipewire.preferredDefaultAudioSink = node
    }

    // Sem isso o PipeWire não entrega volume e mute do sink,
    // ele só passa a "acompanhar" os objetos que estão nessa lista
    property var tracker: PwObjectTracker {
        objects: [root.sink]
    }

    // O sink existe e já tem os dados de áudio carregados
    readonly property bool ready:
        sink !== null && sink.audio !== null

    readonly property bool muted:
        ready ? sink.audio.muted : false

    // Volume em % (0 a 100)
    readonly property int volume:
        ready ? Math.round(sink.audio.volume * 100) : 0

    // Ícone da barra
    readonly property string icon: {
        // Mudo, sem som ou sem dispositivo
        if (!ready || muted || volume === 0)
            return String.fromCodePoint(0xF0581)

        if (volume >= 66)
            return String.fromCodePoint(0xF057E)

        if (volume >= 33)
            return String.fromCodePoint(0xF0580)

        return String.fromCodePoint(0xF057F)
    }

    // Define o volume (valor de 0.0 a 1.0)
    function setVolume(value) {
        if (!ready)
            return

        sink.audio.volume = Math.max(0, Math.min(1, value))
    }

    // Soma ou subtrai do volume atual (ex.: 0.05 = 5%)
    function changeVolume(delta) {
        if (!ready)
            return

        setVolume(sink.audio.volume + delta)
    }

    function toggleMute() {
        if (!ready)
            return

        sink.audio.muted = !sink.audio.muted
    }
}

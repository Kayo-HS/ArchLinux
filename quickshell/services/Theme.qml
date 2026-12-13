pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

// Cores da barra, lidas da paleta que o pywal gera a cada troca de wallpaper
Singleton {
    id: root

    // Valores padrão (Tokyo Night), usados se o wal ainda não rodou
    property color background: "#1a1b26"
    property color foreground: "#c0caf5"
    property color color4: "#7aa2f7"

    Behavior on background { ColorAnimation { duration: 400 } }
    Behavior on foreground { ColorAnimation { duration: 400 } }
    Behavior on color4 { ColorAnimation { duration: 400 } }

    // Tons derivados do fundo e do texto
    readonly property color surface: mix(0.08)    // cartões e pílulas
    readonly property color border: mix(0.22)     // bordas e trilhos
    readonly property color muted: mix(0.50)      // desligado / secundário
    readonly property color text: mix(0.85)       // texto normal
    readonly property color card: Qt.darker(background, 1.15)

    // color4 clareado quando for escuro demais pra ler sobre o fundo
    readonly property color accent: Qt.hsla(
        Math.max(0, color4.hslHue),
        color4.hslSaturation,
        Math.max(0.62, color4.hslLightness),
        1)

    // Alerta e "ok" ficam fixos pra não perderem o significado
    readonly property color danger: "#f7768e"
    readonly property color success: "#9ece6a"

    function mix(amount) {
        return Qt.tint(background,
            Qt.rgba(foreground.r, foreground.g, foreground.b, amount))
    }

    FileView {
        path: Quickshell.env("HOME") + "/.cache/wal/colors.json"
        watchChanges: true

        onFileChanged: reload()
        onLoaded: {
            try {
                const wal = JSON.parse(text())
                root.background = wal.special.background
                root.foreground = wal.special.foreground
                root.color4 = wal.colors.color4
            } catch (e) {
                // arquivo pela metade: o próximo aviso de mudança lê de novo
            }
        }
    }
}

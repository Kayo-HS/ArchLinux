
import Quickshell
import Quickshell.Widgets
import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import "../services"

PopupWindow {
    id: root

    required property var service
    required property var bar
    required property Item anchorItem

    property bool open: false

    readonly property var player: service.player

    // 0 = fechado, 1 = aberto (anima a entrada e a saída)
    property real reveal: (open && service.available) ? 1 : 0

    Behavior on reveal {
        NumberAnimation { duration: 260; easing.type: Easing.OutCubic }
    }

    grabFocus: true
    anchor.window: bar
    anchor.rect.y: bar.implicitHeight + 8

    implicitWidth: 370
    implicitHeight: body.implicitHeight + 32

    color: "transparent"

    // Continua visível durante o fade de saída
    visible: (open && service.available) || reveal > 0.001

    onVisibleChanged: if (!visible) open = false
    onOpenChanged: if (open)
        anchor.rect.x = anchorItem.mapToItem(null, 0, 0).x

    function time(seconds) {
        const s = Math.max(0, Math.floor(seconds))
        return Math.floor(s / 60) + ":" +
            String(s % 60).padStart(2, "0")
    }

    // Entrada escalonada: cada bloco aparece um pouco depois do anterior
    function stagger(i) {
        return Math.max(0, Math.min(1, (reveal - i * 0.08) / 0.6))
    }

    Timer {
        interval: 1000
        running: root.visible && root.service.playing
        repeat: true
        onTriggered: root.player.positionChanged()
    }

    // O visualizador só trabalha com o popup aberto e a música tocando
    Binding {
        target: AudioVisualizerService
        property: "active"
        value: root.visible && root.service.playing
    }

    // Texto reutilizável
    component Label: Text {
        color: Theme.muted
        textFormat: Text.PlainText
        elide: Text.ElideRight
        font.family: "JetBrainsMono Nerd Font"
    }

    // Botões do player
    component Control: Rectangle {
        id: control

        property int code: 0
        property bool primary: false
        property bool busy: false

        signal pressed()

        // Desativado (ex.: anterior/próxima com o app fechado)
        opacity: enabled ? 1 : 0.3

        Behavior on opacity {
            NumberAnimation { duration: 200 }
        }

        implicitWidth: primary ? 46 : 38
        implicitHeight: implicitWidth

        radius: width / 2

        color: primary
            ? Theme.accent
            : mouseArea.containsMouse
                ? Theme.border
                : "transparent"

        border.width: primary ? 0 : 1
        border.color: mouseArea.containsMouse
            ? Theme.accent
            : "transparent"

        // Cresce no hover, encolhe ao clicar
        scale: mouseArea.pressed ? 0.88
             : mouseArea.containsMouse ? 1.08
             : 1

        Behavior on scale {
            NumberAnimation { duration: 120; easing.type: Easing.OutQuad }
        }

        Behavior on color {
            ColorAnimation { duration: 150 }
        }

        Behavior on border.color {
            ColorAnimation { duration: 150 }
        }

        // O ícone dá um "pulinho" quando muda (play <-> pause)
        onCodeChanged: pop.restart()

        NumberAnimation {
            id: pop

            target: icon
            property: "scale"
            from: 0.55
            to: 1
            duration: 260
            easing.type: Easing.OutBack
        }

        // Gira enquanto o app está abrindo
        NumberAnimation {
            id: spin

            target: icon
            property: "rotation"
            from: 0
            to: 360
            duration: 900
            loops: Animation.Infinite
            running: control.busy
        }

        onBusyChanged: if (!busy) icon.rotation = 0

        Text {
            id: icon

            anchors.centerIn: parent

            text: String.fromCodePoint(control.code)

            color: control.primary
                ? Theme.background
                : Theme.foreground

            font.pixelSize: control.primary ? 23 : 19
            font.family: "JetBrainsMono Nerd Font"
        }

        MouseArea {
            id: mouseArea

            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor

            onClicked: control.pressed()
        }
    }

    // Tudo dentro deste Item aparece com fade + leve zoom e descida
    Item {
        id: shell

        anchors.fill: parent

        opacity: root.reveal
        scale: 0.95 + 0.05 * root.reveal
        transformOrigin: Item.Top

        transform: Translate {
            y: (1 - root.reveal) * -10
        }

        // Janela principal
        ClippingRectangle {
            id: panel

            anchors.fill: parent

            radius: 16
            color: Theme.background

            border.width: 1
            border.color: Theme.border

            // ---- Iluminação com a cor da capa ----
            Item {
                id: glow

                anchors.fill: parent

                // Acende quando há capa e "respira" com a música
                opacity: (glowSrc.status === Image.Ready ? 1 : 0)
                    * (0.30 + 0.20 * AudioVisualizerService.level)

                Behavior on opacity {
                    NumberAnimation { duration: 450; easing.type: Easing.OutCubic }
                }

                // Imagem pequena: o blur fica barato
                Image {
                    id: glowSrc

                    anchors.fill: parent
                    visible: false

                    source: albumArt.source
                    sourceSize: Qt.size(96, 96)
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                }

                MultiEffect {
                    anchors.fill: parent

                    source: glowSrc
                    blurEnabled: true
                    blurMax: 64
                    blur: 1.0
                    saturation: 0.25
                }

                // Mistura com a cor de destaque do tema
                Rectangle {
                    anchors.fill: parent
                    color: Theme.accent
                    opacity: 0.10
                }

                // Some em direção ao fundo, para o texto continuar legível
                Rectangle {
                    anchors.fill: parent

                    gradient: Gradient {
                        GradientStop { position: 0.0; color: Qt.alpha(Theme.background, 0.0) }
                        GradientStop { position: 0.55; color: Qt.alpha(Theme.background, 0.55) }
                        GradientStop { position: 1.0; color: Theme.background }
                    }
                }
            }

            ColumnLayout {
                id: body

                anchors.fill: parent
                anchors.margins: 16

                spacing: 16

                // Cabeçalho
                RowLayout {
                    Layout.fillWidth: true

                    opacity: root.stagger(0)
                    transform: Translate { y: (1 - root.stagger(0)) * 8 }

                    spacing: 7

                    Rectangle {
                        id: dot

                        width: 7
                        height: 7
                        radius: 4
                        color: root.service.playing
                            ? Theme.accent
                            : Theme.muted

                        // Pisca devagar enquanto toca
                        SequentialAnimation {
                            running: root.visible && root.service.playing
                            loops: Animation.Infinite
                            alwaysRunToEnd: true

                            NumberAnimation { target: dot; property: "opacity"; to: 0.3; duration: 800; easing.type: Easing.InOutSine }
                            NumberAnimation { target: dot; property: "opacity"; to: 1.0; duration: 800; easing.type: Easing.InOutSine }
                        }
                    }

                    Label {
                        text: root.service.live ? "NOW PLAYING" : "LAST PLAYED"

                        color: Theme.accent
                        font.pixelSize: 10
                        font.bold: true
                        font.letterSpacing: 2
                    }

                    Item {
                        Layout.fillWidth: true
                    }

                    Label {
                        text: root.service.live
                            ? (root.service.playing ? "PLAYING" : "PAUSED")
                            : root.service.connected ? "IDLE"
                            : root.service.launching ? "OPENING…"
                            : root.service.appOpen ? "NO PLAYER"
                            : "OFFLINE"

                        font.pixelSize: 9
                        font.letterSpacing: 1
                    }
                }

                // Informações da música
                RowLayout {
                    Layout.fillWidth: true

                    opacity: root.stagger(1)
                    transform: Translate { y: (1 - root.stagger(1)) * 8 }

                    spacing: 14

                    ClippingRectangle {
                        Layout.preferredWidth: 88
                        Layout.preferredHeight: 88

                        radius: 12
                        color: Theme.surface

                        // A capa "respira": encolhe um pouco quando pausa
                        scale: root.service.playing ? 1 : 0.94

                        Behavior on scale {
                            NumberAnimation { duration: 320; easing.type: Easing.OutBack }
                        }

                        Image {
                            id: albumArt

                            anchors.fill: parent

                            source: root.service.artUrl

                            fillMode: Image.PreserveAspectCrop
                            asynchronous: true
                            cache: true

                            // Fade-in quando a capa nova termina de carregar
                            onStatusChanged: if (status === Image.Ready) artFade.restart()

                            NumberAnimation {
                                id: artFade

                                target: albumArt
                                property: "opacity"
                                from: 0
                                to: 1
                                duration: 350
                                easing.type: Easing.OutCubic
                            }
                        }

                        // Placeholder caso não exista capa
                        Label {
                            anchors.centerIn: parent

                            visible: albumArt.status !== Image.Ready

                            text: "\uf001"
                            font.pixelSize: 28
                            color: Theme.accent
                        }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 7

                        Label {
                            id: titleLabel

                            Layout.fillWidth: true

                            text: root.service.title || "Unknown Track"

                            color: Theme.foreground
                            font.pixelSize: 15
                            font.bold: true

                            wrapMode: Text.Wrap
                            maximumLineCount: 2

                            // Fade rápido quando a música muda
                            onTextChanged: textFade.restart()
                        }

                        Label {
                            id: artistLabel

                            Layout.fillWidth: true

                            text: root.service.artist || "Unknown Artist"

                            color: Theme.accent
                            font.pixelSize: 12

                            onTextChanged: textFade.restart()
                        }

                        Label {
                            Layout.fillWidth: true

                            text: root.service.appName

                            color: Theme.muted
                            font.pixelSize: 9
                            font.letterSpacing: 1.5
                        }

                        ParallelAnimation {
                            id: textFade

                            NumberAnimation { target: titleLabel; property: "opacity"; from: 0; to: 1; duration: 280 }
                            NumberAnimation { target: artistLabel; property: "opacity"; from: 0; to: 1; duration: 280 }
                        }
                    }
                }

                // Visualizador de áudio (barras espelhadas, grave no centro)
                Item {
                    id: viz

                    Layout.fillWidth: true
                    Layout.preferredHeight: 34

                    opacity: root.stagger(2)
                    transform: Translate { y: (1 - root.stagger(2)) * 8 }

                    readonly property int n: 32
                    readonly property real gap: 3
                    readonly property real barW: (width - gap * (n - 1)) / n

                    Repeater {
                        model: viz.n

                        Rectangle {
                            id: bar

                            required property int index

                            // Centro = grave, bordas = agudo
                            readonly property int di: Math.min(
                                AudioVisualizerService.count - 1,
                                Math.floor(Math.abs(index - (viz.n - 1) / 2))
                            )

                            readonly property real v: root.service.playing
                                ? (AudioVisualizerService.bars[di] ?? 0)
                                : 0

                            x: index * (viz.barW + viz.gap)
                            width: viz.barW
                            height: 3 + v * (viz.height - 3)
                            anchors.verticalCenter: parent.verticalCenter

                            radius: width / 2
                            color: Theme.accent
                            opacity: 0.35 + 0.65 * v

                            Behavior on height {
                                NumberAnimation { duration: 80; easing.type: Easing.OutQuad }
                            }
                        }
                    }
                }

                // Barra de progresso
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 7

                    visible: (root.player?.length ?? 0) > 0

                    opacity: root.stagger(3)
                    transform: Translate { y: (1 - root.stagger(3)) * 8 }

                    Rectangle {
                        id: track

                        Layout.fillWidth: true

                        implicitHeight: 5
                        radius: 3

                        color: Theme.border

                        Rectangle {
                            id: fill

                            width: parent.width * Math.min(
                                1,
                                (root.player?.position ?? 0) /
                                Math.max(1, root.player?.length ?? 1)
                            )

                            height: parent.height
                            radius: 3

                            color: Theme.accent

                            Behavior on width {
                                NumberAnimation { duration: 250 }
                            }
                        }

                        // Bolinha que aparece ao passar o mouse
                        Rectangle {
                            width: 11
                            height: 11
                            radius: 6

                            x: fill.width - width / 2
                            anchors.verticalCenter: parent.verticalCenter

                            color: Theme.foreground
                            scale: seek.containsMouse ? 1 : 0

                            Behavior on scale {
                                NumberAnimation { duration: 140; easing.type: Easing.OutBack }
                            }
                        }

                        MouseArea {
                            id: seek

                            anchors.fill: parent

                            anchors.topMargin: -9
                            anchors.bottomMargin: -9

                            hoverEnabled: true
                            enabled: root.player?.canSeek ?? false

                            cursorShape: Qt.PointingHandCursor

                            onClicked: mouse =>
                                root.player.position =
                                    mouse.x / width * root.player.length
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true

                        Label {
                            text: root.time(root.player?.position ?? 0)
                            font.pixelSize: 10
                            color: Theme.foreground
                        }

                        Item {
                            Layout.fillWidth: true
                        }

                        Label {
                            text: root.time(root.player?.length ?? 0)
                            font.pixelSize: 10
                        }
                    }
                }

                // Separador
                Rectangle {
                    Layout.fillWidth: true

                    height: 1
                    color: Theme.border
                    opacity: 0.7 * root.stagger(4)
                }

                // Controles
                RowLayout {
                    Layout.fillWidth: true
                    Layout.alignment: Qt.AlignHCenter

                    opacity: root.stagger(4)
                    transform: Translate { y: (1 - root.stagger(4)) * 8 }

                    spacing: 24

                    Item {
                        Layout.fillWidth: true
                    }

                    Control {
                        code: 0xF04AE
                        enabled: root.service.canControl

                        onPressed: root.service.previous()
                    }

                    Control {
                        code: root.service.launching
                            ? 0xF0450
                            : root.service.playing
                                ? 0xF03E4
                                : 0xF040A

                        busy: root.service.launching
                        primary: true

                        onPressed: root.service.toggle()
                    }

                    Control {
                        code: 0xF04AD
                        enabled: root.service.canControl

                        onPressed: root.service.next()
                    }

                    Item {
                        Layout.fillWidth: true
                    }
                }

                // Rodapé
                RowLayout {
                    Layout.fillWidth: true

                    opacity: root.stagger(5)

                    Label {
                        text: "ARCHRICE"
                        font.pixelSize: 9
                        font.letterSpacing: 2
                    }

                    Item {
                        Layout.fillWidth: true
                    }

                    Label {
                        text: "♪"
                        color: Theme.accent
                        font.pixelSize: 13
                    }
                }
            }
        }
    }
}

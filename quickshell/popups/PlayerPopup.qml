import Quickshell
import Quickshell.Widgets
import QtQuick
import QtQuick.Layouts
import "../services"

PopupWindow {
    id: root

    required property var service
    required property var bar
    required property Item anchorItem    // a pílula, para abrir embaixo dela
    property bool open: false

    readonly property var player: service.player

    grabFocus: true
    anchor.window: bar
    anchor.rect.y: bar.implicitHeight + 6
    implicitWidth: 340
    implicitHeight: body.implicitHeight + 28    // cresce conforme o conteúdo
    color: "transparent"
    visible: open && service.available

    onVisibleChanged: if (!visible) open = false
    onOpenChanged: if (open) anchor.rect.x = anchorItem.mapToItem(null, 0, 0).x

    function time(seconds) {
        const s = Math.max(0, Math.floor(seconds))
        return Math.floor(s / 60) + ":" + String(s % 60).padStart(2, "0")
    }

    // O MPRIS não avisa a posição sozinho: atualiza a cada segundo
    Timer {
        interval: 1000
        running: root.visible && root.service.playing
        repeat: true
        onTriggered: root.player.positionChanged()
    }

    component Label: Text {
        color: Theme.muted
        textFormat: Text.PlainText
        elide: Text.ElideRight
        font.pixelSize: 11
        font.family: "JetBrainsMono Nerd Font"
    }

    component Control: Rectangle {
        id: control

        property int code: 0
        property bool primary: false
        signal pressed()

        implicitWidth: primary ? 40 : 32
        implicitHeight: implicitWidth
        radius: width / 2
        color: primary ? Theme.accent : hover.containsMouse ? Theme.border : "transparent"

        Text {
            anchors.centerIn: parent
            text: String.fromCodePoint(control.code)
            color: control.primary ? Theme.background : Theme.foreground
            font.pixelSize: control.primary ? 22 : 18
            font.family: "JetBrainsMono Nerd Font"
        }

        MouseArea {
            id: hover
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: control.pressed()
        }
    }

    Rectangle {
        anchors.fill: parent
        radius: 10
        color: Theme.background
        border.width: 1
        border.color: Theme.border

        ColumnLayout {
            id: body

            anchors.fill: parent
            anchors.margins: 14
            spacing: 10

            RowLayout {
                spacing: 12

                // Capa do álbum
                ClippingRectangle {
                    implicitWidth: 72
                    implicitHeight: 72
                    radius: 10
                    color: Theme.surface

                    Image {
                        anchors.fill: parent
                        source: root.player?.trackArtUrl ?? ""
                        fillMode: Image.PreserveAspectCrop
                        asynchronous: true
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 4

                    Label {
                        Layout.fillWidth: true
                        text: root.service.title
                        color: Theme.foreground
                        font.pixelSize: 14
                        font.bold: true
                        wrapMode: Text.Wrap
                        maximumLineCount: 2
                    }

                    Label {
                        Layout.fillWidth: true
                        text: root.service.artist
                        color: Theme.accent
                        font.pixelSize: 12
                    }
                }
            }

            // Progresso (clique para avançar ou voltar no tempo)
            RowLayout {
                spacing: 8
                visible: (root.player?.length ?? 0) > 0

                Label { text: root.time(root.player?.position ?? 0) }

                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: 6
                    radius: 3
                    color: Theme.border

                    Rectangle {
                        width: parent.width * Math.min(1,
                            (root.player?.position ?? 0) / Math.max(1, root.player?.length ?? 1))
                        height: parent.height
                        radius: 3
                        color: Theme.accent
                    }

                    MouseArea {
                        anchors.fill: parent
                        anchors.topMargin: -6
                        anchors.bottomMargin: -6
                        enabled: root.player?.canSeek ?? false
                        cursorShape: Qt.PointingHandCursor
                        onClicked: mouse => root.player.position = mouse.x / width * root.player.length
                    }
                }

                Label { text: root.time(root.player?.length ?? 0) }
            }

            RowLayout {
                Layout.alignment: Qt.AlignHCenter
                spacing: 18

                Control { code: 0xF04AE; onPressed: root.service.previous() }
                Control {
                    code: root.service.playing ? 0xF03E4 : 0xF040A
                    primary: true
                    onPressed: root.service.toggle()
                }
                Control { code: 0xF04AD; onPressed: root.service.next() }
            }
        }
    }
}

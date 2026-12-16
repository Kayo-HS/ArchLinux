import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland
import QtQuick
import "../services"

// Seletor de wallpapers em carrossel.
//   qs ipc call wallpaper toggle
// Setas/scroll navegam, Enter (ou clique no item do centro) aplica, Esc fecha.
Scope {
    id: scope

    IpcHandler {
        target: "wallpaper"

        function toggle(): void { WallpaperService.toggle() }
        function show(): void { WallpaperService.open = true }
        function hide(): void { WallpaperService.open = false }
    }

    PanelWindow {
        id: win

        // Abre no monitor focado
        screen: Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor?.name)
                ?? Quickshell.screens[0]

        anchors { top: true; bottom: true; left: true; right: true }
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore

        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "archrice-wallpaper"
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

        // Fica visível durante o fade de saída
        visible: WallpaperService.open || content.opacity > 0

        // Posiciona no wallpaper atual sempre que abre
        function sync() {
            const i = WallpaperService.indexOfCurrent()
            list.currentIndex = i
            list.positionViewAtIndex(i, ListView.Center)
        }

        Connections {
            target: WallpaperService

            function onOpenChanged() {
                if (!WallpaperService.open)
                    return

                WallpaperService.refreshThumbs()
                Qt.callLater(win.sync)
                content.forceActiveFocus()
            }

            function onCountChanged() {
                if (WallpaperService.open)
                    Qt.callLater(win.sync)
            }
        }

        Item {
            id: content

            anchors.fill: parent
            focus: true
            opacity: WallpaperService.open ? 1 : 0

            Behavior on opacity {
                NumberAnimation { duration: 180; easing.type: Easing.OutCubic }
            }

            Keys.onEscapePressed: WallpaperService.open = false
            Keys.onLeftPressed: list.decrementCurrentIndex()
            Keys.onRightPressed: list.incrementCurrentIndex()
            Keys.onReturnPressed: WallpaperService.apply(list.currentItem?.filePath)
            Keys.onEnterPressed: WallpaperService.apply(list.currentItem?.filePath)

            // Fundo escurecido; clicar fora fecha
            Rectangle {
                anchors.fill: parent
                color: Qt.rgba(0, 0, 0, 0.5)
            }

            MouseArea {
                anchors.fill: parent
                onClicked: WallpaperService.open = false

                onWheel: wheel => {
                    if (wheel.angleDelta.y > 0 || wheel.angleDelta.x > 0)
                        list.decrementCurrentIndex()
                    else
                        list.incrementCurrentIndex()
                }
            }

            ListView {
                id: list

                readonly property real cellW: 483

                anchors.left: parent.left
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                height: 340

                orientation: ListView.Horizontal
                model: WallpaperService.model
                cacheBuffer: 4000
                interactive: false

                // O item atual fica sempre no centro
                leftMargin: width / 2 - cellW / 2
                rightMargin: width / 2 - cellW / 2
                highlightRangeMode: ListView.StrictlyEnforceRange
                preferredHighlightBegin: width / 2 - cellW / 2
                preferredHighlightEnd: width / 2 + cellW / 2
                highlightMoveDuration: 260

                delegate: Item {
                    id: cell

                    required property int index
                    required property string fileName
                    required property string filePath

                    readonly property bool isCurrent: ListView.isCurrentItem
                    readonly property bool video: WallpaperService.isVideo(fileName)

                    // Distância até o centro da tela (0 = centro, 1 = longe)
                    readonly property real dist: Math.abs(x + width / 2 - list.contentX - list.width / 2)
                    readonly property real t: Math.min(1, dist / (list.width * 0.45))

                    width: list.cellW
                    height: list.height

                    Item {
                        id: card

                        anchors.centerIn: parent
                        width: 480
                        height: 240

                        // Centro grande, laterais menores e mais apagadas
                        scale: 1 - 0.5 * Math.pow(cell.t, 0.75)
                        opacity: 1 - 0.6 * Math.pow(cell.t, 0.8)
                        z: 1000 - Math.round(cell.dist)

                        Rectangle {
                            anchors.fill: parent
                            color: Theme.card
                            border.width: cell.isCurrent ? 2 : 1
                            border.color: cell.isCurrent ? Theme.accent : Qt.rgba(1, 1, 1, 0.15)
                        }

                        Image {
                            id: img

                            anchors.fill: parent
                            anchors.margins: 2
                            asynchronous: true
                            fillMode: Image.PreserveAspectCrop
                            sourceSize.height: 540

                            source: cell.video
                                ? (WallpaperService.thumbsReady
                                    ? "file://" + WallpaperService.thumbFor(cell.fileName)
                                    : "")
                                : "file://" + cell.filePath

                            // Miniatura de vídeo que ainda não existia: tenta de novo
                            Connections {
                                target: WallpaperService

                                function onThumbsRevChanged() {
                                    if (cell.video && img.status === Image.Error) {
                                        const s = img.source
                                        img.source = ""
                                        img.source = s
                                    }
                                }
                            }
                        }

                        // Selo de vídeo
                        Rectangle {
                            visible: cell.video
                            anchors.left: parent.left
                            anchors.bottom: parent.bottom
                            anchors.margins: 6
                            width: 22
                            height: 18
                            radius: 9
                            color: Qt.rgba(0, 0, 0, 0.65)

                            Text {
                                anchors.centerIn: parent
                                text: "▶"
                                font.pixelSize: 9
                                color: "white"
                            }
                        }

                        // Marca o wallpaper em uso
                        Rectangle {
                            visible: cell.filePath === WallpaperService.currentPath
                            anchors.right: parent.right
                            anchors.top: parent.top
                            anchors.margins: 6
                            width: 10
                            height: 10
                            radius: 5
                            color: Theme.accent
                        }

                        MouseArea {
                            anchors.fill: parent

                            onClicked: {
                                if (cell.isCurrent)
                                    WallpaperService.apply(cell.filePath)
                                else
                                    list.currentIndex = cell.index
                            }
                        }
                    }
                }
            }

            // Nome do wallpaper selecionado + dicas
            Column {
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.top: list.bottom
                anchors.topMargin: 14
                spacing: 6

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: {
                        const _ = WallpaperService.count
                        const n = WallpaperService.nameAt(list.currentIndex)
                        return n ? n.replace(/\.[^.]+$/, "") : "Nenhum wallpaper em " + WallpaperService.wallDir
                    }
                    color: Theme.text
                    font.pixelSize: 16
                    font.bold: true
                }

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: "←  →  navegar     Enter  aplicar     Esc  fechar"
                    color: Theme.muted
                    font.pixelSize: 12
                }
            }
        }
    }
}

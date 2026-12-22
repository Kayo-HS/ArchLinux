import Quickshell
import Quickshell.Widgets
import QtQuick
import "../services"

// Painel do histórico: lista compacta, clique copia, Del apaga.
Rectangle {
    id: root

    readonly property int rowH: 50
    readonly property int maxRows: 7
    readonly property int rows: Math.min(ClipboardService.items.length, maxRows)

    // Altura máxima possível (o módulo usa para decidir abrir pra cima ou pra baixo)
    readonly property real maxH: 52 + maxRows * rowH + 12

    width: 340
    height: 52 + Math.max(rows, 1) * rowH + 12

    radius: 16
    color: Qt.alpha(Theme.background, 0.95)
    border.width: 1
    border.color: Qt.alpha(Theme.text, 0.15)

    focus: true

    function reset() {
        list.currentIndex = 0
        list.positionViewAtBeginning()
        forceActiveFocus()
    }

    Keys.onEscapePressed: ClipboardService.open = false
    Keys.onDownPressed: list.incrementCurrentIndex()
    Keys.onUpPressed: list.decrementCurrentIndex()
    Keys.onReturnPressed: ClipboardService.copy(ClipboardService.items[list.currentIndex])
    Keys.onEnterPressed: ClipboardService.copy(ClipboardService.items[list.currentIndex])
    Keys.onDeletePressed: ClipboardService.remove(ClipboardService.items[list.currentIndex])

    // Clique no painel não fecha o histórico
    MouseArea { anchors.fill: parent }

    // ---- Cabeçalho ----
    Item {
        id: header

        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        height: 48

        Text {
            anchors.left: parent.left
            anchors.leftMargin: 18
            anchors.verticalCenter: parent.verticalCenter
            text: "Histórico"
            color: Theme.text
            font.pixelSize: 14
            font.bold: true
        }

        Text {
            anchors.right: clear.left
            anchors.rightMargin: 12
            anchors.verticalCenter: parent.verticalCenter
            text: ClipboardService.items.length
            color: Theme.muted
            font.pixelSize: 11
        }

        Rectangle {
            id: clear

            anchors.right: parent.right
            anchors.rightMargin: 12
            anchors.verticalCenter: parent.verticalCenter
            width: clearText.implicitWidth + 22
            height: 26
            radius: 13
            visible: ClipboardService.items.length > 0

            color: clearArea.containsMouse ? Qt.alpha(Theme.accent, 0.3) : Qt.alpha(Theme.text, 0.08)

            Behavior on color { ColorAnimation { duration: 120 } }

            Text {
                id: clearText

                anchors.centerIn: parent
                text: "Limpar"
                color: Theme.text
                font.pixelSize: 11
            }

            MouseArea {
                id: clearArea

                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: ClipboardService.wipe()
            }
        }
    }

    // ---- Lista ----
    ListView {
        id: list

        anchors.top: header.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.leftMargin: 8
        anchors.rightMargin: 8
        anchors.bottomMargin: 8

        clip: true
        boundsBehavior: Flickable.StopAtBounds
        model: ClipboardService.items
        highlightMoveDuration: 0

        delegate: Rectangle {
            id: row

            required property int index
            required property var modelData

            readonly property bool isCurrent: ListView.isCurrentItem

            width: list.width
            height: root.rowH - 4
            radius: 10
            color: isCurrent ? Qt.alpha(Theme.accent, 0.22) : "transparent"
            border.width: isCurrent ? 1 : 0
            border.color: Qt.alpha(Theme.accent, 0.7)

            // Miniatura (só imagens)
            ClippingRectangle {
                id: thumb

                visible: row.modelData.isImage
                anchors.left: parent.left
                anchors.leftMargin: 8
                anchors.verticalCenter: parent.verticalCenter
                width: 34
                height: 34
                radius: 6
                color: Qt.alpha(Theme.text, 0.08)

                Image {
                    id: img

                    anchors.fill: parent
                    asynchronous: true
                    fillMode: Image.PreserveAspectCrop
                    sourceSize.height: 96
                    source: row.modelData.isImage
                        ? "file://" + ClipboardService.thumbDir + "/" + row.modelData.id
                        : ""

                    // Miniatura que ainda estava sendo gerada: tenta de novo
                    Connections {
                        target: ClipboardService

                        function onThumbsRevChanged() {
                            if (row.modelData.isImage && img.status === Image.Error) {
                                const s = img.source
                                img.source = ""
                                img.source = s
                            }
                        }
                    }
                }
            }

            Text {
                anchors.left: thumb.visible ? thumb.right : parent.left
                anchors.leftMargin: thumb.visible ? 10 : 14
                anchors.right: del.left
                anchors.rightMargin: 6
                anchors.verticalCenter: parent.verticalCenter

                text: row.modelData.isImage
                    ? "Imagem  ·  " + row.modelData.info
                    : row.modelData.preview
                textFormat: Text.PlainText
                color: Theme.text
                font.pixelSize: 12
                wrapMode: Text.Wrap
                maximumLineCount: 2
                elide: Text.ElideRight
            }

            // Clique copia o item
            MouseArea {
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor

                onPositionChanged: list.currentIndex = row.index
                onClicked: ClipboardService.copy(row.modelData)
            }

            // Apagar este item (aparece ao passar o mouse)
            Rectangle {
                id: del

                anchors.right: parent.right
                anchors.rightMargin: 8
                anchors.verticalCenter: parent.verticalCenter
                width: 22
                height: 22
                radius: 11
                opacity: row.isCurrent ? 1 : 0
                color: delArea.containsMouse ? Qt.alpha(Theme.accent, 0.4) : "transparent"

                Behavior on opacity { NumberAnimation { duration: 120 } }

                Text {
                    anchors.centerIn: parent
                    text: "✕"
                    color: Theme.muted
                    font.pixelSize: 10
                }

                MouseArea {
                    id: delArea

                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: ClipboardService.remove(row.modelData)
                }
            }
        }

        Text {
            anchors.centerIn: parent
            visible: ClipboardService.items.length === 0
            horizontalAlignment: Text.AlignHCenter
            text: "Histórico vazio\nCopie algo com Ctrl+C"
            color: Theme.muted
            font.pixelSize: 12
        }
    }
}

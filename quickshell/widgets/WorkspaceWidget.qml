import QtQuick
import "../services"
import Quickshell.Hyprland

Row {
    id: root

    spacing: 10

    // Clique esquerdo/direito num número: quem usa o widget decide o que abrir
    signal previewRequested(int workspaceId, Item item)

    function japaneseNumber(value){
        const numbers = {
            1: "一",
            2: "二",
            3: "三",
            4: "四",
            5: "五",
            6: "六",
            7: "七",
            8: "八",
            9: "九",
            10: "十"
        }
        return numbers[value] ?? value.toString()
    }

    // Item (botão) do número de um workspace, pra ancorar o popup nele.
    // Devolve null se esse workspace não está aparecendo na barra.
    function pillFor(id) {
        for (let i = 0; i < repeater.count; i++) {
            const item = repeater.itemAt(i)
            if (item && item.visible && item.workspaceNumber === id)
                return item
        }
        return null
    }

    Repeater {
        id: repeater
        model: Hyprland.workspaces

        delegate: Rectangle {
            required property var modelData

            property int workspaceNumber: modelData.id

            // Exibe somente workspaces ocupados
            // ou o workspace atualmente ativo.
            visible: workspaceNumber > 0
                    && (
                        modelData.toplevels.values.length > 0
                        || (
                            Hyprland.focusedWorkspace
                            && Hyprland.focusedWorkspace.id === workspaceNumber
                        )
                    )

            width: 50
            height: 30
            radius: 99

            color: Hyprland.focusedWorkspace
                && Hyprland.focusedWorkspace.id === workspaceNumber
                ? Theme.accent
                : Theme.surface

            Text {
                anchors.centerIn: parent

                text: root.japaneseNumber(workspaceNumber)

                color: Hyprland.focusedWorkspace
                    && Hyprland.focusedWorkspace.id === workspaceNumber
                    ? Theme.background
                    : Theme.text

                font.pixelSize: 20
                font.bold: true
            }

            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton

                onClicked: mouse => {
                    // Esquerdo e direito: miniatura da área de trabalho
                    if (mouse.button !== Qt.MiddleButton) {
                        root.previewRequested(parent.workspaceNumber, parent)
                        return
                    }

                    // Botão do meio: troca de workspace direto
                    Hyprland.dispatch(
                        "hl.dsp.focus({ workspace = " + parent.workspaceNumber + " })"
                    )
                }
            }
        }
    }
}

import Quickshell.Hyprland
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts
import "../services"
import "../widgets"

// Miniatura da área de trabalho: cada janela aparece na posição e no
// tamanho reais, só que em escala reduzida.
// "service" é o próprio Hyprland, só pra seguir o contrato do BarPopup.
BarPopup {
    id: root

    // Workspace exibido (definido pela Bar ao clicar no número)
    property int workspaceId: 1

    readonly property var workspace:
        Hyprland.workspaces.values.find(w => w.id === workspaceId) ?? null
    readonly property int windowCount: workspace ? workspace.toplevels.values.length : 0

    // Monitor do workspace, em coordenadas lógicas (já descontando a escala)
    readonly property var monitor: workspace?.monitor ?? Hyprland.focusedMonitor
    readonly property real monitorScale: monitor?.scale || 1
    readonly property real screenW: monitor ? monitor.width / monitorScale : 1920
    readonly property real screenH: monitor ? monitor.height / monitorScale : 1080
    readonly property real screenX: monitor?.x ?? 0
    readonly property real screenY: monitor?.y ?? 0

    // Tamanho da miniatura dentro do popup (12px de margem de cada lado)
    readonly property real previewWidth: implicitWidth - 24
    readonly property real previewHeight: previewWidth * screenH / screenW
    readonly property real previewScale: previewWidth / screenW

    title: "Área " + workspaceId
    implicitWidth: 600
    implicitHeight: previewHeight + 70

    // As posições das janelas só são atualizadas pelo Hyprland sob demanda
    Connections {
        target: root

        function onVisibleChanged() {
            if (root.visible)
                Hyprland.refreshToplevels()
        }
    }

    // Moldura da "tela"
    Rectangle {
        Layout.fillWidth: true
        Layout.preferredHeight: root.previewHeight
        radius: 8
        color: Theme.card
        border.width: 1
        border.color: Theme.border
        clip: true

        PopupText {
            anchors.centerIn: parent
            visible: root.windowCount === 0
            text: "Nenhuma janela aberta"
            color: Theme.muted
        }

        Repeater {
            // Só captura as janelas enquanto o popup está visível
            model: root.visible && root.workspace ? root.workspace.toplevels : null

            delegate: Item {
                id: win

                required property var modelData

                readonly property var ipc: modelData.lastIpcObject
                readonly property var pos: ipc?.at ?? [0, 0]
                readonly property var dim: ipc?.size ?? [0, 0]

                x: (pos[0] - root.screenX) * root.previewScale
                y: (pos[1] - root.screenY) * root.previewScale
                width: dim[0] * root.previewScale
                height: dim[1] * root.previewScale

                // Janelas flutuantes ficam por cima das lado a lado
                z: ipc?.floating ? 1 : 0
                visible: dim[0] > 0 && dim[1] > 0

                ScreencopyView {
                    anchors.fill: parent
                    captureSource: win.modelData.wayland
                    live: root.visible
                }

                // Moldura (acende ao passar o mouse)
                Rectangle {
                    anchors.fill: parent
                    color: "transparent"
                    border.width: 1
                    border.color: hover.containsMouse ? Theme.accent : Theme.border
                }

                MouseArea {
                    id: hover
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor

                    // Clicar numa janela vai pro workspace e fecha o popup
                    onClicked: {
                        Hyprland.dispatch(
                            "hl.dsp.focus({ workspace = " + root.workspaceId + " })"
                        )
                        root.open = false
                    }
                }
            }
        }
    }

    PopupText {
        Layout.fillWidth: true
        horizontalAlignment: Text.AlignHCenter
        text: root.windowCount + (root.windowCount === 1 ? " janela" : " janelas")
        color: Theme.muted
        font.pixelSize: 11
    }
}

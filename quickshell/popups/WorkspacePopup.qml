import Quickshell.Hyprland
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts
import "../services"
import "../widgets"

// Mostra as janelas de um workspace (botão direito no número da barra).
// "service" é o próprio Hyprland, só pra seguir o mesmo contrato do BarPopup.
BarPopup {
    id: root

    // Workspace exibido e item da barra sob o qual o popup abre
    // (os dois são definidos pela Bar no clique direito)
    property int workspaceId: 1

    readonly property var workspace:
        Hyprland.workspaces.values.find(w => w.id === workspaceId) ?? null
    readonly property int windowCount: workspace ? workspace.toplevels.values.length : 0

    readonly property int cardHeight: 176
    readonly property int maxHeight: 520

    title: "Área " + workspaceId
    implicitWidth: 360
    implicitHeight: Math.min(maxHeight, 80 + Math.max(1, windowCount) * (cardHeight + 10))

    PopupText {
        visible: root.windowCount === 0
        text: "Nenhuma janela aberta"
        color: Theme.muted
    }

    Flickable {
        id: scroller
        visible: root.windowCount > 0
        Layout.fillWidth: true
        Layout.fillHeight: true
        contentHeight: list.implicitHeight
        clip: true
        boundsBehavior: Flickable.StopAtBounds

        ColumnLayout {
            id: list
            width: scroller.width
            spacing: 10

            Repeater {
                // Só captura as janelas enquanto o popup está visível
                model: root.visible && root.workspace ? root.workspace.toplevels : null

                delegate: Rectangle {
                    id: card

                    required property var modelData

                    Layout.fillWidth: true
                    implicitHeight: root.cardHeight
                    radius: 12
                    color: Theme.card
                    clip: true

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 8
                        spacing: 6

                        PopupText {
                            Layout.fillWidth: true
                            text: card.modelData.title || card.modelData.lastIpcObject?.class || "Janela"
                            color: Theme.foreground
                            elide: Text.ElideRight
                        }

                        // Prévia ao vivo da janela
                        ScreencopyView {
                            id: shot

                            Layout.fillWidth: true
                            Layout.fillHeight: true

                            captureSource: card.modelData.wayland
                            live: root.visible
                        }
                    }

                    // Clicar no cartão vai pro workspace
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor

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
    }

    Item { Layout.fillHeight: true; visible: root.windowCount === 0 }
}

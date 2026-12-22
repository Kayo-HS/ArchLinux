import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland
import QtQuick
import "../services"
import "../popups"

// Histórico da área de transferência, aberto na posição do mouse.
//   qs ipc call clipboard toggle
Scope {
    id: scope

    IpcHandler {
        target: "clipboard"

        function toggle(): void { ClipboardService.toggle() }
        function show(): void { ClipboardService.show() }
        function hide(): void { ClipboardService.open = false }
    }

    PanelWindow {
        id: win

        // Abre no monitor onde está o mouse
        screen: Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor?.name)
                ?? Quickshell.screens[0]

        anchors { top: true; bottom: true; left: true; right: true }
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore

        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "archrice-clipboard"
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

        // Fica visível durante o fade de saída
        visible: ClipboardService.open || content.opacity > 0

        Connections {
            target: ClipboardService

            function onOpenChanged() {
                if (ClipboardService.open)
                    popup.reset()
            }
        }

        Item {
            id: content

            anchors.fill: parent
            opacity: ClipboardService.open ? 1 : 0

            Behavior on opacity {
                NumberAnimation { duration: 140; easing.type: Easing.OutCubic }
            }

            // Fundo invisível: qualquer clique fora fecha o histórico
            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                onPressed: ClipboardService.open = false
            }

            ClipboardPopup {
                id: popup

                // Posição do mouse relativa a este monitor
                readonly property bool hasCursor: ClipboardService.cursorX >= 0
                readonly property real cx: ClipboardService.cursorX - (Hyprland.focusedMonitor?.x ?? 0)
                readonly property real cy: ClipboardService.cursorY - (Hyprland.focusedMonitor?.y ?? 0)

                // À direita do mouse; se não couber, vai para a esquerda
                x: hasCursor
                    ? Math.max(8, Math.min(cx + 8, win.width - width - 8))
                    : (win.width - width) / 2

                // Abaixo do mouse; se não couber, abre para cima
                y: hasCursor
                    ? Math.max(8, (cy + 8 + maxH > win.height - 8)
                        ? cy - 8 - height
                        : cy + 8)
                    : (win.height - height) / 2

                transformOrigin: Item.TopLeft
                scale: 0.94 + 0.06 * content.opacity
            }
        }
    }
}

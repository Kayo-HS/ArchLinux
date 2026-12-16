import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Widgets
import Quickshell.Hyprland
import QtQuick
import "../services"

// Lançador de programas.
//   qs ipc call launcher toggle
// Digite para buscar, ↑/↓ navegam, Enter abre, Esc fecha.
Scope {
    id: scope

    IpcHandler {
        target: "launcher"

        function toggle(): void { AppLauncherService.toggle() }
        function show(): void { AppLauncherService.open = true }
        function hide(): void { AppLauncherService.open = false }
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
        WlrLayershell.namespace: "archrice-launcher"
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

        // Fica visível durante o fade de saída
        visible: AppLauncherService.open || content.opacity > 0

        Connections {
            target: AppLauncherService

            function onOpenChanged() {
                if (!AppLauncherService.open)
                    return

                input.text = ""
                AppLauncherService.query = ""
                list.currentIndex = 0
                input.forceActiveFocus()
            }
        }

        Item {
            id: content

            anchors.fill: parent
            opacity: AppLauncherService.open ? 1 : 0

            Behavior on opacity {
                NumberAnimation { duration: 150; easing.type: Easing.OutCubic }
            }

            // Fundo escurecido; clicar fora fecha
            Rectangle {
                anchors.fill: parent
                color: Qt.rgba(0, 0, 0, 0.5)
            }

            MouseArea {
                anchors.fill: parent
                onClicked: AppLauncherService.open = false
            }

            // ---- Painel ----
            Rectangle {
                id: panel

                readonly property int rowH: 54
                readonly property int maxRows: 7
                readonly property int rows: Math.min(AppLauncherService.results.length, maxRows)

                width: 640
                height: 16 + searchBox.height + 12 + Math.max(rows, 1) * rowH + 16
                anchors.horizontalCenter: parent.horizontalCenter
                y: parent.height * 0.2

                radius: 20
                color: Qt.alpha(Theme.background, 0.94)
                border.width: 1
                border.color: Qt.alpha(Theme.text, 0.15)

                // Impede o clique no painel de fechar o lançador
                MouseArea { anchors.fill: parent }

                // ---- Campo de busca ----
                Rectangle {
                    id: searchBox

                    anchors.top: parent.top
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.margins: 16
                    height: 48
                    radius: 14
                    color: Qt.alpha(Theme.text, 0.07)
                    border.width: 1
                    border.color: input.activeFocus ? Theme.accent : "transparent"

                    Text {
                        id: glass

                        anchors.left: parent.left
                        anchors.leftMargin: 16
                        anchors.verticalCenter: parent.verticalCenter
                        text: "󰍉"
                        font.family: "JetBrainsMono Nerd Font"
                        font.pixelSize: 20
                        color: Theme.muted
                    }

                    TextInput {
                        id: input

                        anchors.left: glass.right
                        anchors.right: parent.right
                        anchors.leftMargin: 12
                        anchors.rightMargin: 16
                        anchors.verticalCenter: parent.verticalCenter
                        color: Theme.text
                        selectionColor: Theme.accent
                        font.pixelSize: 18
                        clip: true

                        onTextChanged: {
                            AppLauncherService.query = text
                            list.currentIndex = 0
                        }

                        Keys.onEscapePressed: AppLauncherService.open = false
                        Keys.onDownPressed: list.incrementCurrentIndex()
                        Keys.onUpPressed: list.decrementCurrentIndex()
                        Keys.onTabPressed: list.incrementCurrentIndex()
                        Keys.onReturnPressed: AppLauncherService.launch(AppLauncherService.results[list.currentIndex])
                        Keys.onEnterPressed: AppLauncherService.launch(AppLauncherService.results[list.currentIndex])

                        Text {
                            visible: input.text === ""
                            text: "Buscar programa…"
                            color: Theme.muted
                            font: input.font
                        }
                    }
                }

                // ---- Lista de resultados ----
                ListView {
                    id: list

                    anchors.top: searchBox.bottom
                    anchors.topMargin: 12
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.margins: 16
                    height: Math.max(panel.rows, 1) * panel.rowH
                    clip: true
                    boundsBehavior: Flickable.StopAtBounds
                    model: AppLauncherService.results
                    currentIndex: 0
                    highlightMoveDuration: 0

                    delegate: Rectangle {
                        id: row

                        required property int index
                        required property var modelData

                        readonly property bool isCurrent: ListView.isCurrentItem

                        width: list.width
                        height: panel.rowH - 4
                        radius: 12
                        color: isCurrent ? Qt.alpha(Theme.accent, 0.22) : "transparent"
                        border.width: isCurrent ? 1 : 0
                        border.color: Qt.alpha(Theme.accent, 0.7)

                        IconImage {
                            id: icon

                            anchors.left: parent.left
                            anchors.leftMargin: 12
                            anchors.verticalCenter: parent.verticalCenter
                            implicitSize: 32
                            source: Quickshell.iconPath(row.modelData.icon, "application-x-executable")
                        }

                        Column {
                            anchors.left: icon.right
                            anchors.leftMargin: 14
                            anchors.right: parent.right
                            anchors.rightMargin: 12
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 1

                            Text {
                                width: parent.width
                                text: row.modelData.name
                                color: Theme.text
                                font.pixelSize: 15
                                font.bold: row.isCurrent
                                elide: Text.ElideRight
                            }

                            Text {
                                width: parent.width
                                visible: text !== ""
                                text: row.modelData.comment || row.modelData.genericName || ""
                                color: Theme.muted
                                font.pixelSize: 11
                                elide: Text.ElideRight
                            }
                        }

                        MouseArea {
                            anchors.fill: parent
                            hoverEnabled: true

                            onPositionChanged: list.currentIndex = row.index
                            onClicked: AppLauncherService.launch(row.modelData)
                        }
                    }

                    // Nada encontrado
                    Text {
                        anchors.centerIn: parent
                        visible: AppLauncherService.results.length === 0
                        text: "Nenhum programa encontrado"
                        color: Theme.muted
                        font.pixelSize: 14
                    }
                }
            }
        }
    }
}

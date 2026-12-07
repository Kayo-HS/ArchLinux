import Quickshell
import QtQuick
import Quickshell.Hyprland

import "../widgets"
import "../services"

Scope {
    id: root

    ClockService {
        id: clock
    }

    Variants {
        model: Quickshell.screens

        PanelWindow {
            required property var modelData

            id: barWindow
            property bool networkPopupOpen: false

            screen: modelData

            anchors {
                top: true
                left: true
                right: true
            }

            color: "#1a1b26"
            implicitHeight: 42
            //Áreas de trabalho á esquerda
            WorkspaceWidget {
                anchors {
                    left: parent.left
                    leftMargin: 15
                    verticalCenter: parent.verticalCenter
                }
            NetworkingWidget {
            id: networking
            }
}

            // Relógio centralizado
            ClockWidget {
                anchors.centerIn: parent

                time: clock.time
            }

             // Informações do sistema à direita
            Row {
                anchors {
                    right: parent.right
                    rightMargin: 18
                    verticalCenter: parent.verticalCenter
                }

                spacing: 15

                // Rede
                Item {
                    Text {
                        id: networkIcon
                        text: "󰤨"
                        color: "#7aa2f7"
                        font.pixelSize: 14
                        font.family: "JetBrainsMono Nerd Font"
                    }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor

                        onClicked: {
                            barWindow.networkPopupOpen = !barWindow.networkPopupOpen
                        }
                    }
                }

                // Volume
                Text {
                    text: "󰕾"
                    color: "#7aa2f7"
                    font.pixelSize: 14
                    font.family: "JetBrainsMono Nerd Font"
                }

                // CPU
                Text {
                    text: "󰻠"
                    color: "#7aa2f7"
                    font.pixelSize: 14
                    font.family: "JetBrainsMono Nerd Font"
                }

                // Memória RAM
                Text {
                    text: "󰍛"
                    color: "#7aa2f7"
                    font.pixelSize: 14
                    font.family: "JetBrainsMono Nerd Font"
                }
            }
            PopupWindow {
                id: networkPopup

                anchor.window: barWindow

                anchor.rect.x: barWindow.width - width - 18
                anchor.rect.y: barWindow.height

                implicitWidth: 350
                implicitHeight: 400

                visible: barWindow.networkPopupOpen
            }
        }
    }
}


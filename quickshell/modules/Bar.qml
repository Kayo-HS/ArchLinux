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

    // Um service só, compartilhado pelas barras de todas as telas
    NetworkService {
        id: network
    }

    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: barWindow

            required property var modelData

            screen: modelData

            anchors {
                top: true
                left: true
                right: true
            }

            color: "#1a1b26"
            implicitHeight: 42

            // Áreas de trabalho à esquerda
            WorkspaceWidget {
                anchors {
                    left: parent.left
                    leftMargin: 15
                    verticalCenter: parent.verticalCenter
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
                NetworkWidget {
                    service: network

                    onClicked: networkPopup.open = !networkPopup.open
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

            // Janela de redes. Fica dentro do PanelWindow porque precisa
            // da barra (barWindow) como janela pai pra se posicionar.
            NetworkPopup {
                id: networkPopup

                service: network
                bar: barWindow
            }
        }
    }
}
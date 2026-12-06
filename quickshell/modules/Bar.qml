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

            screen: modelData

            anchors {
                top: true
                left: true
                right: true
            }

            color: "#1a1b26"
            implicitHeight: 42

            WorkspaceWidget {
                anchors {
                    left: parent.left
                    leftMargin: 15
                    verticalCenter: parent.verticalCenter
                }
}

            // Identidade visual à esquerda
            Text {
                anchors {
                    left: parent.left
                    leftMargin: 18
                    verticalCenter: parent.verticalCenter
                }

                text: "ARCH LINUX"

                color: "#7aa2f7"
                font.pixelSize: 13
                font.family: "JetBrainsMono Nerd Font"
                font.bold: true
            }

            // Relógio centralizado
            ClockWidget {
                anchors.centerIn: parent

                time: clock.time
            }

            // Identificação à direita
            Text {
                anchors {
                    right: parent.right
                    rightMargin: 18
                    verticalCenter: parent.verticalCenter
                }

                text: "QUICKSHELL"

                color: "#565f89"
                font.pixelSize: 11
                font.family: "JetBrainsMono Nerd Font"
            }
        }
    }
}

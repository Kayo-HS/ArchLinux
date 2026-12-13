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

    VolumeService {
        id: volume
    }

    BluetoothService {
        id: bluetooth
    }

    CpuService {
        id: cpu
    }

    MemoryService {
        id: memory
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

            color: Theme.background
            implicitHeight: 42

            // Abre um popup e fecha os outros (clicar de novo fecha)
            function togglePopup(popup) {
                const wasOpen = popup.open

                for (const p of [networkPopup, bluetoothPopup, volumePopup, cpuPopup, memoryPopup])
                    p.open = false

                popup.open = !wasOpen
            }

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

                // Bateria dos aparelhos conectados
                /*BatteryWidget {
                    anchors.verticalCenter: parent.verticalCenter
                    service: bluetooth
                    onClicked: barWindow.togglePopup(bluetoothPopup)
                }*/

                // Rede
                NetworkWidget {
                    service: network

                    onClicked: barWindow.togglePopup(networkPopup)
                }

                BluetoothWidget {
                    service: bluetooth
                    onClicked: barWindow.togglePopup(bluetoothPopup)
                }

                VolumeWidget {
                    service: volume
                    onClicked: barWindow.togglePopup(volumePopup)
                }

                CpuWidget {
                    service: cpu
                    onClicked: barWindow.togglePopup(cpuPopup)
                }

                MemoryWidget {
                    service: memory
                    onClicked: barWindow.togglePopup(memoryPopup)
                }
            }

            // Janela de redes. Fica dentro do PanelWindow porque precisa
            // da barra (barWindow) como janela pai pra se posicionar.
            NetworkPopup {
                id: networkPopup

                service: network
                bar: barWindow
            }

            BluetoothPopup {
                id: bluetoothPopup
                service: bluetooth
                bar: barWindow
            }

            VolumePopup {
                id: volumePopup
                service: volume
                bar: barWindow
            }

            CpuPopup {
                id: cpuPopup
                service: cpu
                bar: barWindow
            }

            MemoryPopup {
                id: memoryPopup
                service: memory
                bar: barWindow
            }
        }
    }
}
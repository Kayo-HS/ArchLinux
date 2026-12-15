import Quickshell
import QtQuick
import Quickshell.Hyprland
import "../widgets"
import "../services"
import "../popups"

Scope {
    id: root


    AgendaService { 
        id: agendaService
    }

        MusicService {
        id: music
    }

    WeatherService { 
        id: weatherService 
    }

    NotificationService {
        id: notifications
    }

    NotificationPopups {
        service: notifications
    }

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

            color: "transparent"
            implicitHeight: 64

            // Abre um popup e fecha os outros (clicar de novo fecha)
            function togglePopup(popup) {
                const wasOpen = popup.open

                for (const p of [networkPopup, bluetoothPopup, volumePopup, cpuPopup, memoryPopup, calendarPopup, playerPopup, workspacePopup])
                    p.open = false

                popup.open = !wasOpen
            }
            //===========================================
            // Áreas de trabalho à esquerda
            //===========================================
            Rectangle {
                id: leftIsland

                anchors {
                    left: parent.left
                    top: parent.top
                    leftMargin: 18
                    topMargin: 8
                }

                width: leftContent.implicitWidth + 28
                height: 48

                radius: 30
                color: Theme.background

                Row {
                    id: leftContent

                    anchors.centerIn: parent
                    spacing: 10

                    WorkspaceWidget {
                        id: workspaces
                        anchors.verticalCenter: parent.verticalCenter

                        // Botão direito num número: mostra as janelas dele
                        onContextRequested: (workspaceId, item) => {
                            workspacePopup.workspaceId = workspaceId
                            workspacePopup.anchorItem = item
                            barWindow.togglePopup(workspacePopup)
                        }
                    }
                    PlayerWidget {
                        id: playerWidget
                        service: music
                        anchors.verticalCenter: parent.verticalCenter
                        onClicked: barWindow.togglePopup(playerPopup)
                    }
                }
            }

            //====================================
            // Relógio centralizado
            //====================================

                ClockWidget {
                    id: centerContent
                    anchors {
                            horizontalCenter: parent.horizontalCenter
                            top: parent.top
                            topMargin: 6
                        }

                        time: clock.time
                        onClicked: barWindow.togglePopup(calendarPopup)
                    }


            //==========================================
            // Informações do sistema à direita
            //==========================================




            Item {
                id: rightIsland

                anchors {
                    right: parent.right
                    top: parent.top
                    rightMargin: 18
                    topMargin: 8
                }

                width: rightContent.implicitWidth
                height: rightContent.implicitHeight

                Row {
                    id: rightContent

                    anchors.centerIn: parent
                    spacing: 15

                    // Bluetooth
                    Rectangle {
                        width: bluetoothWidget.implicitWidth + 40
                        height: 35
                        radius: 30
                        color: "#151729"

                        BluetoothWidget {
                            id: bluetoothWidget
                            anchors.centerIn: parent

                            service: bluetooth
                            onClicked: barWindow.togglePopup(bluetoothPopup)
                        }
                    }

                    // Rede
                    Rectangle {
                        width: networkWidget.implicitWidth + 40
                        height: 35
                        radius: 30
                        color: "#151729"

                        NetworkWidget {
                            id: networkWidget
                            anchors.centerIn: parent

                            service: network
                            onClicked: barWindow.togglePopup(networkPopup)
                        }
                    }

                    // Volume
                    Rectangle {
                        width: volumeWidget.implicitWidth + 40
                        height: 35
                        radius: 30
                        color: "#151729"

                        VolumeWidget {
                            id: volumeWidget
                            anchors.centerIn: parent

                            service: volume
                            onClicked: barWindow.togglePopup(volumePopup)
                        }
                    }

                    

                    // CPU
                    Rectangle {
                        width: cpuWidget.implicitWidth + 40
                        height: 35
                        radius: 30
                        color: "#151729"

                        CpuWidget {
                            id: cpuWidget
                            anchors.centerIn: parent

                            service: cpu
                            onClicked: barWindow.togglePopup(cpuPopup)
                        }
                    }

                    // Memória
                    Rectangle {
                        width: memoryWidget.implicitWidth + 40
                        height: 35
                        radius: 30
                        color: "#151729"

                        MemoryWidget {
                            id: memoryWidget
                            anchors.centerIn: parent

                            service: memory
                            onClicked: barWindow.togglePopup(memoryPopup)
                        }
                    }

                    
                }
            }





                //Essa bateria fica do lado de fora do popup bluetooth
                // Bateria dos aparelhos conectados
                /*BatteryWidget {
                    anchors.verticalCenter: parent.verticalCenter
                    service: bluetooth
                    onClicked: barWindow.togglePopup(bluetoothPopup)
                }*/




            // Janela de redes. Fica dentro do PanelWindow porque precisa
            // da barra (barWindow) como janela pai pra se posicionar.

            //=================================
            //POPUS
            //===================================

            NetworkPopup {
                id: networkPopup

                service: network
                bar: barWindow
                anchorItem: networkWidget.parent
            }

            BluetoothPopup {
                id: bluetoothPopup
                service: bluetooth
                bar: barWindow
                anchorItem: bluetoothWidget.parent
            }

            VolumePopup {
                id: volumePopup
                service: volume
                bar: barWindow
                anchorItem: volumeWidget.parent
            }

            CpuPopup {
                id: cpuPopup
                service: cpu
                bar: barWindow
                anchorItem: cpuWidget.parent
            }

            MemoryPopup {
                id: memoryPopup
                service: memory
                bar: barWindow
                anchorItem: memoryWidget.parent
            }

            WorkspacePopup {
                id: workspacePopup
                service: Hyprland
                bar: barWindow
            }

            CalendarPopup {
                id: calendarPopup
                agenda: agendaService
                weather: weatherService
                bar: barWindow
            }

            PlayerPopup {
                id: playerPopup
                service: music
                bar: barWindow
                anchorItem: playerWidget
            }
        }
    }
}
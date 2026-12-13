import Quickshell
import Quickshell.Hyprland
import QtQuick
import QtQuick.Layouts
import Quickshell.Networking
// A janela de redes. Como é um PopupWindow, ela precisa de uma janela "pai"
// (a barra) pra saber onde aparecer, por isso recebe a barra em "bar".
PopupWindow {
    id: root


    required property var service
    required property var bar
    property bool open: false

    grabFocus: true

    anchor.window: bar
    // Canto direito, logo abaixo da barra
    anchor.rect.x: bar.width - implicitWidth - 12
    anchor.rect.y: bar.implicitHeight + 6

    implicitWidth: 320
    implicitHeight: 400
    // O fundo de verdade é o Rectangle abaixo (pra ter borda arredondada)
    color: "transparent"
    visible: open

    // Toda vez que abre, pede uma busca nova de redes
    onVisibleChanged: {
        if (visible)
            service.rescan()
        else
            open = false
    }

    // Fecha ao clicar fora. A barra entra na lista pra que clicar no ícone
    // de novo feche o popup (em vez de fechar e reabrir na mesma hora).
    //HyprlandFocusGrab {
      //  windows: [root, root.bar]
        //active: root.visible

        //onCleared: root.open = false
    //}

    Rectangle {
        anchors.fill: parent
        radius: 10
        color: "#1a1b26"
        border.width: 1
        border.color: "#414868"

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 12
            spacing: 10

            // Cabeçalho: título + botão liga/desliga
            RowLayout {
                Layout.fillWidth: true

                Text {
                    Layout.fillWidth: true

                    text: "Wi-Fi"
                    color: "#c0caf5"
                    font.pixelSize: 15
                    font.bold: true
                    font.family: "JetBrainsMono Nerd Font"
                }

                Rectangle {
                    id: toggle

                    implicitWidth: 40
                    implicitHeight: 20
                    radius: 10
                    color: root.service.wifiEnabled ? "#7aa2f7" : "#414868"

                    // Bolinha do toggle
                    Rectangle {
                        width: 16
                        height: 16
                        radius: 8
                        y: 2
                        x: root.service.wifiEnabled ? toggle.width - width - 2 : 2
                        color: "#c0caf5"

                        Behavior on x {
                            NumberAnimation { duration: 150 }
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor

                        onClicked: root.service.setWifi(!root.service.wifiEnabled)
                    }
                }
            }

            // Linha separadora
            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 1
                color: "#414868"
            }

            // Área da lista (ocupa o resto da altura)
            Item {
                Layout.fillWidth: true
                Layout.fillHeight: true

                ListView {
                    id: list
                    

                    anchors.fill: parent
                    clip: true
                    spacing: 4
                    
                    visible: root.service.pendingNetwork === null

                    model: root.service.networks

                    // Um "cartão" por rede, igual o Repeater das workspaces
                    delegate: Rectangle {
                        id: networkItem

                        required property var modelData

                        width: ListView.view.width
                        height: 40
                        radius: 7
                        color: modelData.active || hoverArea.containsMouse ? "#24283b" : "transparent"
                        border.width: modelData.active ? 1 : 0
                        border.color: "#7aa2f7"

                        Row {
                            anchors {
                                left: parent.left
                                leftMargin: 10
                                verticalCenter: parent.verticalCenter
                            }

                            spacing: 10
                            
                            // Ícone de sinal
                            Text {
                                text: root.service.signalIcon(Math.round(networkItem.modelData.signalStrength * 100))
                                color: "#7aa2f7"
                                font.pixelSize: 14
                                font.family: "JetBrainsMono Nerd Font"
                            }

                            // Nome da rede
                            Text {
                                text: networkItem.modelData.name
                                color: networkItem.modelData.active ? "#7aa2f7" : "#a9b1d6"
                                font.pixelSize: 13
                                font.bold: networkItem.modelData.connected
                            }
                        }

                        // Cadeado se a rede tiver senha
                        Text {
                            anchors {
                                right: parent.right
                                rightMargin: 10
                                verticalCenter: parent.verticalCenter
                            }

                            visible: networkItem.modelData.security !== WifiSecurityType.Open
                            
                            text: String.fromCodePoint(0xF033E)
                            color: "#565f89"
                            font.pixelSize: 12
                            font.family: "JetBrainsMono Nerd Font"
                        }

                        MouseArea {
                            id: hoverArea

                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor

                            onClicked: {
                                if (!networkItem.modelData.active)
                                    root.service.connectTo(networkItem.modelData)
                            }
                        }
                    }
                }

                // Mensagem quando a lista está vazia
                Text {
                    anchors.centerIn: parent
                    visible: list.count === 0 && root.service.pendingNetwork === null

                    text: {
                        if (!root.service.wifiEnabled)
                            return "Wi-Fi desligado"

                        if (root.service.scanning)
                            return "Procurando redes..."

                        return "Nenhuma rede encontrada"
                    }

                    color: "#565f89"
                    font.pixelSize: 13
                }



                // Tela de autenticação
                ColumnLayout {
                    anchors.fill: parent
                    spacing: 12

                    visible: root.service.pendingNetwork !== null

                    Connections {
                        target: root.service

                        function onPendingNetworkChanged() {
                            if (root.service.pendingNetwork !== null) {
                                Qt.callLater(function() {
                                    passwordInput.forceActiveFocus()
                                })
                            }
                        }
                    }

                    Text {
                        Layout.fillWidth: true

                        text: root.service.pendingNetwork
                            ? root.service.pendingNetwork.name
                            : ""

                        color: "#7aa2f7"
                        font.pixelSize: 14
                        font.bold: true
                        font.family: "JetBrainsMono Nerd Font"
                        elide: Text.ElideRight
                    }

                    Text {
                        Layout.fillWidth: true

                        text: "Esta rede exige uma senha."
                        color: "#565f89"
                        font.pixelSize: 12
                        font.family: "JetBrainsMono Nerd Font"
                    }

                    // Campo de senha
                    Rectangle {
                        Layout.fillWidth: true
                        implicitHeight: 38

                        radius: 7
                        color: "#24283b"
                        border.width: passwordInput.activeFocus ? 1 : 0
                        border.color: "#7aa2f7"

                        TextInput {
                            id: passwordInput

                            anchors.fill: parent
                            anchors.leftMargin: 10
                            anchors.rightMargin: 10

                            verticalAlignment: TextInput.AlignVCenter

                            color: "#c0caf5"
                            font.pixelSize: 12
                            font.family: "JetBrainsMono Nerd Font"

                            echoMode: TextInput.Password
                            passwordCharacter: "●"

                            clip: true

                            onAccepted: {
                                if (text.length > 0) {
                                    root.service.submitPassword(text)
                                    text = ""
                                }
                            }
                        }
                    }
                    Text {
                        Layout.fillWidth: true

                        visible: root.service.connectionError !== ""

                        text: root.service.connectionError

                        color: "#f7768e"
                        font.pixelSize: 11
                        font.family: "JetBrainsMono Nerd Font"
                        wrapMode: Text.WordWrap
                    }

                    // Botões
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8

                        Rectangle {
                            Layout.fillWidth: true
                            implicitHeight: 34

                            radius: 7
                            color: "#414868"

                            Text {
                                anchors.centerIn: parent
                                text: "Cancelar"
                                color: "#c0caf5"
                                font.pixelSize: 12
                                font.family: "JetBrainsMono Nerd Font"
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor

                                onClicked: {
                                    root.service.cancelPassword()
                                    passwordInput.text = ""
                                }
                            }
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            implicitHeight: 34

                            radius: 7
                            color: "#7aa2f7"

                            Text {
                                anchors.centerIn: parent
                                text: "Conectar"
                                color: "#1a1b26"
                                font.pixelSize: 12
                                font.bold: true
                                font.family: "JetBrainsMono Nerd Font"
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor

                                onClicked: {
                                    if (passwordInput.text.length > 0) {
                                        root.service.submitPassword(passwordInput.text)
                                        passwordInput.text = ""
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}

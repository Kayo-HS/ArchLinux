import Quickshell
import Quickshell.Networking
import QtQuick

QtObject {
    id: root

    // Rede que o usuário selecionou para conectar
    property var pendingNetwork: null

// Controla a abertura do campo de senha
    readonly property bool passwordDialogOpen:
    pendingNetwork !== null

// Erro de conexão
    property string connectionError: ""

    // Dispositivo Wi-Fi
    property var wifiDevice: {
        return Networking.devices.values.find(
            device => device.type === DeviceType.Wifi
        ) || null
    }

    // Lista nativa de redes disponíveis
    readonly property var networks:
        wifiDevice ? wifiDevice.networks : null

    // Rede conectada
    property var activeNetwork: {
        if (!wifiDevice)
            return null

        return wifiDevice.networks.values.find(
            network => network.connected
        ) || null
    }

    // Estado da conexão
    readonly property bool connected: activeNetwork !== null

    readonly property string ssid:
        connected ? activeNetwork.name : ""

    readonly property int signalStrength:
        connected
        ? Math.round(activeNetwork.signalStrength * 100)
        : 0

    readonly property bool wifiEnabled:
        Networking.wifiEnabled

    readonly property bool scanning:
        wifiDevice ? wifiDevice.scannerEnabled : false

    // Ícone da barra
    readonly property string icon: {
        if (!connected)
            return "󰤭"

        return signalIcon(signalStrength)
    }

    // Ícones de intensidade
    function signalIcon(signal) {
        if (signal >= 75)
            return "󰤨"

        if (signal >= 50)
            return "󰤥"

        if (signal >= 25)
            return "󰤢"

        return "󰤟"
    }

    // Liga ou desliga o Wi-Fi
    function setWifi(enabled) {
        Networking.wifiEnabled = enabled
    }

    function toggleWifi() {
        setWifi(!wifiEnabled)
    }

    // Ativa novamente a busca
    function rescan() {
        if (!wifiDevice)
            return

        wifiDevice.scannerEnabled = false

        Qt.callLater(function() {
            if (root.wifiDevice)
                root.wifiDevice.scannerEnabled = true
        })
    }

    // Seleciona uma rede para conexão
    function connectTo(network) {
        if (!network || network.connected)
            return

        connectionError = ""

        // Tenta utilizar credenciais já salvas
        if (network.known) {
            network.connect()
            return
        }

        // Rede aberta: conecta diretamente
        if (network.security === WifiSecurityType.Open) {
            network.connect()
            return
        }

        // Rede protegida: solicita senha
        pendingNetwork = network
    }
    // Envia a senha para a rede selecionada
    function submitPassword(password) {
        if (!pendingNetwork || password.length === 0)
            return

        connectionError = ""

        pendingNetwork.connectWithPsk(password)
    }

    // Cancela a solicitação de senha
    function cancelPassword() {
        pendingNetwork = null
        connectionError = ""
    }

    Component.onCompleted: {
        if (wifiDevice)
            wifiDevice.scannerEnabled = true
    }

    property var networkConnections: Connections {
    target: root.pendingNetwork

    function onConnectionFailed(reason) {
        root.connectionError = "Senha incorreta ou falha na conexão."
        }
    }

    onActiveNetworkChanged: {
    if (pendingNetwork && activeNetwork === pendingNetwork) {
        pendingNetwork = null
        connectionError = ""
        }
    }
}


import Quickshell
import Quickshell.Networking
import QtQuick

QtObject {
    id: root

    // A tentativa pode começar com uma rede salva, sem abrir o campo de senha.
    property var requestedNetwork: null
    property var pendingNetwork: null
    readonly property bool passwordDialogOpen: pendingNetwork !== null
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
        if (!wifiEnabled || !wifiDevice)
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
        wifiEnabled && !!wifiDevice?.scannerEnabled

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

    function rescan() {
        // Reiniciar a busca pode retirar da lista uma rede ainda não salva.
        if (!wifiEnabled || !wifiDevice || pendingNetwork || requestedNetwork?.stateChanging)
            return

        wifiDevice.scannerEnabled = false
        Qt.callLater(enableScanner)
    }

    function enableScanner() {
        if (wifiEnabled && wifiDevice)
            wifiDevice.scannerEnabled = true
    }

    Component.onCompleted: enableScanner()
    onWifiDeviceChanged: {
        cancelPassword()
        enableScanner()
    }
    onWifiEnabledChanged: {
        if (wifiEnabled) {
            enableScanner()
        } else {
            cancelPassword()
            if (wifiDevice) wifiDevice.scannerEnabled = false
        }
    }

    // O Quickshell só aceita connectWithPsk para estes três tipos de rede.
    function acceptsPassword(network) {
        return network.security === WifiSecurityType.WpaPsk
            || network.security === WifiSecurityType.Wpa2Psk
            || network.security === WifiSecurityType.Sae
    }

    function connectTo(network) {
        if (!wifiEnabled || !network || network.connected || network.stateChanging)
            return

        cancelPassword()
        if (network.known || network.security === WifiSecurityType.Open
                || network.security === WifiSecurityType.Owe) {
            requestedNetwork = network
            network.connect()
        } else if (acceptsPassword(network)) {
            pendingNetwork = network
        } else {
            connectionError = "Para entrar nesta rede, use as configurações de Wi-Fi do sistema."
        }
    }

    function submitPassword(password) {
        if (!wifiEnabled || !pendingNetwork || pendingNetwork.stateChanging || !password.length)
            return

        connectionError = ""
        requestedNetwork = pendingNetwork
        pendingNetwork.connectWithPsk(password)
    }

    function cancelPassword() {
        requestedNetwork = null
        pendingNetwork = null
        connectionError = ""
    }

    property var networkConnections: Connections {
        target: root.requestedNetwork

        function onConnectionFailed(reason) {
            const network = root.requestedNetwork
            root.requestedNetwork = null
            if (!network || !root.wifiEnabled)
                return

            if (reason === ConnectionFailReason.NoSecrets && root.acceptsPassword(network)) {
                // Uma senha salva também pode ter mudado.
                root.connectionError = root.pendingNetwork === network
                    ? "Não foi possível autenticar. Confira a senha."
                    : "Digite a senha atual desta rede."
                root.pendingNetwork = network
            } else if (reason === ConnectionFailReason.WifiNetworkLost) {
                root.pendingNetwork = null
                root.connectionError = "A rede saiu de alcance."
            } else {
                root.connectionError = "Não foi possível conectar à rede. Tente novamente."
            }
        }
    }

    property var listConnections: Connections {
        target: root.networks

        function onValuesChanged() {
            const selected = root.pendingNetwork || root.requestedNetwork
            if (selected && !root.networks?.values.includes(selected)) {
                root.cancelPassword()
                root.connectionError = "A rede não está mais disponível."
            }
        }
    }

    onActiveNetworkChanged: {
        if (activeNetwork && (activeNetwork === pendingNetwork || activeNetwork === requestedNetwork))
            cancelPassword()
    }
}

import Quickshell
import Quickshell.Bluetooth
import QtQuick

QtObject {
    id: root

    // Adaptador Bluetooth padrão (null se a máquina não tiver nenhum)
    readonly property var adapter: Bluetooth.defaultAdapter

    readonly property bool available:
        adapter !== null

    // Bluetooth ligado ou desligado
    readonly property bool bluetoothEnabled:
        adapter ? adapter.enabled : false

    // Dispositivos conectados agora (fones, mouse, teclado...)
    readonly property var connectedDevices: {
        if (!adapter)
            return []

        return adapter.devices.values.filter(
            device => device.connected
        )
    }

    // Estado da conexão
    readonly property bool connected:
        connectedDevices.length > 0

    // Nome do primeiro dispositivo conectado
    readonly property string deviceName:
        connected ? connectedDevices[0].name : ""

    // Ícone da barra
    readonly property string icon: {
        // Desligado
        if (!bluetoothEnabled)
            return String.fromCodePoint(0xF00B2)

        // Ligado e com algum dispositivo conectado
        if (connected)
            return String.fromCodePoint(0xF00B1)

        // Ligado, sem conexão
        return String.fromCodePoint(0xF00AF)
    }

    // Liga ou desliga o Bluetooth
    function setBluetooth(enabled) {
        if (!adapter)
            return

        adapter.enabled = enabled
    }

    function toggleBluetooth() {
        setBluetooth(!bluetoothEnabled)
    }

    // Conectados que informam o nível de bateria
    readonly property var batteryDevices:
        connectedDevices.filter(d => d.batteryAvailable)

    // Ícone conforme o tipo de aparelho
    function glyphFor(device) {
        const type = device.icon || ""
        const name = (device.name || "").toLowerCase()
        let code = 0xF00AF                                   // bluetooth

        if (name.includes("buds")) code = 0xF184F            // fones intra
        else if (name.includes("watch")) code = 0xF0589      // relógio
        else if (type.includes("phone")) code = 0xF011C
        else if (type.includes("headset") || type.includes("headphone")) code = 0xF02CB
        else if (type.includes("audio")) code = 0xF04C3      // caixa de som
        else if (type.includes("mouse")) code = 0xF037D
        else if (type.includes("keyboard")) code = 0xF030C
        else if (type.includes("gaming")) code = 0xF0297

        return String.fromCodePoint(code)
    }

    // Lista do popup: conectados primeiro, depois pareados, depois novos
    readonly property var devices: {
        if (!adapter)
            return []

        const rank = d => d.connected ? 0 : d.paired ? 1 : 2

        return adapter.devices.values
            .filter(d => d.paired || d.deviceName !== "")
            .sort((a, b) => rank(a) - rank(b))
    }

    function setDiscovering(value) {
        if (adapter && adapter.enabled)
            adapter.discovering = value
    }

    // Clique num dispositivo: desconecta, conecta ou pareia
    function activate(device) {
        if (device.connected) {
            device.disconnect()
        } else if (device.paired) {
            device.connect()
        } else {
            device.trusted = true
            device.pair()
        }
    }
}

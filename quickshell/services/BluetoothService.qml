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
}

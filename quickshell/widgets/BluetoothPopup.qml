import Quickshell.Bluetooth
import QtQuick
import QtQuick.Layouts

BarPopup {
    id: root

    title: "Bluetooth"
    implicitHeight: 400
    showToggle: true
    toggleChecked: service.bluetoothEnabled
    onToggled: service.toggleBluetooth()

    // Procura dispositivos só enquanto o popup está aberto
    readonly property bool shouldScan: visible && service.bluetoothEnabled
    onShouldScanChanged: service.setDiscovering(shouldScan)

    Rectangle {
        Layout.fillWidth: true
        visible: root.service.batteryDevices.length > 0
        implicitHeight: cards.implicitHeight + 20
        radius: 16
        color: "#16161e"

        Flow {
            id: cards
            anchors.centerIn: parent
            width: Math.min(parent.width - 16, root.service.batteryDevices.length * 72 - 4)
            spacing: 4

            Repeater {
                model: root.service.batteryDevices

                delegate: Column {
                    id: card
                    required property var modelData

                    width: 68
                    spacing: 6

                    BatteryRing {
                        anchors.horizontalCenter: parent.horizontalCenter
                        level: card.modelData.battery
                        glyph: root.service.glyphFor(card.modelData)
                    }

                    PopupText {
                        width: parent.width
                        horizontalAlignment: Text.AlignHCenter
                        text: card.modelData.name
                        font.pixelSize: 10
                        wrapMode: Text.Wrap
                        maximumLineCount: 2
                        elide: Text.ElideRight
                    }
                }
            }
        }
    }

    Item {
        Layout.fillWidth: true
        Layout.fillHeight: true

        ListView {
            id: list
            anchors.fill: parent
            clip: true
            spacing: 4
            model: root.service.bluetoothEnabled ? root.service.devices : []

            delegate: Rectangle {
                id: item
                required property var modelData

                width: ListView.view.width
                height: 40
                radius: 7
                color: modelData.connected || hover.containsMouse ? "#24283b" : "transparent"
                border.width: modelData.connected ? 1 : 0
                border.color: "#7aa2f7"

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 10
                    anchors.rightMargin: 10
                    spacing: 10

                    PopupText {
                        Layout.fillWidth: true
                        elide: Text.ElideRight
                        text: item.modelData.name
                        color: item.modelData.connected ? "#7aa2f7" : "#a9b1d6"
                        font.bold: item.modelData.connected
                    }

                    PopupText {
                        color: "#565f89"
                        font.pixelSize: 11
                        text: {
                            const d = item.modelData
                            if (d.pairing) return "Pareando..."
                            if (d.state === BluetoothDeviceState.Connecting) return "Conectando..."
                            if (d.connected)
                                return d.batteryAvailable ? Math.round(d.battery * 100) + "%" : "Conectado"
                            return d.paired ? "Pareado" : "Novo"
                        }
                    }
                }

                MouseArea {
                    id: hover
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.service.activate(item.modelData)
                }
            }
        }

        PopupText {
            anchors.centerIn: parent
            visible: list.count === 0
            color: "#565f89"
            font.pixelSize: 13
            text: !root.service.available ? "Nenhum adaptador"
                : !root.service.bluetoothEnabled ? "Bluetooth desligado"
                : "Procurando dispositivos..."
        }
    }
}

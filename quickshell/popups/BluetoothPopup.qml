pragma ComponentBehavior: Bound

import Quickshell.Bluetooth
import QtQuick
import QtQuick.Layouts
import QtQuick.Shapes
import "../services"
import "../widgets"

BarPopup {
    id: root

    title: "Bluetooth"
    // Mantém a margem de 12 px que o BarPopup usa para posicionar a janela.
    implicitWidth: Math.min(420, Math.max(1, (bar?.width || 444) - 24))
    implicitHeight: Math.min(batteryNodes.length > 2 ? 640 : 528,
                            Math.max(1, (bar?.screen?.height || 1080) - (bar?.implicitHeight || 64) - 24))
    showToggle: service.available
    toggleChecked: service.bluetoothEnabled
    onToggled: service.toggleBluetooth()

    readonly property bool shouldScan: visible && service.bluetoothEnabled
    onShouldScanChanged: service.setDiscovering(shouldScan)
    readonly property var batteryNodes: service.bluetoothEnabled ? service.batteryDevices : []
    readonly property color mutedColor: Theme.muted

    // "headphones" também contém "phone". Preserva o ícone próprio dos Buds.
    function deviceIcon(device) {
        if (!device)
            return ""
        if ((device.icon || "").includes("headphone") && !/buds/i.test(device.name || ""))
            return String.fromCodePoint(0xF02CB)
        return service.glyphFor(device)
    }

    // Cada aparelho conectado que informa a bateria tem seu próprio semicírculo.
    GridView {
        id: batteries
        readonly property int columns: count > 1 && width >= 330 ? 2 : 1
        readonly property int rows: Math.ceil(count / columns)
        readonly property int visibleRows: Math.min(rows, root.implicitHeight >= 590 ? 2 : 1)

        visible: count > 0
        Layout.fillWidth: true
        Layout.preferredHeight: cellHeight * visibleRows
        cellWidth: Math.floor((width - (interactive ? 8 : 0)) / columns)
        cellHeight: Math.min(count === 1 ? 182 : 158, Math.floor(root.implicitHeight * 0.4))
        clip: true
        interactive: rows > visibleRows
        boundsBehavior: Flickable.StopAtBounds
        model: root.batteryNodes

        Rectangle {
            parent: batteries
            anchors.right: parent.right
            visible: batteries.interactive
            width: 3
            radius: 2
            height: batteries.visibleArea.heightRatio * batteries.height
            y: batteries.visibleArea.yPosition * batteries.height
            color: Theme.muted
            opacity: 0.55
        }

        delegate: Item {
            id: battery
            required property int index
            required property var modelData
            readonly property real level: Math.min(1, Math.max(0, modelData?.battery ?? 0))
            readonly property int percent: Math.round(level * 100)
            readonly property bool low: level <= 0.20
            readonly property color tint: low ? Theme.danger : Theme.accent

            width: batteries.cellWidth
            height: batteries.cellHeight

            Rectangle {
                id: card
                // Mantém o desenho do arco dentro da grade durante a rolagem.
                layer.enabled: batteries.interactive
                width: parent.width - (batteries.columns === 2 ? 5 : 0)
                height: parent.height - 8
                x: {
                    if (batteries.columns === 1) return 0
                    if (battery.index % 2 === 1) return 5
                    // Centraliza o último cartão se ele estiver sozinho na linha.
                    return battery.index === batteries.count - 1 ? parent.width - width / 2 : 0
                }
                radius: 16
                color: Theme.card

                Shape {
                    id: gauge
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.verticalCenterOffset: -15
                    width: 196
                    height: 116
                    scale: Math.max(0, Math.min(1, (card.width - 22) / width, (card.height - 48) / height))
                    preferredRendererType: Shape.CurveRenderer

                    ShapePath {
                        id: track
                        fillColor: "transparent"
                        strokeColor: Qt.rgba(root.mutedColor.r, root.mutedColor.g, root.mutedColor.b, 0.22)
                        strokeWidth: 16
                        capStyle: ShapePath.RoundCap

                        PathAngleArc {
                            id: trackArc
                            centerX: 98
                            centerY: 100
                            radiusX: 90
                            radiusY: 90
                            startAngle: 180
                            sweepAngle: 180
                        }
                    }

                    ShapePath {
                        fillColor: "transparent"
                        strokeColor: charge.sweepAngle > 0 ? battery.tint : "transparent"
                        strokeWidth: track.strokeWidth
                        capStyle: ShapePath.RoundCap

                        PathAngleArc {
                            id: charge
                            centerX: trackArc.centerX
                            centerY: trackArc.centerY
                            radiusX: trackArc.radiusX
                            radiusY: trackArc.radiusY
                            startAngle: trackArc.startAngle
                            sweepAngle: trackArc.sweepAngle * battery.level

                            Behavior on sweepAngle {
                                NumberAnimation { duration: 320; easing.type: Easing.OutCubic }
                            }
                        }
                    }

                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        y: 39 - height / 2
                        text: root.deviceIcon(battery.modelData)
                        font.family: "JetBrainsMono Nerd Font"
                        font.pixelSize: 27
                        color: battery.tint
                    }

                    Column {
                        anchors.horizontalCenter: parent.horizontalCenter
                        anchors.bottom: parent.bottom
                        spacing: -4

                        Row {
                            anchors.horizontalCenter: parent.horizontalCenter
                            spacing: 2

                            PopupText {
                                id: number
                                text: String(battery.percent)
                                font.pixelSize: 42
                                font.weight: Font.DemiBold
                            }

                            PopupText {
                                anchors.baseline: number.baseline
                                text: "%"
                                font.pixelSize: 22
                                font.weight: Font.DemiBold
                                color: battery.tint
                            }
                        }

                        PopupText {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: battery.low ? "Bateria baixa" : "Bateria"
                            font.pixelSize: 12
                            color: battery.low ? Theme.danger : Theme.muted
                        }
                    }
                }

                PopupText {
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.bottom: parent.bottom
                    anchors.bottomMargin: 12
                    width: parent.width - 24
                    horizontalAlignment: Text.AlignHCenter
                    elide: Text.ElideRight
                    textFormat: Text.PlainText
                    text: battery.modelData?.name || "Dispositivo Bluetooth"
                    font.pixelSize: 13
                    font.weight: Font.DemiBold
                }
            }
        }
    }

    RowLayout {
        visible: devices.count > 0
        Layout.fillWidth: true
        Layout.leftMargin: 4
        Layout.rightMargin: 4
        spacing: 8

        PopupText {
            Layout.fillWidth: true
            text: "Dispositivos"
            font.pixelSize: 14
            font.weight: Font.DemiBold
        }

        RowLayout {
            visible: root.shouldScan && !!root.service.adapter?.discovering
            spacing: 5
            Text {
                text: String.fromCodePoint(0xF0437)
                font.family: "JetBrainsMono Nerd Font"
                font.pixelSize: 19
                color: Theme.accent
            }
            PopupText {
                text: "Buscando"
                color: Theme.muted
                font.pixelSize: 11
            }
        }
    }

    Item {
        Layout.fillWidth: true
        Layout.fillHeight: true

        ListView {
            id: devices
            anchors.fill: parent
            clip: true
            spacing: 4
            boundsBehavior: Flickable.StopAtBounds
            model: root.service.bluetoothEnabled ? root.service.devices : []

            delegate: Rectangle {
                id: row
                required property var modelData
                readonly property bool connected: modelData?.connected ?? false
                readonly property bool connecting: modelData?.state === BluetoothDeviceState.Connecting
                readonly property bool busy: !!modelData?.pairing || connecting

                width: devices.width - (devices.contentHeight > devices.height ? 8 : 0)
                height: 54
                radius: 12
                color: connected || hover.containsMouse ? Theme.surface : "transparent"
                border.width: connected ? 1 : 0
                border.color: Theme.accent

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 10
                    anchors.rightMargin: 14
                    spacing: 10

                    Rectangle {
                        implicitWidth: 34
                        implicitHeight: 34
                        radius: 17
                        readonly property color tint: row.connected ? Theme.accent : Theme.muted
                        color: Qt.rgba(tint.r, tint.g, tint.b, 0.13)

                        Text {
                            anchors.centerIn: parent
                            text: root.deviceIcon(row.modelData)
                            font.family: "JetBrainsMono Nerd Font"
                            font.pixelSize: 22
                            color: parent.tint
                        }
                    }

                    PopupText {
                        Layout.fillWidth: true
                        Layout.minimumWidth: 0
                        text: row.modelData?.name || "Dispositivo Bluetooth"
                        textFormat: Text.PlainText
                        elide: Text.ElideRight
                        font.pixelSize: 13
                        font.weight: row.connected ? Font.DemiBold : Font.Normal
                        color: row.connected ? Theme.accent : Theme.foreground
                    }

                    PopupText {
                        font.pixelSize: 11
                        color: hover.containsMouse ? (row.connected ? Theme.danger : Theme.accent)
                            : row.connected ? Theme.success : Theme.muted
                        text: {
                            const d = row.modelData
                            if (!d) return ""
                            if (d.pairing) return "Pareando…"
                            if (row.connecting) return "Conectando…"
                            if (hover.containsMouse) {
                                if (row.connected) return "Desconectar"
                                return d.paired ? "Conectar" : "Parear"
                            }
                            if (row.connected) return "Conectado"
                            return d.paired ? "Pareado" : "Novo"
                        }
                    }
                }

                MouseArea {
                    id: hover
                    anchors.fill: parent
                    enabled: !row.busy && !!row.modelData
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.service.activate(row.modelData)
                }
            }
        }

        Rectangle {
            visible: devices.contentHeight > devices.height
            anchors.right: parent.right
            width: 3
            radius: 2
            height: devices.visibleArea.heightRatio * devices.height
            y: devices.visibleArea.yPosition * devices.height
            color: Theme.muted
            opacity: 0.55
        }

        Column {
            visible: devices.count === 0
            anchors.centerIn: parent
            spacing: 12

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: root.service.bluetoothEnabled ? String.fromCodePoint(0xF0437) : root.service.icon
                color: root.service.bluetoothEnabled ? Theme.accent : Theme.muted
                font.family: "JetBrainsMono Nerd Font"
                font.pixelSize: 48
            }

            PopupText {
                anchors.horizontalCenter: parent.horizontalCenter
                color: Theme.muted
                font.pixelSize: 13
                text: !root.service.available ? "Nenhum adaptador Bluetooth"
                    : !root.service.bluetoothEnabled ? "Bluetooth desligado"
                    : "Procurando dispositivos…"
            }
        }
    }
}

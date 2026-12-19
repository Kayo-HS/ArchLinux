pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import QtQuick.Shapes
import "../services"
import "../widgets"

BarPopup {
    id: root

    title: "Memória"
    implicitWidth: Math.min(360, Math.max(1, (bar?.width || 384) - 24))
    implicitHeight: 84 + memoryLayout.implicitHeight

    // O serviço lê /proc/meminfo de forma assíncrona.
    readonly property bool ready: (service?.totalGb ?? 0) > 0
    readonly property int usage: ready ? Math.max(0, Math.min(100, service.usage)) : 0
    readonly property real availableGb: ready ? Math.max(0, service.totalGb - service.usedGb) : 0
    readonly property color mutedColor: Theme.muted
    readonly property color ramColor: usage >= 85 ? Theme.danger : Theme.accent

    readonly property bool hasSwap: ready && service.swapTotalGb > 0
    readonly property real swapRatio: hasSwap
        ? Math.max(0, Math.min(1, service.swapUsedGb / service.swapTotalGb)) : 0

    function amount(gb) {
        if (!ready)
            return "—"
        if (gb > 0 && gb < 0.1)
            return Math.max(1, Math.round(gb * 1024)) + " MB"
        return Math.max(0, gb).toFixed(1).replace(".", ",") + " GB"
    }

    ColumnLayout {
        id: memoryLayout
        Layout.fillWidth: true
        spacing: 18

        Item {
            Layout.fillWidth: true
            Layout.topMargin: 6
            implicitWidth: gauge.width
            implicitHeight: Math.ceil(gauge.height * gauge.scale)

            Shape {
                id: gauge
                anchors.centerIn: parent
                width: 196
                height: 116
                scale: Math.min(1, parent.width / width)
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
                    strokeColor: progressArc.sweepAngle > 0 ? root.ramColor : "transparent"
                    strokeWidth: track.strokeWidth
                    capStyle: ShapePath.RoundCap

                    PathAngleArc {
                        id: progressArc
                        centerX: trackArc.centerX
                        centerY: trackArc.centerY
                        radiusX: trackArc.radiusX
                        radiusY: trackArc.radiusY
                        startAngle: trackArc.startAngle
                        sweepAngle: trackArc.sweepAngle * root.usage / 100

                        Behavior on sweepAngle {
                            NumberAnimation { duration: 320; easing.type: Easing.OutCubic }
                        }
                    }
                }

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: 39 - height / 2
                    text: String.fromCodePoint(0xF035B)
                    font.family: "JetBrainsMono Nerd Font"
                    font.pixelSize: 24
                    color: root.ramColor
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
                            text: root.ready ? String(root.usage) : "—"
                            font.pixelSize: 42
                            font.weight: Font.DemiBold
                        }

                        PopupText {
                            anchors.baseline: number.baseline
                            visible: root.ready
                            text: "%"
                            font.pixelSize: 22
                            font.weight: Font.DemiBold
                            color: root.ramColor
                        }
                    }

                    PopupText {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: root.ready ? "Uso da RAM" : "Aguardando dados"
                        font.pixelSize: 12
                        color: Theme.muted
                    }
                }
            }
        }

        Rectangle {
            Layout.fillWidth: true
            implicitHeight: 76
            radius: 16
            color: Theme.card

            RowLayout {
                anchors.fill: parent
                spacing: 0
                uniformCellSizes: true

                Repeater {
                    model: ["Em uso", "Disponível", "Total"]

                    delegate: Item {
                        id: stat
                        required property int index
                        required property string modelData
                        readonly property real gb: !root.ready ? 0
                            : index === 0 ? root.service.usedGb
                            : index === 1 ? root.availableGb : root.service.totalGb

                        Layout.fillWidth: true
                        Layout.fillHeight: true

                        Rectangle {
                            visible: stat.index > 0
                            anchors.verticalCenter: parent.verticalCenter
                            width: 1
                            height: 36
                            color: Theme.border
                        }

                        Column {
                            anchors.centerIn: parent
                            width: Math.max(0, parent.width - 12)
                            spacing: 5

                            PopupText {
                                width: parent.width
                                horizontalAlignment: Text.AlignHCenter
                                text: stat.modelData
                                color: Theme.muted
                                font.pixelSize: 12
                                fontSizeMode: Text.HorizontalFit
                                minimumPixelSize: 9
                            }

                            PopupText {
                                width: parent.width
                                horizontalAlignment: Text.AlignHCenter
                                text: root.amount(stat.gb)
                                color: stat.index === 0 ? root.ramColor : Theme.foreground
                                font.pixelSize: 16
                                font.weight: Font.DemiBold
                                fontSizeMode: Text.HorizontalFit
                                minimumPixelSize: 10
                            }
                        }
                    }
                }
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.leftMargin: 6
            Layout.rightMargin: 6
            spacing: 9

            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                Text {
                    text: String.fromCodePoint(0xF04E1)
                    color: root.hasSwap ? Theme.accent : Theme.muted
                    font.family: "JetBrainsMono Nerd Font"
                    font.pixelSize: 19
                }

                PopupText {
                    text: "Swap"
                    font.pixelSize: 13
                    font.weight: Font.DemiBold
                }

                PopupText {
                    Layout.fillWidth: true
                    Layout.minimumWidth: 0
                    horizontalAlignment: Text.AlignRight
                    text: !root.ready ? "—" : !root.hasSwap ? "Desativada"
                        : root.amount(root.service.swapUsedGb) + " de " + root.amount(root.service.swapTotalGb)
                    color: Theme.muted
                    font.pixelSize: 12
                    fontSizeMode: Text.HorizontalFit
                    minimumPixelSize: 9
                }
            }

            UsageBar {
                visible: root.hasSwap
                Layout.fillWidth: true
                value: root.swapRatio
                accent: Theme.accent
            }
        }
    }

    Item { Layout.fillHeight: true }
}

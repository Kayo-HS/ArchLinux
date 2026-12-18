pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import QtQuick.Shapes
import "../services"
import "../widgets"

BarPopup {
    id: root

    title: "CPU"
    // Reserva espaço para o título, as margens e o espaçamento do BarPopup.
    implicitHeight: 84 + cpuLayout.implicitHeight

    readonly property int total: percent(service?.usage)
    readonly property var coreUsages: service?.cores ?? []
    readonly property int coreCount: coreUsages.length
    readonly property color mutedColor: Theme.muted
    readonly property color totalColor: accentFor(total)

    function percent(usage) {
        return Math.max(0, Math.min(100, usage ?? 0))
    }

    function accentFor(usage, normal = Theme.accent) {
        return usage >= 80 ? Theme.danger : normal
    }

    ColumnLayout {
        id: cpuLayout
        Layout.fillWidth: true
        spacing: 18

        Item {
            Layout.fillWidth: true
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
                    strokeColor: progressArc.sweepAngle > 0 ? root.totalColor : "transparent"
                    strokeWidth: track.strokeWidth
                    capStyle: ShapePath.RoundCap

                    PathAngleArc {
                        id: progressArc
                        centerX: trackArc.centerX
                        centerY: trackArc.centerY
                        radiusX: trackArc.radiusX
                        radiusY: trackArc.radiusY
                        startAngle: trackArc.startAngle
                        sweepAngle: trackArc.sweepAngle * root.total / 100

                        Behavior on sweepAngle {
                            NumberAnimation { duration: 320; easing.type: Easing.OutCubic }
                        }
                    }
                }

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: 39 - height / 2
                    text: String.fromCodePoint(0xF061A)
                    font.family: "JetBrainsMono Nerd Font"
                    font.pixelSize: 24
                    color: root.totalColor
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
                            text: String(root.total)
                            font.pixelSize: 42
                            font.weight: Font.DemiBold
                        }

                        PopupText {
                            anchors.baseline: number.baseline
                            text: "%"
                            font.pixelSize: 22
                            font.weight: Font.DemiBold
                            color: root.totalColor
                        }
                    }

                    PopupText {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: "Uso total"
                        font.pixelSize: 12
                        color: Theme.muted
                    }
                }
            }
        }

        ColumnLayout {
            visible: root.coreCount > 0
            Layout.fillWidth: true
            spacing: 10

            RowLayout {
                Layout.fillWidth: true
                spacing: 10

                PopupText {
                    text: root.coreCount === 1 ? "1 CPU lógica" : root.coreCount + " CPUs lógicas"
                    font.pixelSize: 13
                    font.weight: Font.DemiBold
                }

                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: 1
                    color: Theme.muted
                    opacity: 0.18
                }
            }

            GridView {
                id: coreGrid
                readonly property int columns: width >= 210 && count > 1 ? 2 : 1
                readonly property int rows: Math.ceil(count / columns)
                readonly property int maxRows: 16
                readonly property int labelWidth: 10 + 7 * String(root.coreCount - 1).length

                Layout.fillWidth: true
                implicitWidth: 244
                implicitHeight: Math.min(rows, maxRows) * cellHeight
                cellWidth: Math.floor(width / columns)
                cellHeight: 23
                clip: true
                interactive: rows > maxRows
                boundsBehavior: Flickable.StopAtBounds
                model: root.coreCount

                Rectangle {
                    parent: coreGrid
                    visible: coreGrid.interactive
                    anchors.right: parent.right
                    width: 3
                    radius: 2
                    y: coreGrid.visibleArea.yPosition * coreGrid.height
                    height: coreGrid.visibleArea.heightRatio * coreGrid.height
                    color: Theme.muted
                    opacity: 0.5
                }

                delegate: Item {
                    id: core
                    required property int index
                    readonly property int usage: root.percent(root.coreUsages[index])
                    readonly property bool leftCell: coreGrid.columns === 2 && index % 2 === 0
                    readonly property bool rightCell: coreGrid.columns === 2 && index % 2 === 1
                    width: coreGrid.cellWidth
                    height: coreGrid.cellHeight

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: core.rightCell ? 10 : 0
                        anchors.rightMargin: core.leftCell ? 10 : (coreGrid.interactive ? 9 : 0)
                        spacing: 6

                        PopupText {
                            Layout.preferredWidth: coreGrid.labelWidth
                            text: "C" + core.index
                            color: Theme.muted
                            font.pixelSize: 11
                        }

                        UsageBar {
                            Layout.fillWidth: true
                            value: core.usage / 100
                            accent: root.accentFor(core.usage)
                        }

                        PopupText {
                            Layout.preferredWidth: 30
                            horizontalAlignment: Text.AlignRight
                            text: core.usage + "%"
                            color: root.accentFor(core.usage, Theme.muted)
                            font.pixelSize: 11
                        }
                    }
                }
            }
        }
    }
    Item { Layout.fillHeight: true }
}

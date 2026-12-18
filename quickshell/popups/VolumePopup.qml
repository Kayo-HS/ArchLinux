pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import QtQuick.Shapes
import "../services"
import "../widgets"

BarPopup {
    id: root

    title: "Volume"
    implicitHeight: 88 + volumeLayout.implicitHeight
    showToggle: true
    toggleChecked: audioReady && !service.muted
    onToggled: service.toggleMute()

    readonly property bool audioReady: service?.ready ?? false
    readonly property int level: audioReady ? service.volume : 0
    readonly property color levelColor: toggleChecked ? Theme.accent : Theme.muted
    readonly property color mutedColor: Theme.muted
    readonly property var outputNodes: service?.outputs ?? []

    // Usa os nomes que o PipeWire fornece para identificar a saída.
    function outputIcon(node) {
        const name = (node.description || "") + " " + (node.name || "")
        if (/headphone|headset|earbud|airpod|\bfones?\b/i.test(name))
            return String.fromCodePoint(0xF02CB)
        if (/bluetooth|bluez/i.test(name))
            return String.fromCodePoint(0xF00AF)
        if (/hdmi|displayport|monitor/i.test(name))
            return String.fromCodePoint(0xF0379)
        if (/usb/i.test(name))
            return String.fromCodePoint(0xF0553)
        return String.fromCodePoint(0xF04C3)
    }

    ColumnLayout {
        id: volumeLayout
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
                    strokeColor: progressArc.sweepAngle > 0 ? root.levelColor : "transparent"
                    strokeWidth: track.strokeWidth
                    capStyle: ShapePath.RoundCap

                    PathAngleArc {
                        id: progressArc
                        centerX: trackArc.centerX
                        centerY: trackArc.centerY
                        radiusX: trackArc.radiusX
                        radiusY: trackArc.radiusY
                        startAngle: trackArc.startAngle
                        sweepAngle: trackArc.sweepAngle * Math.max(0, Math.min(100, root.level)) / 100

                        Behavior on sweepAngle {
                            enabled: !dial.pressed
                            NumberAnimation { duration: 180; easing.type: Easing.OutCubic }
                        }
                    }
                }

                // O puxador acompanha a ponta do arco, inclusive durante a animação.
                Rectangle {
                    readonly property real angle: progressArc.sweepAngle * Math.PI / 180
                    visible: root.audioReady
                    width: dial.pressed || dial.overArc ? 20 : 17
                    height: width
                    radius: width / 2
                    x: trackArc.centerX - trackArc.radiusX * Math.cos(angle) - radius
                    y: trackArc.centerY - trackArc.radiusY * Math.sin(angle) - radius
                    color: Theme.background
                    border.width: 4
                    border.color: root.levelColor
                }

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: 39 - height / 2
                    text: root.service?.icon ?? ""
                    font.family: "JetBrainsMono Nerd Font"
                    font.pixelSize: 26
                    color: root.levelColor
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
                            text: root.audioReady ? String(root.level) : "—"
                            font.pixelSize: 42
                            font.weight: Font.DemiBold
                        }

                        PopupText {
                            anchors.baseline: number.baseline
                            visible: root.audioReady
                            text: "%"
                            font.pixelSize: 22
                            font.weight: Font.DemiBold
                            color: root.levelColor
                        }
                    }

                    PopupText {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: !root.audioReady ? "Sem saída" : root.service.muted ? "Silenciado" : "Volume de saída"
                        font.pixelSize: 12
                        color: Theme.muted
                    }
                }

                MouseArea {
                    id: dial
                    anchors.fill: parent
                    enabled: root.audioReady
                    hoverEnabled: true
                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                    readonly property bool overArc: containsMouse && nearArc(mouseX, mouseY)
                    cursorShape: overArc || pressed ? Qt.PointingHandCursor : Qt.ArrowCursor

                    function nearArc(x, y) {
                        const distance = Math.hypot(x - trackArc.centerX, y - trackArc.centerY)
                        return Math.abs(distance - trackArc.radiusX) <= 18
                    }

                    // Esquerda = 0%, topo = 50%, direita = 100%.
                    function adjust(x, y) {
                        const dx = x - trackArc.centerX
                        const dy = Math.max(0, trackArc.centerY - y)
                        if (Math.hypot(dx, dy) < trackArc.radiusX / 2)
                            return
                        root.service.setVolume(0.5 + Math.atan2(dx, dy) / Math.PI)
                    }

                    onPressed: mouse => {
                        if (mouse.button === Qt.RightButton)
                            return
                        if (!nearArc(mouse.x, mouse.y)) {
                            mouse.accepted = false
                            return
                        }
                        adjust(mouse.x, mouse.y)
                    }
                    onPositionChanged: mouse => {
                        if (pressedButtons & Qt.LeftButton)
                            adjust(mouse.x, mouse.y)
                    }
                    onClicked: mouse => {
                        if (mouse.button === Qt.RightButton)
                            root.service.toggleMute()
                    }
                    onWheel: wheel => {
                        if (wheel.angleDelta.y !== 0)
                            root.service.changeVolume(wheel.angleDelta.y > 0 ? 0.05 : -0.05)
                    }
                }
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 10

            RowLayout {
                Layout.fillWidth: true
                spacing: 10

                PopupText {
                    text: "Saída de áudio"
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

            ListView {
                id: outputs
                readonly property int rowHeight: 42
                readonly property int visibleRows: Math.max(1, Math.min(count, 4))

                Layout.fillWidth: true
                implicitWidth: 244
                implicitHeight: visibleRows * rowHeight + (visibleRows - 1) * spacing
                clip: true
                spacing: 4
                boundsBehavior: Flickable.StopAtBounds
                model: root.outputNodes
                currentIndex: root.outputNodes.indexOf(root.service?.sink)

                Rectangle {
                    parent: outputs
                    anchors.right: parent.right
                    visible: outputs.count > outputs.visibleRows
                    width: 3
                    radius: 2
                    y: outputs.visibleArea.yPosition * outputs.height
                    height: outputs.visibleArea.heightRatio * outputs.height
                    color: Theme.muted
                    opacity: 0.5
                }

                PopupText {
                    parent: outputs
                    anchors.centerIn: parent
                    visible: outputs.count === 0
                    text: "Nenhuma saída disponível"
                    color: Theme.muted
                    font.pixelSize: 12
                }

                delegate: Rectangle {
                    id: output
                    required property var modelData
                    readonly property bool current: root.service.sink === modelData

                    width: outputs.width - (outputs.count > outputs.visibleRows ? 9 : 0)
                    height: outputs.rowHeight
                    radius: 12
                    color: current || hover.containsMouse ? Theme.surface : "transparent"
                    border.width: current ? 1 : 0
                    border.color: Theme.accent

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 12
                        anchors.rightMargin: 12
                        spacing: 10

                        Text {
                            Layout.preferredWidth: 20
                            horizontalAlignment: Text.AlignHCenter
                            text: root.outputIcon(output.modelData)
                            font.family: "JetBrainsMono Nerd Font"
                            font.pixelSize: 21
                            color: output.current ? Theme.accent : Theme.muted
                        }

                        PopupText {
                            Layout.fillWidth: true
                            Layout.minimumWidth: 0
                            elide: Text.ElideRight
                            textFormat: Text.PlainText
                            text: output.modelData.description || output.modelData.name
                            color: output.current ? Theme.accent : Theme.text
                        }

                        Text {
                            visible: output.current
                            text: String.fromCodePoint(0xF012C)
                            font.family: "JetBrainsMono Nerd Font"
                            font.pixelSize: 20
                            color: Theme.accent
                        }
                    }

                    MouseArea {
                        id: hover
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.service.setOutput(output.modelData)
                    }
                }
            }
        }
    }

    Item { Layout.fillHeight: true }
}


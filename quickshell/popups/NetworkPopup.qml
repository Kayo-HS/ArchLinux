pragma ComponentBehavior: Bound

import Quickshell.Networking
import QtQuick
import QtQuick.Layouts
import QtQuick.Shapes
import "../services"
import "../widgets"

BarPopup {
    id: root

    title: "Wi-Fi"
    implicitWidth: Math.min(420, Math.max(1, (bar?.width || 444) - 24))
    implicitHeight: Math.min(528, Math.max(1, (bar?.screen?.height || 1080) - (bar?.implicitHeight || 64) - 24))
    showToggle: true
    toggleChecked: service.wifiEnabled
    onToggled: service.setWifi(!service.wifiEnabled)

    readonly property var pending: service.wifiEnabled ? service.pendingNetwork : null
    readonly property var currentNetwork: service.wifiEnabled ? service.activeNetwork : null
    readonly property color accentColor: Theme.accent
    readonly property color mutedColor: Theme.muted

    onVisibleChanged: {
        if (visible) {
            service.rescan()
            if (pending) Qt.callLater(focusPassword)
        } else if (passwordInput) {
            passwordInput.clear()
        }
    }
    onPendingChanged: {
        if (passwordInput) passwordInput.clear()
        if (pending) Qt.callLater(focusPassword)
    }

    function focusPassword() {
        if (visible && pending)
            passwordInput.forceActiveFocus()
    }

    function submit() {
        if (pending && !pending.stateChanging && passwordInput.text.length > 0) {
            service.submitPassword(passwordInput.text)
            passwordInput.clear()
        }
    }

    function strength(network) {
        return Math.round(100 * Math.max(0, Math.min(1, network?.signalStrength ?? 0)))
    }

    // A rede conectada fica fixa acima das demais.
    Rectangle {
        id: connection
        visible: !root.pending && !!root.currentNetwork
        Layout.fillWidth: true
        implicitHeight: 108
        radius: 16
        color: Theme.card

        readonly property int percent: Math.max(0, Math.min(100, root.service.signalStrength))
        readonly property bool compact: width < 330

        RowLayout {
            anchors.fill: parent
            anchors.margins: connection.compact ? 12 : 16
            spacing: connection.compact ? 8 : 14

            Rectangle {
                visible: !connection.compact
                implicitWidth: 52
                implicitHeight: 52
                radius: 26
                color: Qt.rgba(root.accentColor.r, root.accentColor.g, root.accentColor.b, 0.14)

                Text {
                    anchors.centerIn: parent
                    text: String.fromCodePoint(0xF05A9)
                    font.family: "JetBrainsMono Nerd Font"
                    font.pixelSize: 30
                    color: Theme.accent
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                Layout.minimumWidth: 0
                spacing: 5

                PopupText {
                    Layout.fillWidth: true
                    Layout.minimumWidth: 0
                    text: root.service.ssid || "Wi-Fi"
                    textFormat: Text.PlainText
                    wrapMode: Text.Wrap
                    maximumLineCount: 2
                    elide: Text.ElideRight
                    font.pixelSize: 17
                    font.bold: true
                    color: Theme.foreground
                }

                RowLayout {
                    spacing: 6
                    Rectangle {
                        implicitWidth: 7
                        implicitHeight: 7
                        radius: 4
                        color: Theme.success
                    }
                    PopupText {
                        text: "Conectado"
                        color: Theme.success
                        font.pixelSize: 12
                    }
                    Text {
                        visible: root.currentNetwork?.security !== WifiSecurityType.Open
                        text: String.fromCodePoint(0xF033E)
                        font.family: "JetBrainsMono Nerd Font"
                        font.pixelSize: 15
                        color: Theme.muted
                    }
                }
            }

            Item {
                implicitWidth: 108
                implicitHeight: 72

                Shape {
                    anchors.fill: parent
                    preferredRendererType: Shape.CurveRenderer

                    ShapePath {
                        id: track
                        fillColor: "transparent"
                        strokeWidth: 9
                        strokeColor: Qt.rgba(root.mutedColor.r, root.mutedColor.g, root.mutedColor.b, 0.22)
                        capStyle: ShapePath.RoundCap

                        PathAngleArc {
                            id: trackArc
                            centerX: 54
                            centerY: 54
                            radiusX: 49
                            radiusY: 49
                            startAngle: 180
                            sweepAngle: 180
                        }
                    }

                    ShapePath {
                        fillColor: "transparent"
                        strokeWidth: track.strokeWidth
                        strokeColor: signalArc.sweepAngle > 0 ? Theme.accent : "transparent"
                        capStyle: ShapePath.RoundCap

                        PathAngleArc {
                            id: signalArc
                            centerX: trackArc.centerX
                            centerY: trackArc.centerY
                            radiusX: trackArc.radiusX
                            radiusY: trackArc.radiusY
                            startAngle: trackArc.startAngle
                            sweepAngle: trackArc.sweepAngle * connection.percent / 100
                            Behavior on sweepAngle {
                                NumberAnimation { duration: 250; easing.type: Easing.OutCubic }
                            }
                        }
                    }
                }

                Column {
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.bottom: parent.bottom
                    spacing: -1

                    PopupText {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: connection.percent + "%"
                        font.pixelSize: 22
                        font.bold: true
                        color: Theme.accent
                    }
                    PopupText {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: "Sinal"
                        font.pixelSize: 11
                        color: Theme.muted
                    }
                }
            }
        }
    }

    RowLayout {
        visible: !root.pending && root.service.wifiEnabled && (list.count > 0 || !!root.currentNetwork)
        Layout.fillWidth: true
        Layout.leftMargin: 4
        Layout.rightMargin: 4
        Layout.topMargin: 4
        spacing: 6

        PopupText {
            Layout.fillWidth: true
            text: "Redes disponíveis"
            font.pixelSize: 14
            font.bold: true
            elide: Text.ElideRight
        }

        Text {
            visible: root.service.scanning
            text: String.fromCodePoint(0xF0437)
            color: Theme.accent
            font.family: "JetBrainsMono Nerd Font"
            font.pixelSize: 19
        }
        PopupText {
            visible: root.service.scanning
            text: "Busca ativa"
            color: Theme.muted
            font.pixelSize: 11
        }
    }

    PopupText {
        Layout.fillWidth: true
        Layout.minimumWidth: 0
        visible: !root.pending && root.service.wifiEnabled && text.length > 0
        text: root.service.connectionError || ""
        textFormat: Text.PlainText
        color: Theme.danger
        font.pixelSize: 12
        wrapMode: Text.Wrap
    }

    Item {
        visible: !root.pending
        Layout.fillWidth: true
        Layout.fillHeight: true

        ListView {
            id: list
            anchors.fill: parent
            clip: true
            spacing: 4
            boundsBehavior: Flickable.StopAtBounds
            model: {
                if (!root.service.wifiEnabled || !root.service.networks) return []
                return root.service.networks.values.filter(network => network && !network.connected)
            }

            delegate: Rectangle {
                id: networkItem
                required property var modelData
                readonly property int percent: root.strength(modelData)
                readonly property bool secured: modelData?.security !== WifiSecurityType.Open
                readonly property bool busy: modelData?.stateChanging ?? false
                readonly property bool highlighted: busy || hoverArea.containsMouse

                width: list.width - (list.contentHeight > list.height ? 8 : 0)
                height: 56
                radius: 12
                color: highlighted ? Theme.surface : "transparent"

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 10
                    anchors.rightMargin: 14
                    spacing: 12

                    Rectangle {
                        implicitWidth: 36
                        implicitHeight: 36
                        radius: 18
                        color: Theme.card

                        Text {
                            anchors.centerIn: parent
                            text: root.service.signalIcon(networkItem.percent)
                            color: Theme.accent
                            font.pixelSize: 21
                            font.family: "JetBrainsMono Nerd Font"
                        }
                    }

                    PopupText {
                        Layout.fillWidth: true
                        Layout.minimumWidth: 0
                        text: networkItem.modelData?.name || "Rede oculta"
                        textFormat: Text.PlainText
                        elide: Text.ElideRight
                        font.pixelSize: 13
                        color: networkItem.highlighted ? Theme.accent : Theme.foreground
                    }

                    PopupText {
                        text: networkItem.busy ? "Aguarde…" : networkItem.percent + "%"
                        color: networkItem.busy ? Theme.accent : Theme.muted
                        font.pixelSize: 12
                    }

                    Text {
                        Layout.preferredWidth: 18
                        horizontalAlignment: Text.AlignHCenter
                        text: String.fromCodePoint(networkItem.secured ? 0xF033E : 0xF0FC7)
                        color: Theme.muted
                        font.family: "JetBrainsMono Nerd Font"
                        font.pixelSize: 17
                    }
                }

                MouseArea {
                    id: hoverArea
                    anchors.fill: parent
                    enabled: !!networkItem.modelData && !networkItem.modelData.connected && !networkItem.busy
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.service.connectTo(networkItem.modelData)
                }
            }
        }

        Rectangle {
            visible: list.contentHeight > list.height
            anchors.right: parent.right
            width: 3
            radius: 2
            y: list.visibleArea.yPosition * list.height
            height: list.visibleArea.heightRatio * list.height
            color: Theme.muted
            opacity: 0.55
        }

        Column {
            visible: list.count === 0
            anchors.centerIn: parent
            spacing: 10

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: String.fromCodePoint(!root.service.wifiEnabled ? 0xF05AA
                    : root.service.scanning ? 0xF0437 : 0xF092F)
                font.family: "JetBrainsMono Nerd Font"
                font.pixelSize: 42
                color: root.service.wifiEnabled && root.service.scanning ? Theme.accent : Theme.muted
            }

            PopupText {
                anchors.horizontalCenter: parent.horizontalCenter
                color: Theme.muted
                font.pixelSize: 13
                text: !root.service.wifiEnabled ? "Wi-Fi desligado"
                    : !root.service.wifiDevice ? "Adaptador Wi-Fi indisponível"
                    : root.currentNetwork ? "Nenhuma outra rede encontrada"
                    : root.service.scanning ? "Procurando redes…"
                    : "Nenhuma rede encontrada"
            }
        }
    }

    // O serviço continua responsável pela autenticação.
    Flickable {
        id: auth
        visible: !!root.pending
        Layout.fillWidth: true
        Layout.fillHeight: true
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        contentWidth: width
        contentHeight: Math.max(height, form.implicitHeight + 24)
        onVisibleChanged: if (visible) contentY = 0

        ColumnLayout {
            id: form
            x: 12
            y: Math.max(12, (auth.height - implicitHeight) / 2)
            width: auth.width - 24
            spacing: 14

            Rectangle {
                visible: auth.height >= 370
                Layout.alignment: Qt.AlignHCenter
                implicitWidth: 66
                implicitHeight: 66
                radius: 33
                color: Qt.rgba(root.accentColor.r, root.accentColor.g, root.accentColor.b, 0.13)
                Text {
                    anchors.centerIn: parent
                    text: String.fromCodePoint(0xF16BF)
                    color: Theme.accent
                    font.family: "JetBrainsMono Nerd Font"
                    font.pixelSize: 36
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                Layout.bottomMargin: 8
                spacing: 6

                PopupText {
                    Layout.fillWidth: true
                    Layout.minimumWidth: 0
                    text: root.pending?.name || ""
                    textFormat: Text.PlainText
                    horizontalAlignment: Text.AlignHCenter
                    elide: Text.ElideRight
                    font.pixelSize: 18
                    font.bold: true
                }
                PopupText {
                    Layout.fillWidth: true
                    text: "Digite a senha da rede Wi-Fi."
                    horizontalAlignment: Text.AlignHCenter
                    wrapMode: Text.WordWrap
                    font.pixelSize: 12
                    color: Theme.muted
                }
            }

            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 48
                radius: 12
                color: Theme.surface
                border.width: 1
                border.color: passwordInput.activeFocus ? Theme.accent : Theme.border

                Text {
                    id: padlock
                    anchors.left: parent.left
                    anchors.leftMargin: 14
                    anchors.verticalCenter: parent.verticalCenter
                    text: String.fromCodePoint(0xF0341)
                    color: Theme.muted
                    font.family: "JetBrainsMono Nerd Font"
                    font.pixelSize: 21
                }

                TextInput {
                    id: passwordInput
                    anchors.left: padlock.right
                    anchors.leftMargin: 10
                    anchors.right: parent.right
                    anchors.rightMargin: 12
                    anchors.verticalCenter: parent.verticalCenter
                    height: parent.height
                    verticalAlignment: TextInput.AlignVCenter
                    color: Theme.foreground
                    font.family: "JetBrainsMono Nerd Font"
                    font.pixelSize: 14
                    echoMode: TextInput.Password
                    passwordCharacter: "●"
                    clip: true
                    onAccepted: root.submit()
                }

                PopupText {
                    anchors.left: passwordInput.left
                    anchors.verticalCenter: parent.verticalCenter
                    visible: passwordInput.length === 0
                    text: "Senha"
                    color: Theme.muted
                    font.pixelSize: 13
                }
            }

            // Uma mensagem longa pode rolar sem deslocar os botões.
            Flickable {
                id: errorArea
                Layout.fillWidth: true
                Layout.preferredHeight: Math.min(errorText.implicitHeight, 64)
                visible: errorText.text.length > 0
                clip: true
                contentWidth: width
                contentHeight: errorText.implicitHeight
                interactive: contentHeight > height
                boundsBehavior: Flickable.StopAtBounds

                PopupText {
                    id: errorText
                    width: Math.max(0, errorArea.width - 10)
                    text: root.service.connectionError || ""
                    textFormat: Text.PlainText
                    color: Theme.danger
                    font.pixelSize: 12
                    wrapMode: Text.Wrap
                    onTextChanged: errorArea.contentY = 0
                }

                Rectangle {
                    parent: errorArea
                    anchors.right: parent.right
                    visible: errorArea.interactive
                    width: 3
                    radius: 2
                    y: errorArea.visibleArea.yPosition * errorArea.height
                    height: errorArea.visibleArea.heightRatio * errorArea.height
                    color: Theme.muted
                    opacity: 0.55
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 10

                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: 42
                    radius: 12
                    color: cancelMouse.containsMouse ? Theme.border : Theme.surface

                    PopupText {
                        anchors.centerIn: parent
                        text: "Cancelar"
                        font.pixelSize: 13
                    }

                    MouseArea {
                        id: cancelMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            root.service.cancelPassword()
                            passwordInput.clear()
                        }
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: 42
                    radius: 12
                    color: Theme.accent
                    opacity: connectMouse.enabled ? 1 : 0.5

                    PopupText {
                        anchors.centerIn: parent
                        text: "Conectar"
                        font.pixelSize: 13
                        font.bold: true
                        color: Theme.background
                    }

                    MouseArea {
                        id: connectMouse
                        anchors.fill: parent
                        enabled: passwordInput.length > 0 && !root.pending?.stateChanging
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.submit()
                    }
                }
            }
        }
    }
}

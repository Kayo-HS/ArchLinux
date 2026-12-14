import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Notifications
import QtQuick
import QtQuick.Layouts
import "../services"

// Cartões no canto superior direito, logo abaixo da barra
PanelWindow {
    id: root

    required property var service

    // Texto padrão dos cartões
    component Label: Text {
        color: Theme.text
        font.pixelSize: 12
        font.family: "JetBrainsMono Nerd Font"
    }

    visible: service.list.values.length > 0

    anchors {
        top: true
        right: true
    }
    margins {
        top: 6
        right: 12
    }

    WlrLayershell.layer: WlrLayer.Overlay
    exclusiveZone: 0
    implicitWidth: 340
    implicitHeight: Math.max(1, column.implicitHeight)
    color: "transparent"

    Column {
        id: column

        width: parent.width
        spacing: 8

        Repeater {
            model: root.service.list

            delegate: Rectangle {
                id: card

                required property var modelData

                readonly property bool critical:
                    modelData.urgency === NotificationUrgency.Critical
                readonly property bool agenda: modelData.appName === "Agenda"

                width: column.width
                implicitHeight: content.implicitHeight + 24
                radius: 10
                color: Theme.background
                border.width: 1
                border.color: critical ? Theme.danger : agenda ? Theme.accent : Theme.border

                // Lembretes e avisos críticos ficam até você clicar.
                // Com o mouse em cima, o tempo não corre.
                Timer {
                    interval: card.modelData.urgency === NotificationUrgency.Low ? 4000 : 6000
                    running: !card.critical && !card.agenda && !area.containsMouse
                    onTriggered: card.modelData.expire()
                }

                MouseArea {
                    id: area

                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor

                    // Clique fecha (e executa a ação padrão, se houver)
                    onClicked: {
                        const open = card.modelData.actions.find(a => a.identifier === "default")

                        if (open)
                            open.invoke()
                        else
                            card.modelData.dismiss()
                    }
                }

                RowLayout {
                    id: content

                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.margins: 12
                    spacing: 12

                    Label {
                        Layout.alignment: Qt.AlignTop
                        text: String.fromCodePoint(card.agenda ? 0xF00ED : 0xF009A)
                        color: card.critical ? Theme.danger : Theme.accent
                        font.pixelSize: 22
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 4

                        Label {
                            Layout.fillWidth: true
                            text: card.modelData.summary
                            textFormat: Text.PlainText
                            color: Theme.foreground
                            font.pixelSize: 13
                            font.bold: true
                            elide: Text.ElideRight
                        }

                        Label {
                            Layout.fillWidth: true
                            visible: text !== ""
                            text: card.modelData.body
                            textFormat: Text.PlainText
                            wrapMode: Text.Wrap
                            maximumLineCount: 4
                            elide: Text.ElideRight
                        }
                    }
                }
            }
        }
    }
}

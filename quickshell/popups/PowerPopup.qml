import QtQuick
import QtQuick.Layouts
import "../services"
import "../widgets"

BarPopup {
    id: root

    title: "Energia"
    implicitWidth: 360
    implicitHeight: 66 + service.visibleActions.length * 44

    // Fechou o popup: cancela qualquer confirmação pendente
    onOpenChanged: if (!open) service.cancel()

    ColumnLayout {
        Layout.fillWidth: true
        spacing: 4

        Repeater {
            model: root.service.visibleActions

            delegate: Rectangle {
                id: row

                required property var modelData

                readonly property bool armed: root.service.pending === modelData.id
                readonly property color tint: modelData.danger ? Theme.danger : Theme.accent

                Layout.fillWidth: true
                implicitHeight: 40
                radius: 10

                color: armed
                    ? Qt.alpha(Theme.danger, 0.25)
                    : area.containsMouse
                        ? Qt.alpha(tint, 0.18)
                        : "transparent"

                border.width: armed ? 1 : 0
                border.color: Theme.danger

                Behavior on color { ColorAnimation { duration: 140 } }

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 12
                    anchors.rightMargin: 12
                    spacing: 12

                    Text {
                        text: String.fromCodePoint(row.modelData.icon)
                        color: (row.armed || area.containsMouse) ? row.tint : Theme.foreground
                        font.pixelSize: 19
                        font.family: "JetBrainsMono Nerd Font"

                        Behavior on color { ColorAnimation { duration: 140 } }
                    }

                    PopupText {
                        Layout.fillWidth: true
                        text: row.modelData.label
                    }

                    PopupText {
                        visible: row.armed
                        text: "Confirmar?"
                        color: Theme.danger
                        font.pixelSize: 11
                    }
                }

                MouseArea {
                    id: area

                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor

                    onClicked: {
                        // Executou: fecha o popup. Pediu confirmação: continua aberto
                        if (root.service.request(row.modelData))
                            root.open = false
                    }
                }
            }
        }
    }

    Item { Layout.fillHeight: true }
}

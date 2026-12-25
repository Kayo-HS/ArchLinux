import QtQuick
import QtQuick.Layouts
import "../services"
import "../widgets"

BarPopup {
    id: root

    title: "Energia"

    implicitWidth: 360
    implicitHeight: 74 + service.visibleActions.length * 62

    onOpenChanged: {
        if (!open)
            service.cancel()
    }

    ColumnLayout {
        Layout.fillWidth: true
        spacing: 8

        Repeater {
            model: root.service.visibleActions

            delegate: Rectangle {
                id: row

                required property var modelData

                readonly property bool armed:
                    root.service.pending === modelData.id

                readonly property bool hovered:
                    area.containsMouse

                readonly property color tint:
                    (armed || modelData.danger)
                        ? Theme.danger
                        : Theme.accent

                Layout.fillWidth: true
                implicitHeight: 54

                radius: 16

                color: armed
                    ? Qt.alpha(Theme.danger, 0.18)
                    : hovered
                        ? Qt.alpha(tint, 0.14)
                        : Qt.alpha(Theme.foreground, 0.045)

                border.width: 1

                border.color: armed
                    ? Qt.alpha(Theme.danger, 0.65)
                    : hovered
                        ? Qt.alpha(tint, 0.25)
                        : Qt.alpha(Theme.foreground, 0.05)

                scale: area.pressed ? 0.975 : 1.0

                Behavior on scale {
                    NumberAnimation {
                        duration: 120
                        easing.type: Easing.OutCubic
                    }
                }

                Behavior on color {
                    ColorAnimation { duration: 180 }
                }

                Behavior on border.color {
                    ColorAnimation { duration: 180 }
                }

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 10
                    anchors.rightMargin: 16

                    spacing: 14

                    // Círculo do ícone
                    Rectangle {
                        Layout.preferredWidth: 36
                        Layout.preferredHeight: 36

                        radius: 18

                        color: row.armed || row.hovered
                            ? row.tint
                            : Qt.alpha(row.tint, 0.14)

                        scale: row.hovered ? 1.08 : 1.0

                        Behavior on color {
                            ColorAnimation { duration: 180 }
                        }

                        Behavior on scale {
                            NumberAnimation {
                                duration: 220
                                easing.type: Easing.OutBack
                            }
                        }

                        Text {
                            anchors.centerIn: parent

                            text: row.armed
                                ? String.fromCodePoint(0xf071)
                                : String.fromCodePoint(row.modelData.icon)

                            font.family: "JetBrainsMono Nerd Font"
                            font.pixelSize: 18

                            color: row.hovered || row.armed
                                ? Theme.background
                                : row.tint

                            Behavior on color {
                                ColorAnimation { duration: 180 }
                            }
                        }
                    }

                    // Nome da ação
                    PopupText {
                        Layout.fillWidth: true

                        text: row.modelData.label

                        font.pixelSize: 14
                        font.weight: Font.Medium

                        color: row.armed || row.hovered
                            ? row.tint
                            : Theme.foreground

                        transform: Translate {
                            x: row.hovered ? 4 : 0

                            Behavior on x {
                                NumberAnimation {
                                    duration: 200
                                    easing.type: Easing.OutCubic
                                }
                            }
                        }

                        Behavior on color {
                            ColorAnimation { duration: 180 }
                        }
                    }

                    // Indicador de interação
                    Text {
                        visible: !row.armed

                        text: String.fromCodePoint(0xf105)

                        font.family: "JetBrainsMono Nerd Font"
                        font.pixelSize: 16

                        color: row.hovered
                            ? row.tint
                            : Theme.foreground

                        opacity: row.hovered ? 1 : 0.25

                        Behavior on opacity {
                            NumberAnimation { duration: 180 }
                        }

                        Behavior on color {
                            ColorAnimation { duration: 180 }
                        }
                    }

                    // Confirmação
                    Rectangle {
                        visible: row.armed

                        implicitWidth: 88
                        implicitHeight: 26

                        radius: 13

                        color: Qt.alpha(Theme.danger, 0.20)

                        border.width: 1
                        border.color: Qt.alpha(Theme.danger, 0.35)

                        PopupText {
                            anchors.centerIn: parent

                            text: "Confirmar?"

                            color: Theme.danger

                            font.pixelSize: 11
                            font.weight: Font.DemiBold
                        }
                    }
                }

                MouseArea {
                    id: area

                    anchors.fill: parent

                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor

                    onClicked: {
                        if (root.service.request(row.modelData))
                            root.open = false
                    }
                }
            }
        }
    }

    Item {
        Layout.fillHeight: true
    }
}
import Quickshell
import QtQuick
import "../services"
import "../widgets"
import QtQuick.Layouts

// Base dos popups: mesma moldura, cabeçalho e posição do NetworkPopup
PopupWindow {
    id: root

    required property var service
    required property var bar


    property bool open: false

    property string title: ""
    property bool showToggle: false
    property bool toggleChecked: false
    signal toggled()

    default property alias content: body.data

    grabFocus: true
    anchor.window: bar
    anchor.rect.x: bar.width - implicitWidth - 12
    anchor.rect.y: bar.implicitHeight + 6
    implicitWidth: 320
    color: "transparent"
    visible: open

    // Se o popup for fechado clicando fora, mantém "open" sincronizado
    onVisibleChanged: if (!visible) open = false

    Rectangle {
        anchors.fill: parent
        radius: 10
        color: Theme.background
        border.width: 1
        border.color: Theme.border

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 12
            spacing: 10

            RowLayout {
                Layout.fillWidth: true

                Text {
                    Layout.fillWidth: true
                    text: root.title
                    color: Theme.foreground
                    font.pixelSize: 15
                    font.bold: true
                    font.family: "JetBrainsMono Nerd Font"
                }

                Rectangle {
                    id: toggle
                    visible: root.showToggle
                    implicitWidth: 40
                    implicitHeight: 20
                    radius: 10
                    color: root.toggleChecked ? Theme.accent : Theme.border

                    Rectangle {
                        width: 16
                        height: 16
                        radius: 8
                        y: 2
                        x: root.toggleChecked ? toggle.width - width - 2 : 2
                        color: Theme.foreground

                        Behavior on x { NumberAnimation { duration: 150 } }
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.toggled()
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 1
                color: Theme.border
            }

            ColumnLayout {
                id: body
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 10
            }
        }
    }
}

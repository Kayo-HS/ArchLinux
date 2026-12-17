import QtQuick
import "../services"

// Pílula ao lado dos workspaces
Rectangle {
    id: root

    required property var service
    signal clicked()

    visible: service.available

    implicitWidth: row.implicitWidth + 28
    implicitHeight: 32
    radius: height / 2
    color: area.containsMouse ? Theme.border : Theme.surface
    border.width: 1
    border.color: Theme.border

    Row {
        id: row
        anchors.centerIn: parent
        spacing: 8

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: String.fromCodePoint(root.service.playing ? 0xF075A : 0xF03E4)
            // Com o app fechado, o ícone fica apagado
            color: root.service.live ? Theme.accent : Theme.muted
            font.pixelSize: 18
            font.family: "JetBrainsMono Nerd Font"

            Behavior on color {
                ColorAnimation { duration: 200 }
            }
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            width: Math.min(implicitWidth, 180)
            elide: Text.ElideRight
            textFormat: Text.PlainText
            text: root.service.title
            color: root.service.playing ? Theme.text : Theme.muted
            font.pixelSize: 18
            font.family: "JetBrainsMono Nerd Font"
            font.bold: true
        }
    }

    // Clique esquerdo abre o player; o do meio dá play/pause (ou abre o app);
    // o scroll troca de música
    MouseArea {
        id: area

        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.LeftButton | Qt.MiddleButton

        onClicked: mouse => {
            if (mouse.button === Qt.MiddleButton)
                root.service.toggle()
            else
                root.clicked()
        }

        onWheel: wheel => {
            if (wheel.angleDelta.y > 0)
                root.service.next()
            else if (wheel.angleDelta.y < 0)
                root.service.previous()
        }
    }
}

import QtQuick
import "../services"

Item {
    id: root

    required property var service
    signal clicked()

    implicitWidth: icon.implicitWidth
    implicitHeight: icon.implicitHeight

    Text {
        id: icon

        text: root.service.icon

        // Desligado: apagado | ligado: neutro | conectado: azul
        color: {
            if (!root.service.bluetoothEnabled)
                return Theme.muted

            if (root.service.connected)
                return Theme.accent

            return Theme.accent
        }

        font.pixelSize: 30
        font.family: "JetBrainsMono Nerd Font"
    }

    MouseArea {
        anchors.fill: parent

        cursorShape: Qt.PointingHandCursor

        onClicked: root.clicked()
    }
}

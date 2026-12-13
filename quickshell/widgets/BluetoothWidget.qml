import QtQuick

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
                return "#565f89"

            if (root.service.connected)
                return "#7aa2f7"

            return "#a9b1d6"
        }

        font.pixelSize: 16
        font.family: "JetBrainsMono Nerd Font"
    }

    MouseArea {
        anchors.fill: parent

        cursorShape: Qt.PointingHandCursor

        onClicked: root.clicked()
    }
}

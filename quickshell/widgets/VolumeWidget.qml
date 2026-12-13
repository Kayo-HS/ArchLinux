import QtQuick
import "../services"
import QtQuick.Layouts

Item {
    id: root

    required property var service
    signal clicked()

    implicitWidth: row.implicitWidth
    implicitHeight: row.implicitHeight

    RowLayout {
        id: row

        spacing: 6

        Text {
            text: root.service.icon

            color: root.service.muted
                ? Theme.muted
                : Theme.accent

            font.pixelSize: 30
            font.family: "JetBrainsMono Nerd Font"
        }

        Text {
            // Largura mínima pra barra não ficar "pulando" entre 9% e 100%
            Layout.minimumWidth: 32
            horizontalAlignment: Text.AlignRight

            text: root.service.volume + "%"

            color: root.service.muted
                ? Theme.muted
                : Theme.accent

            font.pixelSize: 16
            font.family: "JetBrainsMono Nerd Font"
        }
    }

    MouseArea {
        anchors.fill: parent

        cursorShape: Qt.PointingHandCursor

        acceptedButtons: Qt.LeftButton | Qt.RightButton

        // Esquerdo: abre o popup | direito: muta/desmuta
        onClicked: (mouse) => {
            if (mouse.button === Qt.RightButton)
                root.service.toggleMute()
            else
                root.clicked()
        }

        // Scroll: sobe/desce 5% do volume
        onWheel: (wheel) => {
            root.service.changeVolume(
                wheel.angleDelta.y > 0 ? 0.05 : -0.05
            )
        }
    }
}

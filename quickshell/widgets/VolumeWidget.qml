import QtQuick
import QtQuick.Layouts

Item {
    id: root

    required property var service

    implicitWidth: row.implicitWidth
    implicitHeight: row.implicitHeight

    RowLayout {
        id: row

        spacing: 6

        Text {
            text: root.service.icon

            color: root.service.muted
                ? "#565f89"
                : "#7aa2f7"

            font.pixelSize: 16
            font.family: "JetBrainsMono Nerd Font"
        }

        Text {
            // Largura mínima pra barra não ficar "pulando" entre 9% e 100%
            Layout.minimumWidth: 32
            horizontalAlignment: Text.AlignRight

            text: root.service.volume + "%"

            color: root.service.muted
                ? "#565f89"
                : "#a9b1d6"

            font.pixelSize: 13
            font.family: "JetBrainsMono Nerd Font"
        }
    }

    MouseArea {
        anchors.fill: parent

        cursorShape: Qt.PointingHandCursor

        // Clique: muta/desmuta
        onClicked: root.service.toggleMute()

        // Scroll: sobe/desce 5% do volume
        onWheel: (wheel) => {
            root.service.changeVolume(
                wheel.angleDelta.y > 0 ? 0.05 : -0.05
            )
        }
    }
}

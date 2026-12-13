import QtQuick
import "../services"
import QtQuick.Layouts

Item {
    id: root

    required property var service
    signal clicked()

    // Fica vermelho quando a memória está quase cheia
    readonly property color accent:
        service.usage >= 85 ? Theme.danger : Theme.accent

    implicitWidth: row.implicitWidth
    implicitHeight: row.implicitHeight

    RowLayout {
        id: row

        spacing: 6

        Text {
            text: String.fromCodePoint(0xF035B)

            color: root.accent

            font.pixelSize: 30
            font.family: "JetBrainsMono Nerd Font"
        }

        Text {
            Layout.minimumWidth: 32
            horizontalAlignment: Text.AlignRight

            text: root.service.usage + "%"

            color: Theme.accent

            font.pixelSize: 16
            font.family: "JetBrainsMono Nerd Font"
        }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}

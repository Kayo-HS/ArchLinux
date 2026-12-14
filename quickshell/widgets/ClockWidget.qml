import QtQuick
import "../services"
//Rectangle permite criar um fundo para o relogio
Rectangle {
    id: root

    required property string time
    signal clicked()

    
    //implicitWidth e implicitHeight: calculam o tamanho preferencial com base no texto
    implicitWidth: clockText.implicitWidth + 36
    implicitHeight: clockText.implicitHeight + 18

    radius: 99
    color: Theme.surface

    border.width: 1
    border.color: Theme.border

    Text {
        id: clockText

        anchors.centerIn: parent

        text: root.time

        color: Theme.accent

        font.pixelSize: 25
        font.family: "JetBrainsMono Nerd Font"
        font.bold: true
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}

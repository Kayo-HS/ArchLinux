import QtQuick
//Rectangle permite criar um fundo para o relogio
Rectangle {
    id: root

    required property string time
    //implicitWidth e implicitHeight: calculam o tamanho preferencial com base no texto
    implicitWidth: clockText.implicitWidth + 24
    implicitHeight: clockText.implicitHeight + 12

    radius: 8
    color: "#24283b"

    border.width: 1
    border.color: "#414868"

    Text {
        id: clockText

        anchors.centerIn: parent

        text: root.time

        color: "#c0caf5"
        font.pixelSize: 15
        font.family: "JetBrainsMono Nerd Font"
        font.bold: true
    }
}

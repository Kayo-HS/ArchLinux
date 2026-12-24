import QtQuick
import "../services"

// Botão de energia da barra (só o ícone)
Item {
    id: root

    required property var service

    // true enquanto o popup de energia estiver aberto (a Bar informa)
    property bool active: false

    signal clicked()

    implicitWidth: icon.implicitWidth
    implicitHeight: icon.implicitHeight

    Text {
        id: icon

        anchors.centerIn: parent

        text: String.fromCodePoint(0xF0425)
        font.pixelSize: 30
        font.family: "JetBrainsMono Nerd Font"

        color: area.containsMouse || root.active
            ? Theme.danger
            : Theme.foreground

        scale: area.pressed ? 0.88 : area.containsMouse ? 1.1 : 1

        Behavior on color { ColorAnimation { duration: 150 } }
        Behavior on scale { NumberAnimation { duration: 120; easing.type: Easing.OutQuad } }
    }

    MouseArea {
        id: area

        anchors.fill: parent
        anchors.margins: -6
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor

        onClicked: root.clicked()
    }
}

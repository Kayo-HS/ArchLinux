import QtQuick

// Ícone de rede da barra. Não sabe nada de nmcli:
// só mostra o que o service manda e avisa quando foi clicado.
Item {
    id: root

    required property var service
    signal clicked()

    // Sem isso o Item fica com tamanho 0x0 e o MouseArea nunca recebe clique
    implicitWidth: icon.implicitWidth
    implicitHeight: icon.implicitHeight

    Text {
        id: icon

        text: root.service.icon
        color: root.service.currentSsid !== "" ? "#7aa2f7" : "#565f89"
        font.pixelSize: 14
        font.family: "JetBrainsMono Nerd Font"
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor

        onClicked: root.clicked()
    }
}

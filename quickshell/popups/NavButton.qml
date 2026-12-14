import QtQuick
import "../services"

// Botão pequeno da navegação do calendário
Rectangle {
    id: btn

    property string label: ""
    property int fontSize: 13

    signal clicked()

    implicitWidth: 32
    implicitHeight: 28
    radius: 7
    color: area.containsMouse ? Theme.border : Theme.surface

    PopupText {
        anchors.centerIn: parent
        text: btn.label
        font.pixelSize: btn.fontSize
    }

    MouseArea {
        id: area

        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: btn.clicked()
    }
}

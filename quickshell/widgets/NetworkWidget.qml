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

        color: root.service.connected
            ? Theme.accent
            : Theme.muted

        font.pixelSize: 30
        font.family: "JetBrainsMono Nerd Font"

        
    }



    MouseArea {
        anchors.fill: parent

        cursorShape: Qt.PointingHandCursor

        onClicked: root.clicked()
    }
}


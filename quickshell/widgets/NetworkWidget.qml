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

        color: root.service.connected
            ? "#7aa2f7"
            : "#565f89"

        font.pixelSize: 16
        font.family: "JetBrainsMono Nerd Font"
    }

    MouseArea {
        anchors.fill: parent

        cursorShape: Qt.PointingHandCursor

        onClicked: root.clicked()
    }
}


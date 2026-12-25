import QtQuick
import "../services"

Column {
    id: root
    required property var service
    spacing: 6
    property date today: new Date()
    Connections {
        target: root.service
        function onTimeChanged() {
            const now = new Date()
            if (now.toDateString() !== root.today.toDateString()) root.today = now
        }
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        text: root.today.toLocaleDateString(Qt.locale("pt_BR"), "dddd, d 'de' MMMM").toUpperCase()
        color: Theme.foreground
        font.family: "JetBrainsMono Nerd Font"
        font.letterSpacing: 2
        font.pixelSize: 15
    }
    Row {
        anchors.horizontalCenter: parent.horizontalCenter
        Repeater {
            model: 5

            Text {
                required property int index

                text: index % 2 === 1
                    ? ":"
                    : root.service.time.slice(
                        (index / 2) * 3,
                        (index / 2) * 3 + 2
                    )

                color: index % 2 === 1
                    ? Theme.accent
                    : Theme.foreground

                font.family: "JetBrainsMono Nerd Font"
                font.weight: Font.DemiBold
                font.pixelSize: 100
            }
        }
    }
    Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter
        width: 136
        height: 4
        radius: 2
        color: Theme.border
        Rectangle {
            height: parent.height
            radius: 2
            color: Theme.accent
            width: parent.width * (Number(root.service.time.slice(-2)) || 0) / 60
        }
    }
}

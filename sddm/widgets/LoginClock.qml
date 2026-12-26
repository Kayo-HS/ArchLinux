import QtQuick


Column {
    id: root
    required property color foreground
    required property color accent
    property date today: new Date()
    readonly property string time: Qt.formatTime(today, "HH:mm:ss")
    spacing: 6
    Timer {
        running: true
        interval: 1000
        repeat: true
        onTriggered: root.today = new Date()
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        text: root.today.toLocaleDateString(Qt.locale("pt_BR"), "dddd, d 'de' MMMM").toUpperCase()
        color: root.foreground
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
                text: index % 2 === 1 ? ":" : root.time.slice(index / 2 * 3, index / 2 * 3 + 2)
                color: index % 2 === 1 ? root.accent : root.foreground
                font.family: "JetBrainsMono Nerd Font"
                font.weight: Font.DemiBold
                font.pixelSize: 96
            }
        }
    }
    Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter
        width: 136
        height: 4
        radius: 2
        color: Qt.alpha(root.foreground, 0.22)
        Rectangle {
            height: parent.height
            radius: 2
            color: root.accent
            width: parent.width * (Number(root.time.slice(-2)) || 0) / 60
        }
    }
}

import QtQuick
import Quickshell
import "../services"

Item {
    id: root
    required property var service
    readonly property bool lookAway: input.activeFocus || input.length > 0
    width: 380
    height: 118

    Connections {
        target: root.service
        function onResetFields() { input.clear() }
    }
    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        text: Quickshell.env("USER")
        textFormat: Text.PlainText
        font.family: "JetBrainsMono Nerd Font"
        font.pixelSize: 15
        color: Theme.foreground
    }
    Rectangle {
        anchors.centerIn: parent
        width: 322
        height: 52
        radius: 26
        color: Qt.alpha(Theme.surface, 0.94)
        border.color: root.service.errorText ? Theme.danger :
            (input.activeFocus ? Theme.accent : Theme.border)
        Behavior on border.color { ColorAnimation { duration: 140 } }
        TextInput {
            id: input
            anchors.fill: parent
            anchors.leftMargin: 22
            anchors.rightMargin: 54
            verticalAlignment: TextInput.AlignVCenter
            clip: true
            focus: true
            readOnly: !root.service.ready
            echoMode: TextInput.Password
            passwordMaskDelay: 0
            color: Theme.foreground
            font.pixelSize: 18
            onActiveFocusChanged: if (!activeFocus) clear()
            onTextChanged: if (length) timeout.restart()
            Timer { id: timeout; interval: 30000; onTriggered: input.clear() }
            function send() {
                if (root.service.errorText) root.service.begin()
                else if (root.service.ready) root.service.submit(text)
                clear()
            }
            Keys.onReturnPressed: send()
            Keys.onEnterPressed: send()
            Keys.onEscapePressed: clear()
        }
        Text {
            anchors.centerIn: input
            visible: !input.length
            text: root.service.ready ? "Digite sua senha" : "Enter"
            color: Theme.text
            font.pixelSize: 14
        }
        Rectangle {
            width: 40; height: 40; radius: 20
            anchors.right: parent.right
            anchors.rightMargin: 6
            anchors.verticalCenter: parent.verticalCenter
            color: Theme.accent
            Text { anchors.centerIn: parent; text: "→"; color: Theme.background; font.pixelSize: 23 }
            MouseArea { anchors.fill: parent; onClicked: { input.forceActiveFocus(); input.send() } }
        }
    }
    Text {
        anchors.bottom: parent.bottom
        width: parent.width
        horizontalAlignment: Text.AlignHCenter
        text: root.service.hint
        textFormat: Text.PlainText
        elide: Text.ElideRight
        color: root.service.errorText ? Theme.danger : Theme.foreground
        font.pixelSize: 13
    }
}

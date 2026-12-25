import QtQuick
import Quickshell
import "./modules"
import "./services"

Scope {
    Window {
        width: 1080
        height: 640
        visible: true
        title: "Archrice • Prévia visual • Sessão aberta"
        onClosing: Qt.quit()
        Shortcut { sequence: "Escape"; onActivated: Qt.quit() }
        LockScreen { anchors.fill: parent }
        Rectangle {    
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 24
            color: Theme.surface
            radius: height / 2
            width: badge.implicitWidth + 36
            height: 36
            Text {
                id: badge
                anchors.centerIn: parent
                text: "PRÉVIA   ·   SESSÃO ABERTA"
                color: Theme.text
                font.pixelSize: 11
                font.letterSpacing: 1.5
                font.bold: true
            }
        }
        }
}

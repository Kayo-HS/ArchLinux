import QtQuick
import Quickshell
import "./services"
import "./modules"

Scope {
    AuthService {
        id: auth
        onAuthenticated: {
            console.log("PAM OK")
            Qt.quit()
        }
    }
    Window {
        width: 1050
        height: 680
        visible: true
        title: "Teste PAM — sessão aberta"
        onClosing: Qt.quit()
        LockPanel { anchors.fill: parent; service: auth }
        Rectangle {
            width: parent.width; height: 32
            color: "#ffcf80"
            Text {
                anchors.centerIn: parent
                color: "#181818"
                text: "TESTE PAM  •  SESSÃO ABERTA"
            }
        }
        Component.onCompleted: auth.begin()
    }
}

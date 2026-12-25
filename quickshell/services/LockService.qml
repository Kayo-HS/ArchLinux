import QtQuick
import Quickshell
import Quickshell.Wayland
import "../modules"

Scope {
    id: root

    AuthService {
        id: auth

        onAuthenticated: {
            if (!session.secure || !session.locked)
                return

            console.log("[LockService] Autenticação aprovada")

            session.locked = false

            Qt.callLater(function() {
                if (!session.locked) {
                    console.log("[LockService] Encerrando processo")
                    Qt.quit()
                }
            })
        }
    }

    WlSessionLock {
        id: session

        onSecureChanged: {
            if (secure) {
                console.log("[LockService] Sessão protegida")
                auth.begin()
            }
        }

        surface: WlSessionLockSurface {
            LockPanel {
                anchors.fill: parent
                service: auth
            }
        }
    }

    Component.onCompleted: {
        console.log("[LockService] Iniciando bloqueio")
        session.locked = true
    }
}

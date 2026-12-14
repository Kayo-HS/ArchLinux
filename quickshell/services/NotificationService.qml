import Quickshell
import Quickshell.Services.Notifications
import QtQuick

// Recebe as notificações do sistema (notify-send e apps) e toca o som
Scope {
    id: root

    readonly property alias list: server.trackedNotifications

    readonly property string sounds: "/usr/share/sounds/freedesktop/stereo/"
    readonly property string soundDefault: sounds + "message-new-instant.oga"
    readonly property string soundAgenda: sounds + "alarm-clock-elapsed.oga"

    NotificationServer {
        id: server

        bodySupported: true
        actionsSupported: true

        onNotification: notification => {
            notification.tracked = true

            // Notificações de baixa prioridade chegam em silêncio
            if (notification.urgency === NotificationUrgency.Low)
                return

            Quickshell.execDetached([
                "pw-play",
                notification.appName === "Agenda" ? root.soundAgenda : root.soundDefault
            ])
        }
    }
}

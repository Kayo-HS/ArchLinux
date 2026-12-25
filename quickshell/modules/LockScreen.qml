import QtQuick
import "../services"
import "../widgets"

// Composição visual reutilizável. A janela pertence ao ponto de entrada.
Item {
    ClockService { id: clock }

    LockBackground {
        anchors.fill: parent
        wallpaper: WallpaperService.currentPath
    }

    LockClock {
        anchors.centerIn: parent
        service: clock
        scale: Math.min(1.35, parent.width / 510, parent.height / 440)
    }
}

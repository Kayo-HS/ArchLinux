import QtQuick
import "../widgets"

Item {
    id: panel
    required property var service
    LockScreen { anchors.fill: parent }
    LockPassword {
        service: panel.service
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: Math.min(214, panel.height * 0.31)
        scale: Math.min(1, panel.height / 470, panel.width / 410)
    }
}

import QtQuick
import "../widgets"

Item {
    id: panel
    required property var service
    LockScreen { anchors.fill: parent }
    KuroPrivacy {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: -Math.min(235, panel.height * 0.37)
        width: Math.min(112, panel.height * 0.17)
        height: width
        lookAway: unlockField.lookAway
        sprite: Qt.resolvedUrl("../assets/mascots/kuro.gif")
    }
    LockPassword {
        id: unlockField
        service: panel.service
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: Math.min(214, panel.height * 0.31)
        scale: Math.min(1, panel.height / 470, panel.width / 410)
    }
}

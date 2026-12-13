import QtQuick

Rectangle {
    id: root

    required property var service
    signal clicked()

    // Só aparece se houver aparelho conectado informando a bateria
    visible: service.batteryDevices.length > 0

    implicitWidth: row.implicitWidth + 16
    implicitHeight: 36
    radius: height / 2
    color: "#24283b"
    border.width: 1
    border.color: "#414868"

    Row {
        id: row
        anchors.centerIn: parent
        spacing: 8

        Repeater {
            model: root.service.batteryDevices

            delegate: BatteryRing {
                required property var modelData

                size: 30
                level: modelData.battery
                glyph: root.service.glyphFor(modelData)
            }
        }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}

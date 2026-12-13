import QtQuick
import "../services"

Rectangle {
    id: root

    property real value: 0          // de 0 a 1
    property color accent: Theme.accent

    implicitHeight: 8
    radius: height / 2
    color: Theme.border

    Rectangle {
        width: parent.width * Math.max(0, Math.min(1, root.value))
        height: parent.height
        radius: parent.radius
        color: root.accent
    }
}

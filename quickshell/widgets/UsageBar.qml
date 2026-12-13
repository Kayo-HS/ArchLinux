import QtQuick

Rectangle {
    id: root

    property real value: 0          // de 0 a 1
    property color accent: "#7aa2f7"

    implicitHeight: 8
    radius: height / 2
    color: "#414868"

    Rectangle {
        width: parent.width * Math.max(0, Math.min(1, root.value))
        height: parent.height
        radius: parent.radius
        color: root.accent
    }
}

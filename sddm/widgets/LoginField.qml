import QtQuick
import QtQuick.Controls

TextField {
    id: field
    required property color ink
    required property color surface
    required property color accent
    width: 340
    height: 48
    leftPadding: 22
    rightPadding: 22
    font.pixelSize: 16
    color: ink
    placeholderTextColor: Qt.alpha(ink, 0.7)
    background: Rectangle {
        radius: height / 2
        color: field.surface
        border.color: field.activeFocus ? field.accent : Qt.alpha(field.ink, 0.24)
        Behavior on border.color { ColorAnimation { duration: 140 } }
    }
}

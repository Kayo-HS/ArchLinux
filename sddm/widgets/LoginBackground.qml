import QtQuick
import QtQuick.Effects

Rectangle {
    id: bg
    required property color base
    required property color accent
    required property url wallpaper
    color: base
    clip: true
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0; color: Qt.tint(bg.base, Qt.alpha(bg.accent, 0.31)) }
            GradientStop { position: 1; color: bg.base }
        }
    }
    Image {
        anchors.fill: parent
        source: bg.wallpaper
        asynchronous: true
        sourceSize.height: 900
        fillMode: Image.PreserveAspectCrop
        scale: 1.08
        layer.enabled: status === Image.Ready
        layer.effect: MultiEffect {
            blurEnabled: true
            blur: 0.52
            blurMax: 48
            autoPaddingEnabled: false
        }
    }
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0; color: Qt.alpha(bg.base, 0.32) }
            GradientStop { position: 0.52; color: Qt.alpha(bg.base, 0.70) }
            GradientStop { position: 1; color: Qt.alpha(bg.base, 0.86) }
        }
    }
}

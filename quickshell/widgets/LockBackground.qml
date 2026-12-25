import QtQuick
import QtQuick.Effects
import "../services"

Rectangle {
    id: root
    required property string wallpaper
    readonly property bool video: WallpaperService.isVideo(wallpaper)
    readonly property string fileName: wallpaper.split("/").pop()
    readonly property string path: !video ? wallpaper :
        (WallpaperService.thumbsReady ? WallpaperService.thumbFor(fileName) : "")
    color: Theme.background
    clip: true

    Image {
        anchors.fill: parent
        scale: 1.08
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        sourceSize.height: 900
        source: root.path ? "file://" + root.path.split("/").map(s => encodeURIComponent(s)).join("/") : ""
        opacity: status === Image.Ready ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 340 } }
        layer.enabled: true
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
            GradientStop { position: 0; color: Qt.alpha(Theme.background, 0.32) }
            GradientStop { position: 0.52; color: Qt.alpha(Theme.background, 0.70) }
            GradientStop { position: 1; color: Qt.alpha(Theme.background, 0.86) }
        }
    }
}

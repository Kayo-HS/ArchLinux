import QtQuick
import QtQuick.Effects
import QtQuick.Controls

Item {
    id: root
    required property var accounts
    required property string selected
    required property color ink
    required property color accent
    required property color surface
    signal picked(string login)
    width: 408
    height: list.count ? 116 : 0
    visible: list.count > 0
    ListView {
        id: list
        anchors.centerIn: parent
        width: Math.min(count, 3) * 136
        height: parent.height
        clip: true
        orientation: ListView.Horizontal
        model: root.accounts
        currentIndex: root.accounts.lastIndex
        boundsBehavior: Flickable.StopAtBounds
        ScrollBar.horizontal: ScrollBar { policy: list.count > 3 ? ScrollBar.AlwaysOn : ScrollBar.AlwaysOff }
        delegate: AbstractButton {
            id: tile
            required property int index
            required property string name
            required property var model
            readonly property string avatar: model.icon || ""
            width: 136
            height: 108
            Accessible.name: name
            onClicked: {
                list.currentIndex = index
                root.picked(name)
            }
            background: Rectangle {
                radius: 18
                color: tile.hovered || tile.activeFocus ? Qt.alpha(root.ink, 0.12) : "transparent"
            }
            contentItem: Column {
                spacing: 6
                Rectangle {
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: 74; height: 74; radius: 37
                    color: root.surface
                    border.width: 2
                    border.color: tile.name === root.selected ? root.accent : Qt.alpha(root.ink, 0.28)
                    Text {
                        anchors.centerIn: parent
                        text: tile.name.charAt(0).toUpperCase()
                        visible: photo.status !== Image.Ready
                        font.pixelSize: 30
                        color: root.ink
                    }
                    Image {
                        id: photo
                        anchors.centerIn: parent
                        width: 66; height: 66
                        source: tile.avatar && !tile.avatar.endsWith("/.face.icon.default") && !tile.avatar.endsWith("/default.face.icon")
                            ? (tile.avatar.startsWith("/") ? "file://" + tile.avatar : tile.avatar) : ""
                        fillMode: Image.PreserveAspectCrop
                        layer.enabled: true
                        layer.effect: MultiEffect { maskEnabled: true; maskSource: circle; autoPaddingEnabled: false }
                    }
                    Rectangle {
                        id: circle
                        width: 66; height: 66; radius: 33
                        layer.enabled: true
                        visible: false
                    }
                }
                Text {
                    width: 132
                    horizontalAlignment: Text.AlignHCenter
                    text: tile.name
                    elide: Text.ElideRight
                    font.pixelSize: 15
                    color: tile.name === root.selected ? root.accent : root.ink
                }
            }
        }
    }
}

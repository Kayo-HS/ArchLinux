import QtQuick

Item {
    id: mascot
    required property bool active
    property url source: Qt.resolvedUrl("../assets/mascots/kuro.gif")

    implicitWidth: 88
    implicitHeight: 88

    Loader {
        anchors.fill: parent
        active: mascot.active
        sourceComponent: AnimatedImage {
            source: mascot.source
            asynchronous: true
            playing: mascot.active
            fillMode: Image.PreserveAspectFit
            smooth: true
            mipmap: true
        }
    }
}

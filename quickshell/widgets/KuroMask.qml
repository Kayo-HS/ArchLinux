import QtQuick

Item {
    id: effect
    signal vanished()
    signal failed()
    property real phase: 0

    AnimatedImage {
        anchors.fill: parent
        source: Qt.resolvedUrl("../assets/mascots/kuro-mask.gif")
        asynchronous: true
        fillMode: Image.PreserveAspectFit
        mipmap: true
        loops: 1
        opacity: Math.max(0, 1 - effect.phase * 1.65)
        scale: 1 - effect.phase * 0.45
        transform: Translate { y: -effect.height * effect.phase * 0.22 }
        onStatusChanged: if (status === Image.Error) effect.failed()
        onFinished: {
            if (status === Image.Ready && frameCount > 1 && effect.visible)
                dissolve.start()
            else effect.failed()
        }
    }
    NumberAnimation {
        id: dissolve
        target: effect
        property: "phase"
        from: 0
        to: 1
        duration: 690
        onFinished: {
            if (effect.visible) effect.vanished()
            else effect.failed()
        }
    }
    Repeater {
        model: 24
        Item {
            id: spark
            required property int index
            readonly property real angle: index * 2.4 + effect.phase * 0.85
            readonly property real distance: effect.width * (0.08 + 0.39 * effect.phase) * (1 - index % 3 * 0.12)
            readonly property color tint: ["#ffe09d", "#bdfaf0", "#d7a1ff"][index % 3]
            x: effect.width * 0.5 + Math.cos(angle) * distance
            y: effect.height * (0.55 - effect.phase * 0.14) + Math.sin(angle) * distance * 0.82
            rotation: effect.phase * 100 + index * 17
            opacity: Math.sin(effect.phase * Math.PI)
            scale: 0.55 + (index % 4) * 0.2
            Rectangle { anchors.centerIn: parent; width: 2; height: 10; color: spark.tint; radius: 1 }
            Rectangle { anchors.centerIn: parent; width: 8; height: 2; color: spark.tint; radius: 1 }
        }
    }
}

import QtQuick

Item {
    id: mascot
    required property bool lookAway
    required property url sprite
    implicitWidth: 96
    implicitHeight: 96

    // Cada pose contém quadro, duração (ms), inclinação, deslocamentos e susto.
    // No GIF original, 6 é costas e 3 deixa apenas um olho à mostra.
    readonly property var routine: [
        [0, 110, -7, -0.023, 0.024],
        [1,  65, -3, -0.012, -0.045],
        [2,  58,  4, 0, -0.085],
        [3,  56,  9, 0.012, -0.085],
        [4,  53,  7, 0.02, -0.04],
        [5,  56,  4, 0, 0.01],
        [6, 100, -5, 0, 0.035],
        [6, 900,  0, 0, 0],
        [6, 215, -6, -0.023, 0.012],
        [5, 165, -9, -0.04, 0],
        [4, 155,-12, -0.05, -0.01],
        [3, 480,-15, -0.06, -0.018],
        [3, 145,  4, 0.02, -0.115, true],
        [4,  50,  9, 0.04, -0.078, true],
        [5,  46,  6, 0.01, -0.035],
        [6, 105, -6, 0, 0.04],
        [6, 140,  3, 0, -0.01],
        [6,   0,  0, 0, 0]
    ]
    property int step: 0
    property int pose: 0
    property real tilt: 0
    property real dx: 0
    property real dy: 0
    property bool startled: false
    property bool ready: false

    function showPose(frame, angle, xOffset, yOffset, surprise) {
        pose = frame
        img.currentFrame = frame
        tilt = angle
        dx = xOffset
        dy = yOffset
        startled = surprise
    }

    function advance() {
        if (!ready || !visible || img.status !== Image.Ready) return
        if (!lookAway) {
            const next = Math.max(0, pose - 1)
            showPose(next, next ? -5 : 0, 0, next ? -0.024 : 0, false)
            if (next > 0) {
                beat.interval = 55
                beat.restart()
            }
            return
        }
        if (step >= routine.length) return
        const key = routine[step++]
        showPose(key[0], key[2], key[3], key[4], key[5] === true)
        if (key[1] > 0) {
            beat.interval = key[1]
            beat.restart()
        }
    }

    function resetMotion() {
        if (!ready) return
        beat.stop()
        step = lookAway ? Math.min(pose, 6) : 0
        advance()
    }

    Component.onCompleted: {
        ready = true
        resetMotion()
    }
    onLookAwayChanged: resetMotion()
    onVisibleChanged: resetMotion()
    Timer { id: beat; repeat: false; onTriggered: mascot.advance() }

    AnimatedImage {
        id: img
        width: mascot.width
        height: mascot.height
        x: width * mascot.dx
        y: height * mascot.dy
        rotation: mascot.tilt
        transformOrigin: Item.Bottom
        source: mascot.sprite
        cache: true
        paused: true
        mipmap: true
        fillMode: Image.PreserveAspectFit
        onStatusChanged: if (status === Image.Ready) mascot.resetMotion()
        Behavior on x { NumberAnimation { duration: 95; easing.type: Easing.OutQuad } }
        Behavior on y { NumberAnimation { duration: 95; easing.type: Easing.OutQuad } }
        Behavior on rotation { NumberAnimation { duration: 115; easing.type: Easing.OutCubic } }
    }
    Text {
        x: parent.width * 0.78
        y: parent.height * 0.08
        text: "!"
        font.pixelSize: Math.round(parent.width * 0.28)
        font.bold: true
        color: "#ffdb75"
        style: Text.Outline
        styleColor: "#291942"
        rotation: 13
        opacity: mascot.startled ? 1 : 0
        scale: mascot.startled ? 1.1 : 0.45
        Behavior on scale { NumberAnimation { duration: 130; easing.type: Easing.OutBack } }
        Behavior on opacity { NumberAnimation { duration: 65 } }
    }
}

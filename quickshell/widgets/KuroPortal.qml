import QtQuick

Item {
    id: scene
    property real wizardSize: 110
    property real progress: 0
    signal completed()
    signal cancelled()
    signal failed()
    clip: true

    function begin() {
        if (wizard.status === Image.Ready && vortex.available && scene.visible
                && width > 0 && height > 0 && !timeline.running && progress === 0)
            timeline.start()
    }
    Component.onCompleted: Qt.callLater(begin)
    onVisibleChanged: if (visible) Qt.callLater(begin)

    NumberAnimation {
        id: timeline
        target: scene
        property: "progress"
        from: 0; to: 1; duration: 3100
        onFinished: {
            if (scene.visible && wizard.status === Image.Ready && wizard.frameCount > 1
                    && vortex.available && vortex.paintedOnce)
                scene.completed()
            else scene.failed()
        }
    }

    AnimatedImage {
        id: wizard
        anchors.horizontalCenter: parent.horizontalCenter
        width: scene.wizardSize
        height: width
        source: Qt.resolvedUrl("../assets/mascots/kuro-portal.gif")
        fillMode: Image.PreserveAspectFit
        mipmap: true
        loops: 1
        playing: true
        opacity: Math.max(0, Math.min(1, (0.59-scene.progress)*10))
        onStatusChanged: {
            if (status === Image.Error) Qt.callLater(function() { scene.failed() })
            else if (status === Image.Ready) Qt.callLater(scene.begin)
        }
    }

    Canvas {
        id: vortex
        property bool paintedOnce: false
        anchors.fill: parent
        onAvailableChanged: if (available) Qt.callLater(scene.begin)
        Connections {
            target: scene
            function onProgressChanged() { vortex.requestPaint() }
        }
        onPaint: {
            const ctx = getContext("2d")
            const t = scene.progress, w = width, h = height, size = scene.wizardSize
            ctx.clearRect(0,0,w,h)
            if (t < 0.32 || !w || !h) return
            const tau = Math.PI*2
            function ease(x) {
                const b = Math.min(1,Math.max(0,x))
                return b*b*(3-2*b)
            }
            const p = ease((t-0.34)/0.47)
            const r = 2 + 14*ease((t-0.32)/0.13) + p*Math.min(w*0.34,h*0.34)
                       + ease((t-0.80)/0.19)*Math.sqrt(w*w+h*h)*0.55
            const y = size*0.73 + (h*0.46-size*0.73)*p
            ctx.save()
            ctx.translate(w/2,y)
            const halo=ctx.createRadialGradient(0,0,0,0,0,r*1.35)
            const stops=["#070318","#14072f","#431381","#8e35fa","#eed7ff","#9c50ff","rgba(99,27,249,0)"]
            ;[0,0.26,0.54,0.69,0.735,0.76,1].forEach((v,i)=>halo.addColorStop(v,stops[i]))
            ctx.fillStyle=halo
            ctx.fillRect(-r*1.4,-r*1.4,r*2.8,r*2.8)
            ctx.rotate(t*8)
            for (let i=0;i<7;i++) {
                ctx.rotate(tau/7)
                ctx.beginPath()
                ctx.moveTo(0.08*r,0)
                ctx.bezierCurveTo(0.33*r,-0.41*r,1.01*r,0.15*r,0.12*r,0.94*r)
                ctx.bezierCurveTo(0.93*r,0.14*r,0.35*r,-0.30*r,0.08*r,0)
                ctx.fillStyle=i%2 ? "#b09aff" : "#7f4bf3"
                ctx.fill()
            }
            for(let i=0;i<26;i++) {
                ctx.rotate(tau/26)
                ctx.beginPath()
                ctx.moveTo(r*1.03,0)
                ctx.lineTo(r*(i%2 ? 1.07 : 1.13),0)
                ctx.strokeStyle="#f1dbff"
                ctx.lineWidth=1.6
                ctx.stroke()
            }
            for (let i=0;i<42;i++) {
                const d=((i*0.618+t*1.6)%1)*r*1.25
                const a=i*2.39-t*12
                const x=d*Math.cos(a), sy=d*Math.sin(a)
                const len=i%5===0 ? 3.6 : 1.3
                ctx.fillStyle=i%3 ? "#f6ddff" : "#82ffed"
                ctx.fillRect(x-len,sy-0.6,len*2,1.2)
                ctx.fillRect(x-0.6,sy-len,1.2,len*2)
            }
            ctx.restore()
            if (t>0.55) vortex.paintedOnce=true
        }
    }

    Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 8
        width: Math.min(parent.width,236)
        height: 38
        radius: 19
        color: "#211036"
        border.color: "#dabfff"
        Text {
            anchors.centerIn: parent
            text: "Cancelar reinicialização"
            color: "#fff4ff"
            font.pixelSize: 14
        }
    }
    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onPressed: scene.cancelled()
    }
}

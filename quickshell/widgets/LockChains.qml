import QtQuick

Canvas {
    id: fx
    required property color accent
    required property color surface
    property real progress: 0
    onProgressChanged: requestPaint()
    onAvailableChanged: if (available) requestPaint()
    NumberAnimation on progress {
        from: 0; to: 1; duration: 1100
        easing.type: Easing.Linear
    }

    onPaint: {
        const ctx = getContext("2d")
        const w = width, h = height, t = progress
        const cx = w/2, cy = h/2
        const gold = "#ffdb84", ice = "#92ffeb", dark = "#161629"
        function clamp(x) { return Math.max(0,Math.min(1,x)) }
        function star(x,y,r) {
            ctx.beginPath()
            for (let i=0;i<8;i++) {
                const a=i*Math.PI/4, d=i%2 ? r*0.28 : r
                const px=x+Math.cos(a)*d, py=y+Math.sin(a)*d
                if (i===0) ctx.moveTo(px,py)
                else ctx.lineTo(px,py)
            }
            ctx.closePath()
            ctx.fillStyle=ice
            ctx.fill()
        }
        function link(x,y,angle,side) {
            ctx.save()
            ctx.translate(x,y)
            ctx.rotate(angle)
            ctx.beginPath()
            const r=side ? 1.3 : 4
            ctx.arc(4,0,r,-Math.PI/2,Math.PI/2)
            ctx.arc(-4,0,r,Math.PI/2,Math.PI*1.5)
            ctx.closePath()
            ctx.lineWidth=5
            ctx.strokeStyle=dark
            ctx.stroke()
            ctx.lineWidth=2.6
            ctx.strokeStyle=side ? accent.toString() : ice
            ctx.stroke()
            ctx.restore()
        }
        ctx.clearRect(0,0,w,h)
        if (t<0.36) return
        const impact=clamp((t-0.36)/0.13)
        star(cx,cy*impact,10*(1-impact)+3)
        const reach=clamp((t-0.46)/0.34)
        if (!reach) return
        const steps=Math.ceil(cx/11)
        for (let s=-1;s<=1;s+=2) {
            for (let v=-1;v<=1;v+=2) {
                for (let i=0;i<=steps;i++) {
                    const p=i/steps
                    if (p>reach) break
                    const x=cx+s*(1-p)*cx
                    const y=cy+v*(1-p)*cy*0.88
                    link(x,y,Math.atan2(v*cy*0.88,s*cx),i%2)
                }
                if (reach<1) star(cx+s*(1-reach)*cx,cy+v*(1-reach)*cy*0.88,6)
            }
        }
        const seal=clamp((t-0.77)/0.13)
        if (!seal) return
        ctx.save()
        ctx.translate(cx,cy)
        const zoom=seal+0.24*Math.sin(Math.PI*seal)
        ctx.scale(zoom,zoom)
        ctx.lineWidth=2
        ctx.beginPath()
        ctx.arc(0,0,20,0,Math.PI*2)
        ctx.fillStyle=surface.toString()
        ctx.fill()
        ctx.strokeStyle=gold
        ctx.stroke()
        ctx.beginPath()
        ctx.arc(0,-4,6,Math.PI,Math.PI*2)
        ctx.strokeStyle=gold
        ctx.lineWidth=3
        ctx.stroke()
        ctx.fillStyle=gold
        ctx.fillRect(-9,-4,18,14)
        ctx.fillStyle=dark
        ctx.fillRect(-1.5,0,3,6)
        ctx.restore()
        star(cx-32,cy-9,seal*6)
        star(cx+31,cy+9,seal*5)
    }
}

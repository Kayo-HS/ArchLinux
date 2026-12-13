import QtQuick
import "../services"
import QtQuick.Shapes

// Anel aberto embaixo, com o ícone no centro e a porcentagem na abertura
Item {
    id: root

    property real level: 0      // de 0 a 1
    property string glyph: ""
    property real size: 56

    readonly property color accent: level <= 0.2 ? Theme.danger : Theme.success
    readonly property real stroke: size * 0.11

    implicitWidth: size
    implicitHeight: size

    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            strokeColor: Theme.border
            strokeWidth: root.stroke
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap

            PathAngleArc {
                centerX: root.size / 2
                centerY: root.size / 2
                radiusX: (root.size - root.stroke) / 2
                radiusY: (root.size - root.stroke) / 2
                startAngle: 135
                sweepAngle: 270
            }
        }

        ShapePath {
            strokeColor: root.accent
            strokeWidth: root.stroke
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap

            PathAngleArc {
                centerX: root.size / 2
                centerY: root.size / 2
                radiusX: (root.size - root.stroke) / 2
                radiusY: (root.size - root.stroke) / 2
                startAngle: 135
                sweepAngle: 270 * Math.max(0, Math.min(1, root.level))
            }
        }
    }

    Text {
        anchors.centerIn: parent
        anchors.verticalCenterOffset: -root.size * 0.05
        text: root.glyph
        color: Theme.foreground
        font.pixelSize: root.size * 0.34
        font.family: "JetBrainsMono Nerd Font"
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: -root.size * 0.05
        text: Math.round(root.level * 100)
        color: Theme.foreground
        font.pixelSize: Math.max(8, root.size * 0.22)
        font.bold: true
        font.family: "JetBrainsMono Nerd Font"
    }
}

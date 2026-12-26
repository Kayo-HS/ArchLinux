import QtQuick
import QtQuick.Shapes

// All symbols share a 24-unit grid. No icon font is required.
Item {
    id: root
    property string glyph: ""
    property color ink: "white"
    implicitWidth: 19
    implicitHeight: 19
    layer.enabled: true
    layer.smooth: true
    readonly property var paths: ({
        back: "M15 5 L8 12 L15 19",
        next: "M9 5 L16 12 L9 19",
        up: "M5 11 L12 4 L19 11 M12 4 V20",
        down: "M5 9 L12 16 L19 9",
        menu: "M4 6 H20 M4 12 H20 M4 18 H20",
        dots: "M12 5 h.1 M12 12 h.1 M12 19 h.1",
        search: "M17 10.5 A6.5 6.5 0 1 1 4 10.5 A6.5 6.5 0 1 1 17 10.5 M15.3 15.3 L21 21",
        grid: "M3 3 H10 V10 H3 Z M14 3 H21 V10 H14 Z M3 14 H10 V21 H3 Z M14 14 H21 V21 H14 Z",
        list: "M8 5 H21 M8 12 H21 M8 19 H21 M3 5 H3.5 M3 12 H3.5 M3 19 H3.5",
        panel: "M5 4 H19 Q21 4 21 6 V18 Q21 20 19 20 H5 Q3 20 3 18 V6 Q3 4 5 4 Z M14 4 V20",
        home: "M3 10 L12 3 L21 10 V20 H15 V13 H9 V20 H3 Z",
        folder: "M2 6 Q2 4 4 4 H9 L12 7 H20 Q22 7 22 9 V18 Q22 20 20 20 H4 Q2 20 2 18 Z",
        download: "M12 3 V15 M6 10 L12 16 L18 10 M3 16 V21 H21 V16",
        doc: "M5 2 H14 L19 7 V22 H5 Z M14 2 V8 H19 M9 12 H15 M9 16 H14",
        photo: "M3 4 H21 V20 H3 Z M3 17 L9 11 L14 16 L17 13 L21 17 M16 8 A1 1 0 1 1 14 8 A1 1 0 1 1 16 8",
        music: "M9 17 V6 L20 3 V15 M9 17 A3 3 0 1 1 3 17 A3 3 0 1 1 9 17 M20 15 A3 3 0 1 1 14 15 A3 3 0 1 1 20 15",
        video: "M3 5 H15 V19 H3 Z M15 10 L22 6 V18 L15 14",
        disk: "M2 14 L5 5 H19 L22 14 V19 H2 Z M2 14 H22 M17 16.5 H18",
        terminal: "M2 4 H22 V20 H2 Z M6 9 L9 12 L6 15 M12 15 H17",
        close: "M6 6 L18 18 M18 6 L6 18",
        add: "M12 4 V20 M4 12 H20",
        clock: "M21 12 A9 9 0 1 1 3 12 A9 9 0 1 1 21 12 M12 7 V12 L15 14",
        hidden: "M2 12 Q12 -3 22 12 Q12 27 2 12 Z M15 12 A3 3 0 1 1 9 12 A3 3 0 1 1 15 12",
        code: "M7 7 L2 12 L7 17 M17 7 L22 12 L17 17 M14 4 L10 20",
        lines: "M3 6 H21 M3 10 H21 M3 14 H21 M3 18 H15",
        star: "M12 2 L15 8 L22 9 L17 14 L18 21 L12 18 L6 21 L7 14 L2 9 L9 8 Z"
    })
    Shape {
        width: 24; height: 24
        anchors.centerIn: parent
        scale: Math.min(root.width,root.height)/24
        ShapePath {
            strokeWidth: root.glyph === "dots" ? 3.8 : 1.95
            strokeColor: root.ink
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin
            PathSvg { path: root.paths[root.glyph] || "" }
        }
    }
}

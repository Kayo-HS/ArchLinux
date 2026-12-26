import QtQuick
import "../services"

Item {
    id: art
    required property var entry
    readonly property string ext: entry && entry.name.includes(".") ? entry.name.split(".").pop().toLowerCase() : ""
    readonly property bool archive: ["zip","rar","7z","tar","gz","xz","bz2","zst"].includes(ext)
    readonly property bool code: ["sh","qml","py","java","js","lua","cpp","c","css","rs","html","json"].includes(ext)
    readonly property bool photo: !!entry?.image && thumb.status === Image.Ready
    readonly property real unit: Math.min(width,height)/80
    implicitWidth: 80; implicitHeight: 80

    Item {
        anchors.centerIn: parent
        width: 80; height: 80
        scale: art.unit
        visible: !!art.entry?.folder
        Rectangle {
            x: 2; y: 8; width: 34; height: 25; radius: 7
            color: Qt.darker(Theme.accent,1.18)
        }
        Rectangle {
            x: 2; y: 16; width: 76; height: 56; radius: 7
            color: Qt.darker(Theme.accent,1.18)
        }
        Rectangle {
            x: 7; y: 24; width: 66; height: 30; radius: 4
            color: Qt.tint(Theme.accent,"#aaffffff")
        }
        Rectangle {
            x: 2; y: 29; width: 76; height: 44; radius: 7
            gradient: Gradient {
                GradientStop { position: 0; color: Qt.tint(Theme.accent,"#58ffffff") }
                GradientStop { position: 1; color: Theme.accent }
            }
            border.color: "#26ffffff"
        }
    }
    Item {
        anchors.centerIn: parent
        width: 62; height: 76; scale: art.unit
        visible: !!art.entry && !art.entry.folder && !art.photo
        readonly property color paper: art.archive ? "#e6dacc" : "#e7e9ee"
        Rectangle { anchors.fill: parent; radius: 6; color: parent.paper }
        Rectangle { anchors.right: parent.right; width: 19; height: 19; bottomLeftRadius: 5; topRightRadius: 6; color: "#31000000" }
        Repeater {
            model: art.archive ? 12 : 0
            Rectangle { required property int index; x: 26+(index%2)*5; y: index*3; width: 5; height: 3; color: "#786e63" }
        }
        Rectangle {
            visible: art.archive; x: 25; y: 35; width: 12; height: 16; radius: 3
            color: "#96897a"; border.color: "#64584a"
            Rectangle { x: 3; y: 8; width: 6; height: 5; radius: 1; color: "#eee4da" }
        }
        FilesGlyph {
            visible: !art.archive
            anchors.horizontalCenter: parent.horizontalCenter; y: 18; width: 36; height: 36
            glyph: art.code ? "code" : (["mp3","ogg","flac","wav"].includes(art.ext) ? "music" :
                   (["mp4","mkv","webm","mov"].includes(art.ext) ? "video" : "lines"))
            ink: art.code ? Qt.darker(Theme.accent,1.7) : "#87909e"
        }
        Text {
            visible: art.unit > 0.55
            width: parent.width; horizontalAlignment: Text.AlignHCenter; y: 56
            text: art.ext.slice(0,6).toUpperCase()
            font.bold: true; font.pixelSize: 11; color: "#4b505c"
            textFormat: Text.PlainText
        }
    }
    Image {
        id: thumb
        anchors.fill: parent
        fillMode: Image.PreserveAspectFit
        source: art.entry?.image ? art.entry.url : ""
        asynchronous: true; cache: false
        sourceSize.width: Math.ceil(art.width*2)
        sourceSize.height: Math.ceil(art.height*2)
    }
    Text {
        visible: !!art.entry?.link
        anchors.left: parent.left; anchors.bottom: parent.bottom
        text: "↗"; font.bold: true; color: Theme.text
        style: Text.Outline; styleColor: Theme.background
    }
}

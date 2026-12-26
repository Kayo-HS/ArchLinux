import QtQuick
import Quickshell
import Quickshell.Wayland

Scope {
    PanelWindow {
        id: overlay
        implicitWidth: 230
        implicitHeight: 230
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore
        mask: Region {}
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
        AnimatedImage {
            id: wizard
            anchors.fill: parent
            source: Qt.resolvedUrl("assets/mascots/kuro-wake.gif")
            fillMode: Image.PreserveAspectFit
            mipmap: true
            loops: 1
            finishBehavior: AnimatedImage.FinishAtFinalFrame
            onFinished: goodbye.start()
            onStatusChanged: if (status === Image.Error) Qt.callLater(function() { Qt.quit() })
        }
        SequentialAnimation {
            id: goodbye
            PauseAnimation { duration: 450 }
            NumberAnimation { target: wizard; property: "opacity"; to: 0; duration: 450 }
            ScriptAction { script: Qt.quit() }
        }
    }
    Timer { interval: 7000; running: true; onTriggered: Qt.quit() }
}

import Quickshell
import Quickshell.Io
import QtQuick

PanelWindow {
    id: toplevel

    property bool popupAberto: false
    anchors {
        bottom: true
        left: true
        right: true
    }

    PopupWindow {
        anchor.window: toplevel

        anchor.rect.x: parentWindow.width / 2 - width / 2
        anchor.rect.y: parentWindow.height

        width: 500
        height: 500

        visible: toplevel.popupAberto
        }
}


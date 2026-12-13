import QtQuick
import "../services"
import Quickshell.Hyprland

Row {
    id: root

    spacing: 6

    Repeater {
        model: 5

        delegate: Rectangle {
            required property int index

            property int workspaceNumber: index + 1

            width: 30
            height: 28
            radius: 7

            color: Hyprland.focusedWorkspace
                    && Hyprland.focusedWorkspace.id === workspaceNumber
                    ? Theme.accent
                    : Theme.surface

            Text {
                anchors.centerIn: parent

                text: workspaceNumber

                color: Hyprland.focusedWorkspace
                        && Hyprland.focusedWorkspace.id === workspaceNumber
                        ? Theme.background
                        : Theme.text

                font.pixelSize: 13
                font.bold: true
            }

            MouseArea {
                anchors.fill: parent

                onClicked: {
                    Hyprland.dispatch(
                        "hl.dsp.focus({ workspace = " + parent.workspaceNumber + " })"
                    )
                }
            }
        }
    }   
}

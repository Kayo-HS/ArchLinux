import QtQuick
import "../services"
import "../widgets"
import QtQuick.Layouts

BarPopup {
    id: root

    title: "Volume"
    implicitHeight: 300
    showToggle: true
    toggleChecked: service.ready && !service.muted
    onToggled: service.toggleMute()

    RowLayout {
        spacing: 10

        PopupText {
            text: root.service.icon
            color: root.service.muted ? Theme.muted : Theme.accent
            font.pixelSize: 16
        }

        // Slider: clique, arraste ou use o scroll
        UsageBar {
            Layout.fillWidth: true
            value: root.service.volume / 100
            accent: root.service.muted ? Theme.muted : Theme.accent

            MouseArea {
                anchors.fill: parent
                anchors.topMargin: -8
                anchors.bottomMargin: -8
                cursorShape: Qt.PointingHandCursor

                onPressed: mouse => root.service.setVolume(mouse.x / width)
                onPositionChanged: mouse => root.service.setVolume(mouse.x / width)
                onWheel: wheel => root.service.changeVolume(wheel.angleDelta.y > 0 ? 0.05 : -0.05)
            }
        }

        PopupText {
            Layout.minimumWidth: 32
            horizontalAlignment: Text.AlignRight
            text: root.service.volume + "%"
        }
    }

    PopupText {
        text: "Saída de áudio"
        color: Theme.muted
    }

    ListView {
        Layout.fillWidth: true
        Layout.fillHeight: true
        clip: true
        spacing: 4
        model: root.service.outputs

        delegate: Rectangle {
            id: item
            required property var modelData
            readonly property bool current: root.service.sink === modelData

            width: ListView.view.width
            height: 40
            radius: 7
            color: current || hover.containsMouse ? Theme.surface : "transparent"
            border.width: current ? 1 : 0
            border.color: Theme.accent

            PopupText {
                anchors.fill: parent
                anchors.margins: 10
                verticalAlignment: Text.AlignVCenter
                elide: Text.ElideRight
                text: item.modelData.description || item.modelData.name
                color: item.current ? Theme.accent : Theme.text
            }

            MouseArea {
                id: hover
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: root.service.setOutput(item.modelData)
            }
        }
    }
}

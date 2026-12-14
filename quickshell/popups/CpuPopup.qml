import QtQuick
import "../services"
import "../widgets"
import QtQuick.Layouts

BarPopup {
    id: root

    title: "CPU"
    implicitHeight: 130 + Math.ceil(service.cores.length / 2) * 22

    function accentFor(usage) {
        return usage >= 80 ? Theme.danger : Theme.accent
    }

    RowLayout {
        PopupText { Layout.fillWidth: true; text: "Uso total" }
        PopupText { text: root.service.usage + "%"; color: root.accentFor(root.service.usage) }
    }

    UsageBar {
        Layout.fillWidth: true
        value: root.service.usage / 100
        accent: root.accentFor(root.service.usage)
    }

    GridLayout {
        Layout.fillWidth: true
        columns: 2
        columnSpacing: 14
        rowSpacing: 6

        Repeater {
            model: root.service.cores.length

            delegate: RowLayout {
                id: core
                required property int index
                readonly property int usage: root.service.cores[index] ?? 0

                Layout.fillWidth: true

                PopupText {
                    Layout.minimumWidth: 24
                    text: "C" + core.index
                    color: Theme.muted
                    font.pixelSize: 11
                }

                UsageBar {
                    Layout.fillWidth: true
                    value: core.usage / 100
                    accent: root.accentFor(core.usage)
                }
            }
        }
    }

    Item { Layout.fillHeight: true }
}

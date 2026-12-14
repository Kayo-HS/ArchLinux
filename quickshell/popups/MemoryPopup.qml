import QtQuick
import "../services"
import "../widgets"
import QtQuick.Layouts

BarPopup {
    id: root

    title: "Memória"
    implicitHeight: 220

    component Line: RowLayout {
        property alias label: name.text
        property alias value: amount.text

        PopupText { id: name; Layout.fillWidth: true }
        PopupText { id: amount; color: Theme.foreground }
    }

    Line { label: "RAM"; value: root.service.usage + "%" }

    UsageBar {
        Layout.fillWidth: true
        value: root.service.usage / 100
        accent: root.service.usage >= 85 ? Theme.danger : Theme.accent
    }

    Line { label: "Em uso"; value: root.service.usedGb.toFixed(1) + " GB" }
    Line { label: "Disponível"; value: (root.service.totalGb - root.service.usedGb).toFixed(1) + " GB" }
    Line { label: "Total"; value: root.service.totalGb.toFixed(1) + " GB" }
    Line {
        label: "Swap"
        value: root.service.swapUsedGb.toFixed(1) + " / " + root.service.swapTotalGb.toFixed(1) + " GB"
    }

    Item { Layout.fillHeight: true }
}

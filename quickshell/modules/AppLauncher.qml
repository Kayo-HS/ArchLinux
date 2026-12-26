import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Widgets
import Quickshell.Hyprland
import QtQuick
import "../services"

// Lançador de programas.
//   qs ipc call launcher toggle
// Digite para buscar, ↑/↓ navegam, Enter abre, Esc fecha.
Scope {
    id: scope

    IpcHandler {
        target: "launcher"

        function toggle(): void { AppLauncherService.toggle() }
        function show(): void { AppLauncherService.open = true }
        function hide(): void { AppLauncherService.open = false }
    }

    PanelWindow {
        id: win

        // Abre no monitor focado
        screen: Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor?.name)
                ?? Quickshell.screens[0]

        anchors { top: true; bottom: true; left: true; right: true }
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore

        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "archrice-launcher"
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

        // Fica visível durante o fade de saída
        visible: AppLauncherService.open || content.opacity > 0
        readonly property string term: input.text.trim()
        readonly property bool files: /^f:/i.test(term)
        readonly property string needle: files ? term.slice(2).trim() : ""
        readonly property bool grid: term === ""
        property bool details: false
        readonly property bool split: (files || details) && panel.width >= 540
        // Ajuste os nomes conforme aparecem no menu.
        property var favorites: ["Arquivos", "Code - OSS", "Firefox", "Kitty", "Discord",
                                 "OBS Studio", "Spotify", "Dolphin", "AnyDesk", "Steam", "VLC", "Blender"]
        property var matches: []
        property string status: ""
        readonly property var entries: {
            if (files) return matches
            const apps = AppLauncherService.results
            if (!grid) return apps
            const names = favorites.map(s => s.toLowerCase())
            const rank = a => {
                const i = names.indexOf(a.name.toLowerCase())
                return i < 0 ? names.length : i
            }
            return apps.slice().sort((a,b) => rank(a) - rank(b))
        }
        readonly property var selected: entries[view.currentIndex] ?? null
        function icon(a) {
            if (!a) return ""
            return Quickshell.iconPath(files ? (a.image ? "image-x-generic" : "text-x-generic")
                                            : (a.icon || "application-x-executable"), "application-x-executable")
        }
        function description(a) {
            if (!a) return ""
            return files ? a.path : (a.comment || a.genericName || "")
        }
        function activate() {
            if (!selected) return
            if (!files) AppLauncherService.launch(selected)
            else if (Qt.openUrlExternally(selected.url)) AppLauncherService.open = false
            else status = "Falha ao abrir"
        }
        function move(delta) {
            view.currentIndex = Math.max(0, Math.min(entries.length - 1, view.currentIndex + delta))
            view.positionViewAtIndex(view.currentIndex, GridView.Contain)
        }
        Connections {
            target: AppLauncherService
            function onOpenChanged() {
                if (!AppLauncherService.open) {
                    delay.stop()
                    worker.running = false
                    return
                }
                win.details = false
                input.clear()
                view.currentIndex = 0
                view.positionViewAtBeginning()
                input.forceActiveFocus()
            }
        }
        onNeedleChanged: {
            delay.stop()
            win.matches = []
            win.status = ""
            if (win.files && win.needle.length >= 2) {
                win.status = "Buscando…"
                delay.restart()
            }
        }
        Timer {
            id: delay
            interval: 260
            onTriggered: {
                if (worker.running) { restart(); return }
                worker.command = ["python3", decodeURIComponent(Qt.resolvedUrl("search.py").toString().slice(7)), win.needle]
                worker.running = true
            }
        }
        Process {
            id: worker
            stdout: StdioCollector {
                onStreamFinished: {
                    if (!text.trim()) return
                    try {
                        const data = JSON.parse(text)
                        if (data.query !== win.needle) return
                        win.matches = data.rows
                        win.status = data.limited ? "Busca parcial" : ""
                    } catch (e) { win.status = "Erro na busca" }
                }
            }
            onExited: (code, exitStatus) => {
                if (code !== 0 && win.files && !delay.running && win.needle.length >= 2)
                    win.status = "Confira python3 e search.py"
            }
        }
        Item {
            id: content
            anchors.fill: parent
            opacity: AppLauncherService.open ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: 150 } }
            Rectangle { anchors.fill: parent; color: "#80000000" }
            MouseArea { anchors.fill: parent; onClicked: AppLauncherService.open = false }
            Rectangle {
                id: panel
                anchors.centerIn: parent
                width: Math.min(parent.width - 32, (win.files || win.details) ? 890 : 780)
                height: Math.min(parent.height - 32, 474)
                scale: 0.97 + content.opacity * 0.03
                radius: 24
                color: Qt.alpha(Theme.background, 0.97)
                border.color: Qt.alpha(Theme.accent, 0.45)
                MouseArea { anchors.fill: parent }
                Text {
                    id: glass
                    x: 26; y: 23
                    text: "󰍉"
                    font.family: "JetBrainsMono Nerd Font"
                    font.pixelSize: 24
                    color: Theme.muted
                }
                TextInput {
                    id: input
                    x: 64; y: 0; height: 74; width: parent.width - 140
                    verticalAlignment: TextInput.AlignVCenter
                    color: Theme.text
                    font.pixelSize: 20
                    clip: true
                    focus: true
                    selectionColor: Theme.accent
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        visible: !input.text
                        text: "Buscar programa…"
                        font: input.font
                        color: Theme.muted
                    }
                    onTextChanged: {
                        AppLauncherService.query = /^f:/i.test(text.trim()) ? "" : text
                    }
                    Keys.onPressed: event => {
                        const k = event.key
                        if (k === Qt.Key_Escape) AppLauncherService.open = false
                        else if (k === Qt.Key_Return || k === Qt.Key_Enter) win.activate()
                        else if (k === Qt.Key_Tab) win.move(1)
                        else if (k === Qt.Key_Backtab) win.move(-1)
                        else if (k === Qt.Key_Down) win.move(view.cols)
                        else if (k === Qt.Key_Up) win.move(-view.cols)
                        else if (k === Qt.Key_Left && win.grid) win.move(-1)
                        else if (k === Qt.Key_Right && win.grid) win.move(1)
                        else if (k === Qt.Key_F2 && !win.files) win.details = !win.details
                        else if (k === Qt.Key_F && (event.modifiers & Qt.ControlModifier)) {
                            input.text = "f: "
                            input.cursorPosition = input.length
                        } else return
                        event.accepted = true
                    }
                }
                Text {
                    anchors.right: parent.right; anchors.rightMargin: 26; y: 20
                    text: ""; font.family: "JetBrainsMono Nerd Font"
                    color: Theme.accent; font.pixelSize: 29
                }
                Rectangle { x: 20; y: 73; width: parent.width - 40; height: 1; color: Theme.border }
                GridView {
                    id: view
                    x: 18; y: 86
                    width: win.split ? panel.width * 0.51 : panel.width - 36
                    height: panel.height - 146
                    readonly property bool tiles: win.grid && !win.split
                    readonly property int cols: tiles ? Math.max(1, Math.floor(width / 120)) : 1
                    cellWidth: Math.floor(width / cols)
                    cellHeight: tiles ? 110 : 65
                    clip: true
                    boundsBehavior: Flickable.StopAtBounds
                    model: win.entries
                    onModelChanged: {
                        currentIndex = 0
                        positionViewAtBeginning()
                    }
                    onTilesChanged: Qt.callLater(() => positionViewAtIndex(currentIndex, GridView.Contain))
                    delegate: Rectangle {
                        id: row
                        required property int index
                        required property var modelData
                        readonly property bool active: GridView.isCurrentItem
                        width: view.cellWidth - 4; height: view.cellHeight - 5
                        radius: 15
                        color: active ? Qt.alpha(Theme.accent, 0.19) : "transparent"
                        border.color: active ? Qt.alpha(Theme.accent, 0.56) : "transparent"
                        Behavior on color { ColorAnimation { duration: 100 } }
                        IconImage {
                            visible: !win.files
                            implicitSize: view.tiles ? 48 : 36
                            x: view.tiles ? (parent.width - width)/2 : 16
                            y: view.tiles ? 13 : 12
                            source: visible ? win.icon(row.modelData) : ""
                        }
                        Rectangle {
                            visible: win.files
                            x: 12; y: 11; width: 42; height: 38; radius: 9
                            color: Qt.alpha(Theme.accent, 0.14)
                            Text {
                                anchors.centerIn: parent
                                text: (row.modelData.name.split(".").pop() || "FILE").slice(0,4).toUpperCase()
                                textFormat: Text.PlainText
                                color: Theme.accent; font.bold: true; font.pixelSize: 12
                            }
                        }
                        Column {
                            x: view.tiles ? 5 : 66
                            width: parent.width - x - 6
                            y: view.tiles ? 70 : (parent.height - height)/2
                            spacing: 3
                            Text {
                                width: parent.width
                                text: row.modelData.name
                                textFormat: Text.PlainText
                                color: Theme.text
                                font.pixelSize: view.tiles ? 14 : 16
                                font.bold: row.active
                                horizontalAlignment: view.tiles ? Text.AlignHCenter : Text.AlignLeft
                                elide: Text.ElideRight
                            }
                            Text {
                                width: parent.width
                                visible: !view.tiles && !!text
                                text: win.description(row.modelData) || ""
                                textFormat: Text.PlainText
                                color: Theme.muted; font.pixelSize: 13
                                elide: Text.ElideMiddle
                            }
                        }
                        MouseArea {
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onPositionChanged: view.currentIndex = row.index
                            onClicked: { view.currentIndex = row.index; win.activate() }
                        }
                    }
                    Text {
                        anchors.centerIn: parent
                        visible: !view.count
                        color: Theme.muted
                        text: win.files && win.needle.length < 2 ? "Digite pelo menos 2 caracteres"
                            : win.status || "Nenhum resultado"
                    }
                }
                Rectangle {
                    x: view.x + view.width + 10; y: view.y
                    width: 1; height: view.height; color: Theme.border
                    visible: win.split
                }
                Item {
                    id: preview
                    x: view.x + view.width + 26; y: view.y
                    width: Math.max(0, panel.width - x - 20); height: view.height
                    visible: win.split && !!win.selected
                    readonly property var item: win.selected
                    readonly property bool photo: visible && win.files && !!item?.image
                    Column {
                        anchors.centerIn: parent
                        width: parent.width
                        spacing: 12
                        Item {
                            width: parent.width; height: Math.max(36, preview.height - 180)
                            Image {
                                id: picture
                                anchors.fill: parent
                                fillMode: Image.PreserveAspectFit
                                source: preview.photo ? preview.item.url : ""
                                asynchronous: true
                                sourceSize.width: 600
                                sourceSize.height: 400
                            }
                            IconImage {
                                anchors.centerIn: parent
                                implicitSize: Math.min(92, parent.height)
                                visible: !win.files
                                source: visible && preview.visible ? win.icon(preview.item) : ""
                            }
                            Text {
                                anchors.centerIn: parent
                                visible: win.files && (!preview.photo || picture.status === Image.Error)
                                text: ((preview.item?.name ?? "").split(".").pop() || "FILE").slice(0,4).toUpperCase()
                                textFormat: Text.PlainText
                                font.pixelSize: 32; font.bold: true; color: Theme.accent
                            }
                        }
                        Text {
                            width: parent.width; horizontalAlignment: Text.AlignHCenter
                            text: preview.item?.name ?? ""
                            textFormat: Text.PlainText
                            elide: Text.ElideMiddle
                            color: Theme.text; font.pixelSize: 22; font.bold: true
                        }
                        Text {
                            width: parent.width; horizontalAlignment: Text.AlignHCenter
                            text: preview.visible ? (win.description(preview.item) || "") : ""
                            textFormat: Text.PlainText
                            wrapMode: win.files ? Text.NoWrap : Text.Wrap
                            maximumLineCount: 3; elide: win.files ? Text.ElideMiddle : Text.ElideRight
                            color: Theme.muted; font.pixelSize: 13
                        }
                        Rectangle {
                            anchors.horizontalCenter: parent.horizontalCenter
                            width: 130; height: 38; radius: 12; color: Theme.accent
                            Text { anchors.centerIn: parent; text: "Abrir"; color: Theme.background; font.bold: true }
                            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: win.activate() }
                        }
                    }
                }
                Rectangle { x: 20; y: panel.height - 50; width: panel.width - 40; height: 1; color: Theme.border }
                Text {
                    width: parent.width - 32
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.bottom: parent.bottom; anchors.bottomMargin: 16
                    horizontalAlignment: Text.AlignHCenter
                    color: Theme.muted; font.pixelSize: 13; elide: Text.ElideRight
                    text: (win.files ? (win.status || "Arquivos") : "Ctrl+F   Arquivos      F2   Painel") +
                          "      ↑ ↓   Navegar      Enter   Abrir      Esc   Fechar"
                }
            }
        }
    }
}

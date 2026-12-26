import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import "../services"

Window {
    id: win
    title: (crumbs.length ? crumbs[crumbs.length-1].label : "Arquivos") + " — Archrice Files"
    visible: true
    width: 1250; height: 700
    minimumWidth: 540; minimumHeight: 380
    color: Theme.background

    signal request(var args)
    signal terminal(string folder)
    property string path: ""
    property string up: ""
    property var places: []
    property var crumbs: []
    property var items: []
    property var history: []
    property var recent: []
    property int cursor: -1
    property int target: -1
    property string action: ""
    property string message: ""
    property string space: ""
    property bool busy: false
    property bool hidden: false
    property bool tiles: true
    property bool preview: false
    property bool sidebar: true
    property bool filtering: false
    property bool editing: false
    property string clip: ""
    property string mode: ""
    property string question: ""
    property string origin: ""
    property string lastSelected: ""
    readonly property bool hasSidebar: sidebar && width >= 760
    readonly property bool hasPreview: preview && width >= 700
    readonly property bool ready: !busy && path !== ""
    readonly property string query: search.text.toLowerCase()
    readonly property var rows: items.filter(r => (hidden || !r.name.startsWith(".")) &&
        (!query || r.name.toLowerCase().includes(query)))
    readonly property var current: rows[view.currentIndex] ?? null
    readonly property color sideColor: Qt.tint(Theme.surface, Qt.alpha(Theme.text,0.026))
    readonly property color hoverColor: Qt.alpha(Theme.text,0.07)
    readonly property color lineColor: Qt.alpha(Theme.text,0.10)
    readonly property color activeColor: Qt.alpha(Theme.accent,0.18)
    readonly property bool shortcuts: !dialog.visible && !context.visible && !options.visible

    function bytes(n) {
        let i = 0
        while (n >= 1024 && i < 4) { n /= 1024; i++ }
        return n.toFixed(i ? 1 : 0) + " " + ["B","KiB","MiB","GiB","TiB"][i]
    }
    function send(kind, folder, source="", name="") {
        if (busy) return
        action = kind
        busy = true
        message = ""
        request([kind, folder, source, name])
    }
    function go(folder, index=-1) {
        if (busy || !folder) return
        target = index
        send("list",folder)
    }
    function receive(text) {
        let data
        try { data = JSON.parse(text) }
        catch (e) { data = {error:"Falha ao ler a resposta de archfiles.py. Confira python-gobject."} }
        busy = false
        if (data.error) {
            message = data.error
            view.forceActiveFocus()
            return
        }
        if (action === "open") { view.forceActiveFocus(); return }
        if (action !== "list") {
            if (action === "move") clip = ""
            go(path, cursor)
            return
        }
        const previous = path
        const change = previous !== data.path
        const keep = change ? previous : (current?.path ?? "")
        if (target >= 0) cursor = target
        else if (change) {
            history = history.slice(0, cursor + 1).concat([data.path])
            cursor = history.length - 1
        }
        editing = false
        if (change) { search.clear(); filtering = false }
        path = data.path
        address.text = path
        up = data.parent
        crumbs = data.crumbs
        items = data.rows
        places = data.places
        if (change && previous) {
            recent = [previous].concat(recent.filter(p => p !== previous)).slice(0,10)
        }
        space = bytes(data.free) + " livres"
        lastSelected = keep
        Qt.callLater(restoreSelection)
        view.forceActiveFocus()
    }
    function restoreSelection() {
        const i = rows.findIndex(r => r.path === lastSelected)
        view.currentIndex = rows.length ? Math.max(0,i) : -1
        if (i > 0) view.positionViewAtIndex(i, GridView.Contain)
        else view.positionViewAtBeginning()
    }
    Component.onCompleted: Qt.callLater(() => win.go("~"))
    function openItem(entry) {
        if (!entry || busy) return
        if (entry.folder) go(entry.path)
        else send("open",path,entry.path)
    }
    function mark(kind) {
        if (!current) return
        mode = kind
        clip = current.path
        message = ""
        view.forceActiveFocus()
    }
    function ask(kind) {
        if (!ready || (kind !== "mkdir" && !current)) return
        question = kind
        origin = kind === "mkdir" ? "" : current.path
        field.text = kind === "mkdir" ? "" : current.name
        dialog.open()
        if (kind !== "trash") { field.forceActiveFocus(); field.selectAll() }
        else cancelButton.forceActiveFocus()
    }
    function filter(show) {
        editing = false
        filtering = show
        if (show) { search.forceActiveFocus(); search.selectAll() }
        else { search.clear(); view.forceActiveFocus() }
    }
    function editPath() {
        filtering = false
        search.clear()
        address.text = path
        editing = true
        address.forceActiveFocus()
        address.selectAll()
    }
    function back() { if (cursor > 0) go(history[cursor-1],cursor-1) }
    function forward() { if (cursor+1 < history.length) go(history[cursor+1],cursor+1) }
    function select(i) { view.forceActiveFocus(); view.currentIndex = i; message = "" }

    component LabelText: Text {
        color: Theme.text
        textFormat: Text.PlainText
        font.pixelSize: 14
        elide: Text.ElideRight
    }
    component Field: TextField {
        color: Theme.text
        placeholderTextColor: Theme.muted
        selectionColor: Theme.accent
        selectedTextColor: Theme.background
        leftPadding: 12; rightPadding: 10
        implicitHeight: 36
        font.pixelSize: 14
        background: Rectangle {
            radius: 9; color: win.hoverColor
            border.color: parent.activeFocus ? Theme.accent : win.lineColor
        }
    }
    component Tool: Button {
        id: tool
        required property string glyph
        required property string hint
        property bool chosen: false
        implicitHeight: 36; implicitWidth: 36
        padding: 8
        opacity: enabled ? 1 : .32
        focusPolicy: Qt.NoFocus
        Accessible.name: hint
        ToolTip.visible: hovered && hint !== ""
        ToolTip.text: hint
        ToolTip.delay: 550
        contentItem: FilesGlyph {
            glyph: tool.glyph
            ink: tool.chosen ? Theme.accent : Theme.text
        }
        background: Rectangle {
            radius: 9
            color: tool.chosen || tool.down ? win.activeColor : tool.hovered ? win.hoverColor : "transparent"
        }
    }
    component Place: Button {
        id: place
        required property string glyph
        property string pathTo: ""
        property bool selected: pathTo !== "" && win.path === pathTo
        implicitHeight: 39
        leftPadding: 13; rightPadding: 10
        width: parent ? parent.width : 180
        focusPolicy: Qt.NoFocus
        onClicked: if (pathTo) win.go(pathTo)
        contentItem: RowLayout {
            spacing: 12
            FilesGlyph { glyph: place.glyph; ink: place.selected ? Theme.accent : Theme.text }
            LabelText {
                text: place.text
                color: place.selected ? Theme.accent : Theme.text
                font.weight: place.selected ? Font.DemiBold : Font.Normal
                Layout.fillWidth: true
            }
        }
        background: Rectangle {
            radius: 9
            color: place.selected ? win.activeColor : place.hovered ? win.hoverColor : "transparent"
        }
    }
    component Choice: MenuItem {
        id: choice
        implicitHeight: 35
        opacity: enabled ? 1 : 0.38
        contentItem: LabelText {
            text: choice.text; leftPadding: 10; rightPadding: 10
            verticalAlignment: Text.AlignVCenter
        }
        background: Rectangle {
            radius: 7; color: choice.highlighted ? win.activeColor : "transparent"
        }
    }
    component PopupMenu: Menu {
        padding: 6
        width: 242
        background: Rectangle { color: win.sideColor; radius: 12; border.color: win.lineColor }
    }
    component Command: Shortcut { enabled: win.shortcuts }
    Command { sequence: "Ctrl+L"; onActivated: win.editPath() }
    Command { sequence: "Ctrl+F"; onActivated: win.filter(true) }
    Command { sequence: "Ctrl+H"; onActivated: win.hidden = !win.hidden }
    Command { sequence: "Ctrl+B"; onActivated: win.sidebar = !win.sidebar }
    Command { sequence: "Ctrl+Shift+N"; onActivated: win.ask("mkdir") }
    Command { sequence: "F5"; onActivated: win.go(win.path || "~",win.cursor) }
    Command { sequence: "F4"; onActivated: win.preview = !win.preview }
    Command { sequence: "Ctrl+1"; onActivated: win.tiles = true }
    Command { sequence: "Ctrl+2"; onActivated: win.tiles = false }
    Command { sequence: "Alt+Left"; onActivated: win.back() }
    Command { sequence: "Alt+Right"; onActivated: win.forward() }
    Command { sequence: "Alt+Up"; onActivated: win.go(win.up) }
    Command { sequence: "Alt+Home"; onActivated: win.go("~") }

    // Side panels never participate in stretch distribution.
    Rectangle {
        id: side
        objectName: "sidebar"
        anchors.left: parent.left; anchors.top: parent.top; anchors.bottom: parent.bottom
        width: win.hasSidebar ? Math.min(244, Math.max(188, Math.round(win.width*.19))) : 0
        visible: win.hasSidebar; color: win.sideColor
        clip: true
        Item {
            id: sideTitle
            height: 58; width: parent.width
            FilesGlyph { x: 23; anchors.verticalCenter: parent.verticalCenter; glyph: "folder"; ink: Theme.accent; width: 22; height: 22 }
            LabelText { x: 56; anchors.verticalCenter: parent.verticalCenter; text: "Arquivos"; font.pixelSize: 16; font.bold: true }
            Tool {
                anchors.right: parent.right; anchors.rightMargin: 9; anchors.verticalCenter: parent.verticalCenter
                glyph: "menu"; hint: "Ocultar lateral  ·  Ctrl+B"; onClicked: win.sidebar = false
            }
        }
        Flickable {
            anchors.top: sideTitle.bottom; anchors.bottom: sideBottom.top
            width: parent.width; clip: true
            contentWidth: width; contentHeight: shortcutsColumn.height + 12
            boundsBehavior: Flickable.StopAtBounds
            ScrollBar.vertical: ScrollBar {}
            Column {
                id: shortcutsColumn
                x: 10; width: parent.width-20; spacing: 3
                Repeater {
                    model: win.places
                    Place {
                        required property var modelData
                        text: modelData.label; pathTo: modelData.path; glyph: modelData.icon
                    }
                }
                Item { width: parent.width; height: 20
                    Rectangle { anchors.centerIn: parent; width: parent.width-24; height: 1; color: win.lineColor }
                }
                Place { glyph: "disk"; text: "Sistema"; pathTo: "/" }
                Column {
                    width: parent.width
                    visible: recentPlaces.length > 0
                    readonly property var recentPlaces: win.recent.filter(p => p !== win.path && p !== "/" && (win.hidden || !p.includes("/.")) &&
                        !win.places.some(place => place.path === p)).slice(0,4)
                    LabelText {
                        height: 44; leftPadding: 13; verticalAlignment: Text.AlignVCenter
                        text: "Recentes"; font.pixelSize: 12; font.bold: true; color: Theme.muted
                    }
                    Repeater {
                        model: parent.recentPlaces
                        Place {
                            required property string modelData
                            glyph: "clock"; pathTo: modelData; text: modelData.split("/").pop()
                            ToolTip.visible: hovered; ToolTip.text: modelData; ToolTip.delay: 450
                        }
                    }
                }
            }
        }
        Column {
            id: sideBottom
            anchors.bottom: parent.bottom; anchors.bottomMargin: 12
            x: 10; width: parent.width-20; spacing: 5
            Place { glyph: "terminal"; text: "Abrir no Kitty"; enabled: win.ready; onClicked: win.terminal(win.path) }
            LabelText { text: win.space; font.pixelSize: 12; color: Theme.muted; leftPadding: 14; height: 24; verticalAlignment: Text.AlignVCenter }
        }
        Rectangle { width: 1; height: parent.height; anchors.right: parent.right; color: win.lineColor }
    }

    Item {
        id: main
        anchors.left: side.right; anchors.right: parent.right
        anchors.top: parent.top; anchors.bottom: parent.bottom
        RowLayout {
            id: toolbar
            anchors.left: parent.left; anchors.right: parent.right
            anchors.leftMargin: 11; anchors.rightMargin: 13; height: 58; spacing: 3
            Tool { visible: !win.hasSidebar; glyph: win.width >= 760 ? "menu" : "home"
                hint: win.width >= 760 ? "Mostrar lateral" : "Pasta pessoal"
                onClicked: { if (win.width >= 760) win.sidebar = true; else win.go("~") } }
            Tool { glyph: "back"; hint: "Voltar  ·  Alt+←"; enabled: win.cursor > 0; onClicked: win.back() }
            Tool { glyph: "next"; hint: "Avançar  ·  Alt+→"; enabled: win.cursor+1 < win.history.length; onClicked: win.forward() }
            Tool { glyph: "up"; hint: "Pasta acima  ·  Alt+↑"; enabled: win.path !== win.up; onClicked: win.go(win.up) }
            Item {
                Layout.fillWidth: true; Layout.minimumWidth: 75; Layout.leftMargin: 5; Layout.rightMargin: 5
                Layout.preferredHeight: 36
                Rectangle {
                    anchors.fill: parent; radius: 9; color: win.hoverColor
                    visible: !win.filtering && !win.editing
                    MouseArea { anchors.fill: parent; onClicked: win.editPath() }
                    RowLayout {
                        anchors.fill: parent; anchors.leftMargin: 10; anchors.rightMargin: 4; spacing: 2
                        FilesGlyph { glyph: win.crumbs[0]?.path === "/" ? "disk" : "home"; ink: Theme.muted; visible: parent.width > 140 }
                        Repeater {
                            model: {
                                const n = Math.max(1,Math.min(4, Math.floor(parent.width/155)))
                                return win.crumbs.slice(-n)
                            }
                            RowLayout {
                                required property var modelData
                                required property int index
                                Layout.minimumWidth: 0
                                Layout.maximumWidth: Math.min(230,crumb.implicitWidth + (index>0 ? 22 : 10))
                                spacing: 2
                                LabelText { text: "/"; color: Theme.muted; visible: index > 0 }
                                Button {
                                    id: crumb
                                    readonly property bool here: modelData.path === win.path
                                    Layout.minimumWidth: 0; Layout.fillWidth: true
                                    implicitHeight: 30
                                    leftPadding: 6; rightPadding: 6; focusPolicy: Qt.NoFocus
                                    contentItem: LabelText {
                                        text: modelData.label; color: crumb.here ? Theme.text : Theme.muted
                                        font.bold: crumb.here; verticalAlignment: Text.AlignVCenter; elide: Text.ElideMiddle
                                    }
                                    background: Rectangle { radius: 6; color: crumb.hovered ? win.hoverColor : "transparent" }
                                    onClicked: { if (here) win.editPath(); else win.go(modelData.path) }
                                }
                            }
                        }
                        Item { Layout.fillWidth: true; Layout.preferredWidth: 1 }
                        Tool { glyph: "dots"; hint: "Ações da pasta"; onClicked: options.popup() }
                    }
                }
                Field {
                    id: address
                    anchors.fill: parent; visible: win.editing
                    onAccepted: win.go(text)
                    Keys.onEscapePressed: { win.editing = false; view.forceActiveFocus() }
                }
                Field {
                    id: search
                    anchors.fill: parent; visible: win.filtering
                    placeholderText: "Pesquisar nesta pasta"
                    onAccepted: view.forceActiveFocus()
                    Keys.onEscapePressed: win.filter(false)
                }
            }
            Tool { glyph: win.filtering ? "close" : "search"; hint: "Pesquisar  ·  Ctrl+F"; chosen: win.filtering; onClicked: win.filter(!win.filtering) }
            Tool { glyph: win.tiles ? "list" : "grid"; hint: win.tiles ? "Ver lista" : "Ver grade"; onClicked: {win.tiles = !win.tiles; view.forceActiveFocus()} }
            Tool { visible: win.width >= 700; glyph: "panel"; hint: "Prévia  ·  F4"; chosen: win.hasPreview; onClicked: win.preview = !win.preview }
            Rectangle { Layout.preferredWidth: 1; Layout.preferredHeight: 20; color: win.lineColor; Layout.leftMargin: 4; Layout.rightMargin: 4 }
            Tool { glyph: "add"; hint: "Nova pasta  ·  Ctrl+Shift+N"; enabled: win.ready; onClicked: win.ask("mkdir") }
        }
        Rectangle { y: 57; height: 1; width: parent.width; color: win.lineColor }
        Rectangle {
            id: details
            objectName: "preview"
            anchors.top: toolbar.bottom; anchors.bottom: parent.bottom; anchors.right: parent.right
            width: win.hasPreview ? Math.min(288, Math.round(win.width*.24)) : 0
            visible: win.hasPreview; color: Theme.surface; clip: true
            Rectangle { width: 1; height: parent.height; color: win.lineColor }
            ColumnLayout {
                anchors.fill: parent; anchors.margins: 16; spacing: 12
                RowLayout {
                    LabelText { text: "Detalhes"; font.bold: true; Layout.fillWidth: true }
                    Tool { glyph: "close"; hint: "Fechar prévia"; onClicked: win.preview = false }
                }
                Item { Layout.fillHeight: true }
                FilesArtwork {
                    entry: win.hasPreview ? win.current : null
                    visible: !!win.current
                    Layout.preferredWidth: Math.min(details.width-32, win.current?.image ? 260 : 108)
                    Layout.preferredHeight: Math.min(details.height*.27, win.current?.image ? 218 : 108)
                    Layout.alignment: Qt.AlignHCenter
                }
                LabelText {
                    text: win.current?.name ?? "Sem seleção"
                    Layout.fillWidth: true; font.bold: true; font.pixelSize: 16
                    wrapMode: Text.WrapAnywhere; maximumLineCount: 2; horizontalAlignment: Text.AlignHCenter
                }
                LabelText {
                    Layout.fillWidth: true; color: Theme.muted; horizontalAlignment: Text.AlignHCenter
                    text: !win.current ? "" : win.current.link ? "Link simbólico" : win.current.folder ? "Pasta" : win.bytes(win.current.size)
                }
                LabelText {
                    Layout.fillWidth: true; color: Theme.muted; horizontalAlignment: Text.AlignHCenter
                    text: win.current ? Qt.formatDateTime(new Date(win.current.modified),"dd/MM/yyyy  hh:mm") : ""
                    visible: details.height > 368
                }
                Item { Layout.fillHeight: true }
                Button {
                    id: openButton
                    objectName: "openButton"
                    Layout.fillWidth: true; implicitHeight: 38
                    enabled: !!win.current && win.ready
                    opacity: enabled ? 1 : .42
                    contentItem: LabelText { text: "Abrir"; color: Theme.background; font.bold: true; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
                    background: Rectangle { color: Theme.accent; radius: 10 }
                    onClicked: win.openItem(win.current)
                }
            }
        }

        Item {
            id: status
            anchors.bottom: parent.bottom; anchors.left: parent.left; anchors.right: details.left
            height: 34
            Rectangle { width: parent.width; height: 1; color: win.lineColor }
            LabelText {
                anchors.left: parent.left; anchors.right: countLabel.left; anchors.verticalCenter: parent.verticalCenter
                anchors.leftMargin: 20; anchors.rightMargin: 14; font.pixelSize: 12
                color: win.clip ? Theme.accent : Theme.muted
                text: win.busy ? (win.action === "open" ? "Abrindo…" : "Processando…")
                    : win.clip ? (win.mode === "copy" ? "Copiar   " : "Mover   ") + win.clip
                    : win.current ? win.current.name + (win.current.folder ? "" : "   ·   " + win.bytes(win.current.size)) : ""
                elide: Text.ElideMiddle
            }
            LabelText {
                id: countLabel
                anchors.right: parent.right; anchors.rightMargin: 19; anchors.verticalCenter: parent.verticalCenter
                font.pixelSize: 12; color: Theme.muted
                text: (win.hidden ? "Ocultos visíveis    ·    " : "") + view.count + (view.count === 1 ? " item" : " itens")
            }
        }

        // A single stretchable center area, independent of the content's implicit width.
        GridView {
            id: view
            objectName: "files"
            anchors.top: toolbar.bottom; anchors.bottom: status.top
            anchors.left: parent.left; anchors.right: details.left
            anchors.topMargin: 10; anchors.bottomMargin: 4; anchors.leftMargin: 12; anchors.rightMargin: 6
            clip: true; focus: true
            model: win.rows
            readonly property int columns: win.tiles ? Math.max(1,Math.floor((width-8)/149)) : 1
            cellWidth: Math.max(1,Math.floor((width-8)/columns))
            cellHeight: win.tiles ? 150 : 49
            boundsBehavior: Flickable.StopAtBounds
            ScrollBar.vertical: ScrollBar {}
            onModelChanged: { currentIndex = win.rows.length ? 0 : -1; positionViewAtBeginning() }
            onCellHeightChanged: Qt.callLater(() => {if (currentIndex>=0) positionViewAtIndex(currentIndex,GridView.Contain)})
            Keys.onPressed: event => {
                const k = event.key
                const ctrl = event.modifiers & Qt.ControlModifier
                if (k === Qt.Key_Return || k === Qt.Key_Enter) win.openItem(win.current)
                else if (k === Qt.Key_Backspace) win.go(win.up)
                else if (k === Qt.Key_F2) win.ask("rename")
                else if (k === Qt.Key_Delete) win.ask("trash")
                else if (ctrl && k === Qt.Key_C) win.mark("copy")
                else if (ctrl && k === Qt.Key_X) win.mark("move")
                else if (ctrl && k === Qt.Key_V && win.clip) win.send(win.mode,win.path,win.clip)
                else if (k === Qt.Key_Escape) { win.clip = ""; win.message = ""; win.filter(false) }
                else if (k === Qt.Key_Menu && win.current) context.popup()
                else return
                event.accepted = true
            }
            MouseArea {
                // The content item scrolls, including the empty part of a short listing.
                width: view.width; height: Math.max(view.height,view.contentHeight)
                z: -1
                acceptedButtons: Qt.RightButton | Qt.LeftButton
                onClicked: e => {
                    win.select(-1)
                    if (e.button === Qt.RightButton) options.popup()
                }
            }
            delegate: Item {
                id: tile
                required property var modelData
                required property int index
                objectName: "tile-" + index
                width: view.cellWidth; height: view.cellHeight
                readonly property bool chosen: GridView.isCurrentItem
                opacity: win.mode === "move" && win.clip === modelData.path ? .55 : 1
                Rectangle {
                    anchors.fill: parent; anchors.margins: win.tiles ? 5 : 2
                    radius: win.tiles ? 13 : 9
                    color: tile.chosen ? win.activeColor : mouse.containsMouse ? win.hoverColor : "transparent"
                    border.color: tile.chosen ? Qt.alpha(Theme.accent,.28) : "transparent"
                    Behavior on color { ColorAnimation { duration: 90 } }
                }
                FilesArtwork {
                    entry: tile.modelData
                    width: win.tiles ? (entry.image ? 118 : 80) : 33
                    height: win.tiles ? 80 : 33
                    x: win.tiles ? (parent.width-width)/2 : 13; y: win.tiles ? 16 : 8
                }
                LabelText {
                    text: tile.modelData.name
                    x: win.tiles ? 12 : 60; y: win.tiles ? 101 : (parent.height-height)/2
                    width: Math.max(1,parent.width - (win.tiles ? 24 : (view.width > 600 ? 333 : 166)))
                    horizontalAlignment: win.tiles ? Text.AlignHCenter : Text.AlignLeft
                    wrapMode: win.tiles ? Text.WrapAtWordBoundaryOrAnywhere : Text.NoWrap
                    maximumLineCount: win.tiles ? 2 : 1
                    elide: win.tiles ? Text.ElideRight : Text.ElideMiddle
                    font.weight: tile.chosen ? Font.DemiBold : Font.Normal
                }
                LabelText {
                    visible: !win.tiles; color: Theme.muted; font.pixelSize: 13
                    anchors.right: parent.right; anchors.rightMargin: view.width > 600 ? 182 : 14
                    anchors.verticalCenter: parent.verticalCenter
                    text: tile.modelData.folder ? "Pasta" : win.bytes(tile.modelData.size)
                }
                LabelText {
                    visible: !win.tiles && view.width > 600; color: Theme.muted; font.pixelSize: 13
                    anchors.right: parent.right; anchors.rightMargin: 14; anchors.verticalCenter: parent.verticalCenter
                    text: Qt.formatDateTime(new Date(tile.modelData.modified),"dd/MM/yyyy  hh:mm")
                }
                MouseArea {
                    id: mouse
                    anchors.fill: parent; hoverEnabled: true
                    acceptedButtons: Qt.RightButton | Qt.LeftButton
                    onPressed: e => { if (!win.busy) win.select(tile.index) }
                    onClicked: e => { if (!win.busy && e.button === Qt.RightButton) context.popup() }
                    onDoubleClicked: e => {
                        if (e.button === Qt.LeftButton) win.openItem(tile.modelData)
                    }
                    ToolTip.visible: containsMouse && !context.visible && tile.modelData.name.length > 26
                    ToolTip.text: tile.modelData.name; ToolTip.delay: 850
                }
            }
            Column {
                anchors.centerIn: parent; spacing: 14; visible: !view.count
                FilesGlyph { anchors.horizontalCenter: parent.horizontalCenter; glyph: "folder"; ink: Theme.muted; width: 46; height: 46 }
                LabelText {
                    text: win.busy ? "Carregando…" : win.query ? "Nenhum resultado" : "Nenhum item visível"
                    color: Theme.muted
                }
            }
        }
        Rectangle {
            visible: win.message !== ""
            anchors.left: view.left; anchors.right: view.right; anchors.bottom: view.bottom
            height: Math.max(50,notice.height+24); radius: 12; color: win.sideColor
            border.color: Theme.accent
            MouseArea { anchors.fill: parent }
            LabelText {
                id: notice
                anchors.verticalCenter: parent.verticalCenter; x: 16; width: parent.width-65
                wrapMode: Text.WrapAnywhere; maximumLineCount: 4; text: win.message
            }
            Tool {
                anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter
                glyph: "close"; hint: "Fechar"; onClicked: win.message = ""
            }
        }
    }

    PopupMenu {
        id: context
        Choice { text: "Abrir"; objectName: "context-open"; onTriggered: win.openItem(win.current) }
        Choice { text: "Copiar"; onTriggered: win.mark("copy") }
        Choice { text: "Recortar"; onTriggered: win.mark("move") }
        Choice { text: "Colar nesta pasta"; enabled: !!win.clip; onTriggered: win.send(win.mode,win.path,win.clip) }
        Choice { text: "Renomear"; onTriggered: win.ask("rename") }
        Choice { text: "Mover para a lixeira"; onTriggered: win.ask("trash") }
    }
    PopupMenu {
        id: options
        Choice { text: "Nova pasta"; onTriggered: win.ask("mkdir") }
        Choice { text: "Colar"; enabled: !!win.clip; onTriggered: win.send(win.mode,win.path,win.clip) }
        Choice { text: "Editar caminho"; onTriggered: win.editPath() }
        Choice { text: "Atualizar"; onTriggered: win.go(win.path || "~",win.cursor) }
        Choice { text: win.hidden ? "Esconder ocultos" : "Mostrar ocultos"; onTriggered: win.hidden = !win.hidden }
        Choice { text: "Abrir no Kitty"; enabled: win.ready; onTriggered: win.terminal(win.path) }
    }
    Dialog {
        id: dialog
        anchors.centerIn: parent; width: 400; modal: true; padding: 20
        background: Rectangle { color: win.sideColor; radius: 16; border.color: win.lineColor }
        contentItem: ColumnLayout {
            spacing: 14
            LabelText {
                Layout.fillWidth: true; wrapMode: Text.WrapAnywhere; maximumLineCount: 5
                font.pixelSize: 16; font.bold: true
                text: win.question === "trash" ? "Mover “" + field.text + "” para a lixeira?" : win.question === "mkdir" ? "Nova pasta" : "Renomear"
            }
            Field { id: field; visible: win.question !== "trash"; Layout.fillWidth: true; onAccepted: dialog.accept() }
            RowLayout {
                Item { Layout.fillWidth: true }
                Button { id: cancelButton; text: "Cancelar"; onClicked: dialog.reject() }
                Button { text: win.question === "trash" ? "Mover para lixeira" : "Salvar"; onClicked: dialog.accept() }
            }
        }
        onAccepted: win.send(win.question,win.path,win.origin,field.text)
    }
}

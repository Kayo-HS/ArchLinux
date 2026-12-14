import Quickshell
import QtQuick
import QtQuick.Layouts
import "../services"

// Calendário em duas colunas: o mês à esquerda e, à direita, o clima e os
// lembretes do dia escolhido, com um formulário pra adicionar mais.
// Abre centralizado embaixo do relógio.
PopupWindow {
    id: root

    required property var agenda
    required property var weather
    required property var bar
    property bool open: false

    // "Agora" (atualizado enquanto o popup está aberto)
    property var now: new Date()

    // Primeiro dia do mês exibido
    property var viewDate: monthStart(new Date())

    // Dia escolhido (meia-noite desse dia)
    property var selected: startOfDay(new Date())

    // Horário do lembrete novo
    property int newHour: 9
    property int newMinute: 0

    readonly property int viewYear: viewDate.getFullYear()
    readonly property int viewMonth: viewDate.getMonth()

    // Dia da semana do dia 1 (0 = domingo): quantas células do mês anterior
    // aparecem antes dele
    readonly property int firstWeekday: viewDate.getDay()

    readonly property bool selectedIsToday: sameDay(selected, now)

    // O horário escolhido já passou (um lembrete assim nunca tocaria)
    readonly property bool pastTime:
        new Date(selected.getFullYear(), selected.getMonth(), selected.getDate(), newHour, newMinute)
        < new Date(now.getFullYear(), now.getMonth(), now.getDate(), now.getHours(), now.getMinutes())

    // Os "agenda.reminders;" e "weather.daily;" fazem o binding reavaliar
    // quando a lista ou a previsão mudam
    readonly property var dayItems: {
        agenda.reminders
        return agenda.forDay(agenda.dayKey(selected))
    }

    readonly property var dayWeather: {
        weather.daily
        return weather.forDate(selected)
    }

    readonly property var monthNames: [
        "Janeiro", "Fevereiro", "Março", "Abril", "Maio", "Junho",
        "Julho", "Agosto", "Setembro", "Outubro", "Novembro", "Dezembro"
    ]

    readonly property var weekdayNames: ["D", "S", "T", "Q", "Q", "S", "S"]

    readonly property var weekdayLong: [
        "Domingo", "Segunda-feira", "Terça-feira", "Quarta-feira",
        "Quinta-feira", "Sexta-feira", "Sábado"
    ]

    grabFocus: true
    anchor.window: bar
    anchor.rect.x: (bar.width - implicitWidth) / 2
    anchor.rect.y: bar.implicitHeight + 6
    implicitWidth: 636
    implicitHeight: 400
    color: "transparent"
    visible: open

    // Se o popup for fechado clicando fora, mantém "open" sincronizado
    onVisibleChanged: if (!visible) open = false

    // Toda vez que abre: volta pra hoje e confere a previsão
    onOpenChanged: if (open) startVisit()

    function startOfDay(d) {
        return new Date(d.getFullYear(), d.getMonth(), d.getDate())
    }

    function monthStart(d) {
        return new Date(d.getFullYear(), d.getMonth(), 1)
    }

    function sameDay(a, b) {
        return a.getFullYear() === b.getFullYear()
            && a.getMonth() === b.getMonth()
            && a.getDate() === b.getDate()
    }

    function shiftMonth(delta) {
        // O Date resolve sozinho a virada de ano
        viewDate = new Date(viewYear, viewMonth + delta, 1)
    }

    // Horário sugerido: próxima hora cheia se for hoje, 9h nos outros dias.
    // Se já tem um nome digitado, mantém o horário que a pessoa mexeu.
    function freshTime() {
        if (nameField.text !== "")
            return

        newMinute = 0
        newHour = selectedIsToday ? Math.min(23, now.getHours() + 1) : 9
    }

    function startVisit() {
        now = new Date()
        selected = startOfDay(now)
        viewDate = monthStart(now)
        freshTime()
        weather.refreshIfStale()
    }

    function goToday() {
        startVisit()
    }

    // Escolhe um dia; se for de outro mês, o calendário vai pra esse mês
    function pick(date) {
        selected = startOfDay(date)

        if (date.getMonth() !== viewMonth || date.getFullYear() !== viewYear)
            viewDate = monthStart(date)

        freshTime()
    }

    function submit() {
        const name = nameField.text.trim()

        if (name === "" || pastTime)
            return

        agenda.add(agenda.dayKey(selected), newHour, newMinute, name)
        nameField.text = ""
        freshTime()
    }

    Timer {
        interval: 30000
        running: root.visible
        repeat: true
        onTriggered: root.now = new Date()
    }

    Rectangle {
        anchors.fill: parent
        radius: 10
        color: Theme.background
        border.width: 1
        border.color: Theme.border

        RowLayout {
            anchors.fill: parent
            anchors.margins: 12
            spacing: 12

            //===========================================
            // Esquerda: o mês
            //===========================================
            Rectangle {
                Layout.preferredWidth: 300
                Layout.fillHeight: true
                radius: 16
                color: Theme.card

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 16
                    spacing: 8

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 6

                        PopupText {
                            Layout.fillWidth: true
                            text: root.monthNames[root.viewMonth] + " " + root.viewYear
                            color: Theme.foreground
                            font.pixelSize: 14
                            font.bold: true
                            elide: Text.ElideRight
                        }

                        NavButton {
                            label: "‹"
                            fontSize: 20
                            onClicked: root.shiftMonth(-1)
                        }

                        NavButton {
                            implicitWidth: 52
                            label: "Hoje"
                            onClicked: root.goToday()
                        }

                        NavButton {
                            label: "›"
                            fontSize: 20
                            onClicked: root.shiftMonth(1)
                        }
                    }

                    // Dias da semana
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 2
                        uniformCellSizes: true

                        Repeater {
                            model: root.weekdayNames

                            delegate: PopupText {
                                required property string modelData

                                Layout.fillWidth: true
                                horizontalAlignment: Text.AlignHCenter
                                text: modelData
                                color: Theme.muted
                                font.bold: true
                            }
                        }
                    }

                    // 6 semanas x 7 dias (42 células, o tamanho nunca muda)
                    Item {
                        Layout.fillWidth: true
                        Layout.fillHeight: true

                        GridLayout {
                            anchors.fill: parent
                            columns: 7
                            rowSpacing: 2
                            columnSpacing: 2
                            uniformCellWidths: true
                            uniformCellHeights: true

                            Repeater {
                                model: 42

                                delegate: Rectangle {
                                    id: cell

                                    required property int index

                                    // O Date aceita dia fora do intervalo (0, -3, 35...)
                                    // e calcula o mês vizinho certo
                                    readonly property var cellDate:
                                        new Date(root.viewYear, root.viewMonth, index - root.firstWeekday + 1)

                                    readonly property bool inMonth:
                                        cellDate.getMonth() === root.viewMonth

                                    readonly property bool isToday:
                                        root.sameDay(cellDate, root.now)

                                    readonly property bool isSelected:
                                        root.sameDay(cellDate, root.selected)

                                    readonly property bool hasItems:
                                        !!root.agenda.daysWithItems[root.agenda.dayKey(cellDate)]

                                    Layout.fillWidth: true
                                    Layout.fillHeight: true

                                    radius: 8
                                    color: isToday ? Theme.accent
                                         : (isSelected || cellArea.containsMouse) ? Theme.surface
                                         : "transparent"
                                    border.width: isSelected && !isToday ? 1 : 0
                                    border.color: Theme.accent

                                    PopupText {
                                        anchors.centerIn: parent
                                        text: cell.cellDate.getDate()
                                        font.pixelSize: 13
                                        font.bold: cell.isToday || cell.isSelected
                                        color: cell.isToday ? Theme.background
                                             : cell.inMonth ? Theme.text
                                             : Theme.muted
                                        opacity: cell.inMonth || cell.isToday ? 1 : 0.5
                                    }

                                    // Pontinho: o dia tem lembrete
                                    Rectangle {
                                        visible: cell.hasItems
                                        anchors.horizontalCenter: parent.horizontalCenter
                                        anchors.bottom: parent.bottom
                                        anchors.bottomMargin: 5
                                        width: 4
                                        height: 4
                                        radius: 2
                                        color: cell.isToday ? Theme.background : Theme.accent
                                    }

                                    MouseArea {
                                        id: cellArea
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: root.pick(cell.cellDate)
                                    }
                                }
                            }
                        }

                        // Rodinha troca de mês. Não pega cliques, só o scroll.
                        // O acumulador evita pular vários meses no touchpad.
                        MouseArea {
                            id: wheelArea

                            property real accum: 0

                            anchors.fill: parent
                            acceptedButtons: Qt.NoButton

                            onWheel: wheel => {
                                accum += wheel.angleDelta.y

                                if (Math.abs(accum) >= 120) {
                                    root.shiftMonth(accum > 0 ? -1 : 1)
                                    accum = 0
                                }
                            }
                        }
                    }
                }
            }

            //===========================================
            // Direita: clima + lembretes do dia
            //===========================================
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredWidth: 300
                Layout.fillHeight: true
                radius: 16
                color: Theme.card

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 16
                    spacing: 10

                    // Cabeçalho do dia
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 0

                        PopupText {
                            Layout.fillWidth: true
                            text: root.weekdayLong[root.selected.getDay()]
                            color: Theme.foreground
                            font.pixelSize: 18
                            font.bold: true
                            elide: Text.ElideRight
                        }

                        PopupText {
                            Layout.fillWidth: true
                            color: Theme.muted
                            elide: Text.ElideRight
                            text: {
                                const n = root.dayItems.length
                                const date = root.selected.getDate() + " de "
                                    + root.monthNames[root.selected.getMonth()].toLowerCase()
                                    + " de " + root.selected.getFullYear()

                                if (n === 0)
                                    return date

                                return date + "  ·  " + n + (n === 1 ? " lembrete" : " lembretes")
                            }
                        }
                    }

                    // Clima do dia escolhido
                    Rectangle {
                        Layout.fillWidth: true
                        implicitHeight: 52
                        radius: 12
                        color: Theme.surface

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 14
                            anchors.rightMargin: 14
                            spacing: 12

                            PopupText {
                                text: root.dayWeather
                                    ? root.weather.info(root.dayWeather.code).glyph
                                    : root.weather.glyph(0xF0590)
                                color: root.dayWeather ? Theme.accent : Theme.muted
                                font.pixelSize: 24
                            }

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 0

                                PopupText {
                                    Layout.fillWidth: true
                                    elide: Text.ElideRight
                                    font.bold: true
                                    text: root.dayWeather
                                        ? root.weather.info(root.dayWeather.code).text
                                        : (root.weather.ready ? "Sem previsão pra esse dia" : "Previsão indisponível")
                                    color: root.dayWeather ? Theme.text : Theme.muted
                                }

                                PopupText {
                                    Layout.fillWidth: true
                                    visible: root.dayWeather !== null
                                    elide: Text.ElideRight
                                    color: Theme.muted
                                    font.pixelSize: 11
                                    text: root.dayWeather
                                        ? (root.selectedIsToday ? "Agora " + root.weather.currentTemp + "°  ·  " : "")
                                          + "Chuva " + root.dayWeather.rain + "%"
                                        : ""
                                }
                            }

                            PopupText {
                                visible: root.dayWeather !== null
                                text: root.dayWeather ? root.dayWeather.max + "° / " + root.dayWeather.min + "°" : ""
                                font.pixelSize: 14
                                font.bold: true
                            }
                        }
                    }

                    // Lembretes do dia
                    Item {
                        Layout.fillWidth: true
                        Layout.fillHeight: true

                        ListView {
                            id: list

                            anchors.fill: parent
                            clip: true
                            spacing: 4
                            model: root.dayItems

                            delegate: Rectangle {
                                id: item

                                required property var modelData

                                width: ListView.view.width
                                height: 40
                                radius: 7
                                color: Theme.surface

                                RowLayout {
                                    anchors.fill: parent
                                    anchors.leftMargin: 10
                                    anchors.rightMargin: 6
                                    spacing: 10

                                    PopupText {
                                        text: root.agenda.timeText(item.modelData)
                                        color: Theme.accent
                                        font.bold: true
                                    }

                                    PopupText {
                                        Layout.fillWidth: true
                                        text: item.modelData.name
                                        elide: Text.ElideRight
                                    }

                                    // Apagar
                                    Rectangle {
                                        implicitWidth: 26
                                        implicitHeight: 26
                                        radius: 13
                                        color: delArea.containsMouse ? Theme.border : "transparent"

                                        PopupText {
                                            anchors.centerIn: parent
                                            text: "×"
                                            color: Theme.muted
                                            font.pixelSize: 16
                                        }

                                        MouseArea {
                                            id: delArea
                                            anchors.fill: parent
                                            hoverEnabled: true
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: root.agenda.remove(item.modelData.id)
                                        }
                                    }
                                }
                            }
                        }

                        ColumnLayout {
                            anchors.centerIn: parent
                            visible: list.count === 0
                            spacing: 4

                            PopupText {
                                Layout.alignment: Qt.AlignHCenter
                                text: String.fromCodePoint(0xF00ED)
                                color: Theme.muted
                                font.pixelSize: 26
                            }

                            PopupText {
                                Layout.alignment: Qt.AlignHCenter
                                text: "Dia livre"
                                color: Theme.muted
                                font.pixelSize: 13
                            }
                        }
                    }

                    // Novo lembrete
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 8

                        Rectangle {
                            Layout.fillWidth: true
                            implicitHeight: 38
                            radius: 7
                            color: Theme.surface
                            border.width: nameField.activeFocus ? 1 : 0
                            border.color: Theme.accent

                            PopupText {
                                anchors.verticalCenter: parent.verticalCenter
                                x: 10
                                visible: nameField.text === ""
                                text: "Novo lembrete..."
                                color: Theme.muted
                            }

                            TextInput {
                                id: nameField

                                anchors.fill: parent
                                anchors.leftMargin: 10
                                anchors.rightMargin: 10
                                verticalAlignment: TextInput.AlignVCenter
                                clip: true

                                color: Theme.foreground
                                font.pixelSize: 12
                                font.family: "JetBrainsMono Nerd Font"

                                onAccepted: root.submit()
                            }
                        }

                        PopupText {
                            Layout.fillWidth: true
                            visible: root.pastTime && nameField.text.trim() !== ""
                            text: root.selectedIsToday ? "Esse horário já passou" : "Esse dia já passou"
                            color: Theme.danger
                            font.pixelSize: 11
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 8

                            Rectangle {
                                implicitWidth: timeRow.implicitWidth + 20
                                implicitHeight: 36
                                radius: 18
                                color: Theme.surface

                                Row {
                                    id: timeRow

                                    anchors.centerIn: parent
                                    spacing: 2

                                    TimeDigit {
                                        id: hourDigit

                                        value: root.newHour
                                        span: 24
                                        nextDigit: minuteDigit
                                        onTyped: v => { root.newHour = v }
                                        onAccepted: root.submit()
                                    }

                                    PopupText {
                                        anchors.verticalCenter: parent.verticalCenter
                                        text: ":"
                                        color: Theme.muted
                                        font.bold: true
                                    }

                                    TimeDigit {
                                        id: minuteDigit

                                        value: root.newMinute
                                        span: 60
                                        onTyped: v => { root.newMinute = v }
                                        onAccepted: root.submit()
                                    }
                                }
                            }

                            Item {
                                Layout.fillWidth: true
                            }

                            Rectangle {
                                id: addButton

                                readonly property bool canAdd:
                                    nameField.text.trim() !== "" && !root.pastTime

                                implicitWidth: 110
                                implicitHeight: 36
                                radius: 7
                                color: Theme.accent
                                opacity: canAdd ? 1 : 0.4

                                PopupText {
                                    anchors.centerIn: parent
                                    text: "Adicionar"
                                    color: Theme.background
                                    font.bold: true
                                }

                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: addButton.canAdd ? Qt.PointingHandCursor : Qt.ArrowCursor
                                    onClicked: root.submit()
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}

import Quickshell
import Quickshell.Io
import QtQuick

// Lembretes do calendário. Ficam salvos em
// ~/.local/share/quickshell-agenda/agenda.json e avisam com notify-send
// quando chega a hora.
Scope {
    id: root

    readonly property string dir: Quickshell.env("HOME") + "/.local/share/quickshell-agenda"
    readonly property string file: dir + "/agenda.json"

    // Cada lembrete: { id, key (AAAAMMDD), hour, minute, name }
    property var reminders: []

    // { AAAAMMDD: true } dos dias que têm lembrete (os pontinhos do calendário)
    readonly property var daysWithItems: {
        const map = {}
        for (const r of reminders)
            map[r.key] = true
        return map
    }

    // Lembretes que já avisaram, pra não repetir o aviso no mesmo minuto
    property var fired: ({})

    // 14/12/2026 vira 20261214
    function dayKey(date) {
        return date.getFullYear() * 10000 + (date.getMonth() + 1) * 100 + date.getDate()
    }

    function timeText(r) {
        return String(r.hour).padStart(2, "0") + ":" + String(r.minute).padStart(2, "0")
    }

    // Lembretes de um dia, em ordem de horário
    function forDay(key) {
        return reminders
            .filter(r => r.key === key)
            .sort((a, b) => (a.hour * 60 + a.minute) - (b.hour * 60 + b.minute))
    }

    function add(key, hour, minute, name) {
        reminders = reminders.concat([{
            id: Date.now() * 1000 + Math.floor(Math.random() * 1000),
            key: key,
            hour: hour,
            minute: minute,
            name: name
        }])
        save()
    }

    function remove(id) {
        reminders = reminders.filter(r => r.id !== id)
        save()
    }

    function save() {
        store.setText(JSON.stringify(reminders, null, 2))
    }

    function load(content) {
        try {
            const data = JSON.parse(content)
            if (Array.isArray(data))
                reminders = data
        } catch (e) {
            console.warn("agenda: arquivo inválido, começando vazio")
        }
    }

    // Avisa os lembretes cujo horário é o minuto atual
    function checkDue() {
        const n = new Date()

        for (const r of reminders) {
            if (fired[r.id])
                continue

            if (r.key === dayKey(n) && r.hour === n.getHours() && r.minute === n.getMinutes()) {
                fired[r.id] = true
                Quickshell.execDetached([
                    "notify-send", "-a", "Agenda", "--",
                    "Lembrete · " + timeText(r), r.name
                ])
            }
        }
    }

    FileView {
        id: store

        path: root.file

        onLoaded: root.load(text())
        // Primeira execução: o arquivo ainda não existe
        onLoadFailed: error => root.reminders = []
    }

    Timer {
        interval: 15000
        running: true
        repeat: true
        triggeredOnStart: true

        onTriggered: root.checkDue()
    }

    // Garante que a pasta existe antes do primeiro save
    Component.onCompleted: Quickshell.execDetached(["mkdir", "-p", root.dir])
}

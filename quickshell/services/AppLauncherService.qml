pragma Singleton

import Quickshell
import QtQuick

// Lista os programas instalados (.desktop), filtra pela busca e abre o escolhido.
Singleton {
    id: root

    // Lançador aberto? Texto digitado na busca
    property bool open: false
    property string query: ""

    function toggle() { open = !open }

    function launch(entry) {
        if (!entry)
            return

        open = false
        entry.execute()
    }

    // Menor = melhor; -1 = não combina
    function score(entry, q) {
        const name = (entry.name ?? "").toLowerCase()

        if (name.startsWith(q))
            return 0
        if (name.includes(" " + q))
            return 1
        if (name.includes(q))
            return 2

        const extra = [
            entry.genericName ?? "",
            entry.comment ?? "",
            Array.from(entry.keywords ?? []).join(" ")
        ].join(" ").toLowerCase()

        return extra.includes(q) ? 3 : -1
    }

    // Resultados já ordenados
    readonly property var results: {
        const apps = Array.from(DesktopEntries.applications.values)
            .filter(a => !a.noDisplay)

        const q = query.trim().toLowerCase()

        if (q === "")
            return apps.sort((a, b) => a.name.localeCompare(b.name))

        return apps
            .map(a => ({ entry: a, score: score(a, q) }))
            .filter(r => r.score >= 0)
            .sort((a, b) => a.score - b.score || a.entry.name.localeCompare(b.entry.name))
            .map(r => r.entry)
    }
}

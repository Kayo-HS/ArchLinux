import Quickshell
import Quickshell.Io
import QtQuick

// Ações de energia: bloquear, suspender, sair, reiniciar e desligar.
// Ações perigosas pedem uma segunda confirmação (clique de novo em 4s).
Scope {
    id: root

    // Comando que bloqueia a tela (o botão some se não estiver instalado)
    readonly property var lockCommand: ["qs", "-p", Quickshell.env("HOME") + "/.config/archrice/quickshell/lock.qml"]

    property bool lockAvailable: false

    // Ação aguardando confirmação ("" = nenhuma)
    property string pending: ""

    readonly property var actions: [
        {
            id: "lock", label: "Bloquear", icon: 0xF033E,
            danger: false, confirm: false,
            command: lockCommand
        },
        {
            id: "suspend", label: "Suspender", icon: 0xF04B2,
            danger: false, confirm: false,
            command: ["systemctl", "suspend"]
        },
        {
            // Mesmo comando atalho SUPER + Q
            id: "logout", label: "Sair da sessão", icon: 0xF0343,
            danger: true, confirm: true,
            command: ["bash", "-c",
                "command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch 'hl.dsp.exit()'"]
        },
        {
            id: "reboot", label: "Reiniciar", icon: 0xF0709,
            danger: true, confirm: true,
            command: ["systemctl", "reboot"]
        },
        {
            id: "shutdown", label: "Desligar", icon: 0xF0425,
            danger: true, confirm: true,
            command: ["systemctl", "poweroff"]
        }
    ]

    readonly property var visibleActions:
        actions.filter(a => a.id !== "lock" || lockAvailable)

    // Devolve true quando a ação foi executada (o popup pode fechar)
    property var spellOwner: null
    Timer {
        id: spellTimer
        interval: 1150
        onTriggered: {
            const popup = root.spellOwner
            root.spellOwner = null
            if (popup && popup.open) popup.open = false
        }
    }

    function request(action, owner) {
        if (spellTimer.running) return false
        if (farewellOwner || sleepOwner || portalOwner || maskOwner) return false
        if (action.confirm && pending !== action.id) {
            pending = action.id
            confirmTimer.restart()
            return false
        }

        cancel()
        if (action.id === "lock" && owner && owner.open) {
            // O processo destacado independe do popup e da reprodução do GIF.
            Quickshell.execDetached(["/usr/bin/bash", "-c",
                'sleep "$1"; shift; exec "$@"', "kuro-lock",
                String(spellTimer.interval / 1000)].concat(action.command))
            spellOwner = owner
            spellTimer.start()
            return false
        }
        if (action.id === "logout") {
            if (!owner || !owner.open) return false
            maskOwner = owner
            maskTimeout.start()
            return false
        }
        if (action.id === "reboot") {
            if (!owner || !owner.open) return false
            portalOwner = owner
            portalTimeout.start()
            return false
        }
        if (action.id === "suspend") {
            if (!owner || !owner.open) return false
            sleepOwner = owner
            return false
        }
        if (action.id === "shutdown") {
            if (owner && owner.open) farewellOwner = owner
            return false
        }
        Quickshell.execDetached(action.command)
        return true
    }

    property var maskOwner: null
    Timer {
        id: maskTimeout
        interval: 8000
        onTriggered: if (root.maskOwner) root.cancel()
    }

    function finishMask(owner) {
        if (!owner || maskOwner !== owner || !owner.open) return false
        const action = actions.find(a => a.id === "logout")
        cancel()
        if (!action) return false
        Quickshell.execDetached(action.command)
        return true
    }

    property var portalOwner: null
    Timer {
        id: portalTimeout
        interval: 8000
        onTriggered: if (root.portalOwner) root.cancel()
    }

    function finishPortal(owner) {
        if (!owner || portalOwner !== owner || !owner.open) return false
        const action = actions.find(a => a.id === "reboot")
        cancel()
        if (!action) return false
        Quickshell.execDetached(action.command)
        return true
    }

    property var sleepOwner: null

    function finishSleep(owner) {
        if (!owner || sleepOwner !== owner || !owner.open) return false
        const action = actions.find(a => a.id === "suspend")
        cancel()
        if (!action) return false
        Quickshell.execDetached(action.command)
        return true
    }

    property var farewellOwner: null

    function finishFarewell(owner) {
        if (!owner || farewellOwner !== owner || !owner.open) return false
        const action = actions.find(a => a.id === "shutdown")
        cancel()
        if (!action) return false
        Quickshell.execDetached(action.command)
        return true
    }

    function cancel() {
        maskTimeout.stop()
        maskOwner = null
        portalTimeout.stop()
        portalOwner = null
        sleepOwner = null
        farewellOwner = null
        pending = ""
        confirmTimer.stop()
    }

    // Some a confirmação se não clicar de novo
    Timer {
        id: confirmTimer

        interval: 4000
        onTriggered: root.pending = ""
    }

    
    Process {
        running: true
        command: ["bash", "-c", 'command -v "$1" >/dev/null && test -r "$2"', "_", root.lockCommand[0], root.lockCommand[2]]

        onExited: (code, status) => root.lockAvailable = (code === 0)
    }
}

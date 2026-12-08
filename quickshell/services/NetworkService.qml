import Quickshell
import Quickshell.Io
import QtQuick

// Serviço de rede: só cuida dos DADOS (consulta o nmcli e guarda o estado).
// Os widgets só leem essas propriedades e chamam as funções, igual ao ClockService.
Scope {
    id: root

    property bool wifiEnabled: true
    property string currentSsid: ""
    property int currentSignal: 0
    // Cada item da lista: { ssid, signal, security, active }
    property var networks: []

    // Ícone da barra muda conforme o estado e a força do sinal
    readonly property string icon: {
        if (!wifiEnabled) return String.fromCodePoint(0xF092E)      // wifi desligado
        if (currentSsid === "") return String.fromCodePoint(0xF092F) // ligado, mas sem conexão
        return signalIcon(currentSignal)
    }

    function signalIcon(signal) {
        if (signal > 75) return String.fromCodePoint(0xF0928) // 4 barras
        if (signal > 50) return String.fromCodePoint(0xF0925) // 3 barras
        if (signal > 25) return String.fromCodePoint(0xF0922) // 2 barras
        return String.fromCodePoint(0xF091F)                  // 1 barra
    }

    function refresh() {
        if (!listProc.running) listProc.running = true
        if (!radioProc.running) radioProc.running = true
    }

    function rescan() {
        run(["nmcli", "device", "wifi", "rescan"])
    }

    function setWifi(on) {
        run(["nmcli", "radio", "wifi", on ? "on" : "off"])
    }

    // password é opcional: redes já salvas conectam sem ela
    function connectTo(ssid, password) {
        const cmd = ["nmcli", "device", "wifi", "connect", ssid]
        if (password) cmd.push("password", password)
        run(cmd)
    }

    function run(cmd) {
        if (actionProc.running) return
        actionProc.command = cmd
        actionProc.running = true
    }

    // Lista as redes. O SSID vem por último porque o nome da rede pode ter ":"
    // (assim junto tudo que sobrou depois do 3º campo).
    // IN-USE vem "*" na rede conectada.
    Process {
        id: listProc
        command: ["nmcli", "-t", "--escape", "no", "-f", "IN-USE,SIGNAL,SECURITY,SSID", "device", "wifi", "list"]

        stdout: StdioCollector {
            onStreamFinished: {
                const porSsid = {}

                for (const linha of this.text.trim().split("\n")) {
                    const partes = linha.split(":")
                    const ssid = partes.slice(3).join(":")
                    if (ssid === "") continue // redes ocultas

                    const rede = {
                        ssid: ssid,
                        signal: parseInt(partes[1]) || 0,
                        security: partes[2] === "--" ? "" : partes[2],
                        active: partes[0] === "*"
                    }

                    // O mesmo SSID pode aparecer várias vezes (vários roteadores/bandas):
                    // fica a que está ativa ou a de sinal mais forte
                    const atual = porSsid[ssid]
                    if (!atual || rede.active || (!atual.active && rede.signal > atual.signal))
                        porSsid[ssid] = rede
                }

                const lista = Object.values(porSsid)
                lista.sort((a, b) => (b.active - a.active) || (b.signal - a.signal))

                const ativa = lista.find(r => r.active)
                root.currentSsid = ativa ? ativa.ssid : ""
                root.currentSignal = ativa ? ativa.signal : 0

                // Só troca a lista se mudou algo, senão o ListView é recriado a cada 10s
                if (JSON.stringify(lista) !== JSON.stringify(root.networks))
                    root.networks = lista
            }
        }
    }

    // Wi-Fi ligado ou desligado. LC_ALL=C força a saída em inglês ("enabled"),
    // senão com o sistema em português pode vir "habilitado".
    Process {
        id: radioProc
        command: ["env", "LC_ALL=C", "nmcli", "radio", "wifi"]

        stdout: StdioCollector {
            onStreamFinished: root.wifiEnabled = this.text.trim() === "enabled"
        }
    }

    // Executa as ações (conectar, ligar/desligar, buscar) e atualiza o estado no fim
    Process {
        id: actionProc

        stderr: StdioCollector {
            onStreamFinished: {
                if (this.text.trim() !== "")
                    console.warn("nmcli:", this.text.trim())
            }
        }

        onExited: root.refresh()
    }

    // Mesma ideia do relógio: atualiza de tempos em tempos (aqui, a cada 10s)
    Timer {
        interval: 10000
        running: true
        repeat: true
        triggeredOnStart: true

        onTriggered: root.refresh()
    }
}

import Quickshell
import Quickshell.Io
import QtQuick

// Previsão do tempo pela Open-Meteo (grátis, sem chave de API).
// Pede 16 dias de uma vez, então dá pra mostrar o clima de qualquer dia
// do calendário dentro desse intervalo.
Scope {
    id: root

    // Local da previsão. Troque pelas coordenadas da sua cidade.
    property real latitude: -20.12
    property real longitude: -40.31

    property bool ready: false

    // Temperatura de agora, em °C
    property int currentTemp: 0

    // { "AAAA-MM-DD": { code, max, min, rain } }
    property var daily: ({})

    property double lastFetch: 0

    readonly property string url: "https://api.open-meteo.com/v1/forecast"
        + "?latitude=" + latitude
        + "&longitude=" + longitude
        + "&current=temperature_2m,weather_code"
        + "&daily=weather_code,temperature_2m_max,temperature_2m_min,precipitation_probability_max"
        + "&timezone=auto&forecast_days=16"

    function pad(n) {
        return String(n).padStart(2, "0")
    }

    // Date -> "AAAA-MM-DD" (mesmo formato que a API devolve)
    function isoKey(date) {
        return date.getFullYear() + "-" + pad(date.getMonth() + 1) + "-" + pad(date.getDate())
    }

    // Previsão de um dia, ou null se não houver
    function forDate(date) {
        return daily[isoKey(date)] ?? null
    }

    function glyph(codePoint) {
        return String.fromCodePoint(codePoint)
    }

    // Código do tempo (padrão WMO) -> ícone (Nerd Font) e texto
    function info(code) {
        switch (code) {
        case 0:
            return { glyph: glyph(0xF0599), text: "Céu limpo" }
        case 1:
            return { glyph: glyph(0xF0599), text: "Quase limpo" }
        case 2:
            return { glyph: glyph(0xF0595), text: "Parcialmente nublado" }
        case 3:
            return { glyph: glyph(0xF0590), text: "Nublado" }
        case 45:
        case 48:
            return { glyph: glyph(0xF0591), text: "Neblina" }
        case 51:
        case 53:
        case 55:
            return { glyph: glyph(0xF0597), text: "Garoa" }
        case 56:
        case 57:
            return { glyph: glyph(0xF0597), text: "Garoa congelante" }
        case 61:
            return { glyph: glyph(0xF0597), text: "Chuva fraca" }
        case 63:
            return { glyph: glyph(0xF0597), text: "Chuva" }
        case 65:
            return { glyph: glyph(0xF0596), text: "Chuva forte" }
        case 66:
        case 67:
            return { glyph: glyph(0xF0597), text: "Chuva congelante" }
        case 71:
        case 73:
        case 75:
        case 77:
        case 85:
        case 86:
            return { glyph: glyph(0xF0598), text: "Neve" }
        case 80:
        case 81:
            return { glyph: glyph(0xF0597), text: "Pancadas de chuva" }
        case 82:
            return { glyph: glyph(0xF0596), text: "Pancadas fortes" }
        case 95:
            return { glyph: glyph(0xF067E), text: "Tempestade" }
        case 96:
        case 99:
            return { glyph: glyph(0xF067E), text: "Tempestade com granizo" }
        default:
            return { glyph: glyph(0xF0590), text: "Tempo indefinido" }
        }
    }

    function refresh() {
        if (!fetcher.running)
            fetcher.running = true
    }

    // Atualiza se nunca deu certo (ex.: sem rede ao ligar) ou se está velha
    function refreshIfStale() {
        if (!ready || Date.now() - lastFetch > 15 * 60 * 1000)
            refresh()
    }

    function parse(content) {
        try {
            const j = JSON.parse(content)
            const days = {}

            for (let i = 0; i < j.daily.time.length; i++) {
                days[j.daily.time[i]] = {
                    code: j.daily.weather_code[i],
                    max: Math.round(j.daily.temperature_2m_max[i]),
                    min: Math.round(j.daily.temperature_2m_min[i]),
                    rain: j.daily.precipitation_probability_max[i] ?? 0
                }
            }

            currentTemp = Math.round(j.current.temperature_2m)
            daily = days
            lastFetch = Date.now()
            ready = true
        } catch (e) {
            // Sem rede ou resposta inválida: mantém o que já tinha
            console.warn("weather: falha ao ler a previsão")
        }
    }

    Process {
        id: fetcher

        command: ["curl", "-sf", "--max-time", "15", root.url]

        stdout: StdioCollector {
            onStreamFinished: root.parse(this.text)
        }
    }

    Timer {
        interval: 30 * 60 * 1000
        running: true
        repeat: true
        triggeredOnStart: true

        onTriggered: root.refresh()
    }
}

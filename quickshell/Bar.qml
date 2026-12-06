import Quickshell
import Quickshell.Io
import QtQuick

Scope {
    //dando um id, pela documentação parece funcionar como uma constante
    id: root
    property string time

    Variants {
        model: Quickshell.screens

        PanelWindow {
            required property var modelData
            screen: modelData

            anchors {
                top: true
                left: true
                right: true
        }
        implicitHeight: 30

        ClockWidget {
            anchors.centerIn: parent
            text: root.time
            }
        } 
    }   

    Process {
        id: dateProc
        //esse command é como se o eu abrisse o terminal e digitasse o comando date, o StdioColletor pega essa saída e mostra para gente
        command: ["date", "+%H:%M:%S"]
        running: true

        stdout: StdioCollector {
            onStreamFinished: root.time = this.text
        }
    }
    //O relogio é executado mas não atualiza por isso é necessário um timer para atualizar com frequencia, aqui definimos para 1000 milisegundo ou seja 1 segundo
    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: dateProc.running = true
    }
}
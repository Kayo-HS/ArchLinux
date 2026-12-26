import Quickshell
import Quickshell.Io
import "modules"

ShellRoot {
    FileManager {
        id: browser
        onRequest: args => {
            const helper = decodeURIComponent(Qt.resolvedUrl("modules/archfiles.py").toString().slice(7))
            job.command = ["/usr/bin/python3", helper].concat(args)
            job.running = true
        }
        onTerminal: folder => Quickshell.execDetached(["kitty", "--directory", folder])
        onClosing: event => {
            if (browser.busy && browser.action !== "list") event.accepted = false
            else Qt.quit()
        }
    }

    Process {
        id: job
        stdout: StdioCollector {
            onStreamFinished: {
                const reply = text
                Qt.callLater(() => browser.receive(reply))
            }
        }
    }
}

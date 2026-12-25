import QtQuick
import Quickshell
import Quickshell.Services.Pam

Scope {
    id: root
    signal authenticated()
    signal resetFields()
    property bool waiting: false
    property string errorText: ""
    readonly property bool ready: waiting && pam.active && pam.responseRequired
    readonly property string hint: errorText || (ready ? pam.message : "Aguarde…")

    function begin() {
        if (pam.active) return
        errorText = ""
        waiting = false
        if (!pam.start()) errorText = "PAM indisponível. Enter para tentar novamente."
    }
    function submit(value) {
        if (!ready || !value.length) return
        waiting = false
        pam.respond(value)
        resetFields()
    }
    PamContext {
        id: pam
        config: "login"
        onPamMessage: root.waiting = responseRequired
        onCompleted: function(result) {
            root.waiting = false
            root.resetFields()
            if (result === PamResult.Success) {
                root.authenticated()
                return
            }
            root.errorText = result === PamResult.Error
                ? "Erro no PAM. Enter para tentar novamente."
                : "Acesso recusado. Enter para tentar novamente."
        }
    }
}

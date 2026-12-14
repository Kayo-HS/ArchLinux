import QtQuick
import "../services"

// Dois dígitos digitáveis (hora ou minuto). Setas e rodinha ajustam o valor.
Item {
    id: digit

    property int value: 0
    property int span: 60
    property Item nextDigit: null
    readonly property bool typing: field.activeFocus

    signal typed(int v)
    signal accepted()

    function show() {
        field.text = String(digit.value).padStart(2, "0")
    }

    function take() {
        field.forceActiveFocus()
        field.selectAll()
    }

    function nudge(by) {
        digit.typed((digit.value + by + digit.span) % digit.span)
        digit.show()
    }

    width: 30
    height: 30

    // Enquanto digita, o texto é da pessoa; só atualiza quando perde o foco
    onValueChanged: if (!field.activeFocus) digit.show()
    Component.onCompleted: digit.show()

    TextInput {
        id: field

        anchors.fill: parent
        horizontalAlignment: TextInput.AlignHCenter
        verticalAlignment: TextInput.AlignVCenter
        maximumLength: 2
        inputMethodHints: Qt.ImhDigitsOnly
        selectByMouse: true
        validator: IntValidator { bottom: 0; top: digit.span - 1 }

        color: Theme.foreground
        selectionColor: Theme.accent
        selectedTextColor: Theme.background
        font.pixelSize: 14
        font.bold: true
        font.family: "JetBrainsMono Nerd Font"

        onTextEdited: {
            if (text !== "")
                digit.typed(parseInt(text, 10))

            // Dois dígitos digitados: pula pro próximo campo
            if (text.length === 2 && digit.nextDigit)
                digit.nextDigit.take()
        }

        onActiveFocusChanged: {
            if (activeFocus)
                Qt.callLater(selectAll)
            else
                digit.show()
        }

        onAccepted: digit.accepted()
        Keys.onUpPressed: digit.nudge(1)
        Keys.onDownPressed: digit.nudge(-1)
    }

    WheelHandler {
        onWheel: event => digit.nudge(event.angleDelta.y > 0 ? 1 : -1)
    }

    // Sublinhado: acende enquanto está digitando
    Rectangle {
        anchors.bottom: parent.bottom
        anchors.horizontalCenter: parent.horizontalCenter
        width: parent.width - 6
        height: 2
        radius: 1
        color: digit.typing ? Theme.accent : Theme.border
    }
}

import QtQuick
import QtQuick.Controls
import QtQuick.Controls.Basic as Basic
import "widgets"

Rectangle {
    id: page
    readonly property color base: config.BaseColor || "#191714"
    readonly property color ink: config.TextColor || "#f8e4c7"
    readonly property color raw: config.AccentColor || "#a6c283"
    readonly property color accent: Qt.hsla(Math.max(0, raw.hslHue), raw.hslSaturation, Math.max(0.62, raw.hslLightness), 1)
    readonly property color surface: Qt.tint(base, Qt.alpha(ink, 0.08))
    property bool busy: false
    property string errorMessage: ""
    color: base

    function submit() {
        if (busy) return
        if (!user.text.trim()) { user.forceActiveFocus(); return }
        if (sessions.currentIndex < 0) { errorMessage = "Escolha uma sessão"; return }
        errorMessage = ""
        busy = true
        sddm.login(user.text.trim(), password.text, sessions.currentIndex)
        password.clear()
    }
    Connections {
        target: sddm
        function onLoginFailed() {
            page.busy = false
            page.errorMessage = "Confira o usuário e a senha"
            password.clear()
            password.forceActiveFocus()
        }
    }
    LoginBackground {
        anchors.fill: parent
        base: page.base
        accent: page.accent
        wallpaper: config.Wallpaper ? Qt.resolvedUrl(config.Wallpaper) : ""
    }
    Column {
        anchors.centerIn: parent
        spacing: 12
        scale: Math.min(1.25, page.width / 565, page.height / 730)
        KuroPrivacy {
            anchors.horizontalCenter: parent.horizontalCenter
            width: 94
            height: 94
            sprite: Qt.resolvedUrl("assets/kuro.gif")
            lookAway: password.activeFocus || password.length > 0 || page.busy
        }
        LoginClock {
            anchors.horizontalCenter: parent.horizontalCenter
            foreground: page.ink
            accent: page.accent
        }
        Profiles {
            anchors.horizontalCenter: parent.horizontalCenter
            accounts: userModel
            selected: user.text
            ink: page.ink
            surface: page.surface
            accent: page.accent
            enabled: !page.busy
            onPicked: function(login) {
                user.text = login
                password.clear()
                page.errorMessage = ""
                password.forceActiveFocus()
            }
        }
        LoginField {
            id: user
            anchors.horizontalCenter: parent.horizontalCenter
            ink: page.ink
            surface: page.surface
            accent: page.accent
            text: userModel.lastUser || ""
            placeholderText: "Outro usuário"
            onTextEdited: password.clear()
            readOnly: page.busy
            onAccepted: password.forceActiveFocus()
        }
        LoginField {
            id: password
            anchors.horizontalCenter: parent.horizontalCenter
            ink: page.ink
            surface: page.surface
            accent: page.accent
            placeholderText: "Senha"
            echoMode: TextInput.Password
            passwordMaskDelay: 0
            rightPadding: 54
            readOnly: page.busy
            onAccepted: page.submit()
            Keys.onEscapePressed: clear()
            Button {
                anchors.right: parent.right
                anchors.rightMargin: 5
                anchors.verticalCenter: parent.verticalCenter
                width: 38
                height: 38
                enabled: !page.busy
                Accessible.name: "Entrar"
                onClicked: page.submit()
                background: Rectangle { radius: 19; color: page.accent }
                contentItem: Text {
                    text: page.busy ? "…" : "→"
                    font.pixelSize: 22
                    color: "#161a1e"
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
            }
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            height: 22
            text: page.errorMessage
            color: page.ink
            font.pixelSize: 14
        }
        Basic.ComboBox {
            id: sessions
            anchors.horizontalCenter: parent.horizontalCenter
            width: 284
            height: 38
            enabled: !page.busy
            model: sessionModel
            textRole: "name"
            currentIndex: sessionModel.lastIndex >= 0 ? sessionModel.lastIndex : (count ? 0 : -1)
            Accessible.name: "Sessão"
            leftPadding: 18
            rightPadding: 38
            background: Rectangle {
                radius: height / 2
                color: sessions.hovered ? Qt.tint(page.surface, Qt.alpha(page.accent, 0.10)) : page.surface
                border.color: sessions.visualFocus || sessions.popup.visible
                              ? page.accent : Qt.alpha(page.ink, 0.24)
                Behavior on color { ColorAnimation { duration: 140 } }
            }
            contentItem: Text {
                text: sessions.displayText
                color: page.ink
                font.pixelSize: 14
                verticalAlignment: Text.AlignVCenter
                elide: Text.ElideRight
            }
            indicator: Text {
                x: sessions.width - width - 16
                y: (sessions.height - height) / 2
                text: "▾"
                color: page.accent
                font.pixelSize: 16
                rotation: sessions.popup.visible ? 180 : 0
                Behavior on rotation { NumberAnimation { duration: 150 } }
            }
            delegate: Basic.ItemDelegate {
                id: option
                required property int index
                width: sessions.width - 12
                height: 38
                highlighted: sessions.highlightedIndex === index
                readonly property bool chosen: sessions.currentIndex === index
                text: sessions.textAt(index)
                contentItem: Text {
                    text: (option.chosen ? "✓  " : "    ") + option.text
                    color: option.chosen ? page.accent : page.ink
                    font.pixelSize: 14
                    verticalAlignment: Text.AlignVCenter
                    elide: Text.ElideRight
                }
                background: Rectangle {
                    radius: 12
                    color: option.highlighted || option.hovered
                           ? Qt.alpha(page.accent, 0.18) : "transparent"
                }
            }
            popup: Basic.Popup {
                y: sessions.height + 6
                width: sessions.width
                padding: 6
                margins: 8
                implicitHeight: Math.min(190, sessions.count * 38) + 12
                background: Rectangle {
                    radius: 18
                    color: page.surface
                    border.color: Qt.alpha(page.ink, 0.24)
                }
                contentItem: ListView {
                    clip: true
                    model: sessions.delegateModel
                    currentIndex: sessions.highlightedIndex
                    boundsBehavior: Flickable.StopAtBounds
                }
            }
        }
    }
    Component.onCompleted: {
        if (user.text.length) password.forceActiveFocus()
        else user.forceActiveFocus()
    }
}

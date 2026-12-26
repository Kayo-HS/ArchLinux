import QtQuick
import Quickshell
import QtQuick.Layouts
import "../services"
import "../widgets"

BarPopup {
    id: root

    title: "Energia"

    readonly property int mascotSize: 110
    readonly property int splitAt: 0

    implicitWidth: 360
    implicitHeight: 74 + service.visibleActions.length * 62 + mascotSize + 8

    readonly property bool waving: service.farewellOwner === root
    readonly property bool casting: service.spellOwner === root
    property string waveError: ""
    readonly property int wakeHour: 6
    readonly property bool nightMode: nightClock.date.getHours() < wakeHour
    readonly property bool napping: service.sleepOwner === root
    property string sleepError: ""
    readonly property bool masking: service.maskOwner === root
    readonly property bool portalOpen: service.portalOwner === root

    SystemClock {
        id: nightClock
        precision: SystemClock.Minutes
    }

    function abortSleep() {
        if (!napping) return
        service.cancel()
        sleepError = "Falha no GIF. Tente de novo"
    }

    Timer {
        interval: 8000
        running: root.napping
        onTriggered: root.abortSleep()
    }

    Timer {
        interval: 9000
        running: root.waving
        onTriggered: {
            if (root.waving) {
                root.service.cancel()
                root.waveError = "Aceno indisponível. Desligamento cancelado."
            }
        }
    }

    onOpenChanged: {
        waveError = ""
        sleepError = ""
        if (!open && (!service.farewellOwner || waving)
                && (!service.sleepOwner || napping)
                  && (!service.portalOwner || portalOpen)
                  && (!service.maskOwner || masking))
            service.cancel()
    }

    ColumnLayout {
        id: actionStack
        Layout.fillWidth: true
        spacing: 8

        Repeater {
            model: root.service.visibleActions.slice(0, root.splitAt)
            delegate: actionRow
        }

        Item {
            z: root.portalOpen ? 50 : 0
            Layout.alignment: Qt.AlignHCenter
            Layout.preferredWidth: root.mascotSize
            Layout.preferredHeight: root.mascotSize

            MascotWidget {
                anchors.fill: parent
                active: root.open && !root.waving && !root.casting && !root.napping && !root.portalOpen && !root.masking
                source: root.nightMode
                    ? Qt.resolvedUrl("../assets/mascots/kuro-sleep.gif")
                    : Qt.resolvedUrl("../assets/mascots/kuro.gif")
            }

            Loader {
                anchors.fill: parent
                active: root.open && root.masking
                sourceComponent: KuroMask {
                    onFailed: if (root.masking) root.service.cancel()
                    onVanished: {
                        if (root.open && root.masking && root.service.finishMask(root))
                            root.open = false
                    }
                }
            }

            Loader {
                active: root.open && root.portalOpen
                width: actionStack.width
                height: actionStack.height
                x: -parent.x
                y: -parent.y
                sourceComponent: KuroPortal {
                    wizardSize: root.mascotSize
                    onCancelled: if (root.portalOpen) root.service.cancel()
                    onFailed: if (root.portalOpen) root.service.cancel()
                    onCompleted: {
                        if (root.open && root.portalOpen && root.service.finishPortal(root))
                            root.open = false
                    }
                }
            }

            // Instância separada para começar do primeiro quadro mesmo à noite.
            Loader {
                anchors.fill: parent
                active: root.open && root.napping
                sourceComponent: AnimatedImage {
                    source: Qt.resolvedUrl("../assets/mascots/kuro-sleep.gif")
                    asynchronous: true
                    fillMode: Image.PreserveAspectFit
                    mipmap: true
                    loops: 1
                    onStatusChanged: if (status === Image.Error) root.abortSleep()
                    onFinished: {
                        if (!root.open || !root.napping) return
                        if (status !== Image.Ready || frameCount < 2) {
                            root.abortSleep()
                            return
                        }
                        if (root.service.finishSleep(root)) root.open = false
                    }
                }
            }

            Loader {
                anchors.fill: parent
                active: root.open && root.casting
                sourceComponent: AnimatedImage {
                    source: Qt.resolvedUrl("../assets/mascots/kuro-cast.gif")
                    fillMode: Image.PreserveAspectFit
                    mipmap: true
                    loops: 1
                }
            }

            Loader {
                anchors.fill: parent
                active: root.open && root.waving
                sourceComponent: AnimatedImage {
                    source: Qt.resolvedUrl("../assets/mascots/kuro-wave.gif")
                    asynchronous: true
                    fillMode: Image.PreserveAspectFit
                    mipmap: true
                    loops: 1
                    onFinished: {
                        if (status === Image.Ready && frameCount > 1
                                && root.open && root.waving
                                && root.service.finishFarewell(root))
                            root.open = false
                    }
                    onStatusChanged: {
                        if (status === Image.Error && root.waving) {
                            root.service.cancel()
                            root.waveError = "GIF ausente. Desligamento cancelado."
                        }
                    }
                }
            }
        }

        Repeater {
            model: root.service.visibleActions.slice(root.splitAt)
            delegate: actionRow
        }

        Component {
            id: actionRow

            Rectangle {
                id: row

                required property var modelData

                readonly property bool shutdownRow: modelData.id === "shutdown"
                readonly property bool spellTarget: root.casting && modelData.id === "lock"
                readonly property bool sleepRow: modelData.id === "suspend"
                readonly property bool logoutRow: modelData.id === "logout"
                opacity: root.portalOpen ? 0.28 : (root.waving && !shutdownRow) || (root.casting && !spellTarget)
                         || (root.masking && !logoutRow) || (root.napping && !sleepRow) ? 0.42 : 1

                readonly property bool armed:
                    root.service.pending === modelData.id

                readonly property bool hovered:
                    area.containsMouse

                readonly property color tint:
                    (armed || modelData.danger)
                        ? Theme.danger
                        : Theme.accent

                Layout.fillWidth: true
                implicitHeight: 54

                radius: 16

                color: armed
                    ? Qt.alpha(Theme.danger, 0.18)
                    : hovered
                        ? Qt.alpha(tint, 0.14)
                        : Qt.alpha(Theme.foreground, 0.045)

                border.width: 1

                border.color: armed
                    ? Qt.alpha(Theme.danger, 0.65)
                    : hovered
                        ? Qt.alpha(tint, 0.25)
                        : Qt.alpha(Theme.foreground, 0.05)

                scale: area.pressed ? 0.975 : 1.0

                Behavior on scale {
                    NumberAnimation {
                        duration: 120
                        easing.type: Easing.OutCubic
                    }
                }

                Behavior on color {
                    ColorAnimation { duration: 180 }
                }

                Behavior on border.color {
                    ColorAnimation { duration: 180 }
                }

                Loader {
                    anchors.fill: parent
                    z: 2
                    active: row.spellTarget
                    sourceComponent: LockChains {
                        accent: Theme.accent
                        surface: Theme.surface
                    }
                }

                RowLayout {
                    opacity: row.spellTarget ? 0.28 : 1
                    anchors.fill: parent
                    anchors.leftMargin: 10
                    anchors.rightMargin: 16

                    spacing: 14

                    // Círculo do ícone
                    Rectangle {
                        Layout.preferredWidth: 36
                        Layout.preferredHeight: 36

                        radius: 18

                        color: row.armed || row.hovered
                            ? row.tint
                            : Qt.alpha(row.tint, 0.14)

                        scale: row.hovered ? 1.08 : 1.0

                        Behavior on color {
                            ColorAnimation { duration: 180 }
                        }

                        Behavior on scale {
                            NumberAnimation {
                                duration: 220
                                easing.type: Easing.OutBack
                            }
                        }

                        Text {
                            anchors.centerIn: parent

                            text: row.armed
                                ? String.fromCodePoint(0xf071)
                                : String.fromCodePoint(row.modelData.icon)

                            font.family: "JetBrainsMono Nerd Font"
                            font.pixelSize: 18

                            color: row.hovered || row.armed
                                ? Theme.background
                                : row.tint

                            Behavior on color {
                                ColorAnimation { duration: 180 }
                            }
                        }
                    }

                    // Nome da ação
                    PopupText {
                        Layout.fillWidth: true

                        text: row.logoutRow && root.masking ? "Cancelar saída"
                            : row.sleepRow && root.napping ? "Cancelar suspensão"
                            : row.sleepRow && root.sleepError ? root.sleepError
                            : row.shutdownRow && root.waving
                                ? "Cancelar desligamento"
                                : row.shutdownRow && root.waveError
                                    ? root.waveError : row.modelData.label
                            elide: Text.ElideRight

                        font.pixelSize: 14
                        font.weight: Font.Medium

                        color: row.armed || row.hovered
                            ? row.tint
                            : Theme.foreground

                        transform: Translate {
                            x: row.hovered ? 4 : 0

                            Behavior on x {
                                NumberAnimation {
                                    duration: 200
                                    easing.type: Easing.OutCubic
                                }
                            }
                        }

                        Behavior on color {
                            ColorAnimation { duration: 180 }
                        }
                    }

                    // Indicador de interação
                    Text {
                        visible: !row.armed

                        text: String.fromCodePoint(0xf105)

                        font.family: "JetBrainsMono Nerd Font"
                        font.pixelSize: 16

                        color: row.hovered
                            ? row.tint
                            : Theme.foreground

                        opacity: row.hovered ? 1 : 0.25

                        Behavior on opacity {
                            NumberAnimation { duration: 180 }
                        }

                        Behavior on color {
                            ColorAnimation { duration: 180 }
                        }
                    }

                    // Confirmação
                    Rectangle {
                        visible: row.armed

                        implicitWidth: 88
                        implicitHeight: 26

                        radius: 13

                        color: Qt.alpha(Theme.danger, 0.20)

                        border.width: 1
                        border.color: Qt.alpha(Theme.danger, 0.35)

                        PopupText {
                            anchors.centerIn: parent

                            text: "Confirmar?"

                            color: Theme.danger

                            font.pixelSize: 11
                            font.weight: Font.DemiBold
                        }
                    }
                }

                MouseArea {
                    id: area

                    anchors.fill: parent

                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor

                    enabled: !root.portalOpen && !root.casting && (!root.waving || row.shutdownRow)
                            && (!root.napping || row.sleepRow)
                             && (!root.masking || row.logoutRow)
                    onClicked: {
                        root.sleepError = ""
                        if (root.waving || root.napping || root.masking) {
                            root.service.cancel()
                            return
                        }
                        root.waveError = ""
                        if (root.service.request(row.modelData, root))
                            root.open = false
                    }
                }
            }
        }
    }

    Item {
        Layout.fillHeight: true
    }
}

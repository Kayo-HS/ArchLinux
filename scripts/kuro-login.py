"""Ajusta os pontos de entrada locais sem alterar a autenticação."""
import sys
from pathlib import Path
repo = Path(__file__).resolve().parents[1]
changes = {}
def replace(path, old, new):
    file=repo/path
    content=file.read_text()
    if new in content: return
    if content.count(old)!=1: raise SystemExit(f"Versão diferente em {path}. Confira antes de prosseguir.")
    changes[file]=content.replace(old,new,1)

replace("sddm/Main.qml", """        LoginClock {""", """        KuroPrivacy {
            anchors.horizontalCenter: parent.horizontalCenter
            width: 94
            height: 94
            sprite: Qt.resolvedUrl("assets/kuro.gif")
            lookAway: password.activeFocus || password.length > 0 || page.busy
        }
        LoginClock {""")
replace("quickshell/widgets/LockPassword.qml", "    required property var service", """    required property var service
    readonly property bool lookAway: input.activeFocus || input.length > 0""")
replace("quickshell/modules/LockPanel.qml", "    LockPassword {", """    KuroPrivacy {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: -Math.min(235, panel.height * 0.37)
        width: Math.min(112, panel.height * 0.17)
        height: width
        lookAway: unlockField.lookAway
        sprite: Qt.resolvedUrl("../assets/mascots/kuro.gif")
    }
    LockPassword {
        id: unlockField""")
start=repo/"scripts/autostart.sh"
src=start.read_text()
if "kuro-wake.qml" not in src:
    if src.count("disown")!=1 or "pgrep" not in src:
        raise SystemExit("Autostart diferente. Nenhuma alteração aplicada.")
    replace("scripts/autostart.sh", "    disown\nfi", """    disown
    qs -p "$HOME/.config/archrice/quickshell/kuro-wake.qml" >/dev/null 2>&1 &
    disown
fi""")
for p in changes: print(p.relative_to(repo))
if sys.argv[1:]==["--apply"]:
    for p,content in changes.items(): p.write_text(content)
    print("Integração local pronta.")
else: print("Apenas conferência. Use --apply para aplicar.")

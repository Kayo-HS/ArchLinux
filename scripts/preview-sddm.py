"""Cria uma cópia temporária do tema para o greeter Qt 6."""
from pathlib import Path
import json, re, shutil, subprocess, tempfile

def prepare(target, cache):
    shutil.copytree(Path(__file__).resolve().parents[1] / 'sddm', target)
    conf = target / 'theme.conf'
    data = conf.read_text()
    try:
        wal = json.loads((cache/'wal/colors.json').read_text())
        colors = {'BaseColor': wal['special']['background'], 'TextColor': wal['special']['foreground'], 'AccentColor': wal['colors']['color4']}
        for name, value in colors.items():
            if re.fullmatch(r'#[0-9a-fA-F]{6}', value):
                data = re.sub('^'+name+'=.*$', name+'='+value, data, flags=re.M)
    except (OSError, ValueError, KeyError, TypeError):
        print('Usando paleta padrão.')
    try:
        image = Path((cache/'current_wallpaper').read_text().strip()).expanduser()
        if image.suffix.lower() in {'.mp4','.mov','.webm','.mkv'}:
            image = cache/'archrice/wall-thumbs'/(image.name+'.jpg')
        if image.is_file() and image.suffix.lower() in {'.jpg','.jpeg','.png','.webp'}:
            name = 'wallpaper'+image.suffix.lower()
            shutil.copyfile(image, target/name)
            data = data.replace('Wallpaper=', 'Wallpaper='+name, 1)
        else:
            print('Sem imagem ou miniatura. Usando degradê.')
    except (OSError, ValueError):
        print('Wallpaper indisponível. Usando degradê.')
    conf.write_text(data)
    # Modifique apenas a cópia temporária do tema.
    main = target / "Main.qml"
    qml = main.read_text()
    start = qml.index("    function submit() {")
    end = qml.index("    Connections {", start)
    qml = qml[:start] + """
    function submit() {
        password.clear()
        page.Window.window.close()
    }
    Shortcut { sequence: "Escape"; onActivated: page.submit() }
    Rectangle {
        z: 100
        width: parent.width
        height: 38
        color: "#ffdb92"
        Text {
            anchors.centerIn: parent
            color: "#191714"
            text: "PRÉVIA  •  Não use sua senha real  •  Enter no campo de senha ou Esc para sair"
        }
    }
""" + qml[end:]
    qml = qml.replace("Keys.onEscapePressed: clear()", "Keys.onEscapePressed: page.submit()")
    qml = qml.replace('placeholderText: "Senha"', 'placeholderText: "Simular entrada com Enter"')
    if "sddm.login(" in qml or "page.Window.window.close()" not in qml:
        raise SystemExit("Tema incompatível. Prévia cancelada.")
    main.write_text("import QtQuick.Window\n" + qml)

if __name__ == '__main__':
    with tempfile.TemporaryDirectory(prefix='archrice-') as folder:
        theme = Path(folder)/'archrice'
        prepare(theme, Path.home()/'.cache')
        try:
            result = subprocess.run(['sddm-greeter-qt6','--test-mode','--theme',str(theme)], timeout=15)
            raise SystemExit(result.returncode)
        except subprocess.TimeoutExpired:
            print('Prévia encerrada após 15 segundos.')

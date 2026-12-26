"""Instala a versão aprovada do tema Archrice. Execute sem sudo."""
import os, re, runpy, shutil, subprocess, tempfile
from pathlib import Path

repo = Path.home()/".config/archrice"
dest = Path("/usr/share/sddm/themes/archrice")
conf = Path("/etc/sddm.conf.d/99-archrice.conf")

def sudo(*args):
    subprocess.run(["sudo", *map(str,args)], check=True)

def main():
    if os.geteuid() == 0:
        raise SystemExit("Execute com seu usuário normal, sem sudo.")
    if not shutil.which("sddm-greeter-qt6"):
        raise SystemExit("Falta sddm-greeter-qt6.")
    for p in (conf, dest):
        if p.exists() or p.is_symlink():
            raise SystemExit(f"Já existe {p}. Nada foi substituído.")
    legacy = Path("/etc/sddm.conf")
    if legacy.exists() and re.search(r"(?im)^\s*(Current|ThemeDir)\s*=", legacy.read_text()):
        raise SystemExit("Confira /etc/sddm.conf. Há uma opção de tema com prioridade maior.")
    with tempfile.TemporaryDirectory() as folder:
        tmp = Path(folder)
        theme = tmp/"archrice"
        # Aproveita só a preparação de cores e imagem. Restaura a autenticação real.
        runpy.run_path(str(repo/"scripts/preview-sddm.py"))["prepare"](theme, Path.home()/".cache")
        shutil.copyfile(repo/"sddm/Main.qml",theme/"Main.qml")
        qml = (theme/"Main.qml").read_text()
        if "sddm.login(" not in qml or "page.Window.window.close()" in qml or "Simular entrada" in qml:
            raise SystemExit("Main.qml incompatível com o login real.")
        files = ["metadata.desktop","Main.qml","theme.conf","widgets/Profiles.qml",
                 "widgets/LoginClock.qml","widgets/LoginField.qml","widgets/LoginBackground.qml"]
        wall = re.search(r"(?m)^Wallpaper=(.*)$",(theme/"theme.conf").read_text())
        if wall and wall[1]:
            if not re.fullmatch(r"wallpaper\.(jpg|jpeg|png|webp)",wall[1]):
                raise SystemExit("Nome de wallpaper inesperado.")
            files.append(wall[1])
        for name in files:
            src = theme/name
            if not src.is_file() or not src.stat().st_size:
                raise SystemExit(f"Falta {name}.")
        (tmp/"select.conf").write_text("[Theme]\nCurrent=archrice\n")
        sudo("mkdir","-m","755",dest)
        sudo("install","-d","-m","755",dest/"widgets")
        for name in files:
            sudo("install","-m","644",theme/name,dest/name)
        # Seleciona o tema apenas após a cópia dos recursos.
        sudo("install","-D","-m","644",tmp/"select.conf",conf)
        print("Tema instalado. A sessão atual continua aberta.")
if __name__ == "__main__":
    main()

"""One request per process. Local files only, never overwrite a destination."""
import json
import os
from pathlib import Path
import shutil
import stat
import subprocess
import sys
import tempfile
from gi.repository import Gio, GLib

FLAGS = Gio.FileCopyFlags.NOFOLLOW_SYMLINKS


def child(folder, name):
    if name in ('', '.', '..') or '/' in name or '\0' in name:
        raise ValueError('Nome inválido')
    return folder / name


def places():
    home = Path.home()
    result = [dict(label='Pasta pessoal', path=str(home), icon='home')]
    for key, label, icon in [('DOWNLOAD', 'Downloads', 'download'),
                             ('DOCUMENTS', 'Documentos', 'doc'),
                             ('PICTURES', 'Imagens', 'photo'),
                             ('MUSIC', 'Música', 'music'),
                             ('VIDEOS', 'Vídeos', 'video')]:
        user_dir = getattr(GLib.UserDirectory, 'DIRECTORY_' + key)
        path = Path(GLib.get_user_special_dir(user_dir) or home / label)
        if path != home and path.is_dir():
            result.append(dict(label=label, path=str(path), icon=icon))
    return result


def breadcrumbs(folder):
    home = Path.home()
    anchor = home if folder.is_relative_to(home) else Path('/')
    crumbs = [dict(label='Pasta pessoal' if anchor == home else 'Sistema', path=str(anchor))]
    for name in folder.relative_to(anchor).parts:
        anchor = anchor / name
        crumbs.append(dict(label=name, path=str(anchor)))
    return crumbs


def open_local(path):
    if not path.is_file():
        raise ValueError('Arquivo indisponível ou link quebrado')
    # The viewer must never inherit the JSON response pipe. Never run the file itself.
    errors = []
    for args in (['gio', 'open', str(path)], ['xdg-open', str(path)]):
        with tempfile.TemporaryFile() as log:
            try:
                proc = subprocess.Popen(args, stdin=subprocess.DEVNULL, stdout=subprocess.DEVNULL,
                                        stderr=log, start_new_session=True)
                if proc.wait(timeout=2) == 0:
                    return {}
                log.seek(0)
                detail = log.read(500).decode(errors='replace').strip()
                if detail:
                    errors.append(detail.splitlines()[0])
            except subprocess.TimeoutExpired:
                # Some xdg-open backends wait for the viewer to close.
                return {}
            except OSError as exc:
                errors.append(str(exc))
    detail = errors[0] if errors else 'Nenhum aplicativo associado'
    raise ValueError('Não foi possível abrir ' + path.name + '. ' + detail)


def listing(folder):
    folder = folder.resolve(strict=True)
    rows = []
    with os.scandir(folder) as entries:
        for entry in entries:
            p = Path(entry.path)
            try:
                info = entry.stat(follow_symlinks=False)
                directory = entry.is_dir()
            except FileNotFoundError:
                continue
            image = (stat.S_ISREG(info.st_mode) and info.st_size <= 20000000
                     and p.suffix.lower() in {'.png', '.jpg', '.jpeg', '.webp', '.bmp'})
            rows.append(dict(name=entry.name, path=str(p), url=p.as_uri(), folder=directory,
                             image=image, link=entry.is_symlink(), size=info.st_size,
                             modified=info.st_mtime * 1000))
    rows.sort(key=lambda r: (not r['folder'], r['name'].casefold()))
    return dict(path=str(folder), parent=str(folder.parent), rows=rows, crumbs=breadcrumbs(folder),
                free=shutil.disk_usage(folder).free)


def file(path):
    return Gio.File.new_for_path(str(path))


def copy(src, dst):
    if src.is_symlink() or not src.is_dir():
        if not src.is_symlink() and not src.is_file():
            raise ValueError('Tipo de arquivo não suportado')
        file(src).copy(file(dst), FLAGS, None, None, None)
        return
    dst.mkdir(mode=0o700)
    for p in src.iterdir():
        copy(p, dst / p.name)


def run(action, directory, source='', name=''):
    folder = Path(directory).expanduser().resolve(strict=True)
    if not Path(directory).expanduser().is_absolute():
        raise ValueError('Use um caminho absoluto ou iniciado por ~/')
    if not folder.is_dir():
        raise ValueError('Escolha uma pasta')
    if action == 'list':
        return listing(folder)
    if action == 'mkdir':
        child(folder, name).mkdir()
        return {}
    src = Path(source)
    if not src.is_absolute() or not src.name or '..' in src.parts:
        raise ValueError('Origem inválida')
    if action in ('rename', 'trash', 'open') and src.parent != folder:
        raise ValueError('Seleção fora da pasta')
    if action == 'open':
        return open_local(src)
    if action == 'trash':
        file(src).trash(None)
        return {}
    dst = child(folder, name if action == 'rename' else src.name)
    if os.path.lexists(dst):
        raise ValueError('Já existe um item com esse nome')
    if not src.is_symlink() and src.is_dir() and folder.is_relative_to(src.resolve()):
        raise ValueError('Destino dentro da própria pasta')
    if action == 'copy':
        copy(src, dst)
    elif action in ('rename', 'move'):
        file(src).move(file(dst), FLAGS | Gio.FileCopyFlags.NO_FALLBACK_FOR_MOVE, None, None, None)
    else:
        raise ValueError('Operação inválida')
    return {}


if __name__ == '__main__':
    try:
        data = run(*sys.argv[1:])
        if sys.argv[1] == 'list':
            data['places'] = places()
        print(json.dumps(data))
    except Exception as exc:
        print(json.dumps({'error': str(exc)}))

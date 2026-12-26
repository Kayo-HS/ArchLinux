"""Busca local limitada, sem seguir links ou abrir o conteúdo dos arquivos."""
import json
import os
from pathlib import Path
import sys
import time


def search(query, home):
    deadline = time.monotonic() + 2
    results = []
    visited = 0
    for root, dirs, files in os.walk(home):
        dirs[:] = sorted(d for d in dirs if not d.startswith('.') and
                         d not in {'node_modules', 'venv', '__pycache__'})
        for name in files:
            visited += 1
            if visited > 80000 or time.monotonic() > deadline:
                return results, True
            if name.startswith('.') or query.casefold() not in name.casefold():
                continue
            path = Path(root, name)
            try:
                if path.is_symlink() or not path.is_file():
                    continue
                size = path.stat().st_size
                image = size <= 20000000 and path.suffix.lower() in {
                    '.png', '.jpg', '.jpeg', '.webp', '.bmp'}
                results.append(dict(name=name, path=str(path), url=path.as_uri(),
                                    image=image, size=size))
            except OSError:
                continue
            if len(results) >= 60:
                return results, True
    return results, False


if __name__ == '__main__':
    query = sys.argv[1]
    rows, limited = search(query, Path.home())
    print(json.dumps(dict(query=query, rows=rows, limited=limited)))

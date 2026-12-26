import json, re, socket, subprocess, time
from pathlib import Path

cache = Path.home()/'.cache'
def snapshot():
    image = Path((cache/'current_wallpaper').read_text().strip()).expanduser()
    wal = json.loads((cache/'wal/colors.json').read_text())
    if not image.is_absolute() or not image.is_file():
        raise ValueError('Wallpaper indisponível')
    palette = [wal['special']['background'],wal['special']['foreground'],wal['colors']['color4']]
    palette += [wal['colors'][f'color{i}'] for i in range(16)]
    if not all(re.fullmatch('#[a-fA-F0-9]{6}',c) for c in palette):
        raise ValueError('Paleta inválida')
    return image, ''.join(palette).encode(), image.stat().st_mtime_ns

def frame(path):
    video = path.suffix.lower() in {'.mp4','.webm','.mov','.mkv'}
    if not video and path.suffix.lower() not in {'.jpg','.jpeg','.png','.webp'}:
        raise ValueError('Formato não suportado')
    cmd = ['ffmpeg','-nostdin','-v','error','-protocol_whitelist','file','-threads','2']
    for seek in ([['-ss','3'],[]] if video else [[]]):
        args = cmd+seek+['-i',str(path),'-map','0:v:0','-frames:v','1','-vf',
             'scale=1920:1080:force_original_aspect_ratio=increase,crop=1920:1080',
             '-threads','2','-pix_fmt','rgb24','-f','rawvideo','pipe:1']
        result = subprocess.run(args,stdout=subprocess.PIPE,timeout=15)
        if result.returncode == 0 and len(result.stdout)==1920*1080*3:
            return result.stdout
    raise ValueError('Não foi possível extrair a imagem')

def main():
    for _ in range(5):
        time.sleep(1)
        try:
            state = snapshot()
            time.sleep(.65)
            if state != snapshot(): continue
            raw = frame(state[0])
            if state != snapshot(): continue
        except (ValueError,KeyError,OSError) as exc:
            print(exc)
            continue
        with socket.socket(socket.AF_UNIX) as s:
            s.settimeout(20)
            s.connect('/run/archrice-sync.sock')
            s.sendall(state[1]+raw)
            s.shutdown(socket.SHUT_WR)
            if s.recv(1)!=b'1': raise RuntimeError('Publicação recusada')
        print('SDDM atualizado:',state[0].name)
        return
    raise SystemExit('Sem dados estáveis. Mantida a última versão.')
if __name__=='__main__': main()

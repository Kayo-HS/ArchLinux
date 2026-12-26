import os, re, struct, sys, tempfile, zlib
from pathlib import Path
out=Path('/var/lib/archrice-sync')
W,H,N=1920,1080,19
SIZE=W*H*3+7*N

def chunk(kind, data):
    return struct.pack('>I',len(data))+kind+data+struct.pack('>I',zlib.crc32(kind+data))

def atomic(path,data):
    with tempfile.NamedTemporaryFile(dir=out,delete=False) as f:
        tmp=Path(f.name)
        try:
            f.write(data)
            f.flush()
            os.fchmod(f.fileno(),0o644)
            os.fsync(f.fileno())
            tmp.replace(path)
        finally:
            tmp.unlink(missing_ok=True)

def publish(data):
    if len(data)!=SIZE or not re.fullmatch(rb'(#[a-fA-F0-9]{6}){19}',data[:7*N]):
        raise ValueError('Carga inválida')
    colors=[data[i:i+7].decode() for i in range(0,7*N,7)]
    keys=['BaseColor','TextColor','AccentColor']+['Color'+str(i) for i in range(16)]
    cfg=out/'theme.conf.user'
    slot='b' if cfg.exists() and 'Wallpaper=file:///var/lib/archrice-sync/a.png' in cfg.read_text() else 'a'
    rows=b''.join(b'\0'+data[i:i+W*3] for i in range(7*N,SIZE,W*3))
    png=b'\x89PNG\r\n\x1a\n'+chunk(b'IHDR',struct.pack('>IIBBBBB',W,H,8,2,0,0,0))+chunk(b'IDAT',zlib.compress(rows,2))+chunk(b'IEND',b'')
    atomic(out/(slot+'.png'),png)
    text='[General]\nWallpaper=file:///var/lib/archrice-sync/'+slot+'.png\n'
    atomic(cfg,(text+''.join(k+'='+v+'\n' for k,v in zip(keys,colors))).encode())

if __name__=='__main__':
    publish(sys.stdin.buffer.read(SIZE+1))
    sys.stdout.buffer.write(b'1')

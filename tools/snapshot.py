"""Local, versioned, verified working copy. Never publishes the private manuscript."""
import sys,zipfile,hashlib,json,datetime
from pathlib import Path
base=Path(__file__).resolve().parents[1]
where=Path(sys.argv[1]) if len(sys.argv)>1 else Path.home()/"Documents"/"ChatGPT"/"游戏开发"/"项目快照"
where.mkdir(parents=True,exist_ok=True)
stamp=datetime.datetime.now().strftime('%Y%m%d-%H%M%S')
path=where/("静默证词-工作源-"+stamp+".zip")
files=[]
for sub in ['canon','writing','docs','source','tools','art','audio','qa','release']:
    home=base/sub
    if not home.is_dir(): continue
    if sub=='tools':pool=[f for f in home.iterdir() if f.suffix.lower() in {'.py','.ps1','.gd','.cmd','.md','.json','.toml','.txt','.yaml'}]
    elif sub=='art':pool=home.glob('*.json')
    elif sub=='audio':pool=[f for f in home.iterdir() if f.suffix.lower() in ['.txt','.json','.md','.mid']]
    elif sub=='qa':pool=[f for f in home.iterdir() if f.suffix.lower() in ['.md','.json','.csv'] and f.stat().st_size<4000000]
    else:pool=home.rglob('*')
    if sub=='tools':
        pool.extend(f for f in (home/'recorder').iterdir() if f.name in ('README.md','build.ps1','stream.c','stream.gdextension'))
    for f in pool:
        if not f.is_file() or f.is_symlink():continue
        rel=f.relative_to(base)
        if '.godot' in rel.parts or '__pycache__' in rel.parts or '.git' in rel.parts:continue
        if f.suffix.lower() in {'.partial','.tmp','.download','.bak'} or f.stat().st_size>32*1024**2:continue
        if sub in ('source','release') and f.suffix.lower() in ['.png','.webp','.ttf','.ogg','.mp3','.wav','.zip','.exe','.pck','.mp4','.avi','.ogv','.mkv','.dll','.jpg','.psd']:continue
        files.append(f)
manifest={}
with zipfile.ZipFile(path,'x',zipfile.ZIP_DEFLATED,compresslevel=6) as z:
    for f in sorted(files):
        key=f.relative_to(base).as_posix()
        buf=f.read_bytes()
        manifest[key]=hashlib.sha256(buf).hexdigest()
        z.writestr(key,buf)
    z.writestr('SHA256.json',json.dumps(manifest,ensure_ascii=False,indent=1))
with zipfile.ZipFile(path) as z:
    assert z.testzip() is None
    for name,digest in manifest.items():
        if hashlib.sha256(z.read(name)).hexdigest()!=digest: raise IOError(name)
print('VERIFIED',len(manifest),path.stat().st_size,path,hashlib.sha256(path.read_bytes()).hexdigest())


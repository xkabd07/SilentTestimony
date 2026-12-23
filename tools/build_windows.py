"""Produce two sealed x64 packages using the same source revision.
Usage: python tools/build_windows.py --version 0.20.0 --package
--prepared skips only reimport/pack, with explicitly checked logs. Do not update
or delete an existing distribution. Resume only if its receipt validates.
"""
from pathlib import Path
import argparse,sys,subprocess,os,re,json,struct,time,hashlib
from portable import R,version,package,shell_version,hashfile
from quality_paths import recording_env
G=R/'tools/bin/godot/Godot_v4.8-stable_win64_console.exe'
SRC=R/'source'
Q=R/'qa'

def checked(log):
    if not log.is_file():raise FileNotFoundError(log)
    txt=log.read_text('utf-8-sig',errors='replace')
    if 'ERROR:' in txt or 'SCRIPT ERROR' in txt or 'Parse Error:' in txt:
        raise RuntimeError((log,txt[-580:]))
    return txt
def invoke(which,args):
    path=Q/(which+'.log')
    print(time.ctime(),which,flush=True)
    with path.open('xb') as buf:
        rc=subprocess.run(list(map(str,args)),stdout=buf,stderr=subprocess.STDOUT,env=recording_env(),cwd=R,creationflags=subprocess.CREATE_NO_WINDOW).returncode
    txt=checked(path)
    if rc:raise RuntimeError((which,rc,txt[-820:]))
    return txt

def fingerprint():
    # Include actual art, voices and font files. Editor caches are re-creatable.
    m=hashlib.sha256()
    for p in sorted(x for x in SRC.rglob('*') if x.is_file() and '.godot' not in x.parts):
        m.update(p.relative_to(SRC).as_posix().encode('utf8')+b'\0')
        m.update(bytes.fromhex(hashfile(p)))
    return m.hexdigest()

def validate(directory,label):
    exe=directory/'SilentTestimony.exe'
    pck=exe.with_suffix('.pck')
    assert shell_version(exe)==label+'.0',shell_version(exe)
    with exe.open('rb') as f:
        assert f.read(2)==b'MZ'
        f.seek(0x3c); addr=struct.unpack('<I',f.read(4))[0]
        f.seek(addr)
        assert f.read(6)==b'PE\x00\x00\x64\x86'
    with pck.open('rb') as f:assert f.read(4)==b'GDPC'
    assert pck.stat().st_size>200000000
    outputs=[exe,pck]
    if int(label.split('.')[1])>=21:
        extension=directory/'TestimonyFilm.x86_64.dll'
        if hashfile(extension)!=hashfile(SRC/extension.name):raise ValueError('MovieWriter mismatch')
        outputs.append(extension)
    return {p.name:dict(size=p.stat().st_size,sha256=hashfile(p)) for p in outputs}

def main():
    p=argparse.ArgumentParser()
    p.add_argument('--version',required=True)
    p.add_argument('--prepared',nargs=2,metavar=('PACK_LOG','IMPORT_LOG'))
    p.add_argument('--tag',default='')
    p.add_argument('--package',action='store_true',help='also assemble private Windows releases')
    p.add_argument('--direct-package',action='store_true',help='export each new binary once to the final separate package folder')
    p.add_argument('--resume',action='store_true',help='reuse only builds with matching checksum receipts')
    a=p.parse_args()
    if a.direct_package:a.package=True
    label=version()
    assert os.name=='nt' and label==a.version and G.exists() and sys.version_info>=(3,11)
    assert re.fullmatch(r'[a-zA-Z0-9_]*',a.tag)
    minor=label.split('.')[1]
    tag='ship'+minor+a.tag
    if a.prepared:
        assert all(re.fullmatch('[a-zA-Z0-9_]+',job) for job in a.prepared)
        pack,imp=[checked(Q/(job+'.txt')) for job in a.prepared]
        for job in a.prepared:checked(Q/(job+'.err'))
    else:
        pack=invoke(tag+'_pack',[sys.executable,'-u',R/'tools/pack.py','--release','--require-art'])
        imp=invoke(tag+'_import',[G,'--headless','--path',SRC,'--import'])
    assert '0 issues' in pack and 'Books 102 Sides 18' in pack and 'loading_editor_layout' in imp
    assert len(list((SRC/'data/book').glob('*.json')))==102
    from required_art import require_regions
    require_regions(SRC)
    stamp=fingerprint()
    print('SOURCE',label,stamp,flush=True)
    results={}
    exports={}
    for ed in ('ChapterOne','Complete'):
        stage=R/'build'/(ed+minor)
        stage.mkdir(exist_ok=True,parents=True)
        d=R/'release'/'Windows'/('0.'+minor)/ed if a.direct_package else stage
        exports[ed]=d
        d.mkdir(exist_ok=True,parents=True)
        report=stage/'verified.json'
        if a.resume and report.exists():
            info=json.loads(report.read_text('utf-8'))
            assert info['source']==stamp and info['edition']==ed and info['build']==label
            assert info['artifacts']==validate(d,label)
        else:
            if any(d.glob('SilentTestimony.*')) or report.exists() or (a.direct_package and any(d.iterdir())):raise FileExistsError(d)
            if ed=='ChapterOne':
                invoke(tag+'_demo',[sys.executable,'-u',R/'tools/demo.py','--preview']+(['--direct-package'] if a.direct_package else []))
                assert {f.name for f in (R/'demo_stage/data/book').glob('*.json')}=={'001.json'}
            else:
                invoke(tag+'_full',[G,'--headless','--path',SRC,'--export-release','Windows Desktop',d/'SilentTestimony.exe'])
            info=dict(edition=ed,build=label,source=stamp,artifacts=validate(d,label))
            with report.open('x',encoding='utf8') as stream:json.dump(info,stream,indent=2)
        results[ed]=info
        print('STAGED',info,flush=True)
    assert results['Complete']['artifacts']['SilentTestimony.pck']['size']>results['ChapterOne']['artifacts']['SilentTestimony.pck']['size']
    if fingerprint()!=stamp:raise RuntimeError('The source changed during export. Do not distribute these binaries.')
    for ed in results:
        if a.package:
            target=package(ed,binary_source=exports[ed])
            assert validate(target,label)==results[ed]['artifacts']
    print('BUILD VERIFIED',label,stamp,flush=True)
if __name__=='__main__':main()

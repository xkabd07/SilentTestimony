"""Capture the old instruments from unmodified 0.21 QA playthroughs.
The engine creates all gameplay state. Copy the exact slot and profile bytes
to an isolated showcase entry, leaving the source and real saves untouched.
"""
from quality_paths import ROOT, LEGACY, quality_job, recording_env
from pathlib import Path
import hashlib,json,os,subprocess,sys,time,re
def run(tag,tool="registry"):
    assert tool in ("registry","reports","writes","dental","verdict")
    assert re.fullmatch('[a-zA-Z0-9]+',tag)
    assert not quality_job(tag).exists(),tag
    exe=ROOT/'release'/'Windows'/'0.21'/'ChapterOne'/'SilentTestimony.exe'
    args=[str(exe),'--resolution','1280x720','--position','-5200,-5200','--disable-vsync',
          '--audio-driver','Dummy','--fixed-fps','20','--','--showcase','--quick','--chapters=001',
          '--guided','--report='+tag]
    outdir=LEGACY/'showcase'
    snapshots=[]
    with (ROOT/'qa'/(tag+'_boot.txt')).open('xb') as report:
        info=subprocess.STARTUPINFO()
        info.dwFlags|=subprocess.STARTF_USESHOWWINDOW
        info.wShowWindow=subprocess.SW_HIDE
        engine=subprocess.Popen(args,env=recording_env(),cwd=ROOT,stdout=report,stderr=subprocess.STDOUT,
                                startupinfo=info,creationflags=subprocess.CREATE_NO_WINDOW)
        root=None
        last=0
        while engine.poll() is None:
            time.sleep(.08)
            if not root:root=next(outdir.glob(str(engine.pid)+'-*'),None)
            if not root:continue
            path=root/'slot00.json'
            try:
                if path.stat().st_mtime_ns==last:continue
                src=path.read_bytes()
                obj=json.loads(src)
                session=json.loads(obj['data'])
                s=session['session']
                if s['bag'].get('tool')!=tool:
                    last=path.stat().st_mtime_ns
                    continue
                profile=(root/'profile.json').read_bytes()
            except (OSError,KeyError,ValueError):continue
            assert hashlib.sha256(obj['data'].encode()).hexdigest()==obj['sha256']
            assert obj['version']=='0.21.0' and 'film22' not in s['bag'] and 'press22' not in s['bag']
            name='entry%03d'%(len(snapshots)+61)
            with (root/(name+'.json')).open('xb') as f:f.write(src)
            with (root/(name+'_profile.json')).open('xb') as f:f.write(profile)
            record=dict(name=root.name+'@'+str(61+len(snapshots)),sha=hashlib.sha256(src).hexdigest(),
                        version=obj['version'],offset=s['bag']['offset'],opened=s['bag']['turn'],
                        scope=s['bag'].get('scope',-1),signature=session['meta']['signature'],
                        tool=tool,stage=s['bag']['stage'],tapped=s['bag']['tapped'])
            snapshots.append(record)
            print('SAVE',record,flush=True)
            last=path.stat().st_mtime_ns
    print('RESULT',engine.returncode,root,len(snapshots),flush=True)
    assert engine.returncode==0 and snapshots
    with (ROOT/'qa'/(tag+'_samples.json')).open('x',encoding='utf8') as f:
        json.dump(snapshots,f,indent=2)
if __name__=='__main__':run(*sys.argv[1:])

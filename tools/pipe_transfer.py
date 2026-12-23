"""Preserve real v19 checkpoints and let v20 Windows builds resume them.
Observe only the new replay process. Never read, sign or modify player slots.
"""
import json, time, hashlib, subprocess, re, argparse, sys
from quality_paths import ROOT, LEGACY, quality_job, recording_env
from pathlib import Path
def checked(data):
    envelope=json.loads(data)
    assert envelope['version']=='0.19.0'
    assert hashlib.sha256(envelope['data'].encode()).hexdigest()==envelope['sha256']
    return json.loads(envelope['data'])
def job(name,exe,flags):
    assert re.fullmatch(r'[a-zA-Z0-9_]+',name)
    assert not quality_job(name).exists()
    log=ROOT/'qa'/(name+'.txt')
    cmd=[str(exe)] if exe else [str(ROOT/'tools/bin/godot/Godot_v4.8-stable_win64_console.exe'),'--path',str(ROOT/'source')]
    cmd+=['--position','-5900,-6000','--resolution','1280x720','--fixed-fps','24','--disable-vsync','--audio-driver','Dummy','--','--showcase','--report='+name,'--quick','--chapters=001','--pair=00',*flags]
    with log.open('xb') as out, log.with_suffix('.err').open('xb') as err:
        return subprocess.Popen(cmd,creationflags=subprocess.CREATE_NO_WINDOW,env=recording_env(),cwd=ROOT,stdout=out,stderr=err)
def verify(name,process):
    assert process.wait(timeout=1500)==0
    data=json.loads((quality_job(name)/'result.json').read_text('utf-8-sig'))
    assert data['pass'] and data['input']=='Viewport.push_input',data.get('reason')
    assert 'ERROR' not in (ROOT/'qa'/(name+'.err')).read_text('utf-8-sig',errors='ignore')
    return data
def capture(name):
    exe=ROOT/'build/ChapterOne19/SilentTestimony.exe'
    index=ROOT/'qa'/(name+'.json')
    assert not index.exists()
    sample='0-'+str(time.time_ns()//1000000)
    folder=LEGACY/'showcase'/sample
    folder.mkdir(exist_ok=False,parents=True)
    proc=job(name,exe,['--guided','--contact','--jobcopy'])
    snapshots={}
    source=None
    deadline=time.time()+900
    while time.time()<deadline and proc.poll() is None:
        time.sleep(.057)
        if not source:
            found=list((LEGACY/'showcase').glob(str(proc.pid)+'-*'))
            if not found:continue
            assert len(found)==1
            source=found[0]
        try:
            data=(source/'slot00.json').read_bytes()
            if b'gauge' not in data: continue
            slot=checked(data)['session']
            bag=slot.get('bag',{})
            if bag.get('tool')!='gauge':
                if snapshots and slot.get('beat',0)>2:break
                continue
            if slot['mode']!='bench' or bag.get('lifting') or bag.get('stowing') or 'shuttle' in bag:continue
            step=int(bag['step'])
            if step in snapshots:continue
            profile=(source/'profile.json').read_bytes()
            checked(profile)
        except (FileNotFoundError,PermissionError,json.JSONDecodeError):continue
        dst=folder/f'entry{step+1:03}'
        with dst.with_suffix('.json').open('xb') as o:o.write(data)
        with (folder/(dst.name+'_profile.json')).open('xb') as o:o.write(profile)
        snapshots[step]={'reads':bag['reads'],'step':step,'sha256':hashlib.sha256(data).hexdigest()}
        print(sample,step,bag['reads'],flush=True)
        if len(snapshots)==7:break
    d=verify(name,proc)
    assert source and d['qa_root'].strip('/').endswith(source.name)
    index.write_text(json.dumps(dict(root=sample,old=source.name,build=d['build'],captured=snapshots),indent=2),'utf8')
    assert {4,5}<=set(snapshots),snapshots
def test(name,path,exe):
    source=json.loads(path.read_text('utf-8-sig'))
    summary=[]
    for k,case in source['captured'].items():
        folder=LEGACY/'showcase'/source['root']
        slot=folder/f'entry{int(k)+1:03}.json'
        assert hashlib.sha256(slot.read_bytes()).hexdigest()==case['sha256']
        assert checked(slot.read_bytes())['session']['bag']['reads']==case['reads']
        run=name+'step'+k
        info=verify(run,job(run,exe,['--qa-load='+source['root']+'@'+str(int(k)+1),'--pipe-check','--legacy-pipe='+k]))
        assert info['pass'] and any('001_2_bench_gauge_'+k in row['at'] for row in info['scenes'])
        summary.append(dict(step=k,build=info['build'],initial=case['reads'],actions=info['actions'],playback=run))
        print(summary[-1],flush=True)
    with (ROOT/'qa'/(name+'.json')).open('x',encoding='utf8') as o:json.dump(summary,o,indent=2)
if __name__=='__main__':
    p=argparse.ArgumentParser()
    p.add_argument('run')
    p.add_argument('--from-index',type=Path)
    p.add_argument('--exe',type=Path)
    arg=p.parse_args()
    assert re.fullmatch('[a-zA-Z0-9_]+',arg.run)
    if arg.from_index:test(arg.run,arg.from_index,arg.exe.resolve() if arg.exe else None)
    else:capture(arg.run)

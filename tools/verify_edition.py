"""Serial Godot validation, exercising the sealed Windows package in isolated profiles.
The .json files in qa are receipts from validation mode, never gameplay footage.
"""
import argparse,hashlib,json,os,subprocess,time,sys,re
from pathlib import Path
from quality_paths import ROOT,REPLAY,LEGACY,recording_env
from portable import hashfile
from desktop_check import standalone
import desktop_check
TESTS=('main','invite','museum','nooks','split','rehearsal','street','rooms','readings','bay','held')
VIEW=('readings','bay')
def audit(v,tag,t,extras,pictures):
    assert t in TESTS
    exe=standalone(v,False)
    # The numerical oracle is kept outside both playable distributions.
    # --qa-invite reads it as an adjacent QA fixture and never from the pck.
    oracle={}
    if t=='invite':
        src=ROOT/'qa'/'branch_reference.json'
        dst=exe.parent.parent/'qa'/src.name
        dst.parent.mkdir(exist_ok=True)
        if not dst.exists():
            with dst.open('xb') as fp:fp.write(src.read_bytes())
        assert hashfile(dst)==hashfile(src)
        oracle={'fixture':str(dst),'fixture_sha256':hashfile(src)}
    prefix=f'win{v}{tag}_{t}' 
    path=ROOT/'qa'/prefix
    sig=path.with_suffix('.json')
    log=path.with_suffix('.txt')
    err=path.with_suffix('.err')
    if any(f.exists() for f in [log,err,sig]): raise FileExistsError(log)
    screen=t in VIEW or (t=='rooms' and pictures)
    frames=screen and pictures
    params=['--resolution','1920x1080','--position','-5100,-5100','--disable-vsync','--audio-driver','Dummy'] if screen else ['--headless']
    params+=['--fixed-fps','30' if screen else '60','--','--qa','--pins']
    if t!='main':params+=['--qa-'+t]
    if extras and t=='main':params+=['--entry-alternate']
    if frames:params+=['--plates='+prefix]
    if t in ('rooms','bay') or t=='readings' and frames:
        base=REPLAY
    else:base=LEGACY
    result=base/('structural'+('' if t=='main' else '_'+t)+'.json')
    start=time.time()
    print('BEGIN',prefix,time.strftime('%H:%M:%S'),params,flush=True)
    with log.open('xb') as out,err.open('xb') as e:
        rc=subprocess.run([str(exe),*params],env=recording_env(),cwd=ROOT,stdout=out,stderr=e,creationflags=subprocess.CREATE_NO_WINDOW).returncode
    a=log.read_text('utf-8-sig',errors='replace')
    b=err.read_text('utf-8-sig',errors='replace')
    assert not rc and ' PASS ' in a and not re.search(r'ERROR:|SCRIPT ERROR|CRASH:|QA FAIL',a+b),(rc,a[-480:],b[-480:])
    assert result.is_file() and result.stat().st_mtime>=start-2.,result
    rec=json.loads(result.read_text('utf-8-sig'))
    assert not rec['failures'],rec['failures']
    if t=='main':
        assert rec['completed']==816 and rec['tests']['measurement_leaf']['resumes']==4 and rec['tests']['water']['positions']==271
        assert {r['end'] for r in rec['records']}=={'partner','public','quiet','local','rare'}
        if int(v)>=21:
            assert rec['tests']['seals'] and rec['tests']['seals_archive']=={'legacy':64,'forged':191,'valid':81}
            assert rec['tests']['nib'] and {'inkaside','seals_joined','aboard_mm2','aboard_repeatline3'}<=set(rec['saves'])
    if t=='held':
        report=rec['tests']['held']
        assert report['palm']==2 and report['seam']==2 and report['clock']==3 and report['damaged']>=868
        assert report['bounds']==[[1.5,2.5],[2.5,3.5],[3.5,4.5]] and len(rec['saves'])>=44
    if t=='rooms':assert not rec['tests']['rooms']['exceptions']
    if frames:assert (REPLAY/prefix).is_dir()
    with sig.open('xb') as fp:fp.write(result.read_bytes())
    driver={'name':prefix,'exe':str(exe),'args':params,'sha256':hashfile(sig),'game':hashfile(exe.with_suffix('.pck')),
        'quit':rc,'events':rec['events'],'restores':len(rec['saves']),'records':len(rec['records']),'chapters':rec['completed'],
        'time':round(time.time()-start,3),'plates':len(list((REPLAY/prefix).glob('*.png'))) if frames else 0}
    driver.update(oracle)
    print('PASS',driver,flush=True)
    return driver
if __name__=='__main__':
    ap=argparse.ArgumentParser()
    ap.add_argument('--minor',required=True)
    ap.add_argument('--tag',required=True)
    ap.add_argument('--set',nargs='+',choices=TESTS,default=TESTS)
    ap.add_argument('--plates',action='store_true')
    ap.add_argument('--alternate',action='store_true')
    a=ap.parse_args()
    assert a.minor.isdigit() and re.fullmatch('[a-zA-Z0-9_]+',a.tag)
    desktop_check.published=True
    log=ROOT/'qa'/('win'+a.minor+a.tag+'.json')
    assert not log.exists()
    records=[]
    missing=[]
    for t in a.set:
        try:records.append(audit(a.minor,a.tag,t,a.alternate,a.plates))
        except Exception as e:print('ISSUE',t,repr(e),flush=True);missing.append(t)
    with log.open('x',encoding='utf8') as stream:json.dump({'records':records,'failed':missing},stream,ensure_ascii=False,indent=2)
    if missing:sys.exit(str(missing))
    print('Validated all selected checks.',flush=True)

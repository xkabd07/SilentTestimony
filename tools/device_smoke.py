"""Run isolated real input passes using only saved chapter entries.
No display capture is synthesized. Save data and output go to QA directories.
"""
import os,sys,re,json,subprocess,threading,argparse,concurrent.futures,time,hashlib
from pathlib import Path
from quality_paths import ROOT, quality_job, recording_env
GODOT=ROOT/'tools/bin/godot/Godot_v4.8-stable_win64_console.exe'
BASES={'064':['rivertext','wellproof'],'068':'astrometry','039':'custodygap','011':'exposure','007':'pressure','012':'custody','018':'grain','022':'vacancy','030':'sleeve','032':'parallax','084':'readerfocus'}
def run(a,ch):
    name=a.run+ch
    exe=Path(a.exe).resolve() if a.exe else GODOT
    cmd=[str(exe)]
    if not a.exe:cmd.extend(['--path',str(ROOT/'source')])
    cmd+=['--resolution',a.size,'--position','-5700,-5900','--fixed-fps','24','--disable-vsync','--audio-driver','Dummy','--','--showcase','--report='+name,'--quick','--chapters='+ch,'--qa-load='+a.entry+'@'+ch]
    if a.mode=='full':cmd+=['--navigate','--desk-save']
    if a.mode in ['pad','keys']:cmd+=['--study-'+a.mode]
    if a.selected:cmd.append('--selected')
    if a.acted:cmd.append('--acted')
    if a.feature:cmd.append('--feature')
    if a.parsed:cmd+=a.parsed
    folder=quality_job(name)
    out=ROOT/'qa'/(name+'.txt')
    err=out.with_suffix('.err')
    if out.exists() or err.exists() or folder.exists():raise FileExistsError(name)
    start=time.monotonic()
    with out.open("xb") as log, err.open("xb") as errors:
        code=subprocess.run(cmd,cwd=ROOT,creationflags=subprocess.CREATE_NO_WINDOW,stdout=log,stderr=errors,env=recording_env(),timeout=1800).returncode
    summary=folder/'result.json'
    info=json.loads(summary.read_text('utf-8-sig')) if summary.exists() else {}
    log=out.read_text('utf-8-sig',errors='replace')
    mistakes=err.read_text('utf-8-sig',errors='replace')
    scenes=[s['at'] for s in info.get("scenes",[])]
    seen=[s for s in scenes if '_study_' in s]
    fail=code!=0 or 'POINTER PASS' not in log or 'ERROR:' in mistakes or info.get('input')!='Viewport.push_input' or info.get('final_mode')!='finish'
    registry=dict(BASES)
    if a.alternate:registry['092']='trackglass'
    if ch=='092' and not a.alternate and (seen or info.get('flags',{}).get('092.study_trackglass')):fail=True
    if ch in registry and not a.mixed:
        lessons=[registry[ch]] if isinstance(registry[ch],str) else registry[ch]
        for desk in lessons:
            if sum('_study_'+desk+'_' in k for k in seen)<6:fail=True
            if info.get('flags',{}).get(ch+'.study_'+desk)!=True:fail=True
        if not all(any('_study_'+desk+'_' in k for desk in lessons) for k in seen):fail=True
        if a.mode in ('keys','pad') and info.get('desk_input')!=a.mode:fail=True
        rows=[json.loads(v) for v in (folder/'input.jsonl').read_text('utf-8-sig').splitlines()] if (folder/'input.jsonl').exists() else []
        if a.mode in ('keys','pad'):
            for lesson in lessons:
                order=info.get('confirmed_study',{}).get(lesson,[])
                gestures=[e for e in rows if '_study_'+lesson+'_' in e['screen'] and e['id'].startswith('study:')]
                accepted=[e['id'][6:] for e in gestures if e.get('accept')]
                if not order or order!=accepted or order[-1]!='record' or len(order)!=sum('_study_'+lesson+'_' in k for k in seen):fail=True
                if any(e['kind']!=a.mode for e in gestures):fail=True
        if a.mode=='full' and not all(any(e.get('id')==target for e in rows) for target in ('study:record','slot:4','accept')):fail=True
    result={'name':name,'chapter':ch,'pass':not fail,'code':code,'input':a.mode,'source':exe.name,'build':info.get('build'),'steps':len(seen),'operations':info.get('actions'),'archives':len(list(folder.glob('*.png'))),'desk_buttons':info.get('desk_count',0),'seconds':round(time.monotonic()-start,2),'stderr':mistakes[:360],'tail':log[-350:] if fail else ''}
    print(json.dumps(result,ensure_ascii=False),flush=True)
    return result
def main():
    p=argparse.ArgumentParser()
    p.add_argument('run',type=str)
    p.add_argument('--entry',default='4468-1797254019')
    p.add_argument('--size',default='1600x900')
    p.add_argument('--exe',default='')
    p.add_argument('--mode',choices=['quick','full','pad','keys'],default='full')
    p.add_argument('--jobs',type=int,default=1)
    p.add_argument('--chapters',default=','.join(BASES))
    p.add_argument('--mixed',action='store_true')
    p.add_argument('--alternate',action='store_true',help='use the special inspection checks on an eligible QA entry')
    p.add_argument('--selected',action='store_true')
    p.add_argument('--acted',action='store_true')
    p.add_argument('--feature',action='store_true')
    p.add_argument('--extra',default='')
    a=p.parse_args()
    assert re.fullmatch('[a-zA-Z0-9_]+',a.run)
    a.parsed=a.extra.split()
    chapters=a.chapters.split(',')
    assert all(re.fullmatch(r'\d{3}[ab]?',ch) for ch in chapters)
    report=ROOT/'qa'/(a.run+'.json')
    assert not report.exists()
    with concurrent.futures.ThreadPoolExecutor(max_workers=a.jobs) as pool:rows=list(pool.map(lambda k:run(a,k),chapters))
    report.write_text(json.dumps(rows,ensure_ascii=False,indent=2),'utf8')
    ok=all(r['pass'] for r in rows)
    print("PASS" if ok else "FAIL",len(rows),sum(int(r['operations'] or 0) for r in rows),flush=True)
    if not ok:sys.exit(1)
if __name__=='__main__':main()


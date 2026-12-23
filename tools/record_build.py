"""Capture and verify a batch of actual Windows Godot runs. No player saves are read.
Run only with explicit take names. This process never schedules a task or modifies a build.
"""
import json,shutil,subprocess,time,re,sys,traceback,os,hashlib,argparse
from pathlib import Path
from quality_paths import ROOT,LEGACY,quality_job,recording_env
from movie_index import CATALOG
from long_take import seal
def stamp(*a):print(time.strftime('%H:%M:%S'),*a,flush=True)
def guard(minimum):
    available=shutil.disk_usage(ROOT).free
    if available<minimum*10**9:raise OSError(f'Need {minimum} GB free before take on {ROOT.drive}. Found {available/1e9:.2f}.')
def read(p):return json.loads(p.read_text('utf-8-sig'))
def input_save(take):
    d=read(quality_job(take)/'result.json')
    assert d.get('pass') and d['final_mode']=='finish' and d['input']=='Viewport.push_input'
    m=re.fullmatch(r'user://quality/showcase/([0-9]+-[0-9]+)/',d['qa_root'])
    assert m and (LEGACY/'showcase'/m[1]).is_dir()
    return m[1]
def verify_origin(exe,version,mode):
    manifest=read(exe.parent/'manifest.json')
    assert manifest['edition']==mode
    assert manifest['build']==f'0.{version}.0'
    for f in [exe,exe.with_suffix('.pck')]:
        with f.open('rb') as fp:assert hashlib.file_digest(fp,'sha256').hexdigest()==manifest['files'][f.name]['sha256'],f
def settings(name,source):
    m=re.fullmatch(r'(play|lunch|plate|chest|lens|coda|case6|case8|case12)(\d\d)(0?)',name)
    assert m,name
    stem,ver=m[1],m[2]
    mode='ChapterOne' if stem in ['play','lunch'] else 'Complete'
    exe=(ROOT/'release/Windows'/('0.'+ver)/mode if int(ver)>=20 else ROOT/'build'/(mode+ver))/'SilentTestimony.exe'
    verify_origin(exe,ver,mode)
    if stem=='play':
        args=['--guided','--pair=00','--jobcopy']
        if int(ver)>=20:args+=['--tripod','--read-leaf']
    elif stem=='lunch':
        entry=input_save('play'+ver+'0')
        args=['--feature','--qa-load='+entry,'--chapters=001','--duo=031']
    else:
        ch={'plate':'039','chest':'097','lens':'052','coda':'100','case6':'006','case8':'008','case12':'012'}[stem]
        assert re.fullmatch(r'[0-9]+-[0-9]+',source) and (LEGACY/'showcase'/source/('entry'+ch+'.json')).is_file()
        args=['--feature','--qa-load='+source+'@'+ch,'--chapters='+ch]
    if name=='plate190':args.remove('--feature')
    return exe,args
def close(name):
    out=ROOT/'qa'/(name+'.txt')
    err=out.with_suffix('.err')
    report=out.read_text('utf-8-sig',errors='replace')
    mistakes=err.read_text('utf-8-sig',errors='replace')
    assert 'POINTER PASS' in report and 'Done recording movie at path:' in report
    assert all(tag not in report+mistakes for tag in ['ERROR:','SCRIPT ERROR','POINTER FAIL','CRASH:']),mistakes[-482:]
    guard(7 if name.startswith('play') else 5)
    stamp('Encoding',name)
    seal(name)
    meta=ROOT/'capture'/name/'encoded'
    receipt=read(meta/'receipt.json')
    target=ROOT/'release/视频'/('0.'+receipt['build'].split('.')[1])/receipt['name']
    with target.open('rb') as stream:assert hashlib.file_digest(stream,'sha256').hexdigest()==receipt['sha256']
    stamp('SEALED',name,receipt['frames'],target)
def record(name,source):
    # Reserve for MJPEG+stereo PCM, the decoded stream, the final mux and headroom.
    guard(22 if name.startswith('play') else 12)
    if name not in CATALOG and not re.fullmatch(r'case(6|8|12)(19|20)',name):raise KeyError(name)
    exe,args=settings(name,source)
    output=ROOT/'capture'/name
    txt=ROOT/'qa'/(name+'.txt')
    err=txt.with_suffix('.err')
    if any(f.exists() for f in [output,txt,err,quality_job(name)]):raise FileExistsError(name)
    output.mkdir()
    cmd=[str(exe),'--position','-6000,-6000','--fixed-fps','30','--disable-vsync','--write-movie',str(output/'film.avi'),'--','--showcase','--report='+name,*args]
    (output/'launch.json').write_text(json.dumps(cmd,ensure_ascii=False,indent=2),'utf8')
    stamp('RUN',*cmd)
    with txt.open('xb') as log,err.open('xb') as errors:
        subprocess.run(cmd,cwd=ROOT,creationflags=subprocess.CREATE_NO_WINDOW,stdout=log,stderr=errors,env=recording_env(),check=True)
    close(name)
def main():
    a=argparse.ArgumentParser()
    a.add_argument('--entry',default='4468-1797254019')
    a.add_argument('takes',nargs='+',help='Names as in movie_index. Use + prefix for previously recorded, closed takes.')
    args=a.parse_args()
    failures=[]
    for task in args.takes:
        name=task.removeprefix('+')
        if not re.fullmatch('[a-z0-9]{3,14}',name):raise ValueError(name)
        try:
            if task.startswith('+'):close(name)
            else:record(name,args.entry)
        except Exception as e:
            stamp('FAILED',name,repr(e));traceback.print_exc();failures.append(name)
    if failures:sys.exit('Failed: '+','.join(failures))
    stamp('SUCCESS',*args.takes)
if __name__=='__main__':main()

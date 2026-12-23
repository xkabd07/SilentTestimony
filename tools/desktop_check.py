"""Run capture tests from a build without a Godot editor.
Use --suite 16 or --run name=chapter. Each named run is single-use.
Never opens the user's personal saves. QA saves stay under 'quality'.
"""
from pathlib import Path
import argparse, sys, time, subprocess, os, json, re
from certify_run import ROOT, quality_job, read
from quality_paths import recording_env

published=False

def standalone(v,chapter=False):
    exe=ROOT/'build'/(('ChapterOne' if chapter else 'Complete')+v)/'SilentTestimony.exe'
    if published:
        exe=ROOT/'release/Windows'/('0.'+v)/('ChapterOne' if chapter else 'Complete')/'SilentTestimony.exe'
        import hashlib
        receipt=json.loads((exe.parent/'manifest.json').read_text('utf8'))
        assert receipt['build']=='0.'+v+'.0'
        for key,item in receipt['files'].items():
            path=exe.parent/key
            assert path.stat().st_size==item['size']
            with path.open('rb') as stream:assert hashlib.file_digest(stream,'sha256').hexdigest()==item['sha256']
    if not exe.is_file() or not exe.with_suffix('.pck').is_file():raise FileNotFoundError(exe)
    return exe

def play(v,job,extra,chapter=False,res='1920x1080',fps=15):
    executable=standalone(v,chapter)
    output=ROOT/'qa'/(job+'.txt')
    errors=ROOT/'qa'/(job+'.err')
    if re.fullmatch(r'[a-zA-Z0-9_]+',job) is None:raise ValueError(job)
    if quality_job(job).exists(): raise FileExistsError(job)
    args=[str(executable),'--resolution',res,'--position','-6000,-6000','--fixed-fps',str(fps),'--disable-vsync','--audio-driver','Dummy','--','--showcase','--report='+job,'--quick',*extra.split()]
    print(time.strftime('%H:%M:%S'),job,args[1:],flush=True)
    with output.open('xb') as log,errors.open('xb') as err:
        rc=subprocess.run(args,stdout=log,stderr=err,creationflags=subprocess.CREATE_NO_WINDOW,cwd=ROOT,env=recording_env()).returncode
    info=output.read_text('utf-8-sig',errors='replace')
    if rc or 'POINTER PASS' not in info or 'ERROR:' in info:
        raise RuntimeError((rc,job,info[-450:],errors.read_text('utf-8-sig',errors='replace')[-390:]))
    read(job)

if __name__=='__main__':
    p=argparse.ArgumentParser()
    p.add_argument('--suite',required=True)
    p.add_argument('--run',action='append',default=[])
    p.add_argument('--archive',default="4468-1797254019")
    p.add_argument('--tag',default='')
    p.add_argument('--published',action='store_true',help='run and verify the packaged private build')
    args=p.parse_args()
    published=args.published
    v=args.suite
    if not v.isdigit():raise ValueError(v)
    runs=args.run or ['dock'+v+'exe=075','claim'+v+'exe=080','demo'+v+'deep=first','whole'+v+'a=complete']
    failures=[]
    for entry in runs:
        job,chapter=entry.split('=',1)
        job+=args.tag
        try:
            if chapter=='first':
                play(v,job,'--navigate --contact --pair=01 --save-entries --museum --duo=120 --reconstruct=010 --walk=010 --nooks=010 --listen --learn',True)
            elif chapter=='complete':
                play(v,job,'--save-entries --chapters=100 --pair=00 --jobcopy',False,'1600x900')
            else:
                first,last=(chapter.split('-') if '-' in chapter else (chapter,chapter))
                play(v,job,f'--contact --navigate --qa-load={args.archive}@{first} --chapters={last}')
        except Exception as e:
            failures.append((job,str(e)))
            print(job,repr(e),flush=True)
    if failures:sys.exit(str(failures))
    print('All selected standalone runs passed.',flush=True)

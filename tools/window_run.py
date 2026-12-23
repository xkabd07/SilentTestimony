from pathlib import Path
import subprocess,sys,time
from certify_run import ROOT,quality_job,read
from quality_paths import recording_env
import argparse,re
if __name__=='__main__':
 p=argparse.ArgumentParser()
 p.add_argument('--tag',required=True)
 p.add_argument('--res',default='1280x720')
 p.add_argument('--exe',default='')
 p.add_argument('--launch',nargs='+',default=['039','097','100'])
 p.add_argument('--quick',action='store_true',help='Disable screenshots')
 p.add_argument('--from-run',default='4468-1797254019')
 p.add_argument('--add',default='')
 p.add_argument('--fps',default='16')
 a=p.parse_args()
 app=Path(a.exe).resolve() if a.exe else ROOT/'tools/bin/godot/Godot_v4.8-stable_win64_console.exe'
 assert app.is_file() and re.fullmatch('[a-zA-Z0-9_]+',a.tag)
 errors=[]
 for ch in a.launch:
    start,_,end=ch.partition('-')
    assert re.fullmatch('[0-9]{3}',start) and (not end or re.fullmatch('[0-9]{3}',end))
    name=a.tag+start
    if quality_job(name).exists():raise FileExistsError(quality_job(name))
    args=[str(app)]+([] if a.exe else ['--path','source'])
    args+=['--resolution',a.res,'--position','-6000,-6000','--fixed-fps',a.fps,'--disable-vsync','--audio-driver','Dummy','--','--showcase','--report='+name,'--quick','--navigate']
    args+=['--qa-load='+a.from_run+'@'+start,'--chapters='+(end or start)]+([] if a.quick else ['--contact'])+a.add.split()
    print(name, time.ctime(), str(app), ch, flush=True)
    log=ROOT/'qa'/(name+'.txt')
    err=log.with_suffix('.err')
    with log.open('xb') as out,err.open('xb') as er:
        proc=subprocess.run(args,stdout=out,stderr=er,cwd=ROOT,creationflags=subprocess.CREATE_NO_WINDOW,env=recording_env())
    try:
        assert proc.returncode==0 and 'POINTER PASS' in log.read_text('utf-8-sig')
        read(name)
    except Exception as e:
        errors.append((name,repr(e)))
        print('Error',name,err.read_text('utf-8-sig',errors='ignore')[:540],log.read_text('utf-8-sig',errors='ignore')[-380:],flush=True)
 if errors:sys.exit(str(errors))
 print('RUNS PASSED',flush=True)

"""Offline running time check in a fresh disposable directory.
The ordinary 30 Hz movie clock advances both audio and gameplay. Low resolution
intermediates are never passed to the audited release recording pipeline.
"""
from pathlib import Path
import json, re, os, sys, subprocess
import demo
from quality_paths import ROOT, quality_job, REPLAY, recording_env
def check(tag,flags):
    if not re.fullmatch(r'[a-zA-Z0-9]{4,32}',tag):raise ValueError(tag)
    if not flags or any(not a.startswith('--') or a.startswith(('--quick','--qa','--short','--contact','--report')) for a in flags):raise ValueError(flags)
    assert not quality_job(tag).exists()
    stage=REPLAY.parent/('preview_'+tag)
    if stage.exists():raise FileExistsError(stage)
    demo.stage=stage
    demo.stage_one()
    project=stage/'project.godot'
    unmodified=project.read_text('utf-8')
    mod=unmodified.replace('window_width_override=1920','window_width_override=512').replace('window_height_override=1080','window_height_override=288')
    assert unmodified!=mod and 'viewport_width=1600' in mod
    project.write_text(mod,'utf8')
    def execute(part,args):
        log=ROOT/'qa'/(tag+part+'.txt')
        err=ROOT/'qa'/(tag+part+'.err')
        with log.open('xb') as out,err.open('xb') as errors:
            cmd=[demo.engine,'--path',stage,*args]
            code=subprocess.run([str(p) for p in cmd],cwd=ROOT,stdout=out,stderr=errors,env=recording_env(),creationflags=subprocess.CREATE_NO_WINDOW).returncode
        read=lambda p:p.read_text('utf8',errors='replace')
        print(read(log)[-580:],flush=True)
        if code or 'ERROR:' in read(err) or 'ERROR:' in read(log):raise RuntimeError((part,code,read(err)[-720:]))
    execute('_import',['--headless','--import'])
    execute('',['--position','-5260,-5260','--disable-vsync','--fixed-fps','30','--write-movie',stage/'timing.avi',
              '--','--showcase','--report='+tag,'--chapters=001',*flags])
    play=json.loads((quality_job(tag)/'result.json').read_text('utf8'))
    assert play['pass'] and not play['quick']
    print(tag,play['frames'],play['seconds'],play['final_mode'],flush=True)
if __name__=='__main__':check(sys.argv[1],sys.argv[2:])

"""Local gameplay cuts. Only open a sealed continuous recording. Keep its original separately."""
from pathlib import Path
from footage import FF,verify,ROOT
from movie_pipe import digest
import json,shutil,subprocess as sp,os
D=ROOT/'release/视频/0.24'
film=next(D.glob('01_*.mp4'))
receipt=json.loads(film.with_suffix('.json').read_text('utf8'))
assert receipt['build']=='0.24.0' and receipt['continuous'] and digest(film)==receipt['sha256']
assert shutil.disk_usage(D).free>53*1024**3
cache=Path(os.environ.get('ST_CAPTURE_CACHE',ROOT/'capture'))/'cut240'
cache.mkdir(exist_ok=True,parents=True)
# 72 bpm. One beat is exactly 25 frames. In-points are seconds in the master.
shots=[
(6.75,4,'轨道'),(14.06,4,'水滴'),(31.75,4,'右鬓'),(55.5,4,'沿舱壁走'),
(122.25,4,'回水'),(190.8,4,'来客'),(210.05,4,'同名'),(248.1,4,'秒值'),
(298.25,8,'封存单'),(339.55,4,'地下二层'),(404.7,4,'摹图'),(465.55,4,'焦痕'),
(556.2,4,'质询'),(561.4,4,'更正'),(606.1,2,'手指'),(679.55,2,'调档'),
(750.0,4,'夜班'),(808.6,4,'登记'),(848.15,4,'院证'),(916.34,4,'附件库'),
(932.0,4,'封存像'),(1129.35,4,'联署'),(1177.5,4,'阅片'),(.52,6,'片名')]
def render(name,entries,score=False):
    out=D/(name+'.mp4')
    temp=cache/(name+'.mp4')
    audit=cache/name
    audit.mkdir(exist_ok=True)
    if temp.exists() or out.exists():raise FileExistsError(name)
    args=[str(FF),'-nostdin','-hide_banner','-v','error','-xerror']
    graph=[];edl=[];total=0
    for i,(start,n,label) in enumerate(entries):
        f=round(start*30)
        assert f>=0 and f+n<receipt['frames']
        edl.append(dict(label=label,start=f,frames=n,destination=total))
        args+=['-ss',str(f/30),'-t',str((n+6)/30),'-threads','1','-i',str(film)]
        fade=',fade=t=out:s='+str(n-16)+':n=16' if score and i==len(entries)-1 else ''
        graph+=[f'[{i}:v]trim=end_frame={n},settb=1/30,setpts=N,setsar=1{fade}[v{i}]']
        graph+=[f'[{i}:a]atrim=end_sample={n*1600},asetpts=N/SR/TB,afade=t=in:d=.03,afade=t=out:st={n/30-.05}:d=.045[a{i}]'.replace('d=.','d=0.')]
        total+=n
    count=len(entries)
    graph+=[''.join(f'[v{i}][a{i}]' for i in range(count))+f'concat=n={count}:v=1:a=1[visual][game]']
    if score:
        args+=['-i',str(ROOT/'source/audio/theme.ogg')]
        graph+=['[game]volume=0.28[fx]',f'[{count}:a]aresample=48000,atrim=end_sample={total*1600},asetpts=N/SR/TB,afade=t=in:d=0.32,afade=t=out:st={total/30-2.6}:d=2.6,volume=1.24[theme]','[fx][theme]amix=inputs=2:duration=first:normalize=0,alimiter=limit=0.88:latency=1,asettb=1/48000,asetpts=N[sound]']
    else:graph+=['[game]asettb=1/48000,asetpts=N[sound]']
    graph+=['[visual]settb=1/30,setpts=N[image]']
    (audit/'cut.avfilter').write_text(';\n'.join(graph),'utf8')
    args+=['-filter_complex_threads','2','-/filter_complex',str(audit/'cut.avfilter'),'-map','[image]','-map','[sound]','-map_metadata','-1','-map_chapters','-1','-c:v','libx264','-crf','16','-preset','veryfast','-threads','5','-g','60','-pix_fmt','yuv420p','-color_range','tv','-colorspace','bt709','-color_primaries','bt709','-color_trc','bt709','-fps_mode','passthrough','-enc_time_base:v','1:30','-c:a','aac','-ar','48000','-ac','2','-b:a','224k','-movflags','+faststart','-metadata','title=静默证词 · '+name.replace('_',' ')+' · 0.24.0',str(temp)]
    proc=sp.run(args,stderr=sp.PIPE,stdout=sp.PIPE,creationflags=sp.CREATE_NO_WINDOW)
    (audit/'encode.log').write_bytes(proc.stderr)
    if proc.returncode:raise ValueError(proc.stderr.decode('utf8','replace')[-750:])
    stats=dict(frames=total,resolution=[1920,1080],seconds=total/30)
    verify(temp,stats,audit)
    with temp.open("rb") as a,out.open('xb') as b:shutil.copyfileobj(a,b,1024*1024)
    assert digest(temp)==digest(out)
    stats.update(master=film.name,master_sha256=receipt['sha256'],version='0.24.0',fps=30,edited=score,score='theme' if score else None,cut=edl,sha256=digest(out))
    out.with_suffix('.json').write_text(json.dumps(stats,ensure_ascii=False,indent=2)+'\n','utf8')
    print(out.name,total,'frames',flush=True)
if __name__=='__main__':
    render('02_第十七滴_首章实机剪辑',[(s,k*25,l) for s,k,l in shots],True)
    render('03_起身与行走_连续节选',[(6.5,1665,'新游戏至暖板')])
    render('04_先让水绕过去_连续节选',[(100,2250,'回水管线')])
    render('05_列车上的两份权限_连续节选',[(1164.3,1830,'路上核一页')])

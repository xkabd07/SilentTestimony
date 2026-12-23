"""First-chapter trailer and a separate continuous instrument excerpt.
All video in/out points refer to the actual 0.21.0 Windows capture at 30 fps.
No retiming, optical flow, replacement gameplay, flattened mock UI or frame synthesis.
"""
from pathlib import Path
import os,sys,math,hashlib,json,re,shutil,subprocess as sp
os.environ['OMP_NUM_THREADS']='1'
os.environ['OPENBLAS_NUM_THREADS']='1'
import numpy as np
import soundfile as sf
from scipy import signal
from footage import ROOT,FF,verify
from portable import hashfile
from scene_sampler import check
read=lambda f:json.loads(f.read_text('utf-8-sig'))
fps=30
B='play210'
J='after210'
dest=ROOT/'release/视频/0.21'
# Ends are exclusive, and source times are on actual render frames.
# channel 'sync' keeps the complete line on screen; 'scene' is below the score.
CUT=[
 (92,B,450.62,'scene','同行 · 走近检材'),
 (150,B,466.36,'scene','斜光下拖动封签'),
 (210,B,492.70,'scene','隔片摹下裂口'),
 (420,B,297.10,'sync','柜里也叫陆原'),
 (500,B,349.52,'scene','三张报表'),
 (575,B,950.42,'scene','出示齿科收据'),
 (635,B,99.61,'scene','摸到第二处铜片'),
 (689,B,107.69,'scene','试压簧片'),
 (745,B,134.84,'scene','翻到梭腹'),
 (800,B,144.19,'scene','展开弧翼'),
 (900,B,155.57,'scene','接触平校片 · 借光合零'),
 (958,B,176.82,'scene','同径基准'),
 (1025,B,182.03,'scene','旧印浮出'),
 (1090,B,202.83,'scene','回到窄凹'),
 (1160,B,205.22,'scene','初读 1.98'),
 (1225,B,210.96,'scene','复测 2.02'),
 (1275,B,223.13,'scene','两足合回壳内'),
 (1345,B,1077.27,'silent','旧港雨夜 · 白栩'),
 (1400,B,1112.31,'silent','选择答复'),
 (1475,B,1197.27,'silent','递出院证'),
 (1540,B,1322.29,'scene','左上第二磨牙'),
 (1597,B,1325.09,'scene','填料的边缘'),
 (1650,B,1333.97,'scene','船医卷'),
 (1700,B,1352.32,'scene','转动本地检材阅盘'),
 (1756,B,1361.50,'scene','以齿位相接'),
 (1812,B,1498.94,'scene','扣上轮架'),
 (1866,B,1572.48,'scene','压记复核'),
 (1922,B,1672.90,'scene','接起两份记录'),
 (1985,B,1675.40,'scene','比对材料出处'),
 (2044,B,1716.23,'scene','落章'),
 (2154,J,26.165,'sync','纪行舟 · 窗光'),
 (2217,J,53.21,'scene','牵布耳'),
 (2280,J,75.00,'scene','沿两道浅棱入套'),
 (2400,'press',0.,'silent','标题 · 对光')]
def fmt(t):
    return str(round(t,8))
def process(args,capture=False):
    p=sp.run([str(FF),'-nostdin','-hide_banner','-loglevel','error','-n',*map(str,args)],stdout=sp.PIPE if capture else sp.DEVNULL,stderr=sp.PIPE,creationflags=sp.CREATE_NO_WINDOW)
    if p.returncode:
        print(p.stderr.decode('utf8','replace')[-1800:],flush=True)
        raise RuntimeError('Encoder failure '+str(p.returncode))
    return p.stdout
def manifest(kind,folder):
    raw=[];sources={};start=0
    cuts=CUT if kind=='trailer' else [(4410,B,87.2,'intact','顺手拿起比对尺到纸本复录')]
    for take in sorted({e[1] for e in cuts}):
        if take=='press':
            f=ROOT/'qa/proof21d/letterpress.png'
            sources[take]=dict(file=str(f.relative_to(ROOT)),sha256=hashfile(f))
            continue
        f,meta,d=check(take)
        receipt=read(f.parent/'receipt.json')
        assert receipt==read(dest/(Path(receipt['name']).stem+'.json'))
        assert d['build']=='0.21.0' and d['input']=='Viewport.push_input' and d['events']>0
        assert not d['quick'] and receipt['continuous'] and receipt['frames']==meta['frames']
        assert meta['sound']==hashfile(f.parent/'sound.flac') and meta['sample_rate']==48000
        sources[take]=dict(file=str(f.relative_to(ROOT)),sha256=meta['picture'],mix=meta['sound'],frames=meta['frames'],release=receipt['sha256'])
    for end,take,offset,channel,name in cuts:
        i=round(offset*fps);length=end-start
        assert i>=0 and length>=30
        if take!='press':assert i+length<=sources[take]['frames']
        raw.append(dict(take=take,channel=channel,origin=i,at=start,frames=length,cut=name))
        start=end
    return raw,dict(rushes=sources,frames=start,fps=fps,continuous=kind!='trailer',build='0.21.0',edit=raw)
def part(x,first,count):
    return x[first*1600:(first+count)*1600]
def clip_audio(source,n,frames):
    # Decode only this excerpt; FFmpeg's accurate seek discards earlier samples.
    sound=source.parent/'sound.flac'
    data=process(['-ss',fmt(n/30.),'-i',sound,'-map','0:a:0','-af','atrim=end_sample='+str(frames*1600),'-ar','48000','-ac','2','-f','f32le','pipe:1'],True)
    x=np.frombuffer(data,dtype='<f4').reshape(-1,2).copy()
    assert len(x)==frames*1600,(source,len(x),frames*1600)
    return x
def fade(x,a,b):
    x[:a]*=np.sin(np.linspace(0,np.pi/2,a))[:,None]**2
    x[-b:]*=np.cos(np.linspace(0,np.pi/2,b))[:,None]**2
def rms(x):
    return float(np.sqrt(np.mean(x*x,dtype=np.float64)+1e-12))
def addscore(out,edl,details):
    if out.name=='excerpt':raise ValueError
    src=ROOT/'qa/cut21a/score.flac'
    d=read(src.with_suffix('.json'))
    assert hashfile(src)==d['sha256']
    y,rate=sf.read(src,dtype='float32')
    assert rate==44100 and len(y)==80*rate
    y=signal.resample_poly(y,160,147,axis=0)
    n=len(y)
    assert n==2400*1600
    bus=np.zeros_like(y);voice=np.zeros_like(y);dips=[];cuts=[]
    for k in edl:
        chan=k['channel']
        if chan=='silent':continue
        clip=clip_audio(ROOT/details['rushes'][k['take']]['file'],k['origin'],k['frames'])
        fade(clip,310 if chan=='sync' else 1950,630 if chan=='sync' else 2780)
        if chan=='sync':
            val=min(2.35,.127/rms(clip))
            part(voice,k['at'],k['frames'])[:]+=clip*val
            dips.append((k['at']/fps,(k['at']+k['frames'])/fps))
        else:
            val=min(.65,.021/rms(clip))
            part(bus,k['at'],k['frames'])[:]+=clip*val
        k['sound_gain']=round(val,5)
    # Three complete pre-recorded voice lines bridge physical cuts. No new dialogue.
    catalog=read(ROOT/'source/data/voices.json')
    scenes=read(ROOT/'capture/play210/encoded/result.json')['scenes']
    commentaries=[(0,8535),(1045,6519),(1772,52093)]
    # Select on the literal first words, not a dynamic scene index.
    voiceovers=[(2,'来认尸的亲手写的。'),(1072,'复测也在两毫米上下。'),(1778,'这几行我能签。')]
    def timecode(s):
        m=round(1000*s)
        return '%02d:%02d:%02d,%03d'%(m//3600000,(m//60000)%60,(m//1000)%60,m%1000)
    for Frame,first in voiceovers:
        matches=[a for a in scenes if a['quote'].startswith(first)]
        assert len(matches)==1
        m=matches[0]
        token=hashlib.sha256((m['who']+'|'+m['quote']).encode()).hexdigest()[:18]
        data=catalog[token]
        path=ROOT/'source/voices'/(token+'.ogg')
        main,r=sf.read(path,dtype='float32',always_2d=True)
        main=signal.resample_poly(main,48000//math.gcd(r,48000),r//math.gcd(r,48000),axis=0)
        if main.shape[1]==1:main=np.repeat(main,2,axis=1)
        a=Frame*1600
        b=a+len(main)
        assert np.max(np.abs(voice[a:b]))<1.e-5,(Frame,b/48000.)
        fade(main,300,670)
        voice[a:b]+=main*(.109/rms(main))
        dips.append((a/48000.,b/48000.))
        cuts.append(dict(inframe=Frame,actor=m['who'],quote=m['quote'],key=token,sha256=hashfile(path),seconds=len(main)/48000.))
    sub=[]
    for line in cuts:
        sub.append([line['inframe']/fps,line['seconds'],line['actor'],line['quote']])
    for k in edl:
        if k['channel']!='sync':continue
        for m in read(ROOT/details['rushes'][k['take']]['file'].replace('picture.mp4','result.json'))['scenes']:
            if m['f']-1>=k['origin'] and m['f']-1<k['origin']+k['frames'] and m['quote'] and m['who']!='n':
                token=hashlib.sha256((m['who']+'|'+m['quote']).encode()).hexdigest()[:18]
                length=catalog[token]['length']
                local=m['f']-1-k['origin']
                assert local/30+length<=k['frames']/30+.015,(m['quote'],local,length)
                sub.append([(k['at']+local)/fps,length,m['who'],m['quote']])
    assert len(sub)==6,sub
    speakers={'b':'白序','j':'纪行舟','t':'谭峻'}
    subs=''
    for i,(a,length,actor,quote) in enumerate(sorted(sub)):
        assert i==0 or a>=last-.015
        last=a+length
        subs+=f'{i+1}\n{timecode(a)} --> {timecode(last)}\n{speakers[actor]}　{quote}\n\n'
    (out/'trailer.srt').write_text(subs,'utf-8-sig')
    x=np.arange(n,dtype=np.float64)/48000.
    duck=np.ones(n,np.float32)
    for first,last in dips:
        cv=np.interp(x,[first-.34,first+.036,last-.08,last+.59],[1.,.39,.39,1.])
        duck=np.minimum(duck,cv)
    # In-world punctuation. Separate the two sides of the brass grip in stereo.
    cues=[(.01,'latch',.052,-.1),(3.39,'foil',.044,.24),(5.78,'nibmark2',.039,-.17),
          (13.99,'leafup',.044,.1),(18.71,'stamp',.029,.16),(20.27,'groove21',.034,-.38),
          (20.98,'groove21',.037,.38),(21.93,'studpair',.04,0),(24.17,'rackfit',.028,.04),
          (25.89,'sightplate',.029,-.14),(29.66,'tick',.035,.14),(31.93,'indigochime',.032,.05),
          (34.77,'latch',.044,0),(36.8,'tick',.037,-.23),(38.95,'tick',.037,.23),
          (41.21,'clack',.04,.08),(42.42,'rainwipe',.021,.25),(45.82,'joinhands',.037,.13),
          (48.06,'cloth21',.04,-.17),(50.13,'enamelturn',.036,.07),(55.42,'keyroll',.042,.2),
          (58.0,'link',.038,.1),(60.58,'railfree',.029,-.3),(64.24,'bead',.035,0),
          (66.41,'stamp',.058,.1),(72.75,'cloth21',.035,.37),(75.03,'sleevefall',.042,-.2),
          (76.03,'ivorychime',.031,.22)]
    samples={}
    for when,id,level,pan in cues:
        path=ROOT/'source/audio'/(id+'.ogg')
        eff,r=sf.read(path,always_2d=True,dtype='float32')
        samples[id]=hashfile(path)
        eff=signal.resample_poly(eff,48000//math.gcd(r,48000),r//math.gcd(r,48000),axis=0)
        eff=eff[:int(1.85*48000)]
        if eff.shape[1]==1:eff=np.repeat(eff,2,axis=1)
        fade(eff,48,min(3400,len(eff)//5))
        a=round(when*48000)
        bus[a:a+len(eff)]+=eff*(level/rms(eff))*np.sqrt([1-pan,1+pan])
    mixed=y*(duck[:,None]*1.02)+voice+bus*.9
    wet=np.tanh(mixed*1.45)*.805
    fade(wet,310,37900)
    assert np.isfinite(wet).all()
    sf.write(out/'mix.flac',wet,48000,subtype='PCM_24')
    print('MIX',rms(wet),'peak',float(np.max(np.abs(wet))),flush=True)
    details['audio']=dict(score=d['sha256'],actors=cuts,sfx=cues,files=samples,mix=hashfile(out/'mix.flac'))
def encode(out,edl,details,kind):
    target=out/'edit.mp4'
    args=[];filters=[]
    for i,k in enumerate(edl):
        n=k['frames'];file=ROOT/details['rushes'][k['take']]['file']
        if k['take']=='press':
            args+=['-loop','1','-framerate','30','-threads','1','-t','4','-i',file]
            ops="scale=out_color_matrix=bt709:out_range=tv,format=yuv420p,fade=t=in:s=0:n=8,fade=t=out:s=101:n=18,"
        else:
            args+=['-ss',fmt(k['origin']/fps),'-threads','1','-t',fmt(n/fps+.085),'-i',file]
            ops="format=yuv420p,"
            if k['at']+n==2280:ops+='fade=t=out:s=56:n=7,'
        filters.append(f'[{i}:v]{ops}trim=end_frame={n},settb=1/30,setpts=N,setsar=1[v{i}]')
    if kind=='trailer':
        args+=['-i',out/'mix.flac']
    else:
        assert len(edl)==1
        args+=['-i',out/'part.flac']
    count=len(edl)
    filters+=[''.join('[v%d]'%i for i in range(count))+f'concat=n={count}:v=1:a=0,settb=1/30,setpts=N[out]']
    text=';\n'.join(filters)
    (out/'cut.avfilter').write_text(text,'utf-8')
    title='静默证词　第一章　实机剪辑' if kind=='trailer' else '静默证词　比对尺　首章连续实录节选'
    args+=['-filter_complex_threads','2','-/filter_complex',out/'cut.avfilter','-map','[out]','-map',str(count)+':a:0','-map_metadata','-1','-map_chapters','-1',
           '-color_range','tv','-colorspace','bt709','-color_trc','bt709','-color_primaries','bt709',
           '-c:v','libx264','-preset','fast','-threads','5','-profile:v','high','-level:v','4.2','-fps_mode','passthrough','-enc_time_base','1:30','-g','60','-pix_fmt','yuv420p']
    if kind=='trailer':args+=['-b:v','13500k','-maxrate','20000k','-bufsize','22500k','-x264-params','nal-hrd=vbr:aq-mode=3:qpmin=3']
    else:args+=['-crf','14','-tune','animation']
    args+=['-c:a','aac','-b:a','256k','-ar','48000','-ac','2','-metadata','title='+title,'-movflags','+faststart',target]
    process(args)
    print('ENCODED',target.name,target.stat().st_size,flush=True)
def test(out,details,kind):
    target=out/'edit.mp4'
    n=details['frames']
    verify(target,dict(frames=n,seconds=n/fps,resolution=[1920,1080]),out)
    report=(out/'verify.txt').read_text('utf-8')
    assert '48000 Hz, stereo' in report and '30 fps' in report
    assert (kind!='trailer' or target.stat().st_size*8/(n/fps)>5_300_000)
    x=process(['-i',target,'-vn','-map','0:a:0','-ac','2','-ar','48000','-f','f32le','pipe:1'],True)
    x=np.frombuffer(x,dtype='<f4').reshape(-1,2)
    assert abs(len(x)-n*1600)<1024 and np.max(np.abs(x))<.992
    stats=dict(pcm_samples=len(x),peak=float(np.max(np.abs(x))),rms=rms(x))
    for ch in range(2):
        stats['rms_'+str(ch)]=rms(x[:,ch])
        assert stats['rms_'+str(ch)]>.012
    details['decoded']=stats
    details['sha256']=hashfile(target)
    details['bytes']=target.stat().st_size
    details['type']=kind
    (out/'timeline.json').write_text(json.dumps(details,indent=2,ensure_ascii=False),'utf8')
    print('READY',details['sha256'],stats,flush=True)
def main():
    kind=sys.argv[1];name=sys.argv[2]
    assert kind in ('trailer','excerpt') and re.fullmatch(r'[A-Za-z0-9_]+',name)
    out=ROOT/'qa'/name
    out.mkdir(exist_ok=True)
    edl,detail=manifest(kind,out)
    print('Validated source files.',flush=True)
    cached=out/'routing.json'
    if not cached.exists():
        if kind=='trailer':addscore(out,edl,detail)
        else:
            clip=clip_audio(ROOT/detail['rushes'][B]['file'],edl[0]['origin'],edl[0]['frames'])
            sf.write(out/'part.flac',clip,48000,subtype='PCM_24')
            detail['audio']=dict(mix=hashfile(out/'part.flac'))
        cached.write_text(json.dumps(detail,ensure_ascii=False,indent=2),'utf-8')
    else:
        old=read(cached)
        for k in old['edit']:k.pop('sound_gain',None)
        assert edl==old['edit'] and detail['rushes']==old['rushes']
        detail=read(cached)
        assert hashfile(out/('mix.flac' if kind=='trailer' else 'part.flac'))==detail['audio']['mix']
    if not (out/'edit.mp4').exists():encode(out,edl,detail,kind)
    test(out,detail,kind)
if __name__=='__main__':main()

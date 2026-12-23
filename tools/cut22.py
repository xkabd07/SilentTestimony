"""Red Index, 0.22.0. Every source in the EDL is a new unaccelerated
Win64 take or the four-second title card. Do not use preview recordings.
The source manifest uses portable names, not local scratch directories.
"""
from cut21 import process,fmt,clip_audio,part,fade,rms,test,read,hashfile,ROOT,fps
from scene_sampler import check
from quality_paths import rushes
from pathlib import Path
import os,sys,math,hashlib,json,re,shutil,subprocess as sp
import numpy as np
import soundfile as sf
from scipy import signal
B='play220'
J='after220'
dest=ROOT/'release/视频/0.22'
def path_of(take):
    if take=='press':return ROOT/'qa/proof21e/letterpress.png'
    return rushes(take)/'picture.mp4'
def record(take):return ROOT/'capture'/take/'encoded'
# Times correspond to actual take playback. No speed changes.
CUT=[
 (79,B,517.32,'scene','走进核验室'),
 (144,B,564.56,'scene','斜光下的封口'),
 (214,B,590.11,'scene','隔着保护层摹下裂口'),
 (430,B,345.58,'sync','柜里的登记'),
 (499,B,407.61,'scene','三个时刻'),
 (563,B,426.75,'scene','同一处出单'),
 (625,B,821.20,'scene','质询巡更记录'),
 (698,B,141.06,'scene','铜窝辨向'),
 (755,B,148.10,'scene','试按簧片'),
 (811,B,175.08,'scene','翻到梭腹'),
 (875,B,183.66,'scene','落出弧翼'),
 (959,B,198.11,'scene','对光 · 合零'),
 (1012,B,217.27,'scene','借同径处校正'),
 (1067,B,224.21,'scene','抬起旧印'),
 (1126,B,245.72,'scene','半菱合正'),
 (1189,B,248.42,'scene','初读 1.98'),
 (1246,B,255.98,'scene','复测 2.02'),
 (1312,B,1143.29,'silent','旧港雨夜 · 白栩'),
 (1374,B,1163.61,'silent','接过汤碗'),
 (1433,B,1188.76,'silent','门前的选择'),
 (1500,B,1277.90,'silent','初见 · 院证'),
 (1563,B,1400.08,'scene','两人走向附件库'),
 (1623,B,1411.91,'scene','磨耗的方向'),
 (1688,B,1420.55,'scene','摹取合金薄边'),
 (1747,B,999.57,'scene','手批的后半截'),
 (1812,B,1435.23,'scene','船医日志'),
 (1870,B,1497.46,'scene','揭起拓片'),
 (1932,B,1612.19,'scene','两条记录'),
 (1988,B,1622.04,'scene','留下一条能证明的关联'),
 (2044,B,1671.71,'scene','落印'),
 (2154,J,26.165,'sync','纪行舟 · 窗光'),
 (2217,J,53.21,'scene','牵布耳'),
 (2280,J,75.00,'scene','沿两道浅棱入套'),
 (2400,'press',0.,'silent','标题 · 对光')]
def manifest():
    raw=[];sources={};start=0
    for take in sorted({e[1] for e in CUT}):
        if take=='press':
            f=path_of(take)
            sources[take]=dict(file='Production/Posters/letterpress.png',sha256=hashfile(f))
            continue
        f,meta,d=check(take)
        receipt=read(record(take)/'receipt.json')
        assert receipt==read(dest/(Path(receipt['name']).stem+'.json'))
        assert hashfile(dest/receipt['name'])==receipt['sha256']
        assert d['build']=='0.22.0' and d['input']=='Viewport.push_input' and d['events']>0
        assert not d['quick'] and receipt['continuous'] and not receipt['fast'] and receipt['frames']==meta['frames']
        assert meta['sound']==hashfile(f.parent/'sound.flac') and meta['sample_rate']==48000
        sources[take]=dict(file=receipt['name'],sha256=meta['picture'],mix=meta['sound'],frames=meta['frames'],release=receipt['sha256'],h264=receipt['h264'])
    for end,take,offset,channel,name in CUT:
        i=round(offset*fps);length=end-start
        assert i>=0 and length>=30
        if take!='press':assert i+length<=sources[take]['frames']
        raw.append(dict(take=take,channel=channel,origin=i,at=start,frames=length,cut=name))
        start=end
    assert start==2400 and raw[-1]['frames']==120
    return raw,dict(rushes=sources,frames=start,fps=fps,continuous=False,build='0.22.0',edit=raw)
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
        clip=clip_audio(path_of(k['take']),k['origin'],k['frames'])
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
    scenes=read(record(B)/'result.json')['scenes']

    # Select on the literal first words, not a dynamic scene index.
    voiceovers=[(3,'来认尸的亲手写的。'),(1055,'这个号是登记用的。'),(1319,'哥，汤里没放盐'),(1522,'检材对应的人'),(1872,'这几行我能签。')]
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
        for m in read(record(k['take'])/'result.json')['scenes']:
            if m['f']-1>=k['origin'] and m['f']-1<k['origin']+k['frames'] and m['quote'] and m['who']!='n':
                token=hashlib.sha256((m['who']+'|'+m['quote']).encode()).hexdigest()[:18]
                length=catalog[token]['length']
                local=m['f']-1-k['origin']
                assert local/30+length<=k['frames']/30+.015,(m['quote'],local,length)
                sub.append([(k['at']+local)/fps,length,m['who'],m['quote']])
    assert len(sub)==8,sub
    speakers={'b':'白序','j':'纪行舟','t':'谭峻','x':'白栩'}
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
    cues=[(.01,'latch',.055,-.1),(3.17,'foil',.044,.24),(5.86,'nibmark2',.04,-.17),
          (14.34,'leafup',.044,.1),(17.23,'stamp',.027,.16),(19.54,'keyroll',.028,-.20),
          (21.12,'groove21',.037,-.38),(22.57,'groove21',.037,.38),(24.52,'studpair',.04,0),
          (26.90,'rackfit',.025,.04),(28.48,'sightplate',.029,-.14),(31.05,'tick',.032,.14),
          (32.76,'indigochime',.032,.05),(35.54,'latch',.032,0),(38.48,'tick',.037,-.23),
          (40.86,'tick',.037,.23),(41.55,'rainwipe',.022,.25),(44.49,'joinhands',.032,.13),
          (48.05,'cloth21',.03,-.17),(52.60,'nibmark2',.025,.07),(55.6,'enamelturn',.037,.2),
          (57.2,'leafup',.042,-.1),(59.74,'keyroll',.038,.07),(61.15,'foil',.036,-.14),
          (63.7,'link',.038,.1),(65.16,'bead',.036,0),(67.58,'stamp',.058,.1),
          (72.75,'cloth21',.035,.37),(75.03,'sleevefall',.042,-.2),(76.03,'ivorychime',.031,.22)]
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
def encode(out,edl,details):
    target=out/'edit.mp4'
    args=[];filters=[]
    for i,k in enumerate(edl):
        n=k['frames'];file=path_of(k['take'])
        if k['take']=='press':
            args+=['-loop','1','-framerate','30','-threads','1','-t','4','-i',file]
            ops="scale=out_color_matrix=bt709:out_range=tv,format=yuv420p,fade=t=in:s=0:n=8,fade=t=out:s=101:n=18,"
        else:
            args+=['-ss',fmt(k['origin']/fps),'-threads','1','-t',fmt(n/fps+.085),'-i',file]
            ops="format=yuv420p,"
            if k['at']+n==2280:ops+='fade=t=out:s=56:n=7,'
        filters.append(f'[{i}:v]{ops}trim=end_frame={n},settb=1/30,setpts=N,setsar=1[v{i}]')
    args+=['-i',out/'mix.flac']
    count=len(edl)
    filters+=[''.join('[v%d]'%i for i in range(count))+f'concat=n={count}:v=1:a=0,settb=1/30,setpts=N[out]']
    text=';\n'.join(filters)
    (out/'cut.avfilter').write_text(text,'utf-8')
    title='静默证词　红菱 · 两个陆原　0.22.0 首章实机剪辑'
    args+=['-filter_complex_threads','2','-/filter_complex',out/'cut.avfilter','-map','[out]','-map',str(count)+':a:0','-map_metadata','-1','-map_chapters','-1',
           '-color_range','tv','-colorspace','bt709','-color_trc','bt709','-color_primaries','bt709',
           '-c:v','libx264','-preset','fast','-threads','5','-profile:v','high','-level:v','4.2','-fps_mode','passthrough','-enc_time_base','1:30','-g','60','-pix_fmt','yuv420p']
    args+=['-b:v','13500k','-maxrate','20000k','-bufsize','22500k','-x264-params','nal-hrd=vbr:aq-mode=3:qpmin=3']

    args+=['-c:a','aac','-b:a','256k','-ar','48000','-ac','2','-metadata','title='+title,'-movflags','+faststart',target]
    process(args)
    print('ENCODED',target.name,target.stat().st_size,flush=True)
def run(name):
    assert __debug__ and re.fullmatch('cut22[a-z]+',name)
    out=rushes(name).parent
    out.mkdir(parents=True,exist_ok=True)
    edl,detail=manifest()
    print('Validated source files.',flush=True)
    cached=out/'routing.json'
    detail['cut_recipe']=hashfile(Path(__file__))
    if not cached.exists():
        addscore(out,edl,detail)
        cached.write_text(json.dumps(detail,ensure_ascii=False,indent=2),'utf-8')
    else:
        old=read(cached)
        for k in old['edit']:k.pop('sound_gain',None)
        assert all(detail[k]==old[k] for k in detail)
        detail=read(cached)
        assert hashfile(out/'mix.flac')==detail['audio']['mix']
    if not (out/'edit.mp4').exists():encode(out,edl,detail)
    test(out,detail,'trailer')
if __name__=='__main__':run(sys.argv[1])

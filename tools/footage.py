"""Demultiplex an intact Godot 4.8 movie stream in capture order.
No frame creation, interpolation, retiming, trimming or image editing.
The AVI index carries uint32 offsets. Read the 00db and 01wb payloads directly,
verify every paired audio block, then ask ffmpeg to encode the exact sequence.
"""
from pathlib import Path
from datetime import datetime
import sys, os, hashlib, json, wave, struct, subprocess, re, shutil
ROOT=Path(__file__).resolve().parents[1]
FF=next((ROOT/'tools/lib/imageio_ffmpeg/binaries').glob('ffmpeg*.exe'),None) or shutil.which('ffmpeg')
from quality_paths import quality_job
CHAPTERS=[
 ('title','静默证词'),('001_0_slate','十三点零七分十二秒'),('001_2_field','旧港公寓 · 现场调查'),
 ('001_5_talk_knock','来访的警正'),('001_9_bench_reports','三份报告'),('001_13_talk_rail','第三殡仪馆'),
 ('001_14_field','封条与鞋印'),('ui_save','保留档案与读档'),('001_14_bench_bag','随身物品'),
 ('001_15_talk_keeper','质询 · 老廖'),('001_20_route','记录之间的分歧'),('001_26_talk_visitor','返航人'),
 ('001_31_bench_writes','返程 · 写入记录'),('001_34_talk_soup','一碗汤'),('001_37_bench_registry','同一登记号'),
 ('001_41_talk_morning','乔氏齿科 · 初见纪行舟'),('001_45_bench_dental','磨牙修复的两条记录'),
 ('001_50_route','临时委托'),('001_52_field','附件库 · 复写件与称重'),('001_59_link','关联证据'),
 ('001_60_bench_verdict','有限意见'),('ui_tree','决策树'),('001_62_talk','机械表'),('001_63_finish','首章归档')]
def read_chunk(f):
    at=f.tell()
    raw=f.read(8)
    if len(raw)!=8:raise ValueError(('missing chunk',at,len(raw)))
    t,n=struct.unpack('<4sI',raw)
    if n>32*1024*1024: raise ValueError(('invalid size',at,n))
    b=f.read(n)
    if n!=len(b):raise ValueError(('truncated',at,n,len(b)))
    if n&1:assert len(f.read(1))==1
    return t,b
def unpack(folder,movie,limit=0):
    with movie.open('rb',buffering=4<<20) as f:
        header=f.read(512)
        if not header.startswith(b'RIFF') or header[8:12]!=b'AVI ':raise ValueError(movie)
        avih=struct.unpack_from('<14I',header,header.index(b'avih')+8)
        fps=round(1000000/avih[0])
        width,height=avih[8:10]
        frames=avih[4]
        pcm=struct.unpack_from('<2H2I2H',header,header.index(b'strf',header.index(b'auds'))+8)
        if not limit and not frames:raise ValueError('Movie writer still open')
        if pcm[0]!=1 or pcm[1]!=2 or pcm[5]!=16 or pcm[2]%fps:raise ValueError(pcm)
        f.seek(header.index(b'movi')+4)
        total=limit or frames
        print('demux',movie,width,height,fps,total,pcm,flush=True)
        v=folder/'sequence.mp4'
        a=folder/'mix.wav'
        if v.exists() or a.exists(): raise FileExistsError(f'Use a separate folder: {folder}')
        args=[str(FF),'-n','-hide_banner','-loglevel','warning','-nostats','-framerate',str(fps),'-f','mjpeg','-threads','3','-i','pipe:0',
        '-map','0:v:0','-fps_mode','passthrough','-vf','scale=in_range=full:out_range=tv:in_color_matrix=bt601:out_color_matrix=bt709,format=yuv420p',
        '-color_range','tv','-colorspace','bt709','-color_trc','bt709','-color_primaries','bt709',
        '-c:v','libx264','-threads','5','-preset','veryfast','-crf','14','-g',str(fps*2),'-an',str(v)]
        hv=hashlib.sha256();ha=hashlib.sha256()
        n_audio=0
        with (folder/'encoding.log').open('wb') as log, wave.open(str(a),'wb') as sound:
            sound.setparams((pcm[1],2,pcm[2],0,'NONE','PCM'))
            p=subprocess.Popen(args,stdin=subprocess.PIPE,stdout=log,stderr=log,creationflags=subprocess.CREATE_NO_WINDOW)
            try:
                for i in range(total):
                    k,b=read_chunk(f)
                    if k != b'00db' or b[:2]!=b'\xff\xd8' or b[-2:]!=b'\xff\xd9':raise ValueError((i,k,'frame',len(b)))
                    hv.update(b)
                    p.stdin.write(b)
                    k,b=read_chunk(f)
                    if k!=b'01wb' or len(b)!=pcm[3]//fps:raise ValueError((i,k,'pcm',len(b)))
                    ha.update(b)
                    sound.writeframesraw(b)
                    n_audio+=len(b)//pcm[4]
                    if i%1500==0: print(datetime.now().isoformat(timespec='seconds'),i,'of',total,'at byte',f.tell(),flush=True)
                if not limit:
                    tag,idx=read_chunk(f)
                    if tag!=b'idx1' or len(idx)!=total*32 or f.read(1):raise ValueError(('unexpected end',tag,len(idx),total*32))
            finally:
                p.stdin.close()
                code=p.wait()
        if code:raise RuntimeError(code)
        assert n_audio*fps==total*pcm[2]
        report={'path':str(movie),'size':movie.stat().st_size,'resolution':[width,height],'fps':fps,'frames':total,'seconds':total/fps,'pcm_rate':pcm[2],'pcm_samples_per_channel':n_audio,'audio_sha256':ha.hexdigest(),'mjpeg_sha256':hv.hexdigest(),'full_recording':not limit}
        (folder/'demux.json').write_text(json.dumps(report,ensure_ascii=False,indent=2),encoding='utf8')
        return report
def metadata(folder,stats,driver,title,custom=None):
    fps=stats['fps']
    n=stats['frames']
    scenes=driver.get('scenes',[])
    pad=max(0,n-driver.get('frames',n)) if not driver.get('quick',False) else 0
    if pad>fps*2:raise ValueError(('misaligned',pad))
    chapters={}
    tracks=custom if custom is not None else CHAPTERS
    if scenes:
        for key,label in tracks:
            for e in scenes:
                if e['at'].startswith(key):
                    start=0 if e['f']<=2 else e['f']-1
                    if start<n:chapters[start]=label
                    break
    chapters.setdefault(0,title)
    marks=sorted(chapters)
    meta=[';FFMETADATA1','title='+title,'comment=Godot 4.8 x64 · 游戏构建定帧直录 · 鼠标输入脚本 · 原始顺序']
    names=[]
    for idx,t in enumerate(marks):
        end=(marks+[n])[idx+1]
        meta+=['[CHAPTER]','TIMEBASE=1/'+str(fps),'START='+str(t),'END='+str(end),'title='+chapters[t]]
        sec=round(t/fps)
        names.append(f'{sec//60:02d}:{sec%60:02d}  {chapters[t]}')
    (folder/'chapters.ffmeta').write_text('\n'.join(meta)+'\n',encoding='utf8')
    (folder/'chapters.txt').write_text('\n'.join(names)+'\n',encoding='utf8')
def verify(video,stats,folder):
    proc=subprocess.run([str(FF),'-hide_banner','-v','info','-nostats','-xerror','-i',str(video),'-af','volumedetect','-progress','pipe:1','-f','null','-'],capture_output=True,creationflags=subprocess.CREATE_NO_WINDOW)
    text=proc.stderr.decode('utf8','replace')
    log=proc.stdout.decode('utf8','replace')
    (folder/'verify.txt').write_text(text+'\n'+log,encoding='utf8')
    assert proc.returncode==0 and 'progress=end' in log,proc.returncode
    decoded=int(re.findall(r'frame=(\d+)',log)[-1])
    assert decoded==stats['frames'],(decoded,stats['frames'])
    assert f"{stats['resolution'][0]}x{stats['resolution'][1]}" in text
    assert 'Audio: aac' in text and 'Video: h264' in text
    assert 'max_volume: -91.0' not in text
    print('VERIFIED',decoded,stats['seconds'],video.stat().st_size,'bytes',video,flush=True)
    print('\n'.join(x for x in text.splitlines() if 'volume:' in x and 'dB' in x))
def publish(folder,title,stats,driver,output,custom=None):
    metadata(folder,stats,driver,title,custom)
    output.parent.mkdir(parents=True,exist_ok=True)
    args=[str(FF),'-n','-hide_banner','-v','error','-i',str(folder/'sequence.mp4'),'-i',str(folder/'mix.wav'),'-i',str(folder/'chapters.ffmeta'),'-map','0:v','-map','1:a','-map_metadata','2','-map_chapters','2','-c:v','copy','-c:a','aac','-b:a','224k','-movflags','+faststart',str(output)]
    subprocess.run(args,check=True,creationflags=subprocess.CREATE_NO_WINDOW)
    verify(output,stats,folder)
def main():
    key=sys.argv[1]
    movie=ROOT/'capture'/key/(sys.argv[2] if len(sys.argv)>2 else 'film.avi')
    opt=int(sys.argv[3]) if len(sys.argv)>3 else 0
    folder=movie.parent/('encoded' if not opt else f'probe{opt}')
    folder.mkdir(exist_ok=True)
    check=folder/'demux.json'
    stats=json.loads(check.read_text(encoding='utf8')) if check.exists() else unpack(folder,movie,opt)
    if key=='movie1080' and not opt:
        driver=json.loads((quality_job(key)/'result.json').read_text(encoding='utf8'))
        assert not driver['quick'] and driver['pass'] and driver['final_mode']=='finish'
        assert 15*60<=stats['seconds']<=30*60,stats['seconds']
        for n in ['input.jsonl','result.json']:shutil.copyfile(quality_job(key)/n,folder/n)
        title='静默证词  |  第一章  ·  连续实机'
        output=ROOT/'release/视频/01_第一章_连续实机_1080p.mp4'
    else:
        driver={}
        title='实机校验'
        output=folder/'test.mp4'
    publish(folder,title,stats,driver,output)
if __name__=='__main__':main()


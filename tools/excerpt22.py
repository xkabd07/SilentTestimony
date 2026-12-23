"""0.22.0 physical gauge. Select one closed interval of GOPs from the same
ChapterOne recording. The measuring scene is never decoded for editing.
Packet hashes include any codec reorder. Start/end are display indices.
Use ST_CAPTURE_CACHE for optional scratch disk as in capture_edition.
"""
from cut21 import process,test,read,hashfile,ROOT,fmt
from quality_paths import rushes
from pathlib import Path
import sys,re,json,hashlib,struct
TAKE='play220'
rate=30
def box_children(f,start,stop):
    while start+8<=stop:
        f.seek(start)
        size,key=struct.unpack('>I4s',f.read(8))
        header=8
        if size==1:
            size=struct.unpack('>Q',f.read(8))[0]
            header=16
        if size==0:size=stop-start
        assert header<=size<=stop-start
        yield key,start+header,start+size
        start+=size
def syncs(file):
    # Single-stream x264 MP4 from MovieWriter, not the final mux.
    with file.open('rb') as src:
        start=0;stop=file.stat().st_size
        for expected in (b'moov',b'trak',b'mdia',b'minf',b'stbl',b'stss'):
            (start,stop),=[(a,b) for name,a,b in box_children(src,start,stop) if name==expected]
        src.seek(start+4);count=struct.unpack('>I',src.read(4))[0]
        assert stop-start==8+4*count
        frames=[n-1 for n in struct.unpack('>%dI'%count,src.read(4*count))]
        assert frames[0]==0 and all(0<b-a<=60 for a,b in zip(frames,frames[1:]))
        return frames
def packets(file,limit):
    raw=process(['-i',file,'-an','-map','0:v:0','-c:v','copy','-frames:v',str(limit),'-f','framehash','-hash','sha256','pipe:1'],True)
    rows=[r.split(',') for r in raw.decode('ascii').splitlines() if not r.startswith('#') and r.strip()]
    return [(int(r[-2]),r[-1].strip()) for r in rows]
def check(take):
    from scene_sampler import check as valid
    f,meta,data=valid(take)
    folder=ROOT/'capture'/take/'encoded'
    src=read(folder/'receipt.json')
    assert src['build']=='0.22.0' and src['frames']==meta['frames'] and src['continuous'] and not src['fast']
    assert src['mode']=='chapter' and src['take']==take and src['chapters']>25
    assert hashfile(ROOT/'release/视频/0.22'/src['name'])==src['sha256']
    assert hashfile(f.parent/'sound.flac')==meta['sound']
    events=[json.loads(x) for x in (folder/'input.jsonl').read_text('utf8').splitlines()]
    return f,src,events,data['scenes']
def interval(f,events,scenes):
    keys=syncs(f)
    def hit(key,occ=0):
        return [row['frame'] for row in events if row['id']==key][occ]
    def at(prefix):
        return next(row['f']-1 for row in scenes if row['at'].startswith(prefix))
    begin=max(n for n in keys if n<=hit('hf:001')-44)
    stop=at('001_3_talk_valve_2_')
    end=max(n for n in keys if n<=stop)
    assert 4000<end-begin<4850 and end-at('001_3_talk_valve_1_')>=60
    entries=[
        (begin,'三号接头 · 取尺'),(hit('hf:body')-18,'辨认掌心的铜指窝'),
        (hit('hf:press')-23,'试簧片'),(hit('cc:open')-19,'确认三处支承'),
        (hit('sh:view')-8,'翻到梭腹'),(hit('sh:travel')-13,'试针程与旧挡'),
        (hit('sh:deploy')-9,'展开弧翼'),(hit('g_handle')-24,'平校片上合零'),
        (hit('g_handle',2)-38,'同径完好处定基准'),(hit('g_detail')-4,'借斜光辨认旧印'),
        (at('001_2_talk_gauge_bad'),'误落宽凹'),(hit('g_handle',4)-22,'回到窄凹'),
        (hit('eye:half')-16,'校正视线 · 初测'),(hit('eye:half',1)-24,'反向校正 · 复测'),
        (at('001_2_talk_gauge_checked_1_'),'保留读差'),(at('001_2_talk_gauge_end'),'收针与纸本')]
    assert all(a<b for (a,_),(b,_) in zip(entries,entries[1:])) and entries[-1][0]<end
    return begin,end,[(n-begin,label) for n,label in entries]
def run(name):
    assert re.fullmatch(r'[a-z0-9_]+',name) and __debug__
    out=rushes(name).parent
    out.mkdir(exist_ok=True,parents=True)
    f,rec,events,scenes=check(TAKE)
    start,end,chapter=interval(f,events,scenes)
    n=end-start;when=fmt(start/30.)
    print('IDR to IDR',start,end,chapter,flush=True)
    md=';FFMETADATA1\ntitle=静默证词　掌中与弧面　首章实机连续节选\n'
    for i,(frame,label) in enumerate(chapter):
        stop=chapter[i+1][0] if i+1<len(chapter) else n
        md+=f'[CHAPTER]\nTIMEBASE=1/30\nSTART={frame}\nEND={stop}\ntitle={label}\n'
    (out/'chapters.ffmeta').write_text(md,'utf8')
    part=out/'video.mp4';mux=out/'edit.mp4'
    if not part.exists():
        process(['-ss',when,'-i',f,'-an','-map','0:v:0','-c:v','copy','-frames:v',str(n),part])
    reference=packets(f,end)[start:end]
    assert len(reference)==n and packets(part,n+1)==reference
    if not mux.exists():
        process(['-i',part,'-i',f.parent/'sound.flac','-f','ffmetadata','-i',out/'chapters.ffmeta','-map','0:v','-map','1:a','-map_chapters','2','-map_metadata','2','-c:v','copy','-af',f'atrim=start_sample={start*1600}:end_sample={end*1600},asetpts=PTS-STARTPTS','-c:a','aac','-ar','48000','-b:a','240k','-movflags','+faststart',mux])
    assert packets(mux,n+1)==reference
    print('Verified unchanged payload for',n,'H.264 packets',flush=True)
    d=dict(frames=n,fps=30,source_first=start,exclusive_end=end,source=TAKE,source_receipt=rec['sha256'],build=rec['build'],continuous=True,type='excerpt',unedited_h264=True,packets=hashlib.sha256(str(reference).encode()).hexdigest(),audio='48 kHz stereo AAC excerpt of engine PCM',sections=[dict(frame=t,title=l) for t,l in chapter])
    test(out,d,'excerpt')
    text='\n'.join('%02d:%02d  %s'%(t//1800,(t//30)%60,l) for t,l in chapter)
    (out/'markers.txt').write_text(text+'\n','utf-8')
if __name__=='__main__':run(sys.argv[1])

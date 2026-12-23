"""The short, unedited instrument section from the original Windows capture.
Use two adjacent shot boundaries that start on IDRs, never re-encode the video.
"""
from cut21 import *
def hashes(fn,at=None):
    args=[] if at==None else ['-ss','87']
    pkt=process([*args,'-i',fn,'-map','0:v:0','-c:v','copy','-frames:v',str(4474 if at else 4500),'-f','framehash','-hash','sha256','pipe:1'],True)
    rows=[r.split(',') for r in pkt.decode('ascii').splitlines() if not r.startswith('#') and r.strip()]
    return [(int(r[-2]),r[-1].strip()) for r in rows]
def run(name):
    assert re.fullmatch(r'[a-z0-9_]+',name)
    out=ROOT/'qa'/name
    out.mkdir(exist_ok=True)
    f,meta,data=check(B)
    src=read(f.parent/'receipt.json')
    assert src['build']=='0.21.0' and src['frames']==53275 and src['chapters']==60
    assert src['h264']=='d72a9e08703fc5c39b71edf495fde6dda9ac2aa70c3c24f9b7f533eaca417e27'
    assert hashfile(f.parent/'sound.flac')==meta['sound']
    part=out/'shuttle.mp4';mux=out/'edit.mp4'
    start=2610
    end=7084
    n=end-start
    if not part.exists():
        process(['-ss','87','-i',f,'-an','-map','0:v:0','-c:v','copy','-frames:v',str(n),part])
    assert len(hashes(part))==4474
    md=';FFMETADATA1\ntitle=静默证词　掌中与弧面　首章实机连续节选\n'
    chapter=[(0,'厨房 · 三号接头'),(8,'掌心辨向'),(22,'试簧'),(32,'看三处支承'),(49,'翻到梭腹'),(57,'收针口与弧翼'),(69,'在平校片上调零'),(88,'在同径处找基准'),(96,'借光认旧印'),(101,'误落宽口'),(118,'读出第一道亮纹'),(124,'复测'),(130,'保留读差'),(136,'收尺与纸本')]
    for i,(sec,label) in enumerate(chapter):
        stop=chapter[i+1][0]*30 if i<len(chapter)-1 else n
        md+=f'[CHAPTER]\nTIMEBASE=1/30\nSTART={sec*30}\nEND={stop}\ntitle={label}\n'
    (out/'chapters.ffmeta').write_text(md,'utf-8')
    if not mux.exists():
        process(['-i',part,'-ss','87','-i',f.parent/'sound.flac','-f','ffmetadata','-i',out/'chapters.ffmeta','-map','0:v','-map','1:a','-map_chapters','2','-map_metadata','2','-c:v','copy','-af','atrim=end_sample='+str(n*1600),'-c:a','aac','-ar','48000','-b:a','240k','-movflags','+faststart',mux])
    proof=hashes(mux)
    assert len(proof)==4474 and proof==hashes(f,87)
    print('Verified unchanged payload for',len(proof),'H.264 packets',flush=True)
    d=dict(frames=n,fps=30,source_first=start,exclusive_end=end,source=B,source_receipt=src['sha256'],build=src['build'],continuous=True,type='excerpt',unedited_h264=True,packets=hashlib.sha256(str(proof).encode()).hexdigest(),audio='48 kHz stereo AAC excerpt of engine PCM',sections=[dict(seconds=t,title=l) for t,l in chapter])
    test(out,d,'excerpt')
    text='\n'.join('%02d:%02d  %s'%(t//60,t%60,l) for t,l in chapter)
    (out/'markers.txt').write_text(text+'\n','utf-8')
if __name__=='__main__':run(sys.argv[1])

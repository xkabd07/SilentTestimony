"""Correct the chapter labels on the initial *unpublished* play210 mux.
Refuses any different input and verifies both audio and video packet payloads.
The game, unmodified input log and the capture files remain untouched.
"""
from validate_footage import *
def aac(x):return checksum_cmd(['-i',x,'-map','0:a:0','-c:a','copy','-f','adts'])
def main():
    f=ROOT/'capture/play210/encoded'
    old=read(f/'receipt.json')
    assert old['sha256']=='7e481a676e210e807394c1ddcf0c4f091cb1c2c22df0ad7ba57e70298088e59f'
    out=ROOT/'release/视频/0.21'/old['name']
    assert out.resolve().parent==(ROOT/'release/视频/0.21').resolve() and out.suffix=='.mp4'
    assert digest(out)==old['sha256']
    assert read(out.with_suffix('.json'))==old and out.with_suffix('.txt').read_bytes()==(f/'chapters.txt').read_bytes()
    assert old['source']==digest(f.parent/'origin.json')
    audit=f/'index-correction'
    audit.mkdir(exist_ok=True)
    backup=audit/'original-index'
    backup.mkdir(exist_ok=True)
    for name in ['chapters.txt','chapters.ffmeta','receipt.json','verify.txt']:safe(backup/name,(f/name).read_bytes())
    tmp=audit/'index.mp4'
    d=read(f/'result.json')
    ev=[json.loads(s)for s in (f/'input.jsonl').read_text('utf8').splitlines()]
    assert len([e for e in ev if e['id'].startswith('proof:')])==2
    hooks=check_run('chapter',d,ev)
    chapter=read(ROOT/'source/data/book/001.json')
    # Branch inserts change the runtime beat index (e.g. 22 becomes 28).
    testimony=[a for a in chapter['beats'] if a['type']=='cross']
    signs=[a for a in ev if a['id'].startswith('proof:')]
    for where,a,who,key in zip(testimony,signs,('w','l'),('chair','receipt'),strict=True):
        assert (where['who'],where['proof'])==(who,key)
        assert a['screen'].endswith('_cross') and a['dest']=='statement:'+str(where['index']) and a['kind']=='drag'
        stamp('Testimony',who,key,a['time'],a['screen'])
    stats=dict(frames=old['frames'],fps=30,seconds=old['duration'],resolution=[1920,1080])
    metadata(audit,stats,d,'静默证词　第一章　十三点零七分十二秒',hooks)
    print('Events OK',flush=True)
    if not tmp.exists():
        assert shutil.disk_usage(audit).free>out.stat().st_size+1250000000
        sp.run([str(FF),'-nostdin','-n','-loglevel','error','-i',str(out),'-f','ffmetadata','-i',str(audit/'chapters.ffmeta'),
            '-map','0:v:0','-map','0:a:0','-map_chapters','1','-map_metadata','1','-c','copy','-movflags','+faststart',str(tmp)],check=True,creationflags=sp.CREATE_NO_WINDOW)
    print('Checking compressed tracks',flush=True)
    v=bitstream(tmp)
    au=aac(tmp)
    assert v[0]==old['h264'] and au==aac(out) and au[1]>1e6
    print('H.264 and AAC identical',v,au,flush=True)
    verify(tmp,stats,audit)
    verify_text=(audit/'verify.txt').read_text('utf-8')
    for t in ('读取手动存档','用新焦痕质询馆员','向返航人出示齿科收据'):
        assert t in verify_text
    new=dict(old,sha256=digest(tmp),bytes=tmp.stat().st_size,chapters=len((audit/'chapters.txt').read_text('utf8').splitlines()))
    assert new['chapters']==60 and new['frames']==53275
    safe(audit/'receipt.json',(json.dumps(new,ensure_ascii=False,indent=2)+'\n').encode())
    assert digest(out)==old['sha256']
    tmp.replace(out)
    for src,tgt in [(audit/m,f/m)for m in ['chapters.txt','chapters.ffmeta','verify.txt','receipt.json']]+[(audit/'chapters.txt',out.with_suffix('.txt')),(audit/'receipt.json',out.with_suffix('.json'))]:
        shutil.copyfile(src,tgt)
    assert digest(out)==new['sha256'] and read(f/'receipt.json')==read(out.with_suffix('.json'))==new
    store(audit/'unchanged.json',dict(h264=v,aac=au,old=old['sha256'],new=new['sha256']))
    print("REINDEXED",new,flush=True)
if __name__=='__main__':main()

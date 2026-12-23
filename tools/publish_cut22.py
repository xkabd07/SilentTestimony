"""Copy the approved 0.22.0 trailer or unedited instrument excerpt to D.
Requires verified tool receipts. The route record is beside the movie,
the cut recipe and editorial checks are in the separate Steam/Production set.
"""
import sys,re,json,os,shutil
from cut22 import ROOT,hashfile,read,rushes,dest
from validate_footage import safe
def publish(label):
    assert __debug__ and re.fullmatch('(cut|excerpt)22[a-z]+',label)
    work=rushes(label).parent;original=work/'edit.mp4'
    doc=read(work/'timeline.json')
    assert doc['build']=='0.22.0' and doc['fps']==30 and doc['sha256']==hashfile(original)
    assert doc['bytes']==original.stat().st_size and doc['decoded']['peak']<.992
    assert 'progress=end' in (work/'verify.txt').read_text('utf8')
    if doc['type']=='trailer':
        name='05_静默证词_红菱_首章宣传剪辑_1080p'
        assert not doc['continuous'] and doc['frames']==2400 and doc['edit'][-1]['take']=='press'
        assert doc['cut_recipe']==hashfile(ROOT/'tools/cut22.py')
        comp=read(work/'continuity.json')
        assert sum(k['examine'] for k in comp)==2273 and max(k['max_per_frame'] for k in comp)<2
        assert all(x['minBrightness']>5 and x['motion']>.001 for x in comp)
        assert doc['audio']['mix']==hashfile(work/'mix.flac')
        assert all(hashfile(dest/k['file'])==k['release'] for key,k in doc['rushes'].items() if key!='press')
        side={'srt':'trailer.srt','json':'timeline.json'}
    else:
        name='04_掌中与弧面_量尺连续节选_1080p'
        assert doc['type']=='excerpt' and doc['continuous'] and doc['unedited_h264']
        assert doc['source_receipt']==hashfile(next(dest.glob('01_*.mp4')))
        assert doc['exclusive_end']-doc['source_first']==doc['frames']
        side={'txt':'markers.txt','json':'timeline.json'}
    out=dest/(name+'.mp4')
    if not out.exists():
        assert shutil.disk_usage(dest).free>doc['bytes']+900_000_000
        stage=out.with_suffix('.partial')
        if not stage.exists():
            with stage.open('xb') as target,original.open('rb') as media:shutil.copyfileobj(media,target,4<<20)
        assert hashfile(stage)==doc['sha256']
        stage.rename(out)
    assert hashfile(out)==doc['sha256']
    for ext,key in side.items():
        file=work/key
        safe(out.with_suffix('.'+ext),file.read_bytes())
        assert hashfile(out.with_suffix('.'+ext))==hashfile(file)
    print('READY',out,round(doc['frames']/30,3),doc['sha256'],flush=True)
if __name__=='__main__':
    for arg in sys.argv[1:]:publish(arg)

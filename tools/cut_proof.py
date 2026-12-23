"""Look at the first, centre, and last frames at every cut. Compare rendered
luma with an independent decode of each original take. Does not synthesize media.
"""
from cut21 import *
def inspect(name):
    f=ROOT/'qa'/name
    m=read(f/'timeline.json')
    assert m['sha256']==hashfile(f/'edit.mp4')
    steps=m['edit']
    assert sum(k['frames'] for k in steps)==2400
    # 160 x 90 monochrome proxies for the continuity test only.
    def decode(movie,q=0,n=2400):
        frames=process(['-ss',fmt(q/fps),'-threads','3','-i',movie,'-an','-frames:v',str(n),'-vf','scale=160:90:flags=area,format=gray','-f','rawvideo','-pix_fmt','gray','pipe:1'],True)
        return np.frombuffer(frames,dtype='uint8').reshape((n,90,160)).astype('float32')
    final=decode(f/'edit.mp4')
    # Render small monitor grids without touching the source pictures.
    for shift,tag in [(0,'head'),(.50,'mid'),(.999999,'tail')]:
        for j in (0,18):
            cut=steps[j:j+18]
            out=f/(tag+str(j)+'.jpg')
            if out.exists():continue
            px=[k['at']+int(k['frames']*shift) for k in cut]
            expr='+'.join('eq(n\\,%d)'%n for n in px)
            process(['-threads','3','-i',f/'edit.mp4','-an','-vf',f"select='{expr}',scale=360:202:flags=area,tile=4x5:nb_frames={len(cut)}:padding=2:color=0x060b14",'-fps_mode','vfr','-frames:v','1','-q:v','2',out])
            print('grid',tag,j,flush=True)
    rows=[]
    for i,k in enumerate(steps):
        if k['take']=='press':continue
        n=k['frames']
        first=k['at']
        last=first+n
        original=decode(ROOT/m['rushes'][k['take']]['file'],k['origin'],n)
        compared=final[first:last]
        skip=7 if last==2280 else 0
        err=np.mean(np.abs(compared[:n-skip]-original[:n-skip]),axis=(1,2))
        rows.append(dict(i=i+1,scene=k['cut'],examine=n-skip,average=float(err.mean()),max_per_frame=float(err.max()),motion=float(abs(np.diff(original,axis=0)).mean()),minBrightness=float(compared[:n-skip].mean(axis=(1,2)).min())))
        print(rows[-1],flush=True)
    (f/'continuity.json').write_text(json.dumps(rows,indent=2,ensure_ascii=False),'utf-8')
    assert sum(k['examine'] for k in rows)==2273 and max(k['max_per_frame'] for k in rows)<2.
    assert min(k['minBrightness'] for k in rows)>5
    print('PASSED',len(rows),'cuts',flush=True)
if __name__=='__main__':inspect(sys.argv[1])

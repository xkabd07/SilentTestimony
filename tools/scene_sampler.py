"""Decode specific MovieWriter frames. Review grids are internal only.
Final store frames are untouched 1920x1080 frames decoded from the sealed H.264.
"""
from pathlib import Path
import argparse,subprocess as sp,sys,os,math,json,hashlib,re,struct,shutil
from footage import FF, ROOT
from portable import hashfile
from quality_paths import rushes
TIMES={
'play210':[
  3,13,25,43,49,56,62.5,67,74,79,83.5,86,96,100,102.5,107.5,
  114,121,124.2,129.8,134,136.1,139.2,141.8,146,150,156,159,172,177.55,181.95,187.8,
  192,199,206.2,207.1,211.8,213,221,244,262,279,306.2,320,351,370,387,408,
  426,444,453,465,470,481,488,493.8,497,510,519,532,541,554,581,601,
  620,645,666,680,693,696.9,701,727,765,788,807,825,843,871,890,914,
  943,951.6,980,1000,1033,1055,1078,1094,1111,1130,1149,1157,1181,1198,1214,1254,
  1281,1304,1323,1327,1333.9,1338.8,1342.4,1348,1352,1357.3,1362,1377,1410,1427,1440,1468,
  1487,1502,1513,1548,1572,1601,1624,1643,1657.5,1662.7,1677,1711,1722,1734,1753,1772],
'after210':[3,12,18.2,28,31,36,41.9,45.5,50,54,57,65,69.9,75.4,80,88]}
def check(take):
    path=ROOT/'capture'/take/'encoded'
    info=json.loads((path/'stream.json').read_text('utf-8'))
    assert (info['width'],info['height'],info['fps'])==(1920,1080,30)
    movie=rushes(take)/'picture.mp4'
    run=json.loads((path/'result.json').read_text('utf8'))
    assert run['pass'] and not run['quick'] and run['final_mode']=='finish'
    assert hashfile(movie)==info['picture']
    return movie,info,run
def call(args):
    p=sp.run([str(FF),'-n','-hide_banner','-loglevel','error','-nostdin',*map(str,args)],creationflags=sp.CREATE_NO_WINDOW)
    if p.returncode:raise RuntimeError(p.returncode,args)
def grid(take):
    points=TIMES[take]; assert points==sorted(points)
    movie,info,_=check(take)
    target=ROOT/'qa'/('edl_'+take)
    target.mkdir(parents=True,exist_ok=True)
    frames=[round(i*30)for i in points]
    assert max(frames)<info['frames'] and len(points)%16==0
    table=[' '.join(str(p)for p in points[i:i+4])for i in range(0,len(points),4)]
    (target/'frames.txt').write_text('\n'.join(table)+'\n',encoding='utf8')
    for start in range(0,len(frames),16):
        fname=target/('sheet%02d.jpg'%(start//16+1))
        if fname.exists():continue
        group=frames[start:start+16]
        base=max(0,group[0]//30-1)
        selected='+'.join('eq(n\\,%d)'%(x-base*30) for x in group)
        call(['-ss',str(base),'-threads','5','-i',movie,'-vf',f"select='{selected}',scale=392:220:flags=area,tile=4x4:padding=2:color=0x0b1022",'-an','-fps_mode','vfr','-frames:v','1','-q:v','2',fname])
        assert fname.stat().st_size>1024
        print('REVIEW',take,fname,flush=True)
    found=sorted(target.glob('sheet*.jpg'))
    assert len(found)*16==len(points)
    print('GRIDS',take,len(found),flush=True)
def select(take,mapping,target):
    movie,info,run=check(take)
    frames={round(s*30):key for key,s in mapping.items()}
    assert len(mapping)==len(frames)
    result=[]
    target.mkdir(parents=True,exist_ok=True)
    for n in sorted(frames):
        assert n<info['frames']
        out=target/(frames[n]+'.png')
        assert not out.exists()
        # Seek to an exact earlier whole second, then count complete decoded frames.
        base=max(0,n//30-1)
        call(['-ss',str(base),'-threads','4','-i',movie,'-vf',f'select=eq(n\\,{n-base*30})','-fps_mode','passthrough','-an','-frames:v','1','-compression_level','4',out])
        with out.open('rb') as fp:header=fp.read(24)
        assert header[:8]==b'\x89PNG\r\n\x1a\n' and struct.unpack('>II',header[16:24])==(1920,1080)
        scene=next(r for r in reversed(run['scenes']) if r['f']<=n+1)
        result.append(dict(file=out.name,source=take,build=run['build'],zero_based_frame=n,seconds=n/30,scene=scene['at'],sha256=hashfile(out)))
    (target/('source_'+take+'.json')).write_text(json.dumps(dict(h264Source=info['picture'],screens=result),ensure_ascii=False,indent=2),encoding='utf8')
    print('SCREENS',take,len(result),flush=True)
if __name__=='__main__':
    for v in sys.argv[1:]:grid(v)

"""Review frames from the 0.22 feature captures, never synthetic mock-ups.
Script arguments: grid TAKE, or stills SOURCE. The monitor contact sheets
are for editorial use, never installed in Gameplay/.
"""
import re,json,sys
from pathlib import Path
from scene_sampler import call,check,select
from quality_paths import ROOT,rushes
from portable import hashfile
def workspace():
    return rushes('editor22').parent
def events(take):
    source=ROOT/'capture'/take/'encoded'
    return [json.loads(raw) for raw in (source/'input.jsonl').read_text('utf8').splitlines()]
def pick(take):
    if take=='play220':return [
    3,12,21.75,27.18,31.33,37.5,46.2,52.5,65,71.55,78.2,85.3,94.3,99.67,105.47,122.49,
    138.23,142.7,149.36,157.2,165.33,171.1,176.3,179.55,184.86,186.15,193.52,199.82,202,204.6,209,218.45,
    221,224.35,226.45,228.85,234,244.48,246,247.51,250,252.96,253.71,255.21,257.7,259.04,269,278.4,
    305.7,318.85,333.49,340.4,347.17,349.99,407,409.25,418.3,422.3,428.17,433.85,448.56,470,494.34,507,
    515,519.5,524.16,529.5,533.7,545,555,565.86,586,590.5,592.25,621.85,628.65,645,659,663.55,
    675.55,685.25,713,725,729.65,746.15,772,789.82,822.85,836.5,845,853.1,910.1,915,944.5,962.73,
    992.5,996.63,998.81,1001.6,1002.88,1008.75,1031.3,1078.44,1101,1127.25,1144.39,1158,1164.59,1177.23,1189.39,1203.04,
    1222.3,1230,1253.3,1263.25,1271.19,1275.24,1279.14,1285,1299.55,1313.19,1327.6,1332.68,1338.2,1342.75,1347.55,1375,
    1388.48,1398.74,1402.91,1409.13,1412.05,1413.48,1418.63,1420.44,1422.49,1427.93,1436.43,1441.05,1450.9,1458.08,1464.5,1472.39,
    1488.23,1496.2,1504.47,1511.48,1535,1566.5,1604.38,1614,1623.22,1639.46,1655.04,1672.9,1682.4,1699.92,1706.22,1732.4]
    if take=='after220':return [5,11,18,22.85,27.9,32.03,35.7,41.85,46.3,51.27,53.95,58.39,64,70.51,74.91,80]
    if take=='cargo220':
        e=events(take)
        def t(id,n=0):return round([r['frame'] for r in e if r['id']==id][n]/30,2)
        d=[]
        for key,offsets in [('spot:rkmanifest',[1.,3.]),('spot:rktray',[1.33]),('rail:launch',[-1.3,.1]),('rail:curve',[-1.,.1]),('rail:dock',[-1.2,.1]),('spot:rklocal',[2.]),('box:0',[.05]),('base',[-1.]),('reel',[-1.]),('stampdie:1',[-1.64,-.5,.35])]:
            d.extend([round(t(key)+offset,2) for offset in offsets])
        return sorted(d)
    raise ValueError(take)
def grid(take):
    points=pick(take); assert points==sorted(points) and len(points)%16==0
    movie,info,d=check(take)
    target=workspace()/take
    target.mkdir(parents=True,exist_ok=True)
    source=ROOT/'capture'/take/'encoded'
    receipt=json.loads((source/'receipt.json').read_text('utf8'))
    assert receipt['frames']==info['frames'] and receipt['take']==take and receipt['build']=='0.22.0'
    frames=[round(p*30) for p in points]
    assert max(frames)<info['frames']
    receipt_mini=dict(source=take,sha256=info['picture'],indices=frames,seconds=points)
    info_path=target/'index.json'
    if info_path.is_file():assert json.loads(info_path.read_bytes())==receipt_mini
    else:info_path.write_text(json.dumps(receipt_mini,indent=2),'utf8')
    for start in range(0,len(frames),16):
        out=target/('grid%02d.jpg'%(start//16+1))
        if out.exists():continue
        group=frames[start:start+16]
        base=max(0,group[0]//30-1)
        selected='+'.join('eq(n\\,%d)'%(x-base*30) for x in group)
        call(['-ss',str(base),'-threads','5','-i',movie,'-an','-vf',f"select='{selected}',scale=352:198:flags=area,tile=4x4:padding=2:color=0x0b1022",'-fps_mode','vfr','-frames:v','1','-q:v','2',out])
        assert out.stat().st_size>23000
        print('REVIEW',take,out,flush=True)
if __name__=='__main__':
    assert __debug__
    for key in sys.argv[1:]:grid(key)

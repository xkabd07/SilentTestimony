"""Compile and verify every movable quotation against the shipped witness observations.
No story text is generated here. A change of source wording fails the build.
"""
import json, re, hashlib
from pathlib import Path
from collections import Counter
ROOT=Path(__file__).resolve().parents[1]
OUT=ROOT/'source/data/inspections.json'
RETIRED={'lens','signal','rub'}
OTHER={'006.original','008.cut','012.signed','075.base','075.annual'}
METHODS=set('fold foil stamp shadow polar flip frame record strip split echo'.split())
CUTS={'fieldtokens':(724,1448,2172,724),'paperboat':(721,1459,2164,727),'shipfolio':(696,1431,2172,724),'skyfolio':(658,1474,2172,724),'violetwax':(744,1448,2172,724),
      'civicset':(722,1466,2172,724),'stationkit':(724,1448,2172,724),'windmark':(692,1416,2172,724),'housekit':(724,1417,2172,724),
      'stationpass':(734,1448,2172,724),'seattrace':(677,1448,2172,724),'civicring':(738,1470,2172,724)}
def carriers():
    from struct import unpack
    from catalogue25 import ref as image_cell
    atlas={}
    for line in (ROOT/'writing/inspection-objects.txt').read_text('utf-8-sig').splitlines():
        if not line.strip() or line.startswith('#'):continue
        ref,cell,tip,item=line.split('|')
        src,number=cell.rsplit('.',1)
        n=int(number)
        if src.startswith('exhibits'):
            order=(int(src[-1])-1)*6+n
            src,n=image_cell(order)
        assert tip and item and ref not in atlas,ref
        path=ROOT/'source/art'/(src+'.png')
        with path.open('rb') as sample:
            data=sample.read(24)
            assert data.startswith(b'\x89PNG\r\n\x1a\n'),src
            w,h=unpack('>II',data[16:24])
        if src=='stitchroom20':
            assert w in (1859,1860) and h==846 and n==0
            area=[188,321,294,295]
        elif src=='portinterview25':
            assert w in (1859,1860) and h==846 and n==0
            area=[488,338,390,322]
        elif src=='portinn25':
            assert w in (1859,1860) and h==846 and n==0
            area=[337,198,349,361]
        elif src=='portmail25':
            assert (w,h,n)==(1860,846,0)
            area=[157,343,282,279]
        elif src.startswith('register25'):
            assert 0<=n<6
            area=[(n%3)*w//3+2,(n//3)*h//2+2,w//3-4,h//2-4]
        else:
            left,right,wide,tall=CUTS[src]
            assert (wide,tall)==(w,h) and 0<=n<3,(src,n,w,h)
            cols=(0,left,right,w)
            area=[cols[n]+1,1,cols[n+1]-cols[n]-2,h-2]
        atlas[ref]=[src,area,tip]
    # Use each physical cut again in the inspection viewer and after collection.
    import re
    sprite=(ROOT/'source/world/exhibits.gd').read_text('utf-8-sig').split('const HARBOR25={',1)[1].split('}',1)[0]
    matched=set()
    for item,sheet,rect,label in re.findall(r'"([^"]+)":\["([\w]+)",Rect2\(([0-9, ]+)\),"([^"]+)"\]',sprite):
        if item not in atlas:continue
        assert item not in matched
        matched.add(item)
        atlas[item]=[sheet,list(map(int,rect.split(','))),label]
    expected={k for k in re.findall(r'"([^"]+)":\[',sprite) if k in atlas}
    if matched!=expected or len(expected)<5:raise ValueError(('Missing on-site evidence',matched,expected))
    return atlas

def compile_index(books=None,write=True):
    if books is None:books={p.stem:json.loads(p.read_text('utf-8-sig')) for p in sorted((ROOT/'source/data/book').glob('*.json'))}
    posted={}
    special=set()
    for ch,b in books.items():
        for page in b['beats']:
            for e in page.get('spots',[]):
                if e.get('tool') not in RETIRED:continue
                tag=ch+'.'+e['id']
                if tag in OTHER:special.add(tag);continue
                if tag in posted:raise ValueError(('duplicate',tag))
                posted[tag]=e['note']
    def walk(x,section,ordinary=''):
        if isinstance(x,dict):
            if x.get("tool") in RETIRED:
                tag=section+'.'+x["id"]
                if ordinary and posted.get(ordinary+'.'+x['id'])==x['note']:return
                assert tag not in posted,tag
                posted[tag]=x["note"]
            for item in x.values():walk(item,section,ordinary)
        elif isinstance(x,list):
            for item in x:walk(item,section,ordinary)
    for part in ['routes','threads','rare']:
        for k,tree in json.loads((ROOT/'source/data'/(part+'.json')).read_text('utf-8-sig')).items():
            if part=='routes' and k=='001':continue # hand-built single chapter desks
            walk(tree,part[0].upper()+k,k if part=='rare' else '')
    models=carriers()
    assert set(models)==set(posted),set(models).symmetric_difference(posted)
    index={}
    for line in (ROOT/'writing/inspection-index.txt').read_text('utf-8-sig').splitlines():
        if not line.strip() or line[0]=='#':continue
        tag,way,ask,mask,why=line.split('|')
        assert way in METHODS and tag in posted and tag not in index and ask and why,(tag,way)
        note=posted[tag]
        marks=mask.split()
        words=[x.lstrip('!*') for x in marks]
        assert 3<=len(words)<=5 and len(set(words))==len(words),tag
        assert all(1<len(x)<=19 and note.count(x)==1 for x in words),(tag,words)
        words.sort(key=note.index)
        assert all(note.index(x)+len(x)<note.index(y)+1 for x,y in zip(words,words[1:])),tag
        first=[x[1:] for x in marks if x.startswith('!')]
        second=[x[1:] for x in marks if x.startswith('*')]
        assert len(first)==1 and len(second)<=1,tag
        sol=[words.index(x) for x in first+second]
        index[tag]=dict(model=models[tag],way=way,ask=ask,anchors=words,need=sol,why=why,digest=hashlib.sha256(note.encode()).hexdigest()[:16])
    assert set(index)==set(posted),set(posted).symmetric_difference(index)
    assert set(z['way'] for z in index.values())==METHODS
    if write:OUT.write_text(json.dumps(index,ensure_ascii=False,indent=1)+'\n','utf8')
    else:assert json.loads(OUT.read_text('utf-8-sig'))==index
    print("INSPECTION",len(index),"records",len({key.split('.')[0] for key in index}),"source groups",sum(len(z["anchors"]) for z in index.values()),"unique spans",sum(len(z['need'])==2 for z in index.values()),"pairs",len(special),"bespoke",dict(Counter(z['way'] for z in index.values())))
    return index
if __name__=='__main__':compile_index()

"""Validate the authored branch cross-product. Production notes do not enter the player package."""
import itertools,json,re
from pathlib import Path
from collections import Counter
ROOT=Path(__file__).resolve().parents[1]
SITES='001 015 025 039 056 067 076 096'.split()
def read(f):return json.loads(f.read_text('utf-8-sig'))
def compile_streets(books,rare,strict=True,art=False):
    layout=read(ROOT/'art/street_layouts.json')
    results={}; qa={}; speakers=set()
    for volume,at in enumerate(SITES,start=1):
        key=str(volume)
        doc=ROOT/'writing/streets'/(key+'.json')
        if not doc.exists() and not strict:continue
        a=read(doc);p=a['people'];cs=a['crossings']
        assert a['vol']==volume==books[at]['vol'] and at==a['at']
        if at in rare: assert rare[at]['vol']==volume
        assert len(p)==3 and sorted(cs)==[str(i)+str(j) for i,j in itertools.product(range(3),repeat=2)]
        assert len(set(t['title'] for t in cs.values()))==9
        for field in ['policy','name','landmark','icon','item','extra','wish']:
            assert len(set(b[field] for b in p))==3,(at,field)
        new=set(b['name'] for b in p); assert not new&speakers
        speakers.update(new)
        ok=new|{'b','n'}|({'j'} if volume>1 else set())
        seen=Counter();blocks=set()
        def verify(lines):
            assert lines and isinstance(lines,list)
            for row in lines:
                nm,face,line=row.split('|')
                assert nm in ok and face in ('calm','soft','focus','shock','eyes') and line.strip() and len(line)<=60,(at,row)
                assert not any(x in line for x in ('沈砚','裴寂','沈弥')) and (at!='001' or '纪行舟' not in line)
                seen[nm]+=1
            assert tuple(lines) not in blocks,(at,lines)
            blocks.add(tuple(lines))
        a.pop('scenery')
        for h in ['open','task','exit']:verify(a[h])
        outcomes=set()
        for d in p:
            for h in ['look','view']: assert d.pop(h)
            for h in ['call','talk','observe','aside','echo']:verify(d[h])
            assert d['policy'] in range(4) and len(d['actions'])==2
            assert len(set(act['policy'] for act in d['actions']))==2
            for act in d['actions']:
                assert act['policy'] in range(4)
                verify(act['lines'])
                outcomes.add(act['title'])
        assert len(outcomes)==6
        for c in cs.values():verify(c['lines'])
        assert new<=set(seen)
        if at=='001':
            assert len([b for b in books[at]['beats'] if b.get('id')=='gap' and b['type']=='get'])==1
        if at=='025':
            beats=[b for b in books[at]['beats'] if b.get('loc')=='深井 · 站内宿舍']
            assert len(beats)==1 and '杯' in beats[0]['lines'][0] and '二十二点四十七' in beats[0]['lines'][1]
            beats[0]['walk_after_line']=0
        a['map']=layout.get(key,{})
        if art:assert a['map'],at
        if a['map']:
            z=a['map']
            assert len(z['stations'])==len(z['display'])==len(z['scale'])==3
            for s in z['stations']:
                assert len(s)==6 and .04<=min(s) and max(s)<=.95 and .76<=s[1]<z['floor']<=.93
            for suffix in 'abc':assert (ROOT/f'source/art/arc{volume}{suffix}.png').exists(),(at,suffix)
            assert (ROOT/f'source/art/folk{volume}.png').exists()
        results[at]=a
        qa[at]={'title':a['title'],'vol':volume,'rare':at in rare,'actors':dict(seen),'branches':len(cs),'resolutions':len(outcomes),'echoes':len(p),'combinations':len(cs)*2,'distinct_blocks':len(blocks),'locations':bool(a['map'])}
    if strict:assert len(results)==8 and len(speakers)==24
    return results,qa
if __name__=='__main__':
    books={k:read(ROOT/f'source/data/book/{k}.json') for k in SITES}
    a,log=compile_streets(books,read(ROOT/'source/data/rare.json'))
    print(json.dumps(log,ensure_ascii=False))


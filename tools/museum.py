"""Assemble only the approved archive material, preserving internal research notes outside builds."""
from __future__ import annotations
import json, hashlib, re, pathlib
P=pathlib.Path(__file__).resolve().parents[1]
W=P/'writing/museum'
D=P/'source/data'
ALIASES={'白序':'b','纪行舟':'j','白栩':'x','陆原':'l','谭峻':'t','老廖':'w','智核':'s','许其安':'老许'}
def load(p): return json.loads(p.read_text(encoding="utf-8-sig"))
def dump(p,s):
    data=json.dumps(s,ensure_ascii=False,separators=(',',':')).encode()
    if not p.exists() or p.read_bytes()!=data:p.write_bytes(data)
def walk(data):
    if isinstance(data,dict):
        for x in data.values(): yield from walk(x)
    elif isinstance(data,list):
        for x in data:yield from walk(x)
    elif isinstance(data,str) and data.count('|')==2 and '\n' not in data:
        who,mood,line=data.split('|')
        who=ALIASES.get(who,who)
        if who!='n' and line: yield who,line,data
def restore_index(cast,side):
    # The player stores SHA256(chapter|speaker|mood|line) prefixes, not the
    # manuscript. Restore a person only on a hit with an actual read bit.
    keys={}
    local={}
    def add(ch,obj):
        for actor,_,raw in walk(obj):
            if ch=='073' and actor in ('现场引导','司机'):
                home={'现场引导':'三合口引导员','司机':'三合口送药员'}[actor]
                short=hashlib.sha256((actor+'|'+raw.split('|',2)[2]).encode()).hexdigest()[:18]
                assert home in cast and local.setdefault(short,home)==home,(ch,raw)
                actor=home
            if actor in ('门房','书记员','护士'):
                # Narrative speakers and save signatures remain untouched.
                # A log entry can predate the current chapter by many hours.
                home=({'058':'宁川接诊护士','073':'护士'} if actor=='护士' else
                      {'038':'门房','053':'静水门房','056':'北岸门房','057':'北岸门房'} if actor=='门房' else
                      {'040':'书记员','049':'书记员','054':'宁川书记员','056':'宁川书记员'})[ch]
                short=hashlib.sha256((actor+'|'+raw.split('|',2)[2]).encode()).hexdigest()[:18]
                assert home in cast and local.setdefault(short,home)==home,(ch,raw)
                actor=home
            if actor not in cast:continue
            k=hashlib.sha256((ch+'|'+raw).encode()).hexdigest()[:16]
            assert keys.setdefault(k,actor)==actor
    for f in sorted((D/'book').glob('*.json')):add(f.stem,load(f))
    for name in ('partners','rehearsals','streets','rare'):
        for k,row in load(D/f'{name}.json').items():add(k.removesuffix('post'),row)
    for name in ('ch1','interiors','reference_gauge'):add('001',load(D/f'{name}.json'))
    for part,episode in load(D/'handling.json').items():add('098' if part=='098' else '001',episode)
    add('001',side)
    add('100',load(D/'endings.json'))
    for c,opts in load(D/'routes.json').items():
        for r in opts['options']:
            add(c,r['beats'])
            if r.get('later'):add(f'{int(c)+2:03}',r['later'])
    for row in load(D/'intersections.json').values():
        for obj in row['branches'].values():
            add(row['at'],obj['beats'])
            if obj.get('later') and row.get('after'):add(row['after'],obj['later'])
    for name in ('letters','threads'):
        for row in load(D/f'{name}.json').values():
            for key,obj in row['nodes'].items():add(row['at'][len(key)-1],obj)
            if row.get('endings'):add(row['at'][-1],row['endings'])
    # Preserve a meeting recorded by an earlier read hash. This grants
    # neither a new read bit nor a new chapter or end card to the player.
    from revision25 import changes
    letters=load(D/'letters.json')
    forks=load(D/'intersections.json')
    for rev in changes():
        if rev['old'].count('|')!=2:continue
        parts=rev['file'].split('/')
        path=rev['path']
        if parts[0] in ('book','rare'):at=parts[1].removesuffix('post')
        elif parts[0]=='routes':
            at=f'{int(parts[1])+2:03}' if 'later' in path else parts[1]
        elif parts[0]=='letters':
            at=letters['mail'+parts[1]]['at'][len(path[1])-1 if path[0]=='nodes' else -1]
        elif parts[0]=='intersections':
            fork=forks['i'+parts[1]+str(path[1]+1)]
            at=fork['after'] if 'later' in path else fork['at']
        else:continue
        add(at,rev['old'])
    for k,actor in load(W/'read_019.json').items():
        if keys.get(k) in ('三合口引导员','三合口送药员') and actor in ('现场引导','司机'):continue
        assert actor in cast and len(k)==16 and keys.setdefault(k,actor)==actor
    lookup={who:[] for who in cast}
    for key,who in sorted(keys.items()):lookup[who].append(key)
    assert set(local.values())=={'门房','静水门房','北岸门房','书记员','宁川书记员','宁川接诊护士','护士','三合口引导员','三合口送药员'}
    return {k:v for k,v in lookup.items() if v},local

def build(strict=False):
    cast=load(W/'cast.json')
    notes=load(W/'supplement.json') if (W/'supplement.json').exists() else {}
    assert cast.keys().isdisjoint(notes)
    cast.update(notes)
    districts=load(W/'districts25.json')
    assert cast.keys().isdisjoint(districts)
    cast.update(districts)
    for n in range(1,4):
        source=W/f'edition{n}.json'
        assert source.exists(),source
        reading=load(source)
        assert len(reading) in (34,55,46) and cast.keys().isdisjoint(reading),source
        for code,row in reading.items():assert row.get('ref') and '|' not in code,code
        cast.update(reading)
    required=['name','role','bio','wear','gesture']
    for key,v in cast.items():
        assert all(isinstance(v.get(prop),str) and v[prop] for prop in required),key
    cast={k:{prop:v[prop] for prop in required} for k,v in cast.items()}
    pages=[]
    for n in range(1,9):
        group=load(W/f'life{n}.json')
        assert len(group)==12
        for i,row in enumerate(group):
            assert (D/'book'/(row['chapter']+'.json')).exists(),row
            pages.append(dict(row,vol=n,id=f"L{n}_{i:02d}"))
    photos={v['id']:v for v in pages if v['chapter']!='001'}
    for plate,entries in load(W/'sights25.json').items():
        assert 1<=len(entries)<=4 and (P/'source/art'/(plate+'.png')).is_file(),plate
        for slot,(key,x,y) in enumerate(entries):
            assert .06<=x<=.94 and .06<=y<=.94 and key in photos,(plate,key)
            photos.pop(key)['close25']=[plate,slot,x,y]
    print('Life details',len(pages)-9-len(photos),'of',len(pages)-9)
    nine=[v for v in pages if v['chapter']=='001']
    assert len(nine)==9
    methods=load(W/'methods.json') if (W/'methods.json').exists() else []
    for i,v in enumerate(methods):
        assert v['title']==nine[i]['title'] and len(v['points'])==len(v['options'])==2 and v['good'] in (0,1),v
        nine[i]['test']=v
    # Gameplay annotations are separate from the long-form manuscript.
    jobs=load(D/'neighborhood.json')
    assert [r['id'] for r in jobs]==['J1_09','J1_10','J1_11']
    assert {r['clue'] for r in jobs}=={'rpreceipt','rklocal','rlcab'}
    for r in jobs:
        v=r['test']
        assert v['title']==r['title'] and len(v['points'])==len(v['options'])==2 and v['good'] in (0,1),r
    pages.extend(jobs)
    side=load(W/'watch.json')
    eligible=[load(D/'book/001.json'),load(D/'interiors.json'),load(D/'ch1.json'),load(D/'reference_gauge.json'),side]+[load(D/f'{name}.json')['001'] for name in ('routes','partners','streets')]
    eligible+=[e for e in load(D/'intersections.json').values() if e['at']=='001']
    handles=load(D/'handling.json')
    eligible.extend(handles[part] for part in ('001','pair'))
    seen={}
    first=[]
    for who,quote,raw in walk(eligible):
        if who not in first:first.append(who)
        h=hashlib.sha256((who+'|'+quote).encode()).hexdigest()[:18]
        proof=hashlib.sha256(('001|'+raw).encode()).hexdigest()[:16]
        row=seen.setdefault(h,dict(who=who,text=quote,read=[]))
        assert row['text']==quote
        if proof not in row['read']:row['read'].append(proof)
    for who,quote,raw in walk(handles['098']):
        assert who in cast,who
        key=hashlib.sha256((who+'|'+quote).encode()).hexdigest()[:18]
        proof=hashlib.sha256(('098|'+raw).encode()).hexdigest()[:16]
        row=seen.setdefault(key,dict(who=who,text=quote,read=[],debut='098'))
        if proof not in row['read']:row['read'].append(proof)
    missing=sorted(set(first)-cast.keys())
    if strict: assert not missing and len(methods)==9,(missing,len(methods))
    history,local=restore_index(cast,side)
    dump(D/'museum.json',dict(cast=cast,first=first,life=pages,voices=seen,watch=side,history=history,local25=local))
    print('Read recall:',len(history),'mapped people,',sum(map(len,history.values())),'unique lines')
    print('Museum',len(cast),'cast',len(pages),'life',len(first),'debut',len(methods),'tests',len(seen),'voice keys','pending',missing)
    dump(P/'qa/museum.json',dict(people=len(cast),first=first,missing=missing,pages=len(pages),eligible=len(seen),methods=len(methods)))
if __name__=='__main__':
    import sys
    build('--strict' in sys.argv)

"""Structural checks and text provenance for Sol's 8 local correspondence cases."""
import json, re, collections, itertools
from pathlib import Path
from math import prod
from hashlib import sha256
ROOT=Path(__file__).resolve().parents[1]
STAGES=['a','a0','a1','a00','a01','a10','a11']
ENDS=[''.join(t) for t in itertools.product("01",repeat=3)]
MODES={'strip','tone','veil','press'}
def compile_letters(books,strict=False):
    letters={}
    rows=[]
    used=set()
    locations=set()
    for i in range(1,9):
        path=ROOT/'writing'/'letters'/(str(i)+'.json')
        if not strict and not path.exists(): continue
        data=json.loads(path.read_text('utf-8-sig'))
        uid=data['id']
        assert uid=='mail'+str(i),uid
        assert len(data['at'])==3 and sorted(data['at'])==data['at']
        for ch in data['at']:
            assert int(books[ch]['vol'])==i and ch not in used,(uid,ch)
            used.add(ch)
        assert set(data['nodes'])==set(STAGES) and set(data['endings'])==set(ENDS),uid
        def lines(ls):
            assert ls and all(s.count('|')==2 and s.split('|')[1] in ('focus','soft','calm','eyes','shock') and s.split('|')[2] for s in ls),(uid,ls)
        for key,b in data['nodes'].items():
            assert b['method'] in MODES and len(b['legend'])==3 and len(set(b['legend']))==3,(uid,key)
            assert len(b['answers'])==len(b['why'])==3 and b['correct'] in range(3),(uid,key)
            assert all(b[k] for k in ['bg','loc','heading','object','source','reveal','prompt','ask'])
            locations.add(b['bg'])
            lines(b['lines'])
            lines(b['after'])
            assert len(b['options'])==2 and len(set(o['style'] for o in b['options']))==2
            for o in b['options']:
                assert o['label'] and o['style'] in range(4)
                lines(o['lines'])
        assert len({v['page'] for v in data['endings'].values()})==8
        for z in data['endings'].values():
            assert all(z[k] for k in ['title','keepsake','page','result'])
            lines(z['lines'])
        for bits in ENDS:
            chain=[data['nodes']['a'+bits[:r]] for r in range(3)]
            rows.append(dict(id=uid,title=data['title'],branch=bits,chapters=data['at'],methods=[n['method'] for n in chain],labels=[n['options'][int(d)]['label'] for n,d in zip(chain,bits)],ending=data['endings'][bits]['title'],source=sha256(path.read_bytes()).hexdigest()))
        letters[uid]=data
    return letters,dict(routes=rows,stages=sum(len(e['nodes']) for e in letters.values()),locations=sorted(locations),pages=len(rows),combinations_if_all_completed=prod(len(e['endings']) for e in letters.values()),methods=dict(collections.Counter(n['method'] for e in letters.values() for n in e['nodes'].values())))


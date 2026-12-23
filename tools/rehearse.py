"""Finite-domain model for the four local snapshots. Does not put a solution or the other
witnesses' observations into the current case. The running game independently checks rules.
"""
from pathlib import Path
from itertools import permutations,combinations,product
from functools import lru_cache
import json,re
ROOT=Path(__file__).resolve().parents[1]
ALPHA='ABCD'
def sig(x,y):return ''.join(sorted([x,y]))
def adjacent(x,y,edges):return sig(x,y) in edges
def permitted(a,b,edges):
    if a==b: return False
    if any(u!=v and not adjacent(u,v,edges) for u,v in zip(a,b)):return False
    for i,j in combinations(range(3),2):
        if a[i]==b[j] and a[j]==b[i]:return False
    return True
@lru_cache(maxsize=10)
def paths(edges):
    states=[''.join(s) for s in permutations('ABCD',3)]
    nexts={a:[b for b in states if permitted(a,b,edges)] for a in states}
    return [(a,b,c,d) for a in states for b in nexts[a] for c in nexts[b] for d in nexts[c]]
def make_rule(rule,edges):
    kind,*r=rule
    if kind in ('at','not'):
        t,i,s=r
        assert t in range(4) and i in range(3) and s and set(s)<=set(ALPHA)
        return lambda x:(x[t][i] in s)==(kind=='at')
    if kind=='empty':
        t,k=r
        assert t in range(4) and k in ALPHA and len(k)==1
        return lambda x:k not in x[t]
    if kind in ('same','different'):
        t,i,u,j=r
        assert t in range(4) and i in range(3) and u in range(4) and j in range(3)
        return lambda x:(x[t][i]==x[u][j])==(kind=='same')
    if kind=='count':
        i,c,n=r
        assert i in range(3) and n in range(5) and c in ALPHA
        return lambda x:sum(y[i]==c for y in x)==n
    if kind=='moves':
        i,n=r
        assert i in range(3) and n in range(4)
        return lambda x:sum(x[t][i]!=x[t+1][i] for t in range(3))==n
    if kind=='near':
        t,i,j=r
        assert t in range(4) and i in range(3) and j in range(3) and i!=j
        return lambda x:adjacent(x[t][i],x[t][j],edges)
    raise ValueError(rule)
def filter_paths(initial,facts,edges):
    solutions=initial
    for f in facts:
        assert len(f['source'])<20 and len(f['label'])<=59
        rule=make_rule(f['rule'],edges)
        solutions=list(filter(rule,solutions))
    return solutions
def compile_rehearsals(books,rare,strict=True):
    rows={}; audits={}
    for f in sorted((ROOT/'writing/rehearsals').glob('[1-8].json')):
        a=json.loads(f.read_text('utf-8-sig')); at=a['at'];v=a['vol']
        edge=a['layout']['edges']
        edges=tuple(sorted({sig(*x) for x in edge}))
        assert len(edges)==len(edge) and len(edge) in [4,5] and all(len(set(e))==2 and set(e)<=set(ALPHA) for e in edge)
        assert str(v)==f.stem and at in books and at not in rows
        assert at not in '001 002 019 020 027 044 045 050 054 056 068 071 080 081 091 097 100'.split()
        assert books[at]['vol']==v and not books[at].get('side')
        cause,id=a['cause'].split('.')
        assert cause<=at and books[cause]['vol']==v
        for src in [books[cause]]+([rare[cause]] if cause in rare else []):
            candidates=[node for node in src['beats'] if node['type']=='choice' and node['id']==id]
            assert len(candidates)==1 and len(candidates[0]['options'])==2,(at,cause,id)
        def check(lines):
            assert lines
            for line in lines:
                assert line.count('|')==2 and all(line.split('|')) and len(line.split('|')[2])<=80,(v,line)
        assert len(a['causes'])==2 and a['causes'][0]!=a['causes'][1]
        assert len(a['paths'])==len(a['responses'])==len(set(a['claims']))==3 and a['answer'] in range(3)
        assert len(set(p['policy'] for p in a['paths']))==3
        for x in [a['open'],a['meet'],*a['causes'],*a['responses']]:check(x)
        layout=a['layout']
        for key in ['locations','positions','times','visuals']:assert len(layout[key])==4
        assert len(layout['actors'])==len(layout['figures'])==3
        assert all(0.06<=min(p)<=max(p)<=.935 for p in layout['positions'])
        truth=tuple(layout.pop('truth'))
        group=paths(edges)
        public=filter_paths(group,layout['facts'],edges)
        assert len(public)>1 and truth in public,(v,'common',truth,len(public))
        alts=[]; results=set()
        for route in a['paths']:
            assert route['facts'] and len(route['facts'])+len(layout['facts'])<=10 and len(route['options'])==2
            assert route['policy'] in range(4)
            check(route['lines'])
            for o in route['options']:
                results.add(o['title'])
                assert o['policy'] in range(4) and o['delta'] in [-1,0,1]
                for x in ['lines','later']:check(o[x])
            unique=filter_paths(public,route['facts'],edges)
            assert unique==[truth],(v,route['title'],unique[:10],truth)
            alts.append(len(unique))
        assert len(results)==6
        audits[at]=dict(title=a['title'],physical=len(group),common=len(public),unique=alts,expected=truth,ends=sorted(results))
        rows[at]=a
    if strict: assert len(rows)==8
    return rows,audits
if __name__=='__main__':
    import pack
    a,log=compile_rehearsals({f.stem:pack.read(f) for f in (ROOT/'source/data/book').glob('*.json')},pack.read(ROOT/'source/data/rare.json'),False)
    for at,i in log.items():print(at,i['title'],i['physical'],i['common'],i['unique'])
    pack.put(ROOT/'qa/rehearsals.json',log)
    pack.put(ROOT/'source/data/rehearsals.json',a)


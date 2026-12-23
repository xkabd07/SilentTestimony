"""Validate causation, alternates, and the uniqueness of physical grids before export."""
from itertools import product,combinations
import json
from pathlib import Path

def grids(b):
 R=len(b['rows']); C=len(b['cols']); pat=b['pattern']
 assert R in (3,4) and C in (3,4) and len(pat)==R and all(len(row)==C and set(row)<=set('01') for row in pat)
 assert all(x[0] in '+-' and len(x)==3 and pat[int(x[1])][int(x[2])]==('1' if x[0]=='+' else '0') for x in b['given'])
 mask={(int(p[1]),int(p[2])):p[0]=='+' for p in b['given']}
 columns=[sum(pat[i][j]=='1' for i in range(R)) for j in range(C)]
 opts=[[v for v in combinations(range(C),pat[i].count('1')) if all(mask.get((i,j),j in v)==(j in v) for j in range(C))] for i in range(R)]
 return [a for a in product(*opts) if all(sum(j in row for row in a)==columns[j] for j in range(C))]

def overlays(b):
 F,B=b['front'],b['back']
 assert len(F)==len(B)==5 and all(len(s)==5 and set(s)<=set('01') for s in F+B)
 dots=lambda lines:{(x,y) for y,l in enumerate(lines) for x,v in enumerate(l) if v=='1'}
 front,back=map(dots,[F,B])
 assert 1<=len(front)-len(back)<=4 and back
 assert list(b['shift'])!=[0,0]
 return [[dx,dy] for dx,dy in product(range(-4,5),repeat=2) if {(x+dx,y+dy) for x,y in back}<=front]

def compile_files(directory,books,rare,strict):
 items={}
 results=[]
 for path in sorted(directory.glob('[1-8].json')):
  f=json.loads(path.read_text('utf-8-sig'))
  assert int(path.stem)==f['vol']
  for s in f['events']:
   eid=s['id']
   assert eid not in items and eid[:2]=='i'+path.stem,eid
   assert s['at']<s['after'] and len(set(s['causes']))==2 and sorted(s['branches'])==['00','01','10','11'],eid
   labels=[]
   alternate=[]
   for alt in [False,True]:
    data=books if not alt else {**books,**rare}
    x=data[s['at']]['beats']; y=data[s['after']]['beats']
    before=s.get('before_rare',s['before']) if alt else s['before']
    after=s.get('after_before_rare',s['after_before']) if alt else s['after_before']
    assert 0<=before<=len(x) and 0<=after<=len(y),(eid,before,len(x),after,len(y))
    for flag in s['causes']:
     ch,n=flag.split('.')
     opts=[(i,z) for i,z in enumerate(data[ch]['beats']) if z['type']=='choice' and z['id']==n]
     assert len(opts)==1 and len(opts[0][1]['options'])==2 and (ch<s['at'] or ch==s['at'] and opts[0][0]<before),(eid,flag,alt)
     (alternate if alt else labels).append([opt['label'] for opt in opts[0][1]['options']])
   s['cause_text']=labels
   if labels!=alternate:s['cause_text_rare']=alternate
   for variant,d in s['branches'].items():
    assert d['beats'][0]['type']==d['beats'][-1]['type']=='talk' and d['later'] and d['result'] and d['style'] in range(4),(eid,variant)
    ev=set(); solved=[]
    for b in d['beats']:
     kind=b['type']
     assert kind in ('talk','get','field','grid','overlap','dial','argue','match','sort','order','cross','link'),(eid,variant,kind)
     for z in ([b] if kind=='get' else b.get('spots',[])):
      assert z['id'].startswith(eid) and z['id'] not in ev,(eid,z['id'])
      if not z.get('optional'):ev.add(z['id'])
     if kind=='grid':assert len(grids(b))==1,(eid,variant,b)
     if kind=='overlap':assert overlays(b)==[b['shift']],(eid,variant,b)
     if kind=='cross': assert b['proof'] in ev,(eid,variant)
     if kind=='link':assert all(p['a'] in ev and p['b'] in ev for p in b['pairs']),(eid,variant)
     if kind not in ['get','talk','field']:solved.append(kind)
    assert solved and ev,(eid,variant)
    results.append({'event':eid,'variant':variant,'chapter':s['at'],'mechanisms':solved,'return':s['after'],'evidence':sorted(ev)})
   items[eid]=s
 if strict: assert len(items)==24 and len(results)==96,'incomplete intersection count'
 return items,results

if __name__=='__main__':
 from pack import make,directory,P
 print(len(compile_files(P/'writing/intersections',{'001':make(),**directory('book')},directory('rare'),False)[1]),'branches checked')


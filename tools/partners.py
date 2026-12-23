"""Compile the authored split investigations. Check every legal path from the two prerequisite choices."""
from pathlib import Path
from itertools import combinations,permutations,product
import json, collections
ROOT=Path(__file__).resolve().parents[1]
def read(path):
 return json.loads(path.read_text('utf-8-sig'))
def compile_partners(books,rare,strict=False):
 out={}; log={}; unique=set()
 for path in sorted((ROOT/'writing'/'partners').glob('[1-8].json')):
  a=read(path)
  v=int(a['vol']); ch=a['at']; back=a['after']
  assert str(v)==path.stem and ch not in out and ch not in ('050','100')
  assert ch in books and back in books and int(ch)<=int(back)
  assert int(books[ch]['vol'])==v==int(books[back]['vol'])
  assert not books[ch].get('side') and not books[back].get('side')
  assert a['cause'].startswith(ch+'.') and a['title'] not in unique and 0<a['minutes']<91
  unique.add(a['title'])
  for book in [books[ch]]+([rare[ch]] if ch in rare else []):
   choices=[b for b in book['beats'] if b['type']=='choice' and ch+'.'+b['id']==a['cause']]
   assert len(choices)==1 and len(choices[0]['options'])==2,(ch,a['cause'])
  def block(lines,ban=None):
   assert isinstance(lines,list) and len(lines)>0
   for s in lines:
    assert s.count('|')==2 and all(s.split('|')) and s.split('|')[0]!=ban,(ch,s,ban)
    assert len(s.split('|')[-1])<=86,(ch,s)
  block(a['open'])
  assert len(a['causes'])==2 and a['causes'][0]!=a['causes'][1]
  for x in a['causes']: block(x)
  assert len(a['sites'])==4 and {s['policy'] for s in a['sites']}==set(range(4))
  assert len({s['item'] for s in a['sites']})==4
  for n,s in enumerate(a['sites']):
   assert s['note'] and s['source'] and s['place'] and s['lead']
   assert s['b']['extra']!=s['j']['extra']
   for who in ('b','j'):
    block(s[who]['lines'],'j' if who=='b' else 'b')
  assert set(a['pairs'])=={i+j for i,j in combinations('0123',2)}
  assert collections.Counter(p['answer'] for p in a['pairs'].values())=={0:2,1:2,2:2}
  for key,p in a['pairs'].items():
   block(p['meet'])
   assert len(set(p['claims']))==len(p['responses'])==3 and len(p['options'])==2 and p['ask']
   for ans in p['responses']:block(ans)
   assert len({o['label'] for o in p['options']})==2
   for o in p['options']:
    assert o['delta'] in [-1,0,1] and o['policy'] in range(4) and o['title']
    block(o['lines']);block(o['later'])
  stage='rationbay25' if v==7 else 'duo'+str(v)
  if (ROOT/'source/art'/(stage+'.png')).is_file():
   layouts=read(ROOT/'art'/'partner_layouts.json')
   assert stage in layouts and len(layouts[stage])==4,stage
   a['room']=stage
   for s,pt in zip(a['sites'],layouts[stage]):
    assert all(.035<=k<=.967 for k in pt) and len(pt)==2
    s['at']=pt
  else:
   for n,s in enumerate(a['sites']):s['at']=[.24+.49*(n%2),.57]
  paths=[]
  for first, (b,j), action in product(range(2),permutations(range(4),2),range(2)):
   k=''.join(map(str,sorted([b,j])))
   p=a['pairs'][k]
   paths.append(dict(cause=first,b=b,j=j,pair=k,option=action,close=p['options'][action]['title']))
  out[ch]=a
  log[ch]=dict(vol=v,title=a['title'],cause=a['cause'],after=back,paths=paths,room=a.get('room',''))
 if strict:assert len(out)==8
 return out,log


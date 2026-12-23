"""Only mandatory in-volume decisions may gate a dispatch. No recovery defaults."""
from pathlib import Path
from itertools import product
import json
import re
P=Path(__file__).resolve().parents[1]
def compile_afters(books,rare):
 rows={}
 audit=[]
 ids=set()
 signatures=set()
 for i in range(1,9):
  data=json.loads((P/'writing/afters'/f'{i}.json').read_text('utf-8-sig'))
  assert data['vol']==i and len(data['keys'])==2
  roots=[]
  for key in data['keys']:
   assert key not in ids
   ids.add(key)
   ch,tid=key.split('.')
   for version in [books[ch]]+([rare[ch]] if ch in rare else []):
    assert version['vol']==i
    found=[b for b in version['beats'] if b['type']=='choice' and b['id']==tid]
    assert len(found)==1 and len(found[0]['options'])==2,(i,key)
   src=next(b for b in books[ch]['beats'] if b['type']=='choice' and b['id']==tid)
   roots.append({'ch':ch,'q':src['ask'],'options':[a['label'] for a in src['options']]})
  data['causes']=roots
  assert set(data['variants'])=={'00','01','10','11'}
  for code,val in data['variants'].items():
   assert all(val[x] for x in ['title','date','place','bg','music','lines'])
   assert val['policy'] in range(4)
   assert all(re.fullmatch('[^|]+\\|(calm|soft|eyes|focus|shock)\\|.{1,60}',x) for x in val['lines']),(i,code)
   sig=''.join(val['lines'])
   assert sig not in signatures
   signatures.add(sig)
   audit.append({'vol':i,'index':code,'episode':val['title'],'facts':dict(zip(data['keys'],map(int,code))),'lines':len(val['lines']),'scope':val['place']})
  rows[str(i)]=data
 records=1
 for k in rows: records*=len(rows[k]['variants'])
 assert records==65536 and len(ids)==16
 return rows,{'independent_decisions':len(ids),'local_outcomes':len(signatures),'combination_upper_bound':records,'variants':audit}


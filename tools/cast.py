"""Validate cel sheets and compile normalized motion and character lookups."""
from pathlib import Path
import json
import sys
P=Path(__file__).resolve().parents[1]
def dump(f,j):
 f.write_text(json.dumps(j,ensure_ascii=False,indent=1),'utf8')
def read(f):
 return json.loads(f.read_text('utf-8-sig'))
def main():
 info=read(P/'art/casting.json')
 sheets={}
 for f in [P/'art/borders25.json',*sorted((P/'art').glob('*.alpha.json'))]:
  rows=read(f)
  if isinstance(rows,dict):rows=[rows]
  for r in rows: sheets[r['id']]=r
 cast={}
 roles={}
 looks={}
 for atlas,group in info.items():
  a=sheets.get(atlas)
  if a is None: raise ValueError(('No alpha map for',atlas))
  rows=a.get('rows',1)
  assert rows in (1,2) and not len(group)%rows
  cols=len(group)//rows
  assert len(a['borders'])==cols+1, (atlas,group)
  if rows==2:
   y,step,h=a['crop']
   assert 0<=y and 0<h<=step and y+step+h<=a['height']
   assert (P/'source/art'/(atlas+'speech.png')).is_file()
   assert len(read(P/'source/data/cels.json').get(atlas,[]))==len(group)
  focus=sheets.get(atlas+'a',a)
  for record in [a,focus]:
   assert len(record['borders'])==cols+1 and len(record['alpha'])==cols-1,record['id']
   assert all(x<y for x,y in zip(record['borders'],record['borders'][1:])), record['id']
  for k,(nm,title,description,*tags) in enumerate(group):
   assert nm not in cast,(nm,atlas)
   cast[nm]=[atlas,k,focus['id'],a['borders'],focus['borders'],tags]
   if rows>1: cast[nm].append(a['crop'])
   roles[nm]=title
   looks[nm]=description
 for nm in set(x[0] for x in cast.values())|set(x[2] for x in cast.values()):
  assert (P/'source/art'/(nm+'.png')).is_file()
 dump(P/'source/data/cast.json',cast)
 dump(P/'source/data/cast_titles.json',roles)
 dump(P/'source/data/cast_visual.json',looks)
 print('New portraits',len(cast),'sheets',len(info))
if __name__=='__main__':main()


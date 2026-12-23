"""Compile only runtime assets and the author's small variable set. Never package manuscript or history."""
import json,re,sys,collections,hashlib,os
from pathlib import Path
from chapter import make
from blocking import block
from afters import compile_afters
from partners import compile_partners
from rehearse import compile_rehearsals
from streets import compile_streets
import meters
from letters import compile_letters
from crosscheck import compile_files
P=Path(__file__).resolve().parents[1]
W=P/'writing'
OUT=P/'source/data'
def read(p):
 return json.loads(Path(p).read_text('utf-8-sig'))
def put(path,data):
 raw=(json.dumps(data,ensure_ascii=False,separators=(',',':'))+'\n').encode()
 if not path.exists() or path.read_bytes()!=raw:
  path.parent.mkdir(parents=True,exist_ok=True)
  t=path.with_suffix('.tmp')
  t.write_bytes(raw)
  os.replace(t,path)
def directory(name):
 return {p.stem:read(p) for p in sorted((W/name).glob('*.json')) if re.fullmatch(r'\d{3}(?:a|post)?',p.stem)}
def collect(d,field):
 if type(d)==dict:
  if field in d: yield d[field]
  for v in d.values(): yield from collect(v,field)
 if type(d)==list:
  for x in d: yield from collect(x,field)
def lines(d):
 if isinstance(d,str):
  if d.count('|')==2: yield d
 elif isinstance(d,list):
  for x in d: yield from lines(x)
 elif isinstance(d,dict):
  for x in d.values(): yield from lines(x)
def stats(group):
 raw=list(lines(group))
 return dict(beat_types=dict(collections.Counter(collect(group,'type'))),lines=len(raw),unique_lines=len(set(raw)),spoken_han=sum(len(re.findall(r'[\u3400-\u9fff]',l.split('|')[-1])) for l in raw),notes_han=sum(len(re.findall('[\u3400-\u9fff]',s)) for s in collect(group,'note') if type(s)==str),locations=sorted(set(collect(group,'bg'))))
def main():
 books={'001':make(),**directory('book')}
 rare=directory('rare')
 from prop_direction import apply as apply_mechanics
 put(P/'qa/keepsakes.json',apply_mechanics(books,rare))
 routes=directory('routes')
 threads={p.stem:read(p) for p in sorted((W/'threads').glob('[1-8].json'))}
 ends=read(W/'endings.json')
 partners,pa_check=compile_partners(books,rare,'--release' in sys.argv)
 put(OUT/'partners.json',partners)
 rehearsals,rehearsal_check=compile_rehearsals(books,rare,'--release' in sys.argv)
 put(OUT/'rehearsals.json',rehearsals)
 put(P/'qa/rehearsals.json',rehearsal_check)
 streets,walk_check=compile_streets(books,rare,'--release' in sys.argv,'--require-art' in sys.argv)
 put(OUT/'streets.json',streets)
 put(P/'qa/streets.json',walk_check)
 put(OUT/'meters.json',meters.make())
 put(P/'qa/partners.json',pa_check)
 afters,aftercheck=compile_afters(books,rare)
 put(OUT/'afters.json',afters)
 put(P/'qa/afters.json',aftercheck)
 letters,mail_check=compile_letters(books,'--release' in sys.argv)
 put(P/'qa/letters.json',mail_check)
 # The first visit is a night exterior. The next day is authored separately.
 for node,plate in [('a0','fishglass'),('a1','gazette')]:
  if 'mail1' in letters: letters['mail1']['nodes'][node]['bg']=plate
 events,checks=compile_files(W/'intersections',books,rare,'--release' in sys.argv)
 from field_actions25 import prepare
 put(P/'qa/field_actions25.json',prepare(events,read(W/'review25/field_actions.json')))
 put(P/'qa/intersections.json',checks)
 # Shot metadata is stored outside Sol's lines to keep script and direction separate.
 for spec in (W/'camera.json', P/'art/shots.json'):
  if spec.exists():
   for k,shots in read(spec).items():
    b=(rare if k.startswith('r') else books).get(k.lstrip('r'))
    if b is None: continue
    for e in shots:
     node=b['beats'][e['at']]
     if node['type']!='talk': raise ValueError(('shot',k,e,node.get('type')))
     node.update({x:y for x,y in e.items() if x!='at'})
 from edition25 import channels, tailoring, sickroom, daylight
 tailoring(letters)
 daylight(letters)
 channels(books,rare)
 sickroom(books,threads,routes)
 from mandate25 import commission
 commission(books,rare)
 from shore25 import install as shore
 shore(books,rare,events,routes,threads)
 from orbital25 import install as orbital
 orbital(books,rare,threads,routes)
 from blackout25 import install as blackout
 blackout(books,rare,routes,threads,letters,events)
 from homecoming25 import install as homecoming
 homecoming(books,rare)
 from desk_questions25 import install as install_desk_questions
 put(P/'qa/desk_questions25.json',install_desk_questions(books,rare,routes,threads,events))
 from dispatch25 import compile_dispatch
 put(P/'qa/dispatch25.json',compile_dispatch(threads))
 from timewell25 import compile_orders
 put(P/'qa/timewell25.json',compile_orders(books,rare,routes,threads,events))
 from local_direction import install as direction
 put(P/'qa/local_direction.json',direction(books,rare))
 from probe_direction import install as install_inspections
 install_inspections(books,rare,routes)
 from places import apply_places
 rooms,physical=apply_places(dict(book=books,rare=rare,routes=routes,threads=threads,events=events,letters=letters,afters=afters),'--require-art' in sys.argv)
 put(OUT/'districts.json',rooms)
 put(P/'qa/districts.json',physical)
 if "--require-art" in sys.argv:
  from scene_check import inspect as inspect_scenes
  inspect_scenes(books,rare)
 positions=block(dict(book=books,rare=rare,routes=routes,threads=threads,events=events,letters=letters),lambda audit: put(P/'qa/blocking.json',audit))
 print('Stage layout',dict(positions))
 from catalogue25 import compile_families
 carriers,report=compile_families([books,rare,routes,threads,events,letters])
 put(OUT/'catalogue25.json',carriers)
 put(P/'qa/catalogue25.json',report)
 for fn,obj in [('letters',letters),('threads',threads),('intersections',events)]:
  put(OUT/(fn+'.json'),obj)
 for k,a in books.items():
  if not isinstance(a.get('beats'),list): raise ValueError(k)
  put(OUT/'book'/(k+'.json'),a)
 for name,obj in [('routes',routes),('rare',rare),('endings',ends),('ch1',read(W/'ch1.json')),('reference_gauge',read(W/'reference_gauge.json')),('lessons',read(W/'lessons.json'))]:
  put(OUT/(name+'.json'),obj)
 from inspections import compile_index
 panels=compile_index()
 from environs_pack import compile_annex
 interiors=compile_annex(W/'secrets')
 put(OUT/'interiors.json',interiors)
 if '--require-art' in sys.argv:
  from required_art import require_regions
  require_regions(P/'source')
 handling={}
 for case in ('001','pair','098'):
  model=read(W/'handling'/(case+'.json'))
  groups={'intro','touch','wrong','finish'}|({'b','j'} if case=='pair' else set())
  assert set(model)==groups|{'title'} and 1<=len(model['title'])<=14
  for name in groups:
   assert type(model[name])==list and 1<=len(model[name])<=8
   for row in model[name]:
    speaker,mood,quote=row.split('|')
    assert speaker in ('n','b','j') and mood in ('calm','focus','soft') and quote and '\n' not in quote,row
  handling[case]=model
 put(OUT/'handling.json',handling)
 from revision24 import mapping
 put(OUT/'compat24.json',mapping())
 from revision25 import mapping as corrections
 put(OUT/'compat25.json',corrections())
 import museum
 museum.build('--require-art' in sys.argv)
 full=[books,rare,routes,threads,ends,events,letters,afters,partners,rehearsals,streets,interiors,read(W/'reference_gauge.json'),handling]
 count=collections.Counter(l.split('|')[0] for l in lines(full))
 index={'chapters':len(books),'sides':{b['side']:k for k,b in books.items() if b.get('side')},'variants':len(rare),'route_sets':len(routes),'commissions':sum(len(a['options']) for a in routes.values()),'base':stats(books),'alternates':stats(rare),'commissions_data':stats(routes),'epilogues':stats(ends),'total':stats(full),'voices':dict(count.most_common()),'sounds':sorted(set(collect(full,'cue'))),'music':sorted(set(collect(full,'music')))}
 index['inspections']={'total':len(panels),'methods':dict(collections.Counter(r['way'] for r in panels.values())),'links':sum(len(r['need']) for r in panels.values())}
 index['afters']=stats(afters)
 index['streets_data']=dict(stats(streets),events=len(streets),people=len(streets)*3,crossings=len(streets)*9,actions=len(streets)*6,replies=len(streets)*3)
 index['rehearsals_data']=dict(stats(rehearsals),events=len(rehearsals),channels=len(rehearsals)*3,fates=len(rehearsals)*6)
 index['partners_data']=dict(stats(partners),events=len(partners),assignments=len(partners)*12,proofs=len(partners)*6,outcomes=len(partners)*12)
 index['letters_data']=stats(letters)
 index['letters_data'].update({k:v for k,v in mail_check.items() if k!='routes'})
 index['threads']=list(threads.keys())
 index['threads_data']=stats(threads)
 index['intersections']={'active':len(events),'count':len(checks),'data':stats(events)}
 put(P/'qa/content.json',index)
 print('Books',len(books),'Sides',len(index['sides']),'rare files',len(rare),'routes',len(routes),'epilogues',len(ends))
 print(index['total']['beat_types'],index['total']['spoken_han'],'dialogue CJK incl variants')
 print(index['sounds'],index['music'])
 if '--release' in sys.argv:
  assert len(books)==102 and sorted(index['sides'])==list(range(1,19))
  assert len(routes)==16 and index['commissions']==48
if __name__=='__main__': main()

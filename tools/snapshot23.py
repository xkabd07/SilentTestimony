"""Build migration aliases by exact resource path. Keep the current script in charge of story data."""
from pathlib import Path
from hashlib import sha256
from collections import defaultdict
import json,sys
D=Path(__file__).resolve().parents[1]/'source/data'
def read(p):return json.loads(p.read_text(encoding='utf-8-sig'))
def build(old):
    goals=defaultdict(set)
    grouped=defaultdict(dict)
    ambiguous=set()
    def pair(x,y,chapter):
        if type(x)!=type(y) or x==y:return
        if isinstance(x,dict):
            if x.get('type')==y.get('type') and 'type' in y:
                if any(x.get(k,'')!=y.get(k,'') for k in ['key','id']):return
                before=x.get('goal','');after=y.get('goal','')
                if before!=after:goals[after].add(before)
            for k in x.keys()&y.keys():pair(x[k],y[k],k if chapter=='by_key' else chapter)
        if isinstance(x,list) and x and y:
            if all(isinstance(i,str) and i.count('|')>=2 for i in x+y):
                key=sha256('\n'.join(x).encode()).hexdigest()
                if key in grouped[chapter] and grouped[chapter][key]!=y:ambiguous.add((chapter,key))
                grouped[chapter][key]=y
            elif len(x)==len(y):
                for a,b in zip(x,y):pair(a,b,chapter)
    for p in sorted((D/'book').glob('*.json')):
        pair(read(old/'book'/p.name),read(p),p.stem)
    for k in ('ch1','routes','partners','streets','interiors','rare','rehearsals','afters','endings','letters','intersections','threads'):
        pair(read(old/(k+'.json')),read(D/(k+'.json')),'001' if k=='ch1' else 'by_key' if k in ('routes','partners','streets','rehearsals') else 'common')
    for c,h in ambiguous:grouped[c].pop(h,None)
    oldparts=read(old/'handling.json')
    signatures={c:{name:sha256('\n'.join(v).encode()).hexdigest() for name,v in parts.items() if type(v)==list} for c,parts in oldparts.items()}
    dst=D/'compat23.json'
    data={'lines':grouped,'goals':{k:sorted(v) for k,v in goals.items()},'holding':signatures}
    dst.write_text(json.dumps(data,ensure_ascii=False,separators=(',',':'))+'\n',encoding='utf8')
    print('0.22 -> 0.23',len(goals),'goal changes',sum(map(len,grouped.values())),'dialogue arrays',len(ambiguous),'ambiguous rows omitted')
if __name__=='__main__':build(Path(sys.argv[1]))

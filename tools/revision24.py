"""Apply reviewed writing edits in exact source locations. Preserve layout, IDs and routing."""
from pathlib import Path
from collections import Counter
import json,sys,hashlib
W=Path(__file__).resolve().parents[1]/'writing'
def read(p):return json.loads(p.read_text('utf-8-sig'))
def changes():
    later=read(W/'review23/items_detail.json')
    final={(a['file'],a['old']):a['new'] for a in later}
    for key in ('opening','early','late','secrets','detail'):
        path=W/'review23'/('items_'+key+'.json')
        if not path.exists() and key=='secrets':continue
        for row in read(path):
            # Support a clean 0.23 source tree, an intermediate review and
            # repeated builds. Both old wordings must migrate to the last.
            yield dict(row,new=final.get((row['file'],row['new']),row['new']))
def convert():
    out={};stats=Counter()
    detail={(a['file'],a['old']):a['new'] for a in read(W/'review23/items_detail.json')}
    for a in changes():
        p=(W/a['file']).resolve()
        assert p.is_relative_to(W.resolve()) and p.suffix=='.json'
        old,new=a['old'],a['new']
        if old.count('|')==2:assert old.split('|')[:2]==new.split('|')[:2],old
        else:assert old.count('|')==new.count('|') and len(old)>1
        data=out.get(p,p.read_bytes())
        x,y=[json.dumps(k,ensure_ascii=False).encode() for k in (old,new)]
        if data.count(x)==0 and data.count(y)>0:stats['matched']+=1;continue
        if data.count(x)==0 and any(json.dumps(i,ensure_ascii=False).encode() in data for (f,i),last in detail.items() if f==a['file'] and last==new):
            stats['intermediate']+=1
            continue
        assert data.count(x)==a.get('count',1),(p,old,data.count(x))
        data=data.replace(x,y)
        json.loads(data)
        out[p]=data;stats['revised']+=1
    for p,data in out.items():p.write_bytes(data)
    print(stats,len(out),'files')
def mapping():
    pairs={}
    for a in changes():
        x=a['old']
        if x.count('|')!=2:continue
        assert pairs.get(x,a['new'])==a['new']
        pairs[x]=a['new']
    return {hashlib.sha256(old.encode()).hexdigest():new for old,new in pairs.items()}
if __name__=='__main__':convert()

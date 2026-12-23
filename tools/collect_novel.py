"""Append-only private source snapshot and byte-level comparison for Silent Testimony."""
from pathlib import Path
import hashlib, json, datetime as dt, re, sys
R=Path(__file__).resolve().parents[1]
C=R/'canon'
first=C/'manuscript'
source=Path.home()/'WorkBuddy AI/小说/静默证词'
def number(s):
    if s.isdecimal(): return int(s)
    vals=dict(zip('〇一二三四五六七八九',range(10)))
    if s=='一百':return 100
    if '十'in s:
        t,u=s.split('十')
        return (vals[t] if t else 1)*10+(vals[u] if u else 0)
    return vals[s]
def chapters(paths):
    result={}
    for rel in sorted(paths):
        if not rel.startswith('MANUSCRIPT/'):continue
        m=re.fullmatch(r'MANUSCRIPT/静默证词_第(.+?)卷_第(.+?)章_(.+?)\.md',rel)
        if not m:raise ValueError(rel)
        i=number(m[2])
        if i in result:raise ValueError(('double chapter',i))
        result[i]=(number(m[1]),m[3],rel)
    return result
def audit(folder):
    if not folder.is_dir():raise FileNotFoundError(folder)
    result={}
    for f in sorted(folder.rglob('*')):
        if not f.is_file() or f.is_symlink() or f.is_junction():continue
        rel=f.relative_to(folder).as_posix()
        if f.suffix.lower() not in ('.docx','.md','.py','.txt','.json'):continue
        blob=f.read_bytes()
        result[rel]={'sha256':hashlib.sha256(blob).hexdigest(),'bytes':len(blob)}
    return result
def collect(label):
    if not re.fullmatch(r'[0-9a-z_-]{3,32}',label):raise ValueError(label)
    root=C/('manuscript_'+label)
    meta=C/('versions_'+label+'.json')
    a=audit(first)
    b=audit(source)
    ac,bc=chapters(a),chapters(b)
    assert set(bc)==set(range(1,101)),set(range(1,101))-set(bc)
    assert all(key.startswith('MANUSCRIPT/') or key in a for key in b), 'Unexpected non-chapter material. Review before copying.'
    assert not meta.exists() and not root.exists()
    root.mkdir()
    history=[]
    for rel,e in b.items():
        data=(source/rel).read_bytes()
        assert hashlib.sha256(data).hexdigest()==e['sha256']
        dst=root/rel
        dst.parent.mkdir(parents=True,exist_ok=True)
        with dst.open('xb') as f:f.write(data)
    assert audit(root)==b and b==audit(source)
    for i,(v,title,rel) in sorted(bc.items()):
        old=ac.get(i,(0,'',''))[-1]
        state='new' if not old else 'identical' if a[old]==b[rel] else 'different'
        history.append(dict(ch=i,vol=v,title=title,version=state,early=old,current=rel))
    data={'copied_utc':dt.datetime.now(dt.timezone.utc).isoformat(),'origin':'WorkBuddy AI/小说/静默证词','versions':['manuscript',root.name],'early':a,'local':b,'chapters':history}
    with meta.open('x',encoding='utf8') as f:json.dump(data,f,ensure_ascii=False,indent=1)
    print('SOURCE VERIFIED',len(a),len(b),len(ac),len(bc),sum(e['bytes'] for e in b.values()))
    print('Different',[(x['ch'],x['title'],a[x['early']]['bytes'],b[x['current']]['bytes']) for x in history if x['version']=='different'])
if __name__=='__main__':collect(sys.argv[1])

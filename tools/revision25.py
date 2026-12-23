"""Apply reviewed, literal corrections to the matching source strings.
The before/after ledgers are also used for dialogue compatibility on restore.
A punctuation-only correction must never move a beat, speaker or evidence ID.
"""
import hashlib,json,sys,collections,shutil
from pathlib import Path
W=Path(__file__).resolve().parents[1]/'writing'
R=W/'review25'
def read(p):return json.loads(p.read_text('utf-8-sig'))
def dump(v):return json.dumps(v,ensure_ascii=False,indent=2).encode('utf8')
def digest(x):return hashlib.sha256(x.encode('utf8')).hexdigest()
def route_scope(file):
    group,_,code=file.partition('/')
    if group not in ('book','rare') or code<'028':return ''
    # The appeal scene is attached to ch.50 before the route is known.
    if code=='050post':return '050'
    return ('r' if group=='rare' else '')+code
def changes():
    for file in sorted(R.glob('pass_*.json')):
        yield from read(file)
def lookup(v,k):
    for x in k:v=v[x]
    return v
def patches(path):
    docs={}
    entries=[]
    def visit(v,key=()):
        if type(v)==str:yield key,v
        elif isinstance(v,list):
            for i,x in enumerate(v):yield from visit(x,key+(i,))
        elif isinstance(v,dict):
            for k,x in v.items():yield from visit(x,key+(k,))
    for f,rows in read(path).items():
        p=(W/(f+'.json')).resolve()
        assert p.is_relative_to(W.resolve()) and p.is_file()
        obj=docs.setdefault(p,read(p))
        for marker,new in rows:
            if isinstance(marker,dict):
                # Some alternate scenes share an identical establishing
                # line. Pin both the full path and old string in this case.
                key=tuple(marker["path"])
                assert lookup(obj,key)==marker["text"],(f,key)
                options=[(key,marker["text"])]
            else:options=[(k,x) for k,x in visit(obj) if marker in x]
            assert len(options)==1, (f,marker,len(options))
            keys,old=options[0]
            if old.count('|')==2 and '|' not in new:new=old.rsplit('|',1)[0]+'|'+new
            assert old!=new and old.count('|')==new.count('|') and new.strip() and '\n' not in new
            if '|' in old:assert old.rsplit('|',1)[0]==new.rsplit('|',1)[0]
            assert keys[-1] not in ('goal','type','id','at','key','bg','loc','clock','proof','index','who','tool','answer','cg','cue','music'),(keys,marker)
            entries.append(dict(file=f,path=keys,old=old,new=new))
            lookup(obj,keys[:-1])[keys[-1]]=new
    return entries,docs
def apply(name,path):
    assert name.replace('_','').isalnum() and not any(x.isspace() for x in name)
    ledger=R/('pass_'+name+'.json')
    if ledger.exists():raise FileExistsError(ledger)
    if shutil.disk_usage(W).free<(152 if W.drive.upper()=='C:' else 52)*1024**3:raise IOError('reserve')
    edits,docs=patches(path)
    assert edits
    ledger.write_bytes(dump(edits))
    for p,obj in docs.items():
        data=p.read_bytes()
        for r in edits:
            if p!=W/(r['file']+'.json'):continue
            if data.count(dump(r['old']))==1:data=data.replace(dump(r['old']),dump(r['new']))
            else:
                data=dump(obj);break
        assert json.loads(data.decode('utf-8-sig'))==obj
        p.write_bytes(data)
    print(ledger.name,len(edits),'changes in',len(docs),'files')
def mapping():
    tables={'lines':{},'notes':{},'titles':{},'forks':{}}
    final={}
    fork_source={}
    # A line can be reverted and then revised again. Keep the complete
    # ledger in order, but compile only the last outgoing edit at each
    # exact script position. Two positions mapping one quote differently
    # must still fail, as must a cycle across distinct positions.
    history=list(changes())
    latest={}
    convergent=[]
    final_at={}
    for row in history:
        pos=row['file'],tuple(row['path'])
        latest[pos,row['old']]=row
        final_at[pos]=row['new']
    for e in history:
        k=e['file'],tuple(e['path'])
        if k in final:assert final[k]==e['old'],k
        final[k]=e['new']
        group='lines' if e['old'].count('|')==2 else 'notes' if k[1][-1]=='note' else None
        if e['file'].startswith('threads/') and k[1][0]=='nodes':
            if e['file'] not in fork_source:fork_source[e['file']]=read(W/(e['file']+'.json'))
            origin=fork_source[e['file']]
            code=e['file'].split('/')[1]
            if len(k[1])==3 and k[1][-1]=='result':
                tables.setdefault('outcomes',{}).setdefault(code,{})[e['old']]=lookup(origin,k[1])
            if 'spots' in k[1] and k[1][-1] in ('name','source'):
                ch=origin['at'][len(k[1][1])-1]
                key=ch+'.'+lookup(origin,k[1][:-1])['id']
                aliases=tables['titles'] if k[1][-1]=='name' else tables.setdefault('sources',{})
                aliases.setdefault(key,{})[e['old']]=lookup(origin,k[1])
        if e['file'].startswith('intersections/') and k[1][-1] in ('name','source','result'):
            if e['file'] not in fork_source:fork_source[e['file']]=read(W/(e['file']+'.json'))
            origin=fork_source[e['file']]
            event=origin['events'][k[1][1]]
            if k[1][-1]=='result':
                tables.setdefault('outcomes',{}).setdefault(event['id'],{})[e['old']]=lookup(origin,k[1])
            else:
                label=event['at']+'.'+lookup(origin,k[1][:-1])['id']
                field='titles' if k[1][-1]=='name' else 'sources'
                tables.setdefault(field,{}).setdefault(label,{})[e['old']]=lookup(origin,k[1])
        if group=='lines' and e['file'].startswith('intersections/'):
            if e['file'] not in fork_source:fork_source[e['file']]=read(W/(e['file']+'.json'))
            event=fork_source[e['file']]['events'][k[1][1]]
            assert k[1][2]=='branches' and k[1][3] in event['branches']
            chapter=event['after' if 'later' in k[1] else 'at']
            entry=tables['forks'].setdefault(chapter,{}).setdefault(event['id'],{'causes':event['causes'],'paths':{}})
            dictionary=entry['paths'].setdefault(k[1][3],{})
            assert dictionary.setdefault(digest(e['old']),lookup(fork_source[e['file']],k[1]))==lookup(fork_source[e['file']],k[1])
            continue
        if e['file'].startswith('letters/') and k[1][-1] in ('reveal','result','object','keepsake','source'):
            if k[1][-1] in ('reveal','result'):
                group='notes'
            else:
                book=read(W/(e['file']+'.json'))
                code=k[1][1]
                chapter=book['at'][len(code)-1 if k[1][0]=='nodes' else 2]
                key=chapter+'.'+book['id']+'_'+code
                field='sources' if k[1][-1]=='source' else 'titles'
                tables.setdefault(field,{}).setdefault(key,{})[e['old']]=lookup(book,k[1])
        if k[1][-1] in ('name','source') and 'beats' in k[1] and e['file'].startswith(('book/','rare/')) and 'spots' not in k[1]:
            obj=lookup(read(W/(e['file']+'.json')),e['path'][:-1])
            if obj.get('type')=='get':
                item=e['file'].split('/')[-1]+'.'+obj['id']
                tables.setdefault('titles' if k[1][-1]=='name' else 'sources',{}).setdefault(item,{})[e['old']]=obj[k[1][-1]]
        if k[1][-1] in ('name','source') and 'beats' in k[1] and 'spots' in k[1]:
            spot=lookup(read(W/(e['file']+'.json')),e['path'][:-1])
            key=e['file'].split('/')[-1].removesuffix('post')+'.'+spot['id']
            kind='titles' if k[1][-1]=='name' else 'sources'
            aliases=tables.setdefault(kind,{}).setdefault(key,{})
            assert aliases.setdefault(e['old'],spot[k[1][-1]])==spot[k[1][-1]],k
        if group:
            if latest[k,e['old']] is not e or e['old']==final_at[k]:continue
            scope=route_scope(e['file']) if group=='lines' else ''
            t=tables.setdefault('chapter_rows',{}).setdefault(scope,{}) if scope else tables[group]
            a=digest(e['old'])
            # The two paths may have received a shared note in different
            # editorial passes, e.g. old → v1 → v2 and old → v2.
            # Keep the first chain. Compare after full resolution below.
            if a in t and t[a]!=e['new']:
                convergent.append((t,a,k,e['new']))
            else:
                t[a]=e['new']
    for t in [tables['notes'],tables['lines'],*tables.get('chapter_rows',{}).values()]:
        for k,x in list(t.items()):
            seen=set()
            while digest(x) in t:
                assert x not in seen,x
                seen.add(x)
                x=t[digest(x)]
            t[k]=x
    for t,a,k,other in convergent:
        assert t[a]==t.get(digest(other),other)==final_at[k],k
    files={}
    for (f,keys),o in final.items():
        if f not in files:files[f]=read(W/(f+'.json'))
        assert lookup(files[f],keys)==o,(f,keys)
    tables['clippings']=read(R/'clippings.json')
    panels=read(W.parent/'source/data/inspections.json')
    for k,(before,after) in tables['clippings'].items():
        d=panels[k]
        assert [d['anchors'][i] for i in d['need']]==after and len(before)==len(after)
    return tables
if __name__=='__main__':
    if len(sys.argv)==3:apply(sys.argv[1],Path(sys.argv[2]))
    print({k:len(a) for k,a in mapping().items()})

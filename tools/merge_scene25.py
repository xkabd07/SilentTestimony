"""Integrate an individual Sol chapter with reviewed corrections.
Preserves speaker, anchors and save signatures. Call only on a new pass.
"""
from revision25 import W,R,read,dump,apply,lookup,patches,mapping
import sys

def suggestions(volume,number):
    base=R/f'sol_volume{volume}'
    drafts=[p for p in [base/(number+'.json'),base/'rare'/(number+'.json')] if p.is_file()]
    if not drafts:raise FileNotFoundError(number)
    first=[a for p in drafts for a in read(p)]
    def checked(rows):
        result={}
        for a in rows:
            k=(a['file'],tuple(a['path']))
            assert k not in result and a['old'].split('|')[:2]==a['new'].split('|')[:2], k
            assert a['old'].count('|')==a['new'].count('|')==2 and a['new'].split('|')[-1].strip(), k
            result[k]=a
        return result
    merged=checked(first)
    second=R/('sol'+str(volume)+'second')/(number+'.json')
    if second.is_file():
        for k,a in checked(read(second)).items():
            assert k not in merged or merged[k]['old']==a['old'],k
            merged[k]=a
    return list(merged.values())

def chapter(volume,number,revision,corrections=None):
    inputs={}
    text={}
    for a in suggestions(volume,number):
        f=a['file']
        p=tuple(a['path'])
        assert f in ('book/'+number,'rare/'+number) and p[0]=='beats',(f,number,p)
        if f not in inputs:inputs[f]=read(W/(f+'.json'))
        assert lookup(inputs[f],p)==a['old'] and (f,p) not in text
        assert a['old'].count('|')==a['new'].count('|')==2
        assert a['old'].split('|')[:2]==a['new'].split('|')[:2]
        text[f,p]=a['new']
    for f,obj in (corrections or {}).items():
        if f not in inputs:inputs[f]=read(W/(f+'.json'))
        for k,v in obj.items():
            p=('beats',)+tuple(int(a) if a.isdigit() else a for a in k.split('.'))
            old=lookup(inputs[f],p)
            if v is None:text.pop((f,p),None)
            else:
                if old.count('|')==2 and not '|' in v:v=old.rsplit('|',1)[0]+'|'+v
                text[f,p]=v
    jobs={}
    for (f,p),v in text.items():
        old=lookup(inputs[f],p)
        if v==old:continue
        if v.count('|')==2:assert len(v.split('|')[-1])<=82,(p,v)
        jobs.setdefault(f,[]).append([dict(text=old,path=p),v])
    temp=R/f'scene_{revision}.patch'
    if temp.exists() and read(temp)!=jobs:raise ValueError(str(temp))
    temp.write_bytes(dump(jobs))
    edits,files=patches(temp)
    prior=mapping()
    from revision25 import digest,route_scope
    for r in edits:
        if '|' not in r['old']:continue
        scope=route_scope(r['file'])
        existing=prior.setdefault('chapter_rows',{}).setdefault(scope,{}) if scope else prior['lines']
        assert existing.setdefault(digest(r['old']),r['new'])==r['new'],r
    apply(revision,temp)
    mapping()
    print(number,len(files),'sources,',len(text),'fields checked')
if __name__=='__main__':
    chapter(*sys.argv[1:4],read(R/('edits_'+sys.argv[2]+'.json')) if (R/('edits_'+sys.argv[2]+'.json')).is_file() else {})

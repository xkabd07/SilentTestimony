"""Collect even one-off speaker codes, without treating a generic job title as one individual."""
import collections, json, re
from pathlib import Path
from museum import P,D,load,walk,ALIASES
from canon_index import tagwalk
def scan(include_new=True):
    tags=collections.defaultdict(list)
    def add(ch,k,s):
        for ptr,(who,expression,line) in tagwalk(s):
            who=ALIASES.get(who,who)
            if who=='n':continue
            tags[who].append((str(ch),k+ptr,line))
    for p in sorted((D/'book').glob('*.json')): add(p.stem,'book/'+p.stem,load(p)['beats'])
    for name in ['afters','intersections','letters','partners','rehearsals','streets','threads','routes','rare','interiors']:
        obj=load(D/(name+'.json'))
        for k,m in obj.items():
            at=m.get('at') or (['012','024','038','050','062','074','087','100'][int(k)-1] if name=='afters' else '001' if name=='interiors' else k)
            if isinstance(at,list):at=at[0]
            add(at,name+'/'+k,m)
    add('001','reference_gauge',load(D/'reference_gauge.json'))
    add('001','watch',load(D/'museum.json')['watch'])
    add('100','endings',load(D/'endings.json'))
    booklet=load(D/'museum.json')['cast']
    illustrated=load(D/'cast.json')
    r={};pending=[{}, {}, {}]
    for name,notes in sorted(tags.items(),key=lambda t:min(x[0] for x in t[1])):
        notes.sort(key=lambda v:v[0])
        ch=notes[0][0]
        head={'at':ch,'chapters':sorted(set(k[0] for k in notes)),'lines':len(notes),'booklet':name in booklet,'staff':name in illustrated,'first':[notes[0][1],notes[0][2]],'last':[notes[-1][1],notes[-1][2]]}
        r[name]=head
        if name not in booklet:
            j=0 if ch<'039' else 1 if ch<'075' else 2
            pending[j][name]=head
    return r,pending,sorted(set(booklet)-tags.keys())
def report(where,rows):
    where.write_text(json.dumps(rows,ensure_ascii=False,indent=1)+'\n','utf8')
if __name__=='__main__':
    r,p,unused=scan()
    report(P/'qa/actors19.json',r)
    print('Lines',sum(x['lines'] for x in r.values()),'codes',len(r),'absent',sum(map(len,p)),'undetected',len(unused),unused[:16])
    for i,q in enumerate(p,1):
        report(P/('qa/actors19_'+str(i)+'.json'),q)
        print('group',i,len(q),'、'.join(list(q)[:13]))


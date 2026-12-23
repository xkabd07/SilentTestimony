"""Verify the returned copy against the original shape before applying any text."""
from pathlib import Path
import sys
from revision25 import W,read,dump,patches,apply,mapping

def differences(a,b,path=()):
    assert type(a) is type(b),path
    if isinstance(a,dict):
        assert a.keys()==b.keys(),path
        for k in a:yield from differences(a[k],b[k],path+(k,))
    elif isinstance(a,list):
        assert len(a)==len(b),path
        for k in range(len(a)):yield from differences(a[k],b[k],path+(k,))
    elif a!=b:
        assert path[0]=='events' and path[2]=='branches' and 'later' not in path,path
        if path[4]=='beats':
            assert isinstance(a,str) and a.count('|')==b.count('|')==2 and a.split('|')[:2]==b.split('|')[:2],path
            assert len(b.split('|')[-1])<=75
        else:assert len(path)==5 and len(b)<={'title':12,'lead':66,'result':30}[path[4]]
        yield [{'path':list(path),'text':a},b]

if __name__=='__main__':
    base=Path(sys.argv[1])
    edits={}
    for n in range(1,9):
        key='intersections/'+str(n)
        original=read(W/(key+'.json'))
        proposal=read(base/'Sol交叉'/f'{n}.json')
        rows=list(differences(original,proposal))
        assert rows and len(original['events'])==3 and all(len(e['branches'])==4 for e in original['events'])
        edits[key]=rows
        print(key,len(rows),'fields',sum('|' in r[1] for r in rows),'lines')
    output=base/'审改039.json'
    assert not output.exists()
    output.write_bytes(dump(edits))
    _,docs=patches(output)
    for path,doc in docs.items():assert doc==read(base/'Sol交叉'/path.name)
    apply('039',output)
    print('chapters with fork migrations',len(mapping()['forks']))

"""Compile Sol's three optional traversable interiors without inserting new beat numbers."""
from pathlib import Path
import json, itertools
def compile_annex(path):
    book={}
    for idx in (1,2,3):
        d=json.loads((path/f"{idx}.json").read_text("utf-8-sig"))
        assert d['id']==idx and d['agents']==['b',('s','t','j')[idx-1]]
        def dialog(a):
            assert isinstance(a,list) and a
            for line in a:
                who,mood,quote=line.split('|')
                assert who in ['n']+d['agents'] and mood in ['soft','calm','focus','shock','eyes'] and quote,line
        dialog(d['entry'])
        dialog(d['alternate'])
        assert len(d['rooms'])==3 and set(r['agent'] for r in d['rooms'])=={0,1}
        for r in d['rooms']:
            dialog(r['surface']); dialog(r['lines'])
            assert all(r[k] for k in ('shape','item','view','note','use'))
            del r['view'],r['shape']
        s=d['secret']
        assert s['door'] in range(3)
        for k in ('before','after'):dialog(s[k])
        assert len(s['options'])==2 and s['options'][0]['policy']!=s['options'][1]['policy']
        for op in s['options']:
            assert op['policy'] in range(4)
            dialog(op['lines']); dialog(op['later'])
        assert d['egg']['room'] in range(3)
        dialog(d['egg']['lines'])
        shot=d['still']
        source={'entry':d['entry'],'alternate':d['alternate'],'egg':d['egg']['lines'],'secret':s['after']}[shot['section']]
        assert shot['line']>=0 and 0<shot['count']<=len(source)-shot['line']
        assert sorted(d['links'].keys())==['01','02','12']
        good=[pair for pair in d['links'] if d['links'][pair]['good']]
        assert len(good)==1 and str(s["door"]) in good[0]
        for pair in d['links'].values():dialog(pair['lines'])
        for order in itertools.permutations([0,1,2]):
            keys=[''.join(map(str,sorted(ij))) for ij in itertools.combinations(order,2)]
            assert sum(d['links'][key]['good'] for key in keys)==1
        del d['orientation'],s['view'],s['shape'],shot['frame'],d['egg']['shape']
        book[str(idx)]=d
    return book
if __name__=='__main__':
    print([(k,x['title']) for k,x in compile_annex(Path('writing/secrets')).items()])

"""Direct in-world examinations onto existing field notes without changing a word.
All three route families are traversed separately. Missing or duplicate equipment
is an authoring error. Citations and their digest are verified in inspections.py.
"""
from collections import Counter
RULES={
    '096a.brace':'lens','096a.fold':'lens','090a.school':'signal',
    'R014.rkwheel':'lens','R090.rlslope':'lens',
}
def install(books,rare,routes):
    done=Counter()
    def apply(tag,beats):
        for beat in beats:
            for obj in beat.get('spots',[]):
                k=tag+'.'+obj['id']
                if k not in RULES:continue
                assert obj.get('tool') in (None,''),('tool conflict',k)
                assert obj.get('note') and obj.get('source'),k
                obj['tool']=RULES[k]
                done[k]+=1
    for k,b in books.items():apply(k,b['beats'])
    for k,b in rare.items():apply(k,b['beats'])
    for k,r in routes.items():
        for alt in r['options']:apply('R'+k,alt['beats'])
    assert done==Counter(dict.fromkeys(RULES,1))+Counter({'090a.school':1}),done
    return done


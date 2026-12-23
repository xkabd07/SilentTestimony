"""Register once-measured source rectangles and foot heights. Does not edit art."""
import hashlib,json
from pathlib import Path
R=Path(__file__).resolve().parents[1]
ART=R/'source/art'
# Row order: toward screen right / toward us step right / front / step left /
# toward screen left / rear left / away step left / back / away step right / rear right.
SHEETS={
    'xpivot25':'xpivot25',
    'linenTurn23':'linenTurn23','linenPivot23':'linenPivot23','linenright25':'linenright25',
    'coatfascia':'whiteFrontMarch19','coatwake':'whiteBackClean19',
    'navypivot':'navyPassClean19','homepivot':'homePass19',
    'tancross':'tanTurns19','tanback':'tanBackFix19'
}
def group(key,second):
    return [(key,i) for i in range(5)]+[(second,i) for i in range(5)]
SETS={
    'xrig25':[('xpivot25',i) for i in range(10)],
    'sleeprig':[('linenright25',0),('linenTurn23',1),('linenTurn23',2),('linenTurn23',3),('linenPivot23',0),
        ('linenPivot23',1),('linenPivot23',2),('linenTurn23',7),('linenPivot23',3),('linenright25',1)],
    'articulation':group('coatfascia','coatwake'),
    'trig':group('tancross','tanback'),
    'homerig':[('homepivot',i) for i in range(10)],
    'jrig':[('navypivot',i) for i in range(10)]
}

def compose():
    frames={}
    for asset,measured in SHEETS.items():
        src=R/'art'/f'{measured}.cells.json'
        if not src.is_file():src=R/'qa'/src.name
        info=json.loads(src.read_text('utf-8-sig'))
        with (ART/(asset+'.png')).open('rb') as stream: assert hashlib.file_digest(stream,'sha256').hexdigest()==info['sha256']
        frames[asset]=info['cells']
    out={}
    for name,row in SETS.items():
        out[name]=[]
        assert len(row)==10 and len(set(row))==10
        for k,index in row:
            p=frames[k][index].copy()
            assert p[0]<p[4]<p[0]+p[2] and p[1]<p[5]<p[1]+p[3]
            assert p[3]>.6*p[2] and p[6]>345
            out[name].append([k]+p)
    return out

def pack():
    out=compose()
    (R/'source/data/pivots.json').write_text(json.dumps(out,separators=(',',':'))+'\n',encoding='utf8')
    print('PIVOTS',sorted(out),len(out)*10,'cels')
if __name__=='__main__':pack()

"""Non-destructive scope, coverage and dialogue extracts. A capture is never a review."""
import json, os, sys, re, hashlib, collections, csv
from pathlib import Path
from datetime import datetime
project=Path(__file__).resolve().parents[1]
data=project/'source/data'
w=project/'writing'
def get(p):
    return json.loads(p.read_text('utf-8-sig'))
def rows(obj):
    if isinstance(obj,str):
        if re.fullmatch(r'[^|]+\|[a-z]+\|[^|]+',obj):yield obj
    elif isinstance(obj,dict):
        for a in obj.values():yield from rows(a)
    elif isinstance(obj,list):
        for a in obj:yield from rows(a)
def strings(obj):
    if isinstance(obj,str):yield obj
    elif isinstance(obj,dict):
        for a in obj.values():yield from strings(a)
    elif isinstance(obj,list):
        for a in obj:yield from strings(a)
def register(tag,j,name,v):
    lines=list(rows(j))
    counter=collections.Counter(l.split('|')[0] for l in lines)
    txt='\n'.join(strings(j))
    touched=hashlib.sha256(json.dumps(j,ensure_ascii=False,sort_keys=True).encode()).hexdigest()[:16]
    types=collections.Counter(b.get("type") for b in j.get("beats",[])) if isinstance(j,dict) else {}
    signals=collections.Counter(re.findall('游标卡尺|耳机|铜针|游标|量具|量规|复印|手电筒|插座|电话|抽屉|电灯|台灯|床头柜|病床|打印|纸条|签字笔|圆珠笔|订书|纸箱|车床|收音机|传真|电梯|铁皮|玻璃管|挂钟|闹钟|钥匙|胶带|电视机|窗帘|暖气片|取暖器|病历本|小票|开关|纸笔|手表|电池|手动|黑板|纸带|纸本|钢印|钢笔|锈穿|拨号',txt))
    for k,n in counter.items():
        if k not in ('s','n'):
            people[k].update({tag:n})
    ledger[tag]=[v,tag,name,len(lines),len(re.findall(r'[\u3400-\u9fff]',txt)),len(counter),' '.join(k+'×'+str(n) for k,n in counter.most_common() if k not in visible),' '.join(str(k)+'×'+str(n) for k,n in types.items() if k not in ['talk','if','get','echo','slate']),' '.join(k+'×'+str(n) for k,n in signals.most_common()),touched]
def table(name,cols,items):
    p=dest/(name+'.csv')
    with p.with_suffix('.tmp').open('w',encoding='utf-8-sig',newline='') as out:
        wr=csv.writer(out)
        wr.writerow(cols.split())
        wr.writerows(items)
    p.with_suffix('.tmp').replace(p)
def quote(p):
    d=get(p)
    def dump(a):
        if type(a)==dict:
            for k,t in a.items():
                if k in ('at','carrier','placement','block','origin','study','visual'):continue
                if isinstance(t,(str,int,float)):
                    if k in ('cue','music','key','type','id','bg','cg'):continue
                    print(k,str(t))
                else:dump(t)
        elif type(a)==list:
            for r in a:dump(r)
        elif type(a)==str:
            print(a)
    if type(d)==dict and 'beats' in d:
        print(p.name,d.get('title'),d.get('date'),d.get('loc',''))
        for i,b in enumerate(d['beats']):
            print('【',i,b.get('type'),b.get('id',''),b.get('bg',''),b.get('cg',''),'】')
            dump(b)
    else:dump(d)
if __name__=='__main__':
    if sys.argv[1]=='read':
        for part in sys.argv[2:]:
            quote(data/'book'/(part+'.json') if '/' not in part else w/(part+'.json'))
        sys.exit()
    dest=Path(sys.argv[1]).resolve()
    assert dest.is_dir()
    books={p.stem:get(p) for p in sorted((data/'book').glob('*.json'))}
    cast=get(data/'museum.json')['cast']
    visible=set(get(data/'cast.json'))|set('bjxltwsn')|{'白栩','白序','陆原','纪行舟','老廖','谭峻','许其安'}
    people=collections.defaultdict(collections.Counter)
    ledger={}
    for num,j in books.items():
        register('book/'+num,j,('支'+str(j['side'])+' · ' if j['side'] else '')+j['title'],j['vol'])
    for f in ['rare','routes','threads','intersections','partners','streets','letters','afters','rehearsals','secrets','handling','museum']:
        for p in sorted((w/f).glob('*.json')):
            k=p.stem
            v=books.get(k[:3],{}).get('vol',0) if f in ('rare','routes','handling') else (int(k[-1]) if k[-1].isdigit() else 0)
            if f=='handling' and k=='pair' or f=='secrets':v=1
            if f=='museum':v=int(k[-1]) if k.startswith('life') else 0
            register(f+'/'+k,get(p),f,v)
    for f in ['endings','reference_gauge','lessons','ch1']:
        register(f,get(w/(f+'.json')),f,1 if f in ['ch1','reference_gauge'] else 0)
    table('清单','卷 单元 章节 对白条目 汉字含注释 发言者数 待核立绘含场外声音 玩法 日用品待辨识 数据摘要',ledger.values())
    table('人物','发言标记 身份 独立立绘 来源总频次 出现场合',([k,cast.get(k,{}).get('role',''),'有' if k in visible else '待核',sum(seq.values()),' '.join(a+'×'+str(b) for a,b in seq.most_common())] for k,seq in sorted(people.items(),key=lambda pair:-sum(pair[1].values()))))
    print('units',len(ledger),'chapters',len(books),'volumes',collections.Counter(b['vol'] for b in books.values()),'sides',len([1 for b in books.values() if b['side']]),'speaking tags',len(people))
    snaps=collections.defaultdict(list)
    fr=Path(os.environ['ST_REPLAY_ROOT'])
    for f in sorted(fr.glob('*/frames.jsonl')):
        for l in f.read_text('utf8').splitlines():
            try:d=json.loads(l)
            except ValueError:continue
            snaps[d['chapter']].append((f.parent.name,d))
    table('取景索引','章号 采集批次 帧数 独立场景数 含配角 互动模式',([k,' '.join(sorted({a for a,b in series})),len(series),len({(b['loc'],b['bg']) for a,b in series}),' '.join(sorted({b['speaker'] for a,b in series if b['mode']=='talk' and b['speaker'] not in 'nsbjx'})),' '.join(sorted({b['mode'] for a,b in series if b['mode']!='talk'}))] for k,series in sorted(snaps.items())))
    print('captured chapters',len(snaps),'frames',sum(map(len,snaps.values())))

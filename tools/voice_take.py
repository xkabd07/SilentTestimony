"""Generate local, auditable in-game voice takes from released Sol lines only.
Outputs are *candidates*. Only an accepted and graded selection is packed later.
"""
from tts_ov import getengine,generate,root
from listen_check import decoder,transcribe,grade,norm
import json,os,sys,time,hashlib,re,traceback
from pathlib import Path
import numpy as np,soundfile as sf
def key(text):return hashlib.sha256(text.encode("utf8")).hexdigest()[:18]
def jfile(p):return json.loads(Path(p).read_text(encoding="utf-8-sig"))
def spoken(text):
    for a,b in [('B-114','B，一一四'),('T-3-8827','T，三，八八二七'),('P-7','P七'),(' .000','小数点零零零'),('校零','较零'),('校准','较准'),('纪行舟','纪行舟'),('陆衡','陆衡'),('B114','B一一四')]:
        text=text.replace(a,b)
    text=text.replace('10:26:18','十点二十六分十八秒').replace('10:26:22','十点二十六分二十二秒')
    return text.replace('「','').replace('」','').translate(str.maketrans('0123456789','零一二三四五六七八九'))
def inventory():
    rows={}
    def walk(group,item):
        if isinstance(item,dict):
            for value in item.values():walk(group,value)
        elif isinstance(item,list):
            for value in item:walk(group,value)
        elif isinstance(item,str) and item.count('|')==2:
            who,mood,quote=item.split('|')
            if who=="n" or not quote:return
            if who=='许其安':who='老许'
            if who not in cast:return
            token=key(who+'|'+quote)
            if token not in rows:rows[token]=dict(group=group,who=who,mood=mood,text=quote,audible=spoken(quote))
    main=jfile('writing/ch1.json')
    for part in ('wake','morning','knock','soup','salt','promise','valve','desk','paper','visitor','keeper','closing','permit','limit','dental_ok','protect','allow','after_lu','keeper_hit','fault','receipt','registry'):
        walk(part,main[part])
    walk("gauge",jfile('writing/reference_gauge.json'))
    for p,v in main.items():walk(p,v)
    for i in (3,1,2):walk("hidden"+str(i),jfile("writing/secrets/%d.json"%i))
    for file in ('source/data/book/001.json','source/data/routes.json','source/data/partners.json','source/data/streets.json'):
        data=jfile(file)
        walk(file.split('/')[-1].split('.')[0],data.get('001',data))
    if Path('writing/museum/watch.json').exists():walk('watch',jfile('writing/museum/watch.json'))
    for k,v in jfile('source/data/intersections.json').items():
        if v.get('at')=='001':walk('lobby',v['branches'])
    # Exact Sol lines only. The optional watch episode is filtered out of the first edition.
    for episode,items in jfile('source/data/handling.json').items():walk('hands'+episode,items)
    entitled=jfile('source/data/museum.json')['voices']
    if set(rows)!=set(entitled): raise ValueError(('check ch1 speech inventory',len(rows),len(entitled),sorted(set(rows)^set(entitled))))
    for token,row in rows.items():
        if any(entitled[token][k]!=row[k] for k in ('who','text')):raise ValueError(token)
    return rows
cast={
 '邢毓':('vivian','年轻成年女声，温柔但思路清楚，主动为人分忧，讲话节奏舒缓，普通话。',382),
 'b':('ryan','清冷的青年男声，思路很快，音色干净有一点气声，口语简洁，声音稍低。',239),
 'j':('aiden','沉稳冷静的成年男声，音域中低，字音干净，克制，语调自然，不要拖长。',439),
 'x':('dylan','开朗明快的青年男声，有笑意，语气亲切俏皮。',107),
 't':('uncle_fu','中年男子，嗓音沉实，直截了当，平实、关怀，语速稍快。',743),
 'l':('dylan','普通话，四十多岁的男人，音色厚，语调疲惫，慢一点，沉下声音说，克制。',817),
 'w':('uncle_fu','带些气声的老人，说话犹豫，小心翼翼，有点勉强，略慢。',107),
 's':('serena','清澈、平淡的女性智能助手，发音标准，清晰播读，均匀语速，字音分明。',121),
 '老许':('dylan','干练的成年男声，字正腔圆，语调自然，语速稍快。',56),
 '程晓弦':('vivian','明朗轻快的青年女性，语调柔和，口语自然。',671),
 '陶晚芹':('serena','开朗的中年女性，底气很足。',632),
 '姜大娘':('serena','老年女声，声音不高，慢慢地说，坚定而有耐心。',551),
 '何盛然':('vivian','干练利落的成年女声，音色偏低，清晰地解释，不激动。',317),
 '项信生':('uncle_fu','青年搬运员，声音朴实明快，字句有力。',355),
 '龚绮':('vivian','普通话，成年女子，声音恬静柔和，有些不好意思。',946),
 '尹七':('dylan','年轻男子，语气明朗，有些着急，解释误会。',512),
 '蒲岸生':('ryan','港口青年男声，发音干脆明亮，语速略快。',155)
}
def performance(row,idx):
    who=row['who']
    speaker,style,seed=cast[who]
    if who=='b' and row['group']=='wake':style='青年男子。清晨刚醒，嗓音微哑，语气放松，压低声音自言自语。'
    elif who in ['b','j'] and row['mood']=='soft':style+='带着一点笑意，语气放松。'
    elif who in ['b','t','j'] and row['mood']=='focus':style+='认真复核事实，语气自然清晰。'
    elif who=='x' and row['group']=='salt':style+='隔着门喊一声。'
    if row['group']=='handspair':style+='两个人并肩坐着，一边动手一边说，收住尾音，不要播报。'
    if row['group']=='hands098':style+='晚饭前两个人在家里压低嗓音说话，温和自然。'
    if row['group'] in ['handspair','hands098'] and idx>0:
        # Explicitly direct the retake instead of a general whisper or time stretch.
        style=('清秀的青年男声，干净清晰，带一点轻松的笑，' if who=='b' else '沉静的成年男声，温厚偏低，音量自然，')+'面对很熟悉的人说一句家常话，自然连贯，正常说话速度，语气克制。'
        if row['mood']=='focus':style+='平和地提醒对方。'
        if idx==2:style=cast[who][1]+'靠近同伴交谈，气息稳定，轻松利落，自然停顿。'
        return speaker,'用自然的标准普通话说。'+style,seed+idx*115
    if idx==1:style+=' 吐字清楚，不加任何字。'
    if idx==2:style+=' 稍慢，讲话自然平稳，普通话，逐字读准。'
    if idx==3:style+=' 平静，口语，念清每个字。'
    if idx>=4:style+=' 用标准普通话，吐字清楚，语速略缓，平实交谈，不添字。'
    return speaker,'用自然的标准普通话说话。'+style,seed+idx*77
def process_one(token,row,engine,asr,home,take,imported=None):
    speaker,style,seed=performance(row,take)
    if imported:
        audio,rate=sf.read('qa/audition/'+imported+'.wav',dtype='float32')
        issuer=imported
    else:
        audio,rate=generate(engine,row['audible'],speaker,style,seed)
        issuer='ov'
    candidate=home/(token+'-'+str(take))
    recognized=transcribe(asr,audio,rate)
    target=row["audible"]
    core=grade(recognized,target)
    voiced=np.flatnonzero(abs(audio)>.007)
    duration=len(audio)/rate
    group=row['group']
    digits=all(d in norm(recognized) for d in norm(target) if d in ['ling','yi','er','san','si','wu','liu','qi','ba','jiu','shi'])
    last=norm(recognized)[-1:]==norm(target)[-1:]
    metadata={**row,'take':take,'voice':speaker,'score':core,'digits':digits,'end':last,'length':round(duration,4),'recognized':recognized,'seed':seed,'instruct':style,'generation':issuer}
    print('TAKE',token,row['who'],group,take,core,'digits',digits,last,recognized,flush=True)
    if not voiced.size:return
    sf.write(candidate.with_suffix('.wav'),audio,rate,subtype='PCM_16')
    candidate.with_suffix('.json').write_text(json.dumps(metadata,ensure_ascii=False,indent=2),encoding='utf8')
    return metadata
if __name__=='__main__':
    data=inventory()
    home=Path('audio/candidates')
    home.mkdir(parents=True,exist_ok=True)
    (home/'index.json').write_text(json.dumps(data,ensure_ascii=False,indent=2),encoding='utf8')
    print("lines",len(data),flush=True)
    if '--inventory' in sys.argv:sys.exit(0)
    review=jfile('audio/director.json') if Path('audio/director.json').exists() else {}
    pending=set(jfile('qa/voice_missing.json')) if Path('qa/voice_missing.json').exists() else set()
    corrections=jfile('audio/readings.json') if Path('audio/readings.json').exists() else {}
    asr=decoder()
    reuse={('b','两点停暖'):'ov_ryan',('j','白序先生'):'test_GPU_j',('x','小太阳怎'):'test_GPU_x',('t','豆浆给你'):'ov_uncle_fu',('w','上一回用'):'test_GPU_w'}
    for token,r in data.items():
        result=reuse.get((r["who"],r["text"][:4]))
        if result and not (home/(token+'-0.json')).exists():process_one(token,r,None,asr,home,0,result)
    device='GPU' if '--gpu' in sys.argv else 'CPU'
    m=getengine(device)
    start=time.time()
    errors=[]
    for n,row in enumerate(data.items()):
        token,r=row
        if '--limit' in sys.argv and n>=int(sys.argv[sys.argv.index('--limit')+1]):break
        if '--group' in sys.argv and r['group'] not in sys.argv[sys.argv.index('--group')+1].split(','):continue
        if '--part' in sys.argv and r['who'] not in sys.argv[sys.argv.index('--part')+1].split(','):continue
        if (home/"pause").exists():break
        if '--only' in sys.argv and token not in sys.argv[sys.argv.index('--only')+1].split(','):continue
        if '--fix' in sys.argv and token not in pending:continue
        try:
            maximum=int(sys.argv[sys.argv.index('--takes')+1]) if '--takes' in sys.argv else 2 if '--retry' in sys.argv else 1
            for j in range(maximum):
                old=home/(token+'-%d.json'%j)
                decision=review.get(old.stem,'')
                if decision=='omit':continue
                if old.exists():
                    take=jfile(old)
                    if decision=='accept':break
                    if token in pending:continue
                else:
                    phrase={**r,'audible':corrections.get(old.stem,r['audible'])}
                    take=process_one(token,phrase,m,asr,home,j)
                if '--audition' in sys.argv and r['group'].startswith('hands'):continue
                if take and take['audible']==r['audible'] and take['score']>=.999 and take['digits'] and take['end']:break
        except Exception:
            errors.append(token);traceback.print_exc()
            if len(errors)>5:raise
        if n%20==0:print('progress',n,len(data),round(time.time()-start),'s')
    print('done',errors)

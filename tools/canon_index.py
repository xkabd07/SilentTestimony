"""Build the local, private, spoiler-bearing Silent Testimony source concordance.
Run from the author workspace. Never copy the resulting database to game or depot folders.
"""
from pathlib import Path
from collections import Counter, defaultdict
import hashlib, json, re, sqlite3, sys, datetime, os, csv
from collect_novel import R, C
from portable import version
D=R/'source/data'
W=R/'writing'
LABEL='20261215a'
INDEX=C/f'versions_{LABEL}.json'
def read(f):return f.read_text('utf-8-sig')
def data(f):return json.loads(read(f))
def game(name):return data(D/(name+'.json'))
def dump(obj):return json.dumps(obj,ensure_ascii=False,separators=(',',':'))
def path(f):return f.relative_to(R).as_posix()
def table_lines(f):
    for num,l in enumerate(read(f).splitlines(),1):
        if not l.startswith('|') or not l.endswith('|'):continue
        cells=[t.strip() for t in l[1:-1].split('|')]
        if not all(re.fullmatch('[-: ]*',t) for t in cells):yield num,cells
def blocks(f):
    l=read(f).splitlines()
    heads=[i for i,v in enumerate(l) if v.startswith('## ')]
    for i,j in zip(heads,heads[1:]+[len(l)]):
        yield i+1,l[i][3:],'\n'.join(l[i+1:j]).strip()
def tagwalk(obj,pointer=''):
    if isinstance(obj,str):
        if obj.count('|')>=2 and obj.split('|',2)[1] in ('eyes','calm','soft','focus','shock'):yield pointer,obj.split('|',2)
    elif isinstance(obj,list):
        for n,v in enumerate(obj):yield from tagwalk(v,pointer+'/'+str(n))
    elif isinstance(obj,dict):
        for k,v in obj.items():yield from tagwalk(v,pointer+'/'+str(k))
def ordinary(ch):return int(ch[:3])
def full(ch,key):return key if '.' in key else ch+'.'+key
def strnum(n):return f'{n:03d}'
def dbinit(cx):
    cx.executescript("""
    PRAGMA foreign_keys=ON;
    CREATE TABLE info (key text PRIMARY KEY,value text);
    CREATE TABLE source (path text PRIMARY KEY, provenance text, size integer, sha256 text NOT NULL);
    CREATE TABLE history_record (path text REFERENCES source, title text, turns integer);
    CREATE TABLE reference (path text REFERENCES source, section text, line integer, body text, PRIMARY KEY(path,line));
    CREATE TABLE rule (id text PRIMARY KEY, label text, scope text, origin text, boundary text);
    CREATE TABLE volume (id integer PRIMARY KEY, title text, first_no int, last_no int, core text, reference text);
    CREATE TABLE novel (no integer PRIMARY KEY, vol integer REFERENCES volume, title text, version text, early text, current text REFERENCES source, nospace int, first_line text);
    CREATE TABLE chapter (id text PRIMARY KEY, vol integer REFERENCES volume, novel_no integer REFERENCES novel, title text, loc text, date text, side integer, path text REFERENCES source, beats integer, status text);
    CREATE TABLE case_index (id text PRIMARY KEY, vol integer REFERENCES volume, title text, chapter text REFERENCES chapter, premise text, level text);
    CREATE TABLE alias (id integer PRIMARY KEY, vol integer, origin text, game text, explanation text, path text REFERENCES source, line int);
    CREATE TABLE speaker (id text PRIMARY KEY, name text, role text, bio text, wear text, gesture text);
    CREATE TABLE person_edge (who text NOT NULL, other text NOT NULL, relation text NOT NULL, stage text, knowledge text, authority text NOT NULL);
    CREATE TABLE glossary (key text, category text, meaning text, example text, aliases text);
    CREATE TABLE daily_life (ch text, title text, topic text, brief text, body text);
    CREATE TABLE beat (route text, ch text, pos integer, kind text, hint text, raw text, PRIMARY KEY(route,ch,pos));
    CREATE TABLE speech (route text, ch text, pos integer, place text, speaker text, expression text, line text, FOREIGN KEY(route,ch,pos) REFERENCES beat);
    CREATE TABLE finding (route text, ch text, key text, pos integer, name text, via text, note text, kind text, optional integer, condition text, origin text, PRIMARY KEY(route,ch,key));
    CREATE TABLE inference (route text, ch text, pos integer, kind text, a text, b text, question text, bounded_result text);
    CREATE TABLE testimony (route text,ch text,pos integer, who text, topic text, line_no integer, claim text, proof text, response text);
    CREATE TABLE decision (route text, ch text, pos int, key text, ask text, branch integer, caption text, delta integer, PRIMARY KEY(route,key,branch));
    CREATE TABLE consequence (route text, ch text, key text, use_kind text, context text);
    CREATE TABLE extra (kind text,id text,title text,at_ch text,other_ch text,paths int,units text,origin text,PRIMARY KEY(kind,id));
    CREATE TABLE ending (id text PRIMARY KEY,title text,gate text,final_text text);
    CREATE TABLE omen (id text PRIMARY KEY, object text, setup text, setup_ch text, apparent text, hidden text, payoff text, payoff_ch text, issue text);
    CREATE TABLE old_evidence (id text PRIMARY KEY, object text, chapter_hint text, assertion text, source_class text, status text, caution text);
    CREATE TABLE gap (key text PRIMARY KEY, what text, earlier text, current text, game text, treatment text);
    CREATE INDEX speechwho ON speech(speaker,route,ch);
    CREATE INDEX speechch ON speech(ch,route,pos);
    CREATE INDEX findings ON finding(ch,key);
    CREATE INDEX consequences ON consequence(key,route);
    CREATE INDEX choices ON decision(key,route);
    CREATE VIEW chapter_comparison AS SELECT c.id,c.vol,c.date,c.loc,n.title novel_title,c.title game_title,n.version,c.status,n.current,c.path FROM chapter c LEFT JOIN novel n ON n.no=c.novel_no;
    CREATE VIEW links AS SELECT i.route,i.ch,i.kind,i.question,i.a,f.name a_name,i.b,h.name b_name,i.bounded_result FROM inference i LEFT JOIN finding f ON (i.route,i.ch,i.a)=(f.route,f.ch,f.key) LEFT JOIN finding h ON (i.route,i.ch,i.b)=(h.route,h.ch,h.key);
    CREATE VIEW choices_and_echoes AS SELECT d.route,d.ch,d.key,d.ask,d.branch,d.caption,d.delta,c.ch echo_ch,c.use_kind,c.context FROM decision d LEFT JOIN consequence c ON d.key=c.key AND d.route=c.route;
    """)
def populate(cx):
    one=cx.execute
    def put(table,*args):
        one(f'INSERT INTO {table} VALUES ('+','.join('?' for x in args)+')',args)
    for k,v in [('schema','1.0'),('game',version()),('snapshot',LABEL),('scope','私有，含全部剧透。不得放进发行包。'),('policy','用户现行锁定 > 可查小说逐章稿 > 重建工作表。游戏改编单独标记，书稿自身声明不是十月最初原文。')]:put('info',k,v)
    versions=data(INDEX)
    early,late=[C/k for k in versions['versions']]
    known={}
    def record(f,what):
        key=path(f)
        if key not in known:
            raw=f.read_bytes()
            known[key]=hashlib.sha256(raw).hexdigest()
            put('source',key,what,len(raw),known[key])
        return key
    record(INDEX,'两次书稿逐文件历史')
    for folder,manifest in [(early,'early'),(late,'local')]:
        for name,e in versions[manifest].items():
            key=record(folder/name,('早批重建稿' if folder==early else '12 月 15 日补取重建稿'))
            assert known[key]==e['sha256'],key
            if folder==late and name.endswith('.md') and not name.startswith('MANUSCRIPT/'):
                f=folder/name
                parts=list(blocks(f))
                if not parts:parts=[(1,read(f).splitlines()[0].strip('# '),read(f))]
                elif parts[0][0]>1:parts.insert(0,(1,'文首','\n'.join(read(f).splitlines()[:parts[0][0]-1])))
                for ln,head,body in parts:put('reference',key,head,ln,body)
    lock=C/'LOCK.md'
    record(lock,'改编约定与用户修订')
    for f in sorted((C/'history').iterdir()):
        if f.is_file():
            record(f,'本机既存会话记录')
            if f.suffix=='.json':
                h=data(f)
                put('history_record',path(f),h['title'],len(h['turns']))
    for f in sorted(W.rglob('*')):
        if f.is_file() and f.suffix in ('.md','.json','.txt'):record(f,'游戏编剧工作稿与校对')
    for f in sorted(D.glob('*.json')):record(f,'运行数据')
    for f in ['game/director.gd','game/fates.gd','world/bench.gd','world/gauge.gd','world/shuttle_case.gd','game/invitations.gd']:
        record(R/'source'/f,'游戏逻辑')
    for k,label,scope,origin,boundary in [
       ('U01','白序、纪行舟、白栩','共通','用户锁定','沈砚、裴寂、沈弥依次更名。白栩是弟弟。成年伴侣为白序和纪行舟。'),
       ('U02','因果邦联','共通','用户锁定','11842 起，五级因果工程。信号有时延、信息有出处、热和功有成本。禁止倒流和复制人格。'),
       ('U03','身份锚','卷一','用户锁定 + 书稿正文','物理连续性、法定姓名和出单来源分层。牙面磨损给出方向，身份判断仍需原件与来源。'),
       ('U04','知情范围','共通','用户锁定','不让白序知道白栩牺牲的真实动机。纪行舟也没有完整图景。避免角色解释、系统揭底或遗言替代推理。'),
       ('U05','死亡不可逆','常规','用户锁定','盲井尚有归路。后知三根条件，白栩真正死亡，不得复制、复生、模拟、回溯。核心伴侣 HE。'),
       ('U06','额外生还线','反事实','用户追加 + 游戏设计','仅死亡前另线。高难和极低概率同时满足，另有法律约束。不能利用已发生的死亡产生新生。'),
       ('G01','器物形态','共通','游戏设计','手工比较原理保留。收合扁梭、双弧翼与中针的形态、交互和误差界为游戏追加。'),
       ('G02','排序边界','共通','游戏设计','小模型仅排列当前可选建议，不能增删事实、越权改命或移除手选。')]:
        put('rule',k,label,scope,origin,boundary)
    outline=late/'30_TIMELINE/总纲_100章.md'
    vols={}
    for i,m in enumerate(re.finditer(r'## 卷.《(.+?)》第 *(\d+)—(\d+) *章（核心案?：(.+)）',read(outline)),1):
        title,low,hi,core=m.groups()
        vols[i]=(title,int(low),int(hi),core)
        put('volume',i,title,int(low),int(hi),core,path(outline))
    assert len(vols)==8
    for e in versions['chapters']:
        i,v=e['ch'],e['vol']
        a,b=vols[v][1:3]
        assert a<=i<=b
        f=late/e['current']
        body=read(f)
        put('novel',i,v,e['title'],e['version'],path(early/e['early']) if e['early'] else None,path(f),len(re.sub(r'\s+','',body)),next((l[:85] for l in body.splitlines() if l.strip() and not l.startswith('#')),''))
        if e['version']=='different' and i in (28,30):assert read(early/e['early']).replace('巩平','巴图')==body
    for no,args in enumerate([
      ('012','开庭及代理责任','10 月 26 日，原审称谓岑岭、邝律师。','11 月 6 日，零号庭移到地下二层，邵蕴、岑柏年。','10 月 26 至 31 日，邱闻岚和程律师。','保持改编时序，重审需联查事件间隔、出庭人员及归并程序。'),
      ('028,030','深井站长','巩平','巴图','游戏深井站长邵晋岳，另有三号站站长孟朝戎。','两稿仅此字面差异。按岗位对读，不将所有站长合一。'),
      ('089','销号档案','早批较短。','扩写复写纸、查档、门厅、殡仪馆等场面。','原件流转、相似印纹和待处置联。','区分材料相似、登记身份和角色知情。不能由相似痕迹断人。'),
      ('029','同一站的不同称谓','早批缺 029。','新版 028、030 用巴图，029 仍出现巩平。','按职务区分站长及各端操作人。','保留书稿原貌，审读时结合岗位、场所与交接原件核对。'),
      ('030','失能发送原始时刻','站内信号。','同章 L35 和 L627 分列 23:29:41、23:41:07。','游戏区分站内动作与对端收报。','不能从矛盾时标推出唯一发送秒。按原始签收次序和时钟误差核对。'),
      ('049','罢免表决结果','早批没有 049。','79/121，未达 81。继以废止案。','145/217，游戏制度下解任成功。','属分歧改编。核对下一章行政连续性，两个计票基数不得串用。'),
      ('059-062','整组章节换题','按总纲设计。','系统之外、误判、无法起诉、裂缝。','认罪、城市的免疫、白栩的影子、出城。','章号相同不可推断同场。共同生活的线索与确认关系的时刻分别标注。'),
      ('083-087','长夜卷后半','按总纲设计。','纸的人至无记录者。','哥哥的授权至黎明前。','按原稿责任线与人物职能核对，不以同一章号作人名对照。'),
      ('E-01','磨牙所属','旧证据表把十一年写给尸体。','逐章稿和早期工作表需分开。','访客船医日志为 11831 年，尸体对应 11842 年本地修复。','弃用旧表冲突字段。按港历差叙述，不能仅凭磨耗定人。'),
      ('F08','埋收先后','旧伏笔表 5-58 指向 3-37。','伏笔表未随正文修订。','支线独立对读。','标记逆序。回看可晚于事件，不计算为初次可见的前置线索。'),
      ('B17,18','卷八支案','早批大纲列出两案名。','并无独立 101、102 章。','090a、096a。','两篇为游戏独立展开，不增加小说章数。')]):put('gap',*args)

    aliases=re.findall(r'([\u4e00-\u9fff·]+)→([\u4e00-\u9fff·]+)',read(lock))
    for a,b in aliases:
        if a=='唐穹' or a=='阿弥娅·萨赫' or len(a)<6:
            line=next(i for i,v in enumerate(read(lock).splitlines(),1) if a+'→'+b in v)
            put('alias',None,0,a,b,'共通映射',path(lock),line)
    put('alias',None,0,'陆原','陆原','本源人、登记身份、案名用字相同，必须分清语境。',path(lock),next(i for i,v in enumerate(read(lock).splitlines(),1) if '陆原为本源' in v))
    for i in range(1,9):
        role=W/f'rolesV{i}.md'
        for j,(line,t) in enumerate(table_lines(role)):
            if not j:continue
            assert len(t)==3,(role,line,t)
            a,b,z=t
            if i in (2,3,7,8):a,b=b,a
            put('alias',None,i,a,b,z,path(role),line)
    for a,b,relation,stage,knowledge,authority in [
        ('白序','纪行舟','协作、长期伴侣','001 → 059 → 100','两份职业责任独立。第一章仅能形成有限意见。','U01 / checkV5 / checkV8'),
        ('白序','白栩','兄弟','001 → 029 → 094','兄长不获知弟弟最终动机。','U04'),
        ('白栩','归零庭','M-13','029 → 094','保留真实伤害、真实代价与主体选择。','U05 / U06'),
        ('纪行舟','白栩','调查与救援交集','029 → 030 → 098','只接触局部事实。','U04'),
        ('陆原','陆衡','堂兄弟、法定承名','001 → 012','同名不能直接推导身体同一。','LOCK / U03'),
        ('谭峻','白序','警正与受托人','001','委托范围与核验权限需区分。','LOCK / 001'),
        ('林镜川','纪行舟','监察院上下级','卷一至卷八','职务不等于所有历史事实的知情权。','LOCK / 20_CHARACTERS'),
        ('鹿声','白序','记者与调查者','卷一至卷八','独立记录需保护消息来源。','LOCK / 20_CHARACTERS'),
        ('芙蕾·瑟恩','归零庭','工程与遗忘权','卷一至卷八','立场与罪责分别核验。','LOCK / 20_CHARACTERS')]:put('person_edge',a,b,relation,stage,knowledge,authority)
    museum=game('museum')
    for key,v in museum['cast'].items():put('speaker',key,*(v.get(k,'') for k in ['name','role','bio','wear','gesture']))
    for x in museum['life']:put('daily_life',x['chapter'],x['title'],x['topic'],x['short'],x['body'])
    for row in game('terms')['terms']:put('glossary',*(row+['']*5)[:5])
    def marker(s):
        a=re.search(r'\b[1-8]-(\d+)',s)
        return strnum(int(a[1])) if a else None
    for _,v in table_lines(late/'70_FORESHADOWING/伏笔总表.md'):
        if re.fullmatch('F[0-9]+',v[0]):
            k,item,hint,ordinary_use,secret,payoff=v
            x,y=marker(hint),marker(payoff)
            put('omen',k,item,hint,x,ordinary_use,secret,payoff,y,'逆序，需回查' if x and y and x>y else '仅重建表标注，未自动视为游戏实际发生')
    for _,v in table_lines(late/'60_EVIDENCE/证据索引.md'):
        if re.fullmatch('E-[0-9]+',v[0]):put('old_evidence',*v,'冲突，禁按此条给遗体定修复年代' if v[0]=='E-01' else '旧表仅作待对照索引')
    books={}
    for f in sorted((D/'book').glob('*.json')):
        key=f.stem
        obj=books[key]=data(f)
        src=record(f,'运行数据 · 章节')
        is_extra=key.endswith('a')
        if not is_extra:
            q=versions['chapters'][ordinary(key)-1]
            assert q['vol']==obj['vol']
            edition={'different':'两稿有差异','identical':'两稿同文','new':'后补正文，复审改编'}[q['version']]
            if q['title']!=obj['title']:edition+=' · 书游异题'
        else:edition='游戏嵌案单独展开'
        put('chapter',key,obj['vol'],None if is_extra else ordinary(key),obj['title'],obj['loc'],obj['date'],obj.get('side',0),src,len(obj['beats']),edition)
        if obj.get('side',0)>0:
            v=obj['side']
            title='幽灵国护照' if v==14 else obj['title']
            put('case_index','S%02d'%v,obj['vol'],title,key,obj['loc'],'重建支案目录 · 游戏改编')
    for i,(title,start,end,main) in vols.items():
        put('case_index','V%02d'%i,i,'两个陆原' if i==1 else title,strnum(start),main,'主案与重建主题')
    bench=read(R/'source/world/bench.gd')
    found=re.findall(r'^\s*"(keys|oldpen|coat)":\["([^"]+)","([^"]+)"\]',bench,re.M)
    found+=[('receipt',*re.search(r'"id":"receipt","name":"([^"]+)","source":"[^"]+","note":"([^"]+)"',bench).groups())]
    assert len(found)==4
    def trace(route,ch,seq,origin):
        ids={}
        for pos,event in enumerate(seq):
            typ=event['type']
            put('beat',route,ch,pos,typ,event.get('goal') or event.get('ask') or event.get('topic') or event.get('name') or event.get('loc') or '',dump(event))
            for p,(who,face,line) in tagwalk(event):put('speech',route,ch,pos,p,who,face,line)
            def finding(v,k,condition='',opt=False):
                ident=v['id']
                assert ident not in ids,(route,ch,ident)
                ids[ident]=pos
                put('finding',route,ch,ident,pos,v['name'],v.get('source',''),v.get('note',''),v.get('kind',k),int(opt or bool(v.get('optional',False))),condition,origin)
            if typ=='field':
                for item in event['spots']:finding(item,'现场')
                if ch=='001' and any(it['id']=='bag' for it in event['spots']):
                    for k,name,note in found:
                        put('finding',route,ch,k,pos,name,'胸口内袋 · 乔氏齿科' if k=='receipt' else '随身件 · B-114',note,'实物检视',int(k!='receipt'),'bag','source/world/bench.gd')
                        ids[k]=pos
            if typ=='get':finding(event,'取得')
            if typ=='if' and event.get('item'):finding(event['item'],'可选',str(event['id'])+'='+str(event['index']),True)
            if typ=='link':
                for pair in event['pairs']:
                    a,b=pair['a'],pair['b']
                    assert a in ids and b in ids,(route,ch,a,b)
                    put('inference',route,ch,pos,typ,a,b,pair['why'],pair['result'])
            if typ=='cross':
                assert event['proof'] in ids,(route,ch,event['proof'])
                for j,s in enumerate(event['statements']):
                    hit=j==event['index']
                    put('testimony',route,ch,pos,event['who'],event['topic'],j,s['claim'],event['proof'] if hit else None,dump(event['hit'] if hit else s['press']))
            if typ=='choice':
                for j,o in enumerate(event['options']):put('decision',route,ch,pos,full(ch,event['id']),event['ask'],j,o['label'],o.get('delta',0))
            if typ in ('echo','if'):put('consequence',route,ch,full(ch,event['id']),typ,str(pos))
    for k,v in books.items():trace('常规',k,v['beats'],'source/data/book/'+k+'.json')
    rare=game('rare')
    for k,v in rare.items():trace('反事实替代段',k,v['beats'],'source/data/rare.json')
    for topic in ['routes','threads','letters','intersections','partners','rehearsals','streets','afters']:
        src='source/data/'+topic+'.json'
        for ident,item in game(topic).items():
            if topic=='routes':
                for j,opt in enumerate(item['options']):
                    key=ident+'-'+str(j)
                    put('extra',topic,key,opt['title'],ident,'',1,'委托条目',src)
                    trace('委托'+str(j),ident,opt['beats'],src)
                continue
            at=item.get('at') or strnum(vols[item['vol']][2])
            later=item.get('after','')
            if isinstance(at,list):at,later=at[0],','.join(at[1:])
            assert at in books,(topic,ident,at)
            if topic=='threads':
                n,units=len(item['nodes']),'决策节点'
                for key,m in item['nodes'].items():trace('长案'+ident+'-'+key,item['at'][len(key)-1],m['beats'],src)
            if topic=='letters':n,units=len(item['endings']),'回信收尾'
            if topic=='intersections':n,units=len(item['branches']),'交会'
            if topic=='partners':n,units=len(item['sites'])*(len(item['sites'])-1),'有序分工'
            if topic=='rehearsals':n,units=len(item['paths']),'复演路径'
            if topic=='streets':n,units=len(item['crossings']),'街区交点'
            if topic=='afters':n,units=len(item['variants']),'回访变体'
            put('extra',topic,ident,item['title'],at,later,n,units,src)
            refs=(item['causes'] if topic=='intersections' else item['keys'] if topic=='afters' else [item['cause']] if item.get('cause') else [])
            for key in refs:put('consequence','常规',at,key,topic,item['title'])
    for k,v in game('endings').items():put('ending',k,v['title'],'U06' if k=='rare' else 'U05',dump(v['lines']))
    counts={t:one(f'SELECT count(*) FROM {t}').fetchone()[0] for t, in one("select name from sqlite_master where type='table' order by name").fetchall()}
    for table,expect in {'volume':8,'case_index':26,'chapter':102,'novel':100,'omen':20,'old_evidence':15,'ending':5}.items():assert counts[table]==expect,(table,counts[table])
    assert one('select count(*) from links where a_name is null or b_name is null').fetchone()[0]==0
    assert one('select count(*) from chapter where side>0').fetchone()[0]==18
    assert not one('PRAGMA foreign_key_check').fetchall()
    assert one("select count(*) from alias where game='白序'").fetchone()[0]>0
    assert one("select count(*) from omen where issue like '逆序%'").fetchone()[0]==1
    assert one("select count(*) from case_index where id like 'S%' and cast(substr(id,2) as int) between 1 and 18").fetchone()[0]==18
    return counts

def build():
    dest=C/'MASTER_CANON.sqlite3'
    tmp=C/('private-build-'+str(os.getpid())+'.tmp')
    try:
        db=sqlite3.connect(tmp)
        try:
            dbinit(db)
            with db:counts=populate(db)
            print(counts,flush=True)
            assert db.execute('PRAGMA integrity_check').fetchone()[0]=='ok'
            print("Checking decisions",db.execute("select distinct k.key from consequence k left join decision d on k.key=d.key and k.route=d.route where d.key is null and k.route='常规'").fetchall())
        finally:db.close()
        with sqlite3.connect(tmp.as_uri()+'?mode=ro',uri=True) as c:
            assert c.execute('select count(*) from volume').fetchone()[0]==8
        c.close()
        os.replace(tmp,dest)
        print('CANON VERIFIED',dest.stat().st_size,hashlib.sha256(dest.read_bytes()).hexdigest())
    finally:
        if tmp.exists():tmp.unlink()
if __name__=='__main__':build()

"""Offline internal continuity reader. Plain file links, no service and no public materials."""
from pathlib import Path
import sqlite3, json, html, re, hashlib, csv, tempfile, os, datetime
from canon_index import R,D,C,read,dump,path
from portable import version
from urllib.parse import quote
db_path=C/'MASTER_CANON.sqlite3'
db=sqlite3.connect(db_path.as_uri()+'?mode=ro',uri=True)
db.row_factory=sqlite3.Row
def rows(sql,*a):return [dict(i) for i in db.execute(sql,a)]
def single(sql,*a):return db.execute(sql,a).fetchone()[0]
def write(name,content):
    f=C/name
    assert f.parent==C
    tmp=f.with_suffix(f.suffix+'.'+str(os.getpid())+'.tmp')
    tmp.write_text(content,'utf8')
    assert tmp.read_text('utf8')==content
    os.replace(tmp,f)
def mdtable(cols,lines):
    out=['| '+' | '.join(cols)+' |','|'+'|'.join(['---']*len(cols))+'|']
    out.extend('| '+' | '.join(str(x if x!=None else '').replace('|','／').replace('\n',' ') for x in v)+' |' for v in lines)
    return '\n'.join(out)
def anchor(file,label):
    assert (R/file).is_file(),file
    return '['+label+'](../'+quote(file,safe='/_.-')+')'
def format_int(n):return f'{n:,}'
def export():
    version_id=single("select value from info where key='game'")
    assert version_id==version()
    novels=rows('select * from novel order by no')
    vols=rows('select * from volume order by id')
    case_index=rows('select * from case_index order by id')
    chapters=rows('select * from chapter_comparison order by id')
    people=rows('select * from alias order by id')
    p=rows('select * from person_edge')
    f=rows('select * from omen')
    warnings=rows('select * from gap')
    stats={x:single(f'select count(*) from {x}') for x in ('source','novel','chapter','finding','speaker','alias','glossary','daily_life','omen')}
    count=lambda t,test='1':single(f"select count(*) from {t} where route='常规' and "+test)
    src=rows('select * from history_record order by path')
    supplements=rows('select * from extra order by at_ch,kind,id')
    evidence=rows("select route,ch,key,name,via,note,kind,optional,condition from finding order by ch,route,pos")
    links=rows("select * from links order by ch,route")
    decisions=rows("select * from decision where route='常规' order by ch,pos,branch")
    results=rows("select distinct ch,key,use_kind,context from consequence where route='常规' order by ch")
    aff=rows("select * from ending")
    glossary=rows("select * from glossary")
    main=[a for a in case_index if a['id'][0]=='V']
    sides=[a for a in case_index if a['id'][0]=='S']
    assert len(novels)==100 and len(vols)==8 and len(sides)==18
    diffs=[i for i in chapters if i['novel_title'] and i['novel_title']!=i['game_title']]
    stats['main_links']=count('inference')
    stats['main_findings']=count('finding')
    stats['main_choices']=count('beat',"kind='choice'")
    stats['main_cross']=count('beat',"kind='cross'")
    stats['diff_titles']=len(diffs)
    missing=[p for p in rows('select * from source') if not (R/p['path']).is_file()]
    assert not missing
    for srcpath,expected in db.execute("select path,sha256 from source where path like 'canon/%' or path like 'source/%'"):
        assert hashlib.sha256((R/srcpath).read_bytes()).hexdigest()==expected,srcpath
    meta='\n'.join(f'- {v["title"]}，{v["turns"]} 轮。原记录在 {anchor(v["path"],Path(v["path"]).name)}。' for v in src)
    comp=mdtable(['章号','卷','小说标题','游戏标题','游戏日期','核对状态','文件'],[[x['id'],x['vol'],x['novel_title'] or '嵌案',x['game_title'],x['date'],x['status'],(anchor(x['current'],'书稿')+' · ' if x['current'] else '')+anchor(x['path'],'游戏')] for x in chapters])
    write('逐章对照.md','# 《静默证词》逐章对照\n\n内部资料，含结局。章号关联便于检索。章名相同不能证明案情、日期或人物全部相同。日期列为游戏时段。\n\n'+comp+'\n')
    write('姓名与职责.md','# 《静默证词》姓名与职责\n\n卷号 0 表示全书约定。保留原角色表中的多人组、职务、替身与实名说明。每行为一项映射或职责，不能作为独立人物数量。另见资料库 speaker 的人物及声音档。\n\n'+mdtable(['卷','原名或职能来源','游戏称谓','职责与边界','出处'],[[r['vol'],r['origin'],r['game'],r['explanation'],anchor(r['path'],Path(r['path']).name+' · L'+str(r['line']))] for r in people])+'\n')
    extras=rows('select kind,count(*) groups_n,sum(paths) count_n,units from extra group by kind')
    kinds={'afters':'散场回访','routes':'短委托','letters':'信箱','partners':'分头调查','rehearsals':'现场复演','streets':'夜街','threads':'长委托','intersections':'交会'}
    change_map=mdtable(['核对项','早批','补取','游戏','处理'],[[x['what'],x['earlier'],x['current'],x['game'],x['treatment']] for x in warnings])
    summary=mdtable(['卷','卷名','小说章号','核心','支案'],[[v['id'],v['title'],str(v['first_no'])+'–'+str(v['last_no']),v['core'],'、'.join(i['id']+' '+i['title'] for i in sides if i['vol']==v['id'])] for v in vols])
    mystery=mdtable(['伏笔','物件或行动','埋设记录','回收记录','表层用途','复核'],[[x['id'],x['object'],x['setup'],x['payoff'],x['apparent'],'顺序存疑' if x['issue'].startswith('逆') else '查正文'] for x in f])
    table=mdtable(['玩法','组或条目','计数','计数单位'],[[kinds[x['kind']],x['groups_n'],x['count_n'],x['units']] for x in extras])
    solnotes=[]
    for i,r in enumerate(['卷一至三','卷四至六','卷七至八'],1):
        fpath=R/f'writing/review19/sol{i}.md'
        if fpath.exists():solnotes.append(anchor(path(fpath),r))
    reviews=' · '.join(solnotes) or '原主笔正分卷对照，完成后单列审核记录。'
    write('原作恢复报告.md',f"""# 静默证词　｜　原作恢复报告

仅供作者和制作人员。含角色结局。对应游戏 {version_id}。本目录禁止放入玩家包。

[查看八卷关系与证据](八卷关系与证据.html)　·　[逐章对照](逐章对照.md)　·　[姓名与职责](姓名与职责.md)　·　[本地资料库](MASTER_CANON.sqlite3)　·　[约定与修订](LOCK.md)

## 材料边界

1. 用户的当次锁定和后续修订优先。三位主角固定姓名、物理约束、白序的知情边界及常规悲剧线都要保留。极难生还支路只允许在死亡发生前改变走向。
2. 当前可读到 4 份本地项目历史记录，共 {sum(x['turns'] for x in src)} 轮。它们用于追溯要求和旧工程，未找到可以认作十月二日和七日最初设定全文的可靠原件。先前游戏只作设计和版本参考。
3. 本机同名小说目录早批实为 42 章。按卷与章号重新取齐 100 个章号，去掉空白后 {format_int(sum(x['nospace'] for x in novels))} 个字符，含标题、标点、数字及标记。38 章字节一致，58 章新增，4 章有差异。前三章试行本没有重复计入。早批第 88 章仅文件名改写，按内容计为一致。
4. 两份小说均带有[重建声明](manuscript_20261215a/00_CANON/00_恢复状态与正史边界.md)。完整的本机章号没有解决最早会话缺失的问题。十八支案名称源于重建大纲，不能当作找回的最初目录。早先脚本只读过早批材料。现有脚本中的剧情扩展、决策条件、道具机械结构、角色造型和额外游戏事件独立归入游戏改编。
5. 标题不同的章号有 {len(diffs)} 个，分别为 {'、'.join(x['id'] for x in diffs)}。同标题的章节也可能有日期、证词和结果差异。有争议的内容回查原段及同一时间线，不按章号直接覆盖剧本。

### 已核记录

{meta}

逐文件摘要见 [双版本记录](versions_20261215a.json)。不把第三份历史文本的 Markdown 另算一个会话。分卷复审见 {reviews}

## 八卷及支案

{summary}

第 17 和 18 支案单独展开成 090a、096a。第 14 案目录为《幽灵国护照》，剧中章名为《护照》。常规路线、极难路线的替换场面及不同选项互斥。合计数不表示一次游玩可以看见所有内容。

## 需要优先查证的变化

{change_map}

## 游戏内关联

常规的 102 个章节文件中可定位 {stats['main_findings']} 项字段化调查物与取得记录、{stats['main_links']} 组两两关联、{stats['main_cross']} 场质询及 {stats['main_choices']} 个明确选择节点。包含可选物、确认后取得的物件和首章封袋内的独立读件。这里没有把每个玩法步骤都算作一条线索。资料库同时索引 {stats['speaker']} 个图鉴声音码、{stats['glossary']} 条术语、{stats['daily_life']} 项生活资料和 {stats['alias']} 行姓名或职务对照。声音码可能是岗位或同人的不同称谓。

{table}

初期工作表的证据进 old_evidence，工作表伏笔进 omen。它们保留原表断言，单独标注警告。推理时先读 finding 的来源和限制，再按 links 查实际可连线项目。关系图把大纲与游戏记录分层，不能推断同号伏笔一定在对应场面实现。把上传授权、版权和发行审核留在项目外。

## 二十条工作表伏笔

{mystery}

## 复现

在主目录执行 Python 3.12 的 tools/canon_index.py，成功后执行 tools/canon_report.py。当前库登记 {stats['source']} 个文件的 SHA-256。每个证据键的有效范围为线路、章节和键三者合一。表 beat.pos 从零起，choice 的分支同样从零起。用 finding 的来源字段回查物件，使用 choices_and_echoes 追溯主要选择和下游引用。反事实表只含替换节点，050post 为追加部分。完整分歧法则以运行代码为准。

查询示例

```sql
SELECT * FROM links WHERE route='常规' AND ch='001';
SELECT * FROM choices_and_echoes WHERE key='001.keeper';
SELECT * FROM chapter_comparison WHERE status LIKE '%异题%';
SELECT * FROM gap;
```
""")
    display=dict(version=version_id,vols=vols,chapters=chapters,people=people,edges=p,omens=f,stats=stats,sides=sides,supplements=supplements,kinds=kinds,findings=evidence,links=links,choices=decisions,callbacks=results,glossary=glossary,rules=rows('select * from rule'),warnings=warnings,ending=[{k:v for k,v in x.items() if k!='final_text'} for x in aff])
    template=read(R/'tools/canon_reader.html')
    assert template.count('%%PRIVATE_DATA%%')==1
    body=template.replace('%%PRIVATE_DATA%%',dump(display).replace('<','\\u003c').replace('&','\\u0026'))
    assert 'http://' not in body and 'https://' not in body
    write('八卷关系与证据.html',body)
    print('CANON REPORT VERIFIED',stats)
if __name__=='__main__':
    try:export()
    finally:db.close()

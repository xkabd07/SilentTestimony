"""Attach only confirmed conversation cues, by source beat before branches are spliced in."""
import json
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
def daylight(letters):
    if 'mail3' not in letters:return
    book=letters['mail3']
    assert book['at']==['028','033','037']
    data=json.loads((ROOT/'writing/review25/daylight.json').read_text('utf-8-sig'))
    assert set(data)==set(book['nodes'])-{'a'}
    for node,n in book['nodes'].items():
        n.update(sun25=node,bg='sunhall25' if node in ('a','a0') else 'sunoff25' if node=='a1' else 'polarward25')
        if len(node)==3:n['loc']='深井 · 医疗复核室床边'
        if node=='a':
            assert n['correct']==1 and '19:18' in n['reveal'] and '19:00' in n['reveal']
            continue
        desk=data[node]
        assert len(desk['items'])==4 and len(set(desk['need']))==len(desk['need'])==2
        for idx,(x,y,label,reading,reason) in enumerate(desk['items']):
            assert .055<x<.81 and .2<y<.8 and label and reading
            assert (idx in desk['need'])==(not reason)
        n['desk25']=desk
    for art in ['sunhall25','sunoff25','sunsample25','suntokens25','sunfour25','polarward25','sunstacks25','suncommons25',
                'sunhallcast25','sunhallcast25speech']:
        assert (ROOT/'source/art'/(art+'.png')).is_file(),art

def tailoring(letters):
    if 'mail2' not in letters:return
    book=letters['mail2']
    assert book['at']==['015','019','024']
    details=json.loads((ROOT/'writing/review25/apron.json').read_text('utf-8-sig'))
    assert set(details)==set(book['nodes'])-{'a'}
    for node,plate in {'a':'homeport','a0':'souparcade25','a1':'washvault25',
                       'a00':'threadatelier25','a01':'souparcade25','a10':'threadatelier25','a11':'threadatelier25'}.items():
        n=book['nodes'][node]
        n.update(bg=plate,tailor25=node,date=['11842.11.18','11842.11.28','11842.12.05'][len(node)-1],time='晚间')
        if node=='a':
            assert '10 厘米' in n['reveal'] and '十六条' in n['reveal'] and '二十四条' in n['reveal']
            continue
        check=details[node]
        assert len(set(check['need']))==len(check['need'])==2
        assert len(check['items'])==4
        for idx,(x,y,label,reading,fault) in enumerate(check['items']):
            assert .055<=x<=.81 and .2<=y<=.8 and reading and label
            assert (idx in check['need'])==(not fault)
        n['desk25']=check
    for art in ['homeport','souparcade25','soupseat25','threadatelier25','selvedge25','needlebench25','washvault25',
                'needlecast25','needlecast25a','needlecast25speech','needlecast25aspeech']:
        assert (ROOT/'source/art'/(art+'.png')).is_file(),art

def relay_direction(books):
    def room(key,at,bg,where,clock,**details):
        origin=books[key]
        beat=origin['beats'][at]
        assert beat['type']=='talk'
        beat.update(bg=bg,loc=where,time=clock,**details)
        beat['recover_room25']=[bg,where,origin['date'],clock]
        for attr in ('sound_on','places','switches','dates','clocks25'):
            assert all(0<=int(i)<len(beat['lines']) for i in beat.get(attr,{})),(key,at,attr)
    seq=books['026']['beats']
    assert seq[1]['id']=='025.first' and seq[7]['id']=='copy'
    assert [x['id'] for x in seq[4]['spots']]==['frame','stars','stamp']
    assert [x[1] for x in seq[5]['items']]==[0,0,1,1,1]
    room('026',0,'orbit','深井外缘 · 接驳艇','上午',cue='signal',
         places={'7':'镇岳 · 接驳平台'},sound_on={'7':'step'},unpair=[7])
    for i,where,when in [(2,'时间记录台','上午'),(3,'舰桥阅件台','上午'),
                         (6,'原警情观测室','午前'),(8,'原警情观测室','午后'),
                         (9,'原警情观测室','午后'),(10,'下行文件台','午后')]:
        room('026',i,'relay','镇岳 · '+where,when)
    seq[2].update(cue='tick',sound_on={'7':'scan'})
    seq[6].update(sound_on={'1':'signal'})
    seq[8].update(cue='signal')
    seq[10].update(sound_on={'4':'signal'})
    # The spacing is a schematic reconstruction for the local reader, not
    # an extra source of timing data. The original 12 exposures stay sealed.
    seq[5]['exposures']={
        'ticks':[0,1,2,4,5,6,7,9,10,11,8,3],
        'sources':['frame','stars','stamp'],
        'tabs':['原帧','姿态记录','独立时标'],
        'rows':[
          ['星点的变化和观测台当时的运动相符。',[1],'对照星点和惯性记录。能解释星点的漂移，才有依据认定这是同期画面。'],
          ['原帧时标与独立时标相差约 0.8 秒。',[2],'看两套时标对同一时刻的记录。自检允许的误差不是这次的实测值。'],
          ['有两帧补发，整段影像就一定是伪造的。',[0],'补发改变了收到的先后。原帧还在，单凭补发不能断定整段都是假的。'],
          ['有人故意调了观测钟。',[2],'时标只能让我们量出偏差。要查原因，得再找维护记录和当班人。'],
          ['镇岳收到这条消息时，画面里的光点已经越过边界。',[0,2],'签收只记录消息到舰的时刻。画面有延迟，不能用它断定光点当时的位置。']
        ]}
    seq[5]['recover_room25']=['relay',seq[4]['loc'],books['026']['date'],'上午']
    room('027',0,'deep','深井 · 井口客运栈桥','上午',
         switches={'2':'kitchen','7':'deep'},places={'2':'望津 · 旧港公寓','7':'深井 · 井口客运栈桥'},
         dates={'2':'离港以前','7':books['027']['date']},clocks25={'2':'回忆','7':'上午'},
         unpair=[2,7],sound_on={'7':'step'})
    for i,when in [(2,'上午'),(3,'上午'),(4,'上午'),(8,'午后'),(9,'傍晚'),(10,'傍晚')]:
        entry=books['027']['beats'][i]
        site={4:'深井 · 三号中继站',9:'深井 · 旧法院门廊',10:'深井 · 旧法院门廊'}.get(i,entry.get('loc'))
        room('027',i,entry.get('bg','relay'),site,when)
    room('028',0,'well','深井 · 盲井维护入口','上午',
         switches={'4':'relay'},places={'4':'深井 · 阵列只读阅件层'},sound_on={'4':'step'})
    desk=books['028']['beats']
    assert [o['id'] for o in desk[2]['spots']]==['suggest','receipt','work']
    notes=[o['note'] for o in desk[2]['spots']]
    assert all(expected in notes[j] for j,expected in enumerate(['23:27','23:28','23:41']))
    assert '十四分钟' in notes[1] and '0.79' in notes[0] and '0.80' in notes[0]
    assert desk[3]['type']=='sort' and [a[1] for a in desk[3]['items']]==[0,0,1,1,1]
    for step in desk[2:4]:
        step.update(time='上午',recover_room25=['relay',desk[2]['loc'],books['028']['date'],'上午'])
    # Time in minutes on the archived station clock. Never rewrite the
    # goal or the evidence IDs: both occur in saves from the previous edition.
    desk[3]['flight25']={
        'departure':23*60+28,'leg':14,'work':13,'issue':-1,
        'evidence':['suggest','receipt','work'],
        'rows':[
            ['三份记录里，最早发生的是哪件事？',0,
             ['维护员在本站签收','系统生成了维护建议','授权台发回批文'],1,
             '生成单记的是系统出单的时间。本站收件还在后面。'],
            ['维护队开工的那一分钟，申请走到了哪儿？',2,
             ['刚到远端，正等签字','已经在回程途中','还在去程，差一分钟到站'],2,
             '用开工时刻减去提交时刻，再和单程用时比。'],
            ['要查系统当时按哪个阈值出单，得调哪份材料？',0,
             ['出单时系统加载的规则','当日对外张贴的公告','这张建议单上的读数'],0,
             '读数是测量结果。公示值能否代表实际运行值，要看出单时加载的版本。'],
            ['提交申请的那一分钟，确认灯亮了。能确定什么？',1,
             ['远端已批准这次维护','本站收下了申请','远端拒绝了申请'],1,
             '即使到站就回信，回件也得沿原路走完第二程。'],
            ['这份流转件隐去了工号。怎样查谁改过字段？',2,
             ['只核对开工人的签名','只核对提交人的工号','调出改动记录，再找经手人核对'],2,
             '开工、提交和改动是三件事。工号原联也只能先证明它所记的那一步。']
        ]}
    assert desk[3]['flight25']['departure']+desk[3]['flight25']['work']==23*60+41
    desk[2]['brief25']='查清确认灯为什么在提交申请时就亮了'
    desk[2]['ready_message']='三份记录都在了。回到阅件台，查查维护队开工前能否收到远端的回信。'
    desk[1].update(bg='relay',loc=desk[2]['loc'],time='上午',recover_room25=['relay',desk[2]['loc'],books['028']['date'],'上午'])
    desk[2]['originals25']=True
    assert desk[4]['lines'][1].startswith('x|') and '细伤' in desk[4]['lines'][7]
    desk[4]['shaft25']='ladder'
    desk[4]['sound_on']={'0':'step','2':'step'}
    desk[5].update(recover_room25=['well','深井 · 三号平台外桥',books['028']['date'],'下工时'])
    for k,loc,bg,hour in [(7,'深井 · 通信层观察室','relay','傍晚'),
                          (8,'深井 · 中继食堂','cafe','傍晚'),
                          (9,'深井 · 中继食堂','cafe','傍晚'),
                          (10,'深井 · 盲井上层栈桥','well','晚间')]:
        room('028',k,bg,loc,hour,unpair=[0])
    assert '螺栓' in desk[10]['lines'][-1]
    desk[10].update(shaft25='tape',sound_on={'4':'step','5':'signal'})
    # The tape stays by the same stud. No off-station response is
    # implied by the local channel coming on in this cut.
    evacuation=books['029']['beats']
    assert evacuation[1]['id']=='028.interview' and evacuation[4]['id']=='reply'
    assert [x['id'] for x in evacuation[2]['spots']]==['bridge','message','emerg']
    assert '清点人数' in evacuation[2]['spots'][0]['note']
    assert '灰蓝胶带' in evacuation[9]['lines'][11]
    for i in range(len(evacuation)):
        band='深井 · 盲井上层栈桥' if i<5 else '深井 · 盲井岔口'
        if i==9:band='深井 · 盲井上层栈桥'
        evacuation[i].update(bg='well',loc=band,time='夜间',recover_room25=['well',band,books['029']['date'],'夜间'])
    evacuation[0].update(unpair=[0,5,6,7],sound_on={'0':'step','6':'signal'})
    evacuation[2].update(brief25='先找到居民撤离的出口，再查广播和站内通信能帮上什么忙')
    evacuation[2]['ready_message']='接应的人等着回话。查过三处，再把站内能确认的消息告诉他们。'
    evacuation[2]['deck_records25']=True
    evacuation[0]['shaft25']='warning'
    evacuation[3]['brief25']='核对要发给生活区的通报，别让人留在桥上等'
    evacuation[9].update(shaft25='collapse',sound_on={'6':'step','9':'paper','10':'signal'},unpair=[5,6,8,9,10,11])
    rescue=books['030']['beats']
    assert '一点色' in rescue[0]['lines'][1] and '纸本' in rescue[0]['lines'][2]
    rescue[0].update(shaft25='cold',unpair=[0,1,2,3,4])
    for row in rescue[:3]:
        row.update(bg='well',loc='深井 · 井口维修平台',time='夜间',
                   recover_room25=['well','深井 · 井口维修平台',books['030']['date'],'夜间'])
    rescue[1].update(shaft25='at_door')
    rescue[2].update(shaft25='passage',unpair=[1,2,3,4,5,6,8],sound_on={'0':'step','7':'step'})
    # Date change on arrival; the coat is handed over before either
    # the clothing inquiry or the growers' visit, including legacy saves.
    assert '扣子' in rescue[3]['lines'][2] and '帘' in rescue[3]['lines'][4]
    ward='深井 · 生活区医疗室'
    hall='深井 · 医疗区通道'
    rescue[3].update(bg='ward',loc=hall,time='夜间',date='11842.12.25',
                     shaft25='triage',unpair=[4,5,6],places={'4':ward},sound_on={'4':'heart'},
                     recover_room25=['ward',hall,'11842.12.25','夜间'])
    for idx in range(4,14):
        when='凌晨' if idx<8 else ('交班时' if idx==13 else '清晨')
        rescue[idx].update(time=when,date='11842.12.26',recover_room25=['ward',ward,'11842.12.26',when])
    rescue[7]['brief25']='三份记录的签名不同。核清谁收到求救、谁决定进井、谁把白序送到医官手里'
    rescue[8].update(unpair=[0,4,8],sound_on={'0':'paper','8':'cloth22'})
    rescue[9].update(unpair=[0],sound_on={'5':'cloth22','8':'paper'})
    rescue[10].update(unpair=[0,4,7],sound_on={'4':'paper','7':'bowl'})
    rescue[11].update(unpair=[0,1])
    rescue[13].update(unpair=[0,3,5,6],sound_on={'0':'paper'})
    for art in ['navbridge25','fracture25','readbay25','xshaft25','doorway25','doorrest25']:
        assert (ROOT/'source'/'art'/(art+'.png')).is_file()

    room('028',4,'well','深井 · 三号平台外桥','下工时',unpair=[0])
    room('028',6,'relay','深井 · 本地通信层','傍晚',
         playback25=['B-2    /    三日前收到的录音','求救录音'],channel=[[0,1,'tape','b','s']])

def sickroom(books,threads,routes):
    import origins25
    origins25.apply(books)
    # Keep operators and camera coordinates attached to the source beat.
    # A letter or side visit can change a runtime beat index, including on load.
    if '030' not in books:return
    for label,ids,intro in [
        ('a0','gift wash vent','查清谁能用暖房，染房两位工人的晚班怎么算'),
        ('a1','held guest room','核对谁同意收养梨苗，哪些住址不能公开')]:
        group=threads['3']['nodes'][label]['beats']
        field=group[1]
        assert field['type']=='field' and [s['id'] for s in field['spots']]==['v3'+label+k for k in ids.split()]
        field.update(walker25='j',brief25='纪行舟　/　'+intro,exit='把记录带回床边',
                     ready_message='三份原件都查过了。回床边和白序对照。')
        for i,row in enumerate(group):
            loc=field['loc'] if i==1 else group[0]['loc']
            row.update(bg='ward',loc=loc,time='清晨',date='11842.12.26',
                       recover_room25=['ward',loc,'11842.12.26','清晨'])
    def tray(ch,num,art,task,items,role,when):
        field=books[ch]['beats'][num]
        assert field['type']=='field' and list(items)==[s['id'] for s in field['spots']],ch
        assert (ROOT/'source/art'/(art+'.png')).is_file()
        field.update(brief25=task,bedtray25={'art':art,'labels':items,'role':role},
                     time=when,ready_message='已看过全部材料。按 E 继续，或再看一遍原件。')
        for x,y,w,h,tag,note in items.values():
            assert x>=0 and y>=95 and x+w<=1600 and y+h<=785 and tag and note
    tray('031',1,'tugtray25','拖船说投降函早就发了。查清交火时，对面能否收到。',{
        'send':[69,265,504,342,'拖船底稿','18:02　拖船发函'],
        'exec':[595,373,445,317,'行动记录','18:10　发生交火'],
        'read':[1078,268,406,291,'两次记时','18:16　收到　/　18:19　登记']
    },'留观床边　/　听证阅件台','查房后')
    tray('034',5,'poguangtray25','泊光号的信赶上了吗？核对四处时间，分清船上原话和事后批注。',{
        'send':[128,326,368,290,'船方存根','16:06　发函'],
        'receiver':[529,282,228,345,'青色收件片','16:20　收函'],
        'orderold':[801,264,295,352,'紫色封套','16:18　中继重投'],
        'act':[1131,317,313,328,'双轨纸带','16:21　开火']
    },'纪行舟　/　床边阅件台','清晨')
    tray('035',3,'mendtray25','入院时已经包扎过了，谁能作证？查首诊的两份记录，再点一遍随身物。',{
        'dressing':[130,307,393,327,'敷护封样','接诊前　/　经手人不详'],
        'image':[565,233,448,326,'左肩影像','首诊　/　左肩外缘'],
        'accounted':[1058,262,416,472,'补衣匣和移交单','清单上没有记事本']
    },'白序　/　仅本人可阅','换药后')
    # Stay beside the cot while the surviving crew give their statements.
    hearing=books['031']['beats']
    for idx in range(7):
        h=hearing[idx]
        site='深井 · 生活区医疗室' if idx!=1 else h['loc']
        h.update(bg='ward',loc=site,time='查房后',at_cot25=True,
                 recover_room25=['ward',site,books['031']['date'],'查房后'])
    for idx in (7,8,9,10,11):
        h=hearing[idx]
        hr='交班前' if idx==11 else '下午'
        bg,site=('deep',h['loc']) if idx==11 else ('ward',hearing[7]['loc'])
        h.update(bg=bg,loc=site,time=hr,recover_room25=[bg,site,books['031']['date'],hr],
                 panel31=idx!=11,at_cot25=True)
    hearing[11].update(places={'2':'深井 · 生活区医疗室'},switches={'2':'ward'},sound_on={'2':'paper'})
    for n in (0,3,4,7,10,11):
        beat=hearing[n]
        beat['unpair']=[k for k,x in enumerate(beat['lines']) if x.startswith('n|')]
    def delegate(field,intro):
        assert field['type']=='field'
        field.update(walker25='j',brief25='纪行舟　/　'+intro,exit='回到阅件桌',
                     ready_message='所需的原件全了。带回去给白序看。')
    # Health restricts movement but does not confer permission to inspect
    # private medical data. The 035 personal file has its own desk above.
    for ch,idx,title in [('036',2,'查清谁在井侧见过 M-13，哪些人只听过这段录音'),
                         ('037',5,'按来源取回首诊、求救和接应三份记录')]:
        field=books[ch]['beats'][idx]
        delegate(field,title)
    # The originals have already been fetched. Keep the two visitors' tasks
    # at the bedside and retain the original spot IDs and field locations.
    visits=[
        ('visithat25','两位聂师傅，通告却只有一条。找出登记时还能分清两人的那一栏。',{
          'rpsearch':[102,292,413,349,'家属报到联','家属抄下的船名　/　江萤'],
          'rpload':[568,284,471,354,'两张到站联','尾号相同　/　来船不同'],
          'rpnotice':[1116,260,355,385,'寻人通告校样','两条登记合成了一条通告']}),
        ('visitstock25','主区还等着热水。查哪一站点过箱，哪一站只签了计划板。',{
          'rksign':[186,285,345,370,'栏岗交接联','交接物　/　计划板一块'],
          'rkbox':[545,290,535,369,'保温箱点收簿','辅库点到三只　/　待运'],
          'rkdoor':[1093,325,442,316,'两份门禁回执','主区未见本批开门记录']})]
    for i,o in enumerate(routes['035']['options']):
        for n,b in enumerate(o['beats']):
            b.update(ward_guest25=['聂舟石','万桃良','杨韫'][i],visit_beat25=n)
            at_neighbor=i==2 and n==8
            place='深井 · 黎奶奶床边' if at_neighbor else '深井 · 外窗病床'
            if b['type']=='field':
                place=b['loc']
                art,task,items=visits[i]
                assert (ROOT/'source/art'/(art+'.png')).is_file()
                assert list(items)==[e['id'] for e in b['spots']]
                b.update(brief25=task,bedtray25={'art':art,'labels':items,'role':'探视时段　/　限本人阅件'},
                         ready_message='原件已查完。按 E 核对，或选一件再看。')
            b.update(bg='ward',loc=place,time='探视时间',at_cot25=not at_neighbor,
                     recover_room25=['ward',place,books['035']['date'],'探视时间'])
    for i,b in enumerate(books['034']['beats']):
        date='11842.12.28' if i<3 else '11842.12.29'
        period= '傍晚' if i==0 else '夜间' if i<3 else '清晨' if i<8 else '上午' if i<=12 else '下午'
        if i==12:
            assert '下午' in b['lines'][7]
            b['clocks25']={'7':'下午'}
        if i>=1 and i!=5:
            b.update(bg='ward',loc='深井 · 站医疗留观床')
        b.update(date=date,time=period,at_cot25=i>0,
                 recover_room25=[b.get('bg',books['034']['bg']),b.get('loc',books['034']['loc']),date,period])
    for i,b in enumerate(books['035']['beats']):
        b.update(mending25=i)
        if i==4:
            assert len(b['lines'])==11 and '病床' in b['lines'][10] and '蓝环' in b['lines'][3]
            b.update(bg='rainledge25',loc='望津 · 家中窗边',time='雨夜',date='多年前',cg='rainbrothers25',until=10,
                     recover_room25=['rainledge25','望津 · 家中窗边','多年前','雨夜'],
                     switches={'10':'ward'},places={'10':'深井 · 外窗病床'},dates={'10':books['035']['date']},
                     clocks25={'10':'换药后'},unpair=[8,10],sound_on={'4':'cloth22','5':'pocketseam','8':'cloth21','10':'tap'})
            continue
        b.update(at_cot25=True)
        if i!=3:b.update(bg='ward',loc='深井 · 外窗病床')
        clock='换药前' if i==0 else '换药中' if i==1 else '换药后'
        b.update(time=clock,date=books['035']['date'],recover_room25=[b['bg'],b['loc'],books['035']['date'],clock])
        if i==0:b.update(clocks25={'4':'换药中'},unpair=[4,5,9],sound_on={'4':'cloth22'})
        if i==5:
            assert '笔' in b['lines'][8] and '页码' in b['lines'][9]
            b.update(cue='knock',unpair=[8],sound_on={'8':'paper'})
        if i==6:
            assert all(word in b['lines'][line] for line,word in ((0,'移交联'),(4,'衣物袋'),(8,'纸绳')))
            b.update(unpair=[0,4,8],sound_on={'4':'cloth22'})
        if i==7:assert '折' in b['done'][2] and '补衣匣' in b['done'][2]
        if i==9:
            text=b['lines'][5].rsplit('|',1)[-1]
            assert text.count('。')==2 and text.endswith('。') and '退回去' in text
            b.update(cue='cloth21',statement25=[q+'。' for q in text.split('。') if q])
    for name in ('mendtray25','rainbrothers25','rainrest25','rainjoin25','rainledge25','rainfit25','rainfitrest25','cotbrace25','cotside25',
                 'cotsign25','cotdrip25','cotbare25','cotbasin25','cotquiet25','cotlisten25','cottell25',
                 'cotgive25','cotslip25','cotseal25','cotcord25','cotlid25'):
        assert (ROOT/'source/art'/(name+'.png')).is_file(),name
    import struct
    for asset in ('reviewroom25','reviewblink25','railprints25'):
        with (ROOT/'source/art'/(asset+'.png')).open('rb') as f:
            header=f.read(24)
        # Feature layers are registered against their own texture dimensions.
        size=(1671,941) if asset=='reviewblink25' else (1672,941)
        assert header[:4]==b'\x89PNG' and struct.unpack('>II',header[16:24])==size,asset
    compare=books['037']['beats']
    assert compare[1]['id']=='035.request' and '擦痕' in compare[1]['branches'][0][1]
    assert '外衣' in compare[1]['branches'][1][0] and '托带' in compare[0]['lines'][5]
    assert '折角' in compare[3]['lines'][4] and '薄册' in compare[8]['lines'][7]
    compare[0].update(sound_on={'5':'tap'})
    compare[3].update(sound_on={'4':'paper'})
    compare[8].update(sound_on={'7':'paper'})
    for label in ('a00','a01','a10','a11'):
        parts=threads['3']['nodes'][label]['beats']
        for k,p in enumerate(parts):
            host=parts[1] if k==1 else parts[0]
            bg,site=host['bg'],host['loc']
            p.update(linkup25=True,bg=bg,loc=site,date='11842.12.30',time='下午',
                     recover_room25=[bg,site,'11842.12.30','下午'])
            if label=='a10' and k>=2:p['corridor_clear25']=True
            if p['type']=='field':
                p.update(exit='结束调阅',ready_message='现场传回的三份记录已齐。可以结束调阅。')
    for name in ['heatgarden25','dyewaste25','seedtransit25','seedopen25','nurseryphoto25','testimony25','testimonyrest25']:
        assert (ROOT/'source/art'/(name+'.png')).is_file()
    for name in ('tugwatch25','tugwatch25speech'):
        assert (ROOT/'source/art'/(name+'.png')).is_file()
    for ch,idx in [('032',2),('036',2),('037',5)]:
        seq=books[ch]['beats']
        seq[idx]['shaft_station25']=True
        for n,row in enumerate(seq):
            if ch=='032':
                hr='拂晓前' if n<6 else '早班'
            elif ch=='036':hr='下午'
            else:hr='上午' if n<8 else '下午'
            site=seq[idx]['loc'] if n==idx else books[ch]['loc']
            bg=books[ch]['bg']
            if ch=='037' and n==11:
                site='深井 · 外窗病床'
                bg='ward'
                hr='傍晚'
                assert len(row['lines'])==6 and '半碗汤' in row['lines'][5]
                for cel in ('soupward25','souplift25','soupsettle25'):
                    assert (ROOT/'source/art'/(cel+'.png')).is_file(),cel
                row.update(at_cot25=True,soup25=True,unpair=[0,1,5],cuts={'5':'soupsettle25'},
                           sound_on={'1':'paper','5':'bowl'})
            if ch=='037' and n!=11:
                row.update(examine37=n)
            if row['type']=='talk' and ch in ['036','037']:
                row.update(unpair=[m for m,line in enumerate(row['lines']) if line.startswith('n|')])
            row.update(bg=bg,loc=site,time=hr,recover_room25=[bg,site,books[ch]['date'],hr])
        if ch=='032':
            delegate(seq[idx],'找出哪份记录来自舷窗，哪份只是导航台的转发')
            seq[0]['unpair']=[0]
            seq[idx].update(exit='对照两次瞭望',ready_message='两班的舷窗记录和旧广播都齐了。听听连慧怎么解释那个绿点。')
        if ch=='036':
            assert '白栩' in seq[1]['lines'][1]
            for m,row in enumerate(seq):row.update(hearing36=True,witness25=m)
            seq[1].update(channel=[[0,0,'tape','b','s'],[1,2,'tape','b','x'],[3,3,'tape','b','s']],
                          clips25={'0':['井侧声明    /    录音回放','断链派广播'],
                                   '1':['井侧声明    /    录音回放','白栩　M-13'],
                                   '3':['站内通知    /    录音回放','本站值守']},unpair=[4,5])
            seq[10].update(cg='testimony25',sound_on={'2':'pencil','5':'paper'},unpair=[0,2,5])
    registry=books['033']
    for i,b in enumerate(registry['beats']):
        bg,site=(b['bg'],b['loc']) if i in (2,5,9) else (registry['bg'],registry['loc'])
        if i==3: bg,site='relay',registry['beats'][2]['loc']
        if i==6: bg,site='office',registry['beats'][5]['loc']
        hr='上午' if i<4 else '午后' if i<9 else '傍晚'
        b.update(bg=bg,loc=site,time=hr,recover_room25=[bg,site,registry['date'],hr])
    table=registry['beats'][2]
    table.update(shaft_station25=True,brief25='核对旧许可是否到期、今天送来哪一份、接班人有没有签收',exit='核对许可',
                 ready_message='三份记录已取齐。把收件外封和里面的许可对一对。')
    for item in table['spots']:
        item['label']={'old':'封存的旧档','current':'绿边外封','gap':'三片存晶'}[item['id']]
    registry['beats'][3].update(brief25='收件日期能证明许可今天仍然有效吗？',dispatch_hold25=True)
    for ch in ('033','034','038'):
        for b in books[ch]['beats']:
            if b['type']=='talk':
                b['unpair']=[k for k,v in enumerate(b['lines']) if v.startswith('n|')]
    # A return is a stored statement viewed at the receiving site. No new
    # recording, signature, or time of receipt is inferred from playback.
    for ch,indexes,person,tag,origin in [
        ('033',(0,2,4,8),'岳申','回件录像','镇岳'),
        ('034',(10,12,15),'岳申','回件录像','镇岳'),
        ('038',(0,),'岳申','会签录像','镇岳'),
        ('038',(4,),'丁雨弦','随件说明','镇岳'),
        ('038',(8,),'门房','站内通话','居务站')]:
        for i in indexes:
            act=books[ch]['beats'][i]
            lines=act.get('lines',[])+[l for p in act.get('spots',[]) for l in p['lines']]
            assert any(v.startswith(person+'|') for v in lines),(ch,i)
            act['deposition25']={person:[origin,tag]}
    farewell=books['038']['beats']
    for i,b in enumerate(farewell):
        date,hr=('11843.01.01','白天') if i<6 else ('11843.01.03','登船前' if i<11 else '登船')
        old=books['038'] if i<4 else farewell[4] if i<6 else farewell[6] if i<11 else farewell[11]
        bg,loc=old['bg'],old['loc']
        b.update(date=date,time=hr,bg=bg,loc=loc,recover_room25=[bg,loc,date,hr])
    for k,title in [('out','发文存根'),('outer','舰上会签联'),('ack','回件簿')]:
        part=next(p for p in farewell[4]['spots'] if p['id']==k)
        part['label']=title
    farewell[4].update(shaft_station25=True,brief25='三处何时各自生效？找出总通告还在等哪一方的回执。')
    assert '白栩' in farewell[11]['lines'][5]
    farewell[11].update(cuts={'3':'underpier25'},sound_on={'3':'step','4':'close22','7':'cloth22'},
                        places={'4':'深井 · 栈桥下层'},clocks25={'4':'离港'})
    for art in ('cavernpier25','underpier25','underbrim25','undershadow25','deedhall25','rescuekey25','rescuekey25speech'):
        assert (ROOT/'source/art'/(art+'.png')).is_file(),art

def channels(books,rare):
    relay_direction(books)
    ship=books['025']['beats']
    assert ship[10]['id']=='delay' and ship[9]['id']=='deskreply' and '规程' in ship[9]['name']
    assert [b['id'] for b in ship[6:10]]==ship[10]['keys']
    # Both applicants are still on the upper station when they run this
    # reconstruction. Their outgoing stamp cannot reveal a remote decision.
    ship[10]['brief25']='09:34 还没有回执。要不要催井底重查？'
    ship[0].update(cue='signal',bg='harbor',loc=books['025']['loc'])
    assert '两只水杯' in ship[1]['lines'][4] and '饼干' in ship[3]['lines'][7]
    ship[1].update(loc='井口三号 · 生活舱',sound_on={'4':'step','8':'tick'},
                   switches={'4':'sleepferry25'},places={'4':'井口三号 · 对门睡舱'},unpair=[4])
    ship[3].update(loc='井口三号 · 餐舱门口',places={'7':'井口三号 · 餐舱内侧'},
                   cuts={'2':'triage25','4':'carelook25','7':'messpair25'},until=5,unpair=[2,5,7],
                   channel=[[1,1,'pa','b','席维珂']],playback25=['井口三号    /    船内广播','席维珂'],
                   sound_on={'1':'signal','3':'scan','5':'step'})
    ship[4].update(loc='井口三号 · 餐舱观察窗')
    ship[11].update(loc='深井 · 井口值班室',cue='tick')
    ship[13].update(bg='relay',loc=ship[2]['loc'],sound_on={'7':'step'})
    ship[14]['playback25']=['私人留言    /    回放','白栩']
    for index,day,when in [(0,9,'候船'),(1,9,'离港'),(2,9,'启航后'),(3,11,'午间'),(4,15,'午间'),
                            (5,22,'上午'),(10,22,'09:34'),(11,22,'午间'),(13,22,'晚间'),(14,22,'夜间')]:
        beat=ship[index]
        beat.update(date=f'11842.12.{day:02d}',time=when)
        if beat['type']=='talk':beat['recover_room25']=[beat['bg'],beat['loc'],beat['date'],when]
    ship[5]['clocks25']={'5':'09:34'}
    ship[10]['clocks25']={'3':'09:50'}
    ship[14]['clocks25']={'1':'22:47'}
    ruling=books["024"]["beats"]
    assert ruling[8]["id"]=="familywalk" and "借书证" in ruling[9]["lines"][0]
    assert "袜子" in ruling[13]["lines"][0] and ruling[13]["cg"]=="sockcorners"
    courts=["望津医事法庭 · 正门引道","望津医事法庭 · 审理席","望津医事法庭 · 三处原档并置",
            "医事法庭 · 冬青院","医事法庭 · 大门台阶","望津 · 白序家"]
    # Retain the legacy action, item and goal keys. Mirrors allow a save
    # from halfway through the hearing to restore today's room and clock.
    for i,(view,clock) in enumerate([(0,"开庭前"),(1,"09:00"),(2,"庭审中"),(2,"庭审中"),(1,"庭审中"),(1,"庭审中"),
                        (1,"休庭"),(1,"10:50"),(1,"散庭后"),(3,"上午"),(3,"上午"),(4,"09:00"),(4,"上午"),(5,"傍晚")]):
        bg=["garden","court","court","garden","garden","kitchen"][view]
        day="11842.12.04" if i<11 else "11842.12.05"
        ruling[i].update(bg=bg,loc=courts[view],date=day,time=clock,recover_room25=[bg,courts[view],day,clock])
    ruling[0].update(cue="tick",sound_on={"4":"bell"},reaction25={"0":"entry","4":"ring"})
    ruling[1].update(reaction25={"0":"eclipse","4":"desk"})
    ruling[2].update(brief25="核对影像、家属拿到的同意书和撤除记录，查清当晚的经过",
                     ready_message="三份记录都核过了。到核证席复原当晚的顺序。")
    assert [s["id"] for s in ruling[2]["spots"]]==["phys","bio","end"] and len(ruling[3]["events"])==6
    ruling[3]["brief25"]="核对签发和采集时刻，复原家属同意撤除的经过"
    ruling[4].update(reaction25={"0":"魏闻章","5":"confirm"})
    ruling[6].update(reaction25={"0":"冯宜采","6":"余崇临"},sound_on={"6":"bell"})
    ruling[7].update(reaction25={"0":"eclipse","7":"余崇临"},cuts={"1":"decreecg"},until=3)
    ruling[9].update(cg="librarypass25",unpair=[0],sound_on={"6":"step"})
    ruling[10].update(reaction25={"0":"j","4":"b"})
    ruling[11].update(reaction25={"0":"gate","6":"芙蕾·瑟恩","8":"appendix","9":"b"})
    ruling[12].update(reaction25={"0":"芙蕾·瑟恩","5":"gate"})
    ruling[13].update(cue="paper",unpair=[0])
    evening=books["023"]["beats"]
    assert evening[4]["id"]=="reclock" and evening[10]["id"]=="020.record"
    assert "先走了" in evening[9]["lines"][3]
    assert "投到" in evening[9]["lines"][4] and "落笔" in evening[9]["lines"][8]
    # The same clock, independently calibrated, can be preserved or returned.
    # Neither the projected values nor the camera consult the rare-route seed.
    for i,cue in {1:"letter",2:"family",3:"spring",4:"seal",5:"limits"}.items():
        evening[i]["registry25"]=cue
    evening[7]["brief25"]="查清 D-9 从哪儿转运，望津收到的记录能不能证明采集地点"
    evening[9].update(cuts={"4":"deskpair25"},unpair=[4],sound_on={"4":"tick","8":"pencil"})
    evening[10]["at_desk25"]=True
    evening[11].update(bg="kitchen",loc="旧港公寓 · 白序家门外",cue="step")
    evening[12].update(bg="kitchen",loc="旧港区 · 白序家",cue="signal",unpair=[0])
    for i,hh in [(0,"03:00"),(1,"下午"),(9,"傍晚"),(11,"晚间"),(12,"23:40")]:
        evening[i]["time"]=hh
    for i in (11,12):
        evening[i]["recover_room25"]=[evening[i]["bg"],evening[i]["loc"]]
    # Direct by source line and stable location, before the route compiler
    # injects callbacks. This also keeps variant field visit order independent.
    hearing=books["021"]["beats"]
    assert "感应条" in hearing[2]["lines"][0] and "纸巾" in hearing[8]["lines"][4]
    hearing[2].update(cg="arbiter25",until=1,sound_on={"0":"tick"})
    hearing[8].update(cuts={"4":"courtesy25"},sound_on={"4":"paper"})
    for idx,cues in {
        0:{0:"room",5:"余崇临"},2:{5:"review"},5:{0:"余崇临",5:"model"},
        6:{0:"j"},8:{0:"俞檀"},10:{0:"余崇临",5:"review"}
    }.items():
        assert all(hearing[idx]["lines"][i].startswith("n|") for i in cues)
        hearing[idx]["reaction25"]={str(i):focus for i,focus in cues.items()}
    hearing[3]["ready_message"]="三份原件已核过。离开阅件席，帮书记员逐句核对听证底稿。"
    # b.goal is part of the 0.22-0.24 save signature.
    hearing[3]["brief25"]="核对当晚的评估、医嘱和排班，看谁用了曦的分数"
    assert {s["id"] for s in hearing[3]["spots"]}=={"model","final","schedule"}
    hearing[5].update(bg="court",loc=books["021"]["loc"])
    for b in hearing[5:11]:
        b["recover_room25"]=["court",books["021"]["loc"]]
    beds=books["022"]["beats"]
    assert beds[8]["id"]=="ward" and beds[9]["type"]==beds[10]["type"]=="talk"
    beds[8]["door_visit"]=True
    beds[3]["reaction25"]={"0":"魏闻章","5":"final","9":"魏闻章"}
    beds[11]["reaction25"]={"0":"berth","3":"peel","5":"door","7":"berth"}
    beds[9].update(bg="ward",loc="中央医疗中心 · 住院接待台",music="lab",cue="signal")
    beds[10].update(bg="ward",loc="中央医疗中心 · 住院结算处")
    for b in beds[9:11]:
        b["recover_room25"]=[b["bg"],b["loc"]]
    # Every document remains separate. The two matches use shared fields
    # without disclosing the confidential name in the observation copy.
    link=beds[6]
    assert [(p["a"],p["b"]) for p in link["pairs"]]==[("held","req"),("held","sponsor")]
    link["brief25"]="查明当晚医院为何拒绝接床，再找出谁为这张床预缴了钱"
    sources={s["id"]:s["note"] for s in beds[1]["spots"]+[beds[4],beds[5]]}
    assert all("604" in sources[k] for k in ("held","sponsor"))
    # A spoken callback happens at the recipient's flat. Apply the same
    # cue to both answers instead of leaving the visitor in the previous set.
    move=books["015"]["beats"][1]
    assert move["id"]=="013.terms" and move["type"]=="echo"
    move.update(bg="kitchen",loc="余家 · 客厅")
    # The link is made at the isolated terminal, not in front of the beds.
    desk=books["016"]["beats"][5]
    assert desk["type"]=="link" and "蒲初" in desk["done"][0]
    desk.update(bg="lab",loc="中央医疗中心 · 临床信息科")
    # Both replies occur in the same stationary pod after breakfast.
    for idx,key in enumerate(("018.familyvoice","017.hearing"),1):
        reply=books["019"]["beats"][idx]
        assert reply["type"]=="echo" and reply["id"]==key
        reply.update(bg="transit",loc="中央医疗中心 · 西门通道")
    # Only put a location back onto specific retimed beats when importing an
    # older save. Other rooms may belong to a route / a temporary excursion.
    for key,spans in {"015":[(1,1)],"016":[(5,5)],"017":[(5,6)],"019":[(1,2)]}.items():
        seq=books[key]["beats"]
        for first,last in spans:
            for beat in seq[first:last+1]:
                beat["recover_room25"]=[seq[first]["bg"],seq[first]["loc"]]
    hearings=json.loads((ROOT/'writing/review25/minutes.json').read_text('utf8'))
    assert (ROOT/'source/art/hearingdesk25.png').is_file()
    for k,minutes in hearings.items():
        for doc in [books[k]]+([rare[k]] if k in rare else []):
            seq=doc["beats"]
            steps=[i for i,b in enumerate(seq) if b["type"]=="sort"]
            assert len(steps)==1,(k,steps)
            i=steps[0]
            evidence={p["id"] for b in seq[:i] for p in ([b] if b["type"]=="get" else b.get("spots",[])) if not p.get("optional")}
            assert len(minutes["sources"])==len(set(minutes["sources"]))==len(minutes["tags"])==3
            assert set(minutes["sources"])<=evidence,(k,evidence)
            assert len(seq[i]["items"])==len(minutes["rows"]) in [5,6]
            assert all(len(line)<=30 and refs and set(refs)<={0,1,2} and decision in (0,1,2) and note
                       for line,refs,decision,note in minutes["rows"])
            seq[i]["minutes"]=minutes
    cues=json.loads((ROOT/'writing/review25/channels.json').read_text('utf8'))
    for k,rows in cues.items():
        for at,first,last,kind,local,remote in rows:
            seq=(rare if k.startswith('r') else books)[k.lstrip('r')]['beats']
            obj=seq[at]
            assert obj['type']=='talk' and 0<=first<=last<len(obj['lines']),(k,at)
            people={a.split('|')[0] for a in obj['lines'][first:last+1]}
            assert remote in people and (local in people or kind=='tape'),(k,at,people)
            assert kind in ('call','video','tape') and local!=remote
            tracks=obj.setdefault('channel',[])
            assert not any(a<=last and first<=b for a,b,*_ in tracks)
            tracks.append([first,last,kind,local,remote])
    print('Channel cues',sum(map(len,cues.values())))
    clocks=json.loads((ROOT/'writing/review25/time.json').read_text('utf8'))
    for key,c in clocks.items():
        for version in [books[key]]+([rare[key]] if key in rare else []):
            entries=[(i,b) for i,b in enumerate(version['beats']) if b.get('type')=='dial']
            if not entries:continue
            assert len(entries)==1
            i,b=entries[0]
            earlier=version['beats'][:i]
            ids={o['id'] for a in earlier for o in ([a] if a['type']=='get' else a.get('spots',[])) if not o.get('optional')}
            assert all(t[3] in ids for t in c['points']),(key,ids,c['points'])
            assert len(c['choices'])==len(c['fault'])==3 and not c['fault'][c['right']]
            numbers=[c['points'][n][0] for n in c['targets']]
            assert len(numbers)==c['pick'] and len(set(numbers))==len(numbers)
            result=numbers[1]-numbers[0] if len(numbers)==2 else numbers[0]+c['diff'][c['right']]-c['ref']
            assert result==b['answer'],(key,result,b['answer'])
            b['chronometry']=c

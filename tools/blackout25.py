"""Wangjin during the blackout. Keep story positions and signed save fields."""
from shore25 import bind,field,move
from pathlib import Path
import json

def install(books,rare,routes,threads,letters,events):
    a=bind('075',books['075'],{0:'傍晚',1:'19:10',3:'19:20',7:'20:00',8:'入夜',13:'夜里',17:'深夜'},'dark25')
    assert len(a)==18 and a[6]['proof']=='load' and a[7]['cg']=='cg_blackharbor'
    a[0].update(clocks25={'2':'19:10'},sound_on={'1':'scan','6':'cloth21'})
    field(a[1],'base rope annual box','绞车底座 断缆 年检单 工具箱',.396,
          '许芮的丈夫被断缆伤了手。先查断口和绞车的四个角，再看船主那张年检单验了什么。','底座有道缝，断口也留了痕。把两样放在一起，能不能确定是谁的责任？')
    a[2].update(brief25='哪两处迹象提示绳子可能偏着吃力？年检单把绞车也验了吗？')
    a[3].update(sound_on={'5':'water','8':'paper'})
    a[6].update(brief25='卢盛说司索签了空钩。找出他的那句证词，用挂钩人签字的原件对照。')
    a[7].update(sound_on={'4':'signal','5':'tick'})
    a[9].update(sound_on={'5':'paper'})
    a[10].update(sound_on={'2':'tick','7':'scan'})
    a[11].update(sound_on={'4':'paper'})
    a[13].update(sound_on={'0':'tick','5':'signal'})
    a[16].update(sound_on={'0':'signal','4':'tick','8':'cloth21'})
    a[17].update(sound_on={'1':'paper','5':'water','7':'cloth21'})

    if 'mail7' in letters:
        rain=letters['mail7']
        assert rain['at']==['075','082','086']
        rain['nodes']['a'].update(bg='homeport',loc='旧港区 · 白序家门口')
        checks=json.loads((Path(__file__).resolve().parents[1]/'writing/review25/blue_loan.json').read_text('utf-8-sig'))
        assert set(checks)==set(rain['nodes'])-{'a'}
        for node,d in checks.items():
            entry=rain['nodes'][node]
            assert len(d['items'])==4 and len(set(d['need']))==len(d['need'])==2
            for j,(x,y,tag,message,fault) in enumerate(d['items']):
                assert .05<=x<=.83 and .19<=y<=.8 and message and tag and ((j in d['need'])==(not fault))
            entry.update(desk25=d)
        rain['nodes']['a00'].update(loc='旧港 · 晾布长架')
        rain['nodes']['a10'].update(loc='水泥巷 · 领物窗')
        rain['nodes']['a01'].update(bg='sailbay25')
        rain['nodes']['a0'].update(bg='stitchroom20')
        rain['nodes']['a1'].update(bg='twinhooks')
        for node in ('a00','a10','a11'):rain['nodes'][node].update(bg='fishcel25')
    a=bind('076',books['076'],{0:'清晨',7:'早班',9:'上午',10:'午后',11:'傍晚',15:'入夜'},'dark25')
    assert len(a)==17 and a[7]['id']=='075.gate' and a[13]['answer']==9
    landing='望津中央医疗中心 · 急诊候诊区'
    station=a[0]['loc']
    move(a[0],'ward',landing)
    a[0].update(places={'4':station},sound_on={'0':'water','3':'step','4':'paper'})
    field(a[1],'med form monitor queue','给药卡 三页告知书 监护仪 号签',.365,
          '十二床家属想请你作见证。看看给药卡和同意书。医生能证明什么？光凭一张号票，又能证明什么？',
          '弄清你能签哪一栏。把你亲眼见到的手续、病情和排队顺序分开。')
    move(a[3],'ward','望津中央医疗中心 · 急诊候诊区')
    a[3].update(sound_on={'0':'tick','4':'paper','8':'step'})
    for i in [4,5,6]:move(a[i],'ward',a[3]['loc'])
    for i in (7,8):move(a[i],'ward','望津中央医疗中心 · 应急药房')
    a[8].update(sound_on={'0':'scan','4':'tick'})
    a[9].update(sound_on={'0':'water','4':'paper'})
    a[10].update(sound_on={'2':'tick','3':'step','6':'paper'})
    field(a[11],'fuel catalog seal','油箱 目录 门封',.263,
          '档案馆要等法院发令才能开门。先在门外查清哪些卷宗怕热、冷机还有多少油，看看等不等得起。',
          '升档通知还没有签发。照现在的油耗，给转运留出半天。')
    a[12].update(sound_on={'0':'paper','2':'step'})
    assert (a[13]['min'],a[13]['max'],a[13]['answer'])==(0,10,9)
    a[13].update(brief25='为冷备间安排转运',reserve25={'tank':100,'rate':10,'high':12})
    a[15].update(sound_on={'0':'step','5':'paper'})
    a[16].update(sound_on={'0':'signal','4':'scan','7':'water'})

    assert events['i71']['before']==8
    for arm,site in {'10':'车载回放','11':'回车台','00':'派工柜','01':'签收窗'}.items():
        rows=events['i71']['branches'][arm]['beats']
        assert [b['type'] for b in rows]==['talk','get','grid' if arm[-1]=='0' else 'overlap','talk']
        for i,b in enumerate(rows):
            loc='医院接驳廊 · '+site
            b.update(bg='ward',loc=loc,dark25=i,ramp25=arm,time='早班',recover_room25=['ward',loc,books['076']['date'],'早班'])
        rows[0].update(cue='step',sound_on={'0':'cloth21','3':'scan' if arm[-1]=='0' else 'paper'})
        rows[3].update(cue='step')

    # The evening sound on the receiver follows a short insert from the walk home.
    line=threads['7']['nodes']['a']['beats']
    assert [b['type'] for b in line]==['talk','field','link','choice']
    for i,b in enumerate(line):
        loc=line[0]['loc'] if i!=1 else b['loc']
        time='稍早 · 傍晚'
        b.update(bg='ward',loc=loc,dark25=i,liner25=True,time=time,recover_room25=['ward',loc,books['076']['date'],time])
    line[0].update(sound_on={'0':'water','6':'cloth21'})
    field(line[1],'vbox vloose vclock','失物台 救援篮 离泊记录',.362,
          '骆麦冬的义肢衬套丢了。先认清装它的灰箱，再看急诊交了什么、闸口放走了什么。',
          '三处都看过了。空篮和灰箱走的是同一条路吗？')
    line[2]['brief25']='骆麦冬没带走的灰箱，下一步该去哪儿找？'
    line[3].update(cue='tick')

    ep=books["077"]
    stairs="望津治安署 · 正门台阶"
    hall="第三殡仪馆 · 一楼接待窗"
    office="望津治安署 · 二楼值班室"
    ep.update(loc=stairs,time="07:00")
    a=bind("077",ep,{0:"07:00",2:"上午",6:"近午",9:"午后",13:"下午",15:"傍晚"},"dark25")
    assert len(a)==16 and a[12]["proof"]=="calls" and a[14]["id"]=="boy"
    a[0].update(places={'4':office},sound_on={'0':'step','4':'step','5':'paper','8':'paper'})
    move(a[1],"office",office)
    field(a[1],"book cache index","出港簿 重印件 核验车",.331,
          "白序记得自己在殡仪馆，重印件却说他去了市政厅。先查港务缺页，再找能去别处核对的记录。",
          "九点四十，谁能证明你在殡仪馆？去问那天当班的人。")
    a[1]['spots'][2]['label']='核验示例'
    basement=a[2]['loc']
    move(a[2],'morgue',hall)
    a[2].update(places={'3':basement},sound_on={'0':'paper','3':'step','7':'cloth21'})
    for i in (6,7,8):move(a[i],'morgue',hall)
    a[6].update(sound_on={'0':'tick','3':'scan','8':'paper'})
    a[7].update(brief25='是谁亲眼看见了白序？把辨认人的线索和环境记录分开。')
    a[8].update(brief25='白序在两处留下了同一时刻的记录。找出这一对。')
    a[9].update(sound_on={'0':'tick','1':'paper','5':'paper'})
    a[12].update(brief25='姚荻确认了什么？对照分院的来电记录，找出她说错的那一句。')
    move(a[13],'office',stairs)
    move(a[14],'office',office)
    a[13].update(places={'7':office},sound_on={'0':'step','7':'scan','9':'cloth21'})
    a[15].update(sound_on={'0':'tick','4':'step','7':'paper','9':'signal'})

    a=bind('078',books['078'],{0:'07:40',5:'午后',9:'下午',11:'傍晚',12:'夜里'},'dark25')
    assert len(a)==13 and a[8]['proof']=='service'
    a[0].update(sound_on={'0':'cloth21','6':'paper'})
    field(a[2],'tag civil map stamp','遗物副联 红角回执 栏目对照 失联牌',.431,
          '关女士的丈夫六号就火化了。孩子怎么会以为昨天还能在码头接他？看看牌子上写了什么，再找填牌的依据。',
          '失联牌的日期和地点抄自红角回执。问问夏帆，重印用的是哪张底表。')
    a[3].update(sound_on={'3':'cloth21'})
    a[4].update(pairglass25='078',brief25='红角回执有两处可疑。上面的日子从哪儿来？关女士到底领了什么？')
    for i,(left,right,clue) in enumerate([('civil','map','courtyard_when'),('tag','civil','courtyard_what')]):
        pair=a[4]['pairs'][i]
        assert (pair['a'],pair['b'])==(left,right)
        pair['finding25']=clue
    a[5].update(sound_on={'0':'tick','5':'paper','6':'tick'})
    a[6].update(brief25='先分出当事人签过的原件，再找后来重印或照抄的。眼下拿不准的留待调查。')
    a[8].update(brief25='夏帆把哪一步当成了办完的手续？出示十一日原窗口的记录。')
    a[9].update(sound_on={'0':'step','3':'paper'})
    a[12].update(sound_on={'0':'step','5':'paper'})

    jobs=routes['078']['options']
    assert [v['policy'] for v in jobs]==['public','partner','local']
    for n,job in enumerate(jobs):
        rows=job['beats']
        for k,row in enumerate(rows):
            origin=rows[min(1,k)]
            row.update(block25=n,dark25=k,bg=origin['bg'],loc=origin['loc'],time='傍晚' if n==2 else '入夜')
        rows[0]['cue']=['bowl','scan','step'][n]
        rows[-1]['cue']=['bowl','step','tick'][n]
    a,b,c=[entry['beats'] for entry in jobs]
    field(a[1],'rpslip rpmark rptab','六笼票夹 换号票 红榜',.416,
          '有人追着常仪要两斤粮。查第六笼三号，谁签了排号，谁签了领粮？',
          '麦湾认得第六笼的票。拿他经手的那一联问问他。')
    a[2]['brief25']='照红榜追粮有依据吗？找出麦湾没法用自己那张存根证实的一句话。'
    field(b[1],'rkstamp rkbag rkclock','南屋验封 北屋交药 校时',.31,
          '杜棠只领到一盒药。先找两张封签，再查那天两边的钟差。',
          '把北屋的时间换成街区时间，看看两次经手之间够不够推车走一趟。')
    b[2]['brief25']='南屋 15:00，北屋 15:12。南屋准，北屋快五分。两次经手实际隔了多久？'
    field(c[1],'rlstep rldoor rlcart','楼梯图 北口留底 南口回单',.391,
          '两座楼梯都有一户叫「三楼右」。核实两户各从哪边上楼，再查米送到了哪边。',
          '把单子放回各自的入口。公用的东西留在灶台。')
    assert b[2]['answer']==7
    b[2]['chronometry']=dict(title='这辆车能从南屋赶到北屋吗？',
        purpose='两处各记了一次。先找出需要校时的那一联。',base=895,span=25,unit='分',pick=1,
        points=[[5,'南屋验封','未交药','rkstamp'],[17,'北屋交药','签收一盒','rkbag']],
        targets=[1],diff=[5,-5,0],ref=5,right=1,
        rule='南屋准，北屋快五分。推车走这一程，最快也要六分钟。',
        question='把交药时间换到南屋的钟上，能得出什么？',
        choices=['加五分。两次经手相隔十七分钟。','减五分。相隔七分钟，同一辆车来得及。','照抄。隔了十二分钟，肯定有两盒药。'],
        fault=['快钟会提前显示较晚的时间。再加五分钟，会把差距拉得更大。','','十二分钟是两张单上的差。即使车来得及，盒数也要看交接记录。'],
        hint='想想哪间药站的时钟偏离了街区报时，先取那里的读数。',
        hint2='北屋显示三点十二时，南屋的钟还没走到三点十二。用校正后的时刻减去验封时间。',
        error='南屋的钟跟街区报时相同。检封单上的时间不用调整。',out='换成南屋时间')
    c[2]['brief25']='先认准两座楼梯，再分回单。两边共用的记录放在公共当班一栏。'

    tower='市档案馆 · 冷备间内门'
    a=bind('079',books['079'],{0:'18:30',4:'18:40',6:'18:50',7:'入夜',11:'夜里',13:'深夜',15:'次晨'},'dark25')
    assert len(a)==16 and a[11]['id']=='carrier' and a[5]['proof']=='temps'
    a[0].update(sound_on={'0':'scan','4':'paper'})
    a[2].update(sound_on={'0':'step','4':'paper','7':'signal'})
    field(a[4],'temps fuel shelf fail','双表读数 交割联 架位图 查档机',.296,
          '新油没到。档案还能等到明早吗？先看两处温度，再核对架位和交接情况。',
          '交班表还按封门时的数填写。找俞师傅问明白，哪一处不能等？')
    a[5]['brief25']='俞师傅把哪一处预计值当成了实测值？出示刚在外廊拿到的记录。'
    a[6].update(brief25='干的先送，沾水的先记位置。来路还没查清的材料，另放一边等核实。',sound_on={'0':'water','4':'paper'})
    for n in range(7,12):move(a[n],'archive',tower)
    a[7].update(sound_on={'0':'step','4':'water'})
    a[10].update(brief25='接箱人在问什么时候轮到他签字。按从开库到交接的顺序，把四步排好。',sound_on={'0':'tick','4':'paper'})
    move(a[12],'archive','市档案馆 · 副门门岗')
    a[12].update(sound_on={'0':'step','4':'cloth21'})
    a[13].update(sound_on={'0':'step','4':'cloth21','5':'paper'})
    a[14].update(sound_on={'0':'step','6':'paper'})
    a[15].update(sound_on={'0':'scan','3':'paper'})
    assert events['i72']['before']==13
    for key,branch in events['i72']['branches'].items():
        rows=branch['beats']
        site=rows[0]['loc']
        for n,row in enumerate(rows):
            row.update(dark25=n,cart25=key,bg='archive',loc=site,time='夜里',recover_room25=['archive',site,books['079']['date'],'夜里'])
        rows[0].update(cue='step')
        rows[2].update(brief25={'00':'在有压痕的格子上落签，查末排乙位有没有用过。','01':'对齐原先五道夹痕，找出新添的两处水迹。',
                                  '10':'按两边报的数复原磁扣位置。中层左扣用过吗？','11':'对齐旧压花，找出外套上新添的两处水迹。'}[key])
        rows[3].update(cue='cloth21')

    a=bind('080',books['080'],{0:'正午',3:'午后',6:'下午',13:'傍晚'},'dark25')
    assert len(a)==14 and a[5]['proof']=='parts' and a[10]['id']=='insurance'
    for n in range(6):move(a[n],'yard',a[1]['loc'])
    a[0].update(sound_on={'0':'water','4':'paper','7':'cloth21'})
    field(a[1],'weld meter plate claim','检修工票 四角读数 探伤片柜 拒付通知',.315,
          '船主等着放船，许芮等着赔款。先查补焊后验了什么，再看看谁在回执上签过字。',
          '许芮去调病区记录。趁这个工夫，看看船主的放船申请能不能签。')
    a[2].update(brief25='先核对厂里的探伤记录，再找一份能说明船上还有隐患的实测记录。',sound_on={'4':'step'})
    a[3].update(sound_on={'0':'scan','5':'scan','9':'paper'})
    a[5].update(brief25='找出沈湄把检验范围说大了的那句。哪张单子能查到当时放上拍摄架的东西？')
    a[6].update(sound_on={'0':'step','3':'paper'})
    a[9].update(brief25='回执写着七月十四日 13:06。先把这个数换成病区时间，再看许芮赶不赶得及。')
    a[11].update(sound_on={'0':'step','5':'cloth21','6':'scan'})
    a[12].update(sound_on={'0':'step','6':'scan','8':'cloth21'})
    a[13].update(sound_on={'0':'paper','3':'tick','5':'step'})

    for arm in ['a0','a1']:
        line=threads['7']['nodes'][arm]['beats']
        road=arm=='a0'
        assert [part['type'] for part in line]==['talk','field','path' if road else 'trace','choice']
        loc=line[0]['loc']
        for i,row in enumerate(line):
            if i==1:loc=row['loc']
            row.update(loc=loc,bg=line[0]['bg'],time='傍晚',dark25=i,carrier25=arm,recover_room25=[line[0]['bg'],loc,books['080']['date'],'傍晚'])
        line[0].update(sound_on={'0':'water' if road else 'signal','4':'scan' if road else 'cloth21'})
        if road:
            field(line[1],'vdepart vcold vmap','医点出闸签 冷槽签收条 通行图',.347,
                  '灰箱可能搭了一趟货车。先核对发车和收货的交接号，只有同一架货的两张签才能放在一起算。','六十三号走了多久？看看它来不来得及经过磅房。')
            line[2].update(brief25='冷槽五点十一就收了货。那趟车经过磅房了吗？')
        else:
            field(line[1],'vrough vlisten vwork','机务台 风棚收音膜 号筒工单',.417,
                  '韩师傅记得灰箱运走时听见车轮和号筒。查两处录音，再看那天号筒朝哪边。','两边时钟有偏差。找一段两头都能听见的声音来对时。')
            line[2].update(brief25='移动风棚录音，让短铃、车轮和挡板的回声先后对齐。',labels=['机务台原声','风棚收音'])
            assert line[2]['shape']==[0,1,5,2,0,3,6,2,1,0,4,2,1,0] and line[2]['offset']==-3
        line[2].update(sound_on={'3':'signal'})

    ep=books['081']
    a=bind('081',ep,{0:'清晨',2:'上午',11:'中午',14:'午后',16:'下午'},'dark25')
    assert len(a)==17 and a[12]['proof']=='form' and a[15]['id']=='alias'
    a[0].update(sound_on={'0':'cloth21','4':'bell','8':'paper'})
    a[1].update(sound_on={'0':'tick','4':'cloth21','6':'paper','8':'step'})
    field(a[2],'ink form lens ticket','签条 领取联 实到簿 派工腕带',.394,
          '郝临认了在墨铺冒名。要查他有没有替白序领过许可，去对一对窗口的照片、实到簿和腕带的派工号。',
          '预约和实到差了两分钟。再问桑达和范伯，五号那天，两面钟各差多少。')
    a[3].update(sound_on={'0':'step','4':'paper','5':'cloth21','8':'step'})
    a[11].update(brief25='校准两地时钟，查清白序有没有时间从一处赶到另一处。',sound_on={'0':'scan','4':'paper'})
    a[12].update(brief25='郝临认了墨铺的签字。哪一份窗口原件能反驳他对领证那天的说法？',sound_on={'0':'paper'})
    a[13].update(brief25='领证是从哪儿派的活？再查窗口有没有核过来人的身份锚。',sound_on={'2':'paper'})
    a[14].update(sound_on={'0':'step','6':'cloth21','10':'paper'})
    a[16].update(sound_on={'0':'tick','3':'scan','7':'cloth21'})

    a=bind('082',books['082'],{0:'上午',2:'午前',5:'午后',7:'下午',9:'傍晚'},'dark25')
    assert len(a)==13 and a[11]['id']=='transfer' and a[8]['id']=='sourcepath'
    a[1].update(walker25='j')
    for ch,points in [('090',[1]),('090a',[1,4])]:
        for ep in (books[ch],rare[ch]):
            for k in points:
                row=ep['beats'][k]
                assert row['type']=='field' and any(q.startswith("x|") for o in row['spots'] for q in o.get("lines",[]))
                row.update(walker25='x')
    for ep in [books['098'],rare['098']]:
        assert ep['beats'][1]['type']=='field'
        ep['beats'][1]['walker25']='j'
    a[0].update(sound_on={'0':'scan','4':'paper','8':'tick'})
    field(a[1],'old receipt raw route','收发联 换班牌 港南收音匣 转运账',.285,
          '昨天那张派工票上缺了半个号。看收发联和换班牌，查清这个号给谁用。再替白序找一份独立录音。',
          '找到港南那份原声了。请程钊核对台名，问问三张截图各从哪儿来。')
    a[2].update(sound_on={'0':'bell','4':'scan','7':'south25'})
    a[4].update(brief25='鹿声稿子里写了三个台。把每份原件同它能证明的事配起来，再看标题该不该改。')
    a[5].update(brief25='从深井的旧工位查到望津的值班牌，再找出哪个岗给三号窗派过活。',sound_on={'3':'step'})
    a[6].update(sound_on={'0':'step','4':'paper'})
    for k in (7,8):move(a[k],'relay','望津 · 中继塔楼下寄存台')
    a[7].update(sound_on={'0':'scan','6':'cloth21'})
    a[9].update(sound_on={'0':'step','3':'tick','10':'tick','14':'paper'})
    a[10].update(sound_on={'0':'bell','3':'paper','7':'paper'})
    a[12].update(sound_on={'0':'paper','3':'cloth21','4':'tick'})

    for branch in (False,True):
        room=rare["083"] if branch else books["083"]
        a=bind('083',room,{0:'上午',3:'近午',4:'午后',7:'下午',len(room['beats'])-1:'傍晚'},'dark25')
        assert len(a)==12-int(branch) and a[8-int(branch)]['id']=='scope' and a[6]['answer']==1
        for j,row in enumerate(a):row['desk83']=j+int(branch and j>=7)
        a[0].update(sound_on={'0':'step','4':'scan','8':'paper'})
        field(a[1],'grain search stamp status','目录台纸 合并目录 旧登记联 回收签',.278,
              '补发的许可上印着白序小时候的记录。用侧光看哪层在先，再查调表时带进了哪些旧栏。',
              '看清的字、能调的原件、现在还答不了的问题，分开写。别把半个姓当成全名。')
        a[2].update(sound_on={'3':'paper'})
        a[3].update(brief25='先查补发时为什么会带出旧记录，再看那条「待执行」到今天还算不算数。',sound_on={'0':'paper','4':'scan','7':'paper'})
        a[4].update(sound_on={'0':'step','3':'scan','8':'paper'})
        if not branch:
            a[7].update(sound_on={'4':'cloth21','9':'bell'})
        a[-3].update(sound_on={'0':'paper','5':'cloth21'})
        a[-2].update(cue='stamp' if branch else 'paper',filing83=branch)
        a[-1].update(sound_on={'0':'step','1':'signal','4':'paper','8':'water'})
    assert events['i73']['before']==4 and events['i73']['before_rare']==4

    for key,branch in events['i73']['branches'].items():
        rows=branch['beats']
        site=rows[0]['loc']
        for n,row in enumerate(rows):
            row.update(dark25=n,relief25=key,bg=rows[0]['bg'],loc=site,time='午休',recover_room25=[rows[0]['bg'],site,books['083']['date'],'午休'])
        rows[0].update(cue='step',sound_on={'3':'scan' if key in ('00','10') else 'paper'})
        rows[-2].update(brief25={
            '00':'四号柜的臂拐有没有交回？留意交班的时间和完整柜号。',
            '01':'两张影像里，先找出油布夹原有的五处压痕。哪两处油点不在原来的位置？',
            '10':'取出手套，夹片才会弯。根据横竖两组读数，把留下夹痕的格子标出来。',
            '11':'这五联分别怎么记？'
        }[key])
        if key=='11':
            row=rows[-2]
            assert row['type']=='dial' and row['answer']==12
            row['cash25']=[
                ['北站 17','10:12','11:26',4],
                ['南站 17','10:41','10:41',4],
                ['','','09:30',9],
                ['北站 21','11:04','11:04',4],
                ['北站 17','10:12','10:12',4]]
        rows[-1].update(cue='cloth21')

    # The film controller is an emulator. An opening in a digit is recoverable,
    # a strip of missing emulsion is not. Keep plates in sync after reloading.
    room=books['084']
    a=bind('084',room,{0:'开馆',3:'上午',4:'午前',6:'午后',10:'下午',13:'闭馆前'},'dark25')
    assert len(a)==14 and a[8]['id']=='access' and a[11]['id']=='visit'
    for k in range(6,10):move(a[k],a[3]['bg'],a[3]['loc'])
    for k in range(10,13):move(a[k],'street','三号楼 · 临时住户门前')
    move(a[13],room['bg'],room['loc'])
    a[0].update(sound_on={'0':'step','4':'cloth21','7':'scan'})
    a[1].update(sound_on={'0':'tick','6':'paper','8':'scan'})
    field(a[3],'film reading draw pair','潮损底片 读头校验 竣工图 旧拓印',.303,
          '申请写五号梯，读头却报了 6。先用有标准答案的测试票验读头，再查楼梯究竟建成了几座。',
          '去三号楼。问问梁师傅，改造前的住户从哪儿上楼。')
    field(a[4],'stair arrival actual lines chat','墙脚铭牌 搬摊收条 电子锁 旧孔 晾衣夹',.249,
          '新旧两处都写着 5。对照墙角和门上方的牌子，找出改造前的入口。再看谁有权打开今天的门。',
          '旧号、收条、现在的开锁记录，各能证明什么？')
    a[5].update(brief25='梁师傅的收条能不能证明整户都搬了？逐件核实。',sound_on={'3':'tick'})
    a[6].update(brief25='带上校读结果、竣工图和邻居的拓印，判断原登记究竟在哪一座楼梯。',sound_on={'0':'scan'})
    a[7].update(brief25='让人能核对旧址，同时保护女儿的去向。没有读出来的地方怎么办？',sound_on={'0':'paper','5':'scan'})
    a[9].update(sound_on={'0':'step','5':'paper','7':'tick'})
    a[10].update(sound_on={'0':'step','4':'tick','8':'scan'})
    a[12].update(brief25='旧住户想找回一张作业纸。谁能开门，谁能认领，还有哪一步得两人在场？',sound_on={'0':'tick','3':'scan'})
    a[13].update(sound_on={'0':'step','4':'paper','8':'cloth21'})
    jobs=routes['084']['options']
    assert [v['policy'] for v in jobs]==['public','partner','local']
    for n,job in enumerate(jobs):
        for k,row in enumerate(job['beats']):
            origin=job['beats'][min(1,k)]
            row.update(family25=n,dark25=k,bg=origin['bg'],loc=origin['loc'],time='闭馆前')
        job['beats'][0]['cue']=['paper','scan','cloth21'][n]
        job['beats'][-1]['cue']=['cloth21','tick','step'][n]
    a,b,c=[v['beats'] for v in jobs]
    field(a[1],'rpbk rphas rpsale','银字童书 实收册 出库单',.347,
          '十本书都进过库。馆里要把它们整批处理，先查每一本入库时，书主同意了什么。',
          '拿记录去问出库员。他见过十本书，见过十份捐书手续吗？')
    a[2]['brief25']='出库员认得两捆书。哪份记录能核对他报的捐书数？'
    field(b[1],'rkplate rkmeas rkglue','原版 实测图 整理标签',.361,
          '两张印图用的年份不同。谁去过堤上？看堤尾和备用桥的位置，再看日期写在哪儿。',
          '哪一次改了堤，哪一次只改了标签？')
    b[2]['brief25']='把印图和实测记录分开。印图贴了新的年份，就能说明第二年堤尾还在原处吗？'
    field(c[1],'rlthread rlcloth rllamp','浅蓝卷 深灰卷 借还联',.395,
          '乐戎被催着签奶奶的名字。先听他们讲怎么补针、换针，再核对智核抄进目录的两行字。',
          '给祖孙俩各找回一本练习册，再把抄错的两行交给柜上。')
    c[2]['brief25']='两本样册各有一处改动。根据留下的针脚和记号，判断谁用过哪一本。'

    # 085 The reel and crane have independent clocks.
    for branch in (False,True):
        room=rare['085'] if branch else books['085']
        a=bind('085',room,{0:'入夜',4:'夜间',len(room['beats'])-2:'深夜'},'dark25')
        assert len(a)==13+int(branch) and a[7]['proof']=='wide' and a[-3]['id']=='guards'
        for k,row in enumerate(a):
            row.update(pier25=13 if branch and k==10 else k-int(branch and k>10))
        a[0].update(sound_on={'0':'water','3':'cloth21','4':'scan','8':'paper'})
        a[1].update(sound_on={'0':'step','5':'scan','7':'water'})
        field(a[3],'bank dock plan cargo','收线盘 吊机存根 处置单 空箱交接牌',.233,
              '先核对九号晚上的两份记录，看看该查哪条航线。今晚要拦下的三箱原件，能从栈桥上找到下落吗？',
              '拿上四样东西。把九号夜里的时刻对起来，再替赶往库房的人查出架号。')
        a[4].update(pairglass25='085',brief25='哪两份能对照时间，哪两份能核对库位？分别找出对应的两栏。',sound_on={'2':'paper','4':'signal'})
        for pair,ids,finding in zip(a[4]['pairs'],['bank dock','plan cargo'],['pier_time','pier_crates'],strict=True):
            assert [pair['a'],pair['b']]==ids.split()
            pair.update(finding25=finding)
        a[7].update(brief25='郝班说清库的手续办完了。找出他的原话，出示盖过章的那一页。',sound_on={'2':'tick'})
        a[8].update(brief25='库位核实后才能带齐两份处置单。接手的人到场，才有当地时间可记。怎么安排？',sound_on={'0':'scan','4':'water','8':'step'})
        if branch:a[10].update(sound_on={'0':'step','3':'paper','6':'tick'})
        move(a[-2],'lab','望津分院 · 应急收件窗')
        a[-2].update(sound_on={'0':'signal','3':'step','6':'cloth21'})
        a[-1].update(sound_on={'0':'paper','2':'tick','5':'step','8':'signal'})

    # 085: closing the missing-liner case. Before the meeting, never a
    # night-time detour while a rescue is in progress. Preserve event ids.
    for arm in ['00','01','10','11']:
        line=threads['7']['nodes']['a'+arm]['beats']
        assert [part['type'] for part in line]==['talk','field',{'00':'cross','01':'order','10':'cross','11':'match'}[arm],'talk']
        for i,row in enumerate(line):
            origin=line[0 if i==0 else 1]
            room,loc=origin['bg'],origin['loc']
            time='稍早 · 入夜'
            row.update(bg=room,loc=loc,dark25=i,bag25=arm,time=time,recover_room25=[room,loc,books['085']['date'],time])
        line[0].update(sound_on={'0':'step','3':'scan','4':'cloth21'})
        line[3].update(cue='cloth21',sound_on={'0':'paper'})
        if arm=='00':
            field(line[1],'vfold vcarry vlog','右下角 领运单 入库签',.328,
                  '骆麦冬只许当众看外观。把补缝和失物照对一对，再查丘师傅搬的是什么，谁同意把它改成公用。',
                  '运输签名在哪一栏？拿上升降口的单子，去问丘师傅。')
            line[2].update(brief25='丘余舟见过物主同意改作公用吗？对照升降口的原单，指出证词里不实的那一句。')
        elif arm=='01':
            field(line[1],'vident vfract vpermit','补线 扫描台 暂存回单',.31,
                  '骆麦冬认出了箱子，衬套的卡口却有一道豁。查清损伤，再看他愿意把东西留到什么时候。',
                  '别急着在提货栏签字。按他的意思，把箱子留在能上锁的地方。')
            line[2].update(brief25='怎么登记，才能让骆麦冬明早拿着自己的回单找到灰箱？')
        elif arm=='10':
            field(line[1],'vslit vschool vtime','右箱封口 学校领用单 左箱新扣',.489,
                  '两只箱子的号码对不上。看看锁扣和补缝，学校究竟领走了什么？',
                  '换过盖，只能解释箱号。轮到西口班工说明当时交出去的东西了。')
            line[2].update(brief25='哪一份原件上有于榕的签字？看看上面领了几件衬套。')
        else:
            field(line[1],'vfilled vistore vworker','借具试用 封存袋 排班单',.473,
                  '骆麦冬明早想回去上班。先弄清哪一件能用、能走多远，再查明天排了多久的活。',
                  '借具要复检，受潮的原件还在这里。把班次和先前的损失分开处理。')
            line[2].update(brief25='分别找出能决定借期、原件保管、排班和运输赔偿的人。')

    # 086. No resurrection. The second route branched at the pier;
    # the courier never carried the later meeting point.
    for rare_path in (False,True):
        room=(rare if rare_path else books)['086']
        clocks={0:'凌晨',2:'夜里',3:'天亮前',6:'清晨'} if rare_path else {0:'凌晨',2:'天亮前',6:'天亮前',11:'破晓',12:'清晨'}
        clocks[2]='凌晨'
        a=bind('086',room,clocks,'dark25')
        assert a[1]['id']=='085.guards' and a[-2]['id']=='loss'
        for row in a:row.update(rescue25=rare_path)
        a[0].update(sound_on={'0':'bell','2':'paper','5':'cloth21','7':'signal' if rare_path else 'water'})
        if rare_path:
            assert len(a)==7 and a[4]['type']=='link'
            field(a[2],'meet seal exit joint','改址旧联 护送两联 通行记录 法院签收',.371,
                  '旧东栏出了事，冷井也封了。核对护送员第二次签字的地点、引路员的回报，再看哪份会签真的送到了。',
                  '有人改走了副门。拿上回单，去医务点当面确认。')
            a[3].update(sound_on={'0':'step','3':'cloth21','5':'cloth21','7':'step'})
            a[4].update(brief25='先查改址和护送，再查总机停转后，哪两处仍能接手。',sound_on={'0':'cloth21','3':'paper'})
            a[6].update(sound_on={'0':'step','3':'paper','6':'tick'})
        else:
            assert len(a)==15 and a[9]['proof']=='notice' and [j[1] for j in a[5]['items']]==[0,2,1,0,2,1]
            a[2].update(sound_on={'0':'step','5':'cloth21','8':'paper'})
            a[5].update(teachers25=True,sound_on={'2':'step'})
            a[6].update(sound_on={'0':'signal','5':'cloth21','7':'paper'})
            field(a[7],'notice register audit admit','签收卡 接返簿 退回联 白栩供述',.442,
                  '鹿声换了地点，芙蕾进了深门，两人都没能回来。分开查这两处的记录，再核对白栩承认了哪两件事。',
                  '派送存根在手里了。找到卢桃，问他拿到的是哪一版地址。')
            a[9].update(brief25='卢桃在米铺送件。哪张原件能查到他签领的那一联？',sound_on={'0':'paper'})
            a[10].update(brief25='白栩签名认了两件事。每件都要找另一份记录来核实。',sound_on={'0':'paper','4':'cloth21'})
            a[11].update(sound_on={'0':'step','6':'cloth21','8':'paper'})
            a[12].update(sound_on={'0':'tick','5':'cloth21'})
            a[14].update(cue='wind',sound_on={'1':'paper','3':'tick'})

    # A comparison at dawn: a single camera exposure, three prints.
    for rare_path in (False,True):
        ep=(rare if rare_path else books)['087']
        line=bind('087',ep,{0:'破晓',1:'日出',8:'清晨'} if rare_path else {0:'破晓',5:'日出',12:'清晨'},'dark25')
        seq=[0,5,8,9,10,11,13,16,15] if rare_path else list(range(16))
        assert len(seq)==len(line)
        blocks=dict(zip(seq,line))
        for k,b in blocks.items():b['hall25']=k
        assert blocks[15].get('cg')=='cg_firstrecord'
        blocks[0].update(sound_on={'0':'cloth21','5':'paper','8':'paper'})
        field(blocks[5],'tape desk other copies','核封表 家属笔录 领证照片 三联空册',.471,
              '一张许可上写着白序。把市政厅留的照片跟殡仪馆的原件对一对，再看哪些内容可以贴到门口。',
              '关女士在馆里见过白序。再对照照片和窗口的经办记录。' if not rare_path else '两份记录都在。先试着写一张能让当事人回来核对的告示。')
        blocks[8].update(prints25=True,question25='哪几句可以写进第一份记录？照片能翻面，试着对一对底片号。',
            sound_on={'2':'paper','4':'step'},
            why25=['核对校时后的两个范围。三分钟，够从三号窗走到馆里吗？','签了领证联的人，递交申请时也在场吗？','把郝临的脸与领证联上的署名对一对。','窗口能拍到来人，能拍到派他来的人吗？','翻回三联空册，看看当事人手里能留哪一联。','逐张翻过来看看。同一张底片能印几次？'])
        blocks[13].update(sound_on={'0':'step','2':'cloth21'})
        blocks[15].update(sound_on={'0':'wind','3':'paper','6':'tick'})
        if not rare_path:
            blocks[1].update(sound_on={'0':'step','4':'paper'})
            blocks[4].update(question25='妈妈进了东门，这就能证明卡是假的吗？把每份材料和它能证明的事配上。',
                sound_on={'2':'tick'},why25=['门岗签的是那一次放行。','三张纸引的报错号有几个？','那天带病人排队时，谁也在场？','背得出号码，能代替当场核验吗？'])
            blocks[6].update(sound_on={'0':'paper','4':'tick','7':'paper'})
            blocks[7].update(brief25='看清三号窗前那张脸，再查桑达签过字的领证联。')
            blocks[12].update(sound_on={'0':'step','4':'paper'})
            blocks[14].update(sound_on={'0':'step','4':'cloth21'})


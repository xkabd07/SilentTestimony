"""Bind the parliamentary case to stable source beats and physical room addresses."""
from pathlib import Path
import struct

ART=Path(__file__).resolve().parents[1]/'source/art'
def commission(books,rare):
    for name in ('verdictbay25','northroad25','nightseal25'):
        with (ART/(name+'.png')).open('rb') as f:
            w,h=struct.unpack('>II',f.read(24)[16:24])
        assert abs(w-1860)<=2 and abs(h-846)<=2,(name,w,h)
    for name in ('relayvote25','ballotdoor25','nightbooth25','huainight25','nightticket25','nightroll25','fleetdesk25','fleetout25','quorumbay25','tideshelf25','proxyvault25','rollporch25','northforum25','westrail25','clerkbay25'):
        with (ART/(name+'.png')).open('rb') as f:
            w,h=struct.unpack('>II',f.read(24)[16:24])
        assert abs(w-1860)<=2 and abs(h-846)<=2,(name,w,h)
    def stage(n,periods):
        chapter=books[n]
        bg,loc=chapter['bg'],chapter['loc']
        beats=chapter['beats']
        for idx,b in enumerate(beats):
            if idx in periods:clock=periods[idx]
            bg,loc=b.get('bg',bg),b.get('loc',loc)
            b.update(bg=bg,loc=loc,time=clock,huai25=idx,
                     recover_room25=[bg,loc,chapter['date'],clock])
            if b['type']=='talk':
                b['unpair']=[j for j,line in enumerate(b['lines']) if line.startswith(('n|','s|'))]
        return beats
    arrival=stage('039',{0:'清晨',1:'上午',8:'下午',11:'傍晚',12:'夜间'})
    hearing=stage('040',{0:'09:00',1:'上午',3:'午后',7:'下午',15:'傍晚'})
    assert len(arrival)==13 and len(hearing)==16
    assert '护肩' in arrival[11]['lines'][5] and '第七盏' in arrival[12]['lines'][9]
    arrival[0].update(loc='槐安 · 下降中的接驳舱')
    arrival[0]['recover_room25'][1]=arrival[0]['loc']
    # Start in the gap between machines. Do not hide a critical maintenance
    # label with the actor at rest, or relocate the player when restoring.
    hearing[3]['entry_x25']=.437
    hearing[8]['entry_x25']=.487
    books['041']['date']='11843.01.29 · 槐安标准时'
    press=stage('041',{0:'入夜',2:'夜间',8:'夜间'})
    assert len(press)==13 and press[10]['proof']=='blank'
    assert '缺口' in press[5]['lines'][3] and press[6]['id']=='actual'
    assert press[4]['lines'][2].startswith('邓渠|') and press[8]['lines'][2].startswith('邓渠|')
    press[5].update(rim25=3,sound_on={'2':'paper','4':'scan'})
    press[2]['entry_x25']=.451
    press[9]['entry_x25']=.338
    press[4]['channel']=[[1,10,'video','b','邓渠']]
    press[8]['channel']=[[1,4,'video','j','邓渠']]
    press[10]['deposition25']={'邓渠':['农业带候车室','现场连线','同一通话    ·    补签笔录']}
    office=stage('042',{0:'清晨',4:'上午',7:'下午',10:'傍晚',11:'00:00',12:'凌晨',13:'早晨'})
    assert len(office)==14 and office[10]['id']==office[12]['id']=='watch'
    assert '就职书' in office[2]['pairs'][2][0] and '离库' in office[6]['done'][3]
    for i,b in enumerate(office):
        b['date']='11843.0'+('1.31' if i<11 else '2.01')+' · 槐安标准时'
        if i>=11:b.update(bg='office',loc=books['042']['loc'])
        if i in (11,12):b['watch_room25']=['relay','槐安 · 边区保障站中车台']
        b['recover_room25']=[b['bg'],b['loc'],b['date'],b['time']]
    office[5]['entry_x25']=.354
    office[11].update(sound_on={'1':'signal'})
    data=stage('043',{0:'早晨',4:'上午'})
    court=stage('044',{0:'上午',4:'休庭',7:'复庭',10:'傍晚'})
    assert data[3]['lines'][1].startswith('s|') and '签章' in data[3]['lines'][1]
    assert court[3]['proof']=='ruling' and court[8]['id']=='043.listen'
    data[1]['entry_x25']=.48
    data[5]['entry_x25']=.598
    data[3]['sound_on']={'0':'scan'}
    data[10].update(bg='lab',loc=data[1]['loc'],switches={'1':'street'},places={'1':'槐安 · 第一数据中心外'},
                    recover_room25=['lab',data[1]['loc'],books['043']['date'],'上午'])
    for i in (7,8,9):
        data[i].update(bg='lab',loc=data[1]['loc'],recover_room25=['lab',data[1]['loc'],data[i]['recover_room25'][2],'上午'])
    for i in (7,8,9):
        court[i].update(bg='court',loc=books['044']['loc'],recover_room25=['court',books['044']['loc'],books['044']['date'],'复庭'])
    def cut(chapter,beat,bg,loc):
        beat.update(bg=bg,loc=loc,recover_room25=[bg,loc,books[chapter]['date'],beat['time']])
    proxy=stage('045',{0:'早晨',1:'上午',5:'午后',8:'下午',13:'傍晚'})
    assert len(proxy)==14 and proxy[4]['proof']=='badges' and '次日' in proxy[6]['pairs'][0]['result']
    assert '入账' in proxy[1]['spots'][0]['note'] and 'SH-1122-1431-07' in proxy[1]['spots'][2]['note']
    up=books['045']['loc']
    lower='槐安 · 名册厅门廊'
    inn=proxy[13]['loc']
    for i in (0,8,9,10,11,12,13):cut('045',proxy[i],'hall',lower)
    for i in (5,6,7):cut('045',proxy[i],'hall',up)
    assert '请坐' in proxy[0]['lines'][6] and '旅社' in proxy[13]['lines'][4]
    proxy[0].update(places={'6':up},sound_on={'1':'wind','6':'paper'})
    proxy[1]['entry_x25']=.404
    proxy[2].update(sound_on={'0':'step','5':'scan'})
    proxy[3]['entry_x25']=.417
    proxy[13].update(switches={'4':'ward'},places={'4':inn},clocks25={'4':'入夜'},sound_on={'4':'water','8':'tick'})
    garden=stage('046',{0:'10:00',2:'10:52',3:'10:53',4:'10:54',5:'11:02',6:'上午',8:'正午',10:'下午',11:'傍晚'})
    assert len(garden)==12 and garden[4]['type']=='match'
    assert [v[0] for v in garden[4]['pairs']]==['护理椅队','步行家属','维护班','载碑平车']
    assert '南面台阶检修' in garden[3]['spots'][0]['note'] and '未验收' in garden[8]['spots'][0]['note']
    garden[3]['entry_x25']=.392
    garden[8]['entry_x25']=.421
    for i in (8,9):cut('046',garden[i],'garden','槐安 · 长明园西坡扶手')
    for i in (10,11):cut('046',garden[i],'hall',garden[6]['loc'])
    garden[4]['crossing25']=dict(
        width=[104,76,66,145],arrival=[58,54,54,54],
        gate=['西坡','南阶','西坡','北门'],start=[58,54,54,56],limit=[70,80,70,180],
        recovery=60,duration=4,ambulance=60)
    garden[4]['clocks25']={'0':'10:58','1':'11:00','2':'11:02'}
    garden[2]['sound_on']={'0':'knock','4':'scan'}
    claims=stage('047',{0:'上午',2:'午前',3:'午后',7:'下午',9:'傍晚'})
    charter=stage('048',{0:'上午',2:'中午',5:'午后',9:'下午',10:'15:30'})
    assert len(claims)==10 and claims[4]['proof']=='steward' and '委托码' in claims[2]['spots'][2]['note']
    assert len(charter)==11 and charter[4]['answer']==(2*217+2)//3 and '接任就职书收妥' in charter[1]['spots'][0]['note']
    claims[0].update(sound_on={'1':'tick','6':'paper'})
    claims[2]['entry_x25']=.391
    claims[3]['sound_on']={'4':'scan'}
    claims[6]['brief25']='核对代理资格、付款授权和欠费追偿'
    claims[7].update(channel=[[1,1,'text','b','冉拂']],sound_on={'0':'signal'})
    claims[9].update(sound_on={'0':'tick','3':'catch22'})
    charter[1]['entry_x25']=.337
    charter[2]['brief25']='旧章为什么还在用？谁能收回，谁来接班？'
    charter[4].update(min=0,quorum25=[217,2,3],brief25='试排赞成席位，找出能通过的最少票数')
    charter[6]['entry_x25']=.557
    charter[9].update(clocks25={'8':'15:30'},sound_on={'5':'scan','8':'tick'})
    sitting=stage('049',{0:'上午',1:'午前',3:'正午',7:'午后',10:'下午',15:'傍晚',16:'入夜'})
    assert len(sitting)==17 and sitting[5]['id']=='vote' and sitting[9]['proof']=='objection'
    assert [x['id'] for x in sitting[1]['spots']]==['pool','roles','wire','board']
    assert '赞成' in sitting[3]['lines'][3] and '赞成' in sitting[4]['note']
    sitting[0].update(sound_on={'1':'scan','7':'bell'})
    sitting[1]['entry_x25']=.472
    sitting[2]['brief25']='哪些委托能投票，哪些款项还拦得住？'
    for idx in range(3,7):cut('049',sitting[idx],'hall',books['049']['loc'])
    sitting[3].update(sound_on={'0':'step','3':'paper'})
    sitting[5].update(brief25='核对席位与委托，复核本轮赞成票',registry25vote=True,sound_on={'3':'tick'})
    sitting[13]['entry_x25']=.402
    for idx in (12,14,15):cut('049',sitting[idx],'hall',sitting[12]['loc'])
    cut('049',sitting[16],'hall','槐安 · 名册厅二楼侧窗')
    closing=stage('050',{0:'清晨',2:'上午',5:'午前',6:'午后',8:'下午',9:'傍晚',14:'入夜'})
    assert len(closing)==15 and closing[11]['answer']==2 and closing[14]['bg']=='orbit'
    assert '签章' in sitting[0]['lines'][2] and '签收格' in closing[2]['spots'][3]['lines'][0]
    closing[2].update(entry_x25=.506,privacy25=True,
                     brief25='左边看两份公示。右边凭许可进限阅席，查首站回执和报名表。',
                     ready_message='名字是怎么填上去的？在限阅席分清原票、授权和待查的事项。')
    for spot,title in zip(closing[2]['spots'],['效力裁定','临时修订令','限阅 · 首站','限阅 · 报名']):
        spot['label']=title
    for j in (3,4):cut('050',closing[j],'hall','槐安 · 长明厅限阅席')
    cut('050',closing[5],'hall','槐安 · 长明厅外庭讲席')
    closing[5].update(sound_on={'0':'step','5':'paper'})
    closing[8].update(sound_on={'0':'signal'})
    closing[9].update(sound_on={'4':'scan'})
    closing[10].update(entry_x25=.583,brief25='跟夜班车查北道。先看能换几盏，再找哪些地方一盏都不能缺。',
                       ready_message='带上测光结果和夜班路线，试排九个灯芯。')
    for spot,title in zip(closing[10]['spots'],['本期预算','夜班接驳','巡检测光']):
        spot['label']=title
    closing[11].update(north25=True,brief25='用九个灯芯照亮夜班车的整条路')
    closing[14].update(sound_on={'1':'signal','6':'link'})
    late=rare['050post']['beats']
    assert len(late)==6 and late[2]['answer']==24 and late[3]['proof']=='right' and late[4]['answer']==2
    assert [p['id'] for p in late[1]['spots']]==['summary','unlock','cal','prop','right']
    for j,b in enumerate(late):
        b.update(time='夜间' if j<5 else '深夜',huai25=20+j)
        cut('050',b,'archive' if j<5 else 'orbit',late[0]['loc'] if j<5 else b['loc'])
        if b['type']=='talk':b['unpair']=[i for i,line in enumerate(b['lines']) if line.startswith(('s|','n|'))]
    late[1].update(entry_x25=.363,brief25='只查见证层。核对开机时间、钟差和站距，再看接件许可准许开哪一层。',
                   ready_message='先算回执到达时间，再对照预约戳。身份内封仍须封存。')
    late[2]['brief25']='算出回执到达的时间范围，填正中间那个读数'
    late[5].update(switches={'4':'orbit'},places={'4':late[5]['loc']},clocks25={'4':'深夜'},sound_on={'0':'scan','4':'train'})
    late[5].update(time='夜间')
    cut('050',late[5],'archive',late[0]['loc'])
    assert '主控' in hearing[4]['lines'][2] or '离线' in hearing[4]['lines'][2]
    assert '蜡' in hearing[10]['lines'][2] and hearing[6]['proof']=='service'
    assert arrival[10]['id']=='rollcheck' and hearing[2]['id']=='039.rollcheck'
    hearing[15].update(loc='槐安 · 第七墓园北门',bg='garden',
                       recover_room25=['garden','槐安 · 第七墓园北门',books['040']['date'],'傍晚'])
    for b,objectives,brief,finish in [
        (sitting[1],['收款晶片','席位底册','外发回执','唱票屏'],'还差一票。经理出示的合同能用来领卡吗？另查一月那笔代维费，钱汇出去了没有？','对照收款记录与选务登记，分清柜台能管的钱和选务署能认的票。'),
        (sitting[13],['照护给付','新建申请','停签回执'],'旧办公室停签了。今天到期的款项还发不发？找出已经批过的项目。','把今晚能办的交给保障站。需要新签的，先留下来。'),
        (claims[2],['两册底卡','代理登记','付款公示','随货回执','旧条例'],'乔蓁的票和韩砚珠的签名都上了公示。先查谁能投票，再查领灯的签字究竟能办什么。','用当天的签收原件，核对代办后来提交的付款申请。'),
        (charter[1],['通常手续','灾后附则','委任审查册','保障站留底'],'就职书缺一道章。先查章归谁管，再找不用这枚章也能让人接班的条款。','把交接手续与灾后附则放在一起，再看撤回委任会影响哪些公共服务。'),
        (charter[6],['租约原件','检修清单','过渡期权限'],'升降梯停了四天。查清谁能让工班进门，哪些事还得等正式交接。','给住户一张能拿去报修的答复。先把能立即办的事挑出来。'),
        (garden[3],['告示背签','疏散图','家属收据','护送班次'],'护理椅快到了。查清哪条路在修、车几点到门口。收据另存，别和接送名单混在一起。','值班员已核实北门能走。现在给四支队伍安排通道。'),
        (garden[8],['验收牌','同号报账联','班组留底'],'有人拿同一个修缮号报了两次账。看过扶手，再核班组到底收了几笔。','先查实际验收过几处，再找第二张报账联的经手人。'),
        (proxy[1],['月结存根','十七席回执','三区回执','代办细则'],'有票送到，不一定知道是谁按的。核时间、代办手续，再查三地是不是各自采过一次。','带上三地回执和代办名单，去地下二层查谁能进第十七席。'),
        (proxy[3],['令牌交接','门岗留底','影像留存期'],'十四点三十一分，谁用过这枚令牌？先找前后两次交接，再查谁在场。','应棠说他认得按键的人。拿交接记录去问他。'),
        (data[1],['职位授权','只读语料环','付款队列','换热回路'],'找出谁能签章，谁只能起草。停电以后，急诊还能用哪路电？','请冉拂断开签章，拿昨天的急诊申请再试一次。'),
        (data[5],['访客的便签','两版潮历','查阅授权'],'老人想买一本和裴钧用过的一样的潮历。采购单能帮他认出来吗？','把查档的事交给馆方，替老人留好能由他自己选的部分。'),
        (court[2],['望津判决原文','本地结算表','出庭签名','庭前申请'],'找出律师没读的那一行。再看槐安的柜台实际能停哪笔款。','拿望津判决去核邵律师的原话。'),
        (office[1],['代行誓书','交接条件卡','公职授权原件','边区轮班表'],'靳平能调救生艇。要交接公章，还缺哪份文件？','比一比誓书和收件条件，再查午夜有哪些岗位须有人接班。'),
        (office[5],['急诊封套','救护舱调度座','采购台红锁'],'急诊在等车。先查冻结令究竟锁住了哪一项。','给六号舱找调度人，保管好病历，留下送达凭据。'),
        (office[8],['排练稿','旧就职签核联','典礼原片'],'两份同名的誓词。哪一份只在排练时用过？','从签名到正式收件，查明每一份材料能证明什么。'),
        (press[2],['补卡签名页','临时支援单','测试卡套','保洁员照片'],'找出谁补办了卡，谁回来检修。照片里能认出票号吗？','把签名和当班记录分开核对，再比卡套和照片。'),
        (press[9],['卷尾白纸','压轮试验台','取件原联'],'有字的回执已取出。现在查卷尾那张白纸，机器送出来的纸会留下什么？','拿能辨明白纸来历的实物，去问冉拂。'),
        (arrival[3],['分区灯环','旧铜钟','首轮计票单','第七席铜牌'],'找出最后提交的是哪一席。只看灯，能知道它投给哪边吗？','看看桑筠怎么解释代投。'),
        (arrival[6],['北道路灯编号','花摊代收封套','医院接驳图','招领木牌'],'修路灯需要家属续交托管费吗？先找灯号、收据和接驳路线。','对照两笔钱的用途，给北道报修。'),
        (arrival[8],['纸本注销页','电子名册','票卷末端','封箱签名'],'去库里查两件事。卡还能用吗？封箱前谁看管过票卷？','把纸本和电子登记放在一起，再查封箱时间。'),
        (hearing[3],['唱票录音','断线维修签','主控记录','计票屏'],'谢闻章说他看见灯亮。核对计票室和灯具各自的记录。','四份材料已齐。让冉拂回放第七席的信号。'),
        (hearing[8],['门内硬蜡','维护门','读卡口','卷尾背光片'],'什么时间有人检修，什么时间终端收到票？留意门内的痕迹。','把维护、读卡和封箱排到同一条时间线上。'),
        (hearing[11],['碑前蜡迹','巡夜路线','防尘毡','捐赠蜡盒'],'找一找，什么人有机会把同样的蜡和纤维带进票亭？','现在可以判断蜡和蓝毡能证明多少了。')]:
        assert b['type']=='field' and len(b['spots'])==len(objectives)
        for item,name in zip(b['spots'],objectives):item['label']=name
        b.update(brief25=brief,ready_message=finish)

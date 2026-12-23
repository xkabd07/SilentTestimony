"""Physical rooms, blocking and scene continuity for Ningchuan."""
def bind(ch,ep,marks,tag='shore25'):
    base=ep['beats']
    bg,loc=ep['bg'],ep['loc']
    for i,row in enumerate(base):
        if i in marks:time=marks[i]
        bg,loc=row.get('bg',bg),row.get('loc',loc)
        row.update(bg=bg,loc=loc,time=time,recover_room25=[bg,loc,ep['date'],time])
        row[tag]=i
        if row['type']=='talk':
            row['unpair']=[j for j,line in enumerate(row['lines']) if line.startswith(('n|','s|'))]
    return base

def move(b,bg,loc):
    b['bg'],b['loc']=bg,loc
    b['recover_room25'][:2]=[bg,loc]

def field(b,keys,titles,x,brief,ready):
    assert [o['id'] for o in b['spots']]==keys.split(),(b['loc'],keys,[o['id'] for o in b['spots']])
    assert len(keys.split())==len(titles.split())
    for e,label in zip(b['spots'],titles.split()):e['label']=label
    b.update(brief25=brief,ready_message=ready,entry_x25=x)

def install(books,rare,events,routes,threads):
    observe=rare['059']
    observe.update(bg=observe['beats'][0]['bg'],loc=observe['beats'][0]['loc'])
    first=bind('051',books['051'],{0:'清晨',2:'上午',5:'午后',10:'傍晚',13:'入夜'})
    assert len(first)==14 and first[8]['proof']=='form' and first[9]['id']=='privacy'
    assert '东堤线' in first[0]['lines'][5] and '颈托' in first[5]['lines'][0]
    tram='宁川 · 东堤线车厢'
    first[0].update(sound_on={'1':'scan','5':'train','9':'tick'},places={'5':tram})
    move(first[1],'city',tram)
    first[2].update(sound_on={'0':'step'})
    field(first[3],'rail track arrival scores','窗沿原照 鞋底擦痕 急救记录 出警单',.523,
          '当晚有人撑过窗台吗？对照原照和测绘图，再查担架走过哪条路。',
          '贺泉觉得擦痕来自担架。找出能核实担架行程的记录。')
    first[4]['brief25']='急救员上过二楼吗？再核实「自行翻窗」的依据。'
    first[5].update(sound_on={'0':'cloth21','7':'water'})
    move(first[6],'ward',first[7]['loc'])
    field(first[7],'cust form clip','夜班排班 目击者栏 入院自述',.418,
          '夜班保洁员来作证，处置记录却写着「没有其他目击者」。查查这行字从哪儿来。',
          '向贺泉出示一份材料，核对他所说的「逐一问过」。')
    move(first[9],'ward',first[5]['loc'])
    first[10].update(sound_on={'0':'paper'})
    first[13].update(sound_on={'1':'tick','2':'signal'})
    second=bind('052',books['052'],{0:'清晨',1:'上午',6:'午后',10:'傍晚'})
    assert len(second)==16 and second[9]['id']=='zero' and second[14]['id']=='sister'
    second[0].update(sound_on={'0':'wind','7':'paper'})
    second[2].update(sound_on={'7':'paper'})
    second[6].update(sound_on={'0':'scan'})
    second[10].update(sound_on={'1':'paper','6':'cloth21'})
    second[13].update(sound_on={'4':'tick'})
    second[15].update(sound_on={'3':'paper'})
    field(second[1],'chair forensic after zero','椅背取样 法医报告 门槛擦痕 社区播报',.34,
          '有人说，风险是零，甘勤就不可能被害。检查他受的伤和屋里留下的痕迹。',
          '门槛两侧都有人擦过。到楼下查查二号晚班的清洁记录。')
    field(second[3],'chem shift alarm oldmail','两处取样 交班单 邻居笔录 旧投诉单',.61,
          '主管拿来两张单子。哪一张能说明颜雯二号晚班去过哪儿？',
          '找主管核对他记得的那次入户。')
    second[5]['brief25']='把伤情和屋里的痕迹放在一起看。哪些事还需要查？'
    second[9]['brief25']='「衡」真的算过甘勤和谁之间的风险吗？'
    field(second[11],'shoe hab lift','代收的鞋 交班簿 停层记录',.397,
          '要查甘勤二号晚见过谁，先分清谁签收了鞋，谁见过他本人。',
          '对照收件人、签收人和电梯记录，核实甘勤当晚的行踪。')
    second[12]['brief25']='二号晚，这四条记录各能证明什么？'
    third=bind('053',books['053'],{0:'清晨',1:'上午',4:'中午',6:'午后',11:'傍晚'})
    assert len(third)==12 and third[3]['proof']=='roster' and third[10]['id']=='quiet'
    assert '17:52' in third[5]['note'] and '18:05' in third[2]['spots'][0]['note']
    assert '21:09' in third[2]['spots'][2]['note'] and '三月四日' in third[7]['note']
    move(third[0],'street',third[4]['loc'])
    for row in third[8:]:move(row,'audit',third[1]['loc'])
    move(third[11],'audit','宁川 · 北岸审计楼通勤闸')
    third[1].update(sound_on={'0':'paper','6':'cloth21'})
    third[4].update(sound_on={'4':'paper'})
    third[6].update(sound_on={'0':'step','4':'paper'})
    third[11].update(sound_on={'1':'tick','4':'cloth21'})
    field(third[2],'roster course route scale','选人底单 授课记录 包装条 抄表本',.391,
          '乐元澄说他抽中了甘勤。查查工会选人的方式，再看看两人以前有没有打过交道。',
          '拿着工会留下的原单，找乐元澄核实抽签的说法。')
    third[3]['brief25']='乐元澄说他抽中了甘勤。有哪一栏能验证他的说法？'
    third[8]['brief25']='把两天的记录排好。二号乐元澄决定选谁时，已经知道了什么？'
    third[9]['brief25']='核对谁经办了电费、谁选的收件人、谁来门房领过箱。'
    hearing=bind('054',books['054'],{0:'上午',5:'近午',8:'午后',10:'傍晚'})
    assert len(hearing)==11 and hearing[7]['proof']=='off' and hearing[9]['id']=='appeal'
    move(hearing[5],'court',hearing[6]['loc'])
    for row in hearing[8:10]:move(row,'court',hearing[2]['loc'])
    field(hearing[2],'notice release visits door','签批单 收容条例 探视记录 门岗记录',.507,
          '蒋行露去看弟弟，却被医院拦了。查查谁把她列上名单，又是谁下令拦人。',
          '核对探视和签字的经过。门岗手里的材料能让人一直被关下去吗？')
    hearing[3]['brief25']='名单怎么来的？旧案能不能成为继续收容的理由？'
    field(hearing[6],'off recalc recv','释放联 新评分单 通行规程',.342,
          '这位商户带着释放联，门岗却说他还在押。比较两份记录，查查今天的货能不能送。',
          '请贺泉说说，门岗为什么认定送货的人还在收容区。')
    hearing[7]['brief25']='哪个说法和门岗自己留下的记录冲突？'
    hearing[8]['brief25']='商户拿到了通行许可。现在复核蒋行露被拦下的经过。'
    hearing[10].update(sound_on={'2':'paper','6':'scan'})
    for choice,node in events['i51']['branches'].items():
        branch=node['beats']
        assert len(branch)==4 and branch[2]['type']=={'00':'grid','01':'overlap','10':'order','11':'match'}[choice]
        if choice=='01':continue
        for i,row in enumerate(branch):
            row.update(shore25=20+i,door25=choice,time='傍晚')
        if choice=='11':
            branch[2]['pair_labels25']=[
                ['故障地点','城建台扫设施号'],
                ['「零」是什么意思','公告更正窗口'],
                ['两家住户的证词','听证庭分开封存'],
                ['这次修了多久','检修员签工时单']]
            assert len(branch[2]['pairs'])==4
        if choice=='00':
            branch[2]['brief25']='雾里，站在哪儿能看见哪一层灯？'
        if choice=='10':
            branch[2]['brief25']='先核对两家的回执，再查司机去了哪儿。'
    yard=bind('055',books['055'],{0:'早班',3:'上午',6:'中午',9:'午后',12:'傍晚'})
    assert len(yard)==15 and yard[11]['proof']=='testbus' and yard[13]['id']=='bus'
    for i in (1,2):move(yard[i],'yard','宁川 · 北线收货台')
    for i in (3,4):move(yard[i],'yard','宁川 · 北线领料窗')
    for i in (5,6,7,8):move(yard[i],'yard','宁川 · 北线更正台')
    for i in (9,10,11,12,13):move(yard[i],'yard','宁川 · 北线教学车棚')
    for i,cues in {0:{1:'paper'},3:{0:'paper'},4:{3:'knock'},5:{0:'tick'},9:{0:'step',3:'paper'},12:{4:'signal'},14:{2:'paper',5:'train'}}.items():
        yard[i]['sound_on']={str(k):v for k,v in cues.items()}
    field(yard[1],'cast floor witness transfer','出库底单 实物扫码 工会原照 付款回单',.305,
          '两张单各报了六块。对照仓库和维修班的原件，核实有几次到货，再查两笔款到了哪儿。',
          '连起出库单和验货记录，再把付过的钱和工会点到的实物对一遍。')
    yard[2]['brief25']='十二块板的采购款，实际买到了几块？'
    field(yard[6],'take family ref','司机确认 领款单 审批记录',.388,
          '司机的名字出现在两张表上。他按下确认时，屏幕上到底写着什么？',
          '分清谁领件、谁收钱、谁批准转账。再查司机究竟同意了哪件事。')
    yard[7]['pair_labels25']=[['制动板入库','维修班逐件扫码记录'],['两家收到的补助','工会领款单'],['谁改了收款账户','结算台审批原件'],['司机本人确认过什么','随身智核留存的画面']]
    yard[8]['group_labels25']=['核对到货和采购款','另查补助与个人情况']
    assert list(map(len,[yard[7]['pairs'],yard[8]['groups']]))==[4,2]
    field(yard[10],'kidline testbus bath choicecard','窗画 库门记录 园医笔录 教学图',.472,
          '孩子说门动了。要核对周老师报的险情，先找出哪辆车开出过库。',
          '对照周老师报的车号和今天的出站记录。')
    yard[11]['brief25']='周老师写的险情，哪一句和调度台的记录对不上？'
    dock=bind('056',books['056'],{0:'上午',5:'近午',6:'午后',11:'傍晚'})
    assert len(dock)==12 and dock[8]['events'][1]=='司机接收空箱' and dock[10]['id']=='copy'
    assert len(dock[11]['lines'])==6 and '你。' in dock[11]['lines'][4]
    for row in dock[6:8]:move(row,'archive',dock[7]['loc'])
    for row in dock[9:11]:move(row,'archive',dock[3]['loc'])
    dock[0].update(sound_on={'0':'water','6':'close22'})
    dock[5].update(sound_on={'0':'signal','5':'tick'},remote={'1':'书记员','2':'书记员'},unpair=[0,3,4,5])
    dock[6].update(sound_on={'0':'paper','5':'step'})
    dock[11].update(cue='train',sound_on={'1':'signal','4':'cloth21'})
    field(dock[3],'rack meter press body','仓位签 拆装记录 公报校样 消防影像',.328,
          '先查甘勤出事那晚，十一楼用的是哪台观测器。顾令还带来了蒋行牧的案卷，对照公报看看漏了什么。',
          '把观测器的去向查清，再查公报里为什么没有蒋行牧受伤的记录。')
    field(dock[7],'casebox wet pin','坡道称台 签收底单 货架留影',.345,
          '日报上写着「备件出库」。找出司机签了什么，核对出门时车上到底有多重。',
          '把昨夜到今天的交接排一遍。巡检照没有分钟，时间拿不准的地方可以有多种排法。')
    dock[4]['brief25']='旧机还留着哪天的影像？公报漏掉的是哪桩伤案？'
    dock[9]['group_labels25']=['没参加评分','预警后的处置','受伤或遇害']
    for key,obj in events['i52']['branches'].items():
        band=obj['beats']
        bg,loc=band[0]['bg'],band[0]['loc']
        for i,b in enumerate(band):
            b.update(bg=bg,loc=loc,time='傍晚',shore25=i+21,spares25=key,recover_room25=[bg,loc,books['056']['date'],'傍晚'])
        band[0]['sound_on']={'0':'tick'}
        band[-1]['sound_on']={'0':'close22'}
    for variant,table,stages in [
        (False,books,[0,1,2,3,4,5,6,7,8,9]),
        (True,rare,[0,2,3,7,8,10,11,12,13])]:
        volume=table['057']
        line=bind('057',volume,{0:'早晨',3 if variant else 4:'傍晚' if variant else '午前',5 if variant else 7:'夜间' if variant else '傍晚'})
        assert len(line)==len(stages)
        by=dict(zip(stages,line))
        for no,b in by.items():
            b.update(shore25=no,intercept25=variant)
            if no<3 or no==10:move(b,'audit',by[2]['loc'])
        assert by[8]['id']=='soup' and len(by[7]['lines'])==14
        by[0]['sound_on']={'1':'signal','5':'paper','7':'tick'}
        by[7].update(cue='water',sound_on={'1':'knock','3':'paper','6':'scan','9':'bowl','13':'paper'})
        field(by[2],'before appeal permit watch','入城房签 收件窗口 冻结单 校准座',.302,
              '九点前要签到。先看腕带有没有报到，再查现勘许可为什么被冻结。',
              '签到和申诉是两件事。核对评分变动和异议进度。')
        by[3]['brief25']='当面签到了，腕带为什么还在报限制？'
        if variant:
            by[10].update(cue='signal',sound_on={'4':'paper'})
            field(by[11],'ride fast power law','养老站名簿 转运副联 报修单 保全令',.311,
                  '许荫没到家。核对上车登记和南岸的接收记录，找出封柜前能先做的事。',
                  '末班车去哪儿了？找出能让救援赶在封柜前进场的依据。')
            by[12]['brief25']='能确认老人已经由人接走吗？要找人，谁可以先到场？'
            by[13].update(cue='signal',remote={'1':'证人许禾','3':'证人许禾'},unpair=[0,2,4])
        else:
            by[4].update(cue='water',sound_on={'4':'step'})
            field(by[5],'right gate warn','摊牌 分流牌 交接签',.321,
                  '摊主被拦在桥边。先查摊牌，再看哪条路通车，鱼要在哪里交接。',
                  '人、车和鱼分开过桥。给每件事找到能办的地方。')
            by[6]['pair_labels25']=[['摊位还能不能用','查市集的续摊记录'],['运鱼的车怎么走','从南匝道绕行'],['闸口没认出摊主','找值班员当面验人'],['这批鱼能否进场','到收货口核验封签和温度']]
            assert len(by[6]['pairs'])==4
            by[9].update(sound_on={'0':'close22','1':'signal'},remote={'2':'j','4':'j'},unpair=[0,1,3,5,6])
    cargo=books['058']
    cargo.update(bg='ward',loc='宁川 · 淮安里旅社门厅')
    frost=bind('058',cargo,{0:'清晨',3:'早晨',5:'上午',10:'午前',11:'午后',13:'傍晚',17:'入夜'})
    assert len(frost)==18 and frost[8]['proof']=='training' and frost[17]['lines'][5].startswith('袁小汀|')
    for i,b in enumerate(frost):
        b['date']='11843.03.%s · 宁川标准时'%('18' if i<11 else '20')
        b['recover_room25'][2]=b['date']
        if i in (13,14):move(b,'court','宁川 · 处置庭侧门雨棚')
        if i>=15:move(b,'court','宁川 · 处置庭送达厅')
    frost[0].update(remote={'1':'x','3':'x','4':'x'},unpair=[0,2,5,6,7],sound_on={'0':'bowl','1':'signal','6':'paper','7':'tick'})
    frost[2].update(cue='wind',sound_on={'1':'step','7':'bowl'})
    field(frost[3],'glove tire weigh heat','控制盒 轮辙 地磅单 控制端',.268,
          '袁师傅说接班时开过盒盖，后来只挪了柜子。核对印纹、车辙和两处记录，看看能确定哪些时间。',
          '法医的初步意见到了。对照死亡时段，查清袁师傅挪柜时发生了什么。')
    frost[5]['brief25']='袁师傅挪动柜子时，柜里的人还活着吗？'
    frost[6].update(cue='step',sound_on={'0':'paper','4':'tick'})
    field(frost[7],'bolt training schedule','三张报修单 验收图 巡检记录',.317,
          '内闩出过毛病，复查却说门能关。用空柜模型试一试，再调验收图查这盏灯接在哪儿。',
          '向货场主管出示能说明绿灯如何工作的原件。')
    frost[8]['brief25']='主管说的哪一件事，光凭绿灯还不能确定？'
    frost[10]['sound_on']={'0':'cloth21','2':'paper'}
    frost[11].update(cue='paper',sound_on={'5':'tick','7':'stamp'})
    frost[12].update(cue='signal',sound_on={'5':'paper','7':'step'})
    frost[13].update(cue='water',sound_on={'3':'close22'})
    frost[15]['group_labels25']=['有原件或证词可核实','还缺证据']
    frost[17].update(cue='signal',sound_on={'1':'bowl','4':'paper','6':'signal'},time='傍晚')
    frost[17]['recover_room25'][3]='傍晚'
    saved=bind('058',rare['058'],{0:'深夜',5:'清晨'})
    assert len(saved)==6 and saved[2]['proof']=='shell'
    for i,b in enumerate(saved):
        b.update(intercept25=True,date='11843.03.%s · 宁川标准时'%('17' if i<5 else '18'))
        b['recover_room25'][2]=b['date']
    saved[0].update(cue='signal',sound_on={'1':'step','2':'close22','5':'paper'})
    field(saved[1],'tour lock shell bell','接人单 维修封签 转运单 呼叫灯',.281,
          '护士已经上车。你负责查清这趟车要接谁，为什么把人送到了货场。对照两张单和柜外的封签。',
          '人和证件上的名字对不上。找出交接时还没办完的手续。')
    saved[2]['brief25']='把写上去的名字，当成了亲眼见过的人。是哪一句？'
    saved[5].update(cue='bowl',sound_on={'3':'paper'})
    # The two versions meet only once the pair sit down in the hotel.
    # Distinct intake times matter when resuming a save from either route.
    testimony=bind('059',books['059'],{0:'清晨',2:'上午',5:'午后',9:'傍晚',10:'入夜',12:'深夜'})
    consent=bind('059',observe,{0:'早晨',1:'上午',3:'午后',4:'深夜'})
    assert len(testimony)==13 and len(consent)==5 and testimony[9]['id']==consent[3]['id']=='own'
    assert testimony[12]['lines'][2:]==consent[4]['lines'][2:] and '上弦' in consent[4]['lines'][11]
    assert [r['a'] for r in testimony[4]['pairs']]==['thermal','thermal']
    testimony[0].update(cue='signal',sound_on={'5':'tick','8':'signal'})
    testimony[2].update(cue='paper',sound_on={'6':'stamp'})
    field(testimony[3],'thermal receipt raw extension','停机原联 地磅接收页 探头封袋 旧目录',.492,
          '白序凭两份盖章的记录指认了袁师傅。查一点二十那笔，看看两台设备各自记下了什么。',
          '先把两联上的事件号对起来，再找一样能独立核对柜温的东西。')
    testimony[4].update(brief25='白序签的意见能成立吗？把原件放到一起，逐项核对。',pairglass25='059')
    for row,source,name in zip(testimony[4]['pairs'],('receipt','raw'),('地磅','探头')):
        assert row['b']==source
        row['finding25']='scale_'+source
    testimony[4]['pairs'][0]['why']='一点二十，两个站各记了一次？'
    testimony[4]['pairs'][1]['why']='柜温还有别的记录吗？'
    for row in testimony[5:10]:move(row,'court','宁川 · 监区侧门异议窗口')
    testimony[5].update(cue='step',sound_on={'5':'signal'})
    testimony[7].update(brief25='白序能撤回自己的意见。他能凭这份说明把袁师傅接出来吗？',
                         group_labels25=['白序能撤回的意见','需要法庭下令','袁师傅自己的话'])
    testimony[10].update(cue='wind',sound_on={'4':'bowl','6':'bowl'})
    move(testimony[11],'ward','宁川 · 淮安里旅社客房门外')
    testimony[11].update(cue='paper',sound_on={'5':'close22','8':'step'})
    for row in consent:row['intercept25']=True
    consent[0].update(cue='cloth21',sound_on={'4':'step'})
    field(consent[1],'rev wrap role','接诊笔录 司机留联 代签条款',.391,
          '许荫说他没答应改名，复核报告却写着同意。查查当时谁在场，签名又是谁留下的。',
          '对照报告，找出能证明许荫本人怎么回答的那一页。')
    consent[2]['brief25']='答应乘车和答应用别人的证件，哪一件问过许荫？'
    for meeting in (testimony[12],consent[4]):
        meeting.update(invite25=True,cue='water',sound_on={'4':'tick','8':'cloth21','11':'close22'})
    east=bind('060',books['060'],{0:'清晨',3:'早晨',8:'08:10',9:'上午',12:'傍晚'})
    post=bind('060',rare['060'],{0:'清晨',1:'上午',3:'午后',4:'傍晚'})
    assert len(east)==13 and east[6]['proof']=='arrival2' and east[11]['id']=='steer'
    assert len(post)==5 and post[3]['id']=='paper'
    for b in east+post:b['transport25']=True
    for b in post:b['intercept25']=True
    for b in (east[0],post[0]):
        b.update(cue='tick',places={'0':'宁川 · 淮安里旅社客房','1':b['loc']},sound_on={'1':'scan'})
    east[0]['sound_on']['6']='signal'
    field(east[1],'notify restore ward power','申请回执 回退记录 催办单 送医条款',.322,
          '急诊车已经出发。门岗还在等腕带的答复，查查哪一步出了错，医生能不能先进区。',
          '先核对昨晚收到的两张回执，再替医生找一条能让病人出门的办法。')
    east[2]['brief25']='谁收到了申请？谁能开门？把两件事分开查。'
    east[3].update(cue='step',sound_on={'5':'paper'})
    for b in east[4:9]:move(b,'ward','宁川 · 监区东门')
    east[4].update(cue='scan',sound_on={'3':'cloth21','4':'tick'})
    east[6]['brief25']='关珮以为医生改了主意。找一份能查到「无须转运」是谁填的记录。'
    east[7].update(sound_on={'0':'step','1':'stamp'})
    east[8].update(cue='close22',sound_on={'1':'step','4':'paper'})
    field(east[9],'phone keys sheet','医师呼叫 门锁本地钟 接车回单',.356,
          '门已经开过，总控还显示「未放行」。核实呼叫、开锁和医院接车的时间，算算担架在哪儿等得最久。',
          '昨晚到今早，哪段时间耗在了门内？哪段在路上？')
    # Matching is completed at the station. Only afterwards do they return.
    east[10].update(arrival25=True,cue='step',places={'0':'宁川 · 市立医院急诊入口'})
    move(east[11],'ward','宁川 · 市立医院急诊入口')
    move(east[12],'ward','宁川 · 市立医院安置廊')
    east[12].update(cue='signal',sound_on={'2':'cloth21','5':'tick'})
    field(post[1],'freeze post remote aid','停发令 发信锁 外站旧回执 接诊联',.472,
          '许荫还在医院，错误的死亡通告却排进了队列。先确认哪一站能截住它，再查外站实际收到了什么。',
          '把本地停发、外站回执、医院接诊分开核实。还有一件事必须另案追查。')
    post[0]['sound_on']['4']='stamp'
    post[4].update(cue='signal',sound_on={'3':'bowl'})
    # The three afternoon assignments occur on either date. Date is fixed
    # by the calling chapter when it instantiates the requested route.
    jobs=routes['060']['options']
    assert [a['policy'] for a in jobs]==['public','partner','local']
    for job in jobs:
        rows=job['beats']
        assert len(rows)==5 and rows[4]['type']=='choice'
        bg,place=rows[0]['bg'],rows[0]['loc']
        for i,row in enumerate(rows):
            if job['policy']=='partner' and i==3:
                bg,place='ward','宁川 · 市立医院病房外'
            if job['policy']=='public':
                place='宁川 · 急诊年报查阅窗'
            elif job['policy']=='local' and i==1:
                place=rows[1]['loc']
            row.update(shore25=i,service25=job['policy'],time='下午',bg=bg,loc=place)
        rows[0]['cue']='bowl' if job['policy']=='local' else 'scan'
        rows[3]['cue']='step' if job['policy']=='partner' else 'paper'
    calls,bands,soup=[a['beats'] for a in jobs]
    field(calls[1],'rpline rpdel rpstat','接线记录 接车联 年报',.352,
          '有人等了快两小时，年报却写三分钟。先数有几个人求助，再看年报算的是哪段时间。',
          '按就诊号核对接车联，看看等得最久的人有没有进年报。')
    calls[2]['brief25']='把接线记录分别和年报、接车联对照，找出漏算的人。'
    field(bands[1],'rktag rknode rknurse','换带联 中继检修 护士证词',.289,
          '杜胜说他没摘过腕带。查当班戴的那只，再看报警的是哪一只。',
          '维修工说报警的是杜胜戴的腕带。拿能核对设备编号的材料问他。')
    bands[2]['brief25']='哪句话和换带时的记录冲突？'
    field(soup[1],'rlpick rlbag rlmeal','炉座 十七号袋 送餐簿',.353,
          '蒲熙说只领了一枚芯。查炉座，再比较两次称重。今晚谁能帮她把汤热好？',
          '昨晚的总重减去一枚芯，够不够解释今天的读数？')
    soup[0]['sound_on']={'3':'tap'}
    soup[2]['sound_on']={'0':'bowl'}
    shift=bind('061',books['061'],{0:'早晨',1:'上午',3:'午前',5:'午后',10:'下午',12:'傍晚'})
    early=bind('061',rare['061'],{0:'早晨',1:'上午',3:'午前'})
    assert len(shift)==13 and len(early)==5 and shift[11]['id']==early[4]['id']=='trail'
    assert [e['id'] for e in shift[1]['spots']]==['probe','receipt','docket','cover']
    for b in early:b['intercept25']=True
    shift[0].update(cue='water',sound_on={'1':'cloth21','2':'scan','5':'signal'})
    early[0].update(cue='signal',sound_on={'4':'scan'})
    field(shift[1],'probe receipt docket cover','探头原卡 货运红签 转发联 工位签',.299,
          '袋子今天才开。把一点二十的停机记录跟原卡和电表对一对，再找出当时是谁把它送进了管理仓。',
          '查哪台设备记录过停机，再顺着封套查同批发出了什么，最后看能否认出经手人。')
    field(early[1],'paper claim users','货运红签 通告草稿 工位签',.496,
          '许荫还在医院，通告却写着闻庭川死亡。看草稿引用的哪份报告，再查谁用过那台机器。',
          '查报告从哪儿来。凭工位签能认出写草稿的人吗？')
    shift[2]['brief25']='管理仓那一笔从何而来？查编号，也查同一批次里的另一份文书。'
    early[2]['brief25']='草稿引自哪份报告？哪一处记录能指出经手人？'
    for b in [early[3],shift[3]]:
        b.update(cue='wind',sound_on={'0':'tick','6':'paper','9':'close22'})
    move(shift[4],'relay','宁川 · 南岸中继候班席')
    shift[4].update(cue='step',sound_on={'4':'cloth21','7':'paper'})
    assert shift[5]['spots'][2]['id']=='oldpass'
    shift[5]['spots'][2]['tool']='signal'
    field(shift[5],'view rootdoc oldpass','领用记录 照片签收 权限柜',.498,
          '白栩说只接过外封。查谁读过里面的照片，再请杨望打开试验柜，看工位签能不能开出死亡证明。',
          '把白栩承认的事和你能独立核实的事摆在一起。只采信有依据的部分。')
    for row in shift[7:12]:move(row,'relay','宁川 · 维修间交接室')
    shift[7].update(cue='step',sound_on={'1':'tick','5':'scan'})
    shift[10].update(cue='paper',sound_on={'3':'cloth21'})
    move(shift[12],'street','宁川 · 南岸中继坡道')
    shift[12].update(cue='wind',sound_on={'0':'signal','3':'water'},remote={'1':'j'},unpair=[0,2,3])
    canal(threads['5'],events['i53'])
    leave(books['062'],rare['062'])

def leave(ch,alt):
    out=bind('062',ch,{0:'上午',4:'午后',6:'下午',11:'傍晚',15:'日落时'})
    good=bind('062',alt,{0:'上午',3:'午前'})
    assert len(out)==16 and len(good)==4 and out[1]['id']=='060.steer' and out[4]['id']=='059.own'
    assert '03:17' in out[2]['spots'][2]['note'] and '袁师傅' in good[3]['lines'][-1]
    for row in good:row['intercept25']=True
    move(out[4],'cafe',out[5]['loc'])
    for b in out[6:8]:move(b,'archive',out[8]['loc'])
    move(out[11],'ward','宁川 · 市立医院遗物领取窗')
    move(out[15],'transit','宁川 · 东堤客车站')
    out[0].update(cue='cloth21',sound_on={'4':'paper','5':'scan'})
    out[4]['cue']='bowl'
    out[5].update(cue='close22',sound_on={'2':'paper','4':'water'})
    out[7].update(cue='signal',sound_on={'1':'tick','5':'scan','7':'paper'})
    out[11].update(cue='step',sound_on={'3':'cloth21','5':'paper'})
    out[13]['cue']='paper'
    out[15].update(cue='step',sound_on={'0':'tick','1':'train','4':'signal','7':'paper'},places={'1':'宁川 · 东堤出城客车'})
    field(out[2],'contact transfer clinic verdict','本次验锚 外发通告 急救记录 复核令',.609,
          '大衣上有许荫的补丁，死亡通告却写着闻庭川。先请法医验锚。另一家人还在等袁师傅的复核结果。',
          '确认通告错在哪儿。再把袁师傅的急救记录和复核令放在一起。')
    out[3]['brief25']='哪两份材料能查回死者的姓名？袁师傅家属还可以追问什么？'
    field(out[8],'sendfix oldrole juris','更正存根 停用回执 中继公约',.304,
          '外站已经停用闻庭川的委任。看看外站凭的是什么，宁川今天能改到哪一步。','按两次发件的先后，分清哪一份已经有了回音。')
    field(out[12],'clothes rules new','衣物封号 延误立案 姓名更正',.392,
          '许禾想先领走大衣。查明她今天要签什么，再看小汀那份申请办到了哪儿。','分别核对两家的申请。把异地更正留给跨站受理台。')
    good[0].update(cue='step',sound_on={'2':'scan','3':'bowl','4':'paper'})
    good[3].update(cue='bowl',sound_on={'3':'paper','7':'train'})
    field(good[1],'body dissent trap custody','许荫验锚 异议回执 仓库预审 第七组原件',.417,
          '通告在发出前截住了。许荫现在就在医院，闻庭川的异议从深井寄来。两人的材料分开核。','查清袁师傅有没有被羁押，再把限阅原件单独交接。')

def canal(arc,night):
    # The same branch can occur on the 20th or the 23rd. Assign its date
    # at insertion, after the player's current timeline has been chosen.
    def stamp(rows,branch):
        for i,b in enumerate(rows):
            if 'bg' in b:bg=b['bg']
            if 'loc' in b:loc=b['loc']
            b.update(bg=bg,loc=loc,canal25=branch,shore25=i)
            if b['type']=='talk':
                b['unpair']=[j for j,line in enumerate(b['lines']) if line.startswith('n|')]
        return rows
    assert arc['at']==['052','056','061'] and night['at']=='061'
    runs={k:stamp(a['beats'],k) for k,a in arc['nodes'].items()}
    assert all(len(b)==4 for b in runs.values())
    a,p,h,test,ride,public,private=[runs[k] for k in ('a','a0','a1','a00','a01','a10','a11')]
    field(a[1],'v5sill v5warm v5mean v5hold','门内水线 积水取样 降雨栏 安置告示',.319,
          '今天没下雨，温水却进了屋。查门口的干湿分界，再看物业说的「无水害」管到哪儿。','把最早的湿痕跟水温、预报分别对照。')
    a[2]['brief25']='水从院门进来的吗？物业据什么说这里没有水害？'
    field(p[1],'v5tap v5out v5move','泵内原片 调度扫描 转接工单',.38,
          '调度说邻区排水正常。查两张图采自哪台泵，再看夜班有没有复查旧槽。','两张图能算两次观测吗？把峰和中间的平线一起对齐。')
    p[2]['brief25']='校准两幅图。调度给邻区用的是另一次记录吗？'
    assert p[2]['offset']==3 and all('NC-305-17' in e['note'] for e in p[1]['spots'][:2])
    field(h[1],'v5blank v5owner v5visit','领毯底单 留宿办法 夜班交接',.607,
          '容筝说只签过领毯单。查她签名时能看到的条款，和公司后来送出的名单。','问熊瑗，她当时看到的是哪一张单子。')
    h[2]['brief25']='签名领毯子也算同意退租吗？'
    field(test[1],'v5grad v5tag v5gate','水线回放 留样比对 隔断复测',.397,
          '今天下了雨。调出三月五日的水线，看看哪一路的水曾经进过旧槽。','把水线、示踪剂和两次试压的结果放在一起。')
    test[2]['brief25']='哪一路在漏？封隔以后怎样确认修好了？'
    field(ride[1],'v5vest v5time v5ent','借车回执 路段用时 临住签名',.329,
          '老人不能下车换乘。查这辆车还有多久要还，交药得留几分钟。','选一条到公房还来得及核药的路。')
    ride[2]['brief25']='还车前，既要送到公房，也得留足交药的时间。'
    ride[2].update(arrival25=True,unpair=[0,1,2],
        places={'0':'宁川 · 药站接驳车内','1':'宁川 · 过渡公房落客台'},sound_on={'0':'train','1':'signal','2':'paper'})
    ride[3].update(sound_on={'1':'cloth21','3':'tick'},unpair=[0,1,2,3])
    assert ride[2]['limit']==13 and [e[2] for e in ride[2]['edges']]==[4,6,7,8,9,4,6,3]
    field(public[1],'v5box v5load v5fold','退租与撤回 搬运工单 换锁通知',.62,
          '屋产办准备给十户换锁。核原件，撤回申请和请人搬东西的另算。','找登记人核对十户的签名，别漏掉撤回的那一联。')
    public[2]['brief25']='十户都能换锁吗？找出与经办人说法冲突的原件。'
    field(private[1],'v5machine v5borrow v5quiet','机脚蓝线 借据原件 临住登记',.332,
          '同一型号的织补机有很多。对着容家的旧照认机，再查谁有权领走。','先把领机和临住分开，再看退租、公开姓名各需谁点头。')
    private[2]['pair_labels25']=[['这台织补机','按借据交给容家'],['原来的租约','继续有效'],['再住两晚','按临住单办'],['是否公开姓名','另问本人']]
    private[3].update(cue='scan',sound_on={'1':'cloth21'})
    for k,group in night['branches'].items():
        rows=stamp(group['beats'],'bus'+k)
        assert len(rows)==4 and rows[1]['id']=='i53'+k+{'10':'arrival','11':'seat','00':'tray','01':'foil'}[k]
        rows[0]['cue']='train'
        rows[2]['brief25']={'10':'昨晚，第二张回执比老师接到孩子早还是晚？','11':'那两个号登记了什么？','00':'按实测记录核对轮椅位的支承点','01':'找出新换乘牌上增添的三处标记。'}[k]
        if k=='11':
            rows[2]['pair_labels25']=[['起终点签收联','同辆车的两次交接'],['两只包','到站由接班护工领'],['上车前已有五人','还剩一个座'],['两条固定带号','货舱记录，不算乘客']]

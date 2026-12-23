"""Stage-specific instructions for Sanhekou. No changes to route or save keys."""
from shore25 import bind, field, move

def post(arc):
    assert arc['at']==['064','068','073']
    runs={}
    for node in ('a','a0','a1','a00','a01','a10','a11'):
        rows=arc['nodes'][node]['beats']
        for i,b in enumerate(rows):
            bg=b.get('bg') if i==0 else b.get('bg',bg)
            loc=b.get('loc') if i==0 else b.get('loc',loc)
            b.update(bg=bg,loc=loc,mail25=node,dock25=i)
            if b['type']=='talk':
                b['unpair']=[j for j,s in enumerate(b['lines']) if s.startswith('n|')]
        runs[node]=rows
    a,d,p,r=[runs[k] for k in ('a','a0','a1','a11')]
    field(a[1],'v6note v6empty v6wet v6slot','退件回执 蓝绿双筒 外签投影 邮务告示',.335,
          '卜婵拿到回执，妹妹却没领到信。查清两个 36 号的站名，再看签收人一栏。','把回执跟外签比一比。旧地址停用后，信还能留多久？')
    a[2].update(brief25='收到图片就算收到信了吗？两个同号的退件筒该怎么办？')
    a[0].update(sound_on={'2':'scan','6':'tick'})
    field(d[1],'v6hole v6time v6cap','闸口原片 远站回放 湿箱外封',.283,
          '解芬只见邮箱过闸一次。查闸口的独立记录，再看远站记下的第二次分拣。','拖动回放，看看湿纸刮出的最后一峰能不能对上。')
    d[2].update(brief25='对齐原片和回放，看看能否证实第二次过闸。')
    d[0].update(sound_on={'0':'close22','3':'scan','5':'signal'})
    p[0].update(cue='step',sound_on={'5':'tick'})
    field(p[1],'v6sign v6map v6ask','授权页 公告样张 私人回件',.281,
          '有人要把两户住址都写进启事。查两份许可，看哪些消息可以让街坊知道。','替邮工拟一份寻件启事。')
    cart,corner,returning=[runs[k] for k in ('a00','a01','a10')]
    field(cart[1],'v6dur v6gate v6store','实测路线 转投钟 外箱标志',.285,
          '箱子受过潮，得平着推。查转投口还开多久、推车要走多久，再核对哪段路承得住。','验箱和签字得留足两分钟。哪条路能准时送到？')
    field(corner[1],'v6corner v6stitch v6owner','寄件原照 搭扣补线 取件联',.309,
          '两只红封都褪色了。放大左侧的原照，看断口朝向和邮戳，再核对实物与收件人手上的那一联。','找出哪一件是她的，再查她有没有权领走。')
    field(returning[1],'v6cancel v6name v6real','停用通知 取件联 实物交接',.434,
          '屏幕说邮件已经退回。先查公告原件和取件联，再对照邮工的交接记录。','通知里到底要求退回哪些信？')
    cart[0].update(sound_on={'1':'signal','4':'step'})
    cart[2].update(sound_on={'1':'step','2':'scan'})
    corner[0].update(sound_on={'1':'cloth21','4':'scan'})
    returning[0].update(sound_on={'2':'signal'})
    field(r[1],'v6hold v6outer v6no','本人答复 封口旧样 待领状态',.383,
          '两封信都留在了 36 号。家属来问，能取走哪一封？','对照两份回执，别让没答复的收件人丢了信。')

def after_court(options):
    for p,case in enumerate(options):
        for j,b in enumerate(case['beats']):
            bg,loc=b.get('bg') if j==0 else b.get('bg',bg),b.get('loc') if j==0 else b.get('loc',loc)
            b.update(bg=bg,loc=loc,dock25=j,petition25=p,time='下午')
            if b['type']=='talk':b['unpair']=[m for m,line in enumerate(b['lines']) if line.startswith('n|')]
            if p==1:b.update(deposition25={'鹿声':['望津旧港','昨夜留言','录音回放    ·    单程四十分钟']})
    seat,relay,inn=(o['beats'] for o in options)
    seat[0].update(cue='step',sound_on={'4':'tick'})
    field(seat[1],'rpchair rpmail rproom','席位记录 代交材料 计票规程',.406,
          '十一号没来，却被算进了无异议。先查座椅记录和代交的材料，再看这里能不能代人计票。','见习书记以为填了第一项就算同意。看规程到底怎么写。')
    seat[3].update(sound_on={'0':'signal'})
    relay[0].update(cue='signal',sound_on={'1':'tick'})
    field(relay[1],'rkfirst rkold rknew','发文记录 收件原号 誊录流水',.355,
          '把上午的收件台停在 09:20。同意的是哪一版？对照发文、收件和誊录的时间与编号。','算算第三站最早能在什么时候答复。两行“同意”能当两份回信吗？')
    relay[2].update(brief25='31-B 从本站发出后，至少要过几分钟才能收到答复？',relay_clock25=True)
    relay[2]['chronometry']={"base":520,"span":68,"unit":"分钟","ref":20,"pick":1,"targets":[1],"points":[[12,"旧稿回执到港","实收","rkold"],[20,"新案 31-B 发给第三站","发出","rkfirst"],[27,"旧件誊录到新案下","抄件","rknew"],[40,"暂停收件记录","回放终点","rknew"]],"choices":["只计去程，信号到达就算本站收到回应","从来件记录再减去一次单程光时","给信号留出去程和回程，暂不计处理时间"],"right":2,"diff":[12,-12,24],"out":"推算的本站时刻","title":"第三站  /  查明回信最早到站时间","purpose":"先找发出本次议案的记录。所有读数都已换成三合口站时。","rule":"第三站在十二光分外，返程走同一条路。","question":"假定第三站一收到就答复，怎样推算下限？","error":"沿着 31-B 的发文记录查。誊录和重播都没有发出新信号。","error2":"先查本站何时发出 31-B。","fault":["过了十二分钟，答复还在第三站。它还得回到三合口。","要从发出往后算。往前推只能猜上一封什么时候出站。",""],"hint":"同意哪一版看尾号。要估计答复到本站的时间，得算出信号要走几段。","hint2":"从新案发出时算起。去程十二分钟，回程同样长。"}
    clock=relay[2]['chronometry']
    assert {r[3] for r in clock['points']}=={x['id'] for x in relay[1]['spots']}
    assert clock['points'][clock['targets'][0]][0]+clock['diff'][clock['right']]-clock['ref']==relay[2]['answer']
    relay[3].update(item_labels25=['开头相同、照护款一次付清的原稿','08:52 的那封答复','第三站对分期付款的意见','写明答复 31-B 的回件'],group_labels25=['上一版  /  已经收到','这一版  /  当时未收到'])
    relay[4].update(sound_on={'0':'close22','1':'tick'})
    inn[0].update(cue='step',sound_on={'4':'scan'})
    field(inn[1],'rlpot rlroof rlhand','水舱裂口 铺位簿 分录原声',.415,
          '检查左耳断口，读铺位簿，听两个人见面前的录音。他们记得的哪部分能另找东西作证？','他们都知道怎么接水。至于谁摔过水舱，还能拿出别的证明吗？')
    inn[2].update(pair_labels25=[['二号工位补过隔热层','核对修理单'],['两人曾在同一层做邻居','核对铺位和入住日期'],['谁摔断了左耳','目前无法查证'],['两人想不想再见面','分别问本人']])
    inn[3].update(cue='tick',sound_on={'0':'water'})
    
def install(books,rare,threads,routes):
    after_court(routes['071']['options'])
    post(threads['6'])
    c=bind('063',books['063'],{0:'午后',3:'下午',5:'傍晚',9:'夜班',12:'深夜'},'dock25')
    move(c[0],'orbit','三合口 · 接驳船客舱')
    c[0].update(places={'2':'三合口 · 泊环接驳口','5':'三合口 · 二号候检厅外廊'},sound_on={'1':'close22','2':'step','5':'step','8':'signal'})
    field(c[1],'union outer republic pass chalk','邦联关表 外环关表 槐安关表 旧护照 失物托盘',.405,
          '三十一人过不了关。核对三家最新的回执，再翻一翻护照上的旧章。',
          '把护照摊开。分清过去签过的和今天仍然有效的。')
    c[1].update(ready_message='三张回执都在。哪一张谈到了皋兰到底在哪里？')
    c[2]['group_labels25']=['凭手续能确认','还得另找证据']
    c[3].update(cue='step',sound_on={'4':'cloth21','8':'tick'})
    c[4].update(sound_on={'0':'step','6':'scan'})
    c[5].update(cue='close22',sound_on={'5':'signal'})
    field(c[6],'care lane claim','共管令 航线图 去向登记',.679,
          '人刚到门口就被拦住了。查清哪条规定管就医，哪条管出境。',
          '看看值班台有没有权把全部旅客送回去。')
    c[7].update(brief25='岳站长已经叫人办遣返手续。哪份文件能叫停？')
    move(c[9],'hall','三合口 · 候检厅互助行程桌')
    c[9].update(cue='signal',sound_on={'3':'scan','6':'paper'})
    field(c[10],'route medx copyx','接驳票 就诊号 联合返乡',.502,
          '去看病的人为什么也被列入返乡名单？核对接驳票、就诊号和公示栏。',
          '按每个人这趟要去的地方安排下一程。')
    c[11]['pair_labels25']=[['抵达三合口','查最后一段接驳票'],['要去望津就诊','按就诊申请登记'],['要转往外环','先联系接收方'],['下一站还空着','留给旅客本人补写']]
    c[12].update(cue='signal',sound_on={'3':'cloth21','5':'paper','7':'tick'})
    b=bind('064',books['064'],{0:'凌晨',2:'上午',4:'午后',7:'下午',11:'傍晚'},'dock25')
    move(b[0],'hall','三合口 · 二号候检厅')
    from_port={'鹿声':['望津旧港','调档回件','已收存    ·    信号单程四十分钟']}
    b[1].update(deposition25=from_port,sound_on={'0':'signal','5':'paper'})
    field(b[2],'lesson wall map cargo','初版读册 口述登记 条约母本 泊位账',.43,
          '好几家人讲到建国，连词序都一样。他们是各自记得，还是读过同一本书？',
          '把相同的说法追到出处，再去找船真正停过的地方。')
    b[3]['brief25']='哪两份其实都引自一本书？哪两份能分清登记和靠泊？'
    b[4].update(deposition25=from_port,cue='paper',sound_on={'4':'signal'})
    field(b[5],'dates words ship','底片袋 旧手记 水箱交接',.299,
          '黎先生说照片里的人像他祖父。先别急着填姓名，查查相片在哪儿洗的，水箱又去了哪儿。',
          '把有原件的、只听人说过的、还没查清的分开。')
    b[7].update(cue='step',sound_on={'0':'scan','6':'paper'})
    b[8].update(cue='scan',sound_on={'6':'tick'})
    b[9].update(strontium25=True,group_labels25=['由检查得出','另找证人或记录'])
    move(b[11],'archive','三合口 · 历史政体阅览间')
    b[11].update(sound_on={'0':'paper','4':'signal'})
    passport=bind('065',books['065'],{0:'清晨',3:'上午',5:'午后',9:'下午',12:'傍晚'},'dock25')
    a=passport
    a[0].update(cue='scan',sound_on={'5':'paper'})
    field(a[1],'fiber press admit invoice','纤维透照 骑缝章 入学记录 仓库收据',.35,
          '麦芬去望津进修，护照却补过页。比对装订孔，再查领证记录和旧签注。',
          '哪些材料能核对麦芬本人的身份？另找两件能追到同一类纸的。')
    a[2]['brief25']='哪两件能核对持照人的经历？哪两件能核对用纸？'
    a[3].update(sound_on={'4':'cloth21'})
    a[4].update(cue='paper',sound_on={'5':'scan'})
    move(a[5],'archive','三合口 · 印刷史样本核证台')
    a[5].update(cue='step',sound_on={'1':'scan','4':'tick'})
    field(a[6],'dam cal mass','水印缺口 钢模修单 旧纸账目',.61,
          '旧刻工认得水印的缺口。找他补过的那道线，再查钢模和纸料各自的去向。',
          '二十三吨纸究竟印了多少本？找两张单子，看能不能算出来。')
    a[7]['brief25']='能对上修补线吗？买纸的重量能算出护照的本数吗？'
    a[8].update(group_labels25=['以前通过哪些关口','当时核过谁的身份','地点或实物去向'])
    a[9].update(cue='close22',sound_on={'1':'signal','5':'paper'})
    field(a[10],'caseid fold clinic','出生回执 家藏相册 就诊腕带',.609,
          '孩子有了就诊号，却过不了站门。先查她的腕带，再看窗口为什么翻出了外婆的旧档。',
          '查清外婆留下的旧件能证明什么，孩子今天进医室还需要谁确认。')
    a[11]['brief25']='外婆的经历留在哪儿？今天谁能签监护手续？'
    a[12].update(cue='step',sound_on={'1':'signal','4':'cloth21'})
    a[14].update(cue='step',sound_on={'3':'tick'})
    sky=bind('066',books['066'],{0:'夜班',2:'21:20',7:'21:53',11:'夜班'},'dock25')
    sky[0].update(cue='signal',sound_on={'4':'scan','6':'paper'})
    field(sky[1],'sky range echo room','星野原片 近标模型 副天线 展廊旧图',.237,
          '柯惟真说小时候看见了九颗星。找出他可能看见的第九点。','两台从不同地方拍过这片天。调出同一秒的两张原片。')
    for beat in sky[2:8]:move(beat,'observatory','三合口 · 双台比对舱')
    sky[2].update(cue='step',sound_on={'2':'scan'})
    field(sky[3],'aimg bimg belt oldmark','北台 舟台 测角投影 展墙残片',.26,
          '两张图的角度不一样。先查北台和舟台的原片，再核对测角记录。','把金图叠到蓝图上，找出两处看起来位置不同的光点。')
    sky[4].update(optical25=True)
    sky[5].update(optical25=True,brief25='找出来自近标方向的那一组回波')
    for beat in sky[8:]:move(beat,'observatory','三合口 · 北辰旧展复原台')
    field(sky[9],'glim child sound','窗边旧照 导览灯盘 通风录音',.59,
          '柯惟真记得一声放汽响。查旧照、灯盘和通风记录，能认出是哪扇窗吗？','把能重新查验的事和只有柯惟真记得的事分开。')
    sky[8].update(cue='step',sound_on={'4':'scan'})
    sky[10].update(group_labels25=['能另找记录核对','照他的原话记下'])
    sky[13].update(group_labels25=['观测记录','展厅档案','问当事人'])
    sky[15].update(sound_on={'1':'signal'})
    lab=bind('067',books['067'],{0:'清晨',2:'07:20',4:'07:35',8:'08:10',12:'上午',15:'上午'},'dock25')
    for beat in lab[1:8]:move(beat,'observatory','三合口 · 射电台接收库')
    for beat in lab[8:]:move(beat,'observatory','三合口 · 飞掠船检修投影')
    move(lab[8],'observatory','三合口 · 检修舱')
    lab[0].update(sound_on={'2':'tick','5':'scan'})
    field(lab[1],'pred truth report physical','轨道模型 双站测速 三地来件 测距记录',.276,
          '三张图连断线的位置都一样。先找原始测速，再查图什么时候送到。','弄清飞船什么时候经过，信号要走多久。两处接收台都有原始记录吗？')
    lab[2].update(sound_on={'0':'signal','4':'scan'})
    lab[4].update(cue='scan',sound_on={'3':'signal'})
    lab[5].update(brief25='找出飞掠后才可能收到的记录，检验皋兰的轨道')
    lab[7].update(sound_on={'4':'scan'})
    lab[8].update(cue='step',sound_on={'4':'cloth21'})
    field(lab[9],'att rad acc','姿态喷口 散热片 加速度计',.359,
          '飞船偏了，哪些变化是它自己造成的？沿船体查喷口、散热片和仪表。','把仪器读数和事后推算分开，再把整段飞掠按先后排好。')
    lab[10].update(group_labels25=['仪器直接记录','根据记录推算'])
    lab[12].update(cue='tick',sound_on={'3':'scan'})
    lab[15].update(cue='paper',sound_on={'4':'scan'})
    chart=bind('068',books['068'],{0:'清晨',2:'早班',6:'上午',10:'午前'},'dock25')
    chart[0].update(sound_on={'0':'step','3':'paper','5':'scan'})
    field(chart[1],'fourth sixth eleven mail pencil','第四版 第六版 第十一版 补寄件 制图旧物',.216,
          '顾镜尘看到两排孔痕。对一对三版图，看看从哪一版开始，图里有了皋兰。',
          '先比较新旧拍摄号。姚师傅说的那次观测，有记录可查吗？')
    chart[2].update(sound_on={'0':'paper','4':'tick'})
    chart[4].update(brief25='从北台拍下远星，到口岸收到新图，排出每一步。')
    chart[5].update(brief25='照着原孔把两版图叠好，查第十一版的依据。')
    move(chart[6],'archive','三合口 · 星图透版清点位')
    chart[6].update(cue='step',sound_on={'0':'scan','4':'tick'})
    field(chart[7],'coord office rep','星位原图 分区表 卷柜',.322,
          '“北辰近标”和“皋兰”写在同一层吗？核完原图，再查三家口岸的签收记录。','根据要查的事，选用对应的原件。')
    chart[10].update(cue='signal',sound_on={'4':'tick','5':'paper','6':'scan'})
    pier=bind('069',books['069'],{0:'午前',2:'中午',4:'午后',6:'下午',9:'傍晚'},'dock25')
    pier[0].update(sound_on={'0':'close22','4':'bell','6':'scan'})
    field(pier[2],'survey set change proof','立项卷 四项清单 延期许可 两份目录',.325,
          '第七组怎么把一个安置点写成了一颗星球？先核四份清单，再看两版目录。','把登记、核验和对外发出的材料连起来。')
    pier[3].update(brief25='四家签收的东西，可以互相作证吗？')
    pier[4].update(sound_on={'0':'tick','5':'knock'})
    move(pier[5],'archive','望津外层 · 转运格实物回访桌')
    pier[5].update(cue='step',sound_on={'5':'scan'})
    field(pier[6],'desk attach dock','留样椅 拨款凭据 泊位图',.297,
          '舟工记得出舱右拐，左手边有补水口。查离舱和收货时间，再找泊位图。','顺着货轨走一遍。先按舟工的记忆筛选，再对钟。')
    pier[7].update(berth25=True)
    pier[9].update(cue='close22',sound_on={'4':'scan'})
    vault=bind('070',books['070'],{0:'早班',3:'上午',4:'午后',8:'下午',10:'傍晚',11:'晚班'},'dock25')
    vault[0].update(cue='step',sound_on={'1':'tick','5':'scan'})
    field(vault[1],'native signal therapy return','安置簿 星历原卡 课程记录 索引说明',.23,
          '是先有了居民，还是先算出了这颗星？并排查阅北辰的入学记录和第七组留下的原卡。',
          '贺槿认出了自己的笔迹。看看这批原件各能回答什么问题。')
    vault[2].update(pair_labels25=[['北辰安置簿','哪家人住过哪儿'],['星历演算卡','算例用了什么输入'],['课程与回执','录音是否获准留存'],['索引撤销说明','哪些终端会查不到']])
    vault[3].update(cue='paper',sound_on={'2':'tick','5':'scan'})
    for beat in vault[4:9]:move(beat,'archive','望津外层 · 退卷分件舱')
    vault[4].update(cue='step',sound_on={'0':'bell','4':'scan'})
    vault[6].update(brief25='两类档案共用一个卷号。交接员说能一起领，哪张单据写明了今天能领什么？')
    vault[8].update(cue='scan',sound_on={'5':'close22'})
    field(vault[9],'worksub familyfile deliveryfile','工账原件 家属许可 送达回执',.366,
          '三合口在等听证材料。要查清是谁付钱做的演算，得把孩子们的病历一起交出去吗？',
          '为十五日的听证分件。待本人许可的，先留在舱里。')
    vault[10].update(group_labels25=['听证可直接用','等本人答复'])
    move(vault[11],'archive','望津外层 · 短驳登船口')
    vault[11].update(cue='step',sound_on={'1':'signal','5':'tick'})
    h=bind('071',books['071'],{0:'上午',5:'午前',8:'午后',12:'散庭前',13:'下午'},'dock25')
    h[0].update(places={'0':'三合口 · 二号候检厅','1':books['071']['loc']},cue='step',sound_on={'1':'signal','6':'cloth21'})
    field(h[3],'file water born delay','入境文书 旧水样 出生腕带 送达回执',.47,
          '库勒说三家都查过皋兰。查签证的附件，再比对三地收到的底稿。两个孩子的出生登记还作数吗？',
          '三家都签过字。库勒以为三家各自做过哪件事？')
    h[4].update(brief25='核实库勒说的三份报告各自用了哪份资料。')
    move(h[5],'court','三合口 · 听证厅第一排')
    h[5].update(cue='tick',sound_on={'1':'cloth21','6':'scan'})
    field(h[6],'pay teach wrong','银行入账 夜校原簿 更正办法',.447,
          '黎先生的养老金能照领吗？先查这一排扶手上收到的银行回单，再翻开夜校原簿，查阅申诉办法。',
          '要办的事有四件。哪些能当场办，哪些得另外登记？')
    h[7].update(pair_labels25=[['黎先生来领养老金','核对银行缴费流水'],['旅客申请明早就诊','刷本人有效证件'],['校友想把夜校的事补上','附上本人补述'],['住客投诉有人擅自干预记忆','单独立案受理']])
    h[8].update(group_labels25=['列入公示事实','待核，不作定论'],item_labels25=['旧档所载的轨道与实测不符','银行能查到黎先生历年的缴费','两名孩子出生在外环分娩站','来作证的三位校友当年都在同一个班','牙里的锶来自北辰那一条河','三份入境文书引用了三次独立观测'])
    for part in h[9:13]:move(part,'court','三合口 · 三方公开听证厅')
    h[9].update(sound_on={'0':'scan','1':'tick','5':'paper'})
    h[12].update(cue='signal',sound_on={'3':'pencil'})
    for part in h[13:]:move(part,'hall','三合口 · 听证厅门外')
    h[13].update(cue='step',sound_on={'2':'tick'})
    h[15].update(cue='signal',sound_on={'3':'paper','5':'scan'})
    care=bind('072',books['072'],{0:'清晨',2:'上午',4:'午后',5:'晚间',8:'晚间',13:'夜班'},'dock25')
    move(care[0],'clinic','三合口 · 四层访谈室')
    move(care[1],'clinic','三合口 · 四层访谈室')
    care[0].update(cue='close22',sound_on={'1':'tick','5':'step','7':'tick'})
    field(care[2],'bridge book uid shore label','访谈原声 旧读本 授权两联 急救簿 饮水杯',.465,
          '三个人都说桥下有九级台阶。对照他们的原话和小时候读的书，再查当年的登记、急救簿。','贺槿说两联都签过字。把存档的那份拿给她看。')
    care[3].update(brief25='贺槿说两联一起交过。对照原始记录，哪一项还缺许可？')
    care[4].update(brief25='从三段访谈出发，找出相同细节的另一种来源，再找一件能单独证实落水的记录。')
    move(care[5],'clinic','三合口 · 四层休息舱')
    care[5].update(cue='step',sound_on={'0':'tick','4':'knock'})
    field(care[6],'self old treat','留存申请 同学回信 儿科复诊',.489,
          '麦芬想把歌留下。查她刚才同意了什么，再问老同学和医务室各自能作什么证。','有的事她想留下，有的另有人记得。有的她还没想好。')
    care[7].update(group_labels25=['她想留下的','有旁证的事','还没定下来'])
    move(care[8],'clinic','三合口 · 自愿复核室')
    care[8].update(cue='step',sound_on={'0':'scan','3':'tick','5':'cloth21'})
    field(care[9],'only time fee','报名表 补登页 补助通知',.414,
          '签收一本书就算报名了？查清报名、补登和领取补助，分别要签什么。','一位家长确实签过名。她当时答应的是什么？')
    care[10].update(pair_labels25=[['想参加识字课','本人自愿报名'],['事后补登，没有见证人','另查补登的依据'],['申请住宿和照护','照常办，不附加条件'],['想留下小时候的回忆','只留本人指定的部分']])
    care[12].update(sound_on={'0':'cloth21'})
    care[13].update(sound_on={'0':'paper','3':'pencil'})
    med=bind('073',books['073'],{0:'16:00',2:'16:06',5:'16:09',6:'16:14',8:'16:23',9:'傍晚',13:'换班前'},'dock25')
    med[0].update(sound_on={'1':'close22','2':'step','4':'cloth21','5':'paper'})
    field(med[2],'hide prompt outpost copy','停用令 自动提示 外环绿灯 就医凭证',.418,
          '引导员刚广播说东外环也停用了。查停用令和绿灯的收发时间，看看他依据的是什么。','绿灯亮过了。引导员能据此向旅客保证什么？')
    med[3].update(brief25='核对绿灯上的两处时间。广播里哪句话得更正？')
    move(med[6],'ward','三合口 · 四层东口接驳座')
    med[6].update(cue='close22',sound_on={'2':'scan','5':'tick'})
    field(med[7],'drug door faildrug','保温匣 床位表 导航记录',.37,
          '今天换过床。对比出库签、床位和断线的导航图。药匣上哪一项得请护士另行核对？','谁能读全号？把交药和报修两件事都安排好。')
    med[8].update(sound_on={'0':'scan'})
    move(med[9],'ward','三合口 · 临检室休息舱')
    med[9].update(cue='step',sound_on={'0':'tick','5':'cloth21'})
    field(med[10],'selfreport relletter carepers','个人口述 外环来信 回访预约',.452,
          '麦芬想起了两个字。查她的原话、亲属的来信和回访预约。她同意做哪些事？','来信可以说明过去的事。眼下呢？')
    med[11].update(pair_labels25=[['麦芬一时唱不出什么','听她自己的口述'],['母亲在坡顶做过什么','查昨天寄来的家信'],['今晚还要不要照护','照常接诊'],['是否重听私人录音','先征求她的意见']])
    med[13].update(sound_on={'0':'pencil','3':'step'})
    garden=bind('074',books['074'],{0:'清晨',2:'上午',8:'午后',12:'换班时',13:'离站'},'dock25')
    garden[0].update(cue='cloth21',sound_on={'3':'step','6':'pencil'})
    field(garden[2],'account route keep reach','招工记录 本人签字 申诉两联 断线推演',.453,
          '麦芬想把歌留下，老师傅希望别人查不到旧案。查本人签过什么，再看看全部断线会影响谁。','按本人请求和法庭的权限，把这六项分开办。')
    garden[3].update(group_labels25=['本人申请限制','法庭留作凭据','在场的人无权代办'],item_labels25=['按本人申请关闭雇主的查询','麦芬换住处后继续停用提示','留存未获同意就启用记忆辅助的记录','封存家属申诉和当年的证词','替所有病人撤回证词','一并撤销外站的就医凭证'])
    garden[4].update(cue='step',sound_on={'0':'cloth21','6':'paper'})
    garden[6].update(brief25='他怕旧名被人搜到，也怕日后重审找不到当年的笔录。')
    garden[8].update(cue='close22',sound_on={'2':'scan','5':'tick'})
    field(garden[9],'limit leak rights','封存令 读取记录 班表更正',.36,
          '旧案已经封存，领班还知道他坐过牢。把封存令的日期跟排班台的记录对一对，查清明早的班为什么没了。','哪一步现在就能办？想想雇主还读得到什么，哪件事得等复核。')
    garden[10].update(brief25='明早的船还没开。先别让排班台再划掉他的名字，也得给复核留出凭据。')
    garden[11].update(cue='stamp',sound_on={'2':'paper','3':'step'})
    garden[12].update(cue='wind',sound_on={'0':'tick','5':'cloth21','9':'paper'})
    garden[13].update(cue='close22',sound_on={'0':'pencil','4':'tick','7':'signal','9':'pencil'})
    garden[14].update(cue='cloth21',sound_on={'0':'bowl'})
    assert c[0]['lines'][6].startswith('岳守宁|') and b[1]['lines'][1].startswith('鹿声|')


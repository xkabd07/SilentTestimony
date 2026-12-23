extends "res://ui/ink.gd"
# Authorized readings, in local order on each object. The two saved actions
# open the two source layers. No case outcome or new evidence is stored here.
# [art, focus x/y, magnification (plate width), three visible columns,
#  path through columns, questions, wrong comparison, source limit]
const SOURCES={
	"072.book":["portinterview25",.39,.58,4360,
		[["书中插画","桥身"],["旧课录音","领读者"],["今日访谈","麦芬"]],
		[0,1],["麦芬和柯惟真都说有五个桥孔。哪一份材料显示的孔数跟他们说的不一样？","哪一份材料在两人接受访谈以前，就可能让他们听过“五个孔”这种说法？"],
		"把桥拱下透光的地方数一遍。再比对两段话是谁、什么时候说的。","插画有三个孔。旧录音里说的却是五孔。相似的描述可能是跟读学来的，不足以认出是哪一座桥。"],
	"R071.rlpot":["portinn25",.251,.438,2810,
		[["断口","左耳断裂"],["封边凹痕","旧二号印"],["侧壁舱号","门房借用签"]],
		[1,2],["沿裂缝扫描到隔热层。谁修过？找出工位留下的标记。","想知道这只水舱借去了哪间房，得拿哪个编号去门房查？"],
		"左耳断过，不能据此认出修理工位。","智核可以读出旧漆底下的压痕，再用舱号核对借用签。登记只到房号，谁拿的、谁摔的，都不能靠扫描补出来。"],
	"T6.v6corner":["stitchroom20",.18,.55,5048,
		[["封角","三股断丝"],["外封","邮戳"],["图框","留照时间"]],
		[0,2],["两件红纸都褪色了。点出跟实物一样，朝右上方分开的断口。","如果照片是今天看过实物才拍的，就不能拿来认件。哪一处能排除这种可能？"],
		"断丝在红纸边上。要查先后，得看什么时候留的照片。","交错的三股断丝和外封的补线都能比对。邮戳还得跟取件人手里的凭证核对。"],
	"T6.v6hole":["portmail25",.495,.53,2050,
		[["闸口","独立采样"],["三组脉冲","宽度不同"],["末峰之前","三秒空白"]],
		[2,0],["湿纸刮过闸口前，信号中断了多久？看最后一个小峰。","回放台也能重放这一段。哪里能留下箱子经过时的原始读数？"],
		"先找最后一个小峰前的平线。最高峰的位置帮不了你。","感光片独立于回放台，记录遮光的强度。亮度曲线能核对过闸经过，不能用来辨认收信人。"],
	"070.signal":["ringfolio25",.399,.65,3080,
		[["原片","第四版照野图"],["引力演算","模拟质量输入"],["实测台号","空白"]],
		[1,2],["查卡片背面。引力演算用的质量从哪儿来？","若把算例当成一次观测，应该能在哪一栏找到负责的台站？"],
		"照野图画的是星位。想知道质量是计算假设还是实测值，得看演算的输入。","侧光扫过压印，亮度变化能还原字迹。空白只说明卡片没有记录台号。"],
	"T5.v5sill":["warmalley25",.206,.664,2380,
		[["外台阶","干燥"],["门内侧","半圈水线"],["暖气旁低槽","最早湿痕"]],
		[0,2],["水要是从院门淌进屋，先要漫过哪儿？点现场的位置，查那时有没有水。","往回看，水线刚出现时，哪一处已经湿了？"],
		"门内有水，还不能推断是从门外流来的。看门外那几级台阶。","智核回放拍下的表面湿痕。门后的水来自哪条管，得另查泵房记录。"],
	"062.contact":["signedpalm",.717,.526,2670,
		[["辨认记录","四层袖口"],["许荫","领证时验锚"],["闻庭川","旧档验锚"]],
		[1,2],["把这次的两项读数和旧档重合。谁的记录两项都对得上？","死亡通告用了另一个名字。核对这个人的旧档，看看哪一项对不上。"],
		"大衣可以借给别人穿。法医给了两项读数，旧档里也得有这两项。","条纹和刻度是两次核验结果的示意图。法医只比对锚摘要和写入次数。没有调取记忆，也没有改写身份锚。"],
	"T5.v5machine":["canalfoot25",.5,.434,1600,
		[["木脚前端","木纹"],["旧扣","两枚铆钉"],["蓝线","两道并排"]],
		[1,2],["这只木脚上还留着哪件旧配件？点实物看看。","容筝记得线是从扣下穿的。看它们从哪儿出来。"],
		"同一批机器外壳相同。认这一台，要对上修补时留下的旧扣和线。","木脚上留着旧扣，两道蓝线都从扣下穿过。照片能帮容家认出机器。要领回去，还得看借据。"],
	"061.oldpass":["routevault25",.804,.452,3200,
		[["转交","允许"],["签发","禁止"],["证号","另验"]],
		[1,0],["工位签能直接开出死亡证明吗？选一项操作，在试验柜里核对。","一号签没有权限。会不会换一枚就行？点柜上的另外两枚白签复试。"],
		"试过一枚，只能知道这一枚能做什么。要查同组的其他签，仍须逐一试过。","三枚签都能转交，却都不能签发死亡证明。柜里只保存签号，没记是谁拿的。"],
	"061.receipt":["routelab25",.397,.513,5570,
		[["入站记录","外部报告"],["边签记号","三笔"],["本地采样","未找到"]],
		[0,2],["要知道记录是从哪儿送来的，先看封套上的哪一项？","柜子自己报过这次停机吗？找一找原始读数。"],
		"三笔记号能追查谁拿过它。要查哪一站写的，得看接收时留下的记录。","红签随外封走。转发同一个事件号，不会让本地设备多出一次采样。"],
	"R060.rktag":["nearread25",.501,.505,1840,
		[["收回的旧件","M03"],["报警记录","M03"],["近场读数","M09"]],
		[2,1],["要认出杜胜现在戴的腕带，先看哪一处？","要和他戴的腕带比对，该调哪条记录？"],
		"识别腕带时先贴近实物。收回的那只已经离开了杜胜的手腕。","检修台能读到腕带里的序号。它不会告诉你，换带后哪个系统还在沿用旧号。"],
	"058.glove":["frostlane25",.159,.51,4400,
		[["盒盖 · 甲区","平行斜纹"],["盒盖 · 乙区","弧纹交叠"],["盒内 · 丙区","无可测新印"]],
		[0,1],["工作手套有成排的斜纹。在盒盖上找一处相同的纹路。","要把袁师傅的接触分到不同时间，得查哪一处留下的指印？"],
		"门框的橙边和封签不算印纹。找间距和方向都相同的一排斜纹。","掠光能显出接触过的痕迹。盒盖没有记录接触时间。仅凭这些指印，不能判断谁在一点二十掀过盖。"],
	"058.bolt":["frostbench25",.5,.51,2300,
		[["外门","门框触点"],["内闩","复位弹件"],["试灯","外门灯"]],
		[1,0],["试试弹件完好和卡住时，从里面按闩各会怎样。","哪一处接通了外面的绿灯？点图中的部件。"],
		"只换弹件再按一次。对比按闩前后，灯在哪一刻熄灭。","这是空柜模型。它能检验复查的方法。三号柜当晚的状态还得查实物和检修记录。"],
	"056.press":["stores20",.878,.615,3540,
		[["签名栏","逐项签过"],["大字标题","341 天"],["删减栏","各有占比"]],
		[0,2],["要问当时改过这份稿的人，应该从哪里查起？","要看哪类案子漏得最多，哪一处能找到统计依据？"],
		"标题只写连续多少天。找修改时各自留下的记录。","比例是每类被删去的份额。要查伤者的姓名，仍得调看当时的案卷。"],
	"055.cast":["brakerack25",.18,.5,3240,
		[["批号","出库登记"],["称台","采样号"],["照片","装台位置"]],
		[2,1],["在两张附件上找同一个摆歪的零件。点其中一张就能对照。","照片一样，秤有没有再称一次？核对第二批的原始记录。"],
		"按规格做出来的制动板都长得像。找摆放方向与漆边的位置。","称台每次重新称量都会另发采样号。批号由仓库填写，补报一次也能换号。"],
	"031.exec":["tugtray25",.522,.554,2710,
		[["本地执行","18:10"],["新停火告知","未取得"],["引导室","另有回执"]],
		[0,1],["要把交火放进时间线，先找发生动作的那一栏。","执行时，这个地方掌握了新的停火消息吗？"],
		"另一处后来收到的消息，不能倒填进这里。","同一时刻，各处能用的消息可能不同。智核只读本机留存。"],
	"031.read":["tugtray25",.793,.454,2660,
		[["调度端","18:19"],["引导室","18:16"],["链路耗时","14 分钟"]],
		[1,0],["拖船要查对方最早何时拿到函。先找第一处收到原函的地方。","哪一处把收到的函登进了调度簿？"],
		"链路计的是路上走了多久。收件和登记还各有一次记时。","共用时标可以比先后。登记簿里多出的几分钟不属于链路。"],
	"032.mirror":["beaconbay25",.208,.53,3970,
		[["舷窗","霜层"],["近处灯号","明暗交替"],["远星","两班可见"]],
		[2,1],["船换过位置。要把两班的视线对齐，先选一处几乎不动的参照。","对好方向以后，哪个目标的变化能拿去和灯记比？"],
		"霜附在舷窗上，跟船一起移动。看向远处。","只取无遮挡的部分。图上留白的地方，智核也看不见。"],
	"032.broadcast":["beaconbay25",.49,.553,3980,
		[["转发时标","两次不同"],["原始批号","两次相同"],["换灯以后","未附新测"]],
		[1,0],["两份广播可能抄自同一批资料。先查哪一项能认出底稿？","既然底稿相同，哪一项还能说明为什么先后听到了两回？"],
		"再播一次有自己的时间。测量有没有重做，得看原始批号。","转发不会刷新原始测量。换灯以后的位置还要另测。"],
	"033.old":["deedhall25",.23,.504,3670,
		[["签发","11839 年"],["原令","已截止"],["见证","当年已签"]],
		[2,1],["有人说当年没请人来作证。找出能核对这句话的一处。","既然有人见过原件，今天还能用吗？找出管期限的一栏。"],
		"知道了哪年签发，还得分别查在场见证和有效期。","见证签名只对当时生效。没有续签记录，智核不会自动续期。"],
	"033.gap":["deedhall25",.799,.499,3690,
		[["原端","已退出"],["新端","未见到达"],["第三端","取得旧件"]],
		[0,1],["要看许可有没有交接上，先找已经让出位置的那一端。","哪一端必须自己签收，才能证明接上了？"],
		"第三端拿到的是旧关联件，替不了另一处的到达回执。","一端退出，另一端不一定接上。空白也不能用作拒收证明。"],
	"034.send":["poguangtray25",.223,.521,2800,
		[["存根内容","停止抵抗"],["收件确认","未附"],["发端时标","16:06"]],
		[2,1],["船方说自己赶在开火前发出了函。先取船上记的时间。","要证明另一端在当时也看到了，存根应该附哪一项？"],
		"函上写了什么、几时发走、几时收到，是三件事。","只能看到本船准许调阅的副联。收件记录须去接收端查。"],
	"034.receiver":["poguangtray25",.4,.512,3220,
		[["本地附注","敌意"],["到达","16:20"],["原函正文","停止抵抗"]],
		[2,0],["两段话的意思相反。哪一段随函从船上发来？","哪一段是在收到原函以后才加上去的？"],
		"时标说明何时收到。分清谁写的话，要看它附在哪一层。","原函与附注分别留档。把本地附注写进原函会改变证言。"],
	"034.act":["poguangtray25",.806,.55,3110,
		[["判读状态","持续敌意"],["人工签署","空白"],["执行","16:21"]],
		[0,1],["先找出执行时系统内部的判断。","有人说当时经过人手确认。要核实，得看哪处？"],
		"执行时刻不能替人签名。分别查系统当时怎样判、谁签了字。","这里只能查记录有没有署名。留空并不能证明现场无人。"],
	"035.dressing":["mendtray25",.211,.526,2730,
		[["首诊见证","已签名"],["入院交接","已有敷护"],["最初经手人","空白"]],
		[1,2],["白序到院前就包扎过吗？先找送到门口时两班都见过的情况。","要知道谁在桥上包扎，还缺哪一栏？"],
		"首诊见证人只看见入院时的伤。往前找接救时留下的记录。","封样可以隔袋读取，签名另查移交联。不能凭敷料倒推出经手人。"],
	"R035.rpload":["visithat25",.5,.51,2470,
		[["到站联","江萤"],["截取尾号","072"],["到站联","江鹭"]],
		[0,2],["家属报到联写着「江萤」。找出与它同船的到站联。","哪一艘船接回了另一位聂师傅？"],
		"两份回执的末三位都一样。用家属亲手抄下的船名找。","准阅时能查整串到站号，公开通告只显示尾号。不能用尾号认人。"],
	"R035.rpnotice":["visithat25",.804,.51,2670,
		[["汇总用项","聂 · 072"],["刊登数","1 人"],["来源船","未带入"]],
		[0,2],["前台把两份登记并成一条，当时拿什么认人？","如果要把两条重新分开，能从原联补回哪一项？"],
		"「一人」是汇总结果。校样上方的两条线，在这里合成了一条。","校样保留了汇总时用的条件。公开前须撤回错条，各家的联系方式仍不公开。"],
	"R035.rkbox":["visitstock25",.502,.518,2380,
		[["栏岗","签收计划板"],["辅库","逐箱点收"],["急救主区","本批未签"]],
		[1,2],["哪一处见过这三只箱子，能按箱号点清实物？","要销去这批送水任务，最后还缺哪里的回执？"],
		"栏岗签的是计划。沿着箱号查，谁点了货、谁还在等？","主区门开过也可能是接别的货。对准同一批箱号，再查谁在场。"],
	"036.full":["hearingloop25",.278,.568,4650,
		[["外区摘录","另行剪辑"],["本地甲台","有整段"],["本地乙台","有整段"]],
		[1,2],["用甲台的整段录音作底。哪一份可以先放到主轨？","哪一份能独立核对开头与结尾有没有被剪掉？"],
		"两台各自存下了完整的收件。剪过的版本不能补齐开头和结尾。","收件地点和说话地点可能不同。两段内容吻合，仍需现场的人认位置。"],
	"036.stop":["hearingloop25",.732,.573,4190,
		[["外站影响","另案查证"],["井侧换班","维护席 M-13"],["外线","暂时停用"]],
		[1,2],["先查是谁的席位在办理交接。","同页还记了一项当班动作。找出当时停了什么。"],
		"换班页能查本班做了什么，外站后来怎样得另问。","交接表按席位记名。谁真到了岗位，还要同当班人核对。"],
	"037.aid":["triagevault25",.244,.602,3540,
		[["接救联","已有敷护"],["领料批次","未记"],["首诊","仍见敷护"]],
		[0,2],["想知道临时敷护出现在什么时候，先查救援交接时的记录。","病人进入帘内后，还有谁亲眼见过敷护？"],
		"领料批次无法证明哪一刻用过。找两次有人见到的记录。","两次见到敷护足以排出先后，精确用时和最初接触人都要另查。"],
	"037.signal":["triagevault25",.488,.55,4040,
		[["事前授权","失能时求助"],["外站","尚无回执"],["站内两端","各有收件"]],
		[0,2],["白序能亲自确认哪项设置？","他失去应答以后，哪项记录能证明真的有人收到了？"],
		"授权能说清触发条件。只有收到消息的一方才能开出回执。","本地回执不会替外站签收。发件时间也不能用收件时间代填。"]
}

const TINT=Color("abdde9")
const BASE=Color("08152c")
const GUIDE=Color("ffca79")
var denied=-1
var demo=-1.
var unit
var key_reader

func rights():
	if not key_reader:key_reader=preload("res://world/pass_reader25.gd").new(g)
	return key_reader

func freezer():
	if not unit:unit=preload("res://world/freezer25.gd").new(g)
	return unit

func reset():
	denied=-1
	demo=-1.
	if unit:unit.reset()

func active(b):
	return b.get("tool","")=="reading" and SOURCES.has(b.get("rdg",{}).get("key",""))

func hint(b):
	var row=SOURCES[b.rdg.key]
	if b.rdg.key=="058.bolt":return freezer().hint(b)
	if b.rdg.key=="061.oldpass":return rights().hint(b)
	if b.rdg.key=="058.glove":return row[6][b.step]
	if b.rdg.key=="R060.rktag":
		return "点腕带的绿色读窗，或在下方选一项核对。" if b.step==0 else "哪份记录指出了报警的是哪只腕带？"
	if b.rdg.key=="055.cast":
		return "比较开口的方向，选中摆歪的那一块。" if b.step==0 else "核对哪一行，能判断称台有没有再取一次样？"
	return row[7] if b.step==0 and denied>=0 else row[6][mini(1,b.step)]+"　选下方相应的读数。"

func choose(d,b,part):
	if b.rdg.key=="055.cast" and b.step==0 and part.begins_with("load"):
		if part=="loadB5":part=d.current()
		else:part="readout0"
	if part=="example" and b.step<2:
		demo=g.time if demo<.0 else -1.
		b.rdg.info=false
		g.sound.fx("tick",.42)
		return true
	if part=="info":demo=-1.
	if b.rdg.key=="058.bolt" and freezer().act(self,d,b,part):return true
	if b.rdg.key=="061.oldpass" and rights().act(self,d,b,part):return true
	if b.step>=2:return false
	if part==d.current():
		b.step+=1
		b.note=""
		b.wrong=.0
		reset()
		g.sound.fx("scan",.51,1.+.055*b.step)
		g.reset_focus()
		g.checkpoint()
		return true
	if part.begins_with("readout") and part.length()==8 and part[7] in ["0","1","2"]:
		denied=int(part[7])
		b.note=("这一块摆得很正。再看看哪一块没有对齐。" if b.step==0 else "这项由仓库或厂家填写。找电子秤留下的编号。") if b.rdg.key=="055.cast" else "请换一处读数。已核准的部分不受影响。"
		b.wrong=1.9
		if b.rdg.key=="058.glove":
			b.note="盒内没有新印。请看盖子上的掠光图。" if denied==2 else "手套留下整排斜纹，指腹留下的是弧线。"
		if b.rdg.key=="072.book":
			b.note="再看看，哪一处不是五个孔？" if not b.step else "今天的证词不能解释两人小时候听过什么。"
		if b.rdg.key=="R071.rlpot":
			b.note="看旧漆下面封边时压出的印。" if not b.step else "工位号只能查修理单。要找门房登记的舱号。"
		if b.rdg.key=="T6.v6hole":
			b.note="最后一个小峰前有一段平线。先数那段空了几秒。" if not b.step else "要找过闸时留下这条线的地方。"
		if b.rdg.key=="070.signal":
			b.note="先看质量从哪儿来。星位图上只有位置。" if not b.step else "要找的是能追查原始测量的台站编号。"
		if b.rdg.key=="T5.v5machine":
			b.note="木脚换过，压在木头上的配件还留着。" if b.step==0 else "顺着扣边往右上看，有几道线穿出来？"
		if b.rdg.key=="T5.v5sill":
			b.note="先看进屋之前必经的那几级。" if b.step==0 else "水线到门内以前，墙边哪一处先湿了？"
		if b.rdg.key=="062.contact":
			b.note="袖口只能帮许禾认衣服。" if denied==0 else "把两行的条纹和刻度都对齐看一遍。"
		if b.rdg.key=="R060.rktag":
			b.note="先看腕带贴近读台时显示的编号。" if b.step==0 else "旧件确实收回了。看看发出警报时用的编号。"
		demo=-1.
		g.sound.fx("fault",.41,.93)
		return true
	return false

func origin(row):
	var size=g.tex(row[0]).get_size()
	var wh=size*(float(row[3])/size.x)
	var shift=Vector2(527,383)-wh*Vector2(row[1],row[2])
	# The canvas to the right belongs to the reader's controls. Centre
	# evidence on the viewfinder, even on the far right of a small tray.
	return Rect2(shift.clamp(Vector2(1140,H)-wh,Vector2.ZERO),wh)

func exposure(row):
	var r=origin(row)
	rect(0,0,W,H,BASE)
	draw_tex(row[0],r.position.x,r.position.y,r.size.x,r.size.y)
	if row[0]=="stitchroom20":
		g.draw_set_transform(r.position,0.,r.size/Vector2(1860.,846.))
		g.stage.dock().fold_glass(Color.WHITE,0.)
		g.draw_set_transform(Vector2.ZERO)
	if row[0] in ["portmail25","ringfolio25","portinn25"]:
		g.stage.dock().lab(row[0],r,Color.WHITE)
	if row[0]=="nearread25":
		center("M09",412,398,230,43,MINT,"mono")
	if row[0]=="routelab25":
		g.draw_set_transform(r.position,0.,r.size/Vector2(1860.,846.))
		g.stage.shore().relay_room().imprint(1.,Color.WHITE)
		g.draw_set_transform(Vector2.ZERO)
	if row[0]=="brakerack25":g.stage.shore().equipment(row[0],r,Color.WHITE)
	g.stage.cot().lettering(row[0],r)
	if row[0] in ["hearingloop25","triagevault25","beaconbay25","deedhall25"]:
		g.stage.ice_bay().station(row[0],r,Color.WHITE)
	gradient(0,0,W,207,fade(BASE,.96),fade(BASE,0.))
	gradient(0,452,W,261,fade(BASE,0.),fade(BASE,.99))
	rect(0,713,W,187,BASE)
	gradient(956,0,183,H,fade(BASE,.0),fade(BASE,.98),true)
	rect(1139,0,W-1139,H,BASE)
	var focus=r.position+Vector2(row[1],row[2])*r.size
	corner(focus.x-277,focus.y-164,554,328,fade(LIT,.71),23.,1.7)
	# A scan follows the surface once. No looping pulse over a witness's face.
	if g.cfg.motion and g.bench.reading.elapsed<1.31:
		var phase=clampf(g.bench.reading.elapsed/1.31,.0,1.)
		var y=focus.y-163.+326.*phase
		var power=sin(PI*phase)
		ln(focus.x-276,y,focus.x+276,y,fade(MINT,.9*power),2.)
		gradient(focus.x-276,y-68,552,68,fade(MINT,.0),fade(LIT,.23*power))

func lesson_demo(x,y,w):
	var v=fposmod(g.time-demo,6.) if g.cfg.motion else 4.
	txt("练习　/　飞船上有几扇舷窗？",x,y,20,SUN,"bold")
	txt("旧课读到“三扇”。点出有出入的图。",x,y+41,20,PAPER)
	var pick=v>2.
	for i in 2:
		var cx=x+95.+i*195.
		var c=MINT if pick and not i else PALE
		corner(cx-79.,y+69,158.,58.,c,10.,2.)
		for j in 2+i:circle(cx+33.*(j-.5-.5*i),y+98,10.,c,2.)
	if pick:fit("图上两扇，领读说三扇。记下差别。",x,y+178,w,20,TINT)
	else:dia(x+lerpf(295.,95.,smoothstep(.1,1.86,v)),y+99.,6.,SUN,true)

func sample(x,y,w):
	# Independent worked example. No action below is dispatched to the case.
	var v=fposmod(g.time-demo,5.6) if g.cfg.motion else 3.6
	txt("演示　/　试用件",x,y,19,SUN,"bold")
	txt("找出哪一处签收了样品。",x,y+41,21,PAPER)
	for i in 2:
		var cx=x+77.+194.*i
		var on=i==1 and v>2.
		circle(cx,y+92.,10.,MINT if on else PALE,2.)
		if on:disc(cx,y+92.,5.,MINT)
		center(["寄件台　已发","前台　已收"][i],cx-85,y+139.,170.,20,MINT if on else PALE,"bold")
	if v<2.:dia(x+lerpf(77.,271.,smoothstep(.2,1.78,v)),y+92.,6.,SUN,true)
	else:fit("选「前台」。寄件台只能证明发出。",x,y+184,w,20,TINT)

func load_example(x,y):
	# Rehearsal with a different arrangement. No event is sent to the file.
	var v=fposmod(g.time-demo,5.8) if g.cfg.motion else 3.5
	txt("演示    /    找相同的摆法",x,y,20,SUN,"bold")
	for j in 2:
		for k in 3:
			var p=Vector2(x+61.+116.*k,y+49.+55.*j)
			var theta=.76 if k==1 else .0
			var c=MINT if k==1 and v>1.9+j*.36 else PALE
			g.draw_arc(p,18.,.64+theta,TAU-.64+theta,28,c,5.,true)
			if k==1 and v>1.9+j*.36:corner(p.x-29,p.y-24,58,49,c,9.,1.8)
	if v<=1.9:dia(x+55.+122.*smoothstep(.0,1.87,v),y+49,6,SUN,true)
	else:fit("两排中间那块都偏了。点一下即可。",x,y+161,398,20,TINT)

func loads(d,e,b):
	var review=b.rdg.view
	var row=SOURCES[b.rdg.key]
	var first=b.step==0
	var stage=mini(b.step,2)
	rect(0,0,W,H,BASE)
	var kit=g.tex("brakerack25")
	image_part("brakerack25",Rect2(Vector2.ZERO,kit.get_size()),Rect2(-100,0,1990,910),Color(.26,.32,.44))
	gradient(0,0,W,256,BASE,fade(BASE,.36))
	gradient(0,506,W,354,fade(BASE,.31),BASE)
	gradient(913,0,221,H,fade(BASE,.0),BASE,true)
	rect(1134,0,W-1134,H,BASE)
	txt("仓储智核    /    出库附件比对",66,147,22,LIT,"bold")
	var highlight=-1
	for j in 2:
		var ox=53.+513.*j
		txt("第一批    /    批号  A-17" if not j else "第二批    /    批号  B-21",ox+7,201,23,PAPER,"bold")
		draw_tex("sixbrake25",ox,224,488,275)
		for k in 6:
			var x=ox+40.+134.*(k%3)
			var y=239.+123.*floori(k/3.)
			var id="rc:load"+("B" if j else "A")+str(k)
			if not j and k in [0,5]:id="rc:readout0" if not k else "rc:"+d.current()
			if first and hit(id,x,y,134,123):highlight=k
	if not first:highlight=5
	if highlight!=-1:
		for j in 2:
			var c=MINT if not first else GUIDE
			corner(93.+513*j+134*(highlight%3),239.+123*floori(highlight/3.),134,123,c,18.,3.4)
	if first:
		txt("装台照片    /    局部比对",64,595,23,LIT,"bold")
		ln(64,621,397,621,LINE)
		txt("每块板都有同样的开口。",66,668,22,PAPER)
		txt("比较它朝着哪一边。",66,707,22,PAPER)
		if highlight>=0:
			image_part("sixbrake25",Rect2(104+465*(highlight%3),49+401*floori(highlight/3.),458,410),Rect2(478,539,252,226))
			image_part("sixbrake25",Rect2(104+465*(highlight%3),49+401*floori(highlight/3.),458,410),Rect2(765,539,252,226))
			center("甲",474,795,255,19,LIT)
			center("乙",764,795,255,19,LIT)
		else:
			txt("把光标移到制动板上",505,626,28,PAPER,"heading")
			txt("两边会同时放大相同的位置。",505,677,21,LIT)
	else:
		var labels=["仓库批号","称重采样号","出厂号末六位"]
		var a=["A-17","W 4816","004 952"]
		var z=["B-21","W 4816","004 952"]
		for j in 3:
			var yy=538.+75.*j
			var id="rc:"+d.current() if j==1 else "rc:readout"+str(j)
			var hi=not review and hit(id,59,yy-41,993,67)
			var col=MINT if review and j==1 else GUIDE if hi else TINT
			ln(63,yy+28,1041,yy+28,fade(col,.51),1.3)
			txt(labels[j],85,yy+4,23,col,"bold")
			center(a[j],331,yy+5,210,27,PAPER,"mono")
			center(z[j],702,yy+5,210,27,PAPER,"mono")
			if hi or (review and j==1):corner(63,yy-37,978,61,col,16.,2.8)
		txt("末六位只显示照片中斜放的那一块。",83,772,20,PALE)
	var x=1112.
	fit(e.name,x,176.,416.,31,PAPER,"heading")
	fit(e.source,x,217.,416.,20,TINT)
	for j in 2:ln(x+j*216.,249.,x+j*216.+201.,249.,MINT if stage>j else PALE,2.6)
	txt(["查照片","查称重","回看附件"][stage],x,307,23,GUIDE,"bold")
	para(row[8] if review else row[6][stage],x,359.,417.,25 if g.cfg.size==2 else 23,38,PAPER,"serif",4)
	if review:
		pill("rc:item","回到摘录",x,701,243,57,true)
	elif demo>=.0 or b.rdg.info or denied>=0:
		if demo>=.0 and not b.rdg.info:load_example(x,528)
		else:para(row[8] if b.rdg.info else row[7] if first else "批号由仓库填，出厂号刻在板上。哪一行是秤自己写的？",x,534,405,22,34,TINT,"ui",5)
	else:
		para("摆放的角度会变。找开口方向和其他五块不同的那一块。" if first else "仓库补单可以换批号。出厂号跟着零件走。哪一项会在每次过秤时更新？",x,534,405,21,33,TINT,"ui",5)
	if not review:
		pill("rc:example","收起演示" if demo>=.0 else "操作演示",x,719,172,46)
		pill("rc:info","收起注释" if b.rdg.info else "称台原理",x+183,719,182,46)
	if b.note=="":txt("点选实物或读数       方向键选择   /   确认键比对" if not review else "回看不会改动摘录。",268.,846.,19,PALE)

func draw(d,e,_v,b):
	if b.rdg.key=="061.oldpass":
		rights().bench(self,d,e,b)
		return
	if b.rdg.key=="058.bolt":
		freezer().board(self,d,e,b)
		return
	if b.rdg.key=="058.glove":
		freezer().traces(self,d,e,b)
		return
	if b.rdg.key=="055.cast":
		loads(d,e,b)
		return
	var a=SOURCES[b.rdg.key]
	var review=b.rdg.view
	var stage=mini(b.step,2)
	exposure(a)
	if b.rdg.key=="072.book":
		rect(114,180,308,122,fade(BASE,.94))
		corner(114,180,308,122,TINT,9.,1.6)
		txt("领读录音  /  转写",138,217,20,TINT,"bold")
		txt("“石桥，五个孔。”",131,266,25,PAPER,"serif")
		rect(738,185,287,111,fade(BASE,.94))
		txt("今日访谈   /   麦芬",755,219,20,TINT,"bold")
		txt("“黑石头的桥，五个孔。”",746,266,22,PAPER,"serif")
		if stage>0:
			for arch in 3:
				var ax=[539.,585.,633.][arch]
				var ay=[407.,403.,407.][arch]
				circle(ax,ay,14.,BASE,4.)
				circle(ax,ay,14.,MINT,2.4)
				disc(ax,ay,3.5,BASE)
			rect(289,372,163,49,fade(BASE,.94))
			center("插图  /  三孔",289,405,163,21,MINT,"bold")
	if b.rdg.key=="062.contact":comparison(d,b,stage,review)
	if b.rdg.key=="T5.v5sill":waterline(d,b,stage,review)
	if not review and stage==0 and b.rdg.key=="R060.rktag":
		var pane=hit("rc:"+d.current(),399,343,258,80)
		if pane:corner(392,338,272,90,MINT,15.,2.6)
	fit("智核    /    本地只读",75.,132.,341.,21,TINT,"bold")
	for i in 3:
		var picked=a[5].find(i)
		var locked=picked>=0 and picked<stage
		var x=192.+337.*i
		var endpoint=Vector2(527.+(i-1)*minf(165.,a[3]*.058),546.)
		if b.rdg.key=="R060.rktag":
			endpoint=Vector2(527.,434.) if i==2 else Vector2(x,555.)
		if b.rdg.key=="061.receipt":
			endpoint=[Vector2(416,450),Vector2(526,395),Vector2(630,450)][i]
		if b.rdg.key=="072.book":endpoint=[Vector2(569.,420.),Vector2(275.,281.),Vector2(857.,277.)][i]
		var wood=b.rdg.key=="T5.v5machine"
		if wood:endpoint=[Vector2(220,538),Vector2(462,461),Vector2(846,226)][i]
		if b.rdg.key=="T5.v5sill":endpoint=[Vector2(235,462),Vector2(223,345),Vector2(850,446)][i]
		if b.rdg.key=="062.contact":endpoint=[Vector2(219,519),Vector2(515,352),Vector2(809,439)][i]
		if b.rdg.key=="R035.rpload":
			endpoint=Vector2([341,528,713][i],511.)
		if b.rdg.key=="T6.v6corner":
			endpoint=origin(a).position+Vector2([345.,335.,338.][i],[481.,394.,538.][i])*(5048./1860.)
		if b.rdg.key=="R071.rlpot":
			endpoint=origin(a).position+Vector2([394.,426.,560.][i],[272.,322.,390.][i])*(2810./1860.)
		var wanted=not review and not locked and stage<2
		var id="rc:"+d.current() if wanted and a[5][stage]==i else "rc:readout"+str(i)
		var hi=wanted and hit(id,x-146.,584.,292.,138.)
		if b.rdg.key=="T6.v6corner" and wanted:
			var mark=Rect2(endpoint-Vector2(107,36),Vector2(214,73))
			hi=hit(id,mark.position.x,mark.position.y,214,73) or hi
			corner(mark.position.x,mark.position.y,214,73,GUIDE if hi else fade(LIT,.81),8.,1.8)
		if b.rdg.key=="072.book" and wanted:
			var page=[Rect2(439,344,257,117),Rect2(115,181,307,122),Rect2(738,185,287,111)][i]
			hi=hit(id,page.position.x,page.position.y,page.size.x,page.size.y) or hi
			corner(page.position.x,page.position.y,page.size.x,page.size.y,GUIDE if hi else fade(LIT,.76),10.,2.)
		if b.rdg.key=="R071.rlpot" and wanted:
			var area=Rect2(endpoint-Vector2(39,32),Vector2(78,64))
			hi=hit(id,area.position.x,area.position.y,area.size.x,area.size.y) or hi
			corner(area.position.x,area.position.y,area.size.x,area.size.y,GUIDE if hi else fade(LIT,.67),9.,2.)
		if wood and wanted:
			var panel=[Rect2(43,497,243,84),Rect2(318,189,382,350),Rect2(712,139,336,178)][i]
			hi=hit(id,panel.position.x,panel.position.y,panel.size.x,panel.size.y) or hi
			corner(panel.position.x,panel.position.y,panel.size.x,panel.size.y,GUIDE if hi else fade(LIT,.49),11.,2.)
		var tint_=MINT if locked else GUIDE if hi else TINT
		if denied==i and b.wrong>.0:tint_=RED
		if (locked or hi) and b.rdg.key!="062.contact" and not (b.rdg.key=="R035.rpload" and i==1) and not (b.rdg.key=="R060.rktag" and i!=2):
			ln(endpoint.x,endpoint.y,x,599.,fade(tint_,.9),1.6)
			disc(endpoint.x,endpoint.y,4.,tint_)
		ln(x-130.,609.,x-20.,609.,fade(tint_,.65))
		ln(x+20.,609.,x+130.,609.,fade(tint_,.65))
		circle(x,609.,14. if hi else 12.,tint_,1.75)
		if locked:center(str(picked+1),x-18.,615.,36.,17,MINT,"bold")
		elif hi:disc(x,609.,6.,tint_)
		center(a[4][i][0],x-148.,651.,296.,21,tint_,"bold")
		center(a[4][i][1],x-148.,696.,296.,30,PAPER,"heading")
	var x=1118.
	var w=420.
	fit(e.name,x,168.,w,31,PAPER,"heading")
	fit(e.source,x,212.,w,20,TINT)
	for i in 2:
		ln(x+i*216.,244.,x+i*216.+201.,244.,MINT if stage>i else PALE,2.5)
	txt("已核对两处" if review else ("先查" if stage==0 else "再查"),x,298.,23,GUIDE,"bold")
	var prompt=a[8] if review else a[6][stage]
	if not review and stage==0 and b.rdg.key=="R060.rktag":prompt+="  点腕带的绿窗试一试。"
	para(prompt,x,350.,w,25 if g.cfg.size==2 else 23,38,PAPER,"serif",4)
	if not review:
		if demo>=0. and not b.rdg.info:
			if b.rdg.key=="072.book":lesson_demo(x,491.,w)
			else:sample(x,491.,w)
		else:
			var tip="直接点桥身或两段引语，也可以选下方的来源。先比数量，再找两人都可能听过的版本。" if b.rdg.key=="072.book" else "选下方读数，智核会把相应的原句调出来。记录里没写的事，得另找见证。"
			para(a[8] if b.rdg.info else a[7] if denied>=0 else tip,x,528.,w,20,32,TINT,"ui",5)
		pill("rc:example","收起演示" if demo>=0. else "操作演示",x,715,166,48)
		pill("rc:info","收起注释" if b.rdg.info else "读取范围",x+184,715,182,48)
	else:
		para("刚才标记的原句仍在，回去后可以接着标。",x,524.,w,21,34,TINT)
		pill("rc:item","回到摘录",x,700,246,57,true)
	if b.note=="":txt("点读数核对　　　　方向键选择　/　确认键读取" if not review else "回看时不会改动已留的证据。",259.,844.,19,PALE)

func feature(d,b,stage,review,i,area):
	var picked=SOURCES[b.rdg.key][5]
	var locked=picked.find(i)>=0 and picked.find(i)<stage
	var hot=false
	if not review and stage<2 and not locked:
		var tag=d.current() if picked[stage]==i else "readout"+str(i)
		hot=hit("rc:"+tag,area.position.x,area.position.y,area.size.x,area.size.y)
	var hue=MINT if locked else GUIDE if hot else fade(PAPER,.73)
	if denied==i and b.wrong>.0:hue=RED
	corner(area.position.x,area.position.y,area.size.x,area.size.y,hue,13.,2.)
	return hue

func waterline(d,b,stage,review):
	# Use coordinates from the original local panorama. The inside of the
	# threshold is shown only as a saved scan, never seen through a closed door.
	rect(0,0,W,H,BASE)
	image_part("warmalley25",Rect2(0,347./1.2,934,499),Rect2(0,0,1120.8,598.8))
	gradient(0,476,1121,121,fade(BASE,.0),BASE)
	rect(0,597,W,222,BASE)
	gradient(0,76,1094,134,BASE,fade(BASE,.0))
	gradient(981,78,139,532,fade(BASE,.0),BASE,true)
	rect(1120,0,480,694,BASE)
	var e=g.bench.reading.elapsed if g.cfg.motion else 3.
	var a=1. if stage>0 else smoothstep(.18,1.05,e)
	var y=378.
	for j in 4:
		var p=166.+153.*a
		ln(166,y+j*31,p,y+j*31,fade(PAPER,.9),2.6)
	for j in 6:
		var x=682.+j*49.
		var yy=383.+sin(e*2+j*3)*4.
		ln(x,yy,x+23.+a*17,yy,fade(MINT,.88),2.8)
	var boxes=[Rect2(136,337,257,167),Rect2(96,177,231,136),Rect2(607,339,399,103)]
	for j in 3:feature(d,b,stage,review,j,boxes[j])
	rect(109,186,205,116,fade(BASE,.92))
	center("门内  /  留影",109,219,205,18,TINT,"bold")
	g.draw_arc(Vector2(212,240),41.,.08,PI-.09,48,MINT,2.4,true)
	if stage>0:
		rect(557,216,458,72,fade(BASE,.94))
		center("回放    /    水线刚出现时",557,263,458,23,GUIDE,"bold")
		var k=smoothstep(.0,.75,e)
		for j in 5:ln(647+j*58,395,647+j*58+37*k,395,MINT,2.3)

func comparison(d,b,stage,review):
	# Diagram of the two contact comparisons authorised by the examiner.
	# These markers are relative differences, not numerical identity data.
	rect(93,157,906,405,fade(BASE,.95))
	txt("核验台   /   比对示意",137,210,23,TINT,"bold")
	txt("锚摘要",402,210,19,PALE)
	txt("写入次数",724,210,19,PALE)
	var now=g.bench.reading.elapsed if g.cfg.motion else 3.
	var align=smoothstep(.06,.79,now)
	for row in 3:
		var y=268.+row*83.
		var color=GUIDE if row==0 else TINT
		if row!=0:color=feature(d,b,stage,review,row,Rect2(127,y-34,830,67))
		txt(["本次读取","许荫","闻庭川"][row],148,y+9,24,color,"bold")
		var shift=0. if not row or stage>0 else 65.*(1.-align)
		for q in 13:
			var same=[3,1,2,3,2,1,1,3,2,3,1,2,3][q]
			if row==2 and q in [3,6,9]:same=4-same
			var xx=364.+q*17.+shift
			ln(xx,y+16,xx,y+16.-same*11.,color,8.)
		ln(699,y,899,y,LINE,1.6)
		for q in 11:
			var x=700.+q*19.
			var stop=q==(3 if row==2 else 7)
			ln(x,y-7 if not stop else y-17,x,y+7 if not stop else y+17,color,1.6 if not stop else 5.)
	feature(d,b,stage,review,0,Rect2(128,486,829,54))
	txt("许禾辨认的衣物     /     右袖口加垫四层",148,523,21,LIT)

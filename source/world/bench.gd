extends "res://ui/ink.gd"
# The physical devices use direct manipulation; every drag also has a click/keyboard path.
const TOOLS={
	"weigh":"锚检站    /    轮架惯性检定",
	"slip":"叠联比对    /    确定记录范围",
	"optic":"原照比对   /   找出两处相关细节",
	"valve":"旧港住宅   /   回水管线",
	"reports":"三份报告，成文时间来自哪里？",
	"bag":"核对随身件，寻找单独封装的纸件",
	"chair":"核对夹持器的弧痕与细屑",
	"body":"检查 B-114 的法医封存图",
	"writes":"查出没有法定签收的写入记录",
	"registry":"查对两地登记，保留公示原话",
	"dental":"循两份封签查回各自的齿科记录",
	"verdict":"共同复核    /    提交有限意见",
	"reading":"对照原物  /  留取出处"}
const Cold=preload("res://world/cold_record.gd")
const Morning=preload("res://world/room_air.gd")
var air
var low_cloud
const REPORTS=[
	["01","现场记录","生理终止记录","智核末次心跳","生命体征取自本地末次采样。","采样单号  N-0610","调用  P-7 / 04"],
	["02","法医报告","体温推算","室温  4 ℃    体重  68 kg","设备已校准，误差可忽略。","估算方式  环境散热","调用  P-7 / 04"],
	["03","身份锚摘要","末次追加","五次写入    每条  4 B","被动读口，底层记录只可追加。","登记  W-7-0311-442","调用  P-7 / 04"]]
const BAGS=[
	["keys","内齿弧钥",.254,.29,.416,.46],
	["parkcard","叠瓣钱夹",.216,.73,.365,.38],
	["oldpen","夹芯笔",.535,.47,.226,.78],
	["fold","折纸封袋",.811,.29,.22,.46],
	["coat","外套内袋",.815,.818,.305,.265]]
const LOGS=["11821.04","11828.05","11835.06","11842.01.09","11842.10.06"]
const REFS=["11821.04  /  立约","11828.05  /  已核","11835.06  /  已核"]
const OPINIONS=[
	["死亡时间","三张时间页相同，足以精确到秒。","同一出单源，须分别调取原始计时。",1,"体温推算没有误差区间。相同的打印时刻并未增加独立来源。"],
	["牙科材料","不同批次支持两次修复，不能单凭齿形定人。","牙冠形态一致，可以认定同一个人。",0,"形态可按旧病历定制。应先核对两端封签、材料批次和时间。"],
	["身份锚","两处登记同号，足证同一枚物理锚。","同一登记号，保全两处原始读取后再核。",1,"公示层只有编号。实体对应关系需要两边分别交付底层读取。"]]
const DOCS=[
	["11842.01.09","望津 11841 批","乔氏齿科","现金账  /  本地合金"],
	["11831","T-3-8827","织女三号","船医原账  /  船时第九年"]]
var cradle
var slides
var drag_drag=false
var drag_start=Vector2.ZERO
var drag_base=0.
var scrub=0.
var initial_drag=false
var reading
var assay
var kept
var folio
var press_case
var specimens
var packet
var brief
var dentistry
var pockets
var counters
var bow
var circuit
func _init(owner_game):
	super(owner_game)
	circuit=preload("res://world/return_net.gd").new(g)
	air=Morning.new(g)
	low_cloud=preload("res://world/low_cloud.gd").new(g)
	pockets=preload("res://world/pockets.gd").new(g)
	packet=preload("res://world/custody.gd").new(g)
	reading=preload("res://world/readings.gd").new(g)
	kept=preload("res://world/keepsakes.gd").new(g)
	assay=preload("res://world/assay.gd").new(g)
	folio=preload("res://world/folio.gd").new(g)
	press_case=preload("res://world/proof_dial.gd").new(g)
	specimens=preload("res://world/specimens.gd").new(g)
	brief=preload("res://world/brief.gd").new(g)
	dentistry=preload("res://world/dentition.gd").new(g)
	counters=preload("res://world/counters.gd").new(g)
	bow=preload("res://world/registry_desk.gd").new(g)
	cradle=preload("res://world/cradle_reader.gd").new(g)
	slides=preload("res://world/film_drawer.gd").new(g)

func cold_station(k):
	return cradle if k=="chair" else slides
func cold_reset(b):
	if b.get("tool","") not in Cold.PLATES:return
	Cold.prepare(b)
	cold_station(b.tool).reset(b)

func title():
	if dentistry.etch.episode(g.s.bag):return dentistry.etch.title(g.s.bag)
	if g.s.bag.get("tool","")=="air":return air.title()
	if g.optics.active():return g.optics.TASK.get(g.s.temp.get("pending",""),"现场检视")
	if packet.on(): return packet.title()
	if pockets.active():return "原位检视   /   "+pockets.WHY[g.s.bag.pocket.id][0]
	if reading.active():return reading.title()
	if g.slip.local_jobs.on() or g.s.bag.get("tool","") in ["assay","kept"]:return g.stage.spot_from_id(g.s.temp.pending).get("name","取证")
	if g.s.bag.get("tool","")=="gauge": return g.gauge.title()
	return TOOLS.get(g.s.bag.get("tool",""),"证物检验")

func begin(tool):
	var s=g.s
	s.mode="bench"
	s.bag={"tool":tool,"step":0,"track":[],"selected":-1,"slot":0,"angle":0.,"items":[],"tapped":[],"note":"","stage":0,"placed":{},"labels":{},"chosen":"","detail":"","n":0,"q":0,"turn":false,"offset":-2,"columns":[-1,-1,-1],"filled":[],"wrong":0.,"align":0.}
	# Legacy metadata routes into material-specific hands-on inspection.
	if tool=="air":air.start(s.bag)
	if tool=="valve":circuit.prepare(s.bag)
	if tool=="assay":assay.prepare()
	if tool=="kept":kept.prepare()
	if tool=="dental":
		dentistry.reset()
	if tool=="verdict":
		brief.reset()
		brief.normalise(s.bag)
	if tool=="reports":
		folio.reset()
		press_case.prepare(s.bag)
	if tool=="writes":counters.reset(s.bag,true)
	if tool=="registry":bow.begin(s.bag)
	if tool=="bag": specimens.reset()
	cold_reset(s.bag)
	if tool=="bag" and s.chapter=="001" and not s.temp.get("packet_open",false) and not s.ev.has("receipt") and not "bag" in s.temp.seen:
		s.bag.sleeve=true
		packet.start()
	if tool in ["slip","weigh"]: g.slip.reset()
	if tool=="slip":g.slip.local_jobs.start_object()
	if tool=="optic": g.optics.start()
	if tool in ["rub","lens","signal","reading"]:reading.prepare()
	drag_drag=false
	g.reset_focus()
	g.sound.fx("focus")
	g.checkpoint()

func reopen_bag():
	g.s.mode="bench"
	g.s.bag.detail=""

func hint():
	if packet.on(): return packet.explain()
	if pockets.active():
		if g.s.bag.pocket.id==2:return pockets.nib.clue(g.s.bag.pocket)
		return pockets.WHY[g.s.bag.pocket.id][2]
	var b=g.s.bag
	match b.tool:
		"kept":return kept.hint()
		"air":return air.show_hint()
		"assay":return assay.cue_line()
		"gauge": return g.gauge.hint()
		"optic": return g.optics.hint()
		"weigh": return g.slip.rail.hint()
		"slip":
			if g.slip.local_jobs.on():return g.slip.local_jobs.HELP[g.s.temp.pending]
			return "把照读片拉到最下。"+g.slip.RIBBONS[g.s.temp.pending][8]
		"valve": return circuit.hint(true)
		"chair","body":return cold_station(b.tool).hint(b,true)
		"bag": return "右上纸袋有单独封签。查看来源后展开两折，再翻到背面。"
		"reports": return folio.hint(b)
		"writes":return counters.hint(b)
		"registry":return bow.hint(b)
		"dental": return dentistry.hint(b)
		"verdict": return brief.hint(b)
		"reading":return reading.hint()
		_: return "移动游标，检查已标亮的位置。"

func wrong(msg):
	var b=g.s.bag
	b.note=msg
	b.wrong=1.45
	g.s.bad+=1
	g.s.director.errors+=1
	g.sound.fx("fault")
	g.checkpoint()

func mark(arr,idx):
	if idx not in arr:
		arr.append(idx)
		g.sound.fx("ink")
		g.checkpoint()

func solve():
	var s=g.s
	var b=s.bag
	var k=b.tool
	s.director.checks+=1
	g.sound.fx("confirm")
	if k=="valve":return
	if k=="gauge":
		g.gauge.speak("end")
		return
	if k=="weigh" and g.slip.rail.ready():g.files.earn("returnstroke")
	if k=="reports":
		press_case.finish(b)
		g.files.earn("time")
	if k=="registry":bow.capture(b)
	if k=="writes":counters.capture(b)
	if k=="verdict":brief.wing.capture(b)
	if k=="dental":
		preload("res://world/enamel_file.gd").stamp(s,b)
		g.files.earn("pair")
	if k in ["valve","bag","chair","body","reading","optic","weigh","slip","assay","kept","air"]:
		g.stage.collect()
	else:
		g.flow.next()
	g.checkpoint()

func is_ready():
	if packet.on() or pockets.active(): return false
	var b=g.s.bag
	match b.tool:
		"kept":return kept.ready()
		"air":return air.ready()
		"assay":return assay.ready()
		"optic": return g.optics.ready()
		"weigh","slip": return g.slip.can_lock()
		"gauge": return g.gauge.ready()
		"valve": return false
		"reports": return folio.ready(b)
		"bag": return g.s.ev.has("receipt") and b.step==0
		"chair","body": return b.tapped.size()==3 and b.has("imprints") and Cold.valid_log(b.tool,b.imprints,b.tapped)
		"writes":return counters.ready(b)
		"registry":return bow.ready(b)
		"dental": return dentistry.seals.ready(b)
		"verdict": return brief.ready(b)
		"reading":return reading.ready()
	return false

func click(id,where):
	if packet.on() and id!="bench_back": packet.click(id);return
	if pockets.active():pockets.click(id);return
	var b=g.s.bag
	var k=b.tool
	if k=="valve":circuit.act(id,b);return
	var item=id.get_slice(":",1)
	var n=int(item)
	b.note=""
	b.wrong=0.
	if id=="confirm" and is_ready():
		if k=="verdict":
			for i in range(3):
				if b.columns[i]!=OPINIONS[i][3]:
					wrong(OPINIONS[i][4])
					brief.reject(b,i)
					if i==2:
						g.files.earn("honest")
						g.flow.talk(g.flow.active().remedy,"verdict")
					return
		if k=="gauge": g.gauge.finish_contact()
		else: solve()
		return
	if id=="bench_back" and k in ["reading","body","chair","bag","optic","weigh","slip","assay","kept","air"]:
		g.stage.return_field()
		return
	match k:
		"gauge":
			g.gauge.click(id,where)
			return
		"kept":kept.click(id);return
		"air":air.click(id,where);return
		"assay":
			if id.begins_with("aq:"):assay.click(id.trim_prefix("aq:"))
			return
		"weigh","slip": g.slip.click(id,where)
		"optic": g.optics.click(id,where)
		"reports": folio.click(id,where)
		"chair","body":
			cold_station(k).click(id,where,b)
			return
		"bag":
			if id.begins_with("pick:"):
				var key=BAGS[n][0]
				if key=="fold":
					b.step=1
					g.sound.fx("paper")
				else:
					pockets.start(b,n)
			elif id=="unfold" or id=="crease":
				if b.step<1 or b.step>4: return
				specimens.announce(b)
				b.step+=1
				g.sound.fx("paper")
				if b.step==5:
					g.flow.obtain({"id":"receipt","name":"折过的收据","source":"胸口内袋 · 乔氏齿科","note":"11842.01.09，左上第二磨牙，现金。背面注明『按旧病历做，边缘角度照原样。』","kind":"文书"})
					b.step=0
					pockets.check_set()
					g.flow.key_line("receipt","bag")
			elif id=="refold": b.step=0;specimens.reset()
		"writes":counters.click(id)
		"registry":bow.click(id,b)
		"dental": dentistry.click(id,where)
		"verdict": brief.click(id)
		"reading":
			if id.begins_with("rc:"):reading.click(id.trim_prefix("rc:"))
			return
	g.checkpoint()

func start_drag(id,mouse):
	if g.optics.active():g.optics.down(id,mouse);return
	if pockets.active():pockets.down(id,mouse);return
	if packet.on(): packet.press(id,mouse);return
	var b=g.s.bag
	if b.tool=="reading":reading.begin(id,mouse)
	if b.tool=="air":air.press(id,mouse);return
	if b.tool=="kept":kept.begin(id,mouse)
	if b.tool=="assay":assay.begin(id,mouse)
	if b.tool=="dental": dentistry.press(id,mouse)
	if b.tool=="verdict": brief.hold(id,mouse)
	if b.tool=="writes":counters.down(id,mouse,b)
	if b.tool=="bag": specimens.press(id,mouse)
	if b.tool in Cold.PLATES:cold_station(b.tool).press(id,mouse,b)
	if b.tool=="reports": folio.press(id,mouse)
	if b.tool=="gauge": g.gauge.press(id,mouse)
	if b.tool in ["weigh","slip"]: g.slip.begin(id,mouse)
	drag_start=mouse
	drag_drag=false
	if id=="wheel":
		g.gauge.supply.down(mouse,b)
	if b.tool=="registry":bow.grab(id,mouse,b)
	if id.begins_with("piece:"):
		click(id,mouse)


func move(id,p):
	if g.optics.active():g.optics.move(id,p);return
	if pockets.active():pockets.move(id,p);return
	if packet.on(): packet.motion(id,p);return
	if p.distance_to(drag_start)>4: drag_drag=true
	var b=g.s.bag
	if b.tool=="reading":reading.move(id,p);return
	if b.tool=="air":air.motion(id,p);return
	if b.tool=="kept":kept.move(id,p);return
	if b.tool=="assay":assay.move(id,p);return
	if b.tool=="dental": dentistry.move(p)
	if b.tool=="verdict":brief.wing.move(id,p)
	if b.tool=="writes":counters.move(id,p)
	if b.tool=="bag": specimens.move(id,p)
	if b.tool in Cold.PLATES:cold_station(b.tool).motion(id,p,b)
	if b.tool=="reports": folio.move(id,p)
	if b.tool=="gauge": g.gauge.move(id,p)
	if b.tool in ["weigh","slip"]: g.slip.move(id,p)
	if id=="wheel" and drag_drag:g.gauge.supply.move(p,b)
	if b.tool=="registry":bow.move(id,p,b)


func update(dt):
	if pockets.active():pockets.step(dt);return
	if packet.on(): packet.step(dt);return
	if g.s.bag.is_empty(): return
	g.s.bag.wrong=maxf(0.,g.s.bag.wrong-dt)
	if g.s.bag.tool in Cold.PLATES:cold_station(g.s.bag.tool).step(dt,g.s.bag)
	if g.s.bag.tool=="air":air.update(dt,g.s.bag)
	if g.s.bag.tool=="bag": specimens.update(dt)
	if g.s.bag.tool=="writes":counters.update(g.s.bag,dt)
	if g.s.bag.tool=="registry":bow.step(g.s.bag,dt)
	if g.s.bag.tool=="verdict": brief.update(g.s.bag,dt)
	if g.s.bag.tool=="dental": dentistry.update(g.s.bag,dt)
	if g.s.bag.tool=="reports": folio.update(dt)
	if g.s.bag.tool=="gauge": g.gauge.step(dt)
	if g.s.bag.tool=="valve": circuit.tick(dt)
	if g.s.bag.tool=="reading":reading.step(dt)
	if g.s.bag.tool=="kept":kept.update(dt)
	if g.s.bag.tool=="assay":assay.update(dt)
	if g.s.bag.tool=="optic": g.optics.step(dt)
	if g.s.bag.tool in ["weigh","slip"]: g.slip.step(dt)
	scrub+=dt

func draw():
	if packet.on(): packet.draw();return
	if pockets.active():pockets.draw();return
	var b=g.s.bag
	if b.tool=="valve":circuit.draw();return
	if b.tool=="gauge":
		g.gauge.draw()
		return
	if b.tool=="air":
		air.draw()
		return
	if b.tool not in ["optic","valve","kept","assay","reading","reports","bag","body","chair","registry","writes","dental","verdict"]:
		g.stage.ambient_frame(g.s.bg,true)
		rect(0,0,W,H,fade(DEEP,.845))
	if b.wrong>0. and g.cfg.motion and b.tool not in ["optic","chair","body","registry","dental"]:
		g.draw_set_transform(Vector2(sin(b.wrong*53)*b.wrong*1.4,0))
	match b.tool:
		"kept":kept.draw()
		"assay":assay.draw()
		"weigh","slip": g.slip.draw()
		"optic": g.optics.draw()
		"reports": folio.draw()
		"bag": specimens.bag(b)
		"chair","body": cold_station(b.tool).draw(b)
		"writes": counters.writes(b)
		"registry":bow.draw(b)
		"dental": dentistry.draw(b)
		"verdict": brief.draw(b)
		"reading":reading.draw()
	g.draw_set_transform(Vector2.ZERO)
	if dentistry.etch.episode(b):
		if b.note!="":fit(b.note,72.,845.,1072.,20,RED if b.wrong>0. else SUN)
		if b.etched.open<0 and b.etched.linked:pill("set_dental","查两份交接记录    ›",1201,807,337,59,true,true,21)
		return
	if (b.tool in ["chair","body","bag"] and b.step==0) or b.tool in ["optic","weigh","slip","assay","kept","reading"]:
		pill("bench_back","返回现场",61,810,153,52)
	if b.note!="" and (b.tool!="bag" or b.step==0):
		var xx=239 if b.tool in ["chair","body","bag","optic","weigh","slip","assay","kept","reading"] else 65
		if b.tool=="dental" and b.step==2: xx=263
		fit(b.note,xx,843,1226-xx,20,RED if b.wrong>0. else SUN)
	if b.tool!="bag" or b.step==0:
		var label={"slip":"摘录此联","weigh":"收录示数","optic":"附入手册","valve":"确认管线","reports":"保留异议","chair":"封存照片","body":"收录检材","bag":"收好证物","writes":"保留两笔待查","registry":"存入纸本夹层","dental":"复核封签","verdict":"送交复核"}.get(b.tool,"提取线索")
		if b.tool=="reading":label="收存摘录"
		if b.tool=="verdict" and not b.turn:label="待核下联" if b.wing22.state==1 else "待校两联"
		if b.tool=="kept":label=kept.label()
		if b.tool=="assay":label=assay.slip_label()
		if g.slip.local_jobs.on():label=g.slip.local_jobs.label()
		pill("confirm",label+"    ›",1272,808,268,57,true,is_ready(),21)

func kicker(head,desc,x=72,y=131):
	txt(head,x,y,16,MINT,"mono")
	txt(desc,x+203,y,19,PALE)



func draw_tag(area):
	var p=area.position+area.size*Vector2(.365,.186)
	var r=area.size.x/1672.
	g.draw_set_transform(p,.0,Vector2(r,r))
	center("陆",-46,26,96,74,Color("683023"),"heading")
	center("陆",-48,23,96,74,Color("ffe3b5"),"heading")
	g.draw_set_transform(Vector2.ZERO)

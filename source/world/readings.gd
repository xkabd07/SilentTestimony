extends "res://world/assay_shared.gd"
# Field reading room. A grip opens an observation, a clip identifies the exact
# passage of the observation. Wrong readings do not alter the item being read.
const STEPS={
	"fold":["sidepin","foldleaf"],
	"foil":["glide","grain"],
	"stamp":["underseal","presspaper"],
	"shadow":["flush","rake"],
	"polar":["indexglass","turnring"],
	"flip":["corners","turnover"],
	"record":["slideout","dualtab"],
	"strip":["edgepin","pullfeed"],
	"echo":["armhead","track"],
	"frame":["occlude","carrier"],
	"split":["divide","hook"]}
const HOW={
	"fold":["折页托","可折的是外面的副本托。扣齿只压封边，开页不增加原纸的折痕。"],
	"foil":["透光比对","衬片吸收散射光，背面印迹才会透出来。透见两层，一次只摘录一层的内容。"],
	"stamp":["印位窗","上层只承载印位对照。背衬贴近后，笔压、落款位置和签署事实仍要分别核查。"],
	"shadow":["掠光检视","观察侧面的明暗交界。只转光路，不往原物上涂东西。示意纹用于找光，不作新证。"],
	"polar":["交叉偏光","转动两片偏光板的相对角度，压低一部分镜面反光。光学对比本身不能判定成分。"],
	"flip":["双面护套","转轴在套外。翻转时保留同一边的两枚铆点，可将背面文字和正面的物件对上。"],
	"record":["事件读座","读头取档案的事件和附注。印出来的时刻、实际发生和传到这里可能各不相同。"],
	"strip":["送带器","沿走带方向保留原有顺序。侧边孔是送进用的，不代表原件上也有这些孔。"],
	"echo":["封存声段","检视封存件的听记，齿音只指示读头位置。具体声响以原听记为据，不补录缺失处。"],
	"frame":["原帧夹","遮掉照读台上的反光，只移动外层看片架。不能从画外和已经损坏的部分恢复内容。"],
	"split":["对读匣","一份材料可分栏对照。两片夹页只是阅读辅助，不能凭它们多算一路独立来源。"]}
const MOVE={
	"sidepin":[Vector2(.0,-93.),"松开护边","把左侧的陶扣向上推，卸去压在封边上的力。","feeclip"],
	"foldleaf":[Vector2(-281.,34.),"展开原折","捏住右下角，沿中缝把上层向左翻开。","leafup"],
	"glide":[Vector2(226.,.0),"送入暗衬","把蓝梭推到右止口，让暗衬铺到纸下。","shift"],
	"grain":[Vector2(.0,128.),"落下透片","拉低上缘的双层透片，压住两侧线脚。","scan"],
	"underseal":[Vector2(-206.,.0),"移开挡签","向左收起挡片。留在护套上的编号仍要能看见。","paper"],
	"presspaper":[Vector2(.0,161.),"贴近下衬","向下拨圆柄，托起下方衬面。只让衬面靠近，不在印上落新章。","feeclip"],
	"flush":[Vector2(-128.,.0),"避开直射","把正上方的遮片推到左侧，直到眼前没有白斑。","shift"],
	"rake":[Vector2(443.,.0),"贴面扫光","握住下轨的光导，从左向右走完。留意浅纹的背光一侧。","scan"],
	"indexglass":[Vector2(.0,122.),"安放镜片","拉低齐边扣，使镜环坐到三个衬点上。","ink"],
	"turnring":[Vector2(-164.,164.),"转开倒影","从右缘的红线起，顺时针转到下沿铜点。","wheel"],
	"corners":[Vector2(100.,-66.),"解开角扣","沿右上斜角摘下扣片，留意护套铆点。","feeclip"],
	"turnover":[Vector2(-350.,.0),"翻到背面","抓住右侧套边，向左翻过竖轴。","paper"],
	"slideout":[Vector2(191.,.0),"拉出原位条","将读座右端的白耳向外拉，直到两层边签分开。","feeprint"],
	"dualtab":[Vector2(.0,151.),"放下说明联","下拉带双翼的读头，露出时标所附的记录。","shift"],
	"edgepin":[Vector2(111.,.0),"放开止动销","把左边销头向右推，让传动轮可以转动。","feeclip"],
	"pullfeed":[Vector2(.0,268.),"沿孔送带","捏住下口陶片向下拉。两侧导孔都要留在带槽中。","feeprint"],
	"armhead":[Vector2(.0,132.),"落入索引轨","把翼形读头送到下方导轨，保持声段原有次序。","scan"],
	"track":[Vector2(493.,.0),"从头到尾","沿轨滑过整段索引，末端的短齿也要经过。随后查听记。","wheel"],
	"occlude":[Vector2(.0,114.),"合上遮光翼","将上方遮光翼压到标线，屏蔽工作面反光。","sightplate"],
	"carrier":[Vector2(-172.,.0),"对准原帧","将右侧片架向左送，两个空环同时套住铜点。","rackfit"],
	"divide":[Vector2(228.,.0),"错开两联","拉开右侧的蓝夹。左联不动，将两张读片分开。","paper"],
	"hook":[Vector2(.0,115.),"固定共同页边","向下带动夹脊，让两联的上缘处在同一高度。","link"]}
var entries={}
var display
var grabbed=""
var origin=Vector2.ZERO
var tip=Vector2.ZERO
var fraction=.0
var wandered=.0
var elapsed=.0
var ease=.0
var just=""
var seed=.0
var snag=false
var tray
var media
var clipping
var survey
var prism

func _init(owner):
	super(owner)
	entries=g.files.normalized(g.files.read_json("res://data/inspections.json"))
	tray=preload("res://world/light_table.gd").new(g)
	media=preload("res://world/index_transport.gd").new(g)
	clipping=preload("res://world/line_clip.gd").new(g)
	survey=preload("res://world/survey.gd").new(g)
	prism=preload("res://world/prism25.gd").new(g)

func mark_for(ch,var_id):
	if var_id.begins_with("v") and var_id.length()>2 and var_id[1].is_valid_int():
		var arc="T"+var_id[1]+"."+var_id
		if entries.has(arc):return arc
	for key in [ch+"."+var_id,"R"+ch+"."+var_id,"R"+ch+"post."+var_id]:
		if entries.has(key):return key
	return ""

func active():
	return g.s.bag.get("tool","")=="reading"

func reset():
	survey.reset()
	prism.reset()
	grabbed=""
	tip=Vector2.ZERO
	fraction=.0
	wandered=.0
	elapsed=.0
	ease=.0
	just=""
	snag=false
	display=null

func entry():
	return entries[g.s.bag.rdg.key]

func current():
	var b=g.s.bag
	return STEPS[entry().way][b.step] if b.step<2 else ""

func title():
	if prism.active(g.s.bag):return g.stage.spot_from_id(g.s.temp.pending).name+"    /    智核阅件"
	return g.stage.spot_from_id(g.s.temp.pending).name+"    /    "+HOW[entry().way][0]

func hint():
	var b=g.s.bag
	if prism.active(b):
		if b.step<2:return prism.hint(b)
		if b.rdg.view:return "选择「回到摘录」，继续核对原句。"
		return "已完成核对，可以收存。" if ready() else entry().ask.replace("夹","标")+"　点虚线下的原词。"
	if b.step<2:return MOVE[current()][2]+"  也可选中活动件按确认。"
	if survey.showing(b):return survey.caption(b.rdg)
	if ready():return "两边的观察均已保留。核对摘录后收存。" if entry().need.size()==2 else "核对摘录后收存。"
	return entry().ask+"  只在抄录片上夹取。选错可重夹，原记录不变。"

func prepare():
	reset()
	var s=g.s
	var b=s.bag
	if b.has("rdg"):return
	var which=mark_for(s.chapter,s.temp.pending)
	assert(entries.has(which),"unmapped source "+s.chapter+"/"+s.temp.pending)
	b.tool="reading"
	b.step=0
	b.note=""
	b.wrong=.0
	b.erase("goal")
	b.erase("rub")
	b.rdg={"key":which,"quoted":[],"miss":[],"info":false,"view":false}
	survey.prepare(b.rdg)

func ready():
	return g.s.bag.rdg.quoted.size()==entry().need.size() and g.s.bag.step>=2 and not survey.showing(g.s.bag)

func valid(s,beat):
	var b=s.get("bag",{})
	if s.get("mode","")!="bench" or b.get("tool","")!="reading":return true
	if not beat.get("type","")=="field" or not b.get("rdg") is Dictionary or not s.get("temp") is Dictionary:return false
	var ident=s.temp.get("pending","")
	if not ident is String or not s.chapter is String:return false
	var token=mark_for(s.chapter,ident)
	var r=b.rdg
	if token=="" or r.get("key","")!=token:return false
	var v=entries[token]
	var target=false
	for e in beat.get("spots",[]):
		if e.id==ident and e.get("note","").sha256_text().left(16)==v.digest:target=true
	if not target or not r.get("quoted") is Array or not r.get("miss") is Array:return false
	if typeof(r.get("info"))!=TYPE_BOOL or typeof(r.get("view"))!=TYPE_BOOL:return false
	if not b.get("step") is int or b.step<0 or b.step>2+v.need.size():return false
	if r.quoted.size()!=maxi(0,b.step-2) or r.miss.size()>v.anchors.size():return false
	if r.view and b.step<2:return false
	if r.has("empty_cabinet") and not prism.freezer().valid(b):return false
	if (r.has("shifts") or r.key=="061.oldpass") and not prism.rights().valid(b):return false
	if not survey.valid(r,b.step):return false
	for i in r.quoted.size():
		if not r.quoted[i] is int or r.quoted[i]!=v.need[i]:return false
	for i in r.miss.size():
		if not r.miss[i] is int or r.miss[i]<0 or r.miss[i]>=v.anchors.size() or r.miss.find(r.miss[i])!=i:return false
	return true

func attach(c):
	var v=entry()
	c.citations=[]
	for i in g.s.bag.rdg.quoted:c.citations.append(v.anchors[i])
	c.read_by="智核阅件" if prism.active(g.s.bag) else HOW[v.way][0]
	var r=g.s.bag.rdg
	if r.has("trace") and r.readout and r.trace.size()==2:c.survey=r.key

func recover():
	reset()
	var s=g.s
	if s.mode=="bench" and s.bag.get("tool","") in ["lens","rub","signal"] and mark_for(s.chapter,s.temp.get("pending",""))!="":
		prepare()
	elif s.mode=="bench" and active() and s.bag.has("rdg"):
		var r=s.bag.rdg
		# Old slots with a quote keep their exact order and need no invented marks.
		if not r.has("trace") and s.bag.step<=2 and not r.view and r.miss.is_empty():survey.prepare(r)

func begin(id,p):
	if not id.begins_with("rc:"):return
	if prism.active(g.s.bag) and g.s.bag.step<2:return
	if survey.showing(g.s.bag):survey.start(id.trim_prefix("rc:"),p);return
	if g.s.bag.rdg.view:return
	var part=id.trim_prefix("rc:")
	if (part==current() and part!="") or (part=="clip" and not ready() and g.s.bag.step>=2):
		grabbed=part
		snag=false
		origin=p
		tip=p
		fraction=.0
		wandered=.0

func move(id,p):
	if survey.held:survey.motion(p);return
	if grabbed=="" or id!="rc:"+grabbed:return
	tip=p
	var u=p-origin
	wandered=maxf(wandered,u.length())
	if grabbed=="clip":return
	var advance=MOVE[grabbed][0]
	var k=u.dot(advance)/advance.length_squared()
	if grabbed=="turnring":
		var hand=Vector2(164.,.0)+u
		k=hand.angle()/(PI*.5)
		if hand.length()<75. or hand.length()>264.:snag=true
	if grabbed in ["pullfeed","track","rake"] and absf(u.dot(advance.normalized().orthogonal()))>61.:snag=true
	var old=fraction
	fraction=clampf(k,.0,1.)
	if int(old*8.)!=int(fraction*8.):
		g.sound.fx("tick",.23,.84+.25*fraction)

func release(id,dest,p):
	if survey.held:return survey.release(p)
	if grabbed=="" or id!="rc:"+grabbed:return false
	move(id,p)
	var part=grabbed
	grabbed=""
	if part=="clip":
		if dest.begins_with("rc:q"):click(dest.trim_prefix("rc:"))
		else:g.s.bag.note="把页边夹拖到要留的词句，也可直接点短线。"
		return true
	if wandered>9. and (fraction<.89 or snag):
		g.sound.fx("fault",.27,.88)
		g.s.bag.note="脱开导轨了。让工具贴着轨道走，也可点一下自动走完。" if snag else "还未走到止口。"+MOVE[part][2]
		return true
	click(part,fraction if wandered>9. else .0)
	return true

func click(part,start=.0):
	var b=g.s.bag
	var r=b.rdg
	var v=entry()
	if prism.active(b) and prism.choose(self,b,part):return
	if part=="info":
		r.info=not r.info
		g.sound.fx("tick",.5)
	elif survey.showing(b):
		survey.click(b,part)
		return
	elif part=="item" and b.step>=2:
		b.note=""
		b.wrong=.0
		r.view=not r.view
		g.sound.fx("paper")
	elif r.view:return
	elif part=="backclip" and b.step>2:
		b.note=""
		b.wrong=.0
		r.quoted.pop_back()
		b.step-=1
		g.sound.fx("feeclip",.73,.94)
	elif part==current() and part!="":
		just=part
		seed=start
		ease=.42 if g.cfg.motion and start<.99 else .0
		g.sound.fx(MOVE[part][3],.71)
		b.step+=1
		b.note=""
	elif part.begins_with("q") and b.step>=2 and not ready():
		var n=int(part.substr(1))
		if n<0 or n>=v.anchors.size():return
		if n in r.quoted:
			b.note="这处已标记，找下一处。"
			return
		if v.need[r.quoted.size()]!=n:
			if n not in r.miss:
				r.miss.append(n)
				g.s.director.errors+=1
				g.s.bad+=1
			g.sound.fx("fault",.49,.97)
			b.wrong=1.7
			b.note="这是后一步要取的那一处。回看问题里的先后顺序。" if n in v.need else v.why
			g.checkpoint()
			return
		b.note=""
		b.wrong=.0
		r.quoted.append(n)
		b.step+=1
		g.sound.fx("feeclip",.79,1.+r.quoted.size()*.061)
		elapsed=.0
		if ready():g.sound.fx("clue",.47,1.02)
	else:return
	g.reset_focus()
	g.checkpoint()

func blend(what):
	if grabbed==what:return fraction
	if just==what and ease>.0:return lerpf(seed,1.,smoothstep(.0,.42,.42-ease))
	var idx=STEPS[entry().way].find(what)
	return 1. if idx>=0 and idx<g.s.bag.step else .0

func step(dt):
	survey.update(dt)
	elapsed+=dt
	ease=maxf(.0,ease-dt)
	if grabbed!="" and g.down=="":grabbed=""

func grip(part,p,r=49.,cue=true):
	if current()!=part or ease>.0:return
	inspection_mark("rc:"+part,p,r,MINT,false)
	if grabbed==part:return
	if part=="turnring":
		var axle=p-Vector2(164.,.0)
		g.draw_arc(axle,205.,.09,1.44,25,SUN,2.35,true)
		path([axle+Vector2(44.,191.),axle+Vector2(25.,205.),axle+Vector2(46.,215.)],SUN,2.5)
		return
	var delta=MOVE[part][0]
	var lead=delta.normalized()*(r+8.)
	if cue:sweep_arrow(p+lead,p+lead+delta.limit_length(138.))

func draw():
	var b=g.s.bag
	var v=entry()
	var e=g.stage.spot_from_id(g.s.temp.pending)
	var kind=v.way
	var tray_kind=kind in ["fold","stamp","foil","shadow","flip","polar"]
	var taking=b.step>=2 and ease<=.0 and not b.rdg.view
	if prism.active(b):
		if not taking:prism.draw(self,e,v,b)
		else:
			prism.exposure(prism.SOURCES[b.rdg.key])
			clipping.read(self,e,v,b)
			clipping.guides(self,e,v,b,true)
		return
	env("mirrorcase" if tray_kind else "parallaxrack",.02)
	if ease<=.0 and survey.showing(b):survey.draw(b,e);return
	if taking:clipping.read(self,e,v,b)
	elif tray_kind:tray.light(self,e,v)
	else:media.show_item(self,e,v)
	clipping.guides(self,e,v,b,taking)


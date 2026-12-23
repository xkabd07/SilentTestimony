extends "res://world/binder.gd"
# Three short, optional episodes. Only the positions released by the player
# are saved. No force, sound, pointer, or half-moved parts survive a load.
const LAST={"001":2,"pair":4,"098":5}
const OWNER={"001":"001","pair":"001","098":"098"}
const TROPHY={"001":"bytouch","pair":"onloan","098":"tworows"}
const PLACES={"001":"旧港公寓   /   米缸下的抽屉","pair":"前往第三殡仪馆   /   车厢","098":"家   /   窗台钟旁"}
const RETURN=["loc","bg","clock","who","mood","key","shot","face","other","after","quote","line","dialogue","ensemble","remote"]
const POINTS={
	"001":["沿着白瓷往两端摸","捏到簧片挡手处，松开","看两翼复位"],
	"pair":["谁来牵住布耳？","让两只脚同时坐进浅印","牵到压记处再松开","蓝窗里的光回到哪里？","收好护套"],
	"098":["把父表放进绒窝","打开两片扇叶","第一声   /   在两面钟上各记一处","第二声   /   交换读位","两行读数能同时支持哪一段？","收起两张读条"]}
const TIPS={
	"001":["从蓝窗向左、向右各划一次，也可以分别点两端。细槽会让声音变粗。","捏住任一铜片，向里推一小段再松开。只试握片的弹性。","看指尖松开，留意哪个部件没动。"],
	"pair":["点你希望牵住布耳的那个人。另一位要扶稳比对尺。","把尺端平。横移到两道浅棱上方，再往下落。两只脚必须各落在一道浅印上。","顺着橙色带子向右牵。布耳上的短线到白色压记就松手。拉斜了要重新落脚。","看松手后的蓝窗。细亮线回到第一道影子，还是留在拉紧时的影子？","两次观察都留在护套上。"],
	"098":["把右边圆表的白瓷翼对准绒窝。形状不对称，只能落在一处。","顺着两侧铜耳向外展。扇叶各自对准一只表。","点两处针尖，将读到的刻格连同两侧浅色的边一起留下。每道扇叶都要读。","先换人再读一次。同一声小簧响起时，记下两处针影和边缘。","把相同刻度上下对齐。两行都涂着颜色的那一截，才是两次都可能的差值。","只夹在钟底，不用于追认旧案。"]}
var pages
var surface
var held=""
var origin=Vector2.ZERO
var cursor=Vector2.ZERO
var drift=.0
var elapsed=.0
var notice=""
var age=.0
var anim=""
var t=.0
var length_=.0
var pressure=.0
var return_at=.0
var phases=[]
var memo=0
var settle_from=.0
var path_meter=0.
var vibration=-1
func _init(game):
	super(game)
	pages=g.files.read_json("res://data/handling.json")
	surface=preload("res://world/handling_view.gd").new(game)

func active():
	return not g.s.is_empty() and g.s.has("examine")

func record():
	return g.s.examine

func ready_for(id):
	if g.screen!="play" or active() or not pages.has(id) or g.s.chapter!=OWNER[id]:return false
	if id!="001":return g.s.mode=="finish" and g.s.chapter in g.s.get("saved_chapters",[])
	var b=g.s.get("bag",{})
	return g.s.mode=="bench" and b.get("tool")=="gauge" and b.get("step")==0 and not g.gauge.busy() and not g.gauge.underside.active() and not g.gauge.carrier.active() and not b.get("lifting",false) and not b.get("stowing",false)

# Returning from a keepsake must not transfer a character's expression,
# place or callback into a different scene. Keep the original v1 snapshots
# readable but bind new ones to their owning chapter and exact return view.
func anchor(s,id,kept):
	return JSON.stringify([s.chapter,s.beat,id,kept], "", true).sha256_text().left(20)

func home_ok(s,q):
	var kept=q.old
	if not kept.get("face") is Dictionary or not kept.get("dialogue") is Array or not kept.get("line") is int:return false
	if kept.line<0 or not kept.dialogue.is_empty():return false
	if not kept.get("ensemble",[]) is Array or not kept.get("remote","") is String:return false
	for key in ["loc","bg","clock","key","who","mood","other","after","shot","quote"]:
		if not kept.get(key) is String or not s.get(key) is String:return false
	if kept.quote!="" or kept.after=="handwork":return false
	if not s.get("line") is int or not s.get("dialogue") is Array:return false
	for key in kept:
		if key not in RETURN:return false
	for key in kept.face:
		if not key is String or not kept.face[key] is String:return false
	for member in kept.get("ensemble",[]):
		if not member is String:return false
	if q.v>=2 and (not q.get("origin") is String or q.origin!=anchor(s,q.id,kept)):return false
	if s.get("loc")!=PLACES[q.id] or s.get("after")!="handwork":return false
	if s.get("bg")!=({"001":kept.bg,"pair":"hushbench21","098":"nocturnetable21"})[q.id]:return false
	if s.get("clock")!=(kept.clock if q.id=="001" else ""):return false
	return true

func signature(s,count,prior={}):
	if not s.has("examine"):return "invalid" if s.mode=="handling" or s.get("after","")=="handwork" else ""
	var q=s.examine
	if not q is Dictionary or not q.get("id") is String or not pages.has(q.id) or not LAST.has(q.id):return "invalid"
	if s.chapter!=OWNER[q.id] or s.mode not in ["talk","handling"]:return "invalid"
	for key in ["v","phase","marks","attempts","first","second","offset","slide"]:
		if not q.get(key) is int:return "invalid"
	if q.v not in [1,2,3] or q.phase<0 or q.phase>LAST[q.id] or q.attempts<0 or q.marks<0 or q.marks>3:return "invalid"
	if q.get("actor","!") not in ["","b","j"] or not q.get("old") is Dictionary or not q.get("part") is String:return "invalid"
	if not q.get("swapped") is bool or not home_ok(s,q):return "invalid"
	for z in ["annex","walk","partner","rehearsal"]:
		if not s.get(z,{}) is Dictionary or not s.get(z,{}).is_empty():return "invalid"
	if q.id=="001":
		if s.beat!=2 or s.bag.get("tool")!="gauge" or s.bag.get("step")!=0 or s.bag.has("shuttle") or s.bag.has("tripod"):return "invalid"
		var probe=s.duplicate(false)
		probe.mode="bench"
		if not g.gauge.valid(probe) or not g.gauge.underside.valid(probe):return "invalid"
		if (q.phase>0)!=(q.marks==3):return "invalid"
	else:
		if s.beat!=count or s.chapter not in s.get("saved_chapters",[]):return "invalid"
	if (q.actor!="")!=(q.id=="pair" and q.phase>=1):return "invalid"
	if q.id=="pair" and q.marks!=0:return "invalid"
	if q.v>=3:
		if not q.get("stow") is int or q.stow<0 or q.stow>3:return "invalid"
		if q.stow>0 and (q.id!="pair" or q.phase!=4):return "invalid"
		if closing(q) and (s.mode!="handling" or s.line!=2):return "invalid"
		if q.stow==3 and (s.mode!="talk" or q.part!="finish" or s.line!=3):return "invalid"
		if q.id=="pair" and q.stow!=0 and prior.is_empty():return "invalid"
	elif q.has("stow"):return "invalid"
	if q.id=="098":
		if absi(q.slide)>1 or q.phase<4 and q.slide!=0 or q.phase==5 and q.slide!=0:return "invalid"
		if q.offset not in [2,3,4]:return "invalid"
		if (q.phase<2 and q.marks==3) or (q.phase==0 and q.marks!=0) or (q.phase>=2 and q.marks!=3):return "invalid"
		if q.first<0 or q.first>3 or q.second<0 or q.second>3:return "invalid"
		if (q.phase>=3)!=(q.first==3) or (q.phase>=4)!=(q.second==3):return "invalid"
		if q.phase<2 and q.first!=0 or q.phase<3 and q.swapped or q.phase>=4 and not q.swapped or not q.swapped and q.second!=0:return "invalid"
	elif q.first!=0 or q.second!=0 or q.offset!=0 or q.slide!=0 or q.get("swapped")!=false:return "invalid"
	if s.mode=="talk":
		if s.after!="handwork" or q.part=="title":return "invalid"
		if prior.is_empty():
			if not pages[q.id].has(q.part) or s.dialogue!=pages[q.id][q.part]:return "invalid"
		elif prior.get(q.id,{}).get(q.part,"")!="\n".join(s.dialogue).sha256_text():return "invalid"
		if s.line<0 or s.line>=s.dialogue.size() or s.key!="held_"+q.id+"_"+q.part:return "invalid"
		if q.part=="intro" and (q.phase!=0 or q.marks!=0 or q.attempts>0) or q.part=="finish" and q.phase!=LAST[q.id]:return "invalid"
		if q.part=="touch" and (q.phase!=(1 if q.id=="001" else 2) or q.first!=0):return "invalid"
		if q.id=="098" and q.part=="wrong" and q.swapped:return "invalid"
		var row=s.dialogue[s.line].split("|",true,2)
		if row.size()!=3 or s.get("who")!=g.flow.names_back.get(row[0],row[0]) or s.get("mood")!=row[1] or s.get("quote")!=row[2]:return "invalid"
		if q.part in ["b","j"] and (q.actor!=q.part or q.phase!=1):return "invalid"
		if q.part=="wrong" and (q.phase!={"001":0,"pair":1,"098":3}[q.id] or q.attempts==0):return "invalid"
	elif q.part!="" or (q.phase==LAST[q.id] and not closing(q)) or s.get("dialogue")!=[] or s.get("key")!="" or s.get("quote")!="":return "invalid"
	var header="hand1/" if q.v==1 else "hand2/"+q.origin+"/" if q.v==2 else "hand3/"+q.origin+"/"+str(q.stow)+"/"
	return header+"%s/%d/%d/%d/%d/%s/%s/%d/%d/%d"%[q.id,q.phase,q.marks,q.first,q.second,q.part,q.actor,q.offset,int(q.swapped),q.slide]

func reset():
	held=""
	drift=.0
	pressure=.0
	anim=""
	elapsed=.0
	age=.0
	t=.0
	notice=""
	return_at=.0
	memo=0
	path_meter=.0

func start(id):
	if not ready_for(id):return
	reset()
	var s=g.s
	var kept={}
	for name in RETURN:
		if s.has(name):kept[name]=s[name]
	kept=kept.duplicate(true)
	s.examine={"id":id,"v":3,"stow":0,"origin":anchor(s,id,kept),"phase":0,"actor":"","part":"","marks":0,"attempts":0,"first":0,"second":0,"slide":0,"offset":randi_range(2,4) if id=="098" else 0,"swapped":false,"old":kept}
	s.loc=PLACES[id]
	s.clock="" if id!="001" else s.clock
	s.shot=""
	s.other=""
	s.erase("remote")
	if id=="098":s.bg="nocturnetable21"
	if id=="pair":s.bg="hushbench21"
	say("intro")

func say(part):
	var q=record()
	q.part=part
	reset()
	g.s.key="held_"+q.id+"_"+part
	g.fade_cut(.27)
	g.flow.talk(pages[q.id][part],"handwork")
	g.checkpoint()

# Before the final narrative line of the existing exchange the player
# closes the feet and guides the instrument into the raised cuff.
func stow_before_next():
	if not active() or g.s.mode!="talk":return false
	var q=record()
	if q.id in ["pair","001","098"]:return false
	g.auto=false
	g.fast=false
	q.part=""
	q.stow=1
	g.s.mode="handling"
	g.s.dialogue=[]
	g.s.quote=""
	g.s.shot=""
	g.s.key=""
	g.fade_cut(.22)
	boundary()
	return true

func finish_stow():
	var q=record()
	q.stow=3
	q.part="finish"
	reset()
	g.s.mode="talk"
	g.s.line=3
	g.s.key="held_pair_finish"
	g.s.dialogue=pages.pair.finish
	g.reset_focus()
	g.sound.fx("pocketseam",.63,.88)
	g.flow.set_line()
	g.checkpoint()

func closing(q):
	return q.id=="pair" and q.phase==4 and q.get("stow",0) in [1,2]

func grasp_link(q):
	if q.stow==1:
		return ["收针，再合拢两足","捏住铜片往上提。先让中针离开布面，继续上提，直到两边陶足都扣回弧背。"]
	return ["送进两道浅棱之间","从白序的指尖向右推。贴着布口正中走，指腹碰到包边就停。也可点一下梭身。"]

func after_talk():
	var q=record()
	if q.part=="finish":
		g.s.flags[g.s.chapter+".touched_"+q.id]=q.actor if q.id=="pair" else true
		if q.id=="pair":g.s.flags["001.hand_"+q.actor]=true
		g.files.earn(TROPHY[q.id])
		if q.id=="pair":g.files.mark_cg("seamclosing21")
		if q.id=="098":g.files.mark_cg("rightbrace21")
		if q.id=="001":g.files.mark_cg("restlens")
		leave()
		return
	q.part=""
	g.s.mode="handling"
	g.s.after="handwork"
	g.auto=false
	g.fast=false
	boundary()

func put_back(s):
	var q=s.examine
	for name in RETURN:
		if q.old.has(name):s[name]=q.old[name]
		else:s.erase(name)
	s.mode="bench" if q.id=="001" else "finish"
	s.erase("examine")

func leave():
	if not active():return false
	put_back(g.s)
	g.auto=false
	g.fast=false
	g.text_hidden=false
	g.vocals.stop_line()
	g.sound.fx("pocketseam",.46)
	g.fade_cut(.32)
	boundary()
	return true

func boundary():
	reset()
	g.reset_focus()
	g.checkpoint()

func hint(deep=false):
	var q=record()
	if q.id=="pair":return ["谁先说清要核对的那一栏？点选他手里的阅片。","纪行舟要念封签末三位。你打算让他看到哪些内容？","要问门厅值班员，得先圈出检材交到他手里的时间。","到站了。收回两个临时授权。"][mini(3,q.phase)]
	if closing(q):return grasp_link(q)[1]
	return TIPS[q.id][q.phase] if deep else POINTS[q.id][q.phase]+"。"+TIPS[q.id][q.phase]
func error(text):
	var q=record()
	q.attempts+=1
	notice=text
	age=4.8
	g.sound.fx("tick",.36,.66)
	g.checkpoint()
func wrong():
	var q=record()
	q.attempts+=1
	if q.id=="pair":q.phase=1
	say("wrong")
func action(id):
	if id.begins_with("hf:"):return id.trim_prefix("hf:")
	return ""

func start_drag(id,p):
	var a=action(id)
	if not active() or g.s.mode!="handling" or anim!="" or a not in ["left","right","body","press","lower","loop","clock","fan0","fan1","trace0","trace1","rule","pinhome","nestslide"]:return
	held=a
	origin=p
	cursor=p
	age=.0
	drift=.0
	pressure=.0
	path_meter=.0
	memo=0

func delta():
	return cursor-origin
func paper_offset():
	var q=record()
	if held!="rule":return float(q.slide)
	return clampf(q.slide+delta().x/surface.clocks.PITCH,-1.,1.)

func move(id,p):
	if held=="" or held!=action(id):return
	cursor=p
	drift=maxf(drift,delta().length())
	var q=record()
	match held:
		"body","left","right":
			var part=surface.palm_zone(p)
			if part>0 and not memo&part:
				memo|=part
				g.sound.fx("groove21",.62,1.05 if part==1 else .88)
				feel(.18,62)
		"press":
			pressure=clampf((delta().x*(1. if origin.x<660. else -1.)+delta().y*.44)/87.,0.,1.)
		"loop":
			pressure=clampf(delta().x/162.,0.,1.33)
			if absf(delta().y)>46.:memo=1
		"pinhome":
			pressure=clampf(-delta().y/144.,.0,1.)
			if absf(delta().x)>71.:memo=1
		"nestslide":
			pressure=clampf(delta().x/surface.RUN,.0,1.)
			if absf(delta().y)>45.:
				memo=1
				pressure=minf(pressure,.18)
			if memo>0:pressure=minf(pressure,.18)
		"lower":
			pressure=clampf(delta().y/170.,0.,1.)
		"fan0","fan1":pressure=clampf((delta().x*(-1. if held=="fan0" else 1.)-delta().y*.2)/122.,.0,1.)
	if held in ["loop","press","fan0","fan1","pinhome"]:
		if held=="pinhome" and memo!=0:pressure=minf(pressure,.41)
		var b=floori(pressure*5.)
		if b!=int(path_meter):
			path_meter=b
			g.sound.fx("tick",.17,1.05+.28*pressure)
			if b==5:feel(.32,43)
func feel(value,ms):
	if vibration>=0 and not g.is_replay and g.cfg.motion and Input.get_connected_joypads().has(vibration):
		Input.start_joy_vibration(vibration,value,.12*value,float(ms)*.001)

func release(id,p):
	if held=="" or held!=action(id):return false
	move(id,p)
	var a=held
	held=""
	if drift<9.:click(id);return true
	var q=record()
	match a:
		"body","left","right":
			var point=surface.palm_zone(p)
			if point==0:
				if a=="body":wrong()
				else:error("顺着铜片向内摸。细槽就在蓝窗和梭尖之间。")
			else:feel_grip(point)
		"press":
			if pressure<.77:error("还差一小段。捏两边铜片，遇到阻力再松开。")
			else:settle("squeeze",.65)
		"pinhome":
			if memo>0:error("一边抬高会压着另一侧。捏住两头，向上提。")
			elif pressure<.88:error("陶足还在外面。再提一点，等第二声轻响。")
			else:settle("pinhome",.36)
		"nestslide":
			if memo>0:error("梭尖顶在包边上了。顺着金线，平着送进去。")
			elif pressure<.92:error("梭尾还在外面。沿着绒衬再送一段。")
			else:settle("nestslide",.36)
		"lower":
			if not surface.fits(delta()):wrong()
			else:rest_feet()
		"loop":
			if memo!=0 or pressure>1.125:wrong()
			elif pressure<.89:error("窄布耳还没到压记。沿缝轻轻拉直。")
			else:settle("return",.94)
		"clock":
			if not surface.in_nest(delta()):error("白瓷翼的尖端还在绒窝外。把整只表往里面送。")
			else:seat_watch()
		"fan0","fan1":
			if pressure<.74:error("扇叶还没碰到止口。朝外拨到边。")
			else:open_fan(0 if a=="fan0" else 1)
		"rule":
			if absf(q.slide+delta().x/surface.clocks.PITCH)<.29 and absf(delta().y)<47.:register_zero()
			else:error("看两张读条的三角印。将它们排成一列就可以比较了。")
		"trace0","trace1":
			var i=0 if a=="trace0" else 1
			if surface.trace_matches(i,p):observe(i)
			else:error("移到针影所在的窄格。别让铜边遮住刻痕。")
	if anim=="":pressure=.0
	return true

func feel_grip(side):
	var q=record()
	if q.marks&side:error("这道槽已经摸到了。再找另一边。");return
	q.marks|=side
	g.sound.fx("groove21",.7,1.08 if side==1 else .91)
	feel(.23,85)
	if q.marks==3:
		q.phase=1
		say("touch")
	else:
		boundary()
		notice="一道浅槽。再摸一摸另一头。"
		age=3.6
func rest_feet():
	record().phase=2
	g.sound.fx("feltbed",.74)
	say("touch")
func seat_watch():
	record().phase=1
	g.sound.fx("feltbed",.73)
	boundary()
func open_fan(i):
	var q=record()
	if q.marks&(1<<i):return
	q.marks|=1<<i
	g.sound.fx("reedlock",.6,.85+.18*i)
	if q.marks==3:
		q.phase=2
		g.sound.fx("clockpair21",.68)
		say("touch")
	else:boundary()
func observe(i):
	var q=record()
	if q.phase==2:
		q.first|=1<<i
		if q.first==3:q.phase=3
	elif q.phase==3 and q.swapped:
		q.second|=1<<i
		if q.second==3:
			q.phase=4
			q.slide=1 if randi_range(0,1)==1 else -1
	else:return
	g.sound.fx("pencil",.55)
	boundary()
func register_zero():
	record().slide=0
	g.sound.fx("cloth21",.43,1.49)
	boundary()

func settle(name,n):
	anim=name
	t=.0
	length_=n if g.cfg.motion else .01
	settle_from=pressure if name in ["pinhome","nestslide"] else .0
	g.sound.fx("cloth21" if name in ["return","nestslide","nestslide_auto"] else "groove21" if name=="pinhome_auto" else "reedlock",.65)
	feel(.38,70)
func click(id):
	if not active():
		if id in ["hf:001","hf:pair","hf:098"]:start(action(id))
		return
	if g.s.mode!="handling":return
	var q=record()
	var a=action(id)
	if a=="leave":leave();return
	if q.id=="pair":
		match q.phase:
			0:
				if a not in ["b","j"]:return
				q.actor=a
				q.phase=1
				say(a)
			1:
				if a=="full" or a=="file":wrong();return
				if a!="seal":return
				q.phase=2
				say("touch")
			2:
				if a=="annex" or a=="stamp":
					error("这是进附件库的时间。检材先交到馆方手里，之后才进库。" if a=="annex" else "调出副本时，检材早就交到馆里了。再往前找。")
					return
				if a!="time":return
				q.phase=3
				g.sound.fx("signal")
				boundary()
			3:
				if a!="revoke":return
				q.phase=4
				say("finish")
		return
	if anim!="":return
	pressure=.0
	if q.id=="001":
		if q.phase==0:
			if a in ["left","right"]:feel_grip(1 if a=="left" else 2)
			elif a=="body":wrong()
		elif a=="press":
			settle("squeeze_auto",1.03)
	elif q.id=="pair":
		match q.phase:
			0:
				if a in ["b","j"]:
					q.actor=a
					q.phase=1
					say(a)
			1:
				if a=="lower":settle("lower_auto",.68)
				elif a=="loop":wrong()
			2:
				if a=="loop":settle("return_auto",1.61)
				elif a=="lower":error("别挪开握片。另一只手轻牵布耳。")
			3:
				if a=="rest":
					q.phase=4
					say("finish")
				elif a=="pulled":
					q.phase=2
					error("留神看松手的后一刻。再试一次，留意细线停在哪一道影子上。")
				elif a=="again":
					q.phase=2
					boundary()
			4:
				if q.get("stow")==1:
					if a=="pinhome":settle("pinhome_auto",1.42)
					elif a=="block":error("中针还在布面上。收进弧背再挪动。")
				elif q.get("stow")==2:
					if a=="nestslide":settle("nestslide_auto",1.79)
					elif a=="latch":error("纪行舟已经抬好了套口。推左边的扁梭。")
	else:
		match q.phase:
			0:
				if a=="clock":settle("seat",.79)
			1:
				if a in ["fan0","fan1"]:settle(a,.48)
			2,3:
				if q.phase==3 and not q.swapped:
					if a=="swap":
						q.swapped=true
						g.sound.fx("clockpair21",.64)
						boundary()
						g.fade_cut(.36)
					elif a=="one":wrong()
				elif a in ["trace0","trace1"]:observe(0 if a=="trace0" else 1)
			4:
				if q.slide!=0:
					if a=="rule":register_zero()
					return
				if a=="common":
					q.phase=5
					say("finish")
				elif a.begins_with("pick_"):error("这一格没能同时落在两张读条里。顺着边线找颜色重叠的地方。")

func step(dt):
	if not active():return
	elapsed+=dt
	if g.s.mode=="talk":
		if g.s.line==0:return_at=elapsed
		return
	age=maxf(.0,age-dt)
	if held!="" and g.down=="":
		held=""
		pressure=.0
	if anim=="":return
	t=minf(1.,t+dt/length_)
	var auto_=anim.ends_with("_auto")
	if anim in ["squeeze","squeeze_auto","return","return_auto"]:
		var n=.43 if auto_ else .0
		pressure=smoothstep(.0,maxf(.01,n),t) if t<n else 1.-smoothstep(n+.08,1.,t)
	elif anim in ["pinhome","pinhome_auto","nestslide","nestslide_auto"]:
		pressure=lerpf(settle_from,1.,smoothstep(.0,.92,t))
		if anim=="pinhome_auto" and path_meter==0 and pressure>=.38:
			path_meter=1.
			g.sound.fx("reedlock",.42,1.24)
	else:pressure=smoothstep(.0,1.,t)
	if t<1.:return
	var what=anim
	var q=record()
	anim=""
	pressure=.0
	match what:
		"squeeze","squeeze_auto":
			q.phase=2
			say("finish")
		"return","return_auto":
			q.phase=3
			boundary()
		"pinhome","pinhome_auto":
			q.stow=2
			boundary()
			g.sound.fx("reedlock",.63,.77)
			g.fade_cut(.23)
		"nestslide","nestslide_auto":finish_stow()
		"lower_auto":rest_feet()
		"seat":seat_watch()
		"fan0","fan1":open_fan(0 if what=="fan0" else 1)

func draw():
	if record().id=="pair":
		train(record())
		return
	surface.show_scene(self)

func train(q):
	var t=elapsed if g.cfg.motion else 2.
	var spoken=g.s.mode=="talk"
	var reel=g.stage.cinema()
	var face=q.phase if not spoken else (1 if q.part=="intro" and g.s.line in [1,3] else 2 if q.part=="touch" else 0)
	if face in [1,2]:reel.cut("satchel23",face-1)
	else:photo("duet23",Rect2(0,0,W,H),Color.WHITE,1.014)
	reel.glass(t)
	if spoken:return
	# Register touch regions directly in the readout held in each cel.
	# Both the projection and its tether can be used, including with Tab.
	var fields=[
		[["b","白序　请对方核封签",674,678,169,584],["j","纪行舟　请对方核时间",1451,686,966,584]],
		[["full","整页检材图",848,204,335,234],["file","身份登记号",865,400,371,388],["seal","法医封签号",1136,518,1172,614]],
		[["time","馆方签收",855,225,1095,158],["annex","附件入库",1044,364,1177,304],["stamp","副本调出",624,525,141,564]],
		[["revoke","收回双方阅片权限",796,559,642,649]]
	][q.phase]
	gradient(0,615,W,213,fade(DEEP,.0),fade(DEEP,.96))
	rect(0,819,W,81,fade(DEEP,.96))
	for field in fields:
		var id="hf:"+field[0]
		var anchor=Vector2(field[2],field[3])
		var x=field[4]
		var y=field[5]
		var c=SUN if q.phase==2 or field[0]=="j" else MINT
		var near=hit(id,anchor.x-66.,anchor.y-37.,132.,74.)
		var focused=hit(id,x,y,330.,60.) or near
		var a=Vector2(clampf(anchor.x,x+14.,x+316.),y+30.)
		g.draw_line(anchor,a,fade(DEEP,.71),4.5,true)
		g.draw_line(anchor,a,c,1.9,true)
		disc(anchor.x,anchor.y,12.,DEEP)
		circle(anchor.x,anchor.y,14.,c,2.4)
		disc(anchor.x,anchor.y,5.,c)
		if focused or q.phase==3:
			circle(anchor.x,anchor.y,23.+(4.*sin(t*4.) if g.cfg.motion else 0.),c,2.)
		rect(x,y,330,60,c if focused else fade(DEEP,.93))
		rect(x,y,5,60,c)
		fit(field[1],x+24,y+39,287,23,DEEP if focused else PAPER,"bold")
	pill("hf:leave","回到案卷",72.,795.,170.,56.)
	fit(notice if age>0. else hint(),286,828,1106,23,SUN if age>0. else PAPER,"bold")
	txt("0%d / 04"%(q.phase+1),1419,828,18,DIM,"mono")

func offer():
	var id="pair" if g.s.chapter=="001" else "098"
	if not ready_for(id):return
	var done=g.s.flags.has(g.s.chapter+".touched_"+id)
	var hover=hit("hf:"+id,971.,172.,513.,193.)
	var pic="duet23" if id=="pair" else "rightbrace21"
	var area=Rect2(971.,172.,513.,193.)
	if id=="098":surface.clocks.at_wrist(area,.0,1.025 if hover else 1.,Vector2(.44,.28))
	else:photo(pic,area,Color.WHITE,1.025 if hover else 1.,Vector2(.44,.28))
	gradient(971.,172.,513.,193.,fade(BACK,.04),fade(BACK,.89))
	gradient(971.,259.,513.,106.,fade(BACK,.0),fade(BACK,.86))
	txt("二人时刻    /    "+("再看一次" if done else "先歇一会儿"),994.,293.,18,SUN,"bold")
	txt(pages[id].title,992.,339.,30,PAPER,"heading")
	arrow(1442.,316.,SUN if hover else MINT,1.3)
	if hover:corner(971.,172.,513.,193.,SUN)
func drawer():
	if not ready_for("001"):return false
	var done=g.s.flags.has("001.touched_001")
	var sign=g.gauge.signs
	var on=hit("hf:001",568.,230.,93.,72.)
	on=sign.action(2,"hf:001",done) or on
	sign.key(2,sign.TOUCH,done,on)
	return on


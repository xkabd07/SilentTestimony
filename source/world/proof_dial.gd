extends "res://ui/ink.gd"
# Contact negatives in the P-7 report case. Different source observations,
# a shared time string and a common issuing clock are three distinct claims.
const Face=preload("res://world/proof_face.gd")
const WHAT=["原始依据","成文时刻","出单暗纹"]
const TEXT=[
	["智核心跳","13:07:12.000","P-7 / 04"],
	["体温推算","13:07:12.000","P-7 / 04"],
	["锚内追加","13:07:12.000","P-7 / 04"]]
const NOTES=["三种依据，方法各异。还要查谁把时间写在纸上。","三个末尾都是 .000。只凭数字相同，仍可能是各自报时。","三处暗纹叠成一个 P-7。三份成文共用一只钟。原始计时仍要另查。"]
var held=""
var from=Vector2.ZERO
var to=Vector2.ZERO
var spread=.0
var press=.0
var stamp=.0
var previous=-1
var snapped=false
var returns=.0
var origin=Vector2.ZERO
var destination=Vector2.ZERO
var layer=-1
var focus_on=-1
var view
var saved_copy={}
var panel=-1

func _init(owner):
	super(owner)
	view=Face.new(g)

func blank():
	return {"chosen":[-1,-1,-1],"held":false,"seen":[],"origin":[],"matches":[]}

func prepare(b,restoring=false):
	cancel()
	if b.get("tool")!="reports":return
	if not b.has("press22"):
		b.press22=blank()
		# An earlier answer from the old count screen already honoured the
		# same source. A blank count still lets the player take the impressions.
		if b.turn and b.stage==3:
			b.press22.chosen=[2,2,2]
			b.press22.held=true
			b.press22.seen=[2]
		for n in b.tapped:
			if n<3:b.press22.origin.append(n)
			if n>=6:b.press22.matches.append(n-6)
	spread=1. if restoring and b.stage==3 else .0
	press=float(b.press22.held)
	stamp=.0
	previous=-1
	returns=.0
	layer=-1
	focus_on=-1
	snapped=false

static func integer(v,lo,hi):
	return v is int and v>=lo and v<=hi

static func order(v):
	if not v is Array or v.size()>3:return false
	for i in v:
		if not integer(i,0,2) or v.count(i)!=1:return false
	return true

static func full(v):
	return order(v) and v.size()==3

static func tested(z):
	if z.chosen.has(-1):return -2
	if z.chosen[0]!=z.chosen[1] or z.chosen[1]!=z.chosen[2]:return -1
	return z.chosen[0]

static func valid(s,beat):
	var b=s.get("bag",{})
	if not b is Dictionary:return false
	if beat.get("type")!="bench" or beat.get("tool")!="reports":
		return not b.has("press22") and b.get("tool")!="reports"
	if s.get("mode")!="bench" or b.get("tool")!="reports":return false
	if not integer(b.get("stage"),0,3) or not integer(b.get("slot"),0,2):return false
	if not b.get("tapped") is Array or not b.get("labels") is Dictionary or not b.get("turn") is bool:return false
	if not b.get("note") is String or b.note.length()>512:return false
	if typeof(b.get("wrong")) not in [TYPE_FLOAT,TYPE_INT] or not is_finite(float(b.wrong)) or b.wrong<0. or b.wrong>1.46:return false
	for k in b.labels:
		if k not in ["0","1","2"] or not integer(b.labels[k],0,5):return false
	var names=[]
	var plates=[]
	for n in b.tapped:
		if not integer(n,0,8) or b.tapped.count(n)!=1:return false
		if n<=2:
			if not plates.is_empty():return false
			names.append(n)
		elif n==4:
			if names.size()<3 or not plates.is_empty():return false
		elif n>=6:
			if names.size()<3 or 4 not in b.tapped:return false
			plates.append(n-6)
		else:return false
	if b.stage!=(0 if names.size()<3 else 1 if 4 not in b.tapped else 2 if plates.size()<3 else 3):return false
	if b.turn and b.stage!=3:return false
	if not b.has("press22"):return true
	var z=b.press22
	if not z is Dictionary or not order(z.get("origin")) or not order(z.get("matches")):return false
	if z.origin!=names or z.matches!=plates or not order(z.get("seen")):return false
	if not z.get("chosen") is Array or z.chosen.size()!=3 or not z.get("held") is bool:return false
	for value in z.chosen:
		if not integer(value,-1,2) or (b.stage<3 and value!=-1):return false
	if b.stage<3 and (z.held or not z.seen.is_empty()):return false
	if z.held and (tested(z)==-2 or tested(z)>=0 and not tested(z) in z.seen):return false
	return b.turn==(z.held and tested(z)==2)

static func entry_ok(e):
	var v=e.get("press22",{})
	return v is Dictionary and full(v.get("sheets")) and full(v.get("marks")) and order(v.get("tests")) and 2 in v.tests

static func caption(e):
	if not entry_ok(e):return "旧摘录    /    三份报告"
	var q=e.press22
	var names=[]
	for i in q.tests:names.append(WHAT[i])
	return "已合印    /    "+"   ·   ".join(names)

func finish(b):
	var z=b.press22
	g.s.origin_copy22={"sheets":z.origin.duplicate(),"marks":z.matches.duplicate(),"tests":z.seen.duplicate()}
	if z.seen.size()==3:g.files.earn("allpapers")

func attach(e):
	if g.s.has("origin_copy22"):
		e.press22=g.s.origin_copy22
		g.s.erase("origin_copy22")
		e.certainty="成文端同源，不能独立印证死亡秒数"

func add(b,n):
	var z=b.press22
	if n<3 and n not in z.origin:z.origin.append(n)
	if n>=6 and n-6 not in z.matches:z.matches.append(n-6)
	if n>=6 and n-6 in z.matches and z.matches.size()==3:
		g.sound.fx("unspool22",.74)
	else:g.sound.fx("wetstamp22",.7,1.03-.045*(n%3))

func settled(b):
	return spread>=1. and is_equal_approx(press,float(b.press22.held)) and stamp<=.01

func update(b,dt):
	var speed=dt if g.cfg.motion else 10.
	if b.stage==3:spread=minf(1.,spread+1.23*speed)
	var v=b.press22
	press=move_toward(press,float(v.held),speed*2.28)
	if v.held and press>=.91 and snapped:
		snapped=false
		g.sound.fx("reedlock22",.57,.87 if tested(v)!=2 else 1.136)
	returns=move_toward(returns,.0,dt*1.1)
	stamp=move_toward(stamp,.0,speed*2.51)

func clue(b):
	var z=b.press22
	if z.held and b.turn:return "三页各有依据。先保留共同出单这一条，再去核实三种原始资料。"
	if z.held:return "再按一次橙色压舌掀开，也可直接在任一张上改取另一处。要找谁把时间写在纸上，读页脚的出单暗纹。"
	if -1 not in z.chosen:return "按住右边的橙色压舌往里推，或轻触一次，三张取下的字会重叠。"
	return "每张拓片各取一处，点一下就能放进匣里。三份的出单暗纹都在靠近转轴的那一头，能说明成文来源。"

func explain(b):
	var z=b.press22
	if z.held:
		var k=tested(z)
		if k<0:return "三层取自不同栏。点错开的那一栏换印，或松开压舌重取。"
		return NOTES[k]
	if -1 not in z.chosen:return "按下橙色压舌，看三张拓片能叠出什么。还可以松开，换一栏重叠。"
	if g.bench.Morning.seen(g.s.ev.get("window",{})):
		return "窗里两束亮线来自同一盏灯。纸上的时间呢？每张取一处放进匣里，查是谁写的。"
	return "三张成文时间出自哪里？从每张拓片取一栏，拖进匣里，或直接点按。"

func retrieve(b,n,p):
	if n<0 or n>=9:return
	var z=b.press22
	var i=floori(float(n)/3.)
	var j=n%3
	if z.held:
		z.held=false
		b.turn=false
		g.sound.fx("opseat22",.44,.79)
	var swap=z.chosen[i]
	if swap==j:z.chosen[i]=-1
	else:z.chosen[i]=j
	layer=n
	origin=view.source_point(n)
	if p!=Vector2.ZERO and p.distance_to(origin)<135.:origin=p
	destination=view.outlet(i)
	stamp=1. if g.cfg.motion and swap!=j else .0
	returns=.0
	previous=n
	g.sound.fx("wetstamp22",.71,.928+.092*i)
	g.checkpoint()

func close(b):
	var z=b.press22
	if z.held:
		z.held=false
		b.turn=false
		snapped=false
		g.sound.fx("reedlock22",.66,.81)
	elif -1 in z.chosen:
		focus_on=z.chosen.find(-1)
		b.note=["现场","法医","身份锚"][focus_on]+"那张还没取印。再选一处。"
		g.sound.fx("optooth22",.55,.83)
		returns=1.
	else:
		z.held=true
		snapped=true
		g.sound.fx("pressheel22",.84)
		var comparison=tested(z)
		if comparison>=0 and comparison not in z.seen:z.seen.append(comparison)
		b.turn=comparison==2
		if comparison==-1:
			b.note=""
			returns=1.
		if b.turn:g.sound.fx("opjoin22",.38,.68)
	# Testing a hypothesis is reversible. Only an opinion submitted for
	# filing is judged, so trying the timestamp never consumes rare eligibility.
	g.checkpoint()

func click(id,b,p=Vector2.ZERO):
	if b.stage!=3 or not id.begins_with("reed:"):return
	b.note=""
	b.wrong=.0
	var what=id.get_slice(":",1)
	var n=int(id.get_slice(":",2))
	match what:
		"field":retrieve(b,n,p)
		"catch":close(b)
		"clear":
			if n>=0 and n<3 and b.press22.chosen[n]>=0:
				retrieve(b,n*3+int(b.press22.chosen[n]),Vector2.ZERO)
		"glass":b.note="在左边每张拓片上各取一栏，橙色压舌能把这三栏合在一起。"

func cancel():
	held=""
	from=Vector2.ZERO
	to=Vector2.ZERO

func down(id,p):
	if not id.begins_with("reed:"):return
	held=id
	from=p
	to=p

func move(id,p):
	if held==id:to=p

func up(id,dest,p,b):
	if not id.begins_with("reed:"):return false
	if held!=id:return true
	var drag=p-from
	cancel()
	if drag.length()<=17. and id==dest:click(id,b,p)
	elif id=="reed:catch" and drag.x< -25.:click(id,b,p)
	elif id.begins_with("reed:field:") and (dest=="reed:glass" or dest.begins_with("reed:clear:") or p.distance_to(view.PUPIL)<234.):
		click(id,b,p)
		origin=p
	elif id.begins_with("reed:clear:") and p.x<875.:click(id,b,p)
	return true

func key(code,b):
	if code in [KEY_F,KEY_E]:click("reed:catch",b);return true
	if code not in [KEY_LEFT,KEY_RIGHT,KEY_1,KEY_2,KEY_3]:return false
	var i=0
	if g.focus_id.begins_with("reed:field:"):i=int(g.focus_id.get_slice(":",2))
	if code in [KEY_1,KEY_2,KEY_3]:i=(code-KEY_1)*3+(i%3)
	elif g.focus_id.begins_with("reed:field:"):i=int(i/3)*3+posmod(i+(1 if code==KEY_RIGHT else -1),3)
	else:i=0
	g.focus_id="reed:field:"+str(i)
	g.keyboard=true
	g.hover=""
	g.sound.fx("move",.4)
	return true

func open_copy(e):
	saved_copy=e
	panel=2
	return e.get("id")=="p7"

func read_click(id):
	if id=="back":g.shell.back()
	elif id.begins_with("reed:read:"):
		var chosen=int(id.get_slice(":",2))
		if chosen!=2 and (not entry_ok(saved_copy) or chosen not in saved_copy.press22.tests):return
		panel=chosen
		g.sound.fx("wetstamp22",.62,.89+panel*.073)

func read_copy():
	view.archive(self,saved_copy,panel)

extends "res://ui/ink.gd"
# A comparison rig for the public layer. Unlike a reader at the station it
# can only juxtapose two released records. It never interrogates an anchor.
const Lens=preload("res://world/registry_scope.gd")
const STEP=68.
const CODE=2
const ROW=5
const NOTE_FIELDS=["姓名","状态","登记号","日期","受理处"]
var display
var age=.0
var unfolding_fx=false
var tilt=.0
var pull=[.0,.0]
var link=.0
var peel=.0
var trace=.0
var held=""
var first=Vector2.ZERO
var here=Vector2.ZERO
var amount=.0
var last_error=-1
var crossfade=.0
var slide=.0
var crossed=false
var review={}
var select=-1
var ticked=false
var mask=.0

func _init(owner):
	super(owner)
	display=Lens.new(g)

func active():
	return g.screen=="play" and g.s.get("mode","")=="bench" and g.s.bag.get("tool","")=="registry"

func blank():
	return {"pins":[],"first":-1,"pair":false,"chron":0,"filing":-1}

func begin(b,restore=false):
	cancel()
	age=1.4 if restore else .0
	tilt=.0
	last_error=-1
	crossfade=.0
	ticked=false
	pull=[.0,.0]
	if b.get("tool","")!="registry":return
	g.s.clock="21:03"
	if not b.has("film22"):
		# Old recordings began with both leaves fitted. A saved correct
		# conclusion survives. An open annotation stays open.
		b.film22=blank()
		if restore:
			b.film22.pins=[0,1]
			b.film22.pair=b.turn and b.get("scope",-1)==1
			b.film22.filing=1 if b.film22.pair else -1
		b.erase("scope")
	var z=b.film22
	for j in 2:pull[j]=float(j in z.pins)
	link=float(z.pair)
	peel=float(b.turn)
	trace=float(z.chron>0)
	mask=float(z.filing==1)
	if restore and not g.is_test:g.sound.set_scene("kitchen")

static func index_ok(v,lo,hi):
	return typeof(v) in [TYPE_INT,TYPE_FLOAT] and is_finite(float(v)) and v==floor(v) and v>=lo and v<=hi

static func order_ok(order):
	if not order is Array or order.size()>2:return false
	for i in order:
		if not index_ok(i,0,1):return false
	return order.size()<2 or order[0]!=order[1]

static func valid(s,beat):
	var b=s.get("bag",{})
	var desk=beat.get("type")=="bench" and beat.get("tool")=="registry"
	if not b is Dictionary:return false
	if not desk:return not b.has("film22") and b.get("tool")!="registry"
	if s.get("mode")!="bench" or b.get("tool")!="registry":return false
	if not b.get("note") is String or b.note.length()>512:return false
	if typeof(b.get("wrong")) not in [TYPE_FLOAT,TYPE_INT] or not is_finite(float(b.wrong)) or b.wrong<0. or b.wrong>1.46:return false
	if not index_ok(b.get("offset"),-2,2) or not index_ok(b.get("scope",-1),-1,1) or not b.get("turn") is bool:return false
	if b.turn and b.offset!=0 or not b.turn and b.get("scope",-1)!=-1:return false
	if not b.has("film22"):return true
	var z=b.film22
	if not z is Dictionary or not order_ok(z.get("pins")) or not z.get("pair") is bool:return false
	if not index_ok(z.get("first"),-1,9) or not index_ok(z.get("chron"),0,2) or not index_ok(z.get("filing"),-1,1) or b.has("scope"):return false
	if z.pins.size()<2 and (b.offset!=-2 or b.turn):return false
	if z.first!=-1 and (not b.turn or z.pair):return false
	if z.pair and not b.turn or z.filing!=-1 and not z.pair:return false
	if z.chron>0 and (z.filing!=1 or not s.get("ev",{}).has("writes")):return false
	return true

func ready(b):
	var z=b.film22
	return b.turn and z.filing==1 and z.pair and z.pins.size()==2 and b.offset==0 and z.chron!=1

func capture(b):
	# The next get beat consumes this before the next frame is saved.
	g.s.pair_copy22={"order":b.film22.pins.duplicate(),"dated":b.film22.chron==2}

func attach_to(e):
	if g.s.has("pair_copy22"):
		e.film22=g.s.pair_copy22
		g.s.erase("pair_copy22")
		e.certainty="公示号相同。两处原始读取和复核结果仍待调取"
		if e.film22.dated:
			e.note+=" 对照写入册，建议早于今年两次额外写入。"

static func entry_ok(e):
	var z=e.get("film22")
	return z is Dictionary and order_ok(z.get("order")) and z.order.size()==2 and z.get("dated") is bool

static func caption(e):
	if not entry_ok(e):return "望津公示层    /    摘录复查"
	return ("先查进港" if e.film22.order[0]==0 else "先查馆内")+"    ·    对读登记号    /    "+("已核对写入年月" if e.film22.dated else "复核建议")

func warm(b):
	return b.film22.pins.size()==2 and not b.turn

func hint(b):
	var z=b.film22
	if z.pins.size()<2:return "两片都对折在书里。点银边和铜边，或把银片向左、铜片向右展开到对面的轴上。"
	if b.offset!=0:return "下片的字影能左右移。拖动它，或用两端的铜轴微调，直到上下两排细纹接成一条。"
	if not b.turn:return "两排刻纹已经接上。把铜边右端的小灰角朝书脊揭开，看看底下的小字。"
	if not z.pair:return "两行都叫陆原，也都在册。点一处 W 开头的登记号，再点另一行相同的栏，才有共同检索号。"
	if b.film22.filing!=1:return "灰字里说的是“建议”。归在待复核一侧，留出接收结果的位置。"
	if z.chron==1:return "找出 11836 年以后，第一条缺签收的写入。印着 11835 的那次已有签收。"
	if z.chron==2:return "六年前的建议早于两次写入。收起摘录，别把时间先后写成因果。"
	return "现在可以收存，也可以沿着灰字的年份对读五次写入。"

func prompt(b):
	var z=b.film22
	if z.pins.size()<2:return "拉开对折的两片公示记录。也能直接点按银边或铜边，先后不限。"
	if b.offset!=0:return "按住铜片左右移动字影，让两组细纹相接。也可以轻拨两枚铜轴。"
	if not b.turn:return "细纹已接合。向左揭起铜片右端的灰角，找出藏在下面的一行小字。"
	if not z.pair:
		if z.first>=0:return "已取「"+NOTE_FIELDS[int(z.first)%ROW]+"」。再向另一行取一处能与它相互查对的字段。"
		if g.keyboard or g.pad_active:return "用哪一栏能同时调取两地登记？左右切换栏位，确认后在另一片取一栏。"
		return "用哪一栏能同时调取两地登记？把两栏相连，也可以先后点按。"
	if b.film22.filing!=1:return "看灰字的原话。这一条该留在哪一侧？可把批注拖过去，或轻触铜轴。"
	if z.chron==1:return "对读五次写入。灰注之后，第一条没有法定签收的写入是哪一笔？"
	if z.chron==2:return "先有复核建议，后有这两次写入。两者有无关联，公示层无法回答。"
	return "待核。可直接存入夹层，或点灰字的年份，对照五次写入。"

func settled(b):
	for j in 2:
		if absf(pull[j]-float(j in b.film22.pins))>.002:return false
	return absf(tilt)<.6 and (not b.turn or peel>.98) and (not b.film22.pair or link>.98) and (b.film22.filing!=1 or mask>.98) and absf(trace-float(b.film22.chron>0))<.02

func step(b,dt):
	age+=dt
	if not g.cfg.motion:age=maxf(age,1.4)
	for j in 2:
		var docked=j in b.film22.pins
		if held=="op:unfold:"+str(j) and not docked:
			pull[j]=amount if g.cfg.motion else .0
		else:
			var start=pull[j]
			pull[j]=move_toward(start,float(docked),dt*2.1 if g.cfg.motion else 1.)
			if start<1. and pull[j]>=1. and docked:g.sound.fx("opseat22",.66,.982+.082*j)
	if held!="op:slide":tilt=move_toward(tilt,.0,dt*568. if g.cfg.motion else 999.)
	peel=move_toward(peel,1. if b.turn else amount if held=="op:corner" and g.cfg.motion else .0,dt*2.12 if g.cfg.motion else 1.)
	link=move_toward(link,float(b.film22.pair),dt*2.8 if g.cfg.motion else 1.)
	trace=move_toward(trace,float(b.film22.chron>0),dt*3. if g.cfg.motion else 1.)
	mask=move_toward(mask,float(b.film22.filing==1),dt*2.28 if g.cfg.motion else 1.)
	crossfade=move_toward(crossfade,.0,dt*.78)
	if b.offset==0 and not ticked and absf(tilt)<2. and not b.turn:
		ticked=true
		g.sound.fx("opjoin22",.71)
	if b.offset!=0:ticked=false

func fail(b,msg,which=-1):
	last_error=which
	crossfade=1.
	g.bench.wrong(msg)

func index_shift(b,i):
	var prev=int(b.offset)
	var newpos=clampi(i,-2,2)
	if prev==newpos:return
	b.offset=newpos
	if held!="op:slide":tilt=(prev-newpos)*STEP if g.cfg.motion else .0
	g.sound.fx("optooth22",.77,1.+newpos*.052)

func pair(b,i):
	var z=b.film22
	if not b.turn or z.pair or not index_ok(i,0,9):return
	if z.first<0 or (int(z.first)<ROW)==(i<ROW):
		z.first=i if i!=z.first else -1
		g.sound.fx("optooth22",.85,.8+.07*(i%ROW))
		return
	var old=int(z.first)
	z.first=-1
	if old%ROW!=i%ROW:
		fail(b,"一边取了"+NOTE_FIELDS[old%ROW]+"，另一边是"+NOTE_FIELDS[i%ROW]+"。两地要用同一种索引。",i)
	elif i%ROW==CODE:
		z.pair=true
		b.film22.filing=-1
		g.sound.fx("opjoin22",.78,1.14)
	else:
		fail(b,["两人都叫陆原，性别和年龄也一样。姓名找不到同一条登记索引。","“在册”只说明记录仍有效。其他人也会是绿色。","","两处活动恰好同日。按日期查还会得到那一天的其他记录。","受理处不同。试试两边都能拿来调档的标识。"][i%ROW],i)

func click(id,b):
	if not id.begins_with("op:"):return
	var key=id.get_slice(":",1)
	var i=int(id.get_slice(":",2))
	var z=b.film22
	b.wrong=.0
	b.note=""
	last_error=-1
	match key:
		"unfold":
			if i in [0,1] and i not in z.pins:
				z.pins.append(i)
				if not unfolding_fx:g.sound.fx("opfold22",.74,.97+.106*i)
				unfolding_fx=false
		"left","right":
			if warm(b):index_shift(b,int(b.offset)+(1 if key=="right" else -1))
		"slide":
			if warm(b) and b.offset!=0:index_shift(b,int(b.offset)+(-1 if b.offset>0 else 1))
		"class":
			if z.pair and z.filing!=1:b.note="比较记录的原话和两端的含义。点按一端的铜轴归类。"
		"corner":
			if warm(b) and b.offset==0:
				b.turn=true
				g.sound.fx("opturn22",.86)
		"sample":pair(b,i)
		"file":
			if not z.pair or b.film22.filing==1 or i not in [0,1]:return
			b.film22.filing=i
			if not i:fail(b,"“建议人工复核”下面没有结果或签名。不能当作已办结，实体也还不能认定。")
			else:g.sound.fx("opseat22",.8,.76)
		"date":
			if b.film22.filing==1 and z.chron<2 and g.s.ev.has("writes"):
				z.chron=1-int(z.chron)
				g.sound.fx("opturn22",.54,.8)
		"time":
			if z.chron!=1 or not i in [0,1,2,3,4]:return
			if i==3:
				z.chron=2
				g.sound.fx("pencil",.84)
			elif i==4:fail(b,"十月六日确实没有签收。往前还有一笔更早的写入。")
			else:fail(b,"这笔有法定签收，也早于灰注的年份。")
	g.checkpoint()

func grab(id,p,b):
	if not id.begins_with("op:"):return
	cancel()
	held=id
	first=p
	here=p
	slide=b.offset*STEP+tilt
	if held.begins_with("op:unfold:"):amount=pull[int(held.get_slice(":",2))]
	if held=="op:slide":b.note=""

func move(id,p,b):
	if id!=held or held=="":return
	here=p
	var q=p-first
	if q.length()>12.:crossed=true
	if not crossed:return
	if held.begins_with("op:unfold:"):
		var sign1=1. if held.ends_with(":1") else -1.
		amount=clampf(q.x*sign1/924.,.0,.982)
		if amount>.04 and not unfolding_fx:
			unfolding_fx=true
			g.sound.fx("opfold22",.74,.97+.106*int(held.ends_with(":1")))
	elif held=="op:slide" and warm(b):
		var raw=clampf(slide+q.x,-STEP*2.,STEP*2.)
		index_shift(b,roundi(raw/STEP))
		tilt=raw-b.offset*STEP if g.cfg.motion else 0.
	elif held=="op:corner" and not b.turn:amount=clampf((-q.x+.45*q.y)/363.,.0,.939)

func cancel():
	held=""
	unfolding_fx=false
	amount=.0
	crossed=false

func release(id,dest,p,b):
	if not id.begins_with("op:"):return false
	if held!=id:return true
	move(id,p,b)
	var key=id.get_slice(":",1)
	var moved=crossed
	var take=amount
	var played=unfolding_fx
	cancel()
	if not moved:
		if dest==id:click(id,b)
	elif key=="slide":g.checkpoint()
	elif key=="sample" and dest.begins_with("op:sample:") and id!=dest:
		b.film22.first=int(id.get_slice(":",2))
		click(dest,b)
	elif key=="class" and dest.begins_with("op:file:"):click(dest,b)
	elif key=="corner" and take>.32 or key=="unfold" and take>.34:
		unfolding_fx=played
		click(id,b)
		unfolding_fx=false
	return true

func key(code,b):
	if code not in [KEY_LEFT,KEY_RIGHT]:return false
	if warm(b):
		click("op:left" if code==KEY_LEFT else "op:right",b)
		return true
	var z=b.film22
	var ids=[]
	if b.turn and not z.pair:
		var k=(ROW if z.first<ROW else 0) if z.first>=0 else 0
		if g.focus_id.begins_with("op:sample:") and z.first<0 and int(g.focus_id.get_slice(":",2))>=ROW:k=ROW
		for j in ROW:ids.append("op:sample:"+str(k+j))
	elif z.pair and z.filing<1:ids=["op:file:1","op:file:0"]
	elif z.chron==1:
		for j in 5:ids.append("op:time:"+str(j))
	else:return false
	var idx=ids.find(g.focus_id)
	var step_=1 if code==KEY_RIGHT else -1
	var dest=ids[posmod(idx+step_,ids.size())] if idx>=0 else ids[0 if step_>0 else -1]
	if not g.hots.any(func(h):return h[0]==dest):return true
	g.keyboard=true
	g.focus_id=dest
	g.hover=""
	g.sound.fx("move",.38)
	return true

func draw(b):
	display.draw_active(self,b)
	display.bottom(prompt(b))

func open_copy(e):
	review=e
	select=-1
	return e.get("id")=="twins"

func show_copy():
	display.review(self,review,select)

func copy_action(id):
	if id=="back":g.shell.back()
	elif id.begins_with("op:read:"):
		select=int(id.get_slice(":",2))
		g.sound.fx("optooth22",.76)

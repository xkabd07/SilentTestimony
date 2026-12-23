extends "res://world/binder.gd"
# A two-point observation is done at the object. Neither a photograph
# nor a household drawing acquires a date through the act of measuring it.
const PIN=[Vector2(437,643),Vector2(567,643)]
const DOTS=[Vector2(1250,385),Vector2(1427,395)]
const TABS=[Vector2(286,377),Vector2(450,377)]
const TAB=Vector2(406.,268.)
const MEMO=Rect2(917.,236.,201.,340.)
const SOURCE=Rect2(1137.,284.,394.,224.)
const SLEEVE=Rect2(84.,242.,410.,439.)
const OFFSET=124.
const FRAME=Rect2(182.,292.,1236.,397.)
const QUESTION={
	"palm":"沿左手虎口描出磨厚的弧线",
	"homebook":"把上月的测点带到这一次",
	"seal":"给整道门缝留一张原照",
	"boots":"把可以另封的样本交给谭峻"}
const RESULT={
	"palm":"左手旧茧提示长久握物。右手沾了什么、何时沾上，还要等检验。",
	"homebook":"描片留作对照。复测同一个窄凹，翻到新页记今天的数。",
	"seal":"只能确认拍照时中段相连。贴封前的开门与清扫记录还要另查。",
	"boots":"靴底留下了长期磨痕。跟钉旁的沙可能后夹入，时间和来源另查。"}
const TASK={
	"palm":"法医附页   /   两只手",
	"homebook":"厨房   /   取出旧测点",
	"seal":"启封前   /   留存测距影像",
	"boots":"物证台   /   分存靴底痕迹"}
var records={}
var entry={}
var sweep=.0
var dwell=.0
var notice=.0
var drag_id=""
var origin=Vector2.ZERO
var cursor=Vector2.ZERO
var motion_drag=false
var pick=-1
var pulse=.0
var glint=.0
var effect=.0
var sample_at=Vector2.ZERO
var release_at=Vector2(1339.,360.)
var shift_px=.0
var aim=-1
var shutter=.0
var lens=false
var stripe=Vector2(813.,366.)
var zoom=1.
var mark=-1
const Palm=preload("res://world/palm_trace.gd")
const Print=preload("res://world/field_print.gd")
var sheets
var palm

func setup():
	records=g.files.read_json("res://data/optics.json")
	palm=Palm.new(g)
	sheets=Print.new(g)

func object_for(ch,id):return records.get(ch+"."+id,{})
func live():return object_for(g.s.chapter,g.s.temp.get("pending",""))
func active():return g.s.get("mode","")=="bench" and g.s.get("bag",{}).get("tool","")=="optic"

func blank(kind,b):
	# 0.21 had no instrument state. A tagged point on an existing save
	# is kept, but no new point is awarded by loading it.
	return {"kind":kind,"open":not b.tapped.is_empty(),"anchor":-1,
		"shift":1 if kind=="seal" and b.step==1 else 0,"picked":-1}

func start():
	clear_drag()
	entry=live()
	var b=g.s.bag
	if not b.has("scope"): b.scope=blank(g.s.temp.pending,b)
	dwell=.0
	notice=.0
	sweep=.0
	pulse=.0
	effect=.0
	glint=.0
	lens=false
	mark=-1
	pick=-1
	aim=-1
	sample_at=Vector2.ZERO
	shutter=1. if b.scope.open else 0.
	palm.hand_turn=shutter
	shift_px=b.scope.shift*OFFSET
	zoom=3.8 if b.q else 2.25
	stripe=Vector2(819.,384.)

func clear_drag():
	if palm:palm.clear()
	drag_id=""
	motion_drag=false
	pick=-1

static func number(n,lo,hi):return n is int and n>=lo and n<=hi

func valid(s):
	if not s.get("bag") is Dictionary:return true
	var b=s.bag
	# Through 0.21, the registry used this name for a two-way conclusion.
	# Legacy integers belong to that desk alone, never to an optical print.
	if b.get("tool")=="registry" and not b.has("film22"):
		return number(b.get("scope",-1),-1,1) and not b.has("impression")
	if b.get("tool","")!="optic":return not b.has("scope") and not b.has("impression")
	if s.get("chapter","")!="001" or not s.get("temp") is Dictionary:return false
	var key=s.temp.get("pending","")
	if not key is String or not TASK.has(key):return false
	if s.get("mode","") not in ["bench","talk"]:return false
	if s.get("mode","")=="talk" and (s.get("after")!="field" or b.get("step",-1)!=2):return false
	if s.get("annex",{})!={}:
		var a=s.annex
		if not a is Dictionary or a.get("id")!=(1 if key=="homebook" else 2) or a.get("inside")!=false or a.get("stage")!="field":return false
	if not number(b.get("step"),0,2) or not number(b.get("selected"),-1,1) or not number(b.get("q"),0,1):return false
	if not b.get("note") is String or b.note.length()>512:return false
	if not (b.get("wrong") is int or b.get("wrong") is float) or not is_finite(b.wrong) or b.wrong<.0 or b.wrong>1.46:return false
	if key!="palm" and b.has("track") and (not b.track is Array or not b.track.is_empty()):return false
	if not b.get("tapped") is Array or b.tapped.size()>2:return false
	for i in b.tapped:
		if not number(i,0,1) or b.tapped.count(i)!=1:return false
	if b.selected!=-1 and b.selected not in b.tapped:return false
	if (b.step>0)!=(b.tapped.size()==2):return false
	if b.has("impression") and (not b.impression is bool or not b.impression or b.step!=2 or not b.has("scope")):return false
	if b.has("scope") and b.step==2 and not b.has("impression") and s.get("mode","")!="talk":return false
	if key=="palm":
		if not b.has("scope") or not Palm.tracked(b.get("track")):return false
		if b.step==0 and not b.track.is_empty():return false
		if (b.step==2)!=(b.track.size()==3):return false
	if not b.has("scope"):return true
	var v=b.scope
	if not v is Dictionary or v.size()!=5 or v.get("kind")!=key or not v.get("open") is bool:return false
	if not number(v.get("anchor"),-1,1) or not number(v.get("shift"),-1,1) or not number(v.get("picked"),-1,1):return false
	if not v.open and not b.tapped.is_empty():return false
	if not v.open and v.picked!=-1:return false
	if v.shift!=0 and (key!="seal" or b.step!=1):return false
	if v.picked!=-1 and (b.step!=1 or key in ["seal","palm"] or key=="homebook" and v.picked!=0):return false
	if v.anchor!=-1:
		if b.step!=0 or key in ["boots","palm"]:return false
		if key=="homebook" and (not v.open or 1 in b.tapped):return false
		if key=="seal" and v.open:return false
	return true

func ready():
	var b=g.s.bag
	return active() and b.has("scope") and b.step==2 and b.scope.open and b.tapped.size()==2 and b.scope.anchor==-1 and b.scope.picked==-1 and b.scope.shift==0

func hint():
	var b=g.s.bag
	var k=b.scope.kind
	if b.step==2:return RESULT[k]
	if b.step==1:
		if k=="palm":return "从拇指根或食指侧起笔，连到淡色弧线的最低处，再到另一端。可以点三处，也可以沿着弧线慢慢划过。"
		if k=="homebook":return "将压在右页的描片送到左页空白处。可以拖动，也可以先取描片再点左页。"
		if k=="seal":return "把框沿向缺失的一端拉回，保留整张封条、它的下沿和两颗白菱，再按下快门。"
		return "磨损随整只靴存档。把钉帽旁的灰白颗粒影像放进左侧的送检袋，不触碰实物。"
	return live().hint

func clue():
	var b=g.s.bag
	var key=b.scope.kind
	if b.step==2:return RESULT[key]
	if b.step==1:return QUESTION[key]+"。"+{
		"homebook":"纸本上原有的痕迹也要保住。",
		"palm":"找硬皮起止的两处和中间的弯，别把旁边细长的掌纹也描进去。",
		"boots":"哪一样能在保留整只靴子的同时单独装袋？",
		"seal":"想象明天只剩下这一张照片，还能知道封条有多宽、缺了哪边吗？"}[key]
	return {
		"homebook":"抽屉里的东西分工不同。找一块能让两足一针齐平的东西，再找上月的落脚处。",
		"palm":"有些痕迹一洗就掉，有些要很长时间才会形成。先让顶灯的倒影离开照片。",
		"boots":"沿鞋底摸索光线的方向。磨薄的地方和后夹进去的东西，会留下不同的影子。",
		"seal":"门上的硬陶片有两个定距标记。把它们与纸缝留在同一张照片里，日后才有参照。"}[key]

func tutorial(b):
	var k=b.scope.kind
	if b.step==2:return RESULT[k]
	if b.step==1:
		match k:
			"palm":return ["从浅弧一端起，经过弯处，再到另一端。可依次轻点。","跟着厚皮的弧度，找到最低的一处。","沿着浅色硬皮，收到另一端。"][b.track.size()]
			"homebook":return "拿起描片，夹在空白处。保留上月的原图和读数。"
			"seal":return "横拖取景框，留下完整封签、灰絮和双菱。再按快门。"
			"boots":return "把可单独送检的那处影像移进左袋。拖动，或先取再放。"
	if not b.scope.open:
		match k:
			"palm":return "偏振片能压住护膜反光。转动两张照片之间的圆片，或点按一次。"
			"homebook":return "向下拉动铜舌，或点一下让防潮片滑开。"
			"seal":return "用两颗白菱定比例。沿菱心相连，或分别点两端。"
			"boots":return "拨动托盘边的月牙。侧光擦过凸纹，细小的起伏会投下阴影。"
	match k:
		"palm":return "找右手指甲缝里的暗色颗粒，再看左手拇指与食指之间。"
		"homebook":return "碰一碰尺下的平校片，在纸上连起旧凹两侧的墨点。"
		"seal":return "查看门缝正中的骑缝印和封签右下沿，保留两处影像。"
		"boots":return "按住移光，松手留影。找外缘的浅色断层和钉旁夹带物。"
	return ""

func target(i):
	var pt=entry.targets[i]
	return Vector2(pt[0]*W,pt[1]*H)
func radii(i):
	var q=entry.targets[i]
	return Vector2(W*q[2],H*q[3])
func sense(pt):
	if entry.get("art","")=="fingerprint22" and ((pt-Palm.NAIL)/Vector2(89.,48.)).length_squared()<=1.:return 0
	for i in 2:
		if ((pt-target(i))/radii(i)).length_squared()<=1.:return i
	return -1

# The focus rectangle remains wide enough for keys and the controller.
# A pointer in its corner still belongs to the paper, lens or background.
func eligible(id,pt):
	if not active():return true
	if id.begins_with("lc:sample:"):return sense(pt)==int(id.get_slice(":",2))
	if id.begins_with("lc:crease:"):return Palm.edge_at(pt)==int(id.get_slice(":",2))
	if id.begins_with("lc:pin:"):
		var dots=PIN if g.s.bag.scope.kind=="seal" else DOTS
		return pt.distance_to(dots[int(id.get_slice(":",2))])<=40.
	if id=="lc:nail":return sense(pt)==0
	if id=="lc:iris":return pt.distance_to(Palm.AXIS)<=109.
	if id=="lc:take":return pt.distance_to(Vector2(800.,741.))<=49.
	return true

func help_note(b,note):
	b.note=note
	notice=3.1
	pulse=.3
	g.sound.fx("focus",.35,.77)
func pass_gate(b):
	b.scope.open=true
	b.scope.anchor=-1
	b.note=""
	dwell=.0
	glint=.57
	if b.scope.kind=="palm" and not g.cfg.motion:palm.hand_turn=1.
	var sound={"homebook":"slide22","palm":"iris22","boots":"tilt22","seal":"focus"}[b.scope.kind]
	if b.scope.kind=="homebook" and shutter>.63:sound="latch"
	if b.scope.kind=="palm" and palm.hand_turn>.55:sound="tick"
	g.sound.fx(sound,.53 if sound in ["latch","tick","focus"] else .87)
func observe(b,n):
	if not b.scope.open or n<0 or n>1 or b.step!=0:return
	b.selected=n
	effect=.73
	b.note=""
	dwell=.0
	if n in b.tapped:return
	b.tapped.append(n)
	if b.tapped.size()==2:
		b.step=1
		b.scope.anchor=-1
		if b.scope.kind=="seal":
			b.scope.shift=1
			shift_px=OFFSET
		g.reset_focus()
		g.sound.fx("paper")
	else:g.sound.fx("ink")

func anchor(b,index):
	var v=b.scope
	if b.step>0 or index not in [0,1]:return
	if not ((v.kind=="seal" and not v.open) or (v.kind=="homebook" and v.open and 1 not in b.tapped)):return
	if v.anchor==index:v.anchor=-1;return
	if v.anchor==-1:
		v.anchor=index
		g.sound.fx("wheel",.61)
		return
	v.anchor=-1
	if v.kind=="seal":pass_gate(b)
	else:observe(b,1)

func set_frame(b,shift):
	if b.scope.kind!="seal" or b.step!=1:return
	b.scope.shift=clampi(shift,-1,1)
	if not g.cfg.motion:shift_px=b.scope.shift*OFFSET
	g.sound.fx("wheel",.54,.86)

func done(b):
	b.scope.picked=-1
	b.step=2
	b["impression"]=true
	b.note=""
	b.wrong=.0
	glint=.43
	effect=.56
	var cue={"homebook":"slip22","boots":"packet22","seal":"capture22","palm":"chalk122"}[b.scope.kind]
	g.sound.fx(cue,.88)
	g.reset_focus()

func deposit(b,n,where):
	var v=b.scope
	if b.step!=1 or n<0 or n>1:return
	if v.kind=="homebook":
		if where=="empty":
			release_at=cursor.clamp(Vector2(859.,180.),Vector2(1145.,622.)) if v.picked<0 else Vector2(1339.,361.)
			done(b)
		elif where=="old":
			v.picked=-1
			g.bench.wrong("这里已有上月的读数。把旧迹留在原处，另找一块空白。")
		else:help_note(b,"描片还在手里。看一看摊开的两页。")
	elif v.kind=="boots":
		if where!="bag":help_note(b,"把送检范围留给左边的袋签。")
		elif n!=1:
			v.picked=-1
			g.bench.wrong("磨平的外缘留在整只靴上。另找能分出来的那样东西。")
		else:done(b)

func click(id,where):
	if not active():return
	var b=g.s.bag
	var v=b.scope
	var k=v.kind
	if b.step==2:return
	if id in ["zoom","plus","minus"]:
		if b.step==0 and b.scope.open:
			var next=1-b.q if id=="zoom" else int(id=="plus")
			if next==b.q:return
			b.q=next
			g.sound.fx("wheel",.53)
		return
	if not id.begins_with("lc:"):return
	var part=id.get_slice(":",1)
	var n=id.get_slice(":",2).to_int()
	if b.step==0:
		if part=="pin":anchor(b,n);return
		if not v.open:
			if (part=="flap" and k=="homebook") or (part=="light" and k=="boots") or (part=="iris" and k=="palm"):pass_gate(b)
			elif part=="plate":help_note(b,tutorial(b))
			return
		if part in ["sample","plate","nail"]:
			var i=n if part=="sample" else sense(where)
			if part=="nail" and k=="palm":i=0
			if k=="homebook" and i==1 and 1 not in b.tapped:
				help_note(b,"窄口两边各有一处墨点。沿点心连起来，就能留下旧足距。")
			elif i>=0:observe(b,i)
			elif k=="boots":help_note(b,"这里没有要留的痕迹。把侧光移到靴跟。")
			elif k=="seal":help_note(b,"白菱已经给出了比例，接着看骑缝印和下沿。")
			else:help_note(b,tutorial(b))
		return
	if k=="palm":
		if part=="erase" and not b.track.is_empty():
			b.track.pop_back()
			g.sound.fx("paper",.36)
		elif part=="crease":palm.joint(self,b,n)
		elif part=="skin":help_note(b,tutorial(b))
		return
	if k=="seal":
		match part:
			"left":set_frame(b,v.shift-1)
			"right":set_frame(b,v.shift+1)
			"crop":
				if where.x<665.:set_frame(b,v.shift-1)
				elif where.x>935.:set_frame(b,v.shift+1)
			"take":
				if v.shift!=0:g.bench.wrong("封条的"+("左" if v.shift>0 else "右")+"端出框了。向缺边那头移，再拍一次。")
				else:done(b)
		return
	if part=="lift":
		if v.picked==n:v.picked=-1;return
		if n in [0,1] and (k=="boots" or n==0):
			v.picked=n
			g.sound.fx("paper",.66)
	elif part in ["empty","old","bag"]:
		if v.picked<0:help_note(b,"先选一下要移动的"+("描片。" if k=="homebook" else "影像。"))
		else:deposit(b,v.picked,part)

func down(id,p):
	clear_drag()
	if not id.begins_with("lc:"):return
	drag_id=id
	origin=p
	cursor=p
	if id.begins_with("lc:lift:"):pick=id.get_slice(":",2).to_int()
	if id.begins_with("lc:crease:"):palm.trace.append(int(id.get_slice(":",2)))

func move(id,p):
	if drag_id!=id or id=="":return
	cursor=p
	if p.distance_to(origin)>5.:motion_drag=true
	if not motion_drag:return
	if id.begins_with("lc:crease:") or id=="lc:skin":
		var previous=palm.trace.size()
		palm.add(p)
		if previous>0 and previous<2 and palm.trace.size()>previous:g.sound.fx("chalk022",.71)
	if id=="lc:iris":palm.hand_turn=palm.iris_at(p,origin)
	if id=="lc:crop":shift_px=clampf(g.s.bag.scope.shift*OFFSET+p.x-origin.x,-OFFSET,OFFSET)
	if id=="lc:flap":shutter=clampf((p.y-origin.y)/238.,.0,1.)

func up(id,dest,p):
	if id!=drag_id or id=="" or not active():return false
	move(id,p)
	var v=g.s.bag.scope
	var b=g.s.bag
	var k=v.kind
	var moved=motion_drag
	var item=pick
	var trace=palm.trace.duplicate()
	clear_drag()
	if not moved:return false
	# A cancelled or off-surface release cannot leave a loose print in a slot.
	if not Rect2(.0,.0,W,H).has_point(p):
		help_note(b,"已经松手。原件留在原处，可以重新取。")
		return true
	b.note=""
	b.wrong=.0
	notice=.0
	if id=="lc:flap":
		if p.y-origin.y>90.:pass_gate(b)
		else:help_note(b,"沿两边的槽往下拉。")
	elif id=="lc:iris":
		if palm.iris_at(p,origin)>.51:pass_gate(b)
		else:help_note(b,"让金色握片转向上下两个小点。")
	elif k=="palm" and (id.begins_with("lc:crease:") or id=="lc:skin"):
		palm.finish(self,b,trace)
	elif id=="lc:light":
		if p.x>origin.x+48.:pass_gate(b)
		else:help_note(b,"把月牙向右推，给靴跟打一道低光。")
	elif id.begins_with("lc:pin:"):
		var dots=PIN if k=="seal" else DOTS
		var n=int(id.get_slice(":",2))
		if p.distance_to(dots[1-n])<53.:
			if v.anchor==-1:anchor(b,n)
			anchor(b,1-v.anchor)
		else:
			v.anchor=n
			help_note(b,"第一处已定。再点另一端。")
	elif id=="lc:crop":set_frame(b,roundi(shift_px/OFFSET))
	elif item!=-1:
		var move_to=""
		if k=="boots":
			if SLEEVE.grow(31.).has_point(p):move_to="bag"
		else:
			if MEMO.grow(66.).has_point(p):move_to="empty"
			elif SOURCE.has_point(p):move_to="old"
		deposit(b,item,move_to)
	elif b.step==0 and v.open:click("lc:plate",p)
	else:return true
	g.checkpoint()
	return true

func offer_end(dir):
	if not active() or g.keyboard and g.focus_id!="":return false
	var b=g.s.bag
	if b.get("scope",{}).get("kind")!="palm" or b.step!=1 or not b.track.is_empty():return false
	# Leave the surface visible throughout the camera change. Keyboard
	# navigation settles the view without ever confirming an observation.
	effect=.0
	g.keyboard=true
	g.focus_id="lc:crease:0" if dir>0 else "lc:crease:2"
	g.hover=""
	g.sound.fx("move",.41)
	return true

func key(code):
	if not active():return false
	var b=g.s.bag
	if code in [KEY_LEFT,KEY_RIGHT] and b.scope.kind=="seal" and b.step==1:
		g.activate("lc:left" if code==KEY_LEFT else "lc:right")
		return true
	return false

func step(dt):
	if not active():return
	var b=g.s.bag
	if not b.has("scope") or entry.get("art","")!=live().art:start()
	var v=b.scope
	if drag_id!="" and g.down!=drag_id:clear_drag()
	sweep+=dt
	dwell+=dt
	effect=maxf(.0,effect-dt)
	pulse=maxf(.0,pulse-dt)
	glint=maxf(.0,glint-dt)
	if notice>0.:
		notice=maxf(.0,notice-dt)
		if notice<=.0 and b.wrong<=.0:b.note=""
	if drag_id!="lc:crop":shift_px=move_toward(shift_px,OFFSET*v.shift,dt*855. if g.cfg.motion else 1000.)
	if drag_id!="lc:flap":shutter=move_toward(shutter,1. if v.open else .0,dt*3.65 if g.cfg.motion else 1.)
	if v.kind=="palm" and drag_id!="lc:iris":palm.hand_turn=move_toward(palm.hand_turn,1. if v.open else .0,dt*2.84 if g.cfg.motion else 1.)
	if drag_id=="":cursor=g.mouse
	if g.keyboard and g.focus_id.begins_with("lc:"):
		cursor=g.center_for(g.focus_id)
	if not g.cfg.motion:zoom=3.8 if b.q else 2.25
	else:zoom=lerpf(zoom,3.8 if b.q else 2.25,1.-exp(-dt*12.))
	aim=sense(cursor)
	lens=b.step==0 and v.open and cursor.y>144 and cursor.y<724 and cursor.x>30 and cursor.x<1570 and drag_id!="lc:flap" and not g.focus_id.begins_with("lc:pin") and not g.hover.begins_with("lc:pin")
	if lens and mark!=aim and aim!=-1 and aim not in b.tapped:g.sound.fx("focus",.3)
	if lens:sample_at=cursor
	if not lens and b.step==0 and b.selected!=-1 and not g.hover.begins_with("lc:pin:") and not g.focus_id.begins_with("lc:pin:"):
		sample_at=target(b.selected)
		lens=true
	mark=aim
	if v.kind=="boots" and v.open:
		var toward=sample_at if lens else Vector2(1235.,465.)
		stripe=stripe.lerp(toward,1.-exp(-dt*22.) if g.cfg.motion else 1.)

extends "res://ui/ink.gd"
# Two observations from home. Each has a physical trace, not a score or a new
# investigative claim. The order is part of THIS playthrough, never the profile.
const NAMES=["heater","window"]
const TITLES=["找一找余温还留在哪儿","辨清窗上的灯影"]
const OBJECTS=[["瓷翼","金属帽","底缝"],["西缆","东缆","遮光舌"]]
const MIST=preload("res://world/window_rain.gd")
const FIN=preload("res://world/heat_fan.gd")
const TAPS=["ma:0","ma:1","ma:2"]
var glass
var fin
var down=""
var finger=Vector2.ZERO
var elapsed=.0
var lifted=1.
var travel=.0
var wash=false
var pressed=false
var tint_hand=Color.WHITE

func _init(game):
	super(game)
	glass=MIST.new(g)
	fin=FIN.new(g)

static func ordered(v):
	if not v is Array or v.size()>3:return false
	var prior=[]
	for n in v:
		if not n is int or n not in [0,1,2] or n in prior:return false
		prior.append(n)
	return true

static func valid(s):
	var b=s.get("bag",{})
	if not b is Dictionary:return false
	if not b.has("air") and b.get("tool","")!="air":return true
	if s.get("chapter","")!="001" or b.get("tool")!="air" or not b.get("air") is Dictionary:return false
	var a=b.air
	if not ordered(b.get("tapped")) or a.get("place") not in NAMES or not b.get("note") is String:return false
	if not s.get("temp") is Dictionary or a.place!=s.temp.get("pending") or s.get("bg","")!="loft":return false
	if s.get("mode") not in ["bench","talk"]:return false
	if s.mode=="talk" and (b.tapped.size()!=3 or s.get("after")!="field"):return false
	if a.place=="heater":return FIN.check(a,b.tapped)
	return MIST.check(a,b.tapped)

static func seen(e):
	var m=e.get("morning",{})
	return m is Dictionary and m.get("source") in NAMES and m.source==e.get("id") and e.get("chapter")=="001" and ordered(m.get("order")) and m.order.size()==3

static func valid_pages(s):
	var chapter=s.get("chapter","")
	var pages=s.get("ev",{}) if chapter=="001" else s.get("ledger",{}).get("001",{})
	if not pages is Dictionary:return false
	for k in pages:
		var e=pages[k]
		if not e is Dictionary:return false
		if e.has("morning") and (k not in NAMES or not seen(e) or k!=e.id):return false
	return true

static func caption(e):
	if not seen(e):return ""
	var parts=[]
	for i in e.morning.order:parts.append(OBJECTS[NAMES.find(e.id)][i])
	return "当时的顺序    "+"   ›   ".join(parts)

func attach(e):
	var b=g.s.bag
	if b.get("tool")!="air" or not ready() or b.air.place!=e.id:return
	e["morning"]={"source":e.id,"order":b.tapped.duplicate()}
	e.certainty="住户自查"
	if e.id=="heater":
		e.note="两点起停暖。两枚帽下的积灰在中间断开，没摸到水。手指离开后，金属帽的印子比瓷翼上退得快。只摸一次，猜不出停暖时刻。"
	else:
		e.note="掩住桌沿灯，斜着的一道亮线消失了。两根主缆上同高的灯还在，隔十二三秒又亮。隔雾能辨方向，看不清站牌。"

func start(b):
	var key=g.s.temp.pending
	b.air=FIN.fresh() if key=="heater" else MIST.fresh()
	b.air.place=key
	restore(b)

func restore(b):
	pressed=false
	down=""
	elapsed=0.
	travel=0.
	lifted=1.
	if b.get("tool")!="air":return
	wash=b.air.place=="window"
	tint_hand=Color("c6d6ff") if wash else Color("ececff")
	if wash:glass.rebuild(b)
	else:fin.rebuild(b)

func title():
	return TITLES[NAMES.find(g.s.bag.air.place)]
func ready():
	var b=g.s.bag
	return b.tapped.size()==3 and (not wash or b.air.shade==100)

func show_hint(deep=true):
	if wash:
		if ready():return "亮线是书桌灯的倒影，擦净后，两根缆上的灯仍在。想再核一次，可以把遮光舌推回去。"
		if not deep:return "手指能擦掉里侧的水雾。眼前那条斜光，是从哪一边照来的？"
		return "在两根深色缆柱上各抹一笔，再把下沿的铜舌向左推到底。也可以依次轻点缆柱和铜舌。"
	if ready():return "两处的退色速度不同。房间的温度能单独告诉你停暖的时刻吗？"
	if not deep:return "扇片下是水路。摸摸这两种材料，借光看看底缝有没有水。"
	return "沿上面的白瓷和下面任一枚金属帽抹过，观察余色。沿着两帽间的积灰看底缝。三处都可轻点。"

func mark(i,b):
	if i not in b.tapped:
		b.tapped.append(i)
		g.checkpoint()

func aim(id):
	return glass.aim(id,g.s.bag) if wash else fin.aim(id)

func key(code):
	if code not in [KEY_1,KEY_2,KEY_3]:return false
	var id=TAPS[code-KEY_1]
	g.keyboard=true
	g.focus_id=id
	click(id,aim(id))
	return true

func press(id,p):
	if not id.begins_with("ma:"):return
	down=id
	finger=p
	lifted=0.
	travel=0.
	pressed=true
	var b=g.s.bag
	if wash:glass.touch(id,p,b)
	else:fin.touch(id,p,b)

func motion(id,p):
	if not pressed or id!=down or down=="":return
	var q=p.clamp(Vector2(6.,109.),Vector2(1594.,785.))
	travel+=q.distance_to(finger)
	var b=g.s.bag
	if wash:glass.wipe(self,b,finger,q,id)
	else:fin.move_tip(self,b,finger,q)
	finger=glass.finger(q,b,id) if wash else q

func let_go(id,p):
	if not pressed or id!=down or down=="":return false
	var b=g.s.bag
	if p.distance_to(g.pressed_at)>4.:motion(id,p)
	pressed=false
	down=""
	lifted=0.
	b.note=""
	if travel<6.:
		single(id,p,b)
	else:
		if wash:glass.drop(self,b,id)
		else:fin.drop(self,b,id)
	if not g.cfg.motion:lifted=1.
	g.checkpoint()
	return true

func single(id,p,b):
	if wash:glass.tap(self,b,id,p)
	else:fin.tap(self,b,id,p)

func click(id,p):
	if not id.begins_with("ma:"):return
	if id in TAPS and (p==Vector2.ZERO or g.keyboard):p=aim(id)
	var b=g.s.bag
	finger=p
	lifted=.15 if g.cfg.motion else 1.
	b.note=""
	single(id,p,b)
	g.checkpoint()

func update(dt,b):
	if pressed and (g.down=="" or g.down!=down):
		pressed=false
		down=""
	elapsed+=dt
	if not pressed:lifted=move_toward(lifted,1.,dt*2.13)
	if wash:glass.update(dt,b)
	else:fin.update(dt,b)

func hand():
	if lifted>=1.:return
	var r=smoothstep(.18,1.,lifted)
	var p=finger+Vector2(38.,85.)*r
	var sc=.537+.066*r
	var a=clampf(-.27+(p.x-790.)*.00048,-.63,.31)
	var h=1672.*sc
	var w=941.*sc
	var tip=Vector2(363.,103.)*sc
	for i in 2:
		var shade=fade(Color("101433"),.37*(1.-r)) if i==0 else fade(tint_hand,1.-r)
		g.draw_set_transform(p+(Vector2(12.,10.)*(1.+r*2.) if i==0 else Vector2.ZERO),a)
		draw_tex("sluicehand20",-tip.x,-tip.y,w,h,shade)
	g.draw_set_transform(Vector2.ZERO)

func draw():
	var b=g.s.bag
	if wash:glass.display(self,b)
	else:fin.display(self,b)
	hand()
	gradient(0,0,1600,151,fade(DEEP,.96),fade(DEEP,0.))
	gradient(0,701,1600,199,fade(DEEP,.0),fade(DEEP,.98))
	var phrase=glass.instruction(b) if wash else fin.instruction(b)
	var label=glass.caption(b) if wash else fin.caption(b)
	# Keep the scene itself open. The only universal controls are back and keep.
	if not label.is_empty():
		var tw=measure(label,20,"bold")
		gradient(42,104,tw+111,55,fade(DEEP,.89),fade(DEEP,.0),true)
		txt(label,65,139,20,PAPER,"bold")
	fit(phrase,258,796,977,22,PAPER,"bold")
	pill("bench_back","回到屋里",61,810,153,52)
	var shortcut="1  西缆     2  东缆     3  遮光舌" if wash else "1  瓷翼     2  金属帽     3  底缝"
	fit(b.note if b.note!="" else shortcut,258,849,981,19,SUN if b.note!="" else DIM)
	pill("confirm","记进手册    ›",1272,808,268,57,true,ready(),21)

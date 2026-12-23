extends "res://world/binder.gd"
# Polarization removes reflections of the reading lamp on the protective
# sheet only. It cannot classify a substance or date an injury.
const AXIS=Vector2(800.,575.)
const PINRAD=81.
const ARC=-PI*.5
var analyser
const SOURCE=Rect2(844,255,587,330.1875)
const MARK=[Vector2(1028,388),Vector2(1106,419),Vector2(1189,361)]
const NAIL=Vector2(159.,361.)
const GLAZE=Color("abccdc")
const LAPIS=Color("16335a")
const CHALK=Color("793a2c")
const FLARE=Color("d7fcff")
const SKY=Color("092346")
var trace=[]
var hand_turn=.0

static func point(n):
	return (MARK[n]-SOURCE.position)/SOURCE.size*Vector2(1600.,900.)

static func edge_at(p):
	for n in 3:
		var q=(p-point(n))/Vector2(79.,66.)
		if q.length_squared()<1.:return n
	return -1

static func tracked(t):
	if not t is Array or t.size()>3:return false
	for n in t:
		if not n is int or n<0 or n>2:return false
	return t.is_empty() or t==[0,1,2].slice(0,t.size()) or t==[2,1,0].slice(0,t.size())

func clear():
	trace.clear()

func iris_at(p,start):
	if (p-AXIS).length_squared()<164.:return .0
	if (start-AXIS).length_squared()<625.:return clampf((p.x-start.x+start.y-p.y)/92.,.0,1.)
	var relative=(start-AXIS).angle_to(p-AXIS)
	return clampf(absf(relative/ARC),.0,1.)

func add(p):
	var index=edge_at(p)
	if index==-1 or (not trace.is_empty() and trace.back()==index):return
	if trace.size()<6:trace.append(index)

func joint(desk,b,index,dragged=false):
	if b.step!=1 or index not in [0,1,2]:return
	var trial=b.track.duplicate()
	if not trial.is_empty() and index==trial.back():return
	trial.append(index)
	if not tracked(trial):
		if b.track.size()==2 and index==b.track.front():
			b.track.pop_back()
			g.sound.fx("paper",.39)
			return
		g.bench.wrong("找淡色硬皮的两头。沿弧线走，经过最厚的地方。")
		return
	b.track=trial
	b.note=""
	if trial.size()==3:
		desk.done(b)
	elif not dragged:g.sound.fx("chalk022" if b.track.size()==1 else "chalk122",.69)

func finish(desk,b,marks):
	if b.step!=1:return
	for index in marks:
		joint(desk,b,index,true)
		if b.step==2 or b.wrong>0.:return
	if b.track.is_empty():desk.help_note(b,"从拇指根或食指侧开始。老茧朝掌心弯。")
	elif b.track.size()==1:desk.help_note(b,"试着找到弧线最低的一点。")
	else:desk.help_note(b,"继续到这道浅弧的另一端。")

func flare(desk,b):
	var use=desk.drag_id=="lc:iris"
	var v=iris_at(desk.cursor,desk.origin) if use else hand_turn
	if b.scope.open:v=hand_turn
	var intensity=cos(v*PI*.5)**2
	if intensity>.001:
		for z in [0.,730.]:
			poly([Vector2(z,539),Vector2(z+735.,.0),Vector2(z+978.,.0),Vector2(z+20.,765.)],fade(FLARE,.43*intensity))
			poly([Vector2(z+2.,531.),Vector2(z+724.,.0),Vector2(z+739.,.0),Vector2(z,548.)],fade(PULP,.84*intensity))
			poly([Vector2(z+15.,780.),Vector2(z+1016.,.0),Vector2(z+1043.,.0),Vector2(z+16.,815.)],fade(FLARE,.21*intensity))
	for i in [0,1]:
		var x=291.+801.*i
		edge(x-111.,627,218,46,17,fade(SKY,.93),BRONZE)
		center("右手    /    指背" if i==0 else "左手   /   掌心",x-109.,657.,216.,19,PULP,"bold")
		for m in range(1+i):disc(x-83.+m*7.,649.,2.3,BRONZE)
	if b.scope.open and hand_turn>.998:return
	var p=AXIS
	var h=hit("lc:iris",p.x-112.,p.y-122.,224.,232.,not b.scope.open)
	if b.scope.open:
		var t=1.-smoothstep(.78,1.,hand_turn)
		if t<=.001:return
		p+=Vector2(.0,384.)*(1.-t)
	if not analyser:analyser=preload("res://world/teaching_lens.gd").new(g)
	analyser.viewer(p,94.,v,h)

func trace_line(t):
	if t.size()<2:return
	for i in range(1,t.size()):
		var a=t[i-1]
		var b=t[i]
		var p=point(a)
		var q=point(b)
		var c=Vector2(559,465) if a+b==1 else Vector2(849,414)
		var steps=PackedVector2Array()
		for k in range(21):
			var u=k*.05
			steps.append(p*(1.-u)**2+2.*(1.-u)*u*c+q*u*u)
		path(steps,fade(BACK,.82),5.2)
		path(steps,FLARE,2.)

func print_edge(desk,b):
	var success=b.step==2
	var grown=1. if not g.cfg.motion or success else smoothstep(.0,.31,.73-desk.effect)
	if grown<1.:
		var src_start=Rect2(.0,.0,1672.,941.)
		var src=Rect2(src_start.position.lerp(SOURCE.position,grown),src_start.size.lerp(SOURCE.size,grown))
		image_part("fingerprint22",src,Rect2(.0,.0,W,H))
		return
	image_part("fingerprint22",SOURCE,Rect2(.0,.0,W,H))
	var t=b.track.duplicate()
	var stylus=(desk.drag_id.begins_with("lc:crease:") or desk.drag_id=="lc:skin") and desk.motion_drag
	if stylus:
		for a in trace:
			if not t.is_empty() and t.back()==a:continue
			if tracked(t+[a]):t.append(a)
	trace_line(t)
	if not success:hit("lc:skin",22.,116.,1556.,598.)
	for i in range(3):
		var p=point(i)
		var hot=hit("lc:crease:"+str(i),p.x-79.,p.y-66.,158.,132.,not success)
		var mode=i in t
		var hint=g.hint_depth>0 or desk.dwell>6. and g.cfg.help
		var valid=tracked(t+[i])
		if mode:
			optic_mark(p,10.,MINT,true)
		elif hot or (valid and hint):
			var radius=21.+1.8*sin(3.*clock())
			for j in 2:
				var ang=PI*j+.14
				g.draw_arc(p,radius,ang,ang+1.34,17,BACK,4.6,true)
				g.draw_arc(p,radius,ang,ang+1.34,17,PULP,2.,true)
		else:
			circle(p.x,p.y,4.3,fade(CHALK,.59),1.3)
	if not success:
		var here=desk.cursor
		if stylus and not t.is_empty() and t.size()<3:
			var a=point(t.back())
			desk.tracer(a,here,MINT)
		if stylus:circle(here.x,here.y,8.,PULP,1.5)
		var q=Vector2(1340.,556.)
		if not stylus and not t.is_empty():
			var back=hit("lc:erase",q.x-103,q.y-31,206.,62.)
			edge(q.x-99,q.y-28,198.,56.,21.,fade(SKY,.88),BRONZE if back else LAPIS)
			center("退一处     ‹",q.x-99,q.y+7,198.,19,PULP,"bold")
	else:
		path([point(1)+Vector2(0.,16.),Vector2(714.,556.),Vector2(930.,556.)],BACK,2.)
		edge(910.,522.,436.,66.,16.,fade(BACK,.92))
		txt("左手    /    长期摩擦的范围",934.,564.,24,PULP,"heading")
	# Keep the right-hand observation separate, at its own scale.
	var lens=Vector2(235.,561.)
	disc(lens.x,lens.y,105.,SKY)
	circle(lens.x,lens.y,99.,BRONZE,2.)
	desk.window_image("fingerprint22",NAIL,lens,94.,1.84)
	edge(128,640,212,44,10,fade(BACK,.94))
	center("右手   /   待化验",128.,669.,212.,19,BRONZE,"bold")

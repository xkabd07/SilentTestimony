extends "res://world/binder.gd"
# A drawer-mounted kinematic coupling. Only the mechanical training insert
# moves. Its three contact constraints never become crime-scene evidence.
const FLAG="001.support"
const A=Vector2(308.,402.)
const B=Vector2(885.,402.)
const C=Vector2(596.5,637.)
const R=95.
const STEP=PI/6.
const RIM=Color("f5d49a")
const COOL=Color("9ce9e5")
const VELVET=Color("101538")
const MUTE=Color("abbcd0")
const HOT=Color("ffad8e")
const SPRITE=[Rect2(52.,49.,612.,621.),Rect2(775.,49.,622.,621.),Rect2(1494.,49.,621.,621.)]
const CENTERS=[Vector2(362.,359.),Vector2(1085.,359.),Vector2(1804.,359.)]
const SUPPORT=[A,B,C]
const DIRECTIONS=[A-C,B-C,C-A]
const TRAVEL=53.
const RISE=53.
const ROCKER=65.
const SLOPE=30./468.
const FLAT=[Vector2(145.,460.),Vector2(595.,484.),Vector2(570.,684.),Vector2(103.,658.)]
const OPENING=Rect2(88.5,234.,1029.,557.)
const TITLES=["哪一处会卡住球脚？","直槽要朝哪里？","回温后往哪边滑？","三只脚都落稳了"]
const HELP=[
	"校片背后有三只球脚。轻碰下面的承座，找出能单独挡住球脚左右、前后滑动的一处。",
	"从三面窝向外，脚距会随回温略微变长。转动槽口，让第二只脚顺着这条路滑，再试放。",
	"第一只脚固定。校片均匀回温，第三只脚会离它更远。沿蓝片推球，或点它将滑向的方向。",
	"三面窝定住起点，直槽留出伸长的方向。蓝片托住最后一脚，允许它在平面上微移。"]
const HINT=[
	"平面挡不住滑动，直槽只能挡住横穿槽口的滑动。找三道斜面围成的小窝。",
	"让直槽指向三面窝。按左右键、点槽盘或拖动它的外沿。调成水平再试放。",
	"把三面窝和蓝片的圆心连起来，再向外延长。选右下方的细痕。",
	"扣好校座，回到抽屉。检视校座只说明它如何定位，接下来还需要单独校零。"]
var clockwork=.0
var ring=.0
var goal=.0
var lid=.0
var wobble=.0
var check=.0
var contact=-1
var trouble=-1
var explanation=""
var held=""
var start=Vector2.ZERO
var cursor=Vector2.ZERO
var last=.0
var moved=false
var locating=false

func active():
	return g.s.get("mode","")=="bench" and g.s.get("bag",{}).get("tool","")=="gauge" and g.s.bag.has("fixture")

func data():
	return g.s.bag.fixture

func valid(s,b):
	if not b.has("fixture"):return true
	var q=b.fixture
	if not q is Dictionary or s.get("mode")!="bench" or s.get("chapter")!="001" or b.get("tool","")!="gauge" or b.get("step",-1)!=0:return false
	if b.has("shuttle") or b.get("detail","")!="" or b.get("lifting",false) or b.get("stowing",false):return false
	if q.size()!=3:return false
	for name in ["phase","slot","misses"]:
		if not q.get(name) is int:return false
	if q.phase<0 or q.phase>3 or q.slot<0 or q.slot>5 or q.misses<0:return false
	if q.phase==0 and q.slot!=3:return false
	if q.phase>=2 and q.slot!=0:return false
	var flags=s.get("flags",{})
	return flags is Dictionary and (q.phase!=3 or (flags.get(FLAG) is bool and flags[FLAG]))

func reset():
	clockwork=.0
	trouble=-1
	held=""
	moved=false
	contact=-1
	wobble=.0
	check=.0
	locating=false
	explanation=""
	lid=1.
	if active():
		goal=float(data().slot)*STEP
		ring=goal

func open():
	if active() or g.s.bag.step!=0 or g.s.bag.has("shuttle"):return
	g.s.bag.fixture={"phase":0,"slot":3,"misses":0}
	reset()
	lid=.0 if g.cfg.motion else 1.
	g.reset_focus()
	g.sound.fx("rackfit",.61,.8)
	g.checkpoint()

func leave():
	if not active():return false
	g.s.bag.erase("fixture")
	reset()
	g.reset_focus()
	g.sound.fx("sightplate",.6,.8)
	g.checkpoint()
	return true

func invite():
	var done=g.s.flags.get(FLAG,false)
	var sign=g.gauge.signs
	var on=hit("cc:open",128.,481.,458.,199.)
	on=sign.action(3,"cc:open",done) or on
	sign.key(3,sign.STUD,done,on)
	if on:
		var pin=Vector2(572.,506.)
		circle(pin.x,pin.y,10.,NIB,2.2)
		g.draw_dashed_line(pin+Vector2(-2.,16.),sign.STUD-Vector2(-2.,31.),fade(NIB,.63),1.7,6.)
	return on

func turn_to(index):
	var q=data()
	index=posmod(int(index),6)
	if index!=q.slot:
		g.sound.fx("tick",.34,.89+index*.073)
		q.slot=index
	var angle=float(q.slot)*STEP
	goal=ring+wrapf(angle-ring,-PI*.5,PI*.5)
	check=.0
	wobble=.0
	contact=-1
	explanation=""

func fail(i,line,choice=-1):
	var q=data()
	q.misses+=1
	explanation=line
	wobble=1.68 if g.cfg.motion else .96
	contact=i
	trouble=choice
	g.sound.fx("fault",.37,.87+float(i)*.07)
	g.checkpoint()

func pass_to(n):
	var q=data()
	q.phase=n
	contact=-1
	wobble=.0
	check=1.96
	explanation=""
	if n==3:
		g.s.flags[FLAG]=true
		g.files.earn("tripod")
		g.sound.fx("clue",.63,1.08)
	else:
		g.sound.fx("rackfit" if n==2 else "tick",.56,1.02+.12*n)
	g.reset_focus()
	g.checkpoint()

func click(id):
	if id=="cc:open":open();return
	if not active():return
	if id=="cc:leave":leave();return
	if lid<.98:return
	var q=data()
	match q.phase:
		0:
			if id=="cc:p0":pass_to(1)
			elif id=="cc:p1":fail(1,"两侧有挡，沿槽还能滑。")
			elif id=="cc:p2":fail(2,"这只脚沿平面能滑向四周。")
		1:
			if id in ["cc:ring","g_prev","g_next"]:
				turn_to(q.slot+(1 if id=="g_next" else -1))
				g.checkpoint()
			if id=="cc:test":
				if q.slot!=0:
					fail(1,"槽口挡住了回温的去路。" if q.slot==3 else "球脚会顶住槽壁。再转一格。" if q.slot in [1,5] else "脚距在变，斜放会挤向一侧。")
				else:
					ring=goal
					pass_to(2)
		2:
			if id=="cc:path2":pass_to(3)
			elif id=="cc:path0":fail(2,"这边靠近三面窝，冷下来才会往回收。",0)
			elif id=="cc:path1":fail(2,"横向走对了。回温后，球脚会离定位窝更远。",1)
			elif id=="cc:foot":explanation="从蓝片中心向外推，或点圆周外的标记。"
		3:
			if id=="cc:again":
				g.s.bag.erase("fixture")
				open()

func begin(id,p):
	if id not in ["cc:ring","cc:foot"] or lid<.98:return
	held=id
	moved=false
	start=p
	cursor=p
	locating=(p-B).length()>30.
	last=(p-B).angle()
	wobble=.0
	contact=-1
	explanation=""

func move(id,p):
	if held=="" or id!=held:return
	cursor=p
	if not moved and p.distance_to(start)<7.:return
	moved=true
	if held!="cc:ring":return
	var v=p-B
	if v.length()<24.:
		locating=false
		return
	var a=v.angle()
	if locating:ring+=wrapf(a-last,-PI,PI)
	else:ring+=wrapf(a-ring,-PI*.5,PI*.5)
	last=a
	locating=true
	turn_to(roundi(ring/STEP))

func release(id,p):
	if not active() or id!=held or held=="":return false
	move(id,p)
	held=""
	if not moved:click(id)
	elif id=="cc:foot":
		var v=p-C
		if v.length()>80.:
			var choice=nearest(v)
			if choice<0:explanation="越过蓝片外沿，朝三道标记中的一道推。"
			else:click("cc:path"+str(choice))
		else:explanation="从球心推到蓝片外的一道标记。"
	else:
		turn_to(roundi(ring/STEP))
		g.checkpoint()
	moved=false
	return true

func nearest(v):
	var best=-1
	var score=.795
	for i in 3:
		var x=DIRECTIONS[i].normalized().dot(v.normalized())
		if x>score:best=i;score=x
	return best

func update(dt):
	if not active():return
	clockwork+=dt
	wobble=maxf(.0,wobble-dt)
	check=maxf(.0,check-dt)
	if held!="" and g.down!=held:
		held=""
		moved=false
	if held!="cc:ring":ring=move_toward(ring,goal,dt*7.75 if g.cfg.motion else TAU)
	if lid<1.:
		lid=minf(1.,lid+(dt*1.24 if g.cfg.motion else 1.))
		if lid>=1.:g.sound.fx("tick",.44,1.19)

func bearing(i,pos,angle,active_rim):
	var tex=g.tex("seats20")
	var region=SPRITE[i]
	var middle=CENTERS[i]
	var scl=2.*R/579.
	place(pos+Vector2(4.,8.),0,1.)
	disc(0.,0.,107.,Color("070a21ac"))
	restore()
	place(pos,0,1.)
	disc(.0,.0,105.,Color("161332"))
	circle(.0,.0,104.,Color("72505d"),3.)
	circle(.0,.0,101.,Color("c29069"),1.5)
	g.draw_arc(Vector2.ZERO,104.,3.19,4.56,42,RIM,2.4,true)
	g.draw_arc(Vector2.ZERO,102.,.15,1.29,42,Color("cf8f70"),2.2,true)
	if i==1 and data().phase==1:
		for j in 12:
			var n=Vector2.from_angle(j*STEP)
			g.draw_line(n*109.,n*(122. if j%3==0 else 116.),RIM if j%3==0 else FAINT,2.1,true)
		for j in [-1.,1.]:
			var n=Vector2.from_angle(angle)*j
			dia(n.x*111.,n.y*111.,5.1,COOL)
			if g.cfg.motion and held!="cc:ring":
				var p=Vector2.from_angle(angle+sin(clockwork*3.)*.14)*j
				g.draw_arc(Vector2.ZERO,130.,p.angle()-.17,p.angle()+.17,19,fade(RIM,.69),1.6,true)
	place(pos,angle,scl)
	g.draw_texture_rect_region(tex,Rect2(region.position-middle,region.size),region,Color.WHITE,false,true)
	restore()
	if active_rim or contact==i and wobble>.0:
		circle(pos.x,pos.y,108.,HOT if contact==i and wobble>.0 else COOL,2.44)
		if g.keyboard:circle(pos.x,pos.y,113.,COOL,1.6)

func ball(pos,color=PAPER,amount=1.):
	place(pos,.0,amount)
	disc(3,7,21,Color("090f27a8"))
	disc(0,0,19.2,Color("190e29"))
	disc(0,0,17.6,Color("98636b"))
	disc(-.4,-1.8,15.9,Color("e4a575"))
	disc(-2.,-5.,12.,color)
	g.draw_arc(Vector2.ZERO,16.,.07,1.88,26,RIM,1.51,true)
	disc(-4.,-10.,3.8,SNOW)
	restore()

func show_lid():
	if lid>=1.:return
	# Project the actual tile about its upper edge. The lifters part before
	# the spheres seat, keeping the travel hinges out of the six constraints.
	var hinge_y=OPENING.position.y
	var theta=smoothstep(.0,1.,lid)*PI*.5
	var height=OPENING.size.y*cos(theta)
	var h0=hinge_y-54.*sin(theta)
	var w=OPENING.size.x
	var center=OPENING.get_center().x
	var left=center-w*.5
	var y=h0+height
	var side=25.*sin(theta)
	var u=smoothstep(.68,1.,lid)
	if height>1.:
		gradient(left+10.,h0+14.,w,height+12.,Color("070e21a6"),Color("090c28a6"))
		var tx=g.tex("nest")
		var coords=PackedVector2Array()
		for p in FLAT:coords.append(p/Vector2(W,H))
		var surface=PackedVector2Array([Vector2(left,h0),Vector2(left+w,h0),Vector2(left+w,y),Vector2(left,y)])
		g.draw_polygon(surface,PackedColorArray([fade(Color.WHITE,1.-u)]),coords,tx)
		g.draw_polyline(surface,fade(TINT,1.-u),2.,true)
		ln(left,h0,left,y,fade(TINT,1.-u),2.)
		ln(left+2,y-2,left+w-2,y-2,fade(SNOW,1.-u),2.)
	if side>.1:
		gradient(left,y,w,side,fade(Color("c1997e"),1.-u),fade(Color("6c5b78"),1.-u))
		ln(left,y+side,left+w,y+side,fade(VELVET,1.-u),2.)
		for x in [left+22,left+w-22]:disc(x,y+side*.48,side*.14,fade(NIB,1.-u))

func shaft(u,v,color,width=1.7):
	var n=(v-u).normalized()
	g.draw_line(u,v,color,width,true)
	g.draw_line(v,v-n.rotated(.56)*13.,color,width,true)
	g.draw_line(v,v-n.rotated(-.56)*13.,color,width,true)

# Legs are fixed to the same plate. Their shifts scale with their distance
# from the cone. All excursions below are exaggerated, with no scale marks.
func thermal(offset):
	return C+(C-A)*(offset/(B.x-A.x))

func rehearsal(p,target,ok):
	var dir=(target-p)
	var tint2=COOL if ok else HOT
	if not ok:
		g.draw_dashed_line(p,target,tint2,2.8,6.)
		circle(target.x,target.y,18.,tint2,2.)
		var n=dir.normalized()
		g.draw_line(target+n*19.,target+n*26.,tint2,2.,true)
	var guide=thermal((target-B).x)
	# Let the third foot find the flat before any colour cue is given.
	var travel=smoothstep(.0,.62,1.96-check) if g.cfg.motion else 1.
	var yy=49.*(1.-travel)
	var m=guide-Vector2(0.,yy)
	if yy>1.:
		disc(guide.x,guide.y,14.,fade(BACK,.63))
		g.draw_dashed_line(m,guide,RIM,1.8,6.)
	ball(m,SNOW,1.+yy*.002)
	if check<1.25:
		center("平托",715.,651.,141.,20,MUTE,"bold")

func status(q):
	var phase=q.phase
	var n=Vector2.from_angle(ring)
	var bright=not g.cfg.motion or sin(clockwork*3.24)>.12
	var lost=absf(n.y)
	var good=lost<.008
	var tone=COOL if good else HOT if wobble>.0 else RIM
	var label="沿槽滑动" if good else "横向受阻"
	if phase==1:
		ln(1178.,460.,1506.,460.,fade(MUTE,.36),1.3)
		txt("第二只脚",1180.,511.,19,MUTE,"bold")
		right(label,1331.,511.,173.,21,tone,"bold")
		var width=324.
		var x=1180.
		ln(x,535.,x+width,535.,Color("475264"),3.4)
		if lost>.001:ln(x,535.,x+width*lost,535.,tone,3.4)
		dia(x+width*lost,535.,5.3,tone,bright)
	elif phase==2 or phase==3:
		var onset=1.-check/1.96
		var k=smoothstep(.0,.95,onset) if g.cfg.motion else 1.
		for j in 3:
			var y=503.+47.*j
			var confirmed=j<2 or phase==3 and k>.86
			disc(1190.,y-8.,6.,COOL if confirmed else RIM)
			circle(1190.,y-8.,11.,fade(COOL if confirmed else RIM,.33),1.1)
			txt(["三面窝","直槽","平托"][j],1219.,y,19,PAPER,"bold")
			right(["定住","沿槽滑动","平面微移" if confirmed else "顺势落下" if phase==3 else "等你试放"][j],1316.,y,183.,19,COOL if confirmed else RIM,"bold")

func work():
	var q=data()
	var mode=q.phase
	var wheel=held=="cc:ring"
	var carry=held=="cc:foot"
	var heat=smoothstep(.0,1.,.5-.5*cos(clockwork*2.11)) if g.cfg.motion else 1.
	var progress=smoothstep(.0,1.,1.-check/1.96) if g.cfg.motion else 1.
	var shake=sin(PI*clampf(wobble/1.68,.0,1.)) if g.cfg.motion else 1.
	var t=heat if mode==1 else progress if mode==3 else 1.
	if mode>=1:
		for j in [B,C]:
			if j==C and mode<2:continue
			var ray=(j-A).normalized()
			var d0=A+ray*118.
			var to=j-ray*(188. if mode==2 and j==C else 128.)
			g.draw_dashed_line(d0,to,Color("d1b48488"),1.72,11.)
			var d=d0.lerp(to,(.64 if j==C and mode==2 else heat*.72)+.04)
			shaft(d,d+ray*34.,RIM,2.65)
		ln(497.,391.,497.,413.,RIM,1.56)
		ln(680.,391.,680.,413.,RIM,1.56)
	if mode==1 and not carry:
		center("回温时，脚距稍长",395.,361.,414.,20,RIM,"bold")
	if mode!=0:
		center("定位窝",208.,547.,200.,19,COOL,"bold")
		if mode>1:center("顺槽伸缩",785.,547.,200.,19,COOL,"bold")
	for i in 3:
		var pos=SUPPORT[i]
		var id="cc:p"+str(i) if mode==0 else "cc:ring" if mode==1 and i==1 else "cc:foot" if mode==2 and i==2 else ""
		var r=113. if mode!=2 else 57.
		var hot=false
		if id!="" and lid>=.98:
			hot=hit(id,pos.x-r,pos.y-r,r*2,r*2)
		bearing(i,pos,ring if i==1 else .0,hot or i==1 and wheel or i==2 and carry)
	if mode==0:
		for i in 3:
			var v=SUPPORT[i]
			if i==2:v+=Vector2(189.,15.)
			else:v+=Vector2(.0,149.)
			center(["三面窝","直槽","平托"][i],v.x-82.,v.y,164.,23,RIM,"bold")
		if wobble>.0:
			if contact==1:ball(B+Vector2(.0,shake*60.))
			if contact==2:ball(C+Vector2.from_angle(3.*wobble)*shake*57.)
		return
	ball(A)
	if mode==1:
		var dist=TRAVEL*t
		var groove=Vector2.from_angle(ring)
		var p=B+groove*groove.dot(Vector2.RIGHT)*dist
		var ideal=B+Vector2.RIGHT*dist
		if wobble>.0:
			ideal=B+Vector2.RIGHT*56.
			p=B+groove*groove.dot(Vector2.RIGHT)*56.
		var mismatch=p.distance_to(ideal)>1.9
		rehearsal(p,ideal,not mismatch)
		ball(p,Color("ffcebd") if mismatch else SNOW)
		return
	ball(B+Vector2.RIGHT*TRAVEL*(1. if mode==2 else t))
	var current=C
	if mode==2:
		var picked=nearest(cursor-C) if carry and (cursor-C).length()>47. else -1
		for i in 3:
			var d=DIRECTIONS[i].normalized()
			var e=C+d*141.
			var hot=hit("cc:path"+str(i),e.x-38,e.y-34,76,68)
			var color=HOT if wobble>.0 and trouble==i else COOL if picked==i or hot else RIM
			shaft(C+d*32.,C+d*109.,color,2.7 if hot else 1.9)
			circle(e.x,e.y,25.,color,2.3 if hot else 1.7)
			dia(e.x,e.y,5.,color,hot)
		if carry:current=C+(cursor-C).limit_length(83.)
		elif wobble>.0 and trouble>=0:current=C+DIRECTIONS[trouble].normalized()*60.*shake
		ball(current)
	else:
		# Similar triangles only. This is explicitly an exaggerated rehearsal.
		current=thermal(TRAVEL*t)
		circle(C.x,C.y,19.,fade(SNOW,.58),1.4)
		shaft(C,C+(C-A).normalized()*74.,COOL,2.)
		ball(current)
		center("自由贴合",693.,694.,209.,21,COOL,"bold")

func bore_view():
	# Extrapolate the four tile corners over the rail, finger recess and
	# retaining clips. A few short strips avoid a kink along the diagonal.
	var tx=g.tex("brass")
	if tx:
		for j in 8:
			var xyz=PackedVector2Array()
			var uv=PackedVector2Array()
			for step_ in [Vector2.ZERO,Vector2.RIGHT,Vector2.ONE,Vector2.DOWN]:
				var xy=Vector2(step_.x*W,(float(j)+step_.y)*H/8.)
				var uv0=(xy-OPENING.position)/OPENING.size
				var line=FLAT[0].lerp(FLAT[1],uv0.x).lerp(FLAT[3].lerp(FLAT[2],uv0.x),uv0.y)
				xyz.append(xy)
				uv.append(line/Vector2(W,H))
			g.draw_polygon(xyz,PackedColorArray([Color.WHITE]),uv,tx)
	var r=OPENING.grow(9.)
	edge(r.position.x-4.,r.position.y-3.,r.size.x+8.,r.size.y+16.,24.,Color("473b51"),Color("392538"))
	edge(r.position.x,r.position.y,r.size.x,r.size.y,21.,Color("0a0d27"),Color("d0955d"))
	var bed=cut(r.position.x+9.,r.position.y+9.,r.size.x-18.,r.size.y-18.,16.)
	# Interior tile — only the anti-slip lining is exposed under the plate.
	var uvb=PackedVector2Array()
	for p in bed:uvb.append((Vector2(174.,327.)+(p-OPENING.position)/OPENING.size*Vector2(909.,395.))/Vector2(W,H))
	g.draw_polygon(PackedVector2Array(bed),PackedColorArray([Color.WHITE]),uvb,g.tex("cradle20"))
	outline(bed,Color("ad774b"),2.4)
	for side in [-1.,1.]:
		var x=603.+side*337.
		edge(x-45.,208.,90.,32.,8.,Color("55405a"),NIB)
		edge(x-41.,210.,82.,23.,6.,BRONZE,EDGE)
		ln(x-35.,216.,x+35.,216.,SNOW,2.9)
		for i in 2:
			ln(x+26.*(2*i-1),211.,x+26.*(2*i-1),231.,EDGE,1.8)

func draw():
	var q=data()
	var m=q.phase
	bore_view()
	gradient(0.,.0,W,220.,fade(BACK,.96),fade(BACK,.0))
	gradient(.0,777.,W,123.,fade(BACK,.0),fade(BACK,.96))
	work()
	show_lid()
	gradient(1088.,0.,144.,900.,fade(BACK,.0),fade(BACK,.94),true)
	gradient(1232.,0.,368.,900.,fade(BACK,.94),fade(BACK,.985),true)
	txt("校座   /   支承练习",1176.,167.,19,RIM,"bold")
	for i in 3:ln(1178.+110.*i,200.,1273.+110.*i,200.,COOL if m>i else RIM if i==m else Color("445169"),3.5)
	fit(TITLES[m],1174.,266.,365.,30,SNOW,"heading")
	para(HELP[m],1178.,325.,337.,22,37,PAPER,"ui",6)
	status(q)
	if m==1:
		pill("g_prev","‹    左转",1177.,565.,155.,54.)
		pill("g_next","右转    ›",1351.,565.,155.,54.)
		pill("cc:test","试放校片",1177.,644.,329.,61.,true)
	elif m==3:
		pill("cc:again","再试一次",1177.,618.,329.,54.)
	if explanation!="":
		fit(explanation,97.,856.,766.,22,HOT if contact>=0 else PAPER,"bold")
	else:
		fit(["先点承座试一试。","可拖槽口、轻点转动或按左右键。","推向脚距变长的一侧。","检视完成。实际使用时仍要校零。"][m],97.,856.,770.,22,PAPER,"bold")
	right("放大演示   /   不计入证物",807.,856.,279.,17,MUTE,"ui")
	pill("cc:leave","合上校座" if m==3 else "收起练习",1177.,776.,329.,65.,m==3)


# The same upper face is seen here and edge-on in the metrology shot.
# Two parallel sprung arms carry the flat straight up out of the velvet.
func plunge(t):
	if t<=.0001:return
	var corners=FLAT
	var base=[Vector2(140.,455.),Vector2(600.,480.),Vector2(574.,701.),Vector2(98.,679.)]
	poly(base,Color("0c1532"))
	outline(base,Color("201639"),2.)
	var lift=Vector2(-8.*t,-RISE*t)
	var left=corners[3]
	var right0=corners[2]
	var edge_slope=(right0.y-left.y)/(right0.x-left.x)
	# A slotted shoe takes up the side travel. Each pair has a common shaft,
	# the shoe moves along the underside rail, the datum rises vertically.
	for f in [.130,.766]:
		var pivot=left.lerp(right0,f)+Vector2(0.,12.)
		var vec=rocker(t)
		for delta in [0.,22.]:
			var p=pivot+Vector2(delta,delta*edge_slope)
			var end=p+vec
			g.draw_line(p+Vector2(3.,5.),end+Vector2(3.,5.),Color("04071d"),14.,true)
			for w in [[12.,TINT],[8.,BRONZE],[3.,PULP]]:
				g.draw_line(p,end,w[1],w[0],true)
			peg(p.x,p.y,6.7)
			peg(end.x,end.y,5.8)
	var top=PackedVector2Array()
	var uv=PackedVector2Array()
	for p in corners:
		top.append(p+lift)
		uv.append(p/Vector2(1600.,900.))
	var h=Vector2(.0,14.)
	poly([top[1],top[2],top[2]+h,top[1]+h],Color("746075"))
	poly([top[2],top[3],top[3]+h,top[2]+h],Color("aa8074"))
	g.draw_line(top[3]+h,top[2]+h,Color("432e48"),2.,true)
	g.draw_polygon(top,PackedColorArray([Color.WHITE]),uv,g.tex("nest"))
	g.draw_line(top[2],top[3],Color("ffdfaf"),2.,true)
	for f in [.130,.766]:
		var at=top[3].lerp(top[2],f)+Vector2(20.,7.)
		var dir=Vector2(1.,edge_slope)
		g.draw_line(at,at+dir*81.,Color("413049"),4.8,true)
		g.draw_line(at,at+dir*81.,Color("d3986d"),1.9,true)
		for j in [.0,22.]:
			var pt=at+dir*(rocker(t).x-lift.x-20.+j)
			peg(pt.x,pt.y,4.8)

func rocker(t):
	# Solve intersection of the rail line and a circle fixed at the axle.
	var rise=5.+(RISE-8.*SLOPE)*clampf(t,.0,1.)
	var scale2=1.+SLOPE*SLOPE
	var dx=(rise*SLOPE+sqrt(ROCKER*ROCKER*scale2-rise*rise))/scale2
	return Vector2(dx,SLOPE*dx-rise)


extends "res://world/binder.gd"
# Low-profile manual pinch valve. A captive vermilion cam turns through 270°.
# The diaphragm and paddle are independent mechanical witnesses, not meters.
const CP=Vector2(577.,423.)
const PEG=239.
const HIGH=CP+Vector2(0.,-108.)
const LOW=CP+Vector2(0.,108.)
const FLAG="001.waterline"
const TIP=Vector2(365.,103.)
const SEAL=265.
const STEEL=Color("8eb8db")
const SHADOW=Color("0b1231")
const MARK=Color("f7ceb1")
const SURF=Color("a8f4fb")
const TOP="flow:up"
const BOTTOM="flow:down"
const INFLOW=Color("378ab0")
const DRAIN=[.346,1.074]
var moving=false
var previous=.0
var angle=.0
var old_pos=.0
var after=.0
var settling=.0
const ASSEMBLY=Rect2(-196.,-196.,392.,392.)
var hand=.0
var turn=.0
var tread=.0
var shown=""
var pace=.0
var runout=-1.
var strikes=0
var between=false
var frames=0
var reach_error=.0
var open_sight=0
var gated_sight=0

func reset():
	moving=false
	between=false
	hand=.0
	turn=.0
	after=.0
	settling=.0
	tread=.0
	shown=""
	runout=-1.
	pace=.0
	angle=.0
	if g.s.get("bag",{}).get("tool","")=="valve" and not g.s.bag.has("net"):
		angle=effective(g.s.bag.angle)
		pace=1.-angle/270.

func effective(deg):
	return 270. if deg>=SEAL else clampf(deg,.0,270.)

func valid(s):
	var b=s.get("bag",{})
	if not b is Dictionary or b.get("tool","")!="valve":return false
	if s.get("mode","")!="bench" or s.get("chapter","")!="001":return false
	var k=b.get("angle")
	if typeof(k) not in [TYPE_FLOAT,TYPE_INT] or not is_finite(k) or k<0. or k>270.:return false
	var n=b.get("sight",0)
	if not n is int or n not in [0,1,2,3]:return false
	if n>0 and k<SEAL:return false
	return n!=3 or s.get("flags",{}).get(FLAG)==true

func closed(b):
	return b.angle>=SEAL

func tooth(b,d,drag):
	var before=closed(b)
	var value=clampf(d,.0,270.)
	var now=value>=SEAL
	if value==b.angle:return
	if now!=before:
		g.sound.fx("rackfit",.65,.81 if now else 1.07)
		if not now:b.erase("sight")
	elif not drag or floori(value/45.)!=floori(b.angle/45.):
		g.sound.fx("wheel",.58,.92+.15*value/270.)
	b.angle=value
	shown=""
	if drag or not g.cfg.motion:angle=effective(value)

func act(id,b):
	if id in ["wheel","turn_right","turn_left"]:
		old_pos=angle
		turn=.28 if g.cfg.motion else .0
		tooth(b,effective(b.angle)+(-45. if id=="turn_left" else 45.),false)
		g.checkpoint()
		return
	if id not in [TOP,BOTTOM]:return
	shown=id
	after=.35
	g.sound.fx("tick",.47,1.25 if id==TOP else .9)
	if not closed(b):
		open_sight|=1 if id==TOP else 2
		return
	var bits=int(b.get("sight",0))
	b.sight=bits|(1 if id==TOP else 2)
	gated_sight=b.sight
	if b.sight==3 and bits!=3:
		g.s.flags[FLAG]=true
		g.files.earn("diaphragm")
		g.sound.fx("clue",.46,1.05)
	g.checkpoint()

func down(p,b):
	moving=true
	turn=.0
	angle=effective(b.angle)
	previous=(p-CP).angle()
	between=false
	shown=""
	# The thumb rest is brought into contact before moving the shutter.
	if g.cfg.motion:hand=1.

func move(p,b):
	if not moving:return
	var r=p-CP
	if r.length()<95.:
		between=true
		return
	var next=r.angle()
	if not between:
		tooth(b,b.angle+rad_to_deg(angle_difference(previous,next)),true)
	between=false
	previous=next

func let_go(b):
	moving=false
	if closed(b):b.angle=270.
	if not g.cfg.motion:hand=.0

func step(dt,b):
	if moving and g.down!="wheel":let_go(b)
	turn=maxf(.0,turn-dt)
	after=maxf(.0,after-dt)
	if not moving:hand=move_toward(hand,.0,dt*4.25 if g.cfg.motion else 1.)
	angle=lerpf(old_pos,effective(b.angle),smoothstep(.0,1.,1.-turn/.28)) if turn>.0 else effective(b.angle)
	var destination=clampf(1.-angle/270.,.0,1.)
	pace=move_toward(pace,destination,dt*5.) if g.cfg.motion else destination
	if g.cfg.motion:
		tread=fposmod(tread+dt*pace,287.)
		settling+=dt

func drain():
	# This transition happens once per actual closure. Restoring a save
	# does not replay two hits already heard before the save.
	runout=.0
	strikes=0

func tick_drain(dt):
	if runout<.0:return
	runout+=dt
	while strikes<2 and runout>=DRAIN[strikes]:
		g.sound.fx("water",.82 if strikes==0 else .62,1.08 if strikes==0 else .91)
		strikes+=1
	if runout>=1.58:runout=-1.

func arc_catch():
	return CP+Vector2.from_angle(deg_to_rad(angle))*PEG

func eligible(p):
	var d=p-CP
	if d.length()<191. or d.length()>307.:return false
	return absf(angle_difference(deg_to_rad(angle),d.angle()))<1.375

func draw_tell(pos,up,stopped,visited):
	var id=TOP if up else BOTTOM
	var hot=hit(id,pos.x-67.,pos.y-55.,134.,110.)
	var selected=shown==id
	var color=SURF if visited else RIM2
	place(pos)
	disc(2.,6.,48.,fade(SHADOW,.64))
	disc(0.,0.,47.,SHADOW)
	circle(.0,.0,43.,Color("bd7d58"),4.)
	g.draw_arc(Vector2.ZERO,44.,3.34,5.82,37,Color("ffdc9e"),2.9,true)
	disc(0.,0.,39.6,Color("174570"))
	g.draw_arc(Vector2.ZERO,35.,1.44,3.68,30,Color("1e7092"),5.,true)
	var sheet=g.tex("pinchpair20")
	if up:
		var kick=sin(settling*3.81)*.64 if g.cfg.motion else .0
		g.draw_texture_rect_region(sheet,Rect2(-50.,-50.,100.,100.),Rect2(33.,648.,559.,558.),Color.WHITE,false,true)
		# The copper pin stays proud of the diaphragm under static load.
		for sign2 in [-1.,1.]:
			ln(sign2*18.,kick,sign2*29.,kick,RIM2,2.)
			ln(sign2*26.,kick-4.,sign2*26.,kick+4.,SNOW,1.8)
		disc(-3.,kick-4.,2.35,SNOW)
	else:
		place(pos,tread*TAU,.139)
		g.draw_texture_rect_region(sheet,Rect2(-258.,-280.,549.,556.),Rect2(670.,648.,549.,556.),Color.WHITE,false,true)
		place(pos)
		g.draw_arc(Vector2.ZERO,36.,3.52,4.92,27,fade(SNOW,.57),2.3,true)
	if hot or selected or visited:
		var r=53.+(7.*after/.35 if selected and g.cfg.motion else .0)
		circle(.0,.0,r,color,2.1 if not hot else 3.)
		if hot and g.keyboard:circle(.0,.0,r+5.,SURF,1.8)
	if visited:
		dia(48.,.0,6.,SURF)
	restore()
	# Label plates never turn with the cam.
	if stopped or hot or selected:
		var p=Vector2(919.,244. if up else 604.)
		path([pos+Vector2(53.,.0),pos+Vector2(172.,.0),p],fade(color,.75),1.45)
		dia(p.x,p.y,4.8,color)
		var y=p.y+(-42. if up else 8.)
		edge(p.x-103.,y,109.,35.,8.,fade(SHADOW,.94),fade(color,.8))
		center("仍受压" if up and stopped else "膜片" if up else "停转" if stopped else "叶轮",p.x-99.,y+24.,98.,19,SNOW,"bold")

const RIM2=Color("ffda99")
const FLOW=Color("53c4dd")
const PANEL=Color("182542")

func throat(t):
	# The material never disappears. Collapse the wet lumen only, leaving
	# the two wall thicknesses visible even at the mechanical stop.
	return lerpf(39.,.0,smoothstep(.0,1.,t))

func hose(t):
	var r=throat(t)
	place(CP)
	g.draw_texture_rect(g.tex("throat20"),ASSEMBLY,false)
	# Outline each side of the flexible liner with a smooth shoulder.
	var edge_a=PackedVector2Array()
	var edge_b=PackedVector2Array()
	var tint0=PackedVector2Array()
	var tint1=PackedVector2Array()
	for j in 55:
		var h=-134.+268.*j/54.
		var w=lerpf(r,39.,smoothstep(32.,90.,absf(h)))
		edge_a.append(Vector2(-w-8.,h))
		edge_b.append(Vector2(w+8.,-h))
		tint0.append(Vector2(-w-1.,h))
		tint1.append(Vector2(w+1.,-h))
	poly(edge_a+edge_b,Color("5e87ad"))
	poly(tint0+tint1,Color("0b4470"))
	# Reflection bands follow the hose-wall normals and never cross the seal.
	for strip in [[.88,.64,Color("247fa1")],[.56,.55,Color("99e0ec")],[.46,.31,Color("328bb1")],[.29,-.44,Color("206288")],[-.69,-.84,Color("164d8d")]]:
		var poly2=PackedVector2Array()
		for p in tint0:poly2.append(Vector2(p.x*strip[0],p.y))
		for p in tint1:poly2.append(Vector2(-p.x*strip[1],p.y))
		poly(poly2,strip[2])
	path(edge_a,Color("abcfee"),3.5)
	path(edge_b,Color("a6e3f0"),3.4)
	if g.cfg.motion:
		for j in 21:
			var h=fposmod(j*73.21+tread*146.,287.)-145.
			var w=lerpf(r,39.,smoothstep(32.,90.,absf(h)))
			if w<4. or absf(h)<29. and r<10.:continue
			var ink=fade(SURF,.29+float(j%4)*.08)
			var x=(w-3.)*(.76*sin(j*4.54))
			g.draw_line(Vector2(x,h),Vector2(x,h+3.+pace*(3.+j%4)),ink,1.7+float(j%2)*.8,true)
	for sign2 in [-1.,1.]:
		var xx=r+8.
		var sheet=g.tex("pinchpair20")
		var origin=Vector2(527.,313.) if sign2<.0 else Vector2(727.,313.)
		var source=Rect2(65.,59.,482.,497.) if sign2<.0 else Rect2(704.,59.,482.,497.)
		var dest=Rect2((source.position-origin)*.235+Vector2(sign2*xx,.0),source.size*.235)
		g.draw_texture_rect_region(sheet,Rect2(dest.position+Vector2(2.,5.),dest.size),source,Color(.0,.018,.06,.71),false,true)
		g.draw_texture_rect_region(sheet,dest,source,Color.WHITE,false,true)
		for h in [-34.,33.]:
			var pos=Vector2(sign2*(xx+85.),h)
			ln(pos.x-9.,h,pos.x+9.,h,BRONZE,3.)
			peg(pos.x,h,4.2)
	# Surface catches, on the inside of the outer lip.
	g.draw_arc(Vector2.ZERO,166.,3.27,4.03,28,Color("7696bc99"),1.9,true)
	g.draw_arc(Vector2.ZERO,166.,.54,1.29,28,Color("7297b4a9"),1.9,true)
	if r<1.:
		ln(.0,-15.,.0,15.,NIB,4.)
	restore()

func rail(angle2,live):
	var n=Vector2.from_angle(angle2)
	var grip_left=PackedVector2Array()
	var grip_right=PackedVector2Array()
	var valley=PackedVector2Array()
	for j in 55:
		var t=j/54.
		var u=2.56*(t-.5)
		var local=n.rotated(u)
		var lift=sin(t*PI)
		grip_left.append(CP+local*(234.-26.*lift))
		grip_right.append(CP+local*(237.+29.*lift))
		valley.append(CP+local*(235.+19.*lift))
	for col in [[Color("140924"),Vector2(2.,8.)],[Color("87303a"),Vector2(.0,5.)],[Color("dd3c30"),Vector2.ZERO]]:
		var o=PackedVector2Array()
		for p in grip_left:o.append(p+col[1])
		for j in range(grip_right.size()-1,-1,-1):o.append(grip_right[j]+col[1])
		poly(o,col[0])
		outline(o,Color("471b3a"),1.9)
	var rim=PackedVector2Array()
	for p in grip_right:rim.append(p)
	for j in range(valley.size()-1,-1,-1):rim.append(valley[j])
	poly(rim,Color("f66845"))
	path(grip_right,Color("ffb97f") if live else Color("fc8659"),2.5)
	path(grip_left,Color("91284a"),2.5)
	for j in [-1.,1.]:
		var p=CP+n.rotated(j*.88)*237.
		peg(p.x,p.y,6.)
	for i in range(-3,4):
		var ray=n.rotated(i*.073)
		var d=3.2*absf(float(i))
		g.draw_line(CP+ray*(217.+d),CP+ray*(254.-d*.6),Color("872e42"),4.4,true)
		g.draw_line(CP+ray.rotated(-.009)*(217.+d),CP+ray.rotated(-.009)*(254.-d*.6),Color("fc8960"),1.7,true)
	var arrowhead=[CP+n*294.,CP+n.rotated(-.057)*260.,CP+n.rotated(.057)*260.]
	poly(arrowhead,SNOW)
	outline(arrowhead,PANEL,1.4)

func finger():
	if hand<=.001 or not g.cfg.motion:return
	var here=arc_catch()
	var off=1.-smoothstep(.0,1.,hand)
	var k=.54+.026*off
	var a=clampf(-atan2(840.-here.x,1190.-here.y),-.55,.04)
	var p=here+Vector2(45.,209.)*off
	var img=g.tex("sluicehand20")
	var box=Rect2(-TIP,img.get_size())
	var scale2=Vector2.ONE*k
	var opacity=1.-smoothstep(.23,.99,off)
	g.draw_set_transform(p+Vector2(11.,12.)+Vector2(9.,26.)*off,a,scale2)
	g.draw_texture_rect(img,box,false,Color(.018,.016,.098,.44*opacity))
	g.draw_set_transform(p,a,scale2)
	g.draw_texture_rect(img,box,false,fade(Color.WHITE,opacity))
	if moving:
		frames+=1
		reach_error=maxf(reach_error,absf(p.distance_to(CP)-PEG))
	restore()

func draw():
	var b=g.s.bag
	var a=deg_to_rad(angle)
	var done=closed(b)
	var visited=int(b.get("sight",0))
	photo("flowport",Rect2(0,0,W,H))
	gradient(0.,0.,W,186.,fade(DEEP,.94),fade(DEEP,.0))
	gradient(814.,0.,631.,H,fade(DEEP,.0),fade(Color("08152a"),.942),true)
	gradient(0.,731.,W,169.,fade(DEEP,.0),fade(DEEP,.69))
	var focus=arc_catch()
	# Keyboard focus lands on the thumb saddle. at() further restricts
	# pointer hits to the visible arc, including its thin pointed ends.
	var live=hit("wheel",focus.x-43.,focus.y-43.,86.,86.)
	hit("wheel",CP.x-307.,CP.y-307.,614.,614.)
	for i in 55:
		var ray=Vector2.from_angle(deg_to_rad(i*5.))
		var ink=SURF if i*5<=angle else Color("8599b3")
		g.draw_line(CP+ray*(262. if i%9==0 else 268.),CP+ray*278.,ink,3. if i%9==0 else 1.4,true)
	dia(CP.x,CP.y-295.,11.,SURF if done else SNOW,false)
	if done:dia(CP.x,CP.y-295.,4.8,SURF)
	g.draw_arc(CP,281.,.0,maxf(a,.0002),80,SURF,2.4,true)
	hose(angle/270.)
	draw_tell(HIGH,true,done,visited&1)
	draw_tell(LOW,false,done,visited&2)
	rail(a,live or moving)
	if live and g.keyboard:circle(focus.x,focus.y,42.,RIM2,2.2)
	if not done and g.sound.next_drop<.34 and g.cfg.motion:
		var t=1.-clampf(g.sound.next_drop/.34,.0,1.)
		disc(593.,769.+t*t*82.,5.+2.*t,Color("9adbff"))
		disc(591.,768.+t*t*82.,2.,SNOW)
	if g.cfg.motion and g.sound.last_drop<.65:
		ellipse(Vector2(593.,851.),Vector2(12.+g.sound.last_drop*191.,3.+g.sound.last_drop*24.),fade(SURF,1.-g.sound.last_drop/.65),1.8)
	finger()
	var title="闸口已合" if done else "住户总阀"
	var copy="按住红色月牙顺时针转动，让白色尖标对准上方的空菱形。"
	if done:copy="点看窗内上方的膜片和下方的叶轮，比较两处的反应。也可以直接扣紧。"
	if shown==TOP:
		title="上游   /   膜片"
		copy="膜片仍顶着铜针。楼里这段管路还带压。" if done else "膜片受压，铜针顶在两道金线之间。关上这户，铜针会落下吗？"
	if shown==BOTTOM:
		title="下游   /   叶轮"
		copy="叶轮停了。细小渗漏带不动它，还要看接头本身。" if done else "水流推着叶轮。顺时针转月牙，看看它怎样慢下来。"
	if visited==3:
		title="关的是这一户"
		copy="叶轮已经停了，上游的铜针还顶着。看楼里的水压，判断不了接头漏不漏。"
	txt("03    /    旧港轮供     ·     入户端",1011.,237.,19,SURF,"bold")
	fit(title,1007.,310.,476.,42,PAPER,"heading")
	para(copy,1012.,367.,457.,23,39,PAPER,"ui",4)
	var mode="卡入止口" if done else "拨动月牙"
	txt(mode,1012.,549.,20,RIM2 if not done else SURF,"bold")
	right("%03d°    /    270°"%roundi(angle),1173.,549.,276.,19,MARK,"mono")
	for i in 6:
		var u=clampf(angle/45.-i,.0,1.)
		rect(1013.+75.*i,567.,67.,3.,LINE)
		if u>.0:rect(1013.+75.*i,567.,67.*u,3.,SURF if done else RIM2)
	pill("turn_left","逆转",1011,615,133,53,false,b.angle>0)
	pill("turn_right","顺时针拨动    ›",1164,615,283,53,false,not done)
	txt("窗内复查   /   选看" if visited<3 else "窗内复查   /   已记",1014.,734.,18,MUTE2,"bold")
	for i in 2:dia(1266.+23.*i,728.,6.,SURF if visited&(1<<i) else MUTE2,visited&(1<<i))

const MUTE2=Color("c0ccd5")

func ellipse(p,axes,tone,width):
	g.draw_set_transform(p,0.,Vector2(1.,axes.y/axes.x))
	g.draw_arc(Vector2.ZERO,axes.x,.0,TAU,71,tone,width,true)
	restore()


const LIP=Vector2(611.,319.)
const BASIN=Vector2(611.,543.)
func bead(p,r,h,neck):
	# At detachment the neck stays at the lip and retracts. The heavier
	# core follows a parabola. The ground reflection narrows at impact.
	var sky=Color("387bb3")
	var s=PackedVector2Array()
	var n=Vector2(.0,-neck)
	for i in 50:
		var u=TAU*i/50.
		var x=cos(u)
		var y=sin(u)
		var pull=pow(maxf(.0,-y),6.)
		s.append(p+Vector2(r*x*(1.-pull*.48),h*y)+n*pull)
	poly(s,Color("4797ccef"))
	outline(s,sky,2.2)
	g.draw_arc(p,r*.84,.05,2.71,29,Color("153169"),r*.24,true)
	g.draw_arc(p,r*.88,.61,2.72,21,SURF,r*.12,true)
	disc(p.x-r*.43,p.y-h*.31,r*.24,SNOW)
	disc(p.x+r*.37,p.y+h*.53,r*.14,Color("ffe9b5"))

func strike(i,t):
	var dt=t-DRAIN[i]
	var x=LIP.x+float(i)*4.
	var p=Vector2(x,BASIN.y+float(i)*3.)
	var radius=19. if i==0 else 13.4
	var air=.226
	if dt<.0:
		var fill=smoothstep(-.391,-air,dt)
		if fill<.025:return
		var u=clampf(1.+dt/air,.0,1.)
		var half=radius*fill
		var neck=half*1.7*maxf(.0,1.-u*6.)
		var y=lerpf(LIP.y+half*.93,p.y-half*.29,u*u)
		if u<.14:
			var w=half*(1.-u/.14)
			poly([Vector2(x-w*1.64,LIP.y-2.),Vector2(x+w*1.65,LIP.y-2.),Vector2(x+w*.66,LIP.y+w*.55),Vector2(x-w*.62,LIP.y+w*.55)],Color("82d4e7"))
		ellipse(p,Vector2(10.+half*(2.1-u),2.+half*.22),fade(SURF,.14+u*u*.41),2.5)
		bead(Vector2(x,y),half,half*(1.22-.26*u+.075*sin(13.*u)),minf(neck,y-LIP.y)*.45)
		return
	var spread=clampf(dt/.86,.0,1.)
	var r=radius*(1.27+2.12*sqrt(spread))
	var plate=PackedVector2Array()
	for k in 57:
		var a=TAU*k/57.
		var e=r*(1.+.07*cos(4.*a+2.7*spread)+.12*sin(3.*a))
		plate.append(p+Vector2(cos(a)*e,sin(a)*e*.23))
	poly(plate,Color("34669b98"))
	outline(plate,Color("7ac4d4be"),1.5)
	if dt<.81:
		var rr=radius+146.*pow(spread,.73)
		ellipse(p,Vector2(rr,rr*.18),fade(SURF,.85*(1.-spread)),2.8)
		ellipse(p,Vector2(rr*.71,rr*.107),fade(SNOW,.71*(1.-spread)),1.8)
	if dt>=.41:return
	for k in 9:
		var n=Vector2.from_angle(TAU*k/9.+i*.36)
		var v=(.33+.065*sin(4.3*k))*float(radius/19.)
		var u=dt/v
		if u>=1.:continue
		var radial=n*(radius*(1.+u*3.86))
		var z=112.*(1.+.31*cos(8.7*k))*4.*u*(1.-u)*v
		var at=p+Vector2(radial.x,radial.y*.19-z)
		g.draw_line(at,at+Vector2(n.x*5.,2.*u-3.),Color("79b5eb"),3.,true)
		disc(at.x,at.y,3.6*(1.-u)+.88,Color("cef4fc"))

func insert():
	if runout<0. or not g.cfg.motion:return false
	photo("gutter20",Rect2(0.,0.,W,H))
	strike(0,runout)
	strike(1,runout)
	gradient(.0,.0,W,122.,fade(DEEP,.8),fade(DEEP,.0))
	var cut_in=smoothstep(1.402,1.58,runout)
	if cut_in>0.:rect(0.,0.,W,H,fade(DEEP,cut_in*.89))
	return true


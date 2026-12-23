extends "res://world/binder.gd"
# Microscope projection of the sealed object. The stylus writes solely on
# Bai's copy. Anchor coordinates use the 1254 px source, also in the album.
const LENS_C=Vector2(456.,440.)
const STONE=Vector2(803.,616.)
const RADIUS=316.
const POWER=1.1
const VENT=Vector2(694.,561.)
const SLOT=Vector2(834.,416.)
const CRACK=[Vector2(959,741),Vector2(937,726),Vector2(905,707),Vector2(890,697),Vector2(875,680),Vector2(861,665),Vector2(837,654),Vector2(817,648),Vector2(795,638),Vector2(775,621),Vector2(749,611),Vector2(723,592)]
const AT=[0,5,11]
const TONE=Color("8f362f")
const GILD=Color("e3b779")
const COPY=Vector2(1010.,193.)
const FACTOR=.321
const GUIDE=[
	"先看金色外沿。哪一道细线从边上裂进来？",
	"沿细线向里，留住它拐弯的那一截。",
	"观察孔边还有没有亮缝。在裂口真正停住的地方收笔。",
	"裂口从侧缘向内，在圆孔前收细。没有试写，也没有碰过笔尖。"]
const WARN=[
	"直缝穿过圆孔，把墨引向笔尖。去看右下缘那道不直的线。",
	"圆孔边还有一线完整的金面。别把裂口补到孔上。",
	"先从外沿描起，再循着转折往里走。",
	"投影跑到裂口外面了。前一笔留着，从停住的地方继续。"]
var following=false
var origin=0
var sketch=0
var carried=-1.
var last=Vector2.ZERO
var reject=-1
var lift=.0
var posing=.0
var pen=.0
var tick=-1
var offered=false

func opened(q):
	return q.get("id",-1)==2 and q.get("a",-1)==3 and q.get("nib",-1)>=0
func reset():
	following=false
	reject=-1
	sketch=0
	origin=0
	carried=-1.
	lift=.0
	posing=.0
	pen=.0
	tick=-1
	offered=false
func sync(q):
	reset()
	if opened(q):
		offered=true
		sketch=q.nib
		pen=amount(sketch)
func amount(k):
	return 0. if k<1 else float(AT[k-1])
func lens(p):return LENS_C+(p-STONE)*POWER
func to_source(p):return STONE+(p-LENS_C)/POWER
func spot(i):return lens(CRACK[AT[i]])
func pick(v):
	var x=clampf(v,.0,float(CRACK.size()-1))
	var i=floori(x)
	return CRACK[i].lerp(CRACK[mini(i+1,CRACK.size()-1)],x-i)
func update(q,dt):
	if not opened(q):return
	if not offered:
		sync(q)
		posing=.31 if g.cfg.motion else .0
	posing=maxf(.0,posing-dt)
	lift=maxf(.0,lift-dt)
	var goal=carried if following and carried>=.0 else amount(q.nib)
	pen=move_toward(pen,goal,dt*22.) if g.cfg.motion else goal
	if pen>.1:
		var n=int(pen/3.2)
		if n!=tick:
			g.sound.fx("pencil",.28,.97+n*.03)
			tick=n
func clue(q):
	if q.get("nib",-1)<0 and q.get("a",0)==3:return "短笔帽的金夹松了。轻点金夹末端，隔着保护层看它和帽壳之间的空隙。"
	if not opened(q):return "让斜光照过墨囊、笔尖，另看松动的金夹。只在封存片上取像。"
	return "裂口在圆孔右下方。沿右侧金边、转折、线头依次点按，也可以沿原影拖动。直缝是导墨缝。"
func bad(b,i):
	reject=i
	b.note=WARN[i]
	b.wrong=1.4
	g.sound.fx("fault",.41,.91)
func keep(b,n):
	if n<=b.pocket.nib or n>3:return
	b.pocket.nib=n
	sketch=n
	reject=-1
	b.note=""
	b.wrong=.0
	lift=.59 if g.cfg.motion else .0
	g.sound.fx("indigochime" if n==3 else "bead",.53,1.+n*.041)
	g.reset_focus()
	g.checkpoint()
func click(b,id):
	var q=b.pocket
	if not opened(q) or q.nib==3:return
	if id=="nib:vent":bad(b,1)
	elif id=="nib:slot":bad(b,0)
	elif id.begins_with("nib:k"):
		var n=int(id.right(1))
		if n==q.nib:keep(b,n+1)
		elif n>q.nib:bad(b,2)
		else:b.note="这一段已留在抄页。接着线头往里描。"
	elif id=="nib:photo":bad(b,3)
func press(b,id,p):
	if not opened(b.pocket) or b.pocket.nib==3 or not id.begins_with("nib:k"):return false
	var k=int(id.right(1))
	if k>b.pocket.nib:return false
	offered=true
	origin=b.pocket.nib
	sketch=maxi(k+1,origin)
	last=p
	carried=amount(sketch)
	reject=-1
	following=true
	b.note=""
	b.wrong=.0
	return true
func along(b,p):
	# Resample the trajectory, so that skipping directly to the hole cannot
	# succeed even on a lower frame rate or with pointer coalescing.
	if not following:return
	var samples=clampi(ceili(p.distance_to(last)/9.),1,260)
	var prev=last
	last=p
	if reject>=0:return
	for j in samples:
		var u=to_source(prev.lerp(p,(j+1.)/samples))
		if u.distance_to(VENT)<22.:
			reject=1
			return
		var near=9999.
		var progress=.0
		for i in (CRACK.size()-1):
			var a=CRACK[i]
			var d=CRACK[i+1]-a
			var step=clampf((u-a).dot(d)/d.length_squared(),.0,1.)
			var dist=u.distance_to(a+d*step)
			if dist<near:
				near=dist
				progress=i+step
		if near>40.:
			reject=3
			return
		if progress<carried-2.35:
			reject=3
			return
		carried=maxf(carried,progress)
		if sketch==1 and carried>=4.4:sketch=2
		if sketch==2 and carried>=10.3 and u.distance_to(CRACK[-1])<24.:sketch=3
func up(b,p):
	if not following:return false
	along(b,p)
	following=false
	var n=sketch
	if reject>=0:
		n=origin
		bad(b,reject)
	elif n>origin:keep(b,n)
	else:b.note="承接刚才的线头，顺原来的方向描。"
	sketch=b.pocket.nib
	carried=-1.
	return true

func lens_rim():
	var pts=PackedVector2Array()
	var uvs=PackedVector2Array()
	var d=RADIUS
	var scale_=POWER-posing*.59
	for i in range(112):
		var v=Vector2.from_angle(i*TAU/112.)*d
		pts.append(LENS_C+v)
		uvs.append((STONE+v/scale_)/1254.)
	disc(LENS_C.x+4,LENS_C.y+13,d+16,fade(BACK,.8))
	disc(LENS_C.x,LENS_C.y,d+15,INK2)
	circle(LENS_C.x,LENS_C.y,d+18.,BRONZE,2.4)
	circle(LENS_C.x,LENS_C.y,d+11.,TINT,5.)
	g.draw_polygon(pts,PackedColorArray([Color.WHITE]),uvs,g.tex("nibscan21"))
	circle(LENS_C.x,LENS_C.y,d+1.,GILD,3.3)
	for k in 72:
		var ray=Vector2.from_angle(TAU/72.*k)
		var a=LENS_C+ray*(d+5.)
		var z=a+ray*(8. if k%6==0 else 3.)
		ln(a.x,a.y,z.x,z.y,PALE if k%6==0 else DIM,1.3)
	for a in [PI*.19,PI*1.19]:
		g.draw_arc(LENS_C,d+18.,a,a+.41,24,SNOW,3.1,true)
func trace_at(x,scale_,n):
	if n<.05:return
	var line=PackedVector2Array()
	for i in floori(n)+1:line.append(x+CRACK[i]*scale_)
	if not is_equal_approx(n,roundf(n)):line.append(x+pick(n)*scale_)
	if line.size()>1:path(line,TONE,maxf(2.,scale_*5.3))
func outline_tip(p,z):
	var points=PackedVector2Array()
	var curve=Curve2D.new()
	for k in [[Vector2(220,966),Vector2.ZERO,Vector2(141,-266)],[Vector2(296,563),Vector2(-100,191),Vector2(208,-404)],[Vector2(1214,27),Vector2(-435,385),Vector2(-286,382)],[Vector2(999,679),Vector2(105,-195),Vector2(-188,344)],[Vector2(351,1009),Vector2(178,-194),Vector2.ZERO]]:
		curve.add_point(k[0],k[1],k[2])
	for v in curve.tessellate(5,6.):points.append(p+v*z)
	path(points,INK2,1.9)
	var pt=p+VENT*z
	disc(pt.x,pt.y,22.*z,TINT)
	var l=p+Vector2(302,993)*z
	var r=p+Vector2(1214,27)*z
	ln(l.x,l.y,pt.x,pt.y,TINT,1.7)
	ln(pt.x,pt.y,r.x,r.y,TINT,1.7)
func plate(p,z,progress):
	outline_tip(p,z)
	trace_at(p,z,progress)
	var end=p+pick(progress)*z
	if progress>.0:disc(end.x,end.y,2.26,TONE)
func album(area):
	var x=area.position.x
	var y=area.position.y
	var a=area.size
	var side=minf(a.x*.484,a.y)
	var w=a.x*.49
	var scale_=(side*.87)/1254.
	rect(x,y,a.x,a.y,INK2)
	var loc=Vector2(x+(w-side)*.5,y+(a.y-side)*.5)
	image_part("nibscan21",Rect2(365,172,889,889),Rect2(loc,Vector2.ONE*side))
	rect(x+w+4.,y,a.x-w-4,a.y,PULP)
	plate(Vector2(x+w+4.+(w-side*.87)*.5,y+(a.y-side*.90)*.5),scale_,11.)
	center("B-114   /   03",x+w+3,y+a.y*.91,w,16,NIB,"mono")
func draw(b):
	var q=b.pocket
	env("vaultdesk",.4)
	lens_rim()
	if q.nib<3 and posing<=.0:
		hit("nib:photo",LENS_C.x-275,LENS_C.y-220,550,440)
		var slot=lens(SLOT)
		var vent=lens(VENT)
		var w=hit("nib:slot",slot.x-63,slot.y-58,126,116)
		for h in [Vector2(540,735),Vector2(616,645),Vector2(772,477),Vector2(919,334)]:
			var point=lens(h)
			if point.distance_to(LENS_C)<RADIUS-8.:w=hit("nib:slot",point.x-46,point.y-45,92,90) or w
		var v=hit("nib:vent",vent.x-25,vent.y-25,50,50)
		if w or reject==0:circle(slot.x,slot.y,27.,TINT,2.2)
		if v or reject==1:circle(vent.x,vent.y,34.,TINT,2.2)
		for i in 3:
			var pos=spot(i)
			var rad=[38.,33.,24.][i]
			var hot=hit("nib:k"+str(i),pos.x-rad,pos.y-rad,rad*2,rad*2)
			if hot or g.keyboard and g.focus_id=="nib:k"+str(i):
				circle(pos.x,pos.y,rad+3.,TINT,2.2)
			if i==q.nib and (g.hint_depth>=2 or reject!=-1):
				g.draw_arc(pos,rad+7.,.14,1.51*PI,32,SEA,2.6,true)
	if following and reject<0 and carried>=.0:
		var p=lens(pick(carried))
		circle(p.x,p.y,16.,TINT,2.6)
		circle(p.x,p.y,13.,LIT,1.32)
		dia(p.x,p.y,3.,INK)
	if q.nib==3:
		var a=spot(2)
		var u=lens(VENT)
		g.draw_arc((a+u)*.5,44.,.23,4.97,38,SEA,1.9,true)
		var z=spot(0)+Vector2(14,16)
		path([z,z+Vector2(62,91),Vector2(821,z.y+91)],SEA,1.6)
		edge(700,z.y+65,171,48,19,fade(INK,.92),GILD)
		center("外沿裂口",699,z.y+97,174,20,LIT,"bold")
	txt("B-114   /   03     夹芯笔",943,128,21,MINT,"bold")
	shim(940.,167.,553.,422.,PULP)
	txt("白序    /    摹片",984.,222.,25,SEA,"heading")
	txt("笔尖正视",984.,255.,18,INK2,"bold")
	ln(985,277,1150,277,EMBOSS)
	plate(COPY,FACTOR,pen)
	var from_=COPY+pick(maxf(.0,pen))*FACTOR
	if q.nib==3 and lift<=.0:
		seal_brand(1395.,513.,42.,"留形",VERMILION)
	elif g.cfg.motion and (following or lift>.0 or pen<amount(q.nib)):
		var fall=.59-lift
		var raise_=0. if following else smoothstep(.27,.59,fall)
		var tip=from_+Vector2(378.,-181.)*raise_
		for k in [1,0]:
			place(tip+Vector2(6,10)*k,-.19+raise_*.068,.544)
			draw_tex("baicanon20",-91.,-525.,1254.,1254.,Color(.055,.07,.21,.29) if k else Color.WHITE)
		restore()
	var msg=GUIDE[q.nib]
	var title="留住线头的位置" if q.nib<3 else "止于圆孔之前"
	txt(title,945,655,29,LIT,"heading")
	para(msg,946,700,544,22,34,PALE)
	pill("pv:out","放回托盘",61,811,167,51)
	var instruction="只在摹片上下笔。沿侧边的裂口拖到线头，也可以按顺序轻点。"
	if q.nib==3:instruction="裂口的位置可以留档。它什么时候形成，还没有依据。"
	fit(b.note if b.note!="" else instruction,254,845,990,21,RED if b.note!="" else SUN)
	pill("pv:keep","记入手册    ›",1269,805,262,58,true,q.nib==3,21)


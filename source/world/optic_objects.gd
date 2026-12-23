extends "res://world/site_reading.gd"
const STRIP=Color("533e51")
const HONEY=Color("ffcc84")
const VERDIGRIS=Color("247470")
const FOIL=Color("b6ece5")
const RUBY=Color("b04135")
const VELVET=Color("191f44")
const GHOST=Color("7896ba")

# Surface coordinates are registered to the original plate. The loupe sits
# beside the working hand and always shows the pixels indicated by its tip.
func window_image(art,p,center_,radius,mag,phase=.0):
	var tx=g.tex(art)
	if not tx:return
	var bound=Vector2(W,H)
	var c=p.clamp(Vector2.ONE*radius/mag,bound-Vector2.ONE*radius/mag)
	var contour=PackedVector2Array()
	var uv=PackedVector2Array()
	for j in 72:
		var pt=Vector2.from_angle(TAU*j/72.+phase)*radius
		contour.append(center_+pt)
		uv.append((c+pt/mag)/bound)
	g.draw_polygon(contour,PackedColorArray([Color.WHITE]),uv,tx)
	return center_+(p-c)*mag

func tracer(from_pt,to_pt,col):
	g.draw_line(from_pt,to_pt,fade(BACK,.78),4.4,true)
	g.draw_line(from_pt,to_pt,col,1.5,true)

func magnifier(b):
	if not lens or drag_id=="lc:pin:0" or drag_id=="lc:pin:1":return
	var p=sample_at
	if p.x<24. or p.x>1576.:return
	var side=1. if p.x<845. else -1.
	var radius=114.
	var dest=Vector2(p.x+side*215.,clampf(p.y-120.,279.,577.))
	if b.scope.kind=="homebook" and p.x>1150.:dest.x=976.
	var normal=(dest-p).normalized()
	var col=MINT if sense(p)>=0 else PAPER
	tracer(p+normal*19.,dest-normal*(radius+5.),col)
	circle(p.x,p.y,16.,BACK,3.8)
	circle(p.x,p.y,16.,col,1.6)
	disc(dest.x+6,dest.y+11,radius+9,fade(BACK,.49))
	disc(dest.x,dest.y,radius+9,VELVET)
	circle(dest.x,dest.y,radius+6,HONEY,2.4)
	g.draw_arc(dest,radius+9,-.91,.28,33,SNOW,1.6,true)
	var marker=window_image(entry.art,p,dest,radius,zoom)
	for j in 4:
		var dir=Vector2.from_angle(PI*.5*j)
		tracer(marker+dir*9.,marker+dir*22.,col)
		var u=Vector2.from_angle(PI*.5*j-.23)
		g.draw_line(dest+u*(radius+1.),dest+u*(radius+7.),GHOST,2.,true)
	var tip=dest+Vector2(.0,radius+3.)
	edge(tip.x-41,tip.y-16,82,31,8,VELVET,BRONZE)
	center("× %.2f"%zoom,tip.x-41,tip.y+6,82,16,SNOW,"mono")

func put_pins(b,dots):
	var v=b.scope
	var ready=v.anchor!=-1
	var now=clock()
	var active=drag_id.begins_with("lc:pin:") and motion_drag
	if ready or active:
		var a=v.anchor if ready else int(drag_id.get_slice(":",2))
		var guide=cursor if active or not g.keyboard else dots[1-a]
		if guide.distance_to(dots[a])>8.:
			var dir=(guide-dots[a]).normalized()
			var over_dot=guide.distance_to(dots[1-a])<49.
			var stop=dots[1-a] if over_dot else guide
			var c=LIT if over_dot else fade(PAPER,.74)
			tracer(dots[a]+dir*13.,stop-dir*9.,c)
			circle(stop.x,stop.y,8.,c,1.5)
	for i in 2:
		var p=dots[i]
		var hot=hit("lc:pin:"+str(i),p.x-40.,p.y-41.,80.,82.)
		var used=v.anchor==i
		var c=LIT if used or hot else SUN
		var alpha=.95 if hot or ready or g.hint_depth>0 else (.72 if g.cfg.help else .33)
		var r=22.+(2.5*sin(now*3.) if not used and not hot else .0)
		for j in 2:
			var t=-.57+j*PI
			g.draw_arc(p,r,t,t+1.14,14,fade(BACK,alpha),4.6,true)
			g.draw_arc(p,r,t,t+1.14,14,fade(c,alpha),2.,true)
		if used:circle(p.x,p.y,14.,MINT,1.5)

func twin_witness(b):
	if not b.scope.open:
		put_pins(b,PIN)
		return
	# The two inserts belong to a separate rigid witness, not the paper,
	# so a creased paper edge can never turn into a scale.
	var y=697.
	var a=PIN[0].x
	var z=PIN[1].x
	if b.step==1:y=677.
	for p in PIN:tracer(p+Vector2(0,16),Vector2(p.x,y+4.),LIT)
	tracer(Vector2(a,y),Vector2(z,y),LIT)
	for u in [-1.,1.]:
		var x=a if u>0 else z
		poly([Vector2(x,y),Vector2(x+u*9.,y-4.),Vector2(x+u*9.,y+4.)],LIT)
	edge(a+19,y-17,92,33,8,fade(BACK,.96))
	center("20 mm",a+19,y+6,92,18,LIT,"mono")

func finder(b):
	var r=FRAME
	r.position.x+=shift_px
	var x=r.position.x
	var y=r.position.y
	var end=r.end
	var inside=x<=230. and end.x>=1369. and y<=336. and end.y>=665.
	var col=LIT if inside else SUN
	var dim=fade(BACK,.61)
	rect(.0,86.,W,y-86.,dim)
	rect(0.,y,x,r.size.y,dim)
	rect(end.x,y,W-end.x,r.size.y,dim)
	rect(0.,end.y,W,799.-end.y,dim)
	frame(x,y,r.size.x,r.size.y,fade(col,.71),1.7)
	corner(x-2.,y-2.,r.size.x+4.,r.size.y+4.,col,28.,3.)
	hit("lc:crop",38.,257.,1524.,433.)
	var mid=r.get_center()
	for u in [-1.,1.]:
		var pos=Vector2(mid.x+u*r.size.x*.5,mid.y)
		edge(pos.x-13.,pos.y-38.,26.,76.,9.,VELVET,col)
		for m in [-1,0,1]:ln(pos.x-6,pos.y+m*6.,pos.x+6.,pos.y+m*6.,col,1.4)
	var p=Vector2(800.,741.)
	var head="封签两端完整" if inside else ("缺少左端" if x>230. else "缺少右端")
	edge(mid.x-123.,y-50.,246.,39.,9.,fade(BACK,.91))
	center(head,mid.x-123.,y-24.,246.,19,col,"bold")
	var act=hit("lc:take",747.,695.,106.,93.)
	disc(p.x,p.y,45.,BACK)
	circle(p.x,p.y,42.,PAPER,2.)
	disc(p.x,p.y,33.,LIT if act else PULP)
	for i in 6:
		var p0=p+Vector2.from_angle(i*PI/3.)*21.
		var p1=p+Vector2.from_angle((i+1)*PI/3.)*11.
		g.draw_line(p0,p1,VELVET,2.3,true)
	circle(p.x,p.y,10.,VELVET,2.5)
	tag("lc:left","‹   左移",553,715,134,53,false,19)
	tag("lc:right","右移   ›",910,715,133,53,false,19)
	txt("快门",1081.,748.,18,PAPER,"bold")

func shoe_light(b):
	var v=b.scope
	if not v.open:
		rect(0,86,W,672,fade(Color("0b0e27"),.28))
		var t=.0
		if drag_id=="lc:light":t=clampf((cursor.x-origin.x)/251.,.0,1.)
		var x=216.+t*251.
		var y=663.
		edge(128,y-12.,351.,24.,10.,VELVET,BRONZE)
		for m in 3:arrow(289.+m*56,y,fade(PALE,.73),.77)
		var hot=hit("lc:light",144.,y-72.,168.,145.)
		disc(x,y,58.,BACK)
		circle(x,y,54.,LIT if hot else HONEY,2.)
		var oz=Vector2(x,y)
		var crescent=PackedVector2Array()
		for i in 23:crescent.append(oz+Vector2.from_angle(-2.15+i*.184)*43.)
		for i in 23:crescent.append(oz+Vector2(-19.,0.)+Vector2.from_angle(1.65-i*.15)*35.)
		poly(crescent,Color("ffbf64") if not hot else PULP)
		outline(crescent,BRONZE)
		disc(x-19,y,7,LIT)
		if t>.03:stripe=Vector2(261.+t*912.,445.)
		else:return
	var bx=stripe.x
	var top=Vector2(bx-171.,92.)
	var base=Vector2(bx+103.,740.)
	var delta=Vector2(67.,.0)
	for i in 3:
		var wd=delta*float(3-i)
		poly([top-wd,top+wd,base+wd,base-wd],fade(HONEY,.035+.011*i))
	# Highlight the physical edges that cast shadows. The light is
	# inspection feedback, not a reconstruction of missing material.
	var a=1.-smoothstep(90.,275.,absf(bx-1343.))
	if a>.0:
		path([Vector2(1274,694),Vector2(1304,672),Vector2(1347,651),Vector2(1408,621),Vector2(1479,589)],fade(SNOW,.33*a),2.2)
	var shine=1.-smoothstep(12.,96.,absf(bx-1114.))
	if shine>.0:g.draw_arc(Vector2(1116,354),20.,-2.67,-.93,20,fade(SNOW,.87*shine),2.,true)

func chip(b,n,pt,selected=false):
	var radius=63. if selected else 52.
	var dark=fade(BACK,.79)
	var tone=LIT if selected else HONEY
	disc(pt.x+3,pt.y+7,radius+6,dark)
	disc(pt.x,pt.y,radius+3,VELVET)
	window_image(entry.art,target(n),pt,radius,2.15 if n==1 else .91)
	circle(pt.x,pt.y,radius,tone,2.)
	g.draw_arc(pt,radius+5,-.18,.78,24,tone,2.4,true)
	var y=pt.y+radius-2.
	edge(pt.x-61.,y,122.,34.,7.,fade(BACK,.94))
	center("外缘" if n==0 else "跟钉旁",pt.x-61.,y+23,122.,17,tone,"bold")

func pack(b):
	var v=b.scope
	var x=SLEEVE.position.x
	var y=SLEEVE.position.y
	var w=SLEEVE.size.x
	var h=SLEEVE.size.y
	var success=b.step==2
	var selected=pick if motion_drag else v.picked
	var on=hit("lc:bag",x,y,w,h,not success)
	edge(x-5,y+7,w+12,h+10,28.,fade(BACK,.68))
	edge(x,y,w,h,27.,fade(VELVET,.92),BRONZE)
	glass(x+14.,y+14.,w-28.,h-28.,fade(Color("415575"),.31))
	var title="另封送检" if not success else "另封送检   /   已标注"
	txt(title,x+44,y+70,28,SNOW,"heading")
	txt("B–114     /     右靴",x+45,y+101,17,PALE,"bold")
	var p=SLEEVE.get_center()+Vector2(.0,4.)
	if success:chip(b,1,p,true)
	else:
		var shade=LIT if on or selected!=-1 else BRONZE
		for i in range(12):
			var a=-.13+i*PI/6.
			g.draw_arc(p,82.,a,a+.27,12,shade,2.1,true)
		optic_mark(p,15.,shade)
	# Distinctive folded lip over a transparent film pocket.
	poly([Vector2(x+17,y+h-113),Vector2(x+98,y+h-75),Vector2(x+w-77,y+h-118),Vector2(x+w-17,y+h-108),Vector2(x+w-17,y+h-32),Vector2(x+w-34,y+h-17),Vector2(x+35,y+h-17),Vector2(x+17,y+h-34)],fade(FOIL,.22))
	path([Vector2(x+17,y+h-113),Vector2(x+98,y+h-75),Vector2(x+w-77,y+h-118),Vector2(x+w-17,y+h-108)],FOIL,2.)
	center("仅标送检范围   ·   原物留在罩内",x+18.,y+h-39.,w-36.,18,PAPER,"bold")
	for n in 2:
		if success and n==1:continue
		var spot=target(n)
		var cl=spot+Vector2(-237.,-41. if n==1 else 6.)
		var focus=hit("lc:lift:"+str(n),cl.x-73.,cl.y-70.,147.,167.,not success)
		var hold=hit("lc:lift:"+str(n),spot.x-75.,spot.y-51.,152.,108.,not success)
		tracer(spot,cl,LIT if selected==n else BRONZE)
		optic_mark(spot,10.,MINT,true)
		if motion_drag and pick==n:continue
		chip(b,n,cl,focus or hold or selected==n)
	if motion_drag and pick!=-1:chip(b,pick,cursor.clamp(Vector2(91.,155.),Vector2(1518.,680.)),true)
	if success:
		var circle_pt=target(1)
		circle(circle_pt.x,circle_pt.y,55.,MINT,2.2)
		g.draw_arc(circle_pt,60.,-.78,.45,25,SNOW,2.,true)

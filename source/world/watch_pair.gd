extends "res://world/binder.gd"
# The fan tips trap two angular shadows when the house spring strikes.
# Read the span of a shadow, never the absolute time on the other watch.
const HONEY=Color("fbcc83")
const BRASS=Color("96613b")
const CLOTH=Color("1c1a3b")
const DAY=Color("ffeacf")
const NIGHT=Color("263051")
const EYE=Color("75e6f7")
const AUBURN=Color("a64428")
const LEAF=Color("1b4860")
const HUB=Vector2(434.,750.)
const Z=.316
const CENTERS=[Vector2(418.,373.),Vector2(1170.,373.)]
const STEP=.148
const RADIUS=247.
const PITCH=113.
const ZERO=477.
const RULE=Vector2(ZERO+PITCH*3.,511.)
const BORDERS=[Color("166968"),Color("bf5036")]
var movement
func _init(game):
	super(game)
	movement=preload("res://world/chronometer.gd").new(game)

func mark(i,n):
	return CENTERS[i]+Vector2.from_angle(PI*.5+(6.-n)*STEP)*RADIUS
func reading(q,i,second):
	# Read windows extend half a division on the house instrument, one
	# division on the wrist. Do not round them to the apparent centre.
	var root=6 if second else 4
	return root+(q.offset+(1 if second else -1) if i==1 else 0)
func trace_matches(i,p):
	var q=g.s.examine
	return mark(i,reading(q,i,q.swapped)).distance_to(p)<31.

func nest(p,active):
	# Two arcs meet off axis, matching the porcelain case and its lower tip.
	place(p,.0,Z)
	var pts=PackedVector2Array()
	for n in 64:
		var k=n/64.*TAU
		var dir=Vector2.from_angle(k-.71)
		var r=242.+144.*pow(absf(cos(k)),7.)
		pts.append(dir*r)
	for d in [36.,24.,15.,-2.]:
		place(p+Vector2(-1.,8. if d>30. else 1.),.0,Z*(1.+d/291.))
		poly(pts,Color("090b29") if d>30. else BRASS if d>23. else HONEY if d>10. else Color("111534"))
	outline(pts,MINT if active else Color("413b6b"),4.)
	circle(0.,0.,215.,Color("70668b"),2.5)
	for i in 9:
		var u=Vector2(-101.+23.*i,0.)
		path([u+Vector2(-28.,-11.),u+Vector2(-11.,.0),u+Vector2(-28.,11.)],fade(Color("756586"),.38),2.4)
	restore()

func watch(p,sec,sh=.0):
	place(p+Vector2(-6.,8.+sh),.0,Z)
	draw_tex("fatherdial21",-HUB.x,-HUB.y,887.,1774.,fade(Color("070a21"),.65))
	place(p,.0,Z)
	draw_tex("fatherdial21",-HUB.x,-HUB.y,887.,1774.)
	movement.train(sec)
	g.draw_arc(Vector2.ZERO,173.,-2.98,-1.65,38,fade(SNOW,.31),6.8,true)
	restore()

func mantel(p,sec):
	# The calibrated disk and two pivots sit within the artist's porcelain
	# crescent. The gold foil almost touches the bead above its stop.
	var r=.272
	place(p+Vector2(-9.,9.),.0,r)
	draw_tex("tidalclock21",-765.,-453.,1536.,1024.,fade(Color("080a28"),.66))
	place(p,.0,r)
	draw_tex("tidalclock21",-765.,-453.,1536.,1024.)
	restore()
	place(p)
	for i in 3:
		var rad=68.-i*17.
		var dt=floorf(sec*6.)/6.
		var spin=TAU*dt/[60.,3600.,43200.][i]-PI*.5
		var tone=[MINT,HONEY,PAPER][i]
		var n=12 if i>0 else 60
		var span=6. if i==0 else 8.
		g.draw_arc(Vector2.ZERO,rad,spin-TAU*.93,spin,70,fade(tone,.44),1.8,true)
		for j in n:
			var a=TAU*j/n-PI*.5
			var v=Vector2.from_angle(a)
			var point=rad+(.0 if i==0 else -6.)
			g.draw_line(v*point,v*(point+(span if j%5==0 or i!=0 else 3.)),tone,1.45,true)
		var where=Vector2.from_angle(spin)*rad
		disc(where.x,where.y,5.2,CLOTH)
		disc(where.x,where.y,3.8,tone)
		disc(where.x-.4,where.y-.55,1.6,DAY)
		var arm=Vector2.from_angle(spin).orthogonal()
		poly([where,where*.93+arm*2.7,where*.68,where*.93-arm*2.7],tone)
	peg(.0,.0,7.,BRONZE)
	restore()

func bridge(p,h,side):
	var arc=PackedVector2Array()
	for k in 49:
		var f=k/48.
		var v=p.lerp(h,f)
		v.y+=sin(PI*f)*82.
		v.x+=sin(TAU*f)*5.*side
		arc.append(v)
	path(arc,Color("371735"),19.)
	path(arc,Color("a96141"),15.)
	path(arc,Color("f5ca83"),10.)
	path(arc,Color("34305d"),6.)
	path(arc,fade(HONEY,.5),1.)
	for i in [10,34]:
		var v=arc[i]
		peg(v.x,v.y,8.,HONEY)
		for j in [-3,3]:
			var pos=arc[i+j]
			disc(pos.x,pos.y,2.4,DAY)

func leaf(p,side,u):
	var span=side*(.11+.75*u)
	var inner=PackedVector2Array()
	var outer=PackedVector2Array()
	for j in 21:
		var v=Vector2.from_angle(PI*1.5+span*j/20.)
		inner.append(v*15.)
		outer.append(v*148.)
	inner.reverse()
	var shape=outer+inner
	poly(shape,Color("343155"))
	outline(shape,BRONZE,1.9)
	for j in 6:
		var v=Vector2.from_angle(PI*1.5+span*j/6.)
		g.draw_line(v*16.,v*145.,fade(HONEY,.71),1.4,true)
	var end=outer[-1]
	path([Vector2.ZERO,end],HONEY,6.)
	peg(end.x,end.y,10.,HONEY)
	return p+end

func while_seating(m):
	# This is a short, staged interval before the first chime. Leaving a
	# puzzle open must not make either face jump back on observation.
	var q=m.record()
	var origin=73080.+(.0 if q.part=="intro" else 6. if q.phase==0 else 12.)
	return origin+(minf(m.elapsed,4.8) if g.cfg.motion else .0)

func bell_base(q,m,live,root,pocket,carried):
	var t=clampf(m.pressure,.0,1.) if m.anim=="seat" else .0
	var at=pocket
	if q.phase==0:
		at=carried.lerp(pocket,t)
		if m.held=="clock":at=carried+m.delta().clamp(Vector2(-760.,-160.),Vector2(144.,189.))
	var seating=q.phase==0 and at.distance_to(pocket)<51.
	var sec=while_seating(m)
	var house_at=root+Vector2(88.,0.)
	var fulcrum=Vector2(728.,570.)
	for j in 2:
		var h=house_at if j==0 else pocket
		bridge(fulcrum,h,2.*j-1.)
	mantel(house_at,sec)
	nest(pocket,seating)
	if q.phase==0 and live:
		g.gauge.grip.badge(house_at+Vector2(0.,198.),"窗台钟",PALE,20)
		if at.distance_to(pocket)>152.:
			g.gauge.grip.badge(pocket+Vector2(0.,153.),"偏翼绒窝",MINT,19)
			g.draw_dashed_line(pocket+Vector2(134.,-33.),at+Vector2(-102.,-33.),fade(SNOW,.59),1.5,7.,false,true)
	watch(at,sec+q.offset*.06,12. if q.phase==0 else .0)
	if q.phase==0 and live:
		var hot=hit("hf:clock",at.x-114.,at.y-105.,228.,210.)
		hit("hf:clock",at.x-37.,at.y-207.,74.,488.)
		if hot or m.held=="clock":dot(at+Vector2(80.,-67.),seating)
	place(fulcrum)
	for i in 2:
		var key="hf:fan"+str(i)
		var open_=q.marks&(1<<i)
		var u=1. if open_ else m.pressure if "hf:"+m.anim==key or "hf:"+m.held==key else .0
		var tip=leaf(fulcrum,2.*i-1.,u)
		if live and q.phase==1 and not open_:
			var sign_=i*2.-1.
			var hot=hit(key,tip.x+22.*sign_-35.,tip.y-41.,70.,85.)
			arrow(tip.x-fulcrum.x+38.*sign_,tip.y-fulcrum.y,MINT if hot else PAPER,1.15,i==0)
	peg(0.,0.,19.,HONEY)
	restore()
	if live and q.phase==1:
		g.gauge.grip.badge(fulcrum+Vector2(.0,78.),"朝两侧拨开",MINT,20)

func dot(p,done):
	optic_mark(p,12.,MINT if done else SUN,done)

func observation(i,m,q,live):
	var ct=CENTERS[i]
	var num=reading(q,i,q.swapped)
	var span=1. if i==1 else .5
	var angle_=PI*.5+(6.-num)*STEP
	var stamped=(q.second if q.swapped else q.first)&(1<<i)
	var key="hf:trace"+str(i)
	var tone=EYE if i==0 else HONEY
	var pos=mark(i,num)
	var sec=73080.+(23. if q.swapped else 17.)
	if i==0:mantel(ct,sec)
	else:watch(ct,sec+q.offset*.06)
	# Both hinged faces lie over their respective straps.
	var shape=PackedVector2Array()
	for k in 60:
		var a=PI*.5+(k/59.-.5)*STEP*13.4
		shape.append(ct+Vector2.from_angle(a)*282.)
	for k in 60:
		var a=PI*.5+(.5-k/59.)*STEP*13.4
		shape.append(ct+Vector2.from_angle(a)*126.)
	poly(shape,Color("141b36"))
	outline(shape,BRASS,6.)
	outline(shape,HONEY,2.2)
	for j in 25:
		var ray=(mark(i,j*.5)-ct).normalized()
		g.draw_line(ct+ray*131.,ct+ray*219.,fade(tone,.21 if j%2==0 else .072),1.25,true)
	for arc in [[133.,2.,HONEY],[136.,1.,BRASS],[175.,1.,fade(tone,.22)],[211.,1.8,BRASS],[216.,.85,HONEY]]:
		g.draw_arc(ct,arc[0],.59,PI-.59,54,arc[2],arc[1],true)
	var fan_ink=[fade(tone,.19),fade(tone,.085)]
	for j in 4:
		var l=PI*.5+(-5.6+j*3.)*STEP
		var a=l+STEP*1.3
		var u=Vector2.from_angle(l)
		var v=Vector2.from_angle(a)
		poly([ct+u*138.,ct+v*138.,ct+v.rotated(.08)*209.,ct+u.rotated(.05)*209.],fan_ink[j%2])
	for k in [-1.,1.]:
		var arm=Vector2.from_angle(PI*.5+k*STEP*6.60)
		for index in [140.,205.,264.]:
			var pos_=ct+arm*index
			peg(pos_.x,pos_.y,4.,HONEY)
	g.draw_arc(ct,276.,.596,PI-.596,64,HONEY,2.3,true)
	g.draw_arc(ct,223.,.616,PI-.616,64,Color("6d576c"),2.,true)
	g.draw_arc(ct,242.,angle_-span*STEP,angle_+span*STEP,32,fade(tone,.45 if stamped else .23),37.,true)
	for n in 25:
		var r=mark(i,.5*n)-ct
		var v=r.normalized()
		g.draw_line(ct+r-v*14.,ct+r+v*(7. if n%2==0 else -4.),tone if n%2==0 else DIM,2. if n%2==0 else 1.3,true)
		if n%2==0:
			var at=ct+v*265.
			center(str(n/2),at.x-14.,at.y+6.,28.,16,tone if n/2==num else PALE,"mono")
	var v=(pos-ct).normalized()
	var tangent=v.orthogonal()
	poly([ct+v*76.-tangent*8.,ct+v*76.+tangent*8.,pos],fade(BACK,.91))
	poly([ct+v*80.-tangent*3.,ct+v*80.+tangent*3.,pos],DAY)
	var observer=("纪行舟" if i==0 else "白序") if not q.swapped else ("白序" if i==0 else "纪行舟")
	var name=observer+"   /   "+("窗台钟" if i==0 else "父表")
	g.gauge.grip.badge(Vector2(ct.x-156.,ct.y-164.),name,tone,20)
	if not live:return
	if not stamped:
		var hot=hit(key,pos.x-25.,pos.y-24.,50.,48.)
		if hot or m.held==key:circle(pos.x,pos.y,25.,tone,2.)
		if m.held==key:dot(m.cursor,trace_matches(i,m.cursor))
	else:
		dia(pos.x,pos.y,5.,DAY)
		var label="%.1f   —   %.1f  格"%[num-span,num+span]
		g.gauge.grip.badge(ct+Vector2(.0,330.),label,tone,22)

func ruled_strip(q,i,m,live):
	var second=i==1
	var yy=339.+i*172.
	var shift=m.paper_offset() if second else .0
	var from=ZERO+shift*PITCH
	var x=from-302.
	var tone=BORDERS[i]
	var base_=reading(q,0,second)
	var other=reading(q,1,second)
	var value=other-base_
	var left=from+PITCH*(value-1.5)
	var ink_x=from+PITCH*value
	shim(x,yy-100.,1175.,151.,PULP)
	rect(x+3.,yy-71.,7.,90.,tone)
	txt("换座后" if second else "第一声",x+35.,yy-53.,22,tone,"heading")
	txt("%.1f – %.1f"%[base_-.5,base_+.5],x+35.,yy-15.,18,NIB,"mono")
	txt("%.1f – %.1f"%[other-1.,other+1.],x+35.,yy+15.,18,NIB,"mono")
	ln(x+174.,yy-65.,x+174.,yy+19.,EMBOSS,1.3)
	txt("格差",x+199.,yy+6.,17,INK2,"bold")
	rect(left,yy-35.,PITCH*3.,53.,fade(tone,.28))
	rect(left,yy+14.,PITCH*3.,4.,tone)
	ln(left,yy-39.,left,yy+19.,tone,2.6)
	ln(left+PITCH*3.,yy-39.,left+PITCH*3.,yy+19.,tone,2.6)
	for n in 15:
		var px=from+PITCH*.5*n
		ln(px,yy-35.,px,yy-(14. if n%2==0 else 25.),tone if n%2==0 else INK2,2.)
		if n%2==0:center(str(n/2),px-15.,yy+8.,30.,18,NIB,"mono")
	dia(ink_x,yy-46.,5.5,tone)
	var p=Vector2(from,yy-59.)
	ln(p.x,p.y-34.,p.x,p.y+28.,tone,1.7)
	poly([p-Vector2(10.,22.),p+Vector2(10.,-22.),p+Vector2(.0,-10.)],tone)
	if live and second and q.slide!=0:
		var hot=hit("hf:rule",x,yy-94.,1168.,143.)
		arrow(x+219.,yy-52.,tone,1.4,q.slide>0)
		if hot:ln(x+19.,yy+39.,x+1154.,yy+39.,tone,2.7)

func common(m,q,live):
	gradient(35.,128.,1530.,110.,fade(BACK,.0),fade(BACK,.69))
	center("父表比窗台钟多走了几格？",250.,170.,1100.,26,DAY,"heading")
	center("读条左侧先记窗台钟，后记父表。色带保留了两端的误差。",190.,208.,1220.,18,PALE)
	for i in 2:ruled_strip(q,i,m,live)
	if not live:return
	if q.slide!=0:
		var align_=ZERO+PITCH*m.paper_offset()
		g.draw_dashed_line(Vector2(ZERO,295.),Vector2(ZERO,565.),fade(LEAF,.68),2.,9.,false,true)
		ln(align_,570.,align_,586.,SUN,2.2)
		center("拖动下方读条，让两道零位重合。也可以点下方读条移一格。",252.,662.,1096.,22,MINT,"bold")
	else:
		for n in 8:
			var x=ZERO+PITCH*n
			var id="hf:common" if n==q.offset else "hf:pick_"+str(n)
			var hot=hit(id,x-PITCH*.5,243.,PITCH,435.)
			var tone=SUN if hot else PALE
			if hot:
				rect(x-PITCH*.5,244.,PITCH,320.,fade(HONEY,.18))
				for side in [-1,1]:
					var dx=x+side*PITCH*.5
					ln(dx,244.,dx,593.,DAY,2.)
				center("%+.1f  至  %+.1f  格"%[n-.5,n+.5],x-140.,685.,280.,19,DAY,"bold")
			ln(x,581.,x,606.,tone,1.8)
			center(str(n),x-45.,639.,90.,22,tone,"mono")

func scene(m,q,live,root,pocket,carried):
	if q.part=="finish" and g.s.line in [1,2]:
		env("nocturnetable21")
		mantel(root+Vector2(88.,0.),while_seating(m))
		nest(pocket,true)
		watch(pocket,73102.+(m.elapsed if g.cfg.motion else 0.),0.)
		return
	if q.part=="finish" and g.s.line==3:
		at_wrist(Rect2(0.,0.,W,H),m.elapsed)
		return
	env("nocturnetable21")
	if q.part=="intro" and g.s.line<=2:
		mantel(root+Vector2(88.,0.),while_seating(m))
		nest(pocket,false)
		return
	if q.phase<2:bell_base(q,m,live,root,pocket,carried)
	elif q.phase<4:
		for i in 2:observation(i,m,q,live)
		if live and q.phase==3 and not q.swapped:
			pill("hf:swap","换座再读",677.,341.,213.,66.,true,true,21)
			pill("hf:one","只留一行",677.,423.,213.,54.)
		else:
			center("第二声" if q.swapped else "第一声",677.,388.,213.,26,HONEY,"heading")
			center("簧片停在这一格",662.,427.,243.,18,PALE)
			center("只看扇叶的刻度",662.,459.,243.,17,PALE)
			center("一格不等于一秒",662.,485.,243.,17,PALE)
	else:common(m,q,live)

# In the shoulder shot the crystal is seen obliquely. Keep the right wrist,
# brass bezel and leather holes of this pose; project the same three rings
# used on the velvet rest through the mouth of the oval bezel.
func at_wrist(area:Rect2,elapsed=.0,zoom=1.,bias=Vector2(.5,.5),album=false):
	var tex=g.tex("rightbrace21")
	if not tex:return
	var size=tex.get_size()
	var mul=maxf(area.size.x/size.x,area.size.y/size.y)*zoom
	var base=area.position+(area.size-size*mul)*bias
	var p=base+Vector2(1283.,542.)*mul
	photo("rightbrace21",area,Color.WHITE,zoom,bias)
	if area.size==Vector2(W,H) and g.cfg.motion:
		var scene=Rect2(base,size*mul)
		g.stage.layer.wavelets(scene,elapsed,Vector2(.496,.374),Vector2(.147,.092),Color("ffc082"),31)
		g.stage.layer.passing(scene,elapsed,.493,.35,.64,Color("fff2c7"),12.,1.4)
		g.stage.steam(base+Vector2(365.,853.)*mul)
		g.stage.steam(base+Vector2(1280.,857.)*mul)
	if not area.grow(-23.*mul).has_point(p):return
	var t=elapsed if g.cfg.motion else .0
	g.draw_set_transform(p,-.231,Vector2(.122,.054)*mul)
	movement.train(73105.+t)
	g.draw_arc(Vector2.ZERO,175.,-2.79,-1.79,22,fade(SNOW,.51),6.,true)
	restore()

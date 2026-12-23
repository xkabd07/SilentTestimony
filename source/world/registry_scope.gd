extends "res://world/binder.gd"
# The middle fold is a real hinge. Vertices from the two transparent optical
# foils are projected onto the bowed supports, with a cast shadow on the cloth.
# Only the projected type travels inside the lower guide when the axle turns.
const C=Vector2(800.,419.)
const SPAN=675.
const AXIS=[Vector2(126.,418.),Vector2(1468.,422.)]
const SKY=Color("abe1ff")
const GOLD=Color("ffcb8e")
const LIVE=Color("81f5b2")
const OLD=Color("c3c8d6")
const ROW_COLOR=[SKY,GOLD]
const FIELDS=[430.,554.,800.,1042.,1185.]
const WIDTHS=[115.,104.,312.,112.,167.]
const CUE=["姓名","身份","锚编号   /   登记用","最近活动","受理处"]
const PRESS=[Vector2(1082.,307.),Vector2(531.,509.)]
const ENTRY=["望津锚检站","第三殡仪馆"]
const REASON=["进港","身份核验"]
const LEDGER_X=[357.,579.,771.,1001.,1226.]
var pieces={}

func axis_y(i,x):
	var u=(x-C.x)/SPAN
	return C.y+(1. if i else -1.)*(15.+97.*(1.-u*u))

func leaf_point(i,u,v,angle,rotates):
	# u is the signed distance to the fold. A top leaf swings from the
	# right side, a bottom leaf from the left. The spine itself never slides.
	var x=u*SPAN
	var y=axis_y(i,C.x+x)-C.y+v*.648
	var z=.0
	if rotates:
		z=absf(x)*sin(angle)
		x*=cos(angle)
		y-=z*.232
	var lens=3840./(3840.-z)
	return C+Vector2(x,y)*lens

func foil(i,free,u):
	var side=1. if not i else -1.
	var theta=3.074*(1.-smoothstep(.0,1.,u)) if free else .0
	var key=i*2+int(free)
	if pieces.has(key) and is_equal_approx(pieces[key][0],theta):return pieces[key][1]
	var vertices=PackedVector3Array()
	var uv=PackedVector2Array()
	var idx=PackedInt32Array()
	var count=34
	for j in range(count+1):
		var v=float(j)/count*side*(-1. if free else 1.)
		for k in 2:
			var r=(2.*k-1.)*164.
			var q=leaf_point(i,v,r,theta,free)
			vertices.append(Vector3(q.x,q.y,.0))
			uv.append(Vector2((836.+v*735.)/1672.,((676. if i else 278.)+r)/941.))
		if j<count:
			var n=j*2
			idx.append_array(PackedInt32Array([n,n+1,n+2,n+2,n+1,n+3]))
	var a=[]
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX]=vertices
	a[Mesh.ARRAY_TEX_UV]=uv
	a[Mesh.ARRAY_INDEX]=idx
	var mesh=ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a)
	pieces[key]=[theta,mesh]
	return mesh

func material(i,u,t,interactive):
	var tx=g.tex("opalfilm22")
	if not tx:return
	for free in [false,true]:
		var mesh=foil(i,free,u)
		var sweep=sin((1.-u)*PI)
		var shift=Vector2(1.,7.)+Vector2(6.,39.)*(sweep if free else .0)
		g.draw_mesh(mesh,tx,Transform2D(.0,shift),Color(.028,.042,.123,.64 if u==1. or not free else .34))
	for free in [false,true]:
		var mesh=foil(i,free,u)
		var light=clampf(.841+.18*u+.273*sin(PI*u),.8,1.17) if free else 1.
		g.draw_mesh(mesh,tx,Transform2D.IDENTITY,Color(light,light,light,1.))
	var y=axis_y(i,C.x)
	if u<.991:
		ln(801.,y-91.,801.,y+90.,fade(ROW_COLOR[i],.66*(1.-u)),2.8)
		ln(804.,y-90.,804.,y+87.,fade(PAPER,.71*(1.-u)),1.1)
	if u<.14 and interactive:
		var id="op:unfold:"+str(i)
		var point=PRESS[i]
		var hot=hit(id,816. if not i else 184.,211. if not i else 437.,600.,188.)
		var col=SUN if hot else ROW_COLOR[i]
		var direction=1. if not i else -1.
		var k=6.*sin(3.2*t+i) if g.cfg.motion else .0
		var start=point+Vector2(-179.*direction,2.)
		arrow(start.x-direction*k,start.y,col,1.26,i==0)
		ln(start.x-direction*k,start.y,start.x+45.*direction,start.y,fade(col,.51),1.61)
		var gate=Vector2(148. if not i else 1448.,400. if not i else 440.)
		var cap=Vector2(1.,.05) if not i else Vector2(-1.,-.05)
		var mark=gate+cap*26.
		g.draw_arc(gate,25.+k*.331,.0,TAU,54,fade(col,.95 if hot else .56),2.,true)
		dia(mark.x,mark.y,4.,col)
		center(ENTRY[i],point.x-119.,point.y+5.,238.,26,col,"heading")
		center(REASON[i]+"  ·  10.06",point.x-118.,point.y+39.,236.,18,PAPER,"bold")
	if u>.96 and t>0.:
		# A moving sliver of borrowed kitchen light, confined to the rim.
		var xf=fposmod(t*.097+i*.331,1.)
		var xx=C.x+(xf-.5)*966.
		var d=(xx-C.x)/SPAN
		var base=axis_y(i,xx)+(1. if i else -1.)*(90.-91.*d*d)
		var p=Vector2(xx,base)
		var tangent=Vector2(1.,(-1. if i else 1.)*366.*d/SPAN)
		var bright=pow(sin(PI*xf),2.)
		for k in 4:
			var h=48.-k*12.
			path([p-tangent*h,p+tangent*h],fade(ROW_COLOR[i],bright*.13),6.-k*1.44)
		disc(p.x,p.y,1.74,fade(PAPER,bright*.74))

func field_position(i,j,off=.0):
	var x=FIELDS[j]+(off if i else .0)
	return Vector2(x,axis_y(i,x))

func field_id(j):
	return "op:sample:"+str(j)

func writing(i,z,off,permit,read=false,selection=-1,flash=-1,brilliance=0.,fadein=1.):
	var tone=ROW_COLOR[i]
	for j in 5:
		var n=5*i+j
		var p=field_position(i,j,off)
		var x=p.x
		var y=p.y
		var w=WIDTHS[j]
		var id=("op:read:"+str(n)) if read else field_id(n)
		var hot=hit(id,x-w*.5,y-40.,w,86.,permit)
		var chosen=z.first==n or selection==n
		var hilite=chosen or hot
		var border=SUN if hilite else MINT if z.pair and j==2 else tone
		if flash!=-1 and n%5==flash%5:border=border.lerp(RED,brilliance)
		var iv=1. if hilite else .9
		var word=["陆原","在册","W-7-0311-442","10.06",ENTRY[i]][j]
		var memo=["男 · 55 岁",CUE[j],CUE[j],"港历",REASON[i]][j]
		var style="mono" if j in [2,3] else "heading"
		var sz=[27,26,33,24,22][j]
		var lower=23. if j!=2 else 26.
		var color=LIVE if j==1 else LIT if j==2 and z.pair else PAPER
		center(memo,x-w*.5,y-12.,w,17,fade(border,fadein*iv),"bold")
		center(word,x-w*.5,y+lower,w,sz,fade(color,fadein),style)
		if j==1:disc(x-39.,y+13.,3.3,fade(LIVE,fadein))
		if hilite or flash!=-1 and n%5==flash%5 or z.pair and j==2:
			var span=measure(word,sz,style)*.5+5.
			ln(x-span,y+33.,x+span,y+33.,fade(border,.79*fadein),1.8)
			dia(x-span-6.,y+33.,3.7,fade(border,fadein),chosen or z.pair)
		elif permit:ln(x-12.,y+34.,x+12.,y+34.,fade(tone,.72*fadein),1.25)

func ticks_at(i,off,matched,bright):
	var strange=[8,4,7,10,4,4,11,8,9,3,6,4,7,11,3,7,11,10,6,6,3,8,4,10,9,3,4]
	for n in strange.size():
		var x=off+800.+(n-13)*10.4
		var d=1. if i else -1.
		var outer=19.+.00042*(x-800.)*(x-800.)
		var size=7.+strange[n]*1.61
		var a=C.y+d*(.0 if matched else 7.)
		var c=MINT if matched else ROW_COLOR[i]
		var alpha=bright*(.57 if not matched else .43+.36*strange[n]/11.)
		ln(x,a,x,C.y+d*(outer+size),fade(c,alpha),3.4 if n%3==1 else 1.7)
		if n in [0,13,26]:
			dia(x,C.y+d*(outer+size+7.),3.1,fade(c,bright))
	if matched and not i:
		ln(646.,C.y,954.,C.y,fade(MINT,.81*bright),1.42)
		dia(800.,C.y,6.,fade(SNOW,bright))

func connector(index):
	var p=field_position(index/5,index%5)
	p.y+=-46. if index>=5 else 46.
	return p

func crossing(at,pos,c):
	var dx=pos.x-at.x
	var line=PackedVector2Array()
	for k in range(25):
		var v=k/24.
		line.append(Vector2(at.x+dx*smoothstep(.0,1.,v),lerpf(at.y,pos.y,v)))
	path(line,fade(BACK,.84),6.9)
	path(line,c,2.1)
	disc(at.x,at.y,5.4,c)
	circle(pos.x,pos.y,5.8,c,2.)

func thread_scene(d,b):
	var z=b.film22
	var u=smoothstep(.0,1.,d.link)
	if z.pair:
		var start=connector(2)
		var stop=connector(7)
		var tail=stop.lerp(start,1.-u)
		crossing(start,tail,LIT)
		for j in 2:
			var x=784.+j*32.
			ln(x,start.y,x,tail.y,fade(SKY,.36),1.1)
		if u>.9:
			var k=sin(clock()*3.)*2.
			dia(800.,419.,11.+k,fade(BACK,.95))
			dia(800.,419.,7.+k,LIT,false)
			dia(800.,419.,3.,LIT)
	elif b.turn:
		var stop=-1
		for j in 10:
			if over(field_id(j)):stop=j
		if d.held.begins_with("op:sample:") and d.crossed:
			var a=int(d.held.get_slice(":",2))
			crossing(connector(a),connector(stop) if stop>=0 and a!=stop else d.here,SUN)
		elif z.first>=0:
			var from=connector(int(z.first))
			if stop>=0 and ((stop<5)!=(z.first<5)):crossing(from,connector(stop),SUN)
			else:
				circle(from.x,from.y,6.6,SUN,2.)
				arrow(from.x+24.,from.y,SUN,.8,true)
		if d.last_error>=0 and d.crossfade>.0:
			var j=d.last_error%5
			crossing(connector(j),connector(5+j),fade(RED,d.crossfade))

func hinge(i,b):
	var p=AXIS[i]
	var z=b.film22
	var s=1. if i else -1.
	var color=GOLD
	if z.pins.size()<2:return
	var id="op:right" if i else "op:left"
	if not b.turn:
		var hot=hit(id,p.x-64.,p.y-78.,128.,156.,b.offset*s<2.0)
		if hot or over("op:slide"):circle(p.x,p.y,43.,GOLD,2.2)
		var pointer=Vector2.from_angle(b.offset*.45-PI*.5)
		path([p+pointer*15.,p+pointer*26.],INK,2.7)
		arrow(p.x,p.y,INK,1.09,not i)
		if b.offset!=0:
			g.draw_arc(p,51.,-.74*PI,.74*PI,54,fade(color,.71 if hot else .35),1.56,true)
	elif z.pair:
		var chosen=z.filing==1 and i==0
		var mark=1-i
		var label="待复核" if not i else "已办结"
		var box=p+Vector2(-s*98.,139.)
		id="op:file:"+str(mark)
		if z.filing!=1:
			var hot=hit(id,62. if not i else 1293.,358.,245.,274.)
			color=SUN if hot else RED if z.filing==0 and mark==0 else PAPER
			ln(p.x,p.y+48.,box.x,box.y-42.,fade(color,.7),1.5)
			circle(p.x,p.y,45.,fade(color,.76),1.93)
			var u=p+Vector2(0.,48.)
			if hot:dia(u.x,u.y,5.6,SUN)
			center(label,box.x-90.,box.y+8.,180.,25,color,"heading")
			center("归入此侧",box.x-82.,box.y+40.,164.,17,fade(color,.85))
		if z.filing!=1 or chosen:
			var c=INK if not chosen else SEA
			g.draw_arc(p,16.,-.36*PI,(1.21 if not i else 1.64)*PI,45,c,2.62,true)
			if i:path([p+Vector2(-7.,0.),p+Vector2(-2.,6.),p+Vector2(11.,-7.)],c,2.45)
			else:
				dia(p.x,p.y,4.,c)
				if chosen:
					circle(p.x,p.y,42.,MINT,2.22)

func note_text(d,b):
	var z=b.film22
	var t=clock()
	var fold=smoothstep(.0,1.,d.peel)
	if b.offset!=0 or z.pins.size()<2:return
	if not b.turn:
		var hot=hit("op:corner",1298.,347.,230.,194.)
		var q=Vector2(1424.,417.)+Vector2(-296.,120.)*fold
		var a=Vector2(1378.,448.)
		var c=Vector2(1421.,455.)
		if fold<.044 and g.cfg.motion:q+=Vector2(-5.,1.)*sin(t*4.)
		if absf((a-q).cross(c-q))>1.:
			poly([a,c,q],Color("e4e9ee") if hot else Color("8d9eb3"))
			path([a,q,c],PAPER,1.72)
		if fold<.24:
			path([Vector2(1286.,612.),Vector2(1345.,612.),Vector2(1402.,468.)],fade(PAPER,.84),1.62)
			dia(1402.,468.,4.,SUN)
			right("灰角   ·   揭开",993.,620.,274.,21,SUN if hot else PAPER,"heading")
		if hot:circle(1419.,435.,43.,fade(SUN,.72),1.86)
	if fold<.038:return
	var mark=clampf(d.mask,0.,1.)
	var base=Vector2(800.,737.)+Vector2(293.,-101.)*(1.-fold)
	if not g.cfg.motion:base=Vector2(800.,737.)
	var under=z.pair and z.filing!=1
	var date=z.filing==1 and g.s.ev.has("writes") and z.chron!=2
	var tone=OLD
	if under:
		var hot=hit("op:class",467.,689.,666.,81.)
		if hot:tone=SNOW
		if d.held=="op:class" and d.crossed:
			tie(Vector2(800.,711.),d.here,SUN,45.)
		else:
			for side in [-1.,1.]:
				var x=base.x+374.*side
				arrow(x,base.y-7.,fade(SUN,fold),1.1,side<.0)
				ln(x+side*27.,base.y-7.,x+side*93.,base.y-7.,fade(OLD,.67*fold),1.41)
	if z.filing==1 and z.chron==0:
		# Sliding the recommendation to the pending end produces a marginal
		# thread. It must never look like an approval or an office stamp.
		var a=Vector2(124.,464.)
		var bend=Vector2(293.,736.)
		var q=Vector2(418.,736.)
		var points=PackedVector2Array([a])
		for k in range(1,29):
			var v=k/28.*mark
			points.append(a.bezier_interpolate(Vector2(129.,671.),Vector2(218.,736.),bend,v))
		if mark>.015:
			path(points,fade(MINT,mark*.91),1.82)
			disc(points[-1].x,points[-1].y,3.,MINT)
		txt("待复核",321.,745.,22,fade(MINT,mark),"bold")
		ln(416.,735.,451.,735.,fade(MINT,mark),1.67)
		if date:
			txt("对读写入",1222.,743.,19,fade(DIM,mark),"bold")
			arrow(1192.,736.,fade(SUN,mark),.87,true)
	var x=base.x-264.
	var hot=hit("op:date",x-31.,base.y-44.,165.,88.,date)
	if date:
		ln(x-8.,base.y+16.,x+68.,base.y+16.,SUN,1.74)
		if hot:dia(x+85.,base.y+1.,5.,SUN)
	txt("11836",x,base.y+7.,24,fade(SUN if hot or date else tone,fold),"mono")
	dia(x+113.,base.y-1.,3.5,fade(tone,fold))
	txt("锚编号重复，建议人工复核。",x+156.,base.y+7.,25,fade(tone,fold),"serif")
	if z.chron>0:
		dates(d,b)
	elif b.turn and not z.pair:
		ln(418.,735.,501.,735.,fade(OLD,fold*.6),1.3)
		ln(1084.,735.,1177.,735.,fade(OLD,fold*.6),1.3)

func dates(d,b):
	var v=d.trace
	var z=b.film22
	var ts=g.bench.LOGS
	# The three raised heads in the ledger are the signed entries.
	var y=156.-(1.-v)*53.
	gradient(200.,88.,1200.,83.,fade(DEEP,v*.67),fade(DEEP,.0))
	ln(265.,y,1319.,y,fade(LIT,.48*v),1.48)
	for i in 5:
		var x=LEDGER_X[i]
		var c=LIT if z.chron==2 and i==3 else GOLD if i>2 else PALE
		var hot=hit("op:time:"+str(i),x-94.,y-58.,188.,94.,v>.96 and z.chron==1)
		if hot:c=SUN
		center(ts[i],x-100.,y-16.,200.,21,fade(c,v),"mono")
		if i<3:
			circle(x,y,6.,fade(c,v),1.94)
			disc(x,y,3.,fade(c,v))
		else:dia(x,y,7.,fade(c,v),i==3 and z.chron==2)
		if hot:circle(x,y,12.,SUN,1.77)
		if i==3 and z.chron==2:
			ln(x-64.,y+14.,x+64.,y+14.,MINT,1.99)
	if z.chron==2:
		txt("先于一月九日",1164.,744.,20,MINT,"bold")
	else:
		txt("收回年表",276.,746.,19,DIM)
		arrow(382.,738.,SUN,.82)

func heading(b):
	var z=b.film22
	if z.chron>0:return
	var header="智核   /   望津身份登记摘要"
	var sub="公示层       陆原      02"
	txt(header,106.,151.,20,PALE,"heading")
	right(sub,1100.,151.,376.,20,PALE,"bold")
	if z.pins.size()<2:
		center("对折收存     ·     双片查阅",461.,743.,677.,22,PALE,"bold")
	elif b.offset!=0:
		var xi=800.+b.offset*45.
		for j in range(-2,3):
			var x=800.+j*45.
			ln(x,724.,x,742.,SUN if j==0 else DIM,1.64)
		dia(xi,733.,6.5,GOLD,true)
		center("字影",563.,740.,98.,19,DIM,"bold")
		center("左右微调",936.,740.,107.,19,DIM,"bold")
	elif not b.turn:
		center("细纹重合",550.,743.,500.,22,MINT,"bold")

func desktop():
	draw_tex("readingbow22",.0,.0,W,H)
	gradient(.0,.0,W,122.,fade(BACK,.89),fade(DEEP,.0))
	gradient(.0,757.,W,120.,fade(DEEP,.0),fade(DEEP,.88))
	rect(.0,877.,W,23.,fade(DEEP,.88))

func contact_hand(d):
	if not g.cfg.motion or d.held=="" or not d.crossed:return
	if d.held not in ["op:unfold:0","op:unfold:1","op:slide","op:corner"]:return
	var pos=d.here+Vector2(4.,7.)
	if d.held.begins_with("op:unfold:"):
		var j=int(d.held.get_slice(":",2))
		var n=leaf_point(j,.973 if j else -.973,.0,3.074*(1.-smoothstep(.0,1.,d.pull[j])),true)
		pos=pos.lerp(n,smoothstep(.21,.48,d.pull[j])*.89)
	var mirror=d.held=="op:unfold:0" or d.held=="op:slide" and pos.x<642.
	var a=(.086 if not mirror else -.086)+clampf((pos.x-d.first.x)*.00009,-.14,.14)
	for j in 2:
		var m=Vector2(-18.,19.) if not j else Vector2.ZERO
		g.draw_set_transform(pos+m,a,Vector2(-.581 if mirror else .581,.581))
		draw_tex("morninghand22",-374.,-58.,1448.,1086.,Color(.016,.024,.08,.49) if not j else Color("dfd9eb"))
	restore()

func draw_active(d,b):
	desktop()
	var z=b.film22
	var t=clock()
	for i in 2:material(i,d.pull[i],t,i not in z.pins)
	var off=b.offset*d.STEP+d.tilt
	var both=z.pins.size()==2 and minf(d.pull[0],d.pull[1])>.981
	if not b.turn and both:hit("op:slide",283.,441.,1028.,176.)
	for i in 2:
		if d.pull[i]<.86:continue
		var fadein=smoothstep(.86,.998,d.pull[i])
		writing(i,z,off,b.turn and not z.pair and d.peel>.85,false,-1,d.last_error,d.crossfade,fadein)
		if both:ticks_at(i,off if i else .0,absf(off)<2.,1.-smoothstep(.0,.8,d.peel)*.9)
		hinge(i,b)
	if both:
		note_text(d,b)
		thread_scene(d,b)
	heading(b)
	contact_hand(d)
	if g.cfg.motion and d.age<1.:
		# An iris close along the two arcs, matching the silhouette visible
		# on the tabletop. No simulated HUD glows or camera shake.
		shutter(d.age)

func shutter(t):
	var u=smoothstep(.0,.87,t)
	var tx=g.tex("lastwindow22")
	if not tx:return
	var ratio=1.1+u*.715
	var size=tx.get_size()*(H/846.)*ratio
	var center1=size*Vector2(.463,.573)
	var org=Vector2(800.,449.)-center1
	if t<.2:
		draw_tex("lastwindow22",org.x,org.y,size.x,size.y)
		return
	var open=smoothstep(.201,.9,t)*1.4
	for side in [-1.,1.]:
		var verts=PackedVector2Array()
		var coords=PackedVector2Array()
		var arc=PackedVector2Array()
		for j in range(35):
			var x=j/34.*W
			var y=449.+side*open*(536.-157.*pow((x-800.)/800.,2.))
			arc.append(Vector2(x,y))
		verts.append(Vector2(0.,-200. if side<0. else 1120.))
		for q in arc:verts.append(q)
		verts.append(Vector2(W,-200. if side<0. else 1120.))
		for q in verts:coords.append((q-org)/size)
		if open<1.17:
			g.draw_polygon(verts,PackedColorArray([Color.WHITE]),coords,tx)
			path(arc,fade(GOLD,1.-smoothstep(.67,1.1,open)),1.58)

func icon(r):
	var k=minf(r.size.x/W,r.size.y/H)
	var size=Vector2(W,H)*k
	var q=r.get_center()-size*.5
	place(q,.0,k)
	draw_tex("readingbow22",0.,0.,W,H)
	for i in 2:
		material(i,1.,.0,false)
		writing(i,{"pair":true,"first":-1},.0,false)
		ticks_at(i,.0,true,.56)
	restore()

func review(d,e,sel):
	desktop()
	var t=clock()
	var date_checked=d.entry_ok(e) and e.film22.dated
	for i in 2:
		material(i,1.,t,false)
		var z={"pair":true,"first":-1}
		writing(i,z,.0,true,true,sel)
		ticks_at(i,.0,true,.33)
	if sel>=0:
		var j=sel%5
		crossing(connector(j),connector(j+5),SUN)
	txt("纸本夹层    /    两行在册",89.,88.,26,PAPER,"heading")
	fit(d.caption(e),92.,139.,672.,19,PALE,"bold")
	pill("back","返回手册",1311.,54.,198.,53.)
	center("11836     ·     锚编号重复，建议人工复核。",348.,740.,901.,24,OLD,"serif")
	var tip="点按两片上的任一栏重新对照。摘录只保留公示层，两处都缺原始读取。"
	if sel>=0:tip=["同名、同性别、同龄。仅凭姓名不能区分两份登记。","两条记录都显示在册。只说明登记状态。","两边共用检索号 W-7-0311-442。实体对应关系待查。","十月六日是两地最近一次活动日期。原始时刻没有公示。","上片为进港，下片为身份核验。没有公开内部操作或经手人。"][sel%5]
	elif date_checked:tip="已对照五次写入。11836 年的复核建议早于一月九日和十月六日的额外写入。"
	center(tip,112.,844.,1376.,22,SUN,"bold")

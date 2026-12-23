extends "res://world/binder.gd"
# A facsimile never enters bench mode. Both surfaces stay local, including
# while a live interaction is paused under the notebook.
const F=preload("res://world/field_print.gd")
const M=preload("res://world/palm_trace.gd")
const FIELD=Rect2(21.,121.,1558.,570.)
var at="homebook"
var plate={}
var recap={}
var source_order=[]
var mark=0
var scale_index=0
var crosshair=Vector2.ZERO
var label=true
var moved=false

func prepare(data,record,key):
	if data.is_empty() or not record is Dictionary or not F.valid_entry(key,record):return false
	at=key
	recap=record.get("field_print",{}).duplicate(true)
	plate=data
	source_order=recap.get("order",[0,1]).duplicate()
	label=true
	moved=false
	scale_index=recap.get("zoom",0)
	select(0)
	return true

func locus(n):
	return Vector2(plate.targets[n][0]*W,plate.targets[n][1]*H)
func select(i):
	mark=i
	crosshair=locus(source_order[i])
	if at=="homebook":
		crosshair=Vector2(576.,511.) if source_order[i]==0 else g.optics.DOTS[0]
	moved=false

func move(id,where):
	if id!="fp:surface":return
	if where.distance_to(crosshair)>6.:moved=true
	crosshair=where.clamp(FIELD.position,FIELD.end)

func click(id,p):
	var key=id.get_slice(":",1)
	match key:
		"focal":scale_index=1-scale_index
		"layer":label=not label
		"spot":select(int(id.get_slice(":",2)))
		"surface":
			if not g.keyboard:move(id,p)
		"turn":select(1-mark)

func shade_trace():
	if not label:return
	match at:
		"homebook":
			g.optics.sheets.prior(not recap.is_empty())
		"seal":
			var r=g.optics.FRAME
			if not recap.is_empty():corner(r.position.x,r.position.y,r.size.x,r.size.y,BRONZE,23.,1.7)
			var a=g.optics.PIN[0]
			var z=g.optics.PIN[1]
			for p in [a,z]:g.optics.tracer(p+Vector2(0.,12.),p+Vector2(0.,40.),LIT)
			g.optics.tracer(a+Vector2(0.,36.),z+Vector2(0.,36.),LIT)
			edge(a.x+21,662,87,33,8,fade(BACK,.98))
			center("20 mm",a.x+21,685.,87.,17,LIT,"mono")
		"boots":
			if not recap.is_empty():
				var foot=locus(1)
				g.draw_arc(foot,53.,-2.,3.94,45,BRONZE,2.1,true)
				edge(foot.x-89.,foot.y+69.,178.,42.,13.,fade(BACK,.86))
				center("另封送检",foot.x-89.,foot.y+97.,178.,18,BRONZE,"bold")
		"palm":
			if not recap.is_empty():
				var uv=M.SOURCE.size/Vector2(1672.,941.)
				g.draw_set_transform(M.SOURCE.position/Vector2(1672.,941.)*Vector2(W,H),.0,uv)
				g.optics.palm.trace_line(recap.ridge)
				restore()
			for i in 2:
				edge(226.+i*800.,571.,202.,44.,8.,fade(BACK,.92))
				center("右手  /  指背" if i==0 else "左手  /  掌心",226.+i*800.,601.,202.,18,PAPER,"bold")

func loupe(pos):
	var rad=136.
	var factor=2.25 if scale_index==0 else 3.80
	var side=1. if pos.x<821. else -1.
	var offset=Vector2(252.*side,142. if pos.y<382. else -116.)
	var centre=(pos+offset).clamp(Vector2(202.,277.),Vector2(1398.,531.))
	if at=="homebook" and not moved:
		centre=Vector2(740.,312.) if source_order[mark]==0 else Vector2(790.,478.)
	var axis=(centre-pos).normalized()
	var tint_=BRONZE if moved else MINT
	g.optics.tracer(pos+axis*16.,centre-axis*(rad+4.),tint_)
	circle(pos.x,pos.y,13.,NIB,4.6)
	circle(pos.x,pos.y,13.,tint_,1.8)
	disc(centre.x+4.,centre.y+9.,rad+9.,fade(BACK,.57))
	disc(centre.x,centre.y,rad+9.,BACK)
	circle(centre.x,centre.y,rad+5.,tint_,1.7)
	var spot=g.optics.window_image(plate.art,pos,centre,rad,factor)
	for j in range(4):
		var d=Vector2.from_angle(j*PI*.5)
		if (spot+d*22.).distance_to(centre)>=rad:continue
		g.optics.tracer(spot+d*12.,spot+d*22.,tint_)
	var y=centre.y+rad-9.
	edge(centre.x-47.,y-10.,94.,36.,11.,BACK,BRONZE)
	center("× %.2f"%factor,centre.x-47.,y+15.,94.,17,PAPER,"mono")

func draw():
	if plate.is_empty():return
	photo(plate.art,Rect2(.0,.0,W,H))
	hit("fp:surface",FIELD.position.x,FIELD.position.y,FIELD.size.x,FIELD.size.y)
	shade_trace()
	for j in 2:
		var target=locus(source_order[j])
		var t=plate.targets[source_order[j]]
		var r=clampf(t[3]*790.,44.,79.)
		var hot=hit("fp:spot:"+str(j),target.x-r,target.y-r,r*2.,r*2.)
		if label or hot:
			var c=MINT if j==mark or hot else PULP
			for i in range(3):
				var a=i*TAU/3.-.58
				g.draw_arc(target,r,a,a+1.2,32,fade(BACK,.7),4.4,true)
				g.draw_arc(target,r,a,a+1.2,32,c,1.8,true)
			var num=target+Vector2(-.82,.67)*r
			disc(num.x,num.y,19.,BACK)
			center(str(j+1),num.x-20.,num.y+6.,40.,17,c,"mono")
	loupe(crosshair)
	gradient(0.,0.,W,195.,DEEP,fade(DEEP,.0))
	gradient(0.,.0,W,131.,fade(BACK,.93),fade(BACK,.0))
	gradient(.0,629.,W,268.,fade(BACK,.0),BACK)
	gradient(.0,702.,W,190.,fade(DEEP,.79),DEEP)
	ln(71.,99.,1529.,99.,fade(LIT,.21))
	emblem(91,59,18,MINT)
	fit(plate.title,133,73,321,31,PAPER,"heading")
	fit(plate.place,450,72,368,19,PALE,"bold")
	tag("fp:layer","收起标注" if label else "显示标注",898.,36.,144.,49.,false,18)
	tag("fp:focal","放大" if scale_index==0 else "缩小",1050.,36.,132.,49.,false,18)
	pill("back","返回手册   ESC",1291.,32.,235.,56.,false,true,19)
	var msg="按取证顺序" if not recap.is_empty() else "原图参考   /   旧档未记顺序"
	txt(msg,76.,745.,18,BRONZE,"bold")
	for i in 2:
		var t=plate.targets[source_order[i]]
		var x=75.+i*309.
		var hot=hit("fp:spot:"+str(i),x,762.,295.,67.)
		var col=LIT if i==mark or hot else PALE
		if i==mark:
			gradient(x,760.,290.,69.,fade(MINT,.17),fade(MINT,.0),true)
			ln(x,762.,x,827.,MINT,2.4)
		txt("0"+str(i+1),x+14,802.,18,col,"mono")
		fit(t[4],x+59,804,222.,22,col,"heading")
	var site=source_order[mark]
	fit(plate.targets[site][5],713.,748.,811.,21,PAPER,"bold")
	ln(712.,777.,1522.,777.,LINE)
	para(F.CRITERIA[at],713.,815.,810.,20,30,BRONZE,"ui",2)
	fit("轻点编号换处   ·   按住原图移镜   ·   滚轮变倍",74.,866.,610.,17,DIM,"bold")

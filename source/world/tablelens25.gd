extends "res://ui/ink.gd"
# Tabletop plates are drawn at hand scale. A real-size figure belongs only
# in a walkable room. Keep focus in the coordinates of the original plate.
const STEPS=[1.,1.5,2.25]
var level=0
var mag=1.
var source=Vector2.ZERO
var pivot=Vector2.ZERO
var top=0.
var changing=false
var start=Vector2.ZERO
var down_view=Rect2()
var dragged=false
var grabbed=false

func reset():
	level=0
	mag=1.
	top=0.
	changing=false
	dragged=false
	grabbed=false

func active():
	if g.s.is_empty() or g.s.get("mode","")!="field":return false
	if g.environs.roaming() or g.street.roaming():return false
	return g.flow.active().get("tablelens25",false)

func view(d,h):
	var size=Vector2(h*d,h)*mag
	var y=clampf(-.036*h if mag<=1. else top,H-size.y,0.)
	var x=clampf(.5*W-size.x*g.stage.camera,W-size.x,0.)
	return Rect2(Vector2(x,y),size)

func freeze():
	var st=g.stage
	st.stroll_speed=.0
	st.walking=false
	st.target=-1.
	st.approaching=""
	st.manual=false
	st.framing.clear()

func fix_at(point,where,size):
	var center=point.x+(.5*W-where.x)/size.x
	var st=g.stage
	g.s.stage_x=clampf(center,.045,.955)
	st.camera=g.s.stage_x
	top=clampf(where.y-point.y*size.y,H-size.y,0.)

func animate_zoom(dt):
	if not changing:return
	var goal=STEPS[level]
	var k=1.-exp(-dt*18.) if g.cfg.motion else 1.
	mag=lerpf(mag,goal,k)
	if absf(goal-mag)<.002:
		mag=goal
		changing=false
	var plane=g.stage.bg_rect(g.s.bg)
	fix_at(source,pivot,plane.size)
	if level==0 and not changing:top=-plane.size.y*.036

func zoom(index,pt=null):
	if not active() or grabbed:return
	var next=clampi(index,0,STEPS.size()-1)
	if next==level:return
	var st=g.stage
	var r=st.bg_rect(g.s.bg)
	var at=pt
	if at==null or at.y<108. or at.y>775.:
		var spot=st.spot_from_id(st.nearby())
		if not spot.is_empty():
			at=r.position+Vector2(spot.at[0],spot.at[1])*r.size
		else:at=Vector2(W*.5,H*.5)
	pivot=Vector2(clampf(at.x,44.,W-44.),clampf(at.y,130.,755.))
	source=(pivot-r.position)/r.size
	freeze()
	level=next
	changing=true
	g.sound.fx("tick",.32)
	animate_zoom(1./60.)

func start_drag(id,p):
	grabbed=false
	dragged=false
	if not (id=="floor" or id.begins_with("spot:")) or p.y<100 or p.y>=789:return
	grabbed=true
	start=p
	down_view=g.stage.bg_rect(g.s.bg)

func pan(p):
	if not grabbed:return
	if not dragged and p.distance_to(start)<7.:return
	if not dragged:
		dragged=true
		freeze()
		# Stop safely even if the pointer grabbed mid-zoom.
		changing=false
		mag=STEPS[level]
	var size=g.stage.bg_rect(g.s.bg).size
	var origin=(start-down_view.position)/down_view.size
	var desired=(p-origin*size).clamp(Vector2(W,H)-size,Vector2.ZERO)
	fix_at(Vector2.ZERO,desired,size)

func drop(p):
	pan(p)
	var took=dragged
	dragged=false
	grabbed=false
	return took

func go(x,what=""):
	grabbed=false
	dragged=false
	if changing:animate_zoom(1.)
	g.stage.begin_walk(x,what)
	if not what.is_empty():
		var item=g.stage.spot_from_id(what)
		var r=g.stage.bg_rect(g.s.bg)
		if not item.is_empty() and level>0:
			top=clampf(428.-r.size.y*float(item.at[1]),H-r.size.y,0.)

func advance(direction,r,dt):
	if grabbed and g.down=="":grabbed=false;dragged=false
	if dragged:return
	if changing:
		animate_zoom(dt)
		if changing:return
	g.stage.cot().track(direction,r,dt)

func draw_tools(near):
	tab("tablezoom25","R","放大" if level<2 else "还原",812,816,105)
	txt(["1×","1.5×","2.25×"][level],932,843,18,MINT,"mono")
	fit("拖动画面   ·   滚轮变焦" if near!="" or g.stage.ready_to_exit() else "A / D 移镜   ·   拖动平移   ·   滚轮放大",1000,844,239 if near!="" or g.stage.ready_to_exit() else 289,18,PALE)
	if g.stage.ready_to_exit():
		pill("leave","E    "+g.flow.active().get("exit","结束检视"),1268,807,275,56,true)
	elif near!="":
		var e=g.stage.spot_from_id(near)
		pill("act","E    "+e.get("label",e.name),1250,807,293,56,true)
	else:pill("act","E    扫视",1300,807,242,56,false)

func draw_cursor(r):
	# Brackets track the lens. Never put the scan marker on printed evidence.
	var x=clampf(r.position.x+r.size.x*g.s.stage_x,37.,1563.)
	var y=752.
	ln(x-23,y-8,x-23,y+5,MINT,1.75)
	ln(x+23,y-8,x+23,y+5,MINT,1.75)
	ln(x-23,y+5,x-10,y+5,MINT,1.75)
	ln(x+23,y+5,x+10,y+5,MINT,1.75)
	dia(x,y,5.,MINT)
	if dragged:return
	var q=g.stage.spot_from_id(g.stage.nearby())
	if q.is_empty():return
	var p=r.position+Vector2(q.at[0],q.at[1])*r.size
	if p.y<129 or p.y>727 or p.x<38 or p.x>W-38:return
	for sign_ in [-1,1]:
		for axis in [-1,1]:
			var a=p+Vector2(sign_*39,axis*35)
			ln(a.x,a.y,a.x-sign_*12,a.y,MINT,1.9)
			ln(a.x,a.y,a.x,a.y-axis*12,MINT,1.9)

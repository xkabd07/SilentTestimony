extends "res://world/binder.gd"
# The three contact-print fragments identify the deposit, never its owner.
# This is a sleeve, distinct from the sealed receipt the player will find inside.
const FRAME=Rect2(42,166,1080,540)
const PINS=[Vector2(148,636),Vector2(582,236),Vector2(1015,636)]
const PARTS=["B","1","14"]
var light=68.
var pull=.0
var clock1=.0
var failure=""
var point=Vector2.ZERO
var reading=false
var drawing=false
var opened=-1.

func on():
	return g.s.get("mode","")=="bench" and g.s.bag.get("tool")=="bag" and g.s.bag.get("sleeve",false)

func valid(s):
	if s.temp.has("packet_open") and typeof(s.temp.packet_open)!=TYPE_BOOL: return false
	if not s.bag.has("sleeve"): return true
	if typeof(s.bag.sleeve)!=TYPE_BOOL or not s.bag.sleeve or s.chapter!="001" or s.mode!="bench" or s.bag.get("tool")!="bag" or s.temp.get("pending")!="bag" or s.temp.get("packet_open",false): return false
	if not s.bag.get("track") is Array or s.bag.get("step")!=0: return false
	var seen=[]
	for i in s.bag.track:
		if typeof(i)!=TYPE_INT or i not in [0,1,2] or i in seen: return false
		seen.append(i)
	return true

func start():
	pull=.0
	light=68.
	failure=""
	clock1=.0
	reading=false
	drawing=false
	opened=-1.

func step(dt):
	clock1+=dt
	if not drawing: pull=move_toward(pull,.0,dt*3.)
	if opened>=0.:
		opened+=dt
		if opened>=.63 or not g.cfg.motion: unseal()

func title():
	if g.s.bag.track.size()<3: return "侧光看三段压印"
	return "核对柜号，提起上扣"

func explain():
	if g.s.bag.track.size()<3: return "把左端的光条横拖过三只红扣。只读压印，不必先掀开袋口。也可以逐个轻点红扣。"
	return "三道压印拼成同一柜号。向上提正中的三角扣，留下开封前的影像。"

func pass_over(lo,hi):
	var b=g.s.bag
	for i in range(3):
		if i not in b.track and minf(lo,hi)-26.<=PINS[i].x and maxf(lo,hi)+26.>=PINS[i].x:
			b.track.append(i)
			g.sound.fx("tick",.60,.81+.18*i)
			failure=""
			if b.track.size()==3: g.sound.fx("clue",.65)
			g.checkpoint()

func press(id,p):
	if opened>=.0: return
	point=p
	reading=id=="low_light"
	drawing=id=="packet:1"
	if reading:
		light=clampf(p.x,57.,1111.)
		pass_over(light,light)

func motion(id,p):
	if reading and id=="low_light":
		var x=clampf(p.x,57.,1111.)
		pass_over(light,x)
		light=x
	if drawing and id=="packet:1":
		pull=clampf((point.y-p.y)/112.,0.,1.)
		if g.s.bag.track.size()<3: pull*=.14

func up(id,dest,p):
	if id=="low_light":
		reading=false
		return true
	if id=="packet:1" and drawing:
		drawing=false
		if p.distance_to(point)<9. and dest==id: click(id)
		elif point.y-p.y>56.: try_open()
		else: failure="向上提，直到上扣的细线脱开。"
		return true
	return false

func click(id):
	if opened>=.0: return
	if id.begins_with("packet:"):
		var i=int(id.get_slice(":",1))
		if i not in range(3): return
		if g.s.bag.track.size()==3:
			if i==1: try_open()
			else:
				failure="两只角扣托住袋底。向上提中间的三角扣。"
				g.sound.fx("paper",.55)
		else:
			light=PINS[i].x
			pass_over(light,light)
	elif id=="pouch_open": try_open()

func try_open():
	if g.s.bag.track.size()<3:
		failure="开袋会使压印断开。先照全三段，再提扣。"
		g.sound.fx("fault",.46)
		return
	failure=""
	opened=.0
	if g.cfg.motion and not g.is_test: g.sound.fx("paper",.84)
	else: unseal()

func unseal():
	opened=-1.
	var s=g.s
	var e=g.stage.spot_from_id("bag")
	if e.is_empty():
		g.stage.return_field()
		return
	s.temp.packet_open=true
	s.bag.erase("sleeve")
	s.bag.track=[]
	s.director.checks+=1
	g.sound.fx("tick",.76,.81)
	g.flow.talk(e.lines,"bag")
	g.checkpoint()

func draw():
	env("vaultdesk",.63)
	var b=g.s.bag
	var done=b.track.size()==3
	var t=clock1 if g.cfg.motion else .0
	var release=smoothstep(.0,.48,opened) if opened>=.0 else .0
	var slip=smoothstep(.2,.61,opened) if opened>=.0 else .0
	var lift=maxf(pull,release)
	var world=FRAME.position+Vector2(0,393*slip)
	var sz=FRAME.size
	var cut=Vector2(887,443.5)
	g.draw_set_transform(world,.0,sz/(cut*2.))
	var f=g.tex("threefold")
	# The flap moves around the outer crease. The lower sleeve stays put.
	var depth=1.-.94*lift
	poly([Vector2(182,115),Vector2(1591,115),Vector2(1489,385),Vector2(270,385)],Color("242d59"))
	poly([Vector2(206,180),Vector2(1565,180),Vector2(1410,336),Vector2(346,336)],Color("3d466f"))
	var region=Rect2(0,331,1774,556)
	g.draw_texture_rect_region(f,region,region)
	for side in [0,1]:
		var border=[Vector2(186,118),Vector2(286,307),Vector2(295,334),Vector2(147,334)]
		if side==1:
			for k in range(4): border[k].x=1774.-border[k].x
		var uv=PackedVector2Array()
		for v in border: uv.append(v/Vector2(1774,887))
		g.draw_polygon(PackedVector2Array(border),PackedColorArray([Color.WHITE]),uv,f)
	var flap=[Vector2(174,84),Vector2(1600,84),Vector2(1496,332),Vector2(278,332)]
	var face=PackedVector2Array()
	var maps=PackedVector2Array()
	for q in flap:
		maps.append(q/Vector2(1774,887))
		face.append(Vector2(q.x,109.+(q.y-109.)*depth-12.*lift))
	g.draw_polygon(face,PackedColorArray([Color.WHITE]),maps,f)
	restore()
	if opened>=.0:
		gradient(0,0,W,H,fade(DEEP,slip*.83),fade(DEEP,slip*.98))
	else:
		hit("low_light",53,158,1060,575)
		var ray=light
		gradient(ray-26,172,26,520,fade(LENS,.0),fade(LENS,.27),true)
		gradient(ray,172,26,520,fade(LENS,.27),fade(LENS,.0),true)
		ln(ray,169,ray,701,fade(LIT,.93),1.75)
		dia(ray,701,9.,LIT)
		for d in [-1.,1.]:
			path([Vector2(ray+d*19,695),Vector2(ray+d*25,701),Vector2(ray+d*19,707)],LIT,2.)
		for i in range(3):
			var q=PINS[i]
			var h=hit("packet:"+str(i),q.x-69,q.y-70 if i!=1 else q.y-42,138,96 if i!=1 else 125)
			if i in b.track:
				var y=q.y-90 if i!=1 else q.y+175
				var x=q.x+(88 if i==0 else -88 if i==2 else 0)
				ln(q.x,q.y,x,y,fade(LENS,.77),1.6)
				disc(x,y,27.,BACK)
				circle(x,y,27.,MINT,1.6)
				center(PARTS[i],x-31,y+8,62,23,LIT,"mono")
			else:
				var s=8.+sin(t*3.7)*2.
				circle(q.x,q.y,s+5 if h else s,SUN,2.)
		if done:
			var y=202.-sin(4.*t)*5.
			path([Vector2(568,y-11),Vector2(582,y-25),Vector2(596,y-11)],LIT,3.)
			ln(582,y-22,582,y+20,LIT,2.)
	txt("随身件   /   入柜印",1147,202,18,MINT,"bold")
	txt("三角封袋",1144,266,38,PAPER,"heading")
	fit("第三殡仪馆    ·    B-114",1147,320,385,21,SUN)
	ln(1147,357,1526,357,LINE)
	var label=""
	for i in range(3): label+=(PARTS[i] if i in b.track else "··")+(" - " if i==0 else "  ")
	txt(label,1145,428,36,LIT,"mono")
	para(explain(),1147,489,374,21,35,PAPER)
	para("柜号只用于核对物证来源。袋中物品属于谁，还要另查。",1147,660,384,18,30,PALE)
	if opened<.0:
		pill("bench_back","返回现场",61,810,153,52)
		fit(failure if failure!="" else "拖动光条检查压印    /    也可逐一轻点三处红扣",246,843,936,20,RED if failure!="" else SUN)
		pill("pouch_open","留照后启封    ›",1272,808,268,57,true,done,21)

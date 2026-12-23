extends "res://ui/ink.gd"
# The original line numbers do not move. The pause at the last free hand
# precedes the sentence describing it. Saving here keeps the support phase.
const Table = preload("res://world/supper_table.gd")
const Stairs = preload("res://world/supper_landing.gd")
const ILLUSTRATIONS = ["serving22","cufflight22","landing22","lastcall22"]
var still
var stairs
var door
var held=false
var origin=Vector2.ZERO
var old_reach=.0
var desired=.0
var press_id=""
var aim=Vector2(.0,.0)

func install():
	still=Table.new(g)
	stairs=Stairs.new(g)
	door=preload("res://world/threshold_home.gd").new(g)

func frame_for(s):
	if s.get("mode","")!="talk" or s.get("chapter","")!="001":return ""
	if s.key=="soup":
		if s.line==6:return "serving22"
		if s.line==9:return "cufflight22"
	elif s.key=="salt":
		if s.line==0:return "landing22"
		if s.line==1:return "lastcall22"
	return ""

func running():
	return g.s.get("mode","")=="talk" and g.s.has("tray22")

func valid(s):
	if not s.has("tray22"):return true
	var z=s.tray22
	if not z is Dictionary or frame_for(s)!="serving22":return false
	for name in ["lift","reach","release","phase","shake"]:
		if typeof(z.get(name)) not in [TYPE_FLOAT,TYPE_INT] or not is_finite(float(z[name])):return false
		if z[name]<.0 or z[name]>(4. if name=="phase" else 1.6 if name=="shake" else 1.):return false
	if not z.get("take") is bool:return false
	if z.release>0. and (z.reach<.9999 or z.lift<.9999 or not z.take):return false
	return true

func reset():
	held=false
	press_id=""
	desired=0.
	aim=Vector2.ZERO

func on_line(recover=false):
	var s=g.s
	reset()
	var id=frame_for(s)
	door.reset(recover)
	if id!="serving22":s.erase("tray22")
	if id=="":
		if not recover and s.chapter=="001" and s.key=="soup" and s.line==4:g.fade_cut(.16)
		if s.chapter=="001" and not recover and s.key=="soup" and s.line in [7,10]:
			g.fade_cut(.17)
		return
	if not recover:g.fade_cut(.22 if id!="lastcall22" else .116)
	if id=="serving22":
		if not recover or not s.has("tray22"):
			s.tray22={"lift":0. if g.cfg.motion else 1.,"reach":0.,"release":0.,"phase":0.,"shake":1.6,"take":false}
		desired=s.tray22.reach
		if s.tray22.release>.63:g.files.mark_cg(id)
	elif id=="cufflight22" and not recover:g.sound.fx("fanhome22",.66)
	elif id=="lastcall22" and not recover:g.sound.fx("wetsole22",.21,.86)
	if id!="serving22":g.files.mark_cg(id)
	if id in ["landing22","lastcall22"]:s.loc="旧港公寓  /  外廊"
	elif id=="cufflight22" or id=="serving22":s.loc="旧港公寓  /  家"

func cancelled():
	if not held:return
	held=false
	if running():desired=g.s.tray22.reach

func waiting():
	return running() and g.s.tray22.release<.94

func settle_now():
	var z=g.s.tray22
	z.lift=1.
	z.reach=1.
	z.release=1.
	z.take=true
	z.shake=1.6
	g.files.mark_cg("serving22")
	reset()

func before_next():
	if not running():return false
	if waiting():
		if g.is_test or g.fast and (not g.cfg.skip_read or g.flow.used_before):
			settle_now()
		elif not g.s.tray22.take:
			take()
			return true
		else:
			settle_now()
			return true
	return false

func take():
	if not waiting():return
	held=false
	desired=1.
	g.s.tray22.take=true
	g.checkpoint()

func grab(id,p):
	if not waiting() or id not in ["cup:catch","cup:rim"]:return
	if g.s.tray22.take:return
	origin=p
	held=true
	g.auto=false
	g.fast=false
	press_id=id
	old_reach=g.s.tray22.reach
	aim=Vector2.ZERO

func move(p):
	if not held or not waiting():return
	var delta=p-origin
	# Follow the uphill diagonal from the outside palm toward the lip.
	# A broad approach is intentional: no timer and no pixel targets.
	var line=Vector2(-316.,-162.) if press_id=="cup:catch" else Vector2(210.,-165.)
	desired=clampf(old_reach+delta.dot(line)/line.length_squared(),.0,1.)
	aim=(delta-line*(desired-old_reach)).limit_length(62.)*(1.-desired)
	# Keep pointer capture until mouse-up, even if the hand is already under the rim.
	desired=minf(desired,.995)

func up(id,p):
	if id not in ["cup:catch","cup:rim"]:return false
	if not waiting() or not held:return true
	move(p)
	held=false
	if p.distance_to(origin)<21. or desired>.81:take()
	else:
		# Release halfway, save and return with the palm still there.
		desired=minf(desired,.79)
		g.s.tray22.reach=desired
		g.checkpoint()
	return true

func step(before,now,dt):
	var s=g.s
	if s.chapter!="001":return false
	door.tick(dt,before,now)
	if s.key=="salt" and s.line==0:
		for cue in [[.354,.69,1.03],[.796,.56,.96],[1.242,.46,.98]]:
			if before<cue[0] and now>=cue[0]:g.sound.fx("wetsole22",cue[1],cue[2])
		if before<1.892 and now>=1.892:g.sound.fx("falloff22",.49)
	if s.key=="soup" and s.line==9 and before<.22 and now>=.22:g.sound.fx("heat",.58)
	if not running():return false
	var z=s.tray22
	if not held and z.take==false and z.reach>=.994:take()
	z.phase=minf(4.,z.phase+dt)
	z.shake=minf(1.6,z.shake+dt)
	if not held:aim=aim.move_toward(Vector2.ZERO,dt*510.)
	if g.fast and (not g.cfg.skip_read or g.flow.used_before):
		if waiting():settle_now()
		return false
	if g.auto and z.phase>1.41 and not z.take:take()
	var reduced=not g.cfg.motion
	var previous=z.lift
	z.lift=1. if reduced else minf(1.,z.lift+dt/1.18)
	if previous<.68 and z.lift>=.68:
		z.shake=.0
		g.sound.fx("sway22",.84)
	var goal=1. if z.take else desired
	if z.lift<1.:goal=minf(goal,.39)
	previous=z.reach
	z.reach=goal if reduced else move_toward(z.reach,goal,dt*(2.05 if z.take else 4.2))
	if z.reach>=1. and z.lift>=1. and z.take:
		if previous<1.:
			g.sound.fx("catch22",.77)
			z.shake=0.
		previous=z.release
		z.release=1. if reduced else minf(1.,z.release+dt/1.26)
		if previous<.653 and z.release>=.653:
			g.sound.fx("linen22",.86)
			g.files.mark_cg("serving22")
			z.shake=.0
			g.checkpoint()
	if z.release<.94:
		g.flow.visible=0.
		g.flow.text_time=0.
		return true
	if g.cfg.instant:g.flow.visible=s.quote.length()
	return false

func overlay():
	if not waiting() or g.text_hidden:return
	var z=g.s.tray22
	if z.take or z.lift<.49:return
	hit("cup:rim",still.center_now.x-191,still.center_now.y-133.,382.,248.)
	var anchor=still.palm_now
	var x=clampf(anchor.x,195.,1390.)
	var y=clampf(anchor.y,195.,668.)
	var hot=hit("cup:catch",x-183.,y-137.,383.,232.)
	if g.shell.panel!="" or z.phase<.89 or held:return
	var glow=smoothstep(.89,1.26,z.phase)
	var y0=clampf(y-149.,221.,402.)
	var x0=clampf(x-53.,1196.,1284.)
	var label="右手托住碗底"
	var note=("按 A" if g.pad_active else "按空格" if g.keyboard else "向左上拖动或点按")
	for j in range(8):
		g.draw_set_transform(Vector2(x0+92.,y0+9.),.0,Vector2(1.8,.79))
		disc(0.,0.,53.+j*7.,fade(Color("041126"),.149*glow*(1.-.106*j)))
	g.draw_set_transform(Vector2.ZERO)
	var bob=sin(g.time*3.4)*3. if g.cfg.motion else 0.
	ln(x0+2.-bob,y0-11.,x0+2.-bob,y0+4.,fade(SUN,glow),2.)
	ln(x0+2.-bob,y0-11.,x0+17.-bob,y0-11.,fade(SUN,glow),2.)
	ln(x0+2.-bob,y0-11.,x0+23.-bob,y0+10.,fade(SUN,glow),1.7)
	txt(label,x0+36,y0+5,23,fade(SUN if hot else PAPER,glow),"heading")
	txt(note,x0+38,y0+35,16,fade(PALE,glow))

func paint(id,elapsed,album=false):
	if album and id in ["cufflight22","landing22","lastcall22"]:
		g.stage.cinema().cut("redwork23",["cufflight22","landing22","lastcall22"].find(id))
		return
	match id:
		"serving22":
			var z=still.reenact(elapsed) if album or not running() else g.s.tray22
			still.paint(z,Vector2.ZERO if album else aim,elapsed)
		"cufflight22":stairs.cuff(elapsed)
		"landing22":stairs.landing(elapsed)
		"lastcall22":stairs.at_stair_turn(elapsed,album)

func thumb(rectangle):
	photo("serving22",rectangle)
	var p=rectangle.position+rectangle.size*Vector2(.196,.017)
	var dims=rectangle.size*Vector2(.61,.813)
	draw_tex("soupfloat22",p.x,p.y,dims.x,dims.y,Color("f6ede6"))

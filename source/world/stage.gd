extends "res://ui/ink.gd"
# World-space points are fractions of the painted background, not fixed viewport buttons.
var target=-1.
var stroll_speed=.0
var approaching=""
var camera=.47
var stride=0.
var walking=false
var last_step=-1
var step_t=0.
var field_age=0.
var shot_age=0.
var directing
var response
var supper
var reel
func cinema():
	if not reel:reel=preload("res://world/shifts.gd").new(g)
	return reel
var channels
var needle
var sunroom
var bedside_mend
func mend():
	if not bedside_mend:bedside_mend=preload("res://world/mending25.gd").new(g)
	return bedside_mend
func day():
	if not sunroom:sunroom=preload("res://world/sunroom25.gd").new(g)
	return sunroom
func atelier():
	if not needle:needle=preload("res://world/atelier25.gd").new(g)
	return needle
var proceedings
func inquiry():
	if not proceedings:proceedings=preload("res://world/inquiry25.gd").new(g)
	return proceedings
var scene_age=0.
var scanning=0.
var focus_target=""
var progress=0.
var space_pos=Vector2.ZERO
var ambient_color=Color.WHITE
var actor=Vector2.ZERO
var puppet
# The reach stays in world coords. At contact the camera takes in both the
# lead hand and its object. Without motion the distance is fixed throughout.
func handling():
	return puppet and puppet.inspection and not approaching.is_empty() and not g.s.is_empty() and g.s.get("mode","")=="field" and not g.street.roaming() and not g.environs.roaming()

func actor_size(id):
	if id=="nightseal25":id="deeplast20"
	if id=="nightroll25":id="rolltest20"
	if id=="nightticket25":id="northticket"
	if id=="swornbay25":return .558
	if g.s.get("bg","")=="archive" and id.ends_with("20"):
		return .626 if id in ["folio20","concord20","suture20","register20"] else .597
	return FIGURE.get(id,.552)
var layer
var manual=false
var wind=0.
var pos={}
var beam=0.
var tutorial=0.
var cast_data={}
# Optional frame trace for the isolated playthrough, inactive during gameplay.
var face_trace25=null
var acting
var wet=["street","yard","blackout"]
const WALK=[
	[178,7,116,446,233,451],[484,10,296,441,626,449],[941,8,166,445,1030,450],[1349,10,174,444,1443,449],
	[74,479,319,451,231,924],[525,480,175,453,628,924],[940,478,190,451,1033,923],[1338,478,215,454,1440,926]]
const FRAMES=[1,2,3,4,5,6,7]
const PICT={"t":["guests",0,"guestfocus",[0,640,1284,1920]],"l":["guests",1,"guestfocus",[0,640,1284,1920]],"w":["guests",2,"guestfocus",[0,640,1284,1920]]}
const GROUND={
	"eastpier25":.882,"stairfive25":.824,
	"passage25":.899,
	"nightroll25":.891,"nightticket25":.905,"fleetdesk25":.903,"fleetout25":.903,
	"quorumbay25":.893,"tideshelf25":.905,
	"proxyvault25":.911,"rollporch25":.901,"clerkbay25":.915,
	"northforum25":.882,"westrail25":.883,
	"verdictbay25":.89,"northroad25":.915,
	"ballotdoor25":.879,"relayvote25":.895,
	"deedhall25":.891,"beaconbay25":.875,"hearingloop25":.891,"triagevault25":.902,
	"swornbay25":.873,
	"coldcradle20":.885,"deeplast20":.886,"nightseal25":.886,
	"postmark20":.884,"stitchroom20":.884,"waxstage20":.887,
	"readbay25":.884,"navbridge25":.884,"arrival20":.884,"twofold20":.885,
	"weft20":.885,
	"quayframe20":.889,
	"bookkeep20":.888,
	"wheelproof20":.886,"pledges20":.884,
	"greytide20":.888,"emulsionglass20":.891,"wellmouth20":.887,
	"oversize20":.892,"origin20":.891,"coldgate20":.893,"wick20":.888,
	"packetline20":0.891,
	"pulpbend20":0.89,
	"wellprint20":0.89,
	"riveratlas20":0.89,
	"crossdesk20":0.889,
	"redress20":0.886,
	"sourcepair20":0.894,
	"tare20":0.888,
	"starplate20":0.893,
	"starstack20":0.896,
	"stores20":0.887,
	"charter20":0.892,
	"deputy20":0.89,
	"rolltest20":0.891,
	"newsloop20":.89,"portfilm20":.888,"phonotheque20":.887,"concord20":.883,"folio20":.89,"suture20":.89,"register20":.886,
	"alleycall25":.887,"radiobooth25":.895,"northyard25":.896,"higharray":.862,"voicecascade":.882,"helixforum":.895,"oathsilk":.856,"mandateseats":.899,"relaylobby":.853,"councilrepair":.866,"morilight":.862,"returnward":.883,"notaryice":.88,"signedpalm":.856,"deedbay25":.872,"inkbay25":.879,"twinclinic25":.885,"wardline25":.864,"scanloft25":.886,"irismed":.878,"pearlchair":.894,"nightbay":.866,"carebridge":.834,"medoffice":.884,"dualwills":.884,"fallenseat":.885,"wellcare":.885,"bedwell":.876,"harbormedic":.874,"rivernotes":.873,"rivercare":.853,"silverbook":.888,"greyarchive":.906,"northticket":.905,"mandatewing":.905,"misprint":.884,"arc4a":.866,"arc4b":.866,"arc5a":.866,"propbench":.884,"protective":.876,"shaftglass":.868,"slope":.870,"supportcare":.89,"wafermail":.88,"gingkohall":.898,"signalspine":.856,"duo1":.894,"duo2":.884,"duo3":.884,"duo4":.840,"duo5":.884,"duo6":.840,"duo7":.884,"rationbay25":.884,"duo8":.840,"loft":.86,"kitchen":.86,"morgue":.827,"assayhall":.877,"mintdeck":.871,"tugstern":.876,"claimport":.893,"mandateroom":.879,"yard":.848,"harbor":.871,"street":.87}
const FIGURE={"eastpier25":.537,"stairfive25":.421,"deedbay25":.57,"inkbay25":.572,"twinclinic25":.58,"wardline25":.557,"scanloft25":.581,"gingkohall":.574,"signalspine":.536,"loft":.625,"kitchen":.625,"morgue":.51,"lab":.57,"assayhall":.583,"mintdeck":.59,"tugstern":.559,"claimport":.544,"mandateroom":.563,"harbor":.54,"street":.56}
var framing=preload("res://world/framing25.gd").new()
var close_lens
func lens25():
	if not close_lens:close_lens=preload("res://world/tablelens25.gd").new(g)
	return close_lens
var cot_desk
func cot():
	if not cot_desk:cot_desk=preload("res://world/reading_tray25.gd").new(g)
	return cot_desk

func reset_scene():
	if close_lens:close_lens.reset()
	if cot_desk:cot_desk.reset()
	framing.clear()
	if puppet: puppet.reset()
	stroll_speed=.0
	target=-1.
	approaching=""
	walking=false
	manual=false
	shot_age=0.
	scene_age=0.
	scanning=0.
	beam=0.
	if not g.s.is_empty(): camera=g.s.stage_x

func begin_field():
	if close_lens:close_lens.reset()
	if cot_desk:cot_desk.reset()
	framing.clear()
	if puppet: puppet.reset()
	stroll_speed=.0
	field_age=0.
	scanning=1.2
	target=-1.
	approaching=""
	walking=false
	manual=false
	camera=g.s.stage_x
	g.sound.fx("scan",.4)
	g.fade_cut(.29)

func bg_rect(id):
	if g.environs.roaming(): return g.environs.lane.world_rect(camera)
	if g.street.roaming(): return g.street.lane.world_rect(camera)
	var tx=g.tex(residence(id))
	var d=2.2 if tx==null else float(tx.get_width())/tx.get_height()
	var hh=maxf(H*1.06,W/d)
	if g.s.get("mode","")=="field" and g.flow.active().get("tablelens25",false):return lens25().view(d,hh)
	var aim=camera
	var lift=.036
	if g.cfg.motion and handling():
		var u=smoothstep(.0,.935,puppet.action/maxf(puppet.span,.01))
		var q=puppet.goal
		var z=float(puppet.touch.pose[9])*u
		var increase=hh*z
		# Keep the touched point at a readable height while making the
		# margin to the actor's side larger. Clamp both edges to the plate.
		lift=(hh*lift+increase*clampf(q.y-.081,.34,.562))/(hh+increase)
		aim=lerpf(camera,lerpf(g.s.stage_x,q.x,.613),u)
		hh+=increase
	var ww=hh*d
	var top=clampf(-lift*hh,H-hh,0.)
	var left=clampf(W*.50-ww*aim,W-ww,0.)
	return Rect2(left,top,ww,hh)

func position_on(at):
	return Vector2(at[0],at[1])*bg_rect(g.s.bg).size+bg_rect(g.s.bg).position

func begin_walk(x,click=""):
	puppet.stop()
	target=clampf(x,.045,.955)
	approaching=click
	manual=false
	g.keyboard=false
	g.reset_focus()

func spot_from_id(id):
	for e in g.flow.active().get("spots",[]):
		if e.id==id: return e
	return {}

func nearby():
	if g.environs.roaming(): return g.environs.lane.nearby()
	var closest=""
	var dist=1.
	var desk=g.flow.active().get("tablelens25",false) and lens25().active()
	var r=bg_rect(g.s.bg) if desk else Rect2()
	for e in g.flow.active().get("spots",[]):
		if desk:
			var pt=r.position+r.size*Vector2(e.at[0],e.at[1])
			if pt.x<40. or pt.x>1560. or pt.y<109. or pt.y>775.:continue
		var dd=absf(g.s.stage_x-float(e.at[0]))
		if dd>(.061 if g.street.roaming() else .16): continue
		if g.s.temp.get("seen",[]).has(e.id): dd+=.2
		if dd<dist:
			closest=e.id
			dist=dd
	return closest

func input(id,mouse):
	if g.environs.roaming(): g.environs.lane.input(id,mouse); return
	if g.flow.active().has("bedtray25"):
		cot().use(id)
		return
	var desk=g.flow.active().get("tablelens25",false) and lens25().active()
	if desk and id=="tablezoom25":lens25().zoom((lens25().level+1)%3);return
	if id=="floor":
		var r=bg_rect(g.s.bg)
		if desk:lens25().go((mouse.x-r.position.x)/r.size.x)
		else:begin_walk((mouse.x-r.position.x)/r.size.x)
	elif id=="act":
		if (desk or g.flow.active().get("linkup25",false)) and ready_to_exit():
			g.flow.next()
			return
		var ev=nearby()
		if ev!="": input("spot:"+ev,mouse)
		else: scan()
	elif id.begins_with("spot:"):
		var name=id.trim_prefix("spot:")
		var e=spot_from_id(name)
		if e.is_empty(): return
		var x=float(e.at[0])
		if desk:lens25().go(x,name);return
		if g.flow.active().get("linkup25",false):
			begin_walk(x,name)
			return
		var r=bg_rect(g.s.bg)
		var floor_line=g.street.current().map.floor if g.street.roaming() else GROUND.get(residence(g.s.bg),.846)
		var stature=.552 if g.street.roaming() else actor_size(residence(g.s.bg))
		var span=puppet.stand_span(name,float(e.at[1]),floor_line,stature)*r.size.y/r.size.x
		if e.get("view_only",false):span=.429*stature*r.size.y/r.size.x
		if g.street.roaming() and e.get("plain",false):span=.039
		var goal=x+(span if x<g.s.stage_x else -span)
		if x<.16: goal=x+span
		if x>.84 or (g.street.roaming() and e.role=="talk"): goal=x-span
		if absf(g.s.stage_x-goal)*r.size.x<1.:goal=g.s.stage_x
		begin_walk(goal,name)
	elif id=="scan": scan()
	elif id=="leave" and not g.street.roaming() and ready_to_exit(): g.flow.next()

func scan():
	scanning=3.7
	beam=1.
	g.sound.fx("scan")
	
func ready_to_exit():
	for e in g.flow.active().get("spots",[]):
		if not e.get("optional",false) and not g.s.temp.seen.has(e.id): return false
	return true

func approach_done(id):
	var s=g.s
	var e=spot_from_id(id)
	if e.is_empty(): return
	s.facing=1 if e.at[0]>=s.stage_x else -1
	if g.environs.roaming() and g.environs.inspect(e): return
	if g.street.roaming():
		g.street.inspect(e)
		return
	if s.temp.seen.has(id):
		if s.ev.has(id): g.open_note(id)
		elif id=="bag": g.bench.begin("bag")
		else: g.notify("此处已验看")
		return
	s.temp.pending=id
	if g.flow.active().get("privacy25",false) and id in ["roster","route"]:
		s.loc="槐安 · 长明厅限阅席"
		g.sound.fx("scan",.56)
		g.fade_cut(.19)
	if g.partners.active():
		g.partners.inspect()
		return
	if e.has("study") and g.cases.study.open(e.study):return
	if e.get("action","")=="bag":
		g.bench.begin("bag")
		if not g.bench.packet.on(): g.flow.talk(e.lines,"bag")
	elif e.get("action","")!="":
		g.bench.begin(e.action)
	elif e.get("tool","")!="":
		g.bench.begin(e.tool)
	else: collect()

func collect():
	var s=g.s
	var id=s.temp.get("pending","")
	var e=spot_from_id(id)
	if e.is_empty(): return_field(); return
	if not s.temp.seen.has(id): s.temp.seen.append(id)
	if e.has("note"): g.flow.obtain(e)
	if e.get("action","")=="valve":
		g.files.earn("home")
		g.flow.next()
		return
	if e.get("action","")=="bag":
		return_field()
		return
	if s.chapter=="001" and e.get("id","")=="body": g.flow.set_shot("bodycg")
	if s.chapter=="001" and e.get("id","")=="chair": g.flow.set_shot("clamp")
	g.flow.talk(e.get("lines",[]),"field")

func return_field():
	var s=g.s
	if g.flow.active().get("privacy25",false):s.loc=g.flow.active().loc
	s.temp.pending=""
	s.mode="field"
	s.bag={}
	g.fade_cut(.24)
	g.reset_focus()
	if ready_to_exit() and not s.temp.get("done",false):
		g.notify(g.flow.active().get("ready_message","关键位置已核对。还可以继续检查现场。"))
		s.temp.done=true
	g.checkpoint()

func update(dt):
	scene_age+=dt
	if g.s.get("chapter","")=="001":g.bench.low_cloud.update(dt)
	shot_age+=dt
	response.step(dt)
	if g.s.mode!="field": return
	var s=g.s
	field_age+=dt
	scanning=maxf(0,scanning-dt)
	beam=maxf(0,beam-dt*.76)
	if g.flow.active().has("bedtray25"):
		cot().advance(dt)
		return
	if g.environs.roaming():
		g.environs.lane.update(dt)
		return
	var r=bg_rect(s.bg)
	var walk_dir=0.
	if not g.is_replay:
		walk_dir=float(Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT))-float(Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT))
		if Input.is_joy_known(0):
			var axis=Input.get_joy_axis(0,JOY_AXIS_LEFT_X)
			if absf(axis)>.26: walk_dir=signf(axis)
	if g.flow.active().get("tablelens25",false) and lens25().active():
		lens25().advance(walk_dir,r,dt)
		return
	if g.flow.active().get("linkup25",false):
		cot().track(walk_dir,r,dt)
		return
	if walk_dir!=0:
		puppet.stop()
		target=-1.
		approaching=""
		manual=true
	var speed_limit=463. if g.street.roaming() else 365.
	var desired=walk_dir*speed_limit
	var remaining=.0
	if target>=0:
		remaining=(target-s.stage_x)*r.size.x
		desired=signf(remaining)*minf(speed_limit,sqrt(2.*2120.*absf(remaining)))
	stroll_speed=puppet.locomotion(dt,stroll_speed,desired,1840.,2315.)
	if absf(stroll_speed)<.01 and absf(desired)>.01:s.facing=1 if desired>.0 else -1
	var move=dt*stroll_speed
	var before=s.stage_x
	if target>=0 and (absf(remaining)<.73 or absf(move)>=absf(remaining) and move*remaining>.0):
		s.stage_x=target
		stroll_speed=.0
	else:
		s.stage_x=clampf(s.stage_x+move/r.size.x,.045,.955)
	walking=absf(before-s.stage_x)*r.size.x>.001
	if not walking:stroll_speed=.0
	if walking:
		s.facing=1 if s.stage_x>before else -1
		stride+=absf(s.stage_x-before)*r.size.x/(r.size.y*actor_size(residence(s.bg))*.99)
	elif target>=0 and s.stage_x==target:
		target=-1.
		if approaching!="":
			var e=spot_from_id(approaching)
			if e.is_empty():
				approaching=""
			else:
				s.facing=1 if e.at[0]>=s.stage_x else -1
				if not puppet.ready_at_object(s.facing) and not e.get("plain",false) and not s.temp.seen.has(approaching):
					target=s.stage_x
				elif e.get("plain",false) or s.temp.seen.has(approaching) or not puppet.perform("inspect_"+approaching,Vector2(e.at[0],e.at[1]),e.get("view_only",false)):
					var id=approaching
					approaching=""
					approach_done(id)
					return
	puppet.stride_update(dt,(s.stage_x-before)*r.size.x,r.size.y*actor_size(residence(s.bg)))
	if puppet.finished():
		var id=approaching
		puppet.stop()
		approaching=""
		approach_done(id)
		return
	puppet.desired=.0
	if not walking and not puppet.inspection:
		var now=nearby()
		if now!="":
			var here=spot_from_id(now).at
			if (here[0]-s.stage_x)*s.facing>0: puppet.desired=clampf((here[1]-.375)*.6,-.17,.23)
	if not walking and puppet.still_time>.1:manual=false
	var delta_px=(s.stage_x-before)*r.size.x
	camera=framing.follow(camera,s.stage_x,delta_px,r.size.x,72.,dt,g.cfg.motion)

func drizzle(bounds,density=100,intensity=1.0,rate=1.):
	if not g.cfg.motion: return
	for k in range(density):
		var frac=fmod(641.13*k,933.)/933.
		var v=fmod(319.72*k,461.)/461.
		var hgt=4.+frac*frac*22.
		var x=bounds.position.x+frac*bounds.size.x
		var y=bounds.position.y+fposmod(g.time*rate*(.22+v*.67)+k*1.282,bounds.size.y*.002)*(bounds.size.y-hgt)/(bounds.size.y*.002)
		ln(x,y,x-1.8,y+hgt,fade(Color("bbe8f3"),(.035+v*.12)*intensity),.82)
		if k%11==0: disc(x-1.8,y+hgt,1.2,fade(LIT,.23*intensity))

func dust(bounds,tint_c,amt=36):
	if not g.cfg.motion: return
	for k in range(amt):
		var dx=fposmod(k*473.7+g.time*(10+k%8)*.66,bounds.size.x)
		var dy=fposmod(k*127.2+g.time*(2+k%11)*-.75,bounds.size.y)
		var a=.14+.13*sin(k*9.+g.time)
		disc(bounds.position.x+dx,bounds.position.y+dy,.7+fmod(k*3.71,1.4),fade(tint_c,a))

func path_latch(p,w):
	ln(p.x-w,p.y-w*.5,p.x+w,p.y+w*.5,DEEP,w*.74)
	ln(p.x-w,p.y-w*.5,p.x+w,p.y+w*.5,PAPER,w*.46)
	dia(p.x,p.y,w*.33,SUN)
var polar_lens
var sea_director
func shore():
	if not sea_director:sea_director=preload("res://world/shore25.gd").new(g)
	return sea_director

var ballot_scene
var proof_view
func paper_fit():
	if not proof_view:proof_view=preload("res://world/pressproof25.gd").new(g)
	return proof_view

func poll_room():
	if not ballot_scene:ballot_scene=preload("res://world/pollroom25.gd").new(g)
	return ballot_scene

func ice_bay():
	if not polar_lens:polar_lens=preload("res://world/ice_bay25.gd").new(g)
	return polar_lens

var final_director
func homecoming():
	if not final_director:final_director=preload("res://world/homecoming25.gd").new(g)
	return final_director

var dark_director
func night_shift():
	if not dark_director:dark_director=preload("res://world/blackout25.gd").new(g)
	return dark_director

var dock_director
func dock():
	if not dock_director:dock_director=preload("res://world/orbital25.gd").new(g)
	return dock_director

func room_fx(id,r,shade=Color.WHITE):
	if (id in ["emulsionglass20","bookkeep20","quayframe20","weft20"] and g.s.get("chapter","")=="084") or (id=="silverbook" and g.s.get("chapter","")=="086") or id in ["coverdesk25","clearance25","mendingbay25","linerroom25","switchlid25","eastpier25","emergentmail25","countersealed25","countervacant25","stairfive25","greytable25","relaydrawer25","exhibithall25","freightramp25","windreceiver25","emergency25","civicstairs25","nightdrug25","dockaid25","policebay25","courtyard25","twinrise25"] or (id=="souparcade25" and g.s.get("chapter","")=="078") or (id in ["coldgate20","wick20","floodreel25"] and g.s.get("chapter","") in ["076","079"]):
		night_shift().instruments(id,r,shade)
		return
	if id in ["portseals25","porthaven25","portlanes25","portclinic25","portbinding25","portbirth25","portglass25","portscope25","portsignal25","portthermal25","portatlas25","portledger25","ringcargo25","ringberth25b","ringfolio25","ringprivacy25","portfront25","portmail25","portbook25","portfull25","portpetition25","portinn25","portrelay25","portinterview25","portcare25","portconsent25","portindex25","portdelivery25","portgarden25","portaccess25","stitchroom20"]:
		dock().lab(id,r,shade)
		return
	if id in ["routelab25","rainrail25","routevault25"]:
		shore().relay_room().screen(id,r,shade)
		return
	if id in ["seaclerk25","stilllab25","riverstove25"] and g.s.get("chapter","")=="060" and g.flow.active().has("service25"):
		shore().escort().service_table(id,r,shade)
		return
	if id=="passage25" or (id=="hengroom25" and g.s.get("chapter","")=="060" and g.flow.active().has("transport25")):
		shore().escort().devices(id,r,shade)
		return
	if id in ["frostdock25","frostlane25","frostbench25"]:
		shore().south().devices(id,r,shade)
		return
	if id in ["checkin25","riverfish25","spares25"] or (id=="hengroom25" and g.s.get("loc","")=="宁川 · 江北双接收柜"):
		shore().bridge().devices(id,r,shade)
		return
	if id=="loadbank25":
		shore().motor().ramp(r,shade)
		return
	if id in ["brakerack25","baycorrect25","trainingshell25","northdepot25","canalpressure25","canalrepair25","canaltest25","quayshuttle25"]:
		shore().equipment(id,r,shade)
		return
	if id in ["wutong25","eastgate25","palminn25","warmalley25","stilllab25","stilldesk25","stillexit25","hengroom25","drywell25","seaclerk25","baycourt25","wardturn25"]:
		shore().equipment(id,r,shade)
		return
	if id=="nightseal25":id="deeplast20"
	if id in ["verdictbay25","northroad25"]:
		poll_room().devices(id,r,shade)
		return
	if id=="nightroll25":id="rolltest20"
	if id=="nightticket25":id="northticket"
	if id in ["northforum25","westrail25"]:
		g.cases.writ.gate().devices(id,r,shade)
		return
	if id in ["ballotdoor25","relayvote25","nightbooth25","huainight25","fleetdesk25","fleetout25","quorumbay25","tideshelf25","proxyvault25","rollporch25","clerkbay25"]:
		poll_room().devices(id,r,shade)
		return
	if id in ["heatgarden25","dyewaste25","seedtransit25","seedopen25","nurseryphoto25"]:
		cot().instruments(id,r,shade)
		return
	if id in ["deedhall25","hearingloop25","triagevault25","beaconbay25"]:
		ice_bay().station(id,r,shade)
		return
	if id=="navbridge25":
		ice_bay().deck(r,shade)
		return
	if id=="readbay25":
		ice_bay().bay(r,shade)
		return
	if id in ["hollycourt25","eclipsegallery25"]:
		inquiry().court_light(r,id=="hollycourt25")
		return
	if id=="swornbay25":
		inquiry().desks(r)
		return
	if id=="duo1":g.partners.workshop.lunch.layer(r,shade)
	var sec=g.time if g.cfg.motion else 0.
	layer.light_cycle(id,sec,r)
	if home_scene and home_scene.ambient(id,r,sec):return
	if id=="harbor": layer.railway(scene_age,r,shade)
	if id=="street" and g.cfg.motion: layer.street_flow(sec,r)
	if id=="signalspine":
		layer.wavelets(r,sec,Vector2(.51,.467),Vector2(.121,.029),Color("f49fa5"),19)
		layer.passing(r,sec,.294,.548,.721,SUN,16.,1.21)
		var pos=r.position+r.size*Vector2(.614,.611)
		if g.s.get("flags",{}).has("097.hand_fit"):
			var end=r.size.y*.011
			path_latch(pos,end)
	if id=="gingkohall":
		layer.passing(r,sec,.135,.301,.511,Color("d6f8ff"),17.,1.68)
		var v=r.position+r.size*Vector2(.124,.283)
		var dim=r.size.y*.014
		rect(v.x-dim*.65,v.y-dim*.28,dim*1.18,dim*.77,Color("497cbb"))
		var dot=r.position+r.size*Vector2(.936,.513)
		ln(dot.x,dot.y,dot.x,dot.y+dim,PAPER,1.15)
	if id=="mandateroom":g.bench.assay.tribunal.room(r,sec)
	if id=="tugstern":g.bench.assay.dock.room(r,sec)
	if id=="claimport":g.bench.assay.dock.booth(r,sec)
	if id=="mintdeck":g.bench.assay.tutor.room(r,sec)
	if id=="assayhall":
		var seen_records=[]
		for k in ["clock","med","cut"]:
			if g.s.ev.has(k):seen_records.append(k)
		g.bench.assay.field(r,seen_records,sec)
	if id in ["feeport","mealport"]: g.slip.local_jobs.room(id,r,shade,sec)
	if id=="cargo":
		var light=r.position+r.size*Vector2(.375,.14)
		var signed=g.s.flags.has("001.rkstamp") and not (g.s.mode=="talk" and g.flow.active().get("id","")=="rkstamp")
		var p=Color("ffae38") if signed else Color("fa4745")
		var clear=signed and g.s.mode=="talk" and g.s.line>=2
		var u=(smoothstep(.45,2.58,g.flow.char_time) if g.cfg.motion else 1.) if clear else 0.
		var pos=r.position+r.size*Vector2(lerpf(.374,.152,u),.792)
		var span=r.size.x*.154
		gradient(pos.x-span*.54,pos.y-6.,span*1.08,13.,fade(DEEP,.53),fade(DEEP,0.))
		g.slip.rail.chassis(pos.x,pos.y,span,shade)
		disc(light.x,light.y,r.size.y*.0105,p)
		disc(light.x-r.size.y*.002,light.y-r.size.y*.003,r.size.y*.0035,PAPER)
		disc(light.x,light.y,r.size.y*.024,fade(p,.13+.06*sin(sec*3.3)))
		if g.cfg.motion:
			for i in range(3):
				var h=fposmod(sec*.072+.333*i,1.)
				var base=r.position+r.size*Vector2(.904+.074*h,.337)
				ln(base.x,base.y,base.x-r.size.x*.011,base.y+r.size.y*.178,fade(PAPER,sin(PI*h)*.1),r.size.x*.004)
	if id in ["loft","kitchen","quietroom","threebowls"]:
		if id=="loft":
			drizzle(Rect2(r.position+r.size*Vector2(.385,.004),r.size*Vector2(.5,.37)),65,.49,.7)
			layer.wavelets(r,sec,Vector2(.647,.429),Vector2(.155,.049),Color("c1e2fe"),17)
		else:
			var storm=id in ["quietroom","threebowls"]
			if storm: drizzle(Rect2(r.position+r.size*Vector2(.262,.0),r.size*Vector2(.26,.397)),74,.52,.85)
			for j in range(2):
				var pt=r.position+Vector2(.389+.031*j,.029)*r.size
				var v=pow(maxf(.0,sin(sec*2.89)),5.)
				disc(pt.x,pt.y,8.5,fade(RED,.32*v))
				disc(pt.x,pt.y,2.,fade(PAPER,.9*v))
			layer.wavelets(r,sec,Vector2(.392,.417),Vector2(.125,.039),Color("a9c8ea"),13)
		dust(Rect2(r.position+r.size*Vector2(.37,.25),r.size*Vector2(.26,.32)),SUN,22)
	elif id=="morgue" or id=="clinic":
		dust(Rect2(r.position+r.size*Vector2(.29,.20),r.size*Vector2(.36,.49)),PAPER,26)
		if id=="morgue":
			var a=r.position+r.size*Vector2(.185,.572)
			disc(a.x,a.y,7,fade(SUN,.6+.32*sin(sec*2.)))
			var t=r.position+r.size*Vector2(.710,.481)
			var xx=fposmod(sec*.7,1.)
			ln(t.x-32+63*xx,t.y-15,t.x-32+63*xx,t.y+15,fade(MINT,.63),1.6)
			var lm=r.position+r.size*Vector2(.406,.42)
			poly([lm-Vector2(17,6),lm+Vector2(18,0),lm+Vector2(155,190),lm+Vector2(-82,190)],fade(LIT,.035+.012*sin(sec*4.)))
	elif wet.has(id): drizzle(Rect2(0,0,W,H),130,.72,1.38)
	elif id=="waiting": dust(Rect2(655,32,838,549),PAPER,64)
	else: dust(Rect2(0,75,W,H-155),PALE,40)

func draw_walker(r):
	var s=g.s
	var foot=r.position+Vector2(s.stage_x,GROUND.get(residence(s.bg),.846))*r.size
	actor=foot
	var n=FRAMES[int(floor(stride*FRAMES.size()))%FRAMES.size()] if walking else 0
	var a=WALK[n]
	var hh=actor_size(residence(s.bg))*r.size.y
	var st=hh/441.
	var mod=Color("dbe6ee") if s.bg in ["loft","morgue","well","archive"] else Color("eee9df")
	if s.bg in ["blackout","well","relay"]: mod=Color("9db2c7")
	if s.bg=="archive":
		var key=residence(s.bg)
		match key:
			"folio20","concord20","charter20","riveratlas20":mod=Color(1.10,1.04,1.025,1.)
			"portfilm20","suture20","rolltest20","deputy20","oversize20","origin20":mod=Color(1.06,1.,.95,1.)
			"coldgate20","wick20","emulsionglass20","wellmouth20":mod=Color(.912,.983,1.083,1.)
			"greytide20":mod=Color(1.08,.99,.95,1.)
			"phonotheque20","register20","starplate20","starstack20":mod=Color(.97,.993,1.061,1.)
			_:mod=Color(.965,.977,1.008,1.)
	var offs=(a[4]-a[0]) if s.facing==1 else (a[0]+a[2]-a[4])
	var breathe=sin(g.time*2.)*1.15 if g.cfg.motion and not walking else 0.
	var dest=Rect2(foot.x-offs*st,foot.y-(a[5]-a[1])*st+breathe,a[2]*st,a[3]*st)
	g.draw_set_transform(foot,0,Vector2(1.,.132))
	for k in range(5): disc(0,0,hh*(.108+k*.022),fade(DEEP,.18-k*.024))
	g.draw_set_transform(Vector2.ZERO)
	if puppet and g.has_tex("articulation"):
		puppet.draw_actor(foot,hh,mod,g.cfg.motion)
		return
	image_part("walker",Rect2(a[0],a[1],a[2],a[3]),dest,mod,s.facing<0)

var home_scene
func residence(id):
	if not home_scene:home_scene=preload("res://world/residential.gd").new(g)
	return home_scene.choose(id)
	
# This wall unit has the same pleats as the bed vent. The reference frame
# remains in view until the element warms. Soup and tools do not teleport.
func heater_panel(r):
	var lit=g.s.key!="soup" or g.s.line>=9
	var phase=1. if not g.cfg.motion or g.s.key!="soup" or g.s.line>9 else smoothstep(.11,1.37,g.flow.char_time)
	var power=(phase if lit else .0)
	var c=r.position+r.size*Vector2(.0346,.686)
	var pulse=.62+.38*sin(g.time*5.) if g.cfg.motion else .78
	if power>0.:
		var t=g.tex("kitchen")
		var frac=Vector2(.121,.798)
		var size=t.get_size()*frac
		image_part("kitchen",Rect2(Vector2.ZERO,size),Rect2(r.position,r.size*frac),fade(Color.WHITE,power))
		for j in range(4):
			disc(c.x,c.y,r.size.y*(.047+.03*j),fade(Color("ffa84c"),power*(.058-j*.009)))
		gradient(r.position.x,c.y-68.,r.size.x*.51,176,fade(Color("ffb573"),.2*power),fade(SUN,.0),true)
	if power<1.:
		disc(c.x,c.y,12.,fade(RED,(1.-power)*.36*pulse))
		disc(c.x,c.y,2.9,fade(Color("f76944"),(1.-power)*pulse))

func draw_field():
	var s=g.s
	var b=g.flow.active()
	if b.has("bedtray25"):
		cot().paint(b)
		return
	var r=bg_rect(s.bg)
	var usage=residence(s.bg)
	if usage=="recordslate25" and b.get("sealed25",false):
		var full=g.tex(usage).get_size()
		image_part(usage,Rect2(full*Vector2(.0,.141),full*.75),r)
	else:draw_tex(usage,r.position.x,r.position.y,r.size.x,r.size.y,Color("bfcee6") if usage=="loft" else Color.WHITE)
	room_fx(usage,r)
	g.exhibits.draw_layer(usage,r,b.spots,s.temp.seen)
	var linkup=b.get("linkup25",false)
	var desk=b.get("tablelens25",false) and lens25().active()
	if linkup:cot().monitor(r)
	elif desk:lens25().draw_cursor(r)
	else:draw_walker(r)
	gradient(0,0,W,155,fade(DEEP,.92),fade(DEEP,0.))
	gradient(0,736,W,164,fade(DEEP,0.),fade(DEEP,.92))
	hit("floor",0,99,W,692)
	pos.clear()
	var essential=0
	var got=0
	var offleft=false
	var offright=false
	var near=nearby()
	for e in b.spots:
		var flag=s.temp.seen.has(e.id)
		if not e.get("optional",false):
			essential+=1
			if flag: got+=1
		var a=r.position+Vector2(e.at[0],e.at[1])*r.size
		pos[e.id]=a
		if desk and (a.y<109. or a.y>775.):continue
		if a.x<40. or a.x>1560.:
			if not flag:
				if a.x<40.: offleft=true
				else: offright=true
			continue
		var token="spot:"+e.id
		var rx=clampf(a.x,65,1535)
		var active=hit(token,rx-57,maxf(a.y-52,99.) if desk else a.y-52,114,minf(110.,790.-maxf(a.y-52,99.)) if desk else 110)
		if desk and lens25().dragged:continue
		if desk and lens25().level>0:
			if active or scanning>.001:
				var mark=e.get("label",e.name)
				var width_=measure(mark,18)+36.
				var flip=a.x+101.+width_>1545.
				var dx=-1. if flip else 1.
				var label_left=a.x+dx*83.-(width_ if flip else 0.)
				var label_top=a.y-73. if a.y>193. else a.y+36.
				var c=MINT if flag else SUN
				rect(label_left,label_top,width_,35,fade(DEEP,.89))
				center(mark,label_left,label_top+25,width_,18,c)
				ln(label_left,label_top+35,label_left+width_,label_top+35,c,1.2)
				ln(a.x+44.*dx,a.y,a.x+83.*dx,label_top+18.,c,1.35)
				if scanning>0.:hit(token,label_left,label_top,width_,35)
			continue
		var close=e.id==near
		# No discovery badge over the finger, face or specimen during contact.
		# Keep the original hit target for players who wish to redirect.
		if handling():continue
		var focus=close or active or scanning>.001 or e.id==approaching
		var optional=e.get("optional",false)
		var col=SUN if not optional else PAPER
		if flag: col=fade(MINT,.68)
		var blink=(1.+sin(g.time*3.+a.x*.01))*.5 if g.cfg.motion else .3
		var radius=12. if focus else 8.
		if not (g.cfg.help or focus or flag):
			disc(a.x,a.y,2.+blink,PAPER)
			continue
		disc(a.x,a.y,radius+6.,fade(DEEP,.70))
		dia(a.x,a.y,radius,col,false)
		if not flag:
			dia(a.x,a.y,4,col)
			circle(a.x,a.y,radius+6+blink*8.,fade(col,(1.-blink)*.46))
		else:
			ln(a.x-4,a.y,a.x-1,a.y+3,col,2.)
			ln(a.x-1,a.y+3,a.x+6,a.y-4,col,2.)
		if focus:
			var label=e.get("label",e.name)
			var tw=measure(label,18)+36
			var left=clampf(a.x-tw*.5,18,W-tw-18.)
			var ty=a.y-67 if a.y>161 else a.y+36
			if e.id=="boots" or (desk and a.y<175.): ty=a.y+36
			rect(left,ty,tw,34,fade(DEEP,.9))
			ln(left,ty+34,left+tw,ty+34,col,1.2)
			center(label,left,ty+24,tw,18,col)
			hit(token,left,ty,tw,34)
	if handling():
		# A strong silhouette matters here more than a redundant second label.
		return
	if beam>0. and g.cfg.motion:
		var px=(1.-beam)*W
		gradient(px-155,112,155,H-218,fade(MINT,0.),fade(MINT,.15),true)
		ln(px,112,px,H-106,fade(MINT,.5),1.5)
	for side in [0,1]:
		if (side==0 and offleft) or (side==1 and offright):
			var cx=39+1522*side
			disc(cx,435,25,fade(DEEP,.68))
			arrow(cx,435,SUN,1.12,side==0)
			hit("floor",cx-31,395,62,80)
	# A linear floor strip doubles as a navigator for points outside the camera.
	rect(49,802,608,68,fade(DEEP,.76))
	txt("检视" if desk else "机位" if linkup else "现场",68,830,18,LIT,"bold")
	txt("%02d / %02d"%[got,essential],68,854,14,DIM,"mono")
	ln(157,837,631,837,LINE,1.8)
	# Different shelves can occupy the same horizontal coordinate.
	# Give every clue its own 26px target even while it's off camera.
	var ordered=b.spots.duplicate()
	ordered.sort_custom(func(a,b2):return (a.at[0]<b2.at[0] if a.at[0]!=b2.at[0] else a.at[1]<b2.at[1]))
	var last=126.
	for k in range(ordered.size()):
		var v=ordered[k]
		var px=157+v.at[0]*474
		var high=631.-29.*(ordered.size()-1-k)
		for k2 in range(k+1,ordered.size()):
			px=minf(px,157.+(v.at[0]+ordered[k2].at[0])*237.-14.5*(k2-k))
		var xx=clampf(px,last+29.,high)
		last=xx
		var name="spot:"+v.id
		var color=MINT if s.temp.seen.has(v.id) else (PAPER if v.get("optional",false) else SUN)
		var hovering=hit(name,xx-13,811,26,53)
		if absf(xx-157-v.at[0]*474)>1.:
			ln(157+v.at[0]*474,851,xx,842,fade(color,.5))
		dia(xx,837,7 if hovering else 5,color,not s.temp.seen.has(v.id))
		if hovering:
			var label=v.get("label",v.name)
			var tw=measure(label,18)+38.
			rect(xx-tw*.5,765,tw,36,fade(DEEP,.94))
			center(label,xx-tw*.5,790,tw,18,color)
			ln(xx,801,xx,818,color)
	var x1=157+474*s.stage_x
	poly([Vector2(x1,829),Vector2(x1-6,818),Vector2(x1+6,818)],MINT)
	rect(x1-1,831,2,16,MINT)
	tab("scan","Q","扫视",692,816,108)
	if desk:lens25().draw_tools(near);return
	if ready_to_exit(): pill("leave",("E    " if linkup else "")+b.get("exit","离开现场"),1268,807,275,56,true)
	elif near!="":
		pill("act","E    "+spot_from_id(near).get("label",spot_from_id(near).name),1250,807,293,56,true)
	else:
		fit("A / D  移镜     ·     点击物件调阅" if linkup else "A / D  移动     ·     点击物件靠近",1106,845,435,19,PALE,"ui",1)
	if g.s.chapter=="001" and g.s.beat==2 and field_age<9.:
		gradient(44,106,655,52,fade(DEEP,.86),fade(DEEP,0),true)
		txt("点击光点调查，或用 A / D 行走、E 检查。",66,139,19,PAPER)



func in_home():
	if g.s.get("bg","")=="homeport" and g.s.chapter=="015" and "白序家" in g.s.loc:return true
	if g.s.is_empty() or g.s.bg not in ["loft","kitchen","quietroom"]: return false
	var site=g.s.get("loc","")
	if "家门口" in site or "陆家" in site or "余家" in site: return false
	if "白序家" in site or "白序的桌" in site or "旧港公寓" in site: return true
	if g.s.chapter=="100":return "两人的家" in site or "新住处" in site or "合住后" in site
	if g.s.chapter=="097":return "新窗框的厨房" in site or "两人的晚饭" in site
	return g.s.chapter=="001" and (g.s.beat<=3 or g.s.key in ["visit_1","soup","room_egg","room_decision","room_secret"])

func portrait_info(who,emotion,album=false):
	if not album and g.s.get("chapter","")=="073":
		if who=="现场引导":who="三合口引导员"
		elif who=="司机":who="三合口送药员"
	if who=="旅客邬梅":who="邬梅"
	if who=="护士" and not album and g.s.get("chapter","")=="058":who="宁川接诊护士"
	if who=="班长沈湄":who="沈湄"
	if who=="车工耿津":who="耿津"
	if who=="理赔主任仲聿":who="仲聿"
	if who=="负责干柜的苟艾":who="苟艾"
	if who=="诊所护工邵伶":who="邵伶"
	if who=="颜雯":who="清洁员颜雯"
	if who=="书记员" and not album and g.s.get("chapter","") in ["054","056"]:who="宁川书记员"
	if who=="门房" and not album:
		match g.s.get("chapter",""):
			"053":who="静水门房"
			"056","057":who="北岸门房"
	var index=0
	if emotion in ["focus","shock"]: index=1
	if emotion in ["soft","eyes"]: index=2
	if who=="x":
		var cuts=[0.,620.,1267.,1902.]
		if g.s.get("key")=="soup" and g.s.line==1:index=0
		# Explicitly direct the reactions in the shaft and recovery ward.
		# The wink is a greeting, never the default response to testimony.
		if not album and (index==0 or g.s.get("loc","") in ["深井 · 三号平台外桥","深井 · 盲井上层栈桥"]):
			# Only the early domestic tease deliberately uses the wink.
			if not (g.s.get("chapter","")=="001" and g.s.get("key","")=="soup" and g.s.line==1):
				index=1
		return ["red23",Rect2(cuts[index]+1,0,cuts[index+1]-cuts[index]-2,825),false]
	if who in ["b","j"] and ((g.s.get("chapter","")=="030" and g.s.ev.has("actual")) or (g.s.get("chapter","") in ["031","034","035","036","037"] and g.flow.active().get("at_cot25",false))):
		var event=g.flow.active().get("wardrobe","")
		# The station takes custody of wet layers at triage. An optional inquiry
		# on the far side of the same curtain must not change anyone's clothes.
		var cel="after"+who+"30"
		if g.has_tex(cel):
			var edges=[0,618,1269,1902] if who=="b" else [0,622,1285,1902]
			if who=="b":
				if event in ["sign","receipt"] or (event=="rail" and g.s.line in [3,7]):index=1
				elif event=="rail" and g.s.line in [1,2]:index=0
				elif event in ["lock","seat"]:index=0
			else:
				if event=="receipt" or (event=="rail" and g.s.line in [3,4,6]):index=1
				elif event=="rail" and g.s.line<3:index=0
			return [cel,Rect2(edges[index]+2,0,edges[index+1]-edges[index]-4,g.tex(cel).get_height()-3),false]
	if g.s.get("chapter","")=="100" and who in ["b","j"]:
		residence(g.s.bg)
		var alt=home_scene.home_cel(who,index)
		if not alt.is_empty():return alt
	if who=="b" and in_home() and g.s.chapter=="001" and (g.s.beat<=3 or g.s.key=="visit_1") and g.has_tex("bsleep"):
		var ends=[0.,623.,1277.,1902.]
		if index==2 and g.s.key not in ["room_egg","room_decision","room_secret","visit_1"]: index=0
		return ["day23",Rect2(ends[index],0,ends[index+1]-ends[index],g.tex("bsleep").get_height()-2),false]
	if who in ["b","j","x"]:
		if in_home() and who in ["b","x"] and g.has_tex(who+"home"):
			var a1=[0.,625.,1261.,1902.] if who=="b" else [0.,628.,1263.,1902.]
			if who=="x" and emotion=="soft" and g.s.who=="x" and g.s.key=="soup": index=0 if g.s.line<3 else 1
			var tx=g.tex(who+"home")
			return [who+"home",Rect2(a1[index],0,a1[index+1]-a1[index],tx.get_height()-2),who=="b" and index==1]
		var tex=g.tex(who)
		var a=[0.,619.,1279.,1902.] if who=="b" else ([0.,633.,1267.,1902.] if who=="j" else [0.,633.,1251.,1902.])
		return [who,Rect2(a[index],0,a[index+1]-a[index],tex.get_height()-3),who=="b" and index==1]
	# Generic job labels recur at independent stations.
	if not album:
		if who=="现场引导" and g.s.get("chapter","")!="046":return []
		if who=="申请人" and g.s.get("chapter","")!="048":return []
		if who in ["书记员","议长"] and g.s.get("chapter","") not in ["040","049"]:return []
		if who in ["工务会计","保全员"] and g.s.get("chapter","")!="050":return []
	who=preload("res://game/cabinet.gd").SAME_PERSON.get(who,who)
	var info=cast_data.get(who,PICT.get(who,[]))
	if not info.is_empty():
		var art=info[0]
		var expression=index==1
		if art=="needlecast25":
			match who:
				"孟小芦":expression=emotion=="soft"
				"施庭树":expression=emotion in ["focus","eyes"]
				"唐禾柄":expression=emotion=="focus"
				"敖添雁":expression=emotion in ["soft","focus"]
		if art=="deedcast25":
			expression=emotion in ["soft","focus","shock","eyes"]
			if who=="余禾":
				expression=g.s.who==who and ("书" in g.s.quote or "标签" in g.s.quote)
			if who=="潘循" and ("手印" in g.s.quote or "纸" in g.s.quote or "签收栏" in g.s.quote):expression=g.s.who==who
		if art=="civiccast20":
			# The ring first appears after the box is tipped. She has put it
			# away by the return visit. The other two characters hold no ring.
			if who=="周荻":expression=g.s.chapter=="011" and g.s.beat==4 and g.s.line>=3 and g.s.line<=7
			if who=="江其远":expression=emotion=="soft" or g.s.get("line",0)==6
			if who=="宋管理员":expression=emotion=="focus" or g.s.get("line",0)>=1
		if art.begins_with("residents"): expression=emotion in ["soft","eyes","focus","shock"]
		if info.size()>=3 and expression and g.has_tex(info[2]) and (who!="w" or emotion=="shock"): art=info[2]
		var tex=g.tex(art)
		if not tex: return []
		var x=int(info[1])
		var ab=info[3] if info.size()>3 else [0,631,1300,1920]
		if info.size()>=7:
			var crop=info[6]
			var col=x%(ab.size()-1)
			var y=crop[0]+floori(float(x)/(ab.size()-1))*crop[1]
			return [art,Rect2(ab[col]+2,y,ab[col+1]-ab[col]-4,crop[2]),false]
		if art=="sunhallcast25":
			return [art,Rect2(ab[x]+4,95,ab[x+1]-ab[x]-8,648),false]
		if art=="visitcast25":
			return [art,Rect2(ab[x]+5,93,ab[x+1]-ab[x]-10,675),false]
		if art in ["muster25","rollcast25"]:
			return [art,Rect2(ab[x]+4,98,ab[x+1]-ab[x]-8,648),false]
		if art=="rescuekey25":
			return [art,Rect2(ab[x]+3,97,ab[x+1]-ab[x]-6,623),false]
		if art=="guestfocus": ab=[62,747,1466,2172]
		elif info.size()>4 and art==info[2]: ab=info[4]
		var trim=13 if art in ["relaycrew20","bridgecrew20","residents2","residents2a","residents3","residents3a","residents4","residents4a","residents6","residents6a"] else 1
		return [art,Rect2(ab[x]+trim,0,ab[x+1]-ab[x]-2*trim,tex.get_height()-9),art=="ferrycrew25" and who=="童澈"]
	return []

func portrait(who,emotion,place,active=true,scale=1.,bottom=915,mirror=false):
	var info=portrait_info(who,emotion)
	if info.is_empty(): return
	if face_trace25!=null:face_trace25.append([who,info[0],active])
	var h=804.*scale
	if who=="余禾":h*=.918
	if info[0]=="guestfocus": h*=.911
	if info[0] in ["bhome","bsleep","day23"]: h*=.953
	var a=1. if active else .67
	var shift=acting.offset(who,emotion,place,active)*scale
	var drop=shift.y
	var glide=shift.x
	var w=h*info[1].size.x/info[1].size.y
	var c=Color(a*.995,a,a,1.)
	if g.s.get("bg","") in ["loft","morgue","well","transit","blackout"]: c*=Color(.93,.98,1.,1.)
	if g.s.get("bg","") in ["cafe","kitchen"]: c*=Color(.91,.918,1.) if home_scene and home_scene.last_night() else Color(1.,.92,.835,1.)
	var dst=Rect2(place-w*.5+glide,bottom-h+drop,w,h)
	if not home_scene or not home_scene.portrait_slice(info,dst,c,info[2]!=mirror):
		image_part(info[0],info[1],dst,c,info[2]!=mirror)
	if who in ["孔满枝","季宁渠"] and info[0] in ["residents3","residents3a"]:
		var special=info[0].ends_with("a")
		var uv=(Vector2(1545.,351.) if special else Vector2(1548.,337.)) if who=="孔满枝" else (Vector2(198.,222.) if special else Vector2(209.,163.))
		var p=uv-info[1].position
		if info[2]!=mirror: p.x=info[1].size.x-p.x
		p=dst.position+p*dst.size/info[1].size
		if who=="孔满枝":
			disc(p.x,p.y,4.8,Color("be6c61")*c)
			disc(p.x+3.,p.y+2.,3.5,Color("bd7563")*c)
		else: disc(p.x,p.y,2.9,Color("74352c")*c)
	acting.overlay(who,info,dst,c,info[2]!=mirror,active)

func ambient_frame(id,toned=false):
	var phase=scene_age if g.cfg.motion else 0.
	var pan=.5+.10*sin(phase*.12)
	var zoom=1.075+.008*sin(phase*.11)
	var shade=Color("8f9ba4") if toned else Color.WHITE
	var usage=residence(id)
	if usage=="huainight25":
		zoom=1.73+.019*sin(phase*.17)
		pan=.468
		match g.s.loc:
			"槐安 · 医院后街":pan=.992
			"槐安 · 医院后街夜窗":pan=.601
			"槐安 · 安渡第二医院后门":pan=.011
			"槐安 · 安渡第二医院交班栅":pan=.164
			"槐安 · 安渡医院换班侧廊":pan=.251
			"槐安 · 医院与司法柜共用侧巷":pan=.414
		if not toned:zoom-=.257
	if not g.s.is_empty() and g.s.chapter=="001":
		if id=="loft":
			usage="annex1a" if g.s.key=="wake" else "annex1c" if g.s.key.begins_with("gauge_") or g.s.key=="valve" or g.s.get("bag",{}).get("tool","") in ["gauge","valve"] else "annex1b"
		if id=="kitchen":
			usage="quietroom" if g.s.key in ["soup","protect","allow"] else "lastwindow22"
			if usage=="quietroom":
				pan=.023
				zoom=1.088
		if id=="morgue": usage="annex2a" if g.s.key=="rail" else "annex2c" if g.s.key in ["visitor","after_lu"] else "annex2b"
		if id=="lab" and g.has_tex("annex3b"): usage="annex3b"
		if "门厅公共蒲垫架" in g.s.loc and g.has_tex("reedrack"):
			if g.s.ledger.has("i11_sun"):g.imprint.rack.returned()
			else:g.imprint.rack.establish()
			if toned:rect(0,0,W,H,fade(DEEP,.48))
			return
	if id=="transit" and usage=="transit":
		layer.through_glass(phase,shade)
	elif g.has_tex(usage):
		var plate="galleycell25" if usage=="annex1c" else usage
		var tx=g.tex(plate)
		var scale2=maxf(W/tx.get_width(),H/tx.get_height())*zoom
		var wh=tx.get_size()*scale2
		var area=Rect2((Vector2(W,H)-wh)*Vector2(pan,.46),wh)
		if plate=="recordslate25" and g.flow.active().get("sealed25",false):
			var full=tx.get_size()
			image_part(plate,Rect2(full*Vector2(.0,.141),full*.75),area,shade)
		else:draw_tex(plate,area.position.x,area.position.y,wh.x,wh.y,shade)
		if usage=="kitchen" and g.has_tex("quiettable22"):
			# The same latch is visible from the kitchen throughout the book.
			var panel=Vector2(.829,.0)
			var full=g.tex("quiettable22").get_size()
			image_part("quiettable22",Rect2(panel*full,full*(Vector2.ONE-panel)),Rect2(area.position+wh*panel,wh*(Vector2.ONE-panel)),shade)
		if usage=="lastwindow22":
			drizzle(Rect2(area.position+wh*Vector2(.43,.0),wh*Vector2(.43,.486)),136,.81,.88)
			drizzle(Rect2(area.position+wh*Vector2(.323,.0),wh*Vector2(.051,.241)),21,.79,.83)
			if g.cfg.motion:
				layer.wavelets(area,phase,Vector2(.441,.39),Vector2(.39,.096),Color("fcc088"),49)
				layer.passing(area,phase,.378,.704,.835,Color("ffd592"),15.,1.06)
				layer.glow(area,phase,.543,.074,Color("fb5d47"),.014,4.5)
				layer.glow(area,phase,.602,.104,Color("fb5d47"),.014,4.5)
				dust(Rect2(area.position+wh*Vector2(.32,.42),wh*Vector2(.285,.211)),SUN,12)
		elif usage.begins_with("annex"):
			if usage in ["annex1a","annex1b"] and g.s.chapter=="001" and g.s.get("date","")=="11842.10.13" and g.s.get("clock","") in ["04:40","05:06"]:
				g.bench.low_cloud.pane(area,0 if usage=="annex1a" else 1,shade)
			if usage=="annex1b":
				drizzle(Rect2(area.position+wh*Vector2(.33,.015),wh*Vector2(.646,.36)),65,.52,.55)
			elif usage=="annex1c":directing.cabinet(area,shade)
			elif usage=="annex2a": g.environs.lane.show_prints(area,0,shade)
			elif usage=="annex2b": g.environs.lane.show_prints(area,1,shade)
			elif usage=="annex2c": g.environs.lane.show_prints(area,2,shade)
			dust(Rect2(0,0,W,630),PAPER,24)
		else:
			room_fx(usage,area,shade)
			if usage=="quietroom":
				heater_panel(area)
				if g.s.key!="soup" or g.s.line>=7:supper.still.resting_bowl(area,shade)
	if id=="morgue" and g.s.key=="rail" and g.cfg.motion: layer.shutters(phase)
	if usage=="loft": rect(0,0,W,H,fade(Color("0a2355"),.235))
	if toned: rect(0,0,W,H,fade(DEEP,.25))
	gradient(0,0,W,175,fade(DEEP,.76),fade(DEEP,0))
	gradient(0,H-230,W,230,fade(DEEP,0.),fade(DEEP,.93))

func record_card(who):
	var s=g.s
	var t=1.-clampf(g.flow.char_time*2.9,0.,1.) if g.cfg.motion else 0.
	var y=171+t*t*74.
	var x=439.
	g.draw_set_transform(Vector2(x+375,y+184),-.039+t*.082)
	var ink=Color("172d3d")
	rect(-358,-165,755,387,fade(DEEP,.6))
	rect(-373,-182,752,383,Color("a9b5b3"))
	rect(-376,-189,752,383,Color("eee5d4"))
	rect(-376,-189,12,383,Color("338483"))
	frame(-348,-167,707,336,fade(ink,.35),1.)
	txt("回    联", -316,-102,37,ink,"title")
	txt("WJ     /     "+s.chapter+"      ·      "+str(s.date),-313,-67,16,ink,"mono")
	ln(-314,-48,316,-48,fade(ink,.42),1.2)
	var info=portrait_info(who,"calm")
	var px=-313
	if not info.is_empty():
		var q=info[1]
		var w=q.size.x*153./q.size.y
		rect(px-2,-26,w+4,157,Color("b8c6c5"))
		image_part(info[0],q,Rect2(px,-24,w,153.),Color("e2dbca"),info[2])
		px+=w+28
	var title=g.flow.names.get(who,who)
	txt(title,px,10,28,ink,"heading")
	para(s.quote,px,52,315-px,20,30,ink,"serif",4,int(g.flow.visible))
	for i in range(25):
		var w=2.+fmod(127.*i+1.,4.)
		rect(145.+i*7,-135,w,37,fade(ink,.83))
	txt("R   /   "+s.chapter,149,-73,16,ink,"mono")
	g.draw_set_transform(Vector2.ZERO)

func people_without_lead(who,group):
	var current=who if who not in ["n","s"] else g.s.other
	if current=="": return false
	var info=portrait_info(current,"calm")
	if info.is_empty(): return false
	var second=""
	# A cast list includes later entrances, calls and recordings. Only a
	# previously established, on-site interlocutor may be in the reverse shot.
	var s=g.s
	var scene=g.flow.active()
	for i in range(int(s.line)-1,-1,-1):
		var speaker=s.dialogue[i].get_slice("|",0)
		var name=g.flow.names_back.get(speaker,speaker)
		if scene.get("places",{}).has(str(i+1)) or scene.get("switches",{}).has(str(i+1)):break
		if name not in group or name==current or name==s.get("remote",""):continue
		if scene.get("channel",[]).any(func(a):return a[0]<=i and i<=a[1] and a[4]==name):continue
		if not portrait_info(name,"calm").is_empty():
			second=name
			break
	if second=="":
		portrait(current,g.s.face.get(current,"calm"),980 if current!="b" else 631,true,1.066)
	else:
		var anchor="j" if "j" in [second,current] else group[0]
		var main=anchor==current
		portrait(second,g.s.face.get(second,"calm"),1121 if main else 468,false,.957)
		portrait(current,g.s.face.get(current,"calm"),468 if main else 1121,true,1.041)
	return true

func conversation():
	var s=g.s
	# These replies interrupt a location, not a camera setup. In particular
	# the lift, hearing and family inserts cannot own a delayed reply.
	if s.key in ["callback","reunion"] and not g.handling.active():
		var mailbeat=g.flow.active()
		if mailbeat.has("ramp_return25"):
			night_shift().radio_return(s)
			if not g.text_hidden:close_caption(s.who)
			return
		if s.key=="callback" and s.chapter=="003" and g.slip.local_jobs.copies.callback(mailbeat):return
		if not channels:channels=preload("res://world/channels.gd").new(g)
		if channels.follow_up(s,mailbeat):return
	if not g.handling.active() and cinema().scene(s):
		if not g.text_hidden:close_caption(s.who)
		return
	if supper.door.closed(s):
		supper.door.draw_closed()
		if not g.text_hidden:
			close_caption(s.who)
			supper.door.knock("hot")
		return
	if s.chapter=="001" and s.key=="soup" and s.line==4:
		supper.door.draw_case(g.flow.char_time)
		if not g.text_hidden:close_caption(s.who)
		return
	var supper_id=supper.frame_for(s)
	if supper_id!="":
		supper.paint(supper_id,g.flow.char_time)
		if not g.text_hidden:
			close_caption(s.who)
			supper.overlay()
		return
	if g.handling.active():
		g.handling.draw()
		if not g.text_hidden:close_caption(s.who)
		return
	var actor_id=s.who
	var tag_id=s.key
	var is_shot=s.shot!="" and g.has_tex(s.shot) and directing.available(s.shot)
	var partner=s.other
	var only_n=actor_id in ["s","n"]
	var offscreen=false
	if g.flow.active().has("sun25"):
		day().scene(s,g.flow.active())
		if not g.text_hidden:close_caption(actor_id)
		return
	if s.bg in ["homeport","threadatelier25","souparcade25","washvault25"] and g.flow.active().has("tailor25"):
		atelier().scene(s,g.flow.active())
		if not g.text_hidden:close_caption(actor_id)
		return
	var house=residence(s.bg)
	var beat25=g.flow.active()
	if beat25.has("last25") and homecoming().scene(s,beat25,house):
		if not g.text_hidden:close_caption(actor_id)
		return
	if beat25.has("dark25") and night_shift().scene(s,beat25,house):
		if not g.text_hidden:close_caption(actor_id)
		return
	if beat25.has("dock25") and dock().scene(s,beat25,house):
		if not g.text_hidden:close_caption(actor_id)
		return
	if beat25.has("shore25") and shore().scene(s,beat25,house):
		if not g.text_hidden:close_caption(actor_id)
		return
	if beat25.has("rim25") and paper_fit().present(s,beat25):
		paper_fit().draw()
		return
	if beat25.get("soup25",false) and s.key not in ["reunion","callback"]:
		if s.line==5:directing.scene("soupsettle25",5,g.flow.char_time,shot_age)
		else:directing.scene("lampside30",[0,2,1,2,1][int(s.line)],g.flow.char_time,scene_age)
		if not g.text_hidden:close_caption(actor_id)
		return
	if beat25.has("mending25") and mend().bedside(s,int(beat25.mending25)):
		if not g.text_hidden:close_caption(actor_id)
		return
	if beat25.has("deposition25") and actor_id in beat25.deposition25 and s.key not in ["reunion","callback"]:
		if not channels:channels=preload("res://world/channels.gd").new(g)
		channels.deposition(s,beat25.deposition25[actor_id])
		if not g.text_hidden:close_caption(actor_id)
		return
	if beat25.get("linkup25",false) and cot().phone(s,beat25):
		if not g.text_hidden:close_caption(actor_id)
		return
	if beat25.has("bedtray25") and cot().detail(beat25):
		if not g.text_hidden:close_caption(actor_id)
		return
	if beat25.get("hearing36",false) and not is_shot and s.key not in ["reunion","callback"]:
		if not channels:channels=preload("res://world/channels.gd").new(g)
		var playing=channels.cue(s)
		if not playing.is_empty():
			channels.draw_link(playing,s)
			if not g.text_hidden:close_caption(actor_id)
			return
		# First cut of each field inspection belongs to the evidence.
		if not (s.temp.get("pending","")!="" and s.line==0):
			if actor_id in ["b","j"]:
				directing.scene("testimony25",-1 if actor_id=="b" else -2,g.flow.char_time,scene_age)
				if not g.text_hidden:close_caption(actor_id)
				return
			if actor_id not in ["s","n"] and not portrait_info(actor_id,s.mood).is_empty():
				ambient_frame(s.bg,true)
				portrait(actor_id,s.mood,960 if actor_id=="聂辉" else 676,true,1.048,937)
				if not g.text_hidden:close_caption(actor_id)
				return
	if beat25.get("panel31",false) and actor_id not in ["b","j"]:
		cot().station_window(s)
		if not g.text_hidden:close_caption(actor_id)
		return
	if beat25.get("at_cot25",false) and actor_id in ["b","j"] and s.shot=="" and s.chapter not in ["036","037"]:
		directing.scene("lampside30",1 if actor_id=="b" else 2,g.flow.char_time,scene_age)
		if not g.text_hidden:close_caption(actor_id)
		return
	if beat25.get("at_cot25",false) and actor_id not in ["b","j","s","n"] and s.shot=="" and not portrait_info(actor_id,s.mood).is_empty():
		ambient_frame(s.bg,true)
		portrait(actor_id,s.mood,923 if actor_id=="虞暮" else 671,true,1.029,943)
		if not g.text_hidden:close_caption(actor_id)
		return
	if s.chapter in ["028","029","030","032","033","036","037","038"] and ice_bay().insert(s,beat25,house):
		if not g.text_hidden:close_caption(actor_id)
		return
	if beat25.has("examine37") and mend().review(s,beat25):
		if not g.text_hidden:close_caption(actor_id)
		return
	if beat25.has("huai25") and poll_room().scene(s,beat25,house):
		if not g.text_hidden:
			close_caption(actor_id)
			poll_room().controls(s,beat25)
		return
	if house=="registrar25" and g.flow.active().has("registry25"):
		inquiry().office(s,g.flow.active().registry25)
		if not g.text_hidden:close_caption(actor_id)
		return
	if s.chapter=="023" and g.flow.active().get("at_desk25",false):
		directing.scene("deskpair25",10 if s.who=="j" else 9,g.flow.char_time,scene_age)
		if not g.text_hidden:close_caption(actor_id)
		return
	if (house in ["swornbay25","admit25","patientleave25","hollycourt25","eclipsegallery25"] or s.shot in ["arbiter25","courtesy25"] or s.chapter=="022" and g.flow.active().get("door_visit",false)) and inquiry().film(s,house):
		if not g.text_hidden:close_caption(actor_id)
		return
	if s.chapter=="019" and house=="westdock25" and g.flow.active().get("type","")=="echo":
		var step=-4 if g.flow.active().id=="018.familyvoice" else -2
		directing.scene("cabinpair25",step+int(s.line),g.flow.char_time,scene_age)
		if not g.text_hidden:close_caption(actor_id)
		return
	if s.chapter=="017" and s.loc=="中央医疗中心 · 病区电梯" and s.shot=="":
		directing.scene("liftlevel25",6,g.flow.char_time,scene_age)
		if not g.text_hidden:close_caption(actor_id)
		return
	if response.outcome():
		response.scene(g.flow.active().id,true)
		if not g.text_hidden:close_caption(actor_id)
		return
	if s.chapter=="001" and s.bg=="mealport" and only_n and s.line==5 and g.flow.active().get("type","")=="talk" and not s.flags.has("001.rlmeal"):
		var lens=smoothstep(.0,2.3,g.flow.char_time) if g.cfg.motion else 1.
		var w=lerpf(3795.,4640.,lens)
		var area=Rect2(1600-w,397.-w*385./1859.,w,w*846./1859.)
		draw_tex("mealport",area.position.x,area.position.y,area.size.x,area.size.y)
		room_fx("mealport",area)
		if not g.text_hidden:close_caption(actor_id)
		return
	if s.chapter=="001" and s.bg=="feeport" and s.flags.has("001.rpnotice") and only_n and s.line==0:
		var lens=smoothstep(.11,1.82,g.flow.char_time) if g.cfg.motion else 1.
		var w=lerpf(3759.,5086.,lens)
		var dock=Rect2(829-w*.804,423.-w*.455*.478,w,w*.455)
		draw_tex("feeport",dock.position.x,dock.position.y,dock.size.x,dock.size.y)
		room_fx("feeport",dock)
		if not g.text_hidden:close_caption(actor_id)
		return
	if s.chapter=="001" and s.bg=="cargo" and s.flags.has("001.rkstamp") and only_n and s.line==2:
		var lens=smoothstep(.26,2.86,g.flow.char_time) if g.cfg.motion else 1.
		var dock=Rect2(lerpf(-451.,-54.,lens),-514.,3115.,1417.)
		draw_tex("cargo",dock.position.x,dock.position.y,dock.size.x,dock.size.y)
		room_fx("cargo",dock)
		dust(Rect2(127,0,1230,584),SUN,22)
		if not g.text_hidden:close_caption(actor_id)
		return
	if s.chapter=="001" and s.loc=="第三殡仪馆 · 门厅公共蒲垫架" and s.ledger.has("i11_sun") and only_n:
		g.imprint.rack.returned()
	elif is_shot and directing.uses(s.shot):
		directing.scene(s.shot,int(s.line),g.flow.char_time,shot_age)
	elif is_shot and s.shot=="halflinen":
		home_scene.bedding()
	elif only_n and not is_shot and home_scene.closeup(house):
		pass
	elif tag_id.begins_with("gauge_") and only_n and not is_shot and s.bag.get("tool","")=="gauge":
		g.gauge.insert(tag_id)
	elif is_shot or (tag_id in ["keys","oldpen","coat","receipt","bag"]):
		var id=s.shot if is_shot else "bag"
		var t1=minf(1.,shot_age/20.) if g.cfg.motion else .3
		var visible_shot=id
		if id=="wakecg" and g.has_tex("wakeclosed") and (s.line==0 or (s.line==1 and g.flow.char_time<.92)):
			visible_shot="wakeclosed"
		if id=="echocg1" and (s.line>1 or shot_age>.89) and g.has_tex("echocaught"): visible_shot="echocaught"
		if id=="echocg3" and s.line>=7 and g.has_tex("echogaze"):
			var delay=g.flow.char_time if g.cfg.motion else 1.
			if delay>.79: visible_shot="echogaze"
			elif delay>.48 and g.has_tex("echogive"): visible_shot="echogive"
		if id=="saltcg" and s.line==2 and g.has_tex("sip") and g.flow.char_time>.54: visible_shot="sip"
		if id=="watchcg":
			watch(Rect2(0,0,W,H),shot_age)
		elif id=="fishcg" and s.line==0:
			photo(visible_shot,Rect2(0,0,W,H),Color.WHITE,2.56+t1*.53,Vector2(.57,.986))
		elif id=="lucg" and s.line==1:
			var settle=1.-exp(-g.flow.char_time*4.2) if g.cfg.motion else 1.
			photo(visible_shot,Rect2(0,0,W,H),Color.WHITE,2.13+.38*settle,Vector2(.89,1.))
		else:
			photo(visible_shot,Rect2(0,0,W,H),Color.WHITE,1.+.046*t1,Vector2(.4+.16*t1,.26))
		if id!="watchcg" and id!="lucg" and not (id=="fishcg" and s.line==0):
			acting.in_shot(visible_shot,1.+.046*t1,Vector2(.4+.16*t1,.26),shot_age)
		if id in ["wakecg","risecg"]: drizzle(Rect2(1155 if id=="risecg" else 384,0,402 if id=="risecg" else 333,163 if id=="risecg" else 127),36,.75,.51)
		if id=="soupcg":
			drizzle(Rect2(0,0,324,595),61,1.19,1.19)
			drizzle(Rect2(776,0,221,192),26,.98,1.22)
		if id=="saltcg":
			drizzle(Rect2(0,0,341,777),19,.89,.14)
			drizzle(Rect2(1421,0,178,777),16,.85,.13)
		if id=="papercg": drizzle(Rect2(754,0,620,159),41,1.19,1.16)
		if id=="doorcg":
			drizzle(Rect2(214,0,162,458),69,1.22,1.38)
			drizzle(Rect2(1198,0,253,195),41,1.06,1.29)
			steam(Vector2(488,281))
			steam(Vector2(617,272))
			if g.cfg.motion:
				var f=fposmod(shot_age,1.05)/1.05
				var p=Vector2(422.-11*t1,700.+142.*pow(f,3.))
				disc(p.x,p.y,3.+3.*sin(f*PI),fade(Color("ffe4ca"),1.-pow(f,4.)))
				disc(p.x-1,p.y-1.,2.,fade(PAPER,.79))
			if s.line==1 and s.key=="knock":supper.door.draw_opening(g.flow.char_time)
		if id=="bag": g.bench.draw_tag(Rect2(-W*.046*t1*(.4+.16*t1),-H*.046*t1*.26,W*(1.+.046*t1),H*(1.+.046*t1)))
		dust(Rect2(0,50,W,600),PAPER,26)
		if visible_shot=="saltcg": steam(Vector2(903.+t1*7,487.+t1*7))
	else:
		var single=actor_id=="b" and partner==""
		var have_partner=not portrait_info(partner,"calm").is_empty()
		var show_any=not only_n or (s.line>0 and not partner.is_empty())
		if tag_id in ["wake","rail","morning","salt","closing","window","heater","homebook","boots","palm","seal"] and only_n: show_any=false
		if tag_id=="salt": show_any=false
		if actor_id=="s": show_any=false
		if g.environs.active(): g.environs.lane.conversation(show_any)
		elif g.street.active(): g.street.lane.conversation(show_any)
		else: ambient_frame(s.bg,show_any)
		var group=s.get("ensemble",[])
		if not channels:channels=preload("res://world/channels.gd").new(g)
		var cue=channels.cue(s)
		if not cue.is_empty():
			channels.draw_link(cue,s)
		elif tag_id=="reunion" and actor_id not in ["n","s","b","j","x"]:
			record_card(actor_id)
		elif show_any:
			if not only_n and (s.get("remote","")==actor_id or portrait_info(actor_id,s.mood).is_empty()):
				# Do not borrow a different person's face when no actor is on
				# camera. Keep the player's view of the room and name the voice.
				offscreen=true
			elif s.get("solo","")=="" and not group.is_empty() and "b" not in group and people_without_lead(actor_id,group):
				pass
			elif not only_n and actor_id not in ["b",s.get("solo","")] and (not have_partner or partner!=actor_id):
				portrait(actor_id,s.face.get(actor_id,s.mood),1022,true,1.025)
			elif s.get("solo","")!="" and actor_id in [s.get("solo",""),"n"]:
				portrait(s.solo,s.face.get(s.solo,"calm"),617 if s.solo=="b" else 959,true,1.051)
			elif s.get("solo","")!="" and have_partner:
				portrait(s.solo,s.face.get(s.solo,"calm"),420,false,.946)
				portrait(partner,s.face.get(partner,"calm"),1148,true,1.055)
			elif have_partner:
				if actor_id=="b":
					portrait(partner,s.face.get(partner,"calm"),1162,false,.973)
					portrait("b",s.face.get("b","calm"),457,true,1.035)
				else:
					portrait("b",s.face.get("b","calm"),438,false,.96)
					portrait(partner,s.face.get(partner,"calm"),1148,true,1.055)
			elif actor_id=="b" or single:
				portrait("b",s.face.get("b","calm"),567,true,1.056)
		dust(Rect2(0,0,W,H-180),SUN if s.bg in ["kitchen","loft"] else PAPER,30)
	if g.text_hidden: return
	if (is_shot and directing.uses(s.shot)) or s.shot in ["halflinen","predawncg","fishcg","valvecg","datumcg","echocg1","echocg2","echocg3","saltcg","papercg","doorcg","soupcg","risecg"]:
		close_caption(actor_id)
		return
	gradient(0,0,W,122,fade(DEEP,.8),fade(DEEP,0))
	gradient(0,480,W,226,fade(Color("040d16"),0),fade(Color("040d16"),.9 if not g.cfg.contrast else 1.))
	rect(0,706,W,194,fade(Color("040d16"),.9 if not g.cfg.contrast else 1.))
	var centerline=actor_id=="n"
	var bx=145.
	var yy=695.
	if not centerline:
		var cn=g.flow.names.get(actor_id,actor_id)
		var col=SUN if actor_id in ["x","j","l"] else MINT
		ln(bx,yy-14,bx+20,yy-14,col,3.)
		txt(cn,bx+37,yy-4,31,PAPER,"heading")
		var l=measure(cn,31,"heading")
		var subtitle=g.flow.roles.get(actor_id,"")
		if offscreen:
			var origin="远端" if s.get("remote","")==actor_id else "画外"
			subtitle=origin if subtitle=="" else subtitle+"  ·  "+origin
		txt(subtitle,bx+60+l,yy-6,16,col,"ui")
		ln(bx+79+l+measure(subtitle,16),yy-14,W-147,yy-14,fade(PALE,.29))
	else:
		ln(bx,yy-11,W*.5-22,yy-11,fade(PALE,.33))
		dia(W*.5,yy-11,5,LIT,false)
		ln(W*.5+22,yy-11,W-147,yy-11,fade(PALE,.33))
	var fs=[25,29,34][int(g.cfg.size)]
	var face_name="serif" if centerline else "ui"
	var triple=text_lines(s.quote,1281,fs,face_name).size()>=3
	para(s.quote,bx,736. if triple else 752.,1281,fs,40 if triple else 49,PAPER if not centerline else Color("ebeeee"),face_name,3,int(g.flow.visible))
	if g.flow.visible>=s.quote.length():
		var cycle=sin(g.time*3.)
		var dy=cycle*3. if g.cfg.motion else 0.
		dia(1450,803+dy,8,MINT,false)
		dia(1450,803+dy,3,MINT)
		if g.auto: ln(1390,828,1390+88*clampf(g.flow.text_time/(float(g.cfg.delay)+s.quote.length()*.065),0,1),828,MINT,2)
	hit("next",0,89,W,742)
	if g.flow.used_before: txt("已读",bx,861,15,DIM)
	ln(145,833,1454,833,fade(PALE,.17))
	tag("log","回顾  L",841,842,108,37)
	tag("auto","自动  A",955,842,111,37,g.auto)
	tag("fast",("跳已读" if g.cfg.skip_read else "快进")+"  F",1072,842,123,37,g.fast)
	tag("hide","隐藏  H",1201,842,108,37)
	tag("next","继续   ›",1315,842,140,37)
	if g.auto: txt("AUTO",208,863,14,MINT,"mono")
	if g.fast: txt("FF",282,863,14,SUN,"mono")

func close_caption(who):
	var s=g.s
	var sz=[22,25,28][int(g.cfg.size)]
	var wrist_caption=s.chapter=="050" and poll_room().pass_caption(s,g.flow.active(),sz)
	if wrist_caption:
		# The caption leaves the wrist visible. Keep the shared controls active.
		if g.flow.used_before:txt("已读",99,862,15,DIM)
	elif s.shot=="seamtogether" and s.line==5:
		# The scanner and its contact line occupy the bottom middle of the frame.
		gradient(823,510,777,296,fade(DEEP,.0),fade(DEEP,.92))
		rect(823,806,777,94,fade(DEEP,.92))
		para(s.quote,876,734,632,sz,38,PAPER,"serif",3,int(g.flow.visible))
		if g.flow.visible>=s.quote.length():dia(1513,803,6,MINT,false)
	elif s.shot=="soupsettle25" or g.flow.active().has("mending25") and mend().high_caption(s) or g.flow.active().has("examine37") and mend().review_high(s):
		mend().caption(s,sz)
	elif s.bg=="homeport" and s.chapter=="015" and s.key=="mail2_a" and atelier().at_fold(s):
		atelier().caption(s,sz)
	elif s.bg=="souparcade25" and atelier().serve(s):
		atelier().serve_caption(s,sz)
	elif s.shot=="deskpair25" or s.chapter=="023" and g.flow.active().get("at_desk25",false):
		inquiry().desk_subtitle(s,sz)
	elif s.shot in ["courtesy25","arbiter25","librarypass25"]:
		inquiry().subtitle(s,sz)
	elif s.shot=="messpair25" and s.line in [7,8] or s.shot in ["cg_home","cg_lastmeal","testimony25"] or s.chapter in ["028","029","030"] and g.flow.active().has("shaft25"):
		# Bare strip of table underneath the food. Keep the sightline,
		# seal, and final position of the packet clear at all type sizes.
		gradient(0,722,W,39,fade(DEEP,0.),fade(DEEP,.94))
		rect(0,761,W,139,fade(DEEP,.94))
		var x=110.
		if who!="n":
			fit(g.flow.names.get(who,who),110,791,122,24,SUN,"heading")
			x=249.
		para(s.quote,x,791,1495.-x,sz,35,PAPER,"serif",2,int(g.flow.visible))
		if g.flow.visible>=s.quote.length():dia(1513,787,6,MINT,false)
	elif s.shot=="cabinpair25" and s.line==3:
		# The left hand-side of the composition contains a hand and the slate.
		for strip in 24:
			var x=383.+strip*11.
			var opacity=.94*smoothstep(0.,1.,float(strip)/23.)
			gradient(x,562,11.05,252,fade(DEEP,0.),fade(DEEP,opacity))
			rect(x,814,11.05,86,fade(DEEP,opacity))
		gradient(647.,562,953.,252,fade(DEEP,0.),fade(DEEP,.94))
		rect(647.,814,953.,86,fade(DEEP,.94))
		fit(g.flow.names.get(who,who),662,701,159,24,SUN,"heading")
		para(s.quote,662,747,829,sz,36,PAPER,"serif",3,int(g.flow.visible))
		if g.flow.visible>=s.quote.length():dia(1510,803,6,MINT,false)
	elif s.shot=="bedgrip25":
		# Keep both hands visible while the patient speaks.
		gradient(1004,326,596,436,fade(DEEP,0.),fade(DEEP,.95),true)
		gradient(986,326,209,436,fade(DEEP,0.),fade(DEEP,.57),true)
		rect(1195,326,405,436,fade(DEEP,.57))
		var x=1121.
		if who!="n":fit(g.flow.names.get(who,who),x,425,354,25,SUN,"heading")
		ln(x,451,1494,451,fade(MINT,.6),1.6)
		para(s.quote,x,502.,384.,sz,41,PAPER,"serif",6,int(g.flow.visible))
		if g.flow.visible>=s.quote.length():dia(1491,763,6,MINT,false)
	elif s.shot=="echocg1" and not g.has_tex("memory23"):
		for i in range(18):
			var x0=527.+i*22.
			gradient(x0,483,22.1,421,fade(DEEP,.0),fade(DEEP,.965*float(i+1)/18.))
		gradient(923,483,677,421,fade(DEEP,.0),fade(DEEP,.965))
		if who!="n": txt(g.flow.names.get(who,who),900,651,24,SUN,"heading")
		para(s.quote,901,701.,572.,sz,38,PAPER,"serif",4,int(g.flow.visible))
	else:
		var spoken=who!="n"
		var x=256. if spoken else 116.
		var w=1494.-x
		var lines=text_lines(s.quote,w,sz,"serif")
		var yy=806.-36.*(lines.size()-1)
		gradient(0,yy-108.,W,93.,fade(DEEP,.0),fade(DEEP,.86 if not g.cfg.contrast else 1.))
		rect(0,yy-15.,W,H-yy+15.,fade(DEEP,.86 if not g.cfg.contrast else 1.))
		if spoken:
			fit(g.flow.names.get(who,who),108,yy,117,24,SUN,"heading")
			ln(228,yy-20,228,yy+5,fade(SUN,.62),1.5)
		para(s.quote,x,yy,w,sz,36,PAPER,"serif",0,int(g.flow.visible))
		if g.flow.visible>=s.quote.length(): dia(1516,801+2*sin(phase_clock()),6.,MINT,false)
		ln(105,832,1496,832,fade(PALE,.26))
		if g.flow.used_before: txt("已读",536 if (response.outcome() or s.shot in ["coauthor20","passageguard30","lampside30","hookcouple","caseheart","draftiron","yellowline","niboffer","mealwalk","mealhold","spareseat","freenote","heshift"]) else 111,862,15,DIM)
	hit("next",0,91,W,744)
	# Keep the controls still on both reverse angles of the same scene.
	var pass_shot=s.chapter=="050" and g.flow.active().get("huai25",-1)==14
	var bar_left=151 if wrist_caption or pass_shot else 848
	tag("log","回顾  L",bar_left,842,101,37)
	tag("auto","自动  A",bar_left+107,842,111,37,g.auto)
	tag("fast","快进  F",bar_left+224,842,121,37,g.fast)
	tag("hide","隐去  H",bar_left+351,842,123,37)
	tag("next","继续    ›",bar_left+480,842,125,37,true)

var chronometer
func watch(area:Rect2,epoch:float,seconds:float=10.*3600.+26.*60.+22.,caption="收  讫"):
	if not chronometer: chronometer=preload("res://world/chronometer.gd").new(g)
	chronometer.in_area(area,epoch,seconds,caption)

func phase_clock():
	return g.time*5. if g.cfg.motion else 1.

func steam(at):
	if not g.cfg.motion: return
	for i in range(3):
		var points=PackedVector2Array()
		for k in range(54):
			points.append(at+Vector2(23*i+sin(k*.121+g.time*1.58+i)*9.*k/54.,-k*1.67))
		g.draw_polyline(points,fade(PAPER,.08+.04*sin(g.time+i)),3.,true)

func draw_slate():
	var book=g.files.books[g.s.chapter]
	var t=g.flow.timer
	if g.s.chapter=="001" and g.cfg.motion:
		if t<cinema().START:
			cinema().opening(t)
			return
		t-=cinema().START
	var h=clampf(t*.77,0,1)
	var k=clampf((t-.4)*1.25,0,1)
	if not g.cfg.motion: h=1.; k=1.
	if g.s.chapter=="001":draw_tex("sling23",0,0,W,H)
	else:ambient_frame(g.s.bg,true)
	rect(0,0,W,H,fade(DEEP,.68))
	var side=book.get("side",0)
	var small=("卷 %02d     /     %s"%[int(book.vol),g.files.VOLS[int(book.vol)]]) if not side else ("支案  %02d"%int(side))
	center(small,0,325,W,24,fade(MINT,h),"ui")
	var j=clampf(.5+.5*sin(h*PI-PI*.5),0,1)
	ln(800-j*186,362,800+j*186,362,fade(MINT,.73))
	dia(800,362,5,MINT)
	fit(book.title,150,474+(1-k)*22,1300,68,fade(PAPER,k),"title",0)
	var sub=g.flow.active().get("sub",g.s.loc+"    /    "+g.s.date)
	center(sub,0,554,W,20,fade(PALE,k),"ui")
	center("CHAPTER   "+g.s.chapter.to_upper(),0,618,W,16,fade(SUN,k),"mono")
	hit("next",0,0,W,H)

func header():
	if g.text_hidden: return
	var s=g.s
	var b=g.flow.active()
	if s.mode=="slate": return
	# During a framed cut keep navigation at the foot of the shot, out of the actors' eyelines.
	if s.mode=="talk" and (response.outcome() or b.get("at_desk25",false) or s.shot in ["messpair25","triage25","carelook25","librarypass25","sockcorners","deskpair25","arbiter25","courtesy25","coauthor20","passageguard30","lampside30","hookcouple","caseheart","draftiron","yellowline","niboffer","mealwalk","mealhold","spareseat","freenote","heshift","seamtogether"]):
		tab("notes","B","证物 %02d"%s.ev.size(),60,833,139)
		tab("save","S","存档",211,833,103)
		tab("menu","≡","菜单",328,833,119)
		return
	# Keep pale contact plates and window trim below the title readable.
	gradient(0,0,W,81,fade(DEEP,.94),fade(DEEP,.69))
	if not b.has("rim25") or not paper_fit().present(s,b):
		gradient(0,81,W,55,fade(DEEP,.69),fade(DEEP,0.))
	emblem(63,45,18,LIT)
	var tagtext="CH. "+s.chapter.to_upper()+"   /   "+str(s.date)+"   "+str(s.clock)
	if s.mode in ["study","field","bench","cross","link","sort","dial","order","match","argue","grid","overlap","handling"]:
		var subtitle=b.get("brief25",b.get("goal",b.get("topic",s.loc)))
		if s.mode=="order" and s.temp.has("proof25"):subtitle=b.well25.proof[0]
		if g.cases.flight.active():subtitle="查清确认灯亮起时，哪儿收到了申请"
		if g.cases.minutes.active():subtitle="逐句查原件，改正底稿中的错误和推测" if not b.minutes.get("deck",false) else "核对撤离通报，告诉接应的人哪些消息可信"
		if s.mode=="dial" and b.has("chronometry"):subtitle="核对读数的出处，再判断能证明什么"
		if s.mode=="field" and s.chapter=="013" and s.bg=="loft":subtitle="在余崇临带来的材料里找签字和死亡的时间"
		if s.mode=="field" and s.chapter=="014" and s.loc=="中央医疗中心 · 病案阅览室":subtitle="找缺页，再比对三床的护理记录和预测画面"
		if s.mode=="bench": subtitle=g.bench.title()
		if s.mode=="study":subtitle=g.cases.study.title()
		if s.mode=="handling":subtitle=g.handling.pages[s.examine.id].title
		var span=869 if g.toasts.is_empty() or s.mode in ["field","order"] else 417
		fit(subtitle,99,68,span,23,PAPER,"bold")
		fit(s.loc+("     /     "+s.clock if s.clock!="" else ""),100,33,span,16,MINT)
	else:
		txt(tagtext,100,35,14,LIT,"mono")
		var label=s.loc
		if s.mode=="talk" and b.get("door_visit",false):
			label="下一站　中央医疗中心 · "+("东区特需病房" if int(s.flags.get("022.ward",1))==0 else "住院接待台")
		fit(label,100,66,618 if g.toasts.is_empty() or s.mode=="talk" else 416,20,PAPER,"bold")
	if s.mode!="talk" and s.mode!="finish": tab("hint","?","提示",1002,23,110)
	tab("notes","B","证物 %02d"%s.ev.size(),1124,23,139)
	tab("save","F5" if g.environs.roaming() else "S","存档",1276,23,103)
	tab("menu","≡","菜单",1392,23,119)

func draw_choice():
	if response.take(g.flow.active()):return
	var b=g.flow.active()
	if g.s.chapter=="030" and b.get("wardrobe","")=="seat":
		directing.choose_stay(b)
		return
	if g.s.chapter=="082" and b.get("dark25",-1)==8 and not b.has("blue25"):
		night_shift().locker_wall(true,.0)
		rect(0,0,W,H,fade(DEEP,.48))
		portrait("鹿声","focus",390,true,1.071)
	elif b.has("blue25"):
		var act=b.blue25
		var owner={"a":"b","a0":"祁棹","a1":"许芮","a00":"许芮","a01":"司机荆卉","a10":"许芮","a11":"许芮"}[act]
		if act in ["a00","a10"]:night_shift().cloth_parts(Rect2(-124,-29,1781,1002),act=="a10")
		else:directing.draw_cel(b.bg,.422,.519,1.11,.434)
		rect(0,0,W,H,fade(DEEP,.48))
		portrait(owner,"focus",390,true,1.071)
	elif b.has("sun25"):
		day().scene(g.s,b,true)
	elif b.has("tailor25"):
		atelier().scene(g.s,b,true)
	elif g.s.chapter=="051" and b.get("id","")=="privacy":
		# Stay with the witnesses while deciding consent.
		directing.draw_cel("jiangward25",.427,.35,1.42,.424)
	elif g.s.chapter=="017" and b.get("id","")=="hearing":
		directing.lift(6,1.,true)
	elif g.s.chapter=="058" and b.has("shore25"):
		shore().south().decision(b)
	elif g.s.chapter=="059" and b.has("shore25"):
		shore().visit().decision(b)
	elif b.has("transport25") or b.has("service25"):
		shore().escort().decision(b)
	elif g.s.chapter=="061" and b.has("shore25"):
		shore().relay_room().decision(b)
	else:
		ambient_frame(g.s.bg,true)
		rect(0,0,W,H,fade(DEEP,.5))
		if g.s.other=="家属会周姨" and g.s.chapter=="046":portrait("家属会周姨","soft",379,true,1.02,936)
		elif g.s.other!="": portrait(g.s.other,g.s.face.get(g.s.other,"calm"),387,true,1.)
		else: portrait("b","focus",390,true,1.)
	gradient(430,0,670,H,fade(DEEP,0),fade(DEEP,.87),true)
	rect(1100,0,500,H,fade(DEEP,.87))
	var base=725.
	txt("取舍    /    CHOICE",base,261,18,SUN,"bold")
	if b.has("arc_title"): right(b.arc_title,base+267,261,440,20,MINT,"bold")
	para(b.ask,base,330,753,31,42,PAPER,"heading",3)
	var top=447
	for i in range(b.options.size()):
		var y=top+i*92
		var active=hit("choose:"+str(i),base,y,711,72)
		rect(base,y,711,72,fade(LIT,.94) if active else fade(DARK,.94))
		ln(base,y,base,y+72,MINT,3.)
		txt("0"+str(i+1),base+20,y+44,20,INK if active else MINT,"mono")
		fit(b.options[i].label,base+82,y+45,569,23,INK if active else PAPER,"bold")
		arrow(base+674,y+36,INK if active else MINT,1.1)
		if g.s.temp.get("choice",-1)==i:
			ln(base-42,y+36,base-12,y+36,SUN,2.)
			dia(base-51,y+36,7,SUN)
	if g.s.temp.has("choice"):
		fit("菱形标出与你此前做法相近的方案。可自由选择。",base,742,731,18,DIM)


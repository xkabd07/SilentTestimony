extends "res://ui/ink.gd"
# A 3-room continuous lateral street with a pocket behind the wall.
# Projection is world-space all the way to the foot contact, the tapping hand and the cursor.
const Galley=preload("res://world/galley25.gd")
const GRIP=Galley.TOUCH
const MARKS={
	"heater":[0,.833,.756],"homebook":[2,GRIP.x,GRIP.y],"window":[1,.642,.231],"leak":[2,Galley.ORIFICE.x,Galley.ORIFICE.y],
	"seal":[2,.509,.622],"boots":[2,.171,.598],"palm":[0,.615,.474],"body":[0,.333,.655],"chair":[1,.244,.666],"bag":[2,.368,.600],
	"ledger_ship":[0,.406,.509],"ledger_lu":[2,.511,.619],"read_dental":[1,.529,.513]}
const ITEM={1:[[.534,.739],[.697,.619],[Galley.TRAY.x,Galley.TRAY.y]],2:[[.914,.49],[.81,.498],[.584,.509]],3:[[.736,.50],[.682,.639],[.73,.558]]}
const EGG={1:[.701,.774],2:[.931,.561],3:[.309,.628]}
const DOOR={1:[.817,.681],2:[.749,.57],3:[.873,.584]}
const KEEPSAKE={1:[.648,.62],2:[.582,.602],3:[.86,.286]}
const RETURN={1:[.177,.59],2:[.136,.606],3:[.083,.575]}
const ZONE=["","晨间 · 停暖","低温层 · 已封存","附件库 · 共同阅览"]
const BASE_TINT=[Color.WHITE,Color("dce5ff"),Color("d1e2ff"),Color("f1f2ea")]
const MAP_AXIS=[76.,652.]
const ARROW=["‹","›"]
var framing=preload("res://world/framing25.gd").new()
var speed=.0
var motion_y=.0
var move_y=.0
var zoom=1.
var arrive=.0
var shift=.0
var focus=.0
var idle=.0
var foot_phase=.0
var spark=.0
var companion
var peer_dir=1
var peer_depth=.77
var peer_speed=.0
var passing=.0
var yield_side=0.
var passing_lane=.0
var bob=.0
var shift_id=""
var recall=.0
var reader
var prints
var last_arch=-8.

func show_prints(area,index,shade=Color.WHITE):
	if not prints: prints=preload("res://world/forensic_rail.gd").new(g)
	prints.show(area,index,shade)

func reset(loading=false):
	framing.clear()
	speed=0.
	motion_y=0.
	move_y=-1.
	zoom=1. if not g.environs or not g.environs.active() else target_zoom()
	focus=.0
	recall=.0
	shift=.0
	idle=.0
	arrive=.0
	spark=.0
	bob=.0
	shift_id=""
	if not companion: companion=preload("res://world/performer.gd").new(g)
	companion.reset()
	if not loading and g.stage:
		g.stage.begin_field()
	peer_depth=.77
	peer_speed=.0
	passing=.0
	yield_side=.0
	if g.environs.active():
		var a=g.s.annex
		peer_dir=1 if a.position[1-a.pilot]<g.s.stage_x else -1
		# A saved crossing may resume mid-step. Keep the silhouettes on separate lanes.
		if absf(a.position[1-a.pilot]-g.s.stage_x)<(.09 if a.inside else .036):
			peer_depth=.08 if a.depth>.5 else .98

func target_zoom():
	var a=g.s.annex
	if g.environs.low(): return 1.36
	return 1.+(.068 if a.pilot==1 else 0.)+(.055 if a.inside else 0.)+.042*(a.depth-.42)+.048*focus

func switching():
	framing.clear()
	speed=0.
	var a=g.s.annex
	if a.id!=1:
		var stored=a.depth
		a.depth=peer_depth
		peer_depth=stored
		peer_dir=-g.s.facing
	peer_speed=.0
	passing=.0
	yield_side=.0
	move_y=-1.
	shift=1.
	companion.reset()
	g.stage.field_age=0.
	g.stage.scanning=1.6

func coord(k):
	return [(float(k[0])+float(k[1]))/3.,float(k[2])]

func world_rect(cam):
	var a=g.s.annex
	var low=g.environs.low()
	var h=952.*zoom
	var w=h*2.197*(1. if a.inside else 3.)
	var screen_mid=800.
	var x=clampf(screen_mid-w*cam,W-w,.0)
	var y=clampf(448.-h*(.635 if low else .512)-34.*(a.depth-.5),H-h,0.)
	return Rect2(x,y,w,h)

func locate():
	var s=g.s
	var a=s.annex
	var d=g.environs.cur()
	var i=3 if a.inside else clampi(floori(3.*s.stage_x),0,2)
	var name=d.secret.name if a.inside else d.rooms[i].name
	if a.room!=i:
		if a.room in range(3) and i in range(3) and g.time-last_arch>.68:
			last_arch=g.time
			var sound=["","curtain22","coldair22","brassarch22"][a.id]
			if a.id==1 and maxi(i,a.room)==2:sound="wind"
			g.sound.fx(sound,.27 if sound=="wind" else .58,1. if i>a.room else .94)
		a.room=i
		bob=1.
	s.loc=d.place+"   /   "+name

func seen(e):
	var a=g.s.annex
	if e.has("index"): return e.index in a.seen
	if e.id=="e_keepsake": return a.choice>=0
	return e.id in g.s.temp.seen

func nearby():
	var s=g.s
	var a=s.annex
	var score=.118 if a.inside else .055
	var best=""
	for e in g.flow.active().spots:
		var dx=e.at[0]-s.stage_x
		if absf(dx)>(.18 if a.inside else .054): continue
		var h=absf(dx)
		if seen(e): h+=.022
		if dx*s.facing<0: h+=.01
		if g.hover=="spot:"+e.id: h-=.06
		if e.get("side",false):
			if g.environs.low() and e.has("index") and g.environs.cur().rooms[e.index].agent==1: h-=.018
		elif a.pilot==1: h+=.021
		if h<score:
			best=e.id
			score=h
	return best

func primary_ready():
	if g.s.annex.inside: return false
	if g.s.annex.id!=2: return false
	return g.stage.ready_to_exit()

func key(k):
	if k==KEY_R: g.environs.take_over(); return true
	if k==KEY_C: input("a_join",g.mouse); return true
	if k==KEY_Q: g.stage.scan(); return true
	if k==KEY_E: input("act",g.mouse); return true
	if k in [KEY_UP,KEY_W]:
		if g.s.annex.inside and nearby()=="e_keepsake": input("spot:e_keepsake",g.mouse)
		elif not g.s.annex.inside and g.s.annex.linked and nearby()=="e_door": input("spot:e_door",g.mouse)
		else: move_y=1.
		return true
	if k in [KEY_DOWN,KEY_S]:
		move_y=0.
		return true
	return false

func request(target_x,id="",y=.42):
	var st=g.stage
	st.puppet.stop()
	motion_y=0.
	st.target=clampf(target_x,.042 if not g.s.annex.inside else .08,.972 if not g.s.annex.inside else .92)
	st.approaching=id
	st.manual=false
	yield_side=.0
	g.reset_focus()
	move_y=clampf(y,0.,1.)
	idle=.0

func input(id,mouse):
	var s=g.s
	var a=s.annex
	var st=g.stage
	var r=world_rect(st.camera)
	if id=="a_swap": g.environs.take_over()
	elif id=="a_join" and not a.inside:
		if a.seen.is_empty(): g.notify("找到青色细节后，试着用适合的视角观察它。")
		else: g.environs.view("join")
	elif id=="floor":
		var where=(mouse-r.position)/r.size
		request(where.x,"",clampf((.932-where.y)/.110,0.,1.) if where.y>.77 else a.depth)
	elif id=="scan": st.scan()
	elif id=="act":
		var which=nearby()
		if which=="": st.scan()
		else: input("spot:"+which,mouse)
	elif id=="a_nudge_l" or id=="a_nudge_r":
		var toward=-1. if id=="a_nudge_l" else 1.
		request(s.stage_x+toward*.173,"",a.depth)
	elif id.begins_with("a_goto:"):
		request((.50+int(id.get_slice(":",1)))/3.,"",.56)
	elif id=="leave":
		if primary_ready():
			g.environs.exit_all()
			g.flow.next()
		elif a.inside: input("spot:e_back",mouse)
	elif id.begins_with("spot:"):
		var e=st.spot_from_id(id.trim_prefix("spot:"))
		if e.is_empty(): return
		var sy=float(e.at[1])
		var scale=st.puppet.stand_span(e.id,sy,.93-.112*.895,figure_at(a.pilot,.895),g.environs.actor())
		var dx=scale*r.size.y/r.size.x
		if g.environs.low(): dx=.008
		if e.get("plain",false): dx*=.43
		var x=e.at[0]
		var at=x+dx*(1. if x<s.stage_x else -1.)
		if x<.082: at=x+dx
		if x>.944: at=x-dx
		# Stand left of the contact so the waveform remains visible.
		if e.id=="homebook" and not g.environs.low():at=x-dx
		if e.id in ["boots","seal","palm","chair","body"] and not g.environs.low():at=x+dx
		request(at,e.id,.895)
	elif id=="a_map":
		request((mouse.x-MAP_AXIS[0])/(MAP_AXIS[1]-MAP_AXIS[0]),"",a.depth)

func figure(idx):
	var a=g.s.annex
	return figure_at(idx,a.depth if idx==a.pilot else peer_depth)

func figure_at(idx,depth):
	var a=g.s.annex
	if idx==1 and a.id==1: return .065
	var ratio=[0.,.608,.553,.558][a.id]
	return (ratio+.067*(.5-depth)+(.016 if idx==1 else .0))*(1.05 if a.inside else 1.)

# Keep a clear arc from the pilot's shoulder to the selected surface. Decisions
# are in projected world pixels before the inspection lens or camera is applied.
func escort(dt,r):
	var s=g.s
	var a=s.annex
	var other=1-a.pilot
	if a.id==1: return true
	var st=g.stage
	var span=r.size.x/zoom
	var x=s.stage_x*span
	var peer=float(a.position[other])*span
	var gap=peer-x
	var dist=absf(gap)
	var edge=(.077 if a.inside else .039)*span
	var end=(.923 if a.inside else .971)*span
	var sense=signf(gap) if dist>.1 else -float(s.facing)
	var approach=st.approaching!=""
	var goal=st.target*span if st.target>=0. else x
	var near=absf(goal-x)<631.
	var want=354. if not a.inside else 309.
	var point=peer
	var safe=247.
	if approach and near:
		if yield_side==0.:
			yield_side=signf(peer-goal)
			if absf(peer-goal)<125.: yield_side=-signf(goal-x)
			if yield_side==0.: yield_side=-float(s.facing)
			if goal+yield_side*want<edge or goal+yield_side*want>end: yield_side=-yield_side
		# If we are ahead and the player stops beside us, move past the target.
		# On the trailing side, wait for the crossing before catching up.
		var place=goal+yield_side*want
		if absf(peer-goal)<want-9. or absf(peer-goal)>474.: point=place
		safe=270.
	elif dist>409. and not a.inside: point=x+sense*384.
	elif dist<279. and (absf(speed)<109. or idle>.015):
		if x+sense*want<edge or x+sense*want>end: sense=-sense
		point=x+sense*want
	point=clampf(point,edge,end)
	var delta=point-peer
	var old_depth=peer_depth
	var closing=(speed-peer_speed)*gap>0.
	if dist<235. or dist<365. and closing:
		if passing<=0.: passing_lane=.042 if a.depth>.53 else .99
		passing=.31
	else: passing=maxf(.0,passing-dt)
	var preferred=passing_lane if passing>0. else .72
	if passing>0. and absf(a.depth-passing_lane)<.29 and dist>194.:
		passing_lane=.05 if a.depth>.49 else .98
	peer_depth=move_toward(peer_depth,preferred,dt*(2.78 if passing>0. else .97))
	var cap=592. if approach and near else 529.
	var v=signf(delta)*minf(cap,sqrt(2.*1850.*absf(delta)))
	peer_speed=move_toward(peer_speed,v,dt*(2350. if absf(v)<absf(peer_speed) else 1750.))
	var next=clampf(peer+dt*peer_speed,edge,end)
	if absf(delta)<.9 or delta*(point-next)<=0.:
		next=point
		peer_speed=.0
	a.position[other]=next/span
	var facing=peer_dir
	if absf(peer_speed)>44.: facing=1 if peer_speed>0. else -1
	elif absf(x-next)>88.: facing=1 if x>next else -1
	peer_dir=facing
	var stride=(next-peer)*zoom
	companion.desired=.085 if approach and near else -.022
	companion.stride_update(dt,stride,r.size.y*figure(other),peer_dir,false,(peer_depth-old_depth)*r.size.y*.43)
	return absf(next-x)>safe

func update(dt):
	var s=g.s
	var a=s.annex
	var st=g.stage
	arrive=move_toward(arrive,0.,dt*1.25)
	bob=move_toward(bob,0.,dt*.53)
	shift=move_toward(shift,0.,dt*2.)
	focus=move_toward(focus,1. if st.puppet.inspection else 0.,dt*2.45)
	zoom=lerpf(zoom,target_zoom(),(1.-exp(-dt*5.3)) if g.cfg.motion else 1.)
	var r=world_rect(st.camera)
	var horizontal=0.
	var vertical=0.
	if not g.is_replay:
		horizontal=float(Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT))-float(Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT))
		vertical=float(Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP))-float(Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN))
		if Input.is_joy_known(0):
			var axis=Input.get_joy_axis(0,JOY_AXIS_LEFT_X)
			var alt=Input.get_joy_axis(0,JOY_AXIS_LEFT_Y)
			if absf(axis)>.19: horizontal=axis
			if absf(alt)>.22: vertical=-alt
	if horizontal!=0. or vertical!=0.:
		yield_side=.0
		st.target=-1.
		st.approaching=""
		st.manual=true
		st.puppet.stop()
		move_y=-1.
	var from=s.stage_x
	var old_depth=a.depth
	var diagonal=maxf(1.,Vector2(horizontal,vertical).length())
	var intended25=vertical if move_y<0. else move_y-a.depth
	var depth_only25=absf(horizontal)<.01 and absf(speed)<1. and (st.target<0. or absf(st.target-s.stage_x)*r.size.x<1.)
	var facing_depth25=int(signf(intended25)) if depth_only25 and not g.environs.low() and absf(intended25)>.002 else 0
	if st.puppet.turn_in_depth25(dt,facing_depth25):
		motion_y=.0
	elif vertical!=0. or (absf(motion_y)>.001 and move_y<0. and st.target<0.):
		motion_y=move_toward(motion_y,vertical*1.24/diagonal,dt*8.5)
		a.depth=clampf(a.depth+motion_y*dt,0.,1.)
		if absf(old_depth-a.depth)<.00001:motion_y=0.
	elif move_y>=0.:
		# Spread the depth change over the walk. Do not take a full step
		# into the wall before the first horizontal footfall.
		var span=absf(st.target-s.stage_x)*r.size.x/zoom if st.target>=0. else 0.
		var duration=maxf(.15,span/(590. if g.environs.low() else 393.)+.12)
		var pace=minf(1.42,absf(move_y-a.depth)/duration)
		a.depth=move_toward(a.depth,move_y,dt*maxf(.16,pace))
		if absf(a.depth-move_y)<.003: move_y=-1.
	var speed_limit=(612. if g.environs.low() else 412.)*(.93+.11*(1.-a.depth))
	if not g.is_replay and Input.is_key_pressed(KEY_SHIFT): speed_limit*=1.33
	var desired=horizontal*speed_limit/diagonal
	var auto_target=st.target>=0.
	var spacing=.0
	if auto_target:
		spacing=(st.target-s.stage_x)*r.size.x/zoom
		desired=signf(spacing)*minf(speed_limit,sqrt(2.*1870.*absf(spacing)))
	speed=st.puppet.locomotion(dt,speed,desired,1660.,2180.)
	if absf(speed)<.01 and absf(desired)>.01:s.facing=1 if desired>.0 else -1
	var distance=speed*dt
	if auto_target and (absf(spacing)<.76 or absf(distance)>=absf(spacing) and distance*spacing>0.):
		s.stage_x=st.target
		speed=0.
	else: s.stage_x=clampf(s.stage_x+distance*zoom/r.size.x,.042 if not a.inside else .08,.972 if not a.inside else .92)
	if not auto_target and absf(s.stage_x-from)<.000001: speed=0.
	st.walking=absf(s.stage_x-from)>.000001 or absf(old_depth-a.depth)>.0001
	idle=0. if st.walking else idle+dt
	if absf(speed)>1.: s.facing=1 if speed>0. else -1
	if st.walking: locate()
	var actual=(s.stage_x-from)*r.size.x
	a.position[a.pilot]=s.stage_x
	var clear=escort(dt,r)
	st.puppet.stride_update(dt,actual,r.size.y*figure(a.pilot),s.facing,not g.environs.low(),(a.depth-old_depth)*r.size.y*.465)
	if st.puppet.intent=="inspect_homebook":
		var t=st.puppet.action/maxf(.01,st.puppet.span)
		var next=clampf((t-.49)/.45,.0,1.)
		if recall==.0 and next>.0:g.sound.fx("scan",.37,1.16)
		recall=next
	else:recall=.0
	var detail=st.puppet.goal.x if st.puppet.inspection else null
	st.camera=framing.follow(st.camera,s.stage_x,actual,r.size.x,62. if g.environs.low() else 87.,dt,g.cfg.motion,detail)
	if not st.walking and idle>.08:st.manual=false
	st.puppet.desired=clampf((g.mouse.y-400.)*.0005,-.095,.132) if not st.walking else -.018
	if st.walking and st.approaching!="" and not g.environs.low():
		var looking=st.spot_from_id(st.approaching)
		if not looking.is_empty():
			var near=1.-smoothstep(220.,746.,absf(looking.at[0]-s.stage_x)*r.size.x)
			st.puppet.desired=lerpf(-.018,clampf((looking.at[1]-.386)*.74,-.163,.23),near)
	if auto_target and s.stage_x==st.target and move_y<0. and (clear or st.approaching==""):
		st.target=-1.
		if st.approaching!="":
			var e=st.spot_from_id(st.approaching)
			if e.is_empty(): st.approaching="";return
			s.facing=1 if e.at[0]>=s.stage_x else -1
			if not e.get("plain",false) and not g.environs.low() and not seen(e) and not st.puppet.ready_at_object(s.facing):
				st.target=s.stage_x
				return
			var inspect_id=e.id if e.id=="window" else "inspect_"+e.id
			if e.get("plain",false) or g.environs.low() or seen(e) or not st.puppet.perform(inspect_id,Vector2(e.at[0],e.at[1])):
				st.approaching=""
				st.approach_done(e.id)
				return
	if st.puppet.finished():
		var id=st.approaching
		st.puppet.stop()
		st.approaching=""
		st.approach_done(id)
		return

func part(id,i,p,w,h,mod=Color.WHITE,angle=.0,flip=false):
	var cells=g.environs.stands.get(id,[])
	if cells.size()!=3: return
	var box=cells[i]
	var src=Rect2(box[0],box[1],box[2],box[3])
	var size=src.size*minf(w/src.size.x,h/src.size.y)
	if angle==0.: image_part(id,src,Rect2(p-size*.5,size),mod,flip)
	else:
		g.draw_set_transform(p,angle,Vector2(-1. if flip else 1.,1.))
		image_part(id,src,Rect2(-size*.5,size),mod)
		g.draw_set_transform(Vector2.ZERO)

func shadow(p,w):
	g.draw_set_transform(p,0.,Vector2(1.,.139))
	for k in range(4): disc(0,0,w*(1.+k*.21),fade(DEEP,.19-k*.029))
	g.draw_set_transform(Vector2.ZERO)

func show_person(r,i,lead):
	var a=g.s.annex
	var foot=r.position+Vector2(a.position[i],.93-.112*(a.depth if lead else peer_depth))*r.size
	if foot.x<-355 or foot.x>1940: return
	var age=g.time if g.cfg.motion else 0.
	var h=figure(i)*r.size.y
	var fx=g.s.facing if lead else peer_dir
	if lead: g.stage.actor=foot
	var rig=g.stage.puppet if lead else companion
	if i==1 and a.id==1:
		if not a.alternate: return
		shadow(foot,h*.68)
		part("echoextra1",2,foot-Vector2(0,h*.45+1.9*absf(sin(age*4.5))),h*2.2,h,BASE_TINT[a.id],.0,fx>0)
		if lead:
			for k in range(3):
				var p=fposmod(age*.75+k/3.,1.)
				g.draw_set_transform(foot,0.,Vector2(1.,.205))
				circle(0.,0.,h*(.79+2.25*p),fade(MINT,.64*(1.-p)),1.9)
				g.draw_set_transform(Vector2.ZERO)
		return
	shadow(foot,h*.125)
	var shade=BASE_TINT[a.id] if lead else BASE_TINT[a.id]*Color(.715,.786,.884)
	if a.inside: shade=shade.lerp(Color("ffe1bc"),.54)
	if a.id==2 and not a.inside and a.position[i]>.858: shade=shade.lerp(Color("ffe4c2"),.69)
	rig.draw_actor(foot,h,shade,g.cfg.motion,g.environs.cur().agents[i],fx)

func glow(p,r,c,a):
	disc(p.x,p.y,r,fade(c,a*.09))
	disc(p.x,p.y,r*.51,fade(c,a*.17))
	disc(p.x,p.y,r*.165,fade(c,a))

func ripple(p,t,w):
	if t<0. or t>1.: return
	g.draw_set_transform(p,0.,Vector2(1.,.25))
	for i in range(2):
		var r=t*w-i*w*.32
		if r>1.: circle(0,0,r,fade(LIT,(1.-t)*.87),2.)
	g.draw_set_transform(Vector2.ZERO)

func elements(id,i,r):
	var t=g.time if g.cfg.motion else 0.
	var x=r.position.x
	var y=r.position.y
	var w=r.size.x
	var h=r.size.y
	var a=g.s.get("annex",{})
	if id==1:
		if i==1:g.bench.low_cloud.pane(r,i)
		if i==0:
			g.stage.drizzle(Rect2(x+w*.22,y,w*.694,h*.28),79,.49,.56)
			if not a.egg:
				var pt=r.position+Vector2(.698,.774)*r.size
				part("echoextra1",0,pt,55*zoom,30*zoom,Color("aabdde"),.075*sin(4.*t))
				glow(pt+Vector2(17,-3),18.,Color("ffb786"),pow(clampf(sin(t*1.7),0.,1.),18.))
		elif i==1:
			g.stage.drizzle(Rect2(x+w*.38,y,w*.51,h*.45),97,.35,.57)
			if g.bench.Morning.seen(g.s.ev.get("window",{})):
				var p=r.position+Vector2(.349,.443)*r.size
				var q=r.position+Vector2(.537,.443)*r.size
				g.draw_line(p,q,Color("162443"),h*.016,true)
				g.draw_line(p-Vector2(.0,h*.005),q-Vector2(.0,h*.005),Color("586e96"),h*.003,true)
				disc(p.x,p.y,h*.009,SUN)
			if a.linked:
				var y1=y+h*.631
				var x1=x+w*.931
				ln(x1,y1,x1,y+h*.786,fade(SUN,.52+.31*sin(3.*t)),2.)
				if a.door: rect(x1-17*zoom,y1,16*zoom,h*.158,fade(Color("000c13"),.97))
		elif i==2:
			var p=r.position+Vector2(Galley.ORIFICE.x,.619)*r.size
			var depth=(Galley.TRAY.y-.619)*h
			var dt=g.sound.next_drop
			var f=clampf(1.-dt/.445,0.,1.)
			if dt<.445 and g.cfg.motion:
				var e=p+Vector2(0,depth*f*f)
				ln(e.x,e.y-6.-f*11.,e.x,e.y,Color("a9faff"),2.)
				disc(e.x,e.y,3.2*zoom,Color("cef2fb"))
			elif dt<1.7: disc(p.x,p.y,clampf((1.7-dt)*4.,.0,4.2),LIT)
			var age=g.sound.last_drop
			if g.cfg.motion: ripple(p+Vector2(0,depth),age/.88,h*.069)
			var shine=fposmod(t*.22,1.)
			var val=Vector2(x+.928*w,y+(.37+.224*shine)*h)
			ln(val.x-.021*w,val.y,val.x+.021*w,val.y,fade(LIT,.31*sin(shine*PI)),1.6)
			if not reader:reader=Galley.new(g)
			reader.surface(r,recall,g.s.ev.has("homebook"))
		else:
			g.stage.drizzle(Rect2(x+w*.44,y,w*.38,h*.105),21,.38,.64)
			glow(Vector2(x+w*.684,y+h*.056),15.,RED,.73+.26*sin(t*2.))
	elif id==2:
		if i in [0,1,2]:show_prints(r,i)
		if i==0:
			glow(Vector2(x+w*.216,y+h*.654),24.,RED,.72+.23*sin(2.3*t))
		if i==2:
			var u=fposmod(t*.24,1.)
			if not a.egg:
				var at=r.position+Vector2(EGG[2][0],EGG[2][1])*r.size
				rect(at.x-52*zoom,at.y+15*zoom,104*zoom,9*zoom,Color("222f57"))
				ln(at.x-52*zoom,at.y+15*zoom,at.x+52*zoom,at.y+15*zoom,Color("b8c6de"),2.)
				part("echoextra2",0,at,64.*zoom,39.*zoom)
				glow(at+Vector2(17.,2.),14.,SUN,pow(sin(u*PI),19.))
			# The temperature threshold is projected on the floor, in perspective.
			if a.pilot==1:
				var here=r.position+Vector2(.27+u*.362,.997-u*.207)*r.size
				ln(here.x-21.,here.y+5.,here.x+19.,here.y-5.,fade(LIT,sin(u*PI)),3.)
		if i==3:
			var sun=clampf(.5+.5*cos(t*.695),.0,1.)
			var p=r.position+Vector2(.549,.611)*r.size
			glow(p,41.,SUN,.33+.53*sun)
			g.stage.dust(Rect2(x+.241*w,y+h*.14,w*.38,h*.47),SUN,34)
	elif id==3:
		if i in [0,1,2]:
			var edge=y+h*.795
			var tint=Color("5cbcb1") if i==0 else Color("fcb458") if i==1 else Color("93cdd4")
			gradient(x,edge-9*zoom,w,12*zoom,fade(DEEP,.19),fade(DEEP,.96))
			rect(x,edge,w,6*zoom,Color("082a37"))
			ln(x,edge+5*zoom,x+w,edge+5*zoom,fade(tint,.6),1.4)
			gradient(x,edge+7*zoom,w,h*.105,fade(tint,.19),fade(tint,0.))
			for k in 7:
				var v=x+w*(.062+k*.145)
				var end=v+h*.093*(v-(x+.5*w))/w
				ln(v,edge+6*zoom,end,y+h,fade(Color("122339"),.5),1.3)
				rect(v-16*zoom,edge+zoom,31*zoom,2*zoom,fade(tint,.87))
				gradient(v-15*zoom,edge+8*zoom,29*zoom,h*.051,fade(tint,.19),fade(tint,0.))
			ln(x,edge+.157*h,x+w,edge+.157*h,fade(tint,.17),1.4)
		if i==0:
			glow(r.position+Vector2(.493,.507)*r.size,13.,SUN,.5+.23*sin(2.*t))
		if i==1:
			var u=fposmod(t*.177,1.)
			if not a.egg:
				var rail_at=r.position+Vector2(EGG[3][0],EGG[3][1])*r.size
				var z=zoom
				g.draw_set_transform(rail_at,.0,Vector2.ONE*z)
				for k in [8,17]:
					ln(-112,k,121,k,Color("112241"),6)
					ln(-112,k-2,121,k-2,Color("ecbc76"),1.5)
				poly([Vector2(-48,8),Vector2(-39,-15),Vector2(55,-15),Vector2(46,8)],Color("fcf1ee"))
				poly([Vector2(-42,4),Vector2(-36,-11),Vector2(49,-11),Vector2(43,4)],Color("bbb6ca"))
				rect(-48,8,94,7,Color("e0d9e4"))
				ln(-47,8,45,8,Color("fffaff"),2.2)
				rect(31,9,10,5,Color("ffa63f"))
				g.draw_set_transform(Vector2.ZERO)
			var p=r.position+Vector2(.606+.12*u,.638)*r.size
			glow(p,19.,MINT,.37*sin(u*PI))
		if i==2:
			var dot=r.position+Vector2(.905,.345)*r.size
			var rad=h*.042
			for k in 8:
				var v=Vector2.from_angle(t*.32+k*PI*.25)
				g.draw_line(dot+v*rad*.25,dot+v*rad,fade(SUN,.38),2.6*zoom,true)
		if i==3:
			g.stage.dust(Rect2(x+.241*w,y+h*.14,w*.38,h*.26),SUN,24)
			glow(r.position+Vector2(.294+.39*fposmod(t*.17,1.),.637)*r.size,18.,SUN,.34*sin(fposmod(t*.17,1.)*PI))
	if not a.is_empty() and not a.inside and a.linked and i==g.environs.cur().secret.door:
		var e=r.position+Vector2(DOOR[id][0],DOOR[id][1])*r.size
		var width=h*.071
		var arc=fposmod(t*.48,1.)
		for j in range(2):
			var alpha=(1.-arc)*(.77 if j==0 else .38)
			var cy=e.y-width*(.48-arc*.51)-j*11.
			ln(e.x-10.,cy+6.,e.x,cy,fade(SUN,alpha),2.3)
			ln(e.x,cy,e.x+10.,cy+6.,fade(SUN,alpha),2.3)

var arch
func partition():
	if not arch:arch=preload("res://world/passage.gd").new(g)
	return arch

func paint(r,players=true):
	var s=g.s
	var a=s.annex
	var n=a.id
	var count=1 if a.inside else 3
	var bw=r.size.x/count
	var jn=[]
	for j in range(count):
		var idx=3 if a.inside else j
		var l=r.position.x+bw*j
		var clip=Rect2(l,r.position.y,bw+1.,r.size.y)
		if l<=W+8 and l+bw>=-8:
			draw_tex("galleycell25" if n==1 and idx==2 else "annex"+str(n)+"abcd"[idx],l,r.position.y,bw+1.,r.size.y)
			elements(n,idx,clip)
		if j>0 and l>-324 and l<W+324:
			jn.append([l,j])
	for joint in jn:partition().draw_back(r,joint[0],joint[1],n,a.position)
	if players:
		if a.depth>peer_depth:
			show_person(r,a.pilot,true)
			show_person(r,1-a.pilot,false)
		else:
			show_person(r,1-a.pilot,false)
			show_person(r,a.pilot,true)
	# Foreground rushes past faster than the rear bulkhead. Keep the player clear.
	for joint in jn:
		var wall=joint[0]
		var front=wall+(wall-W*.50)*.37
		if front<-192. or front>W+192.: continue
		var margin=absf(front-800.)
		for px in a.position: margin=minf(margin,absf(r.position.x+px*r.size.x-front))
		# A close pillar recedes as a person or an inspected item enters its silhouette.
		var veil=smoothstep(148.,278.,margin)*smoothstep(258.,369.,absf(front-800.))
		if veil>.01:partition().draw_front(front,zoom,n,joint[1],veil)
	if a.inside and arrive>0. and g.cfg.motion:
		for sign1 in [-1,1]:
			var pos=(W*.5*arrive if sign1==1 else W-W*.5*arrive)
			if sign1==1: rect(0,0,pos,900,fade(DEEP,arrive))
			else: rect(pos,0,W-pos,900,fade(DEEP,arrive))

func conversation(toned):
	var r=world_rect(g.stage.camera)
	paint(r,not toned)
	if toned: tint(DEEP,.39)

func mark(e,p,best):
	var t=g.time if g.cfg.motion else .6
	if g.stage.puppet.inspection and g.stage.puppet.action>.11: return
	var scan=g.stage.scanning>0.
	var sid="spot:"+e.id
	var found=seen(e)
	var d=g.s.annex
	var near=best==e.id
	var hint=over(sid)
	var ghost=e.get("egg",false)
	if ghost and not (hint or near or (scan and d.pilot==1)):
		var star=clampf(sin(t*2.)*1.5,.0,1.)
		if star>.06:
			ln(p.x-5,p.y,p.x+5,p.y,fade(PAPER,star),1.4)
			ln(p.x,p.y-7,p.x,p.y+7,fade(PAPER,star),1.4)
		return
	var color=SUN if not e.get("optional",false) else MINT if e.get("side",false) else PAPER
	if ghost: color=Color("ffd6a1")
	if found: color=Color("add2e7")
	var h=clampf(.15+(.2 if d.pilot==1 else 0.)+(.7 if scan or hint or near else .25)+.074*sin(t*3.),.0,.98)
	var scale=1.4 if hint else 1.12 if near else 1.
	var ring=13.*scale
	var x=p.x
	var y=p.y
	var actor=g.stage.actor
	var radius=figure(d.pilot)*952.*zoom
	var guard=Rect2(actor-Vector2(.164*radius,1.03*radius),Vector2(.328*radius,1.045*radius))
	var hidden=guard.has_point(p)
	if hidden and not (hint or near or scan):return
	if hidden and not hint:h*=.37
	disc(x,y,ring+1.4,fade(DEEP,h*.78))
	circle(x,y,ring,fade(color,h),1.5)
	if found:
		ln(x-6,y,x-1,y+4,color,2.1)
		ln(x-1,y+4,x+6,y-4,color,2.1)
	elif e.get("side",false):
		for j in range(3):
			var v=3.+3.*sin(1.2*j+t*3.)
			ln(x-5+j*5,y-v,x-5+j*5,y+v,fade(color,h),2.)
	else:
		dia(x,y,5.4,fade(color,h))
	if scan and not found:
		var u=fposmod(t*.69,1.)
		circle(x,y,ring+15.*u,fade(color,h*(1.-u)),1.5)
	if hint or near or scan and (e.id!= "e_egg" or d.pilot==1):
		var preferred=g.environs.cur().rooms[e.index].agent if e.has("index") else -1
		var label=e.name
		if not found and preferred>=0 and preferred!=d.pilot and (hint or near): label+=" · "+g.environs.who(preferred)
		var txw=measure(label,17,"bold")+32.
		var rising=e.id in ["leak","palm","seal","e_obs0","e_keepsake","read_dental","homebook","chair","e_obs1"]
		var ypos=y-62. if rising or y>664. else y+31.
		if e.id=="e_obs2" and d.id==1: ypos=y+21.
		if e.id=="e_door": ypos=y-85.
		if e.id=="e_egg" and d.id==1: ypos=y-103.
		if e.id=="e_keepsake" and d.id==3: ypos=y+48.
		var xpos=clampf(x-txw*.5,18.,W-18.-txw)
		var box=Rect2(xpos,ypos,txw,35.)
		if guard.intersects(box):
			# Keep a waypoint's label outside the actor, particularly when
			# walking through the apparent position of a small prop.
			var left=guard.position.x-txw-17.
			var right_edge=guard.end.x+17.
			xpos=right_edge if left<18. or (x>=actor.x and right_edge+txw<W-18.) else left
			ypos=clampf(ypos,127.,733.)
			box.position=Vector2(xpos,ypos)
			hit(sid,xpos,ypos,txw,35.)
		var line_begin=p+(box.get_center()-p).normalized()*15.
		ln(line_begin.x,line_begin.y,box.get_center().x,box.get_center().y,fade(color,h*.67),1.2)
		rect(xpos,ypos,txw,35.,fade(DEEP,.93))
		ln(xpos,ypos,xpos+4.,ypos,color,1.8)
		center(label,xpos,ypos+24,txw,17,color,"bold")

func navigation(r,b,best):
	var s=g.s
	var d=s.annex
	var c=g.environs.cur()
	var dt=g.time if g.cfg.motion else 0.
	gradient(0,754,W,146,fade(DEEP,0.),fade(DEEP,.98))
	gradient(0,804,W,96,fade(DEEP,0.),fade(DEEP,.8))
	# The long horizontal household spine doubles as a quick navigation tool.
	var left=MAP_AXIS[0]
	var width=MAP_AXIS[1]-left
	var y=836.
	hit("a_map",left-8,y-19,width+16,39)
	ln(left,y,left+width,y,fade(PALE,.52),1.5)
	var span=width*(W/r.size.x)
	var x=left+(-r.position.x/r.size.x)*width
	rect(x,y-2.,span,4.,fade(LIT,.5))
	var groups=1 if d.inside else 3
	for i in range(groups):
		var ww=width/groups
		var tx=left+i*ww
		var active=i==d.room or d.inside
		var hover=not d.inside and hit("a_goto:"+str(i),tx,852,ww,37)
		fit(c.secret.name if d.inside else c.rooms[i].name,tx,876,ww-9,17,LIT if active or hover else DIM,"bold" if active else "ui",0)
		if i>0: ln(tx,y-4,tx,y+4,LINE)
	var shown={}
	for e in b.spots:
		if e.get("egg",false): continue
		var id="spot:"+e.id
		var px=left+width*e.at[0]
		var py=y
		for prev in shown:
			if absf(prev-px)<24. and absf(shown[prev]-py)<22.: py=py-24.
		shown[px]=py
		var col=SUN if not e.get("optional",false) else MINT if e.get("side",false) else PAPER
		if py!=y: ln(px,y,px,py,fade(col,.52),1.)
		disc(px,py,7.2,DEEP)
		var hot=hit(id,px-11,py-11,22,22)
		if seen(e): disc(px,py,3.8,DIM)
		else: dia(px,py,8. if hot else 5.7,col,not e.get("side",false))
		if hot: txt(e.name,clampf(px-73.,36.,W-208),py-22,18,col,"bold")
	var xx=left+width*s.stage_x
	poly([Vector2(xx-6.,y-15.),Vector2(xx+6.,y-15.),Vector2(xx,y-6.)],PAPER)
	if d.alternate or d.id!=1:
		var peer=left+width*d.position[1-d.pilot]
		disc(peer,y+11.,2.8,SUN)
	if not d.inside:
		if s.stage_x>.13:
			hit("a_nudge_l",0,344,88,197)
			arrow(46-5*cos(dt*2.),451,LIT,1.3,true)
		if s.stage_x<.87:
			hit("a_nudge_r",1512,344,88,197)
			arrow(1552+5*cos(dt*2.),451,LIT,1.3)
	var line="R   "+g.environs.who(1-d.pilot)
	pill("a_swap",line,697,818,138,54,false,not d.inside or d.seat,18)
	pill("scan","Q   环顾",847,818,117,54,false,true,18)
	if not d.inside:
		pill("a_join","C   对照  %d"%d.seen.size(),976,818,148,54,d.seen.size()>=2 and not d.linked,true,18)
		if primary_ready():
			pill("leave",b.exit+"   ›",1297,815,238,57,true,true,19)
		elif best!="":
			var item=g.stage.spot_from_id(best)
			pill("act","E    "+item.name,1247,815,288,57,false,true,18)
		else: right("A / D 横移    W / S 远近    E 查看",1167,851,365,17,PALE)
	else:
		pill("spot:e_keepsake","E    "+c.secret.keepsake,1002,818,218,54,d.choice<0,true,18)
		pill("leave","回到外间   ›",1297,815,238,57)
	var hud=82.
	if d.pilot==1 and d.id==1: hud=91.
	gradient(0,hud-2.,541.,60.,fade(DEEP,.68),fade(DEEP,0.),true)
	dia(103,hud+22.,4.,SUN if d.pilot else MINT)
	txt(g.environs.who(d.pilot),119,hud+30,21,LIT,"bold")
	var start=143+measure(g.environs.who(d.pilot),21,"bold")
	txt(c.eyes[d.pilot],start,hud+29,17,PALE)
	if not d.inside and d.linked and not d.door:
		gradient(400.,710.,800.,56.,fade(DEEP,.0),fade(DEEP,.87))
		center("在"+c.rooms[c.secret.door].name+"找到新的去处  ·  "+c.secret.device,400,748,800,20,SUN,"bold")

func draw_field():
	var st=g.stage
	var r=world_rect(st.camera)
	var a=g.s.annex
	var b=g.flow.active()
	paint(r)
	if g.environs.low():
		gradient(0,0,W,324,fade(Color("03112a"),.72),fade(DEEP,0.))
		for i in range(84):
			var h=1.+(2.1 if not st.walking else 5.5)*sin(i*3.25+g.time*5.)**2
			if absf(i-41.)<10. and g.sound.last_drop<.33: h+=16.*exp(-absf(i-41.)*.23)*sin(g.time*9.+i*.47)**2
			ln(665+i*3.2,737.-h,665+i*3.2,737.+h,fade(MINT,.7),1.5)
	hit("floor",0,86,W,810)
	var best=nearby()
	var top=[]
	for e in b.spots:
		var p=r.position+Vector2(e.at[0],e.at[1])*r.size
		if p.x<19. or p.x>W-19. or p.y<74. or p.y>793.: continue
		top.append([e,p])
	for q in top:
		var pt=q[1]
		var sz=34. if q[0].get("egg",false) else 50.
		hit("spot:"+q[0].id,pt.x-sz,pt.y-sz,2.*sz,2.*sz)
		mark(q[0],pt,best)
	navigation(r,b,best)

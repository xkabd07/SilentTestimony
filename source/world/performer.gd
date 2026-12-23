extends "res://ui/ink.gd"
# Side gait uses the distance actually travelled. Orthogonal directions
# are keyed on separately inked cels with their own registration points.
const Reach=preload("res://world/reach.gd")
var touch=preload("res://world/pad_motion.gd").new()
const PIVOT=.268
var linen=preload("res://world/linen_body.gd").new()
var at_rest=-1
var rest_since=.0
var prior_support=-1
var launch_feet=[]
var brake_feet=[]
const SETTLE=.314
var rig_id=""
var travel=.0
var drawn_travel=.0
var was_walking=false
var settling=.0
var phase_start=.0
var since_start=.0
var slide_foot=0
var along_wall=false
var depth_sign=0
var depth_steps=0.
var depth_dwell=.0
var depth_still=.0
var depth_landing=-1
var reversing_depth25=0.
var pending_depth25=0
var back_angle=false
var still_time=.0
var sample={}
var foot_samples=[]
var facing_pose=""
var turns
var gesture=""
var gait_bias=.0
var yaw_hint=0
var tracked=Vector2.ZERO
var target_local=Vector2.ZERO
var target_valid=false
const HEIGHT=1746.
const STRIDE=1248.
const DUTY=.588
const CONTACT=.256
const ROLL=.125
const OFF=.398
var garment=preload("res://world/garment.gd").new()
const SEG=416.
const HEAD_R=Rect2(48,1,416,421)
const HEAD_L=Rect2(48,429,416,451)
const COAT=Rect2(475,5,493,881)
const SLEEVE=Rect2(1077,80,176,374)
const FOREARM=Rect2(1077,412,176,284)
const HAND=Rect2(1108,667,145,178)
const BOOT=Rect2(1390,730,258,157)
var model=Transform2D.IDENTITY
var atlas
var indoors=false
var bare=false
var tan=false
var load_limb=0.
var mix=0.
var phase=0.
var direct=1
var old_time=.0
var intent=""
var goal=Vector2.ZERO
var action=.0
var span=.0
var look=0.
var desired=0.
var old_facing=1
var flip_time=.0
var last_foot=-1
var inspection=false
var task_load=0.
var pause_time=0.
var freeze=-1.
var hand_location=Vector2.ZERO
var last_hip=Vector2.ZERO
var actor_shade=Color.WHITE
var test_pose=false
var tint_near=Color.WHITE
var tint_far=Color.WHITE
var rig_scale=1.
var world=Vector2.ZERO

# Radians of shoulder excursion, elbow flex, forearm lag (fraction of
# stride), standing respiration, walking pitch, resting phase. The feet
# determine step length. These values never feed the ankle solver.
const CARRIAGE={
	"sleeprig":[.268,.116,.064,1.28,.029,1.36],
	"homerig":[.335,.173,.055,1.42,.035,.32],
	"articulation":[.371,.191,.053,1.50,.038,.74],
	"xrig25":[.409,.219,.061,1.69,.052,2.97],
	"jrig":[.313,.157,.048,1.32,.024,3.62],
	"trig":[.347,.17,.059,1.48,.047,5.41]
}
var pace=.0
var afterstep=.0

func carriage(cycle,turn,t,motion):
	var style=CARRIAGE.get(rig_id,CARRIAGE.articulation)
	var breath=style[3]*t+style[5]
	var rest=(sin(breath)+.17*sin(2.*breath-.67))*(1.-.78*mix) if motion else .0
	var push=(.38*mix+.62*pace)*(1.-.8*turn)
	var lead=TAU*(cycle-.018)
	var arm=cos(lead)*push*style[0]
	var bend=cos(lead-TAU*style[2])*push
	var loose=sin(lead-TAU*(style[2]+.043))*push
	# An open hand trails a direction change. It comes to rest with the
	# trailing shoe rather than hanging at full reach for one extra frame.
	return [rest,arm,bend*style[1],loose*.059,style[4]*pace,.015*afterstep]

func reset():
	pace=.0
	afterstep=.0
	garment.clear()
	launch_feet=[]
	brake_feet=[]
	prior_support=-1
	at_rest=-1
	rest_since=.0
	linen.bowed=false
	mix=0.
	phase=.689
	phase_start=phase
	since_start=.0
	settling=.0
	was_walking=false
	intent=""
	action=0.
	desired=0.
	look=0.
	inspection=false
	last_foot=-1
	flip_time=0.
	depth_sign=0
	depth_steps=.0
	depth_dwell=.0
	depth_still=.0
	depth_landing=-1
	reversing_depth25=0.
	pending_depth25=0
	back_angle=false
	still_time=.0
	gesture=""
	target_valid=false
	sample={}
	foot_samples=[]
	facing_pose=""
	if not g.s.is_empty(): direct=g.s.facing

func costume(agent=""):
	var person=g.s.get("solo","b") if agent=="" else agent
	if agent=="" and not g.s.has("solo") and g.s.get("mode","")=="field":
		person=g.flow.active().get("walker25",person)
	if person=="x":return "xrig25"
	if person=="j":return "jrig"
	if person=="t":return "trig"
	if person=="b" and g.environs.number()==1:return "sleeprig"
	return "homerig" if g.stage.in_home() else "articulation"

func stand_span(id,at_y,floor_y,ratio,agent=""):
	return Reach.distance_to_prop((floor_y-at_y)*HEIGHT/ratio,costume(agent),id)*ratio

# Integrate braking before changing fronts. Keep the pelvis on its
# footprint through the first two turn cels; only the outgoing cel
# is allowed to pick up lateral speed. A tap during a turn can cancel it.
func locomotion(dt,v,wish,accel,brake):
	if v*wish<.0:return move_toward(v,.0,brake*dt)
	var gain=accel
	if absf(wish)<=absf(v):gain=brake
	if g.cfg.motion and absf(v)<.01 and absf(wish)>.01 and (wish*direct<.0 or flip_time>PIVOT*.075):
		return .0
	# Late in single support the free foot must finish landing before
	# another push off. This state only applies while the heel is settling.
	if absf(v)<.01 and settling>SETTLE*.45 and not brake_feet.is_empty():
		if brake_feet[1-slide_foot][3]<-85. and brake_feet[slide_foot][2]>.0:return .0
	return move_toward(v,wish,gain*dt)

func ankles():
	# Use the actual in-between, including interrupted steps, not the
	# theoretical extreme of the full-speed walking cycle.
	if not SOLES.has(rig_id):rig_id="articulation"
	return [contact(phase,true,.0,.0),contact(phase+.5,false,.0,.0)]

func planted(feet):
	if feet[0][2]>.001:return 1
	if feet[1][2]>.001:return 0
	return 0 if feet[0][3]>=feet[1][3] else 1

func ready_at_object(facing):
	if not g.cfg.motion:return true
	return not was_walking and direct==facing and flip_time<=.0 and depth_sign==0 and pending_depth25==0 and settling<=.016

# On a complete reversal in depth, turn on the planted foot first.
# The profile is rendered by the articulated side view. The diagonal
# either side of it uses the keyed views, preserving left/right details.
func turn_in_depth25(dt,direction):
	if not g.cfg.motion or direction==0 or inspection:
		pending_depth25=0
		reversing_depth25=0.
		return false
	if pending_depth25!=direction:
		pending_depth25=0
		var from_view=depth_landing if depth_landing>=0 else at_rest
		if from_view<0 or (from_view>=5)==(direction>0):return false
		pending_depth25=direction
		reversing_depth25=.186
		depth_landing=-1
	reversing_depth25=maxf(0.,reversing_depth25-dt)
	if reversing_depth25>0.:return true
	pending_depth25=0
	return false

func stride_update(dt,delta,height,heading=0,hear=true,travel_y=.0):
	var direction=g.s.facing if heading==0 else heading
	# travel_y is in the walking plane, not apparent vertical screen pixels.
	var lateral=absf(delta)
	var velocity=Vector2(delta,travel_y).length()
	var rate=velocity/maxf(1.,dt*height*.78)
	var desired_pace=clampf(rate,.0,1.)
	pace=lerpf(pace,desired_pace,1.-exp(-dt*(14. if desired_pace>pace else 17.)))
	afterstep=lerpf(afterstep,desired_pace-pace,1.-exp(-dt*12.))
	if pace<.001:pace=.0
	garment.follow(dt,phase,rate,g.cfg.motion)
	var moving=velocity>.001
	var into=absf(travel_y)>lateral*(.95 if depth_sign!=0 else 1.51) and absf(travel_y)>.02
	if moving:
		depth_landing=-1
		still_time=.0
		if not was_walking:
			since_start=.0
			# Keep the last planted leg on the floor as the other one leaves.
			launch_feet=ankles()
			prior_support=planted(launch_feet)
			phase=floorf(phase)+CONTACT+.5*prior_support-launch_feet[prior_support][3]/STRIDE
			phase_start=phase
			last_foot=floori(phase*2.)
		settling=.0
		var advance=velocity if into else lateral
		var increment=advance*HEIGHT/maxf(1.,height)
		travel+=increment
		phase+=increment/STRIDE
		since_start+=increment
		var step=floori(phase*2.)
		if step!=last_foot:
			if mix>.23 and hear and since_start>118.:
				g.sound.fx("shoe" if bare else "step",.24 if bare else .41,(.89 if bare else .95) if step%2 else 1.05)
			last_foot=step
	else:
		still_time+=dt
		if was_walking:
			# During double support, unload the rear foot. If the other
			# shoe is already swinging, let it land before lifting this one.
			brake_feet=ankles()
			slide_foot=1-planted(brake_feet)
			settling=SETTLE if g.cfg.motion else 0.
		settling=maxf(.0,settling-dt)
	mix=move_toward(mix,1. if moving else .0,dt*(7.5 if moving else 5.65))
	was_walking=moving
	flip_time=maxf(.0,flip_time-dt)
	depth_dwell=maxf(.0,depth_dwell-dt)
	if into and g.cfg.motion and not inspection:
		var sign_y=1 if travel_y>.0 else -1
		if depth_sign!=sign_y:depth_steps=.0
		depth_sign=sign_y
		back_angle=sign_y>0
		depth_steps+=absf(travel_y)*HEIGHT/maxf(1.,height)
		depth_dwell=.247
		depth_still=.0
		flip_time=.0
	elif depth_sign!=0:
		depth_still+=dt
		if moving and lateral>absf(travel_y)*1.5 or inspection or depth_dwell<=0.:
			if not moving and not inspection:
				depth_landing=(9 if direction>0 else 5) if depth_sign>0 else (0 if direction>0 else 4)
			depth_sign=0
			depth_dwell=.0
			old_facing=direction
			flip_time=PIVOT*.49 if g.cfg.motion else 0.
	if direct!=direction:
		var reverse=flip_time>.0 and old_facing==direction
		var start_view=depth_landing if depth_landing>=0 else at_rest
		depth_landing=-1
		old_facing=direct
		direct=direction
		if not into:
			if not reverse:
				back_angle=start_view>=5 if start_view>=0 else travel_y>.0 or (absf(travel_y)<.1 and direction>0 and not inspection)
			flip_time=(PIVOT-flip_time if reverse else PIVOT) if g.cfg.motion else 0.
		# Stride launch is solved from the actual ankle pose above. Do not
		# reset phase a second time on the frame a facing change is reported.
	look=lerpf(look,desired,1.-exp(-dt*6.))
	if intent!="":action+=dt
	if moving or inspection or depth_sign!=0 or flip_time>.0 or settling>.0:
		at_rest=-1
		rest_since=.0
	else:rest_since+=dt

func perform(id,at,view_only=false):
	if not g.cfg.motion:return false
	depth_landing=-1
	intent=id
	action=.0
	inspection=true
	goal=at
	gesture="look" if view_only or Reach.consider(id) else "touch"
	var obj=id.trim_prefix("inspect_")
	var source=g.stage.spot_from_id(obj)
	var entry=g.bench.reading.entries.get(g.bench.reading.mark_for(g.s.chapter,obj),{})
	touch.start(g.s.chapter,obj,source.get("name",""),entry.get("way",""),gesture=="look")
	var span_s=.91 if at.y>.57 else .796
	if obj in ["boots","heater","body"]:span_s=1.10
	if obj=="homebook":span_s=1.52
	if obj in ["window","leak","chair","bag"]:span_s=.96
	if obj in ["hand","shared","plate"]:span_s=1.08
	if obj=="window":g.sound.fx("wind",.14)
	if gesture=="look":span_s=1.11 if view_only else .77
	span=span_s+float(touch.pose[8]) if obj!="homebook" else span_s
	return true

func stop():
	intent=""
	inspection=false
	action=.0
	desired=.0
	gesture=""
	target_valid=false

func finished():
	return inspection and action>=span

func part(area:Rect2,anchor:Vector2,pos:Vector2,angle:float,scale2:Vector2,color:Color):
	var local=Transform2D(angle,scale2,0.,pos)
	g.draw_set_transform_matrix(model*local)
	g.draw_texture_rect_region(atlas,Rect2(area.position-anchor,area.size),area,color,false,true)

func cap(p,r,c):
	g.draw_set_transform_matrix(model)
	g.draw_circle(p,r+4,Color("1b1929"),true,-1,true)
	g.draw_circle(p,r,c,true,-1,true)

# The active radius of the sole changes while it rolls. Sample the
# actual contact envelope, in local mm after the two footwear scales.
const SOLES={
	"sleeprig":[Vector2(-36,86),Vector2(-25,89.7),Vector2(-6,90.6),Vector2(63,91.5),Vector2(98,94.4),Vector2(145,93.4),Vector2(167,87.7)],
	"jrig":[Vector2(-47,95.8),Vector2(-25,98.7),Vector2(94,98.7),Vector2(127,96.7),Vector2(157,91.8),Vector2(173,86.)],
	"trig":[Vector2(-47,98.7),Vector2(-19,101.7),Vector2(94,103.6),Vector2(128,100.6),Vector2(150,97.7),Vector2(167,93.8)],
	"articulation":[Vector2(-46,98.7),Vector2(-22,100.7),Vector2(89,101.7),Vector2(126,99.7),Vector2(149,95.7),Vector2(169,93.8)],
	"xrig25":[Vector2(-46,95.7),Vector2(-17,101.7),Vector2(84,102.7),Vector2(126,99.7),Vector2(149,95.7),Vector2(169,89.8)],
	"homerig":[Vector2(-46,94.8),Vector2(-16,101.7),Vector2(85,102.7),Vector2(126,99.7),Vector2(149,95.7),Vector2(169,89.8)]
}

func roll(r):
	var sn=sin(r)
	var cs=cos(r)
	var y=-INF
	var pivot=Vector2.ZERO
	for p in SOLES[rig_id]:
		var h=p.y*cs+p.x*sn
		if h>y:
			y=h
			pivot=p
	# Undo the arc of the ankle about the ball of the foot.
	return Vector2(pivot.x*(1.-cs)+pivot.y*sn,-y)

func contact(q,near,reach,low):
	var progress=fposmod(q,1.)
	var lift=.0
	var r=.0
	var x=.0
	var side=-1. if near else 1.
	if progress<DUTY:
		x=STRIDE*(CONTACT-progress)
		r=-ROLL*(1.-smoothstep(.0,.076,progress))+OFF*smoothstep(.428,DUTY,progress)
	else:
		var u=(progress-DUTY)/(1.-DUTY)
		var u2=u*u
		x=STRIDE*(CONTACT-DUTY+3.*u2-2.*u2*u-(1.-DUTY)*u)
		lift=(91. if bare else 102.)*sin(PI*u)*(.84+.22*cos(PI*u))
		r=lerpf(OFF,-ROLL,smoothstep(.05,.86,u))+.24*sin(TAU*u)*sin(PI*u)
	var rest=side*(80.+reach*23.+low*121.)
	# A planted ankle is never interpolated toward a walking pose.
	# On the first swing invoke a shorter pickup from rest.
	if was_walking and launch_feet.size()==2 and since_start<STRIDE*.51:
		var k=0 if near else 1
		var takeoff=launch_feet[k]
		var offset=CONTACT-launch_feet[prior_support][3]/STRIDE
		if k!=prior_support and since_start<(.5-offset)*STRIDE:
			var delay=maxf(.0,(DUTY-.5-offset)*STRIDE)
			var u=smoothstep(delay,(.5-offset)*STRIDE,since_start)
			# The ankle is fixed in world coordinates while both feet bear
			# weight. Carry the toe forward from exactly that position.
			x=lerpf(takeoff[3]-since_start,x,u)
			r=lerpf(takeoff[1],r,u)
			lift=lerpf(takeoff[2],lift,sqrt(u))
		elif k==prior_support:
			r=lerpf(takeoff[1],r,smoothstep(.0,85.,since_start))
	elif not was_walking:
		if settling<=.0 or brake_feet.size()!=2:
			return [Vector2(rest,.0)+roll(.0),.0,.0,rest]
		var landed=brake_feet[0 if near else 1]
		x=landed[3]
		lift=landed[2]
		r=landed[1]
		# Place the airborne shoe first, then free the support foot.
		var progress_stop=1.-settling/SETTLE
		var carry=near==(slide_foot==0)
		var settle=smoothstep(.0,.55,progress_stop) if carry else smoothstep(.55,1.,progress_stop)
		var distance=absf(x-rest)
		x=lerpf(x,rest,settle)
		lift=lift*(1.-settle)+minf(38.,distance*.21)*sin(settle*PI)
		r*=1.-settle
	return [Vector2(x,-lift)+roll(r),r,lift,x]

func draw_leg(hip,ankle,rot,near):
	var shade=tint_near if near else tint_far
	var d=ankle-hip
	var h=sqrt(maxf(0.,SEG*SEG-d.length_squared()*.25))
	var knee=(hip+ankle)*.5+Vector2(d.y,-d.x).normalized()*h
	if bare:
		part(Rect2(1412,732,258,155),Vector2(1467,779),ankle,rot,Vector2(.964,.954),shade)
	g.draw_set_transform_matrix(model)
	garment.bind(rig_id,atlas)
	garment.leg(g,atlas,hip,knee,ankle,rot,shade)
	if not bare:part(BOOT,Vector2(1457,778),ankle,rot,Vector2(.985,.987),shade)

func draw_arm(shoulder,first,elbow_bend,wrist,near):
	var shade=tint_near if near else tint_far
	var elbow=shoulder+Vector2.DOWN.rotated(first)*274.
	var second=first+elbow_bend
	var hand=elbow+Vector2.DOWN.rotated(second)*241.
	if near: hand_location=hand
	if bare:
		linen.arm(self,shoulder,elbow,hand,first,second,second+wrist,near,shade)
		return
	cap(elbow,54,(Color("252434") if indoors else Color("bd9372") if tan else Color("c0b9c9"))*shade)
	part(SLEEVE,Vector2(1165,170),shoulder,first,Vector2(1.11,1.015),shade)
	var changed=false
	if near and inspection and gesture=="touch" and rig_id=="articulation":
		changed=touch.draw(g.tex("glovecels23"),g,model,hand,second+wrist,shade,action/maxf(.01,span))
	if not changed:part(HAND,Vector2(1177,681),hand,second+wrist,Vector2(.94,.91),shade)
	if rig_id=="jrig" and near==(model.x.x>.0) and g.s.get("chapter","") not in ["008","096","098"]:
		wristcase(hand,second,near,shade)
	part(FOREARM,Vector2(1166,434),elbow,second,Vector2(1.045,.988),shade)

func wristcase(p,fore,front,shade):
	# The band buckles on the inside. Only the edge of the case is
	# normally visible below the cuff. No extra watch on the left wrist.
	var stroke=Color("18152a")*shade
	var leather=Color("763b2f")*shade
	var gold=Color("f6be72")*shade
	var shell=Color("fff1da")*shade
	g.draw_set_transform_matrix(model*Transform2D(fore,Vector2(1.,1.),0.,p))
	rect(-36.,1.,69.,24.,stroke)
	rect(-33.,3.,64.,19.,leather)
	ln(-30.,19.,28.,19.,Color("c57d4d")*shade,1.8)
	if front:
		g.draw_set_transform_matrix(model*Transform2D(fore-PI*.5,Vector2(1.,.92),0.,p+Vector2.DOWN.rotated(fore)*13.))
		for i in [-1.,1.]:
			poly([Vector2(-22.,5.)*i,Vector2(-5.,-19.)*i,Vector2(23.,-24.)*i,Vector2(36.,-27.)*i,Vector2(23.,4.)*i,Vector2(6.,15.)*i],stroke)
			poly([Vector2(-13.,1.)*i,Vector2(.0,-16.)*i,Vector2(29.,-23.)*i,Vector2(16.,1.)*i],shell)
		disc(0,0,21.,gold)
		disc(0,0,18.5,shell)
		disc(0,0,12.,Color("252544")*shade)
		dia(0,-8.,3.6,gold)
	else:
		rect(-11.,1.,17.,22.,gold)
		rect(-8.,4.,11.,15.,leather)
		disc(13.,13.,2.7,shell)
		disc(22.,13.,2.7,stroke)

func draw_actor(foot,height,shade,motion=true,agent="",heading=0):
	drawn_travel=travel
	rig_id=costume(agent)
	tan=rig_id=="trig"
	bare=rig_id=="sleeprig"
	indoors=rig_id in ["homerig","jrig","xrig25"]
	atlas=g.tex(rig_id)
	if not atlas:return
	world=foot
	rig_scale=height/HEIGHT
	tint_near=shade
	tint_far=shade*Color(.73,.76,.84,1.)
	var t=g.time if motion else 0.
	var rphase=fposmod(phase,1.)
	var turn=sin(PI*flip_time/PIVOT)
	var bearing=carriage(rphase,turn,t,motion)
	var weight=bearing[0]
	var reach=.0
	var low=.0
	var onset=.0
	var facing=float(g.s.facing if heading==0 else heading)
	var rest_y=-925.
	var posture=[]
	var seen=inspection and gesture=="look"
	sample={}
	foot_samples=[]
	facing_pose=""
	if inspection:
		var u=clampf(action/maxf(.01,span),.0,1.)
		onset=smoothstep(.06,.69,u)
		if intent=="inspect_homebook":onset=smoothstep(.04,.49,u)
		target_local=(g.stage.position_on([goal.x,goal.y])-foot)/rig_scale
		target_local.x*=facing
		target_valid=true
		if not seen:
			posture=Reach.posture(-target_local.y,rig_id,intent)
			if intent!="inspect_homebook":posture=touch.station(posture,rig_id,target_local,intent)
			reach=onset
			low=onset*posture[3]
	if motion and not inspection and not was_walking and depth_sign==0 and flip_time<=.0 and settling<=.0:
		at_rest=rest_view(foot,height,facing)
	if motion and (depth_sign!=0 or flip_time>.0 or at_rest>=0):
		if not turns:turns=preload("res://world/turn_cels.gd").new(g)
		facing_pose=turns.render(self,foot,height,shade,facing)
		if facing_pose!="":return
	var far=contact(rphase+.5,false,reach,low)
	var near=contact(rphase,true,reach,low)
	var gait=cos(TAU*(rphase-.018))*mix*(1.-turn*.76)
	var hip=Vector2(-7.+(3.*weight if motion else 0.),rest_y+3.*weight*(1.-mix))
	hip.y+=mix*(25.+18.*cos(2.*TAU*(rphase-.056)))
	for k in 2:
		var leg=far if k==0 else near
		var dx=leg[0].x-hip.x-(17. if k==0 else -12.)
		var max_y=leg[0].y-sqrt(maxf(1.,(SEG*2.-4.)**2-dx*dx))
		hip.y=maxf(hip.y,max_y)
	hip.y+=1.+31.*turn
	var tilt=-.05*turn+.013+bearing[4]+bearing[5]+.004*weight+.011*gait
	if reach>.0:
		hip=hip.lerp(posture[0],reach)
		tilt=lerpf(tilt,posture[1],reach)
	if seen:
		# The overhead vista and a seal below eye level need opposite poses.
		# Keep both hands away from the pane and follow it with the eyes.
		var down=smoothstep(-1470.,-870.,target_local.y)
		tilt=lerpf(tilt,lerpf(-.073,.19,down),onset)
		hip+=Vector2(-22.,74.)*down*onset
	# Hips carry the head, which follows the spine rather than pointing at
	# an arbitrary cursor coordinate while walking.
	last_hip=hip
	var neck=hip+Vector2(-7,-527).rotated(tilt)
	var socket=Reach.style(rig_id).rotated(tilt)
	if reach>.0:socket=socket.lerp(posture[2],reach)
	var shoulder=hip+socket
	var neck_angle=clampf(look,-.181,.257)+.008*gait+.005*weight-.32*bearing[5]
	if inspection:
		var pitch=clampf((target_local.y-neck.y)/1060.,-.256,.615)
		if seen:pitch=clampf(atan2(target_local.y-neck.y-108.,maxf(200.,target_local.x-neck.x))*.74,-.192,.58)
		pitch=clampf(pitch+float(touch.pose[7])*(1.-low)*onset,-.266,.621)
		neck_angle=lerpf(neck_angle,pitch,smoothstep(.0,.396,action))
		neck+=Vector2(4.,12.)*reach
	neck_angle=tilt+clampf(wrapf(neck_angle-tilt,-PI,PI),-.235,.239)
	if flip_time>PIVOT*.52:facing=old_facing
	model=Transform2D(0.,Vector2(rig_scale*facing,rig_scale),0.,foot)
	for leg in [far,near]:
		var a=leg[0]
		g.draw_set_transform_matrix(model*Transform2D(0.,Vector2(1.,.116),0.,Vector2(a.x+42.,3.)))
		g.draw_circle(Vector2.ZERO,122,fade(DEEP,clampf(.49+(a.y+105.)*.0028,.07,.49)),true,-1,true)
		if g.is_replay:foot_samples.append([leg[3],leg[2],a.x,a.y,leg[1]])
	var swing=bearing[1]
	var back_arm=.013-swing+tilt*.25
	# Counterbalance with the free arm in a squat. Ji keeps his sleeve
	# clear of the worktop, Tan leans with his left hand on his knee.
	var back_pose=Vector3(back_arm,-.144-maxf(.0,bearing[2])-.4*low,-.025-bearing[3])
	if reach>.0:
		var brace=touch.back_hand(rig_id,low)
		back_pose=back_pose.lerp(brace,smoothstep(.0,.837,reach))
	draw_arm(shoulder+Vector2(55,-18),back_pose.x,back_pose.y,back_pose.z,false)
	# The far wrist belongs on the far side of both thighs. This also
	# prevents fingers appearing underneath the shirt at the end of a reach.
	draw_leg(hip+Vector2(17,0),far[0],far[1],false)
	draw_leg(hip+Vector2(-12,0),near[0],near[1],true)
	var head_turn=-.05*onset if seen else -.077*turn
	head_turn=clampf(neck_angle+head_turn-tilt,-.235,.239)+tilt-neck_angle
	if bare:linen.upper(self,hip,tilt,neck_angle,facing,tint_near)
	elif rig_id in ["homerig","xrig25"]:
		part(COAT,Vector2(795,611),hip,tilt,Vector2(1.09,1.02),tint_near)
	else:
		g.draw_set_transform_matrix(model)
		garment.coat(g,atlas,hip,tilt,tint_near,low)
	if not bare:
		if facing>0:part(HEAD_R,Vector2(251,348),neck,neck_angle+head_turn,Vector2(.787,.787),tint_near)
		elif rig_id=="xrig25":part(Rect2(48,416,416,457),Vector2(282,782),neck,neck_angle+head_turn,Vector2(-.787,.787),tint_near)
		else:part(HEAD_L,Vector2(289,782),neck,neck_angle+head_turn,Vector2(-.787,.787),tint_near)
	var first=(.006 if bare else .035)+swing*(.82 if bare else .94)+.018*weight
	var second=-.144-maxf(-bearing[2],.0)
	var wrist=.031-.031*weight+bearing[3]
	if reach>.0:
		var progress_aim=action/maxf(.01,span)
		var resolved=Reach.solve(target_local,shoulder,rig_id,intent) if intent=="inspect_homebook" else touch.guide(target_local,shoulder,rig_id,intent,progress_aim)
		first=lerp_angle(first,resolved.x,reach)
		second=lerp_angle(second,resolved.y,reach)
		wrist=lerpf(wrist,resolved.z,reach)
		var pick=Reach.fingertip(shoulder,Vector3(first,second,wrist),rig_id)
		tracked=model*pick
		if reach>.992 and g.is_replay:
			var d=target_local-pick
			sample={"who":rig_id,"id":intent,"at":goal,"world":world,"tip":tracked,"target":model*target_local,"clearance":Reach.spacing(intent),"miss":d.length()-Reach.spacing(intent),"behind":d.dot((target_local-shoulder).normalized())<-.08,"flex":rad_to_deg(second),"bend":low,"facing":facing,"height":height}
	draw_arm(shoulder,first,second,wrist,true)
	if not sample.is_empty():
		sample.contact_kind=touch.kind
		sample.contact_cel=touch.hand_frame if rig_id=="articulation" else -1
		sample.terminal_angle=touch.attack
		sample.safe=touch.angle_safe
		sample.pad_error=touch.physical_tip.distance_to(tracked) if rig_id=="articulation" and touch.hand_frame>=0 else .0
		if bare:sample.pad_error=linen.terminal.distance_to(tracked)
	g.draw_set_transform(Vector2.ZERO)

func rest_view(feet,h,side):
	# Look toward the far bench on entry or the person one is waiting for.
	# No random toggling. A prompt or a first step can interrupt on any frame.
	if not g.stage or g.s.get("mode","")!="field":return -1
	if pending_depth25!=0:
		if reversing_depth25>.106:return -1
		if pending_depth25>0:return 9 if side>0 else 5
		return 0 if side>0 else 4
	if depth_landing>=0:return depth_landing
	var peer=self!=g.stage.puppet
	if peer:
		if rest_since<.25:return -1
		return 0 if side>0 else 4
	if not g.stage.approaching.is_empty() or g.stage.manual or g.stage.target>=.0:return at_rest
	if g.environs.roaming():
		if g.environs.low():return -1
		var a=g.s.annex
		# Keep the right cheek visible while control passes to the player.
		# A timer cannot turn Bai away from the floor tile when he's still.
		if a.id==1 and not a.inside:
			if absf(g.s.stage_x-.117)<.0001 and absf(a.depth-.48)<.0001:return 0 if side>0 else 4
			# Horizontal travel ends in profile. Only an explicit depth
			# input turns him to look through the wall or toward the viewer.
			return -1
		if rest_since<.47:return -1
		if a.depth<.35:return 0 if side>0 else 4
		if a.id>1 and not a.inside:
			return 0 if a.position[1-a.pilot]>=a.position[a.pilot] else 4
		return 9 if side>0 else 5
	if g.street.roaming():return -1
	var seen=g.s.get("temp",{}).get("seen",[])
	var front=false
	var dir=side
	var nearest=INF
	for obj in g.flow.active().get("spots",[]):
		if obj.id in seen:continue
		var target_point=g.stage.position_on(obj.at)
		var gap=target_point.distance_to(feet-Vector2(.0,h*.426))
		if gap<nearest:
			nearest=gap
			dir=1 if target_point.x>feet.x else -1
			front=target_point.y>feet.y-h*.434
	if nearest==INF:return 0 if dir>0 else 4
	if rest_since<.49 and g.stage.field_age>.5:return -1
	return (0 if dir>0 else 4) if front else (9 if dir>0 else 5)


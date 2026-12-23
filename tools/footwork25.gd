extends SceneTree
# Sample the same locomotion and ankle solver used by the playable actors.
# World-space millimetres, independent of the window and camera.
const Actor=preload("res://world/performer.gd")
var s={"facing":1}
var cfg={"motion":true}
var count=0
var total_frames=0
var peaks={}
var worst={}
var failures=[]
var current=""

func mark(label,value):
	if value>peaks.get(label,-1.):
		peaks[label]=value
		worst[label]=current

func check(rig,rate,hold,intermission):
	var dt=1./float(rate)
	var a=Actor.new(self)
	a.reset()
	a.rig_id=rig
	a.bare=rig=="sleeprig"
	var v=.0
	var world=.0
	var last=[]
	var last_phase=[]
	var height=579.
	var wait=roundi(intermission*rate)
	var frames=roundi(hold*rate)
	var time=frames+maxi(0,wait)+(frames if wait>=0 else 0)+rate
	for i in time:
		var wish=412. if i<frames or (wait>=0 and i>=frames+wait and i<2*frames+wait) else .0
		v=a.locomotion(dt,v,wish,1660.,2180.)
		var dx=v*dt
		world+=dx*a.HEIGHT/height
		a.stride_update(dt,dx,height,1,false)
		var feet=[a.contact(a.phase,true,.0,.0),a.contact(a.phase+.5,false,.0,.0)]
		current="%s %dHz %.3fs restart %.3fs frame %d"%[rig,rate,hold,intermission,i]
		total_frames+=1
		var now=[]
		for k in 2:
			var sole=Vector2(world+feet[k][3],feet[k][2])
			now.append(sole)
			if not last.is_empty():
				var distance=sole.distance_to(last[k])
				var speed=distance*rate/1000.
				mark("foot_mps",speed)
				if i<frames and i*dt<.18:mark("launch_mps",speed)
				if v==0.:mark("brake_mps",speed)
				if wait>0 and i==frames+wait:mark("resume_mps",speed)
				if v>0. and last[k].y==.0 and sole.y==.0 and not last_phase.is_empty() and last_phase[k]<a.DUTY and fposmod(a.phase+k*.5,1.)<a.DUTY:
					mark("planted_mm",distance)
		if minf(feet[0][2],feet[1][2])>.001:mark("no_contact_mm",minf(feet[0][2],feet[1][2]))
		last=now
		last_phase=[fposmod(a.phase,1.),fposmod(a.phase+.5,1.)]
	if not is_zero_approx(v) or a.settling>0. or not is_equal_approx(last[0].y,0.) or not is_equal_approx(last[1].y,0.):failures.append(current)
	count+=1

func _initialize():
	for rig in ["sleeprig","homerig","articulation","trig","jrig","xrig25"]:
		for rate in [30,60,120]:
			for duration in [1./rate,.05,.097,.145,.188,.22,.296,.382,.469,.54,.683,.842,1.023,1.182,1.432]:
				for wait in [-1.,.086,.16,.253,.47]:check(rig,rate,duration,wait)
	print("FOOTWORK ",count," walks / ",total_frames," ticks ",peaks)
	print(worst)
	print("Unsettled ",failures.size())
	quit(1 if not failures.is_empty() or peaks.get("no_contact_mm",0.)>.01 or peaks.get("planted_mm",0.)>.1 or peaks.get("foot_mps",0.)>6. else 0)

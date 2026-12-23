extends RefCounted
# All gestures go through the same Viewport events as the rest of the capture.
var args=OS.get_cmdline_user_args()
var device
var seen={}
var bookmark=-1.

func record(r,g):
	var s=g.s
	var id=g.stage.supper.frame_for(s)
	var t=g.flow.char_time
	if s.key=="knock" and s.line<=1:r.snap("eve_door_"+str(int(s.line))+"_"+str(int(minf(t*5.,24.))))
	if s.key=="soup" and s.line==4:r.snap("eve_tools_"+str(int(minf(t*6.,10.))))
	if id=="landing22" and t<1.54:r.snap("eve_sole_"+str(int(t*15.)))
	if s.key=="soup" and s.line in [0,4,5,7,8,10,11,12]:r.snap("eve_room_"+str(s.line))
	if s.key=="salt" and s.line==2:r.snap("eve_cup_"+str(int(minf(2.,t*3.))))
	if id=="serving22" and s.has("tray22"):
		var z=s.tray22
		var tag="lift" if z.lift<1. else "reach" if z.reach<1. else "carry"
		var p=z.lift if tag=="lift" else z.reach if tag=="reach" else z.release
		r.snap("eve_"+tag+"_"+str(int(p*7.)))
		if g.stage.supper.held:r.snap("eve_held_"+str(int(p*7.)))
		if z.lift>=1. and not z.take and z.reach<.01 and t>1.28:r.snap("eve_pause")
		if z.reach>.2 and z.reach<.62 and bookmark>=.0:r.snap("eve_restored")
	elif id!="":r.snap("eve_"+id+"_"+str(mini(12,int(t*5.))))

func plan(r,g):
	var s=g.s
	var checking="--evening-only" in args
	var id=g.stage.supper.frame_for(s)
	if s.mode!="talk":return false
	if s.key=="knock" and s.line==0:
		if (not r.quick or checking) and g.flow.char_time<4.91:return true
		if not g.hots.any(func(h):return h[0]=="leaf:open"):return true
		if "--point-only" in args:r.tap("leaf:open",.42)
		else:r.drag("leaf:open","@",.41,.516,Vector2(1039.,432.),Vector2(621.,443.))
		return true
	if checking and s.key=="knock" and s.line==1 and g.flow.char_time<1.37:return true
	if checking and s.key=="soup" and s.line==4 and g.flow.char_time<2.06:return true
	if id!="":seen[id]=true
	if g.stage.supper.waiting():
		if s.tray22.take:return true
		if s.tray22.lift<1. or not g.hots.any(func(h):return h[0]=="cup:catch"):return true
		if checking and g.flow.char_time<1.41:return true
		if "--evening-load" in args:
			if r.once("touch_bowl"):
				r.drag("cup:catch","cup:catch",1.32,.68,Vector2(1351.,625.),Vector2(1216.,530.))
				return true
			if r.once("cup_mark"):
				bookmark=s.tray22.reach
				if bookmark<.2 or bookmark>.7:
					r.finish(false,"换手前的手臂位置不符");return true
				r.chain([["save",1.33],["slot:6",1.49],["tab:load",1.58],["slot:6",1.57],["accept",1.32]])
				return true
			if not is_equal_approx(bookmark,s.tray22.reach):
				r.finish(false,"换手读档漂移");return true
			r.report["cup_restore"]=[bookmark,s.tray22.reach]
		if "--evening-auto" in args:
			if not g.auto:r.tap("auto",1.43)
		elif "--evening-pad" in args or "--evening-keys" in args:
			if not device:device=preload("res://game/cold_controls.gd").new("--evening-pad" in args)
			device.feed(r,g,KEY_SPACE,JOY_BUTTON_A,"接碗")
		elif "--point-only" in args:r.tap("cup:rim",1.23)
		else:
			r.drag("cup:catch","cup:rim",1.57,.742)
		return true
	if r.quick and checking and id!="" and id!="serving22" and g.flow.char_time<2.37:return true
	if checking and s.key=="salt" and s.line==2 and g.flow.char_time>=.87:
		r.report.supper=seen.keys()
		var sounds=g.sound.contact_tally
		var ok=true
		for key in {"leafseat22":1,"toll22":6,"longtoll22":2,"boottray22":1}:
			if sounds.get(key,0)!={"leafseat22":1,"toll22":6,"longtoll22":2,"boottray22":1}[key]:ok=false
		for key in g.stage.supper.ILLUSTRATIONS:
			if not seen.has(key) or key not in g.files.profile.cg:ok=false
		for key in ["catch22","linen22","close22","falloff22","fanhome22"]:
			if sounds.get(key,0)!=1:ok=false
		if g.cfg.motion and sounds.get("sway22",0)!=1:ok=false
		if sounds.get("wetsole22",0)!=4 or s.loc!="旧港公寓  /  家" or s.has("tray22"):ok=false
		r.finish(ok,"送汤、换手、袖口、楼道、回家" if ok else "场面或触物音丢失")
		return true
	if checking and s.key=="salt" and s.line==2:return true
	if checking and s.key=="registry":
		r.finish(false,"未在末句验收");return true
	return false

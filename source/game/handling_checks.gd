extends RefCounted
# Navigation for exported builds. Never edits the current play record.
static func enabled():
	return "--hands-on" in OS.get_cmdline_user_args()
static func mark(q):
	return "%s_%d_%d_%d_%d_%d_%s_%s"%[q.id,q.phase,q.marks,q.first,q.second,int(q.swapped),q.actor,q.part]
static func still(r,g):
	if not r.contact or g.shell.panel!="" or g.cut>.02 or g.s.is_empty():return
	if g.handling.active():
		var q=g.s.examine
		var key="hf_"+mark(q)
		if "--cel-hands" in OS.get_cmdline_user_args() and g.time-g.stage.acting.last_stamp<.12:
			for name in g.stage.acting.evidence:
				if name.begins_with("seamclosing21") or name.begins_with("rightbrace21"):
					r.snap("hf_"+name)
		if q.part!="":key+=str(g.s.line)
		if q.get("stow",0)>0:key+="_s"+str(q.stow)
		if q.id=="098" and q.phase==4:key+="_"+str(q.slide)
		if g.handling.held!="":
			if g.handling.drift<10.:return
			if g.handling.held=="nestslide" and g.handling.pressure>.49 and g.handling.pressure<.64:r.snap("hf_slide_half")
			if g.handling.held=="pinhome" and g.handling.pressure>.43 and g.handling.pressure<.63:r.snap("hf_raise_both")
			r.snap("hf_grip_"+g.handling.held+str(int(g.handling.drift>119.)))
		elif g.handling.anim!="":
			if g.handling.t>.31 and g.handling.t<.81:r.snap("hf_action_"+g.handling.anim)
		elif r.mode_age>.105:
			r.snap(key+("_oops" if g.handling.age>0. else ""))
	elif g.s.mode=="finish" and g.s.chapter in ["001","098"]:r.snap("hf_offer"+g.s.chapter)
	elif g.handling.ready_for("001"):r.snap("hf_drawer")
static func plan(r,g):
	if not enabled():return false
	var args=OS.get_cmdline_user_args()
	var s=g.s
	var thorough="--wrong-hands" in args
	var save="--save-hands" in args
	var tap_only="--tap-hands" in args
	var actor="b" if "--b-pulls" in args else "j"
	var both="--both-pull" in args
	if s.mode=="finish" and s.chapter in ["001","098"] and "--hands-before-case" not in args:
		var id="pair" if s.chapter=="001" else "098"
		# Check the hand scene on its own return. A later partner investigation
		# legitimately appends two exhibits and three choices at this same screen.
		if r.report.get("done_"+id,false):return false
		var now=[s.trust,s.ev.keys(),s.links.size(),s.saved_chapters.size(),s.decisions.size()]
		if r.once("hf_"+id):
			r.report["invariant_"+id]=now
			r.report["returns_"+id]=0
			r.tap("hf:"+id,3.2)
			return true
		if not s.flags.has(s.chapter+".touched_"+id) or not g.handling.TROPHY[id] in g.files.profile.ach:
			r.finish(false,"未记录二人时刻 "+id)
			return true
		if r.report["invariant_"+id]!=now:
			r.finish(false,"手部支线意外改变案卷")
			return true
		r.report["returns_"+id]+=1
		if id=="pair" and both and r.once("hf_other"):
			r.tap("hf:pair",2.)
			return true
		if id=="pair" and both and not (s.flags.has("001.hand_b") and s.flags.has("001.hand_j")):
			r.finish(false,"两人尚未互换分工")
			return true
		r.report["done_"+id]=true
		return false
	if not g.handling.active():return false
	var m=g.handling
	var q=m.record()
	if m.anim!="":return true
	var checksum=g.flow.signature()
	if checksum=="invalid":
		r.finish(false,"无效手部进度 "+mark(q))
		return true
	if s.mode=="talk":
		if save and q.part=="finish" and r.once("hf_save_talk_"+q.id):
			persist(r,6)
			return true
		return false
	if not s.mode=="handling":return false
	if q.id=="pair":
		if q.phase==0:r.tap("hf:"+actor,2.1)
		elif q.phase==1 and thorough and r.once("wrong_field"):r.tap("hf:full",1.7)
		elif q.phase==2 and thorough and r.once("wrong_counter"):r.tap("hf:stamp",1.7)
		else:r.tap(["","hf:seal","hf:time","hf:revoke"][q.phase],1.7)
		return true
	if m.closing(q):
		if save and r.once("hf_save_stow"+str(q.stow)):
			persist(r,6)
			return true
		if q.stow==1:
			if thorough and r.once("hf_no_packing"):r.tap("hf:block",1.92)
			elif thorough and r.once("hf_half_close"):r.drag("hf:pinhome","@",1.42,.79,m.surface.STAND,m.surface.STAND-Vector2(0.,78.))
			elif tap_only:r.tap("hf:pinhome",1.61)
			else:r.drag("hf:pinhome","@",2.03,1.82,m.surface.STAND,m.surface.STAND-Vector2(.0,144.))
		else:
			var finger=m.surface.SLOT_IN+Vector2(-m.surface.SLIP_WIDTH*.5+9.,.0)
			if thorough and r.once("hf_stop"):r.tap("hf:latch",1.87)
			elif thorough and r.once("hf_welt"):r.drag("hf:nestslide","@",1.64,.85,finger,finger+Vector2(188.,-61.))
			elif tap_only:r.tap("hf:nestslide",2.14)
			else:r.drag("hf:nestslide","@",2.59,2.17,finger,finger+Vector2(m.surface.RUN,0.))
		r.report["stow_steps"]=q.stow
		return true
	if save and ((q.id=="001" and q.marks==1) or (q.id=="pair" and q.phase==2) or (q.id=="098" and (q.phase==4 or q.first==1))) and r.once("hf_save_"+q.id+str(q.phase)):
		persist(r,5)
		return true
	r.report["steps_"+q.id]=q.phase
	r.report["mistakes_"+q.id]=q.attempts
	if q.id=="001":
		if q.phase==0:
			if thorough and r.once("hf_not_brass"):r.tap("hf:body",1.8)
			elif q.marks==0:
				if tap_only:r.tap("hf:left",1.4)
				else:r.drag("hf:body","@",1.86,1.01,m.surface.AT,Vector2(411.,501.))
			elif tap_only:r.tap("hf:right",1.39)
			else:r.drag("hf:body","@",1.52,.97,m.surface.AT,Vector2(909.,418.))
		elif tap_only:r.tap("hf:press",1.57)
		else:r.drag("hf:press","@",1.65,.81,Vector2(410.,500.),Vector2(498.,510.))
	elif q.id=="pair":
		match q.phase:
			0:
				if r.marks.has("hf_other"):actor="j" if actor=="b" else "b"
				r.tap("hf:"+actor,2.54)
			1:
				if thorough and r.once("hf_lower_bad"):r.drag("hf:lower","@",1.61,1.26,m.surface.STAND-m.surface.REACH,m.surface.STAND+Vector2(-61.,-16.))
				elif tap_only:r.tap("hf:lower",1.46)
				else:r.drag("hf:lower","@",1.89,1.28,m.surface.STAND-m.surface.REACH,m.surface.STAND)
			2:
				if thorough and r.once("hf_slip"):r.drag("hf:loop","@",1.41,.88,m.surface.LOOP,m.surface.LOOP+Vector2(148.,-79.))
				elif tap_only:r.tap("hf:loop",1.65)
				else:r.drag("hf:loop","@",2.04,1.85,m.surface.LOOP,m.surface.LOOP+Vector2(162.,0.))
			3:
				if thorough and r.once("hf_return_bad"):r.tap("hf:pulled",1.82)
				elif thorough and r.once("hf_again"):r.tap("hf:again",1.63)
				else:r.tap("hf:rest",2.99)
	else:
		r.report["fan_offset"]=q.offset
		match q.phase:
			0:
				if thorough and r.once("hf_miss"):r.drag("hf:clock","@",1.31,.74,m.surface.WATCH,m.surface.POCKET+Vector2(105.,40.))
				elif tap_only:r.tap("hf:clock",1.49)
				else:r.drag("hf:clock","@",1.9,1.62,m.surface.WATCH,m.surface.POCKET)
			1:
				var key="hf:fan0" if not q.marks&1 else "hf:fan1"
				if tap_only:r.tap(key,1.46)
				else:r.drag(key,"@",1.52,1.01,r.INV,r.locate(key)+Vector2(-116. if key.ends_with("0") else 116.,7.))
			2,3:
				if q.phase==3 and not q.swapped:
					if thorough and r.once("hf_no_swap"):r.tap("hf:one",1.81)
					else:r.tap("hf:swap",1.83)
				else:
					var state=q.first if q.phase==2 else q.second
					var key="hf:trace0" if not state&1 else "hf:trace1"
					if thorough and r.once("hf_miss_trace"):r.drag(key,"@",1.2,.67,r.INV,r.locate(key)+Vector2(55.,.0))
					else:r.tap(key,2.04)
			4:
				if q.slide!=0:
					if tap_only:r.tap("hf:rule",2.31)
					else:r.drag("hf:rule","@",2.42,1.14,r.INV,r.locate("hf:rule")-Vector2(q.slide*m.surface.clocks.PITCH,0.))
				elif thorough and r.once("hf_bad_diff"):r.tap("hf:pick_1",1.75)
				else:r.tap("hf:common",3.53)
	return true

static func persist(r,n):
	r.chain([["save",1.33],["slot:"+str(n),1.49],["tab:load",1.58],["slot:"+str(n),1.57],["accept",1.32]])


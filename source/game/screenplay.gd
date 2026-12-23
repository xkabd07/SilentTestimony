extends "res://ui/ink.gd"
# The publicity and pointer QA player has read-only access to the running scene.
# No mutation of story variables. All interaction is sent through Viewport.push_input.
var owner_tape
var report={}
var full=[]
var scenes=[]
var cursor=Vector2(972,481)
var start=Vector2.ZERO
var at=Vector2.ZERO
var end_pt=Vector2.ZERO
var last_click=Vector2(-999,-999)
var phase="look"
var target=""
var drag_target=""
var mode_age=0.
var age=0.
var elapsed=0.
var until=0.
var drag_duration=0.
var flight=0.
var warm=0.
var hold=.088
var pulse=0.
var injected=false
var held=false
var verb=""
var sc=""
var check=""
var last_label=""
var press_count=0
var motion_count=0
var marks={}
var pending=[]
var quick=false
var feature=false
const HandTests=preload("res://game/handling_checks.gd")
var supper_test=preload("res://game/supper_checks.gd").new()
var court_test=preload("res://game/court_checks.gd").new()
var proof_test=preload("res://game/proof_checks.gd").new()
var wake_test=preload("res://game/wake_checks.gd").new()
var enamel_test=preload("res://game/enamel_checks.gd").new()
var bow_test=preload("res://game/registry_checks.gd").new()
var bench_only=false
var legacy_pipe=-1
var legacy_observed=false
var guided=false
var page_check=false
var leaf_opened=false
var saved_leaf={}
var record_entries=false
var control_test=false
var stamp_shots=false
var branching_started=false
var training_mode=false
var museum_mode=false
var visit=0
var saved_story={}
var museum_solo=false
var contact=false
var recent={}
var last_input=""
var misses=0
var stalls=0.
var tries=0
var map_num=0
var prefix=""
var history_key=""
var left_hold=0.
var use_cursor=true
var ok=true
var title_delay=6.
var fail_note=""
var movie_end=false
var branch_combo="00"
var photo_dir=""
var shot_name=""
var repeats=0
var extra=false
var chapter_stop="001"
var dynamic_activity=0.
var preview_count=0
var last_text=0
var last_frame=-1
var captures={}
var checkpoint={}
var duo_code=""
var walk_photos=false
var walk_code=""
var annex_code=""
var sample_voice=false
var model_code=""
var recovered={}
var qa_entry=false
var close_requested=false
var steps=[]
var dwell=.0
var activity_time=.0
var animate_to=.0
var frame_id=0
var pauses={}
var action_log
var run_name="screen"
var first_error=""
const INV=Vector2(-7777,-7777)

var table_stills=false
var check_pivots=false
var motion_rows=[]
var last_motion={}
var support_reports={"samples":0,"peak":.0,"over":0,"worst":""}
var pivot_marks={}
var mark_poses=false

func pose_metrics():
	if not check_pivots:return
	if g.s.is_empty() or g.s.get("mode","")!="field" or g.shell.panel!="" or g.cut>.02:
		last_motion={}
		return
	var rig=g.stage.puppet
	if not rig:return
	if rig.facing_pose!="":
		var pivot=rig.facing_pose
		pivot_marks[pivot]=pivot_marks.get(pivot,0)+1
		if mark_poses:snap("angle_"+pivot)
	if not rig.sample.is_empty():
		var m=rig.sample.duplicate()
		var key=g.s.chapter+"_"+g.s.bg+"_"+str(g.s.beat)+"_"+m.who+"_"+m.id
		if m.id=="inspect_homebook" and "--scope-only" in OS.get_cmdline_user_args():
			var phase_=roundi(6.*g.environs.lane.recall)
			var point_key="scope_grasp_"+str(phase_)
			if not marks.has(point_key):
				marks[point_key]=[m.at,m.target,m.tip,m.miss,m.flex]
				snap(point_key)
		if motion_rows.is_empty() or motion_rows[-1].key!=key:
			m.key=key
			m.frame=frame_id
			motion_rows.append(m)
			if mark_poses:snap("touch_"+key)
	if rig.facing_pose!="" or rig.inspection or not rig.was_walking or rig.foot_samples.size()!=2 or rig.since_start<258.:
		last_motion={}
		return
	var rect=g.stage.bg_rect(g.s.bg)
	var k=rig.rig_id+"_"+g.s.bg+"_"+str(rig.direct)
	var feet=rig.foot_samples.duplicate(true)
	# Sample after drawing. This frame's foot pivot and input serial match.
	if last_motion.get("key","")==k and absf(last_motion.scale-rig.rig_scale)<.00071 and rect.size.x>1.:
		for ix in 2:
			if feet[ix][1]>.001 or last_motion.feet[ix][1]>.001: continue
			var delta=(rig.drawn_travel-last_motion.travel)
			if absf(delta)>91.:continue
			var now_mm=feet[ix][0]-last_motion.feet[ix][0]
			var d=absf(now_mm+delta)*rig.rig_scale
			support_reports.samples+=1
			if d>2.2:support_reports.over+=1
			if d>support_reports.peak:
				support_reports.peak=d
				support_reports.worst=k+" frame "+str(frame_id)
	last_motion={"key":k,"travel":rig.drawn_travel,"scale":rig.rig_scale,"feet":feet}

func setup(tape,args):
	if "--quick" in args and ("--air-keys" in args or "--air-pad" in args):
		air_device=preload("res://game/cold_controls.gd").new("--air-pad" in args)
		g.cfg.contrast=true
	if "--quick" in args and "--course-keys" in args:
		course_keys=preload("res://game/guide_checks.gd").new()
	if "--quick" in args and ("--cold-keys" in args or "--cold-pad" in args):
		cold_control=preload("res://game/cold_controls.gd").new("--cold-pad" in args)
		g.cfg.contrast=true
	if "--quick" in args and ("--scope-keys" in args or "--scope-pad" in args):
		scope_device="pad" if "--scope-pad" in args else "keys"
		g.cfg.contrast=true
	if "--answer-pad" in args or "--answer-keys" in args:
		response_input="pad" if "--answer-pad" in args else "keys"
		g.cfg.contrast=true
		if "--answer-static" in args:g.cfg.motion=false
	table_stills="--table-stills" in args
	check_pivots="--motion-audit" in args
	mark_poses="--motion-stills" in args
	owner_tape=weakref(tape)
	quick="--quick" in args
	if quick and ("--thread-pad" in args or "--thread-keys" in args):
		trace_buttons=preload("res://game/trace_checks.gd").new()
		input_desk="pad" if "--thread-pad" in args else "keys"
		g.cfg.motion=false
		g.cfg.contrast=true
	if "--static-hands" in args:g.cfg.motion=false
	bench_only=quick and "--pipe-check" in args
	if bench_only and ("--pipe-keys" in args or "--pipe-pad" in args):
		input_desk="pad" if "--pipe-pad" in args else "keys"
		g.cfg.motion=false
		g.cfg.contrast=true
	guided="--guided" in args
	page_check="--read-leaf" in args
	feature="--feature" in args or guided
	record_entries=quick and "--save-entries" in args
	control_test="--navigate" in args
	if quick and ("--med-pad" in args or "--med-keys" in args):
		input_desk="pad" if "--med-pad" in args else "keys"
		g.cfg.motion=false
		g.cfg.contrast=true
	if quick and ("--cargo-pad" in args or "--cargo-keys" in args or "--local-pad" in args or "--local-keys" in args):
		input_desk="pad" if "--cargo-pad" in args or "--local-pad" in args else "keys"
		g.cfg.motion=false
		g.cfg.contrast=true
	if quick and ("--study-pad" in args or "--study-keys" in args):
		study_input=true
		input_desk="pad" if "--study-pad" in args else "keys"
		g.cfg.motion=false
		g.cfg.contrast=true
	stamp_shots="--selected" in args
	training_mode="--learn" in args
	museum_mode="--museum" in args or "--watch" in args
	museum_solo="--watch" in args
	contact="--contact" in args
	walk_photos="--walkshots" in args
	for what in args:
		if what.begins_with("--nooks="): annex_code=what.get_slice("=",1)
		if what=="--listen": sample_voice=true
		if what.begins_with("--walk="): walk_code=what.get_slice("=",1)
		if what.begins_with("--reconstruct="): model_code=what.get_slice("=",1)
		if what.begins_with("--duo="): duo_code=what.get_slice("=",1)
		if what.begins_with("--qa-load="): qa_entry=true
		if bench_only and what.begins_with("--legacy-pipe="):legacy_pipe=int(what.get_slice("=",1))
		if what.begins_with("--pair="): branch_combo=what.get_slice("=",1)
		if what.begins_with("--report="): run_name=what.get_slice("=",1).get_file()
		if what.begins_with("--chapters="): chapter_stop=what.get_slice("=",1)
		if what.begins_with("--short="): preview_count=int(what.get_slice("=",1))
	if run_name.is_empty() or run_name in [".",".."] or not run_name.is_valid_filename():
		push_error("Invalid recording name")
		movie_end=true
		g.shutdown(3)
		return
	photo_dir=run_name+"/"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(owner_tape.get_ref().root+photo_dir))
	action_log=FileAccess.open(owner_tape.get_ref().root+photo_dir+"input.jsonl",FileAccess.WRITE)
	if not action_log:
		push_error("Cannot open replay input log")
		movie_end=true
		g.shutdown(3)
		return
	hold=.001 if quick else .096
	print("POINTER ",run_name," viewport only / fast=",quick," shots=",contact," / pair=",branch_combo)
	report={"build":ProjectSettings.get_setting("application/config/version"),"platform":OS.get_name(),"engine":Engine.get_version_info().string,"size":str(g.get_viewport_rect().size),"quick":quick,"input":"Viewport.push_input","contact":contact,"feature":feature,"guided":guided,"pair":branch_combo,"qa_root":g.files.root,"exe":OS.get_executable_path()}

func snap(name):
	if wake_test.testing and not (name.begins_with("wk_") or name in ["ui_tutorial_writes","ready_writes"]):return
	if court_test.testing and not (name.begins_with("cw_") or name in ["ready_verdict","ui_tutorial_verdict","answer_sign","shot_watchcg"]):return
	if proof_test.testing and not (name.begins_with("pf_") or name in ["ui_tutorial_reports","ready_reports"]):return
	if bow_test.testing and not (name.begins_with("op_") or name in ["ui_tutorial_registry","spot_registry","ready_registry"]):return
	if "--evening-only" in OS.get_cmdline_user_args() and not (name.begins_with("eve_") or name.begins_with("fan_") or "answer_soup" in name or name in ["shot_saltcg","spot_salt","shot_soupcg"]):return
	if "--shelf-only" in OS.get_cmdline_user_args() and not (name.begins_with("museum_") or name.begins_with("trial_") or name.begins_with("dawn_") or name.begins_with("gauge_school_")):return
	if "--air-only" in OS.get_cmdline_user_args() and not (name.begins_with("dawn_") or name=="field_loft" or "inspect_heater" in name or "reach_window" in name):return
	if "--cold-only" in OS.get_cmdline_user_args() and not name.begins_with("cold_") and "cross_read_w" not in name and "reach_inspect_chair" not in name and "reach_inspect_body" not in name:return
	if "--lab-only" in OS.get_cmdline_user_args() and not name.begins_with("lab_"):return
	if "--threshold-only" in OS.get_cmdline_user_args() and not (name.begins_with("passage_") or name.begins_with("reach_") or name in ["001_2_bench_gauge_0","001_2_bench_gauge_6","001_2_bench_gauge_4_print_8_1_3","001_2_bench_gauge_4_print_4_0_0","001_2_bench_gauge_4_print_2_-1_0"]):return
	if "--scope-only" in OS.get_cmdline_user_args() and not (name.begins_with("scope_") or "inspect_homebook" in name or "inspect_boots" in name or "inspect_seal" in name or "inspect_palm" in name):return
	if "--nib-stills" in OS.get_cmdline_user_args() and "_bag" not in name and not name.begins_with("nib_") and name!="petal_2":return
	if "--med-stills" in OS.get_cmdline_user_args() and not ("dental" in name or name.begins_with("med_")):return
	if "--ink-stills" in OS.get_cmdline_user_args() and not ("bench_bag" in name or "_read_l_" in name or "receipt" in name or name.begins_with("ink_")):return
	if "--deck-stills" in OS.get_cmdline_user_args() and not name.begins_with("bd_"):return
	if "--held-only" in OS.get_cmdline_user_args() and not name.begins_with("hf_"):return
	if "--leaf-only" in OS.get_cmdline_user_args() and not name.begins_with("paper_"):return
	if "--hands-only" in OS.get_cmdline_user_args() and not (name.begins_with("paper_") or name.begins_with("flow_") or name.begins_with("cc_") or "gauge" in name or name in ["unfurl","refold","support_rejected","optical_zero","shot_datumcg","first_shadow","second_shadow"]):return
	if "--answers-only" in OS.get_cmdline_user_args() and name.get_slice("_",0) not in ["answer","intent","placed","reply","tug"]:return
	if not (contact or stamp_shots or walk_photos or (table_stills and name.begins_with("meal_")) or (mark_poses and (name.begins_with("angle_") or name.begins_with("touch_")))) or name=="" or captures.has(name): return
	captures[name]=frame_id
	owner_tape.get_ref().snap(photo_dir+name)

func event_note(kind,payload):
	payload["kind"]=kind
	payload["time"]=snappedf(elapsed,.001)
	payload["frame"]=frame_id
	payload["screen"]=sc
	full.append(payload)
	if action_log:
		action_log.store_line(JSON.stringify(payload))
		action_log.flush()

func finish(result,note=""):
	if movie_end: return
	if course_keys and not course_keys.verified(self) and result:
		result=false
		note="没有用按键进出全部教学入口"
	if result and "--lab-check" in OS.get_cmdline_user_args() and (lab_counts.size()!=g.guide.lab.PLATES.size() or not lab_untouched):
		result=false
		note="未完整操作实物练习，或练习改写了现场"
	if not lab_counts.is_empty():report["lab"]={"pages":lab_counts,"unchanged":lab_untouched}
	report["contact_cues"]=g.sound.contact_tally.duplicate()
	if air_device:
		report["air_inputs"]=[air_device.count,air_device.histogram]
		if result and (air_device.histogram.get("confirm",0)!=2 or not g.bench.Morning.seen(g.s.ev.get("heater",{})) or not g.bench.Morning.seen(g.s.ev.get("window",{}))):
			result=false
			note="卧室触点或窗灯观察不全"
	if not cold_files.is_empty():
		report["contact_files"]=cold_files.duplicate(true)
		report["contact_controls"]=cold_control.count if cold_control else 0
	if cold_control and not cold_control.verified(self) and result:
		result=false
		note="按键留影与手册记录不符"
	if result and "--cold-check" in OS.get_cmdline_user_args() and cold_files.size()!=2:
		result=false
		note="没有完整回读检材与三处留影"
	if result and "--seat-trial" in OS.get_cmdline_user_args() and (not report.get("pad_slip",false) or not marks.has("seat_drag")):
		result=false
		note="没有完整经历蓝窗打滑和正确提起"
	if not field_audit.is_empty():
		report["field_reports"]=field_audit.duplicate(true)
		report["field_device"]=scope_device
		report["field_events"]=field_events
	if result and scope_device!="" and (field_events<23 or field_audit.size()!=4):
		result=false
		note="未完成四种器物检视的焦点操作"
	if g.gauge and g.gauge.supply:
		var water=g.gauge.supply
		report["water"]={"strikes":water.strikes,"free":water.open_sight,"closed":water.gated_sight,"frames":water.frames,"max_offset":water.reach_error}
		if result and "--flow-check" in OS.get_cmdline_user_args():
			if water.strikes!=2 or water.open_sight!=3 or water.gated_sight!=3 or water.reach_error>.01 or "diaphragm" not in g.files.profile.ach:result=false;note="入户检视未通过"
	if g.gauge and g.gauge.grip and g.gauge.grip.samples:
		report["hand_pair"]={"frames":g.gauge.grip.samples,"chord_error":g.gauge.grip.pose_error}
		if g.gauge.grip.pose_error>.015:
			result=false
			note="握持点与铜片定位不一致"
	if g.stage and g.stage.response:
		var z=g.stage.response
		report["response"]={"unit":response_input,"intents":intents,"accepted":z.dropped,"returned":z.rejected,"changes":z.serial,"sound_strokes":z.ink_beats,"cap":z.covered_count,"clip":z.snaps}
		if result and response_input!="" and (intents.size()<6 or z.dropped!=0):result=false;note="未完整记录按键回应"
		if result and "--answer-cancel" in OS.get_cmdline_user_args() and z.rejected!=1:result=false;note="回环未收回"
	if input_desk!="":
		report["desk_input"]=input_desk
		report["desk_count"]=desk_count
		if trace_buttons:
			if result and not trace_buttons.verify(self):result=false;note="档夹上的物件、退回或标记不完整"
		elif study_input:
			if result and not verify_study_buttons():result=false;note="检视的按键、顺序或收卷不完整"
		elif desk_count<35:result=false;note="未经历足量的检视按键操作"
	movie_end=true
	report.merge({"pass":result,"note":note,"events":full.size(),"actions":press_count,"motion":motion_count,"frames":frame_id,"seconds":elapsed,"captures":captures,"scenes":scenes,"flags":g.s.get("flags",{}),"final_mode":g.s.get("mode",""),"evidence":g.s.get("ev",{}).keys(),"links":g.s.get("links",[]),"trust":g.s.get("trust",0),"checkpoints":marks,"choices":g.s.get("decisions",[]),"walks":g.s.get("walks",{}),"errors":g.s.get("bad",-1),"director":g.s.get("director",{}).get("record",[]),"lessons":g.files.profile.get("tutorials",[]),"achievements":g.files.profile.get("ach",[]),"slots":g.files.heads.keys(),"last_scene":sc,"interiors":g.s.get("explored",{}),"speech":g.vocals.plays,"auditions":g.vocals.log_plays})
	if check_pivots:
		report["hand_targets"]=motion_rows
		report["support"]=support_reports
		report["pivots"]=pivot_marks
	if museum_mode: report["scrapbook"]=g.cabinet.memo
	# Provenance for the uncut take derives from actual saved evidence.
	if g.s.get("chapter","")=="001":
		var files=g.s.get("ev",{})
		var record={}
		var schema={"p7":"press22","contract":"draft22","writes":"roll22","twins":"film22","seal":"field_print","heater":"morning","window":"morning","chair":"contact_file","body":"contact_file","local":"crown22"}
		for key in schema:
			var part=files.get(key,{}).get(schema[key])
			if part is Dictionary or part is Array:record[key]=part.duplicate(true)
		report["records22"]=record
	var f=FileAccess.open(owner_tape.get_ref().root+photo_dir+"result.json",FileAccess.WRITE)
	f.store_string(JSON.stringify(report,"  "))
	f.close()
	if action_log: action_log.close()
	print("POINTER ","PASS" if result else "FAIL"," frames=",frame_id," sec=",elapsed," actions=",press_count," moves=",motion_count," / ",note)
	if not result:
		print("LAST ",sc," desired ",target," planned ",pending)
		print("VISIBLE ",g.hots.map(func(h): return h[0]))
		owner_tape.get_ref().snap(photo_dir+"fail")
		await RenderingServer.frame_post_draw
	g.shutdown(0 if result else 8)

func locate(id):
	for h in g.hots:
		if h[0]!=id: continue
		var r=h[1]
		if id=="next" and r.size.x>500:
			var p=Vector2(1414,771)
			if g.at(p)==id: return p
		if id=="floor" and r.size.x>500:
			var p=Vector2(1250,727)
			if g.at(p)==id: return p
		for v in [Vector2(.5,.5),Vector2(.24,.49),Vector2(.75,.47),Vector2(.33,.27),Vector2(.67,.75)]:
			var point=r.position+r.size*v
			if point.x>0 and point.x<W and point.y>0 and point.y<H and g.at(point)==id: return point
	return INV

func mouse_event(where,button=-1):
	var ev
	if button==-1:
		ev=InputEventMouseMotion.new()
		ev.relative=where-cursor
		ev.button_mask=MOUSE_BUTTON_MASK_LEFT if held else 0
		motion_count+=1
	else:
		ev=InputEventMouseButton.new()
		ev.button_index=MOUSE_BUTTON_LEFT
		ev.pressed=bool(button)
		ev.button_mask=MOUSE_BUTTON_MASK_LEFT if button==1 else 0
		held=button==1
		if held:
			last_click=where
			pulse=.43
	cursor=where
	ev.position=where
	ev.global_position=where
	injected=true
	g.get_viewport().push_input(ev,true)
	injected=false

func draw():
	if contact and g.cut<.05 and is_equal_approx(g.stage.acting.last_stamp,g.time):
		for cel in g.stage.acting.evidence: snap(cel)
	if elapsed<1.2 or not use_cursor: return
	var a=clampf(1.-(age-1.45)*2.,.18,1.) if phase=="look" else 1.
	var p=cursor
	if pulse>0:
		circle(last_click.x,last_click.y,7+(1.-pulse/.43)*22,fade(MINT,pulse*1.95),2.)
	if held: disc(p.x,p.y,9,fade(MINT,.74))
	var pts=[p,p+Vector2(3,23),p+Vector2(8,17),p+Vector2(14,27),p+Vector2(18,25),p+Vector2(12,15),p+Vector2(20,14)]
	poly(pts,fade(SUN if held else PAPER,a))
	pts.append(p)
	g.draw_polyline(PackedVector2Array(pts),fade(DEEP,a),1.7,true)

func tap(id,wait_before=1.05):
	steps.append({"id":id,"wait":wait_before})

func drag(id,to,wait_before=1.06,duration=.82,point=INV,destination=INV,style="line"):
	steps.append({"id":id,"to":to,"from_pos":point,"to_pos":destination,"wait":wait_before,"length":duration,"path":style})

func once(key):
	if marks.has(key): return false
	marks[key]=true
	return true

func chain(actions):
	for a in actions:
		if a is String: tap(a)
		else: tap(a[0],a[1])

func dispatch(op):
	target=op.id
	drag_target=op.get("to","")
	verb=op.get("path","")
	at=op.get("from_pos",INV)
	if at==INV: at=locate(target)
	if at==INV or g.at(at)!=target:
		misses+=1
		if misses>18: finish(false,"未找到可点区域 "+target)
		return
	end_pt=op.get("to_pos",INV)
	if end_pt==INV and drag_target!="": end_pt=locate(drag_target)
	if drag_target!="" and end_pt==INV:
		misses+=1
		if misses>18: finish(false,"未找到拖动落点 "+drag_target)
		return
	misses=0
	steps.pop_front()
	start=cursor
	flight=.001 if quick else clampf(.17+cursor.distance_to(at)*.00039,.132,.695)
	if guided and not quick:flight*=.8
	if at.distance_to(start)<7.: flight=.015
	drag_duration=(.273 if verb=="arc" else .091) if quick else op.get("length",0.)
	if quick and contact and target.begins_with("hf:"):drag_duration=.83
	if quick and contact and target.begins_with("op:"):drag_duration=.78
	if quick and contact and target.begins_with("reed:"):drag_duration=.78
	if quick and contact and target.begins_with("wr:"):drag_duration=.78
	if quick and court_test.testing and contact and (target=="wing:lift" or target=="stamp" or target.begins_with("rule:")):drag_duration=.78
	if quick and target.begins_with("med_"):drag_duration=.85 if contact else .45
	if quick and verb=="enamel":drag_duration=1.58 if contact else .76
	if quick and target.begins_with("nib:"):drag_duration=1.57 if contact else .47
	if quick and target.begins_with("ml:") and contact:drag_duration=1.05
	if quick and target=="wheel" and contact:drag_duration=1.78
	if quick and target=="answer_loop" and stamp_shots:drag_duration=.71
	if quick and contact and target in ["cc:ring","cc:foot"]:drag_duration=1.12
	if quick and contact and target=="lab:surface":drag_duration=1.25
	if quick and contact and target.get_slice(":",0) in ["bx","cm"]:drag_duration=.84
	if quick and contact and target.begins_with("ma:"):drag_duration=1.26
	if contact and quick and target in ["g_open","g_handle","eye:half"]:drag_duration=.94
	if (contact or table_stills) and quick and target=="ws_slide":drag_duration=.62
	if contact and quick and (target in ["nh:lid","reel"] or target.begins_with("rc:") and verb!="" or target.begins_with("sh:") or target.begins_with("kp:")):drag_duration=1.12
	age=0.
	phase="aim"

func perform(dt):
	age+=dt
	if phase=="aim":
		var u=clampf(age/flight,0,1)
		var spot=at
		if not target.is_empty() and (target.begins_with("spot:") or target=="g_handle"):
			var next=locate(target)
			if next!=INV: spot=next
			at=spot
		var dist=at-start
		var q=start.lerp(at,smoothstep(0.,1.,u))+dist.orthogonal().normalized()*sin(PI*u)*minf(32.,dist.length()*.055)
		mouse_event(q)
		if u>=1.:
			if g.at(at)!=target:
				if drag_target!="": finish(false,"拖动过程中区域改变 "+target); return
				tap(target,.0)
				phase="look"
				age=0.
				return
			phase="hold"
			age=0.
			mouse_event(at,1)
			if g.down!=target:
				finish(false,"Input 位置未命中   "+str([target,g.down,g.mouse,at]))
	elif phase=="hold" and age>=hold:
		if end_pt==INV:
			release()
		else:
			phase="move"
			age=0.
	elif phase=="move":
		var u=clampf(age/drag_duration,0,1)
		var z=smoothstep(0.,1.,u)
		var point=at.lerp(end_pt,z)
		if verb=="cradle":
			var ca=g.bench.cradle
			var va=int(target.get_slice(":",2))
			var vb=int(drag_target.get_slice(":",2))
			point=ca.screen_at(ca.point_at(lerpf(va,vb,z)))
		elif verb=="collar":
			var pivot=g.bench.cradle.CENTER
			var offset=at-pivot
			point=pivot+offset.rotated(offset.angle_to(end_pt-pivot)*z)
		elif verb=="arc": point=g.gauge.supply.CP+Vector2(g.gauge.supply.PEG,.0).rotated(z*1.50*PI)
		elif verb=="link": point+=Vector2(0.,-41.*sin(PI*u))
		elif verb=="inktrace":
			var pen=g.bench.pockets.nib
			point=pen.lens(pen.pick(lerpf(5. if target=="nib:k1" else .0,11.,z)))
		elif verb=="halfmoon":
			var pivot=g.optics.Palm.point(1)
			var mid=2.*pivot-.5*(at+end_pt)
			point=at*(1.-z)**2+2.*(1.-z)*z*mid+z*z*end_pt
		elif verb=="enamel":
			var tip=g.bench.dentistry.etch
			var surface=g.s.bag.etched.open
			point=tip.point(surface,lerpf(tip.nearest(surface,at),tip.nearest(surface,end_pt),z))
		elif verb=="sealturn":
			var med=g.bench.dentistry.seals
			point=med.DIAL+(at-med.DIAL).rotated(-z*med.STEP)
		elif verb=="unseal":point=at+Vector2(-160.,0.)+Vector2.from_angle(z*PI*.5)*160.
		elif verb=="airborne":point.y-=137.*sin(PI*z)
		elif verb=="ride":
			var aid=g.bench.assay
			var lab=aid.tutor
			var home=lab.seats[0 if aid.grabbed=="arcfirst" else 1]
			point=at+lab.contour(home.x+point.x-at.x)-home
		mouse_event(point)
		if contact and verb=="enamel":snap("med_draw_"+str(g.s.bag.etched.open)+"_"+str(floori(u*4.)))
		if contact and target=="eye:half":snap("aim_iris_"+str(g.s.bag.step)+"_"+str(int(u*5.9)))
		if contact and target.begins_with("med_") and u>.34 and u<.7:snap("med_move_"+target.replace(":","_")+"_"+str(g.s.bag.placed.size()))
		if contact and target=="g_handle" and g.s.bag.step in [1,3] and u>=.39 and u<.97:
			snap("first_shadow" if g.s.bag.step==1 else "second_shadow")
		if contact and target=="g_open" and g.gauge.unfolding>.25 and g.gauge.unfolding<.85:snap("gauge_carry_"+str(floori(g.gauge.unfolding*10.)))
		if contact and target.begins_with("sh:") and u>.12 and u<.966:
			snap("dry_"+target.substr(3)+"_"+str(floori(5.*u))+"_"+str(roundi(end_pt.y)))
		if u>=1.: phase="drop"; age=0.
	elif phase=="drop" and age>=hold:
		release()

func release():
	var dest=g.at(cursor)
	if drag_target!="" and dest!=drag_target and drag_target!="@": finish(false,"落点偏离 "+str([drag_target,dest,cursor])); return
	event_note("click" if end_pt==INV else "drag",{"id":target,"dest":dest,"px":roundi(at.x),"py":roundi(at.y),"x":roundi(cursor.x),"y":roundi(cursor.y)})
	mouse_event(cursor,0)
	press_count+=1
	phase="look"
	age=0.
	stalls=0.
	if last_input==sc+"/"+target: repeats+=1
	else: repeats=0
	last_input=sc+"/"+target
	if repeats>9: finish(false,"重复输入 "+last_input)
	if preview_count>0 and press_count>=preview_count: finish(true,"限长测试")

func view_id():
	var s=g.s
	if g.shell.panel=="museum":return museum_view()
	if g.shell.panel=="fates" and g.rehearsals.fates.playing: return "fates_"+g.rehearsals.fates.code+"_"+str(g.rehearsals.fates.pos)
	if g.shell.panel=="afters" and g.afters.playing: return "afters_"+g.afters.code+"_"+str(g.afters.pos)
	if g.shell.panel=="calibration":return "ui_recheck_%d_%d_%d"%[g.shell.note_leaf.rank,g.shell.note_leaf.chalk,g.shell.note_leaf.rejected]
	if g.shell.panel=="fieldlab":return "ui_fieldlab_%d_%d"%[g.guide.lab.k,roundi(g.guide.lab.goal*100.)]
	if g.shell.panel=="jobcopy":return "ui_jobcopy"+str(int(g.slip.local_jobs.copies.inner))
	if g.shell.panel!="": return "ui_"+g.shell.panel+("_"+g.guide.show_tip if g.shell.panel=="tutorial" else "")
	if s.is_empty(): return "title"
	var where=s.chapter+"_"+str(int(s.beat))+"_"+s.mode
	if s.mode=="grid" and s.temp.has("dispatch25"):return where+"_select_"+str(s.temp.dispatch25)
	if s.mode=="talk" and s.temp.has("rim25"):return where+"_rim_"+str(s.temp.rim25)
	if g.cases.pulses.active():return where+str(s.temp.get("receiver25",{}))
	if g.cases.cash.active():
		var cash=s.temp.get("cash25",g.cases.cash.EMPTY)
		return where+"_"+str(cash.pick)+"_"+str(cash.marks)
	if s.mode=="bench" and s.bag.tool=="valve":return where+"_net_"+str(s.bag.step)+"_"+str(s.bag.net.old)+"_"+str(s.bag.net.why)+"_"+str(s.bag.net.attempt)+"_"+str(s.bag.net.open.hash())
	if s.mode=="slate" and s.chapter=="001" and "--rush23" in OS.get_cmdline_user_args():return where+"_"+str(floori(g.flow.timer*2.))
	if g.handling.active():
		var held_=HandTests.mark(s.examine)+"_"+str(s.line)+"_"+str(s.examine.slide)
		if s.examine.get("stow",0)>0:held_+="_stow"+str(s.examine.stow)
		return where+"_"+held_
	if s.mode=="study":return where+"_"+g.cases.study.serial()
	if g.imprint.rack.active():
		var v=s.temp.reed
		where+="_"+v.phase+"_"+str(v.opened)+"_"+str(int(v.visible))+"_"+str(v.known.size())+"_"+str(s.temp.marks.count(1))+"_"+str(v.loans.size())+("_fail" if v.fail else "")
	if s.mode=="link":
		where+="_"+str(s.temp.solution.size())+"_"+str(s.temp.checked.size())
		if g.cases.plait.editing():
			var w=s.temp.lacing
			where+="_"+w.a+"_"+w.b+"_"+w.phase+"_"+str(w.left)+"_"+str(w.right)+"_"+str(w.opinion)+"_"+str(w.failed.size())
	if s.mode=="cross" and g.cases.witness.editing():
		var r=s.temp.testimony
		where+="_read_"+r.case+"_"+str(int(r.verso))+"_"+str(r.marked)+"_"+str(r.keep)+"_"+str(r.errors.size())
	if g.cases.transfer.active():
		var q=s.temp.transfer
		where+="_dock_%d_%d_%d_%d"%[q.phase,q.marks,q.open, (s.temp.n if s.mode=="dial" else s.temp.slots.count(-1))]
	if g.cases.flight.active():
		var fl=s.temp.flight25
		where+="_ray_%d_%d_%s_%s_%d"%[fl.pins[0],fl.pins[1],fl.fixed,fl.answers,fl.q]
	if g.cases.minutes.active():
		var paper_=s.temp.minutes
		where+="_draft_%d_%d_%d_%d"%[paper_.marks.count(-1),s.temp.selected,paper_.open,int(paper_.ready)]
	if g.cases.folios.active():
		var tr=s.temp.ruling
		where+="_folio_%d_%d_%d_%d"%[s.temp.slots.count(-1),s.temp.selected,tr.source,int(tr.ready)]
		if tr.guide:where+="_help"
		if s.temp.memo!="":where+="_review"
	if g.device.reader.active():
		var mr=s.temp.reader
		where+="_assay_%d_%d_%d_%d_%d_%d"%[s.temp.stage,mr.seats.count(-1),mr.review,mr.used.count(true),mr.read,s.temp.v[2]]
		if mr.info:where+="_help"
		elif s.temp.memo!="":where+="_misread"
		if s.temp.stage==1:where+="_%d_%d"%[s.temp.v[0],s.temp.v[1]]
	if g.bench.pockets.active():
		var q=s.bag.pocket
		return where+"_bag_pocket_"+str(q.id)+"_"+str(q.a)+("_"+str(q.nib) if q.has("nib") else "")
	if s.mode=="bench" and s.bag.get("assay",{}).has("second"):where+="_pass"+str(s.bag.assay.second)
	if s.mode=="bench": where+="_"+(s.temp.pending+"_" if s.bag.tool in ["optic","slip","assay","reading","kept"] else "")+s.bag.tool+"_"+str(int(s.bag.step))
	if s.mode=="bench" and s.bag.tool=="dental" and s.bag.step==2:where+="_"+g.bench.dentistry.seals.serial(s.bag)
	if s.mode=="bench" and g.bench.dentistry.etch.episode(s.bag):
		var ec=s.bag.etched
		where+="_"+str(ec.open)+"_"+str(s.bag.tapped.size())+"_"+str(int(ec.linked))
	if s.mode=="bench" and s.bag.has("cold"):
		var c=s.bag.cold
		where+="_"+str(s.bag.tapped.size())
		if s.bag.tool=="chair":where+="_%d_%d"%[c.u,c.turn]
		else:where+="_%d_%d_%d"%[c.zone,c.slot,c.pair.size()]
		if s.bag.note!="":where+="_note"
	if s.mode=="bench" and s.bag.tool=="gauge" and s.bag.has("curve"):
		if g.gauge.carrier.active():
			var fixed_=s.bag.fixture
			where+="_seat_%d_%d_%d"%[fixed_.phase,fixed_.slot,fixed_.misses]
		elif g.gauge.sidelight.active(s.bag):
			var light=s.bag.graze
			where+="_print_%d_%d_%d"%[light.slot,light.side,light.seen]
		elif g.gauge.fringe.engaged(s.bag):
			where+="_fringe_"+str(s.bag.curve.ticks.size())+"_"+str(s.bag.curve.pick)+"_"+str(s.bag.curve.misses)
			if g.gauge.fringe.oblique(s.bag):where+="_sight_"+str(g.gauge.fringe.sight.slot(s.bag))
		elif s.bag.step==4 and not s.bag.curve.ref:where+="_same_radius"
	if g.bench.kept.active():
		var kept=s.bag.kept
		where+="_%d_%d_%d"%[kept.count,kept.level,kept.hang.size()]
	if s.mode=="bench" and g.slip.local_jobs.on():
		var h=s.bag.handling
		where+="_"+str(h.slips.size())+("_other" if h.other else "")+("_note" if h.law else "")
	if g.bench.packet.on(): where+="_seal_"+str(s.bag.track.size())
	if g.environs.active() and s.mode in ["annex","field"]:
		var a=s.annex
		where+="_room%d_%d_%d_"%[a.id,a.room,a.pilot]+a.stage
		if s.mode=="annex":
			where+="_%d_%d_%d"%[a.look,a.test.size(),a.step]
			if a.stage=="door" and a.id==2 and g.environs.desk.ready(): where+="_lit"
	if g.partners.active():
		var p=s.partner
		where+="_"+p.step+"_"+p.actor
		if p.step=="measure": where+="_"+str(int(p.meter.index))+"_"+str(p.meter.stamps.size())
		if p.step=="assign": where+="_"+str(int(p.b))+"_"+str(int(p.j))+("_detail" if p.detail else "")
	if g.street.active():
		var p=s.walk
		where+="_walk_"+p.step
		if p.step=="invite": where+="_"+str(p.proposal)+("_chart" if p.explain else "")
		if p.step=="inspect": where+="_"+str(p.current)+"_"+str(p.practice)
		if p.step=="bench": where+="_"+str(p.board.slots[0])+str(p.board.slots[1])+"_"+str(p.board.dials)+str(p.board.checked)
		if p.step in ["seek","return"]: where+="_"+str(s.temp.seen.size())
	if g.rehearsals.active():
		var p=s.rehearsal
		where+="_"+p.step
		if p.step=="offer": where+="_"+str(p.proposal)+("_detail" if p.explained else "")
		if p.step=="floor": where+="_"+str(p.frame)+"_"+str(g.rehearsals.table.status().filled)+("_read" if p.reading else "")+("_play" if g.rehearsals.table.preview else "")
		if p.step=="claim": where+="_"+str(p.wrong.size())
	if s.mode=="finish" and s.get("fates",{}).has(s.chapter): where+="_local"
	if s.mode=="postal": where+="_"+s.temp.method+"_"+str(int(s.temp.stage))
	if s.mode=="talk": where+="_"+s.key+"_"+str(int(s.line))+"_"+s.who+"_"+s.after
	return where

func observe():
	var key=view_id()
	if key==sc: return
	sc=key
	mode_age=.0
	var s=g.s
	var details={"at":sc,"time":snappedf(elapsed,.001),"f":frame_id,"art":s.get("shot",""),"place":s.get("loc",""),"clues":s.get("ev",{}).size(),"who":s.get("who",""),"quote":s.get("quote",""),"scene":s.get("bg","")}
	scenes.append(details)
	if sc=="title" or (g.shell.panel=="" and s.get("mode","")!="talk") or s.get("line",-1)==0:
		print("VIEW %.2f "%elapsed, sc, "  ",press_count," actions  ",details.place)
	# A detent can update the screen while a button is still held. Preserve the
	# gesture clock so that a slow physical drag reaches the following detent.
	if phase=="look":age=.0

func collect_photos():
	if contact and g.shell.panel=="" and g.s.get("mode","")=="talk" and g.s.chapter=="001" and g.s.key=="wake" and g.s.line==3:
		var t=g.flow.char_time
		if t>=.60:snap("clip_"+str(0 if t<.73 else 1 if t<.95 else 2 if t<1.36 else 3))
	if contact and g.s.get("mode","")=="bench" and g.s.bag.has("net") and g.bench.circuit.lesson>=0.:
		var circuit=g.bench.circuit
		var n=circuit.example
		if n>=0 and circuit.lesson-n*circuit.EXAMPLE_STEP>.68:snap("example_"+str(g.s.bag.step)+"_"+str(n))
	if enamel_test.enabled:enamel_test.frame(self,g)
	if contact and bow_test.testing:bow_test.record(self,g)
	if contact and proof_test.testing:proof_test.record(self,g)
	if contact and wake_test.testing:wake_test.record(self,g)
	if contact and court_test.testing:court_test.record(self,g)
	if contact and "--cold-only" in OS.get_cmdline_user_args():
		if g.shell.panel=="notes" and g.shell.note_id in g.bench.Cold.PLATES and g.shell.age>.11:snap("cold_notes_"+g.shell.note_id)
		if g.shell.panel=="cold_album" and age>.11 and phase=="look":
			var f=g.shell.cold_album
			snap("cold_page_%s_%d_%d_%d_%d"%[f.key,f.pos,int(f.zoom),int(f.overlay),f.current])
		if g.s.get("mode","")=="bench" and g.s.bag.has("cold") and g.shell.panel=="":
			var b=g.s.bag
			if phase=="move":
				if age/drag_duration>.41:snap("cold_moving_"+target.replace(":","_")+"_"+str(b.tapped.size()))
			elif phase=="look" and age>.11 and (g.bench.cradle.settled(b) if b.tool=="chair" else g.bench.slides.stable()):
				snap("cold_"+sc.trim_prefix("001_14_bench_").replace("-","n"))
	if contact and "--lab-only" in OS.get_cmdline_user_args():
		if g.shell.panel=="fieldlab":
			var plate=g.guide.lab
			if g.shell.age>.15 and absf(plate.value*4.-roundf(plate.value*4.))<.13 and (plate.value<.875 or plate.value>=.999 and age>.13 and phase=="look"):
				snap("lab_"+str(plate.k)+"_"+str(roundi(plate.value*4.)))
		if g.shell.panel=="hint" and g.shell.age>.14:snap("lab_hint")
		if g.shell.panel=="dictionary" and g.shell.age>.12:snap("lab_term_"+str(g.guide.term_idx))
		if g.shell.panel=="" and g.optics.active() and g.s.temp.pending=="palm" and not g.s.bag.scope.open:snap("lab_scene")
	if contact and "--threshold-only" in OS.get_cmdline_user_args() and g.s.get("mode","")=="field" and not g.s.get("annex",{}).is_empty() and g.shell.panel=="" and g.cut<.02:
		var a=g.s.annex
		if not a.inside:
			var current=g.environs.lane.world_rect(g.stage.camera)
			for i in [1,2]:
				var door=current.position.x+current.size.x*float(i)/3.
				for j in [296.,795.,1324.]:
					if absf(j-door)<35.:snap("passage_"+str(a.id)+"_"+str(i)+"_"+str(int(j)))
	if contact and g.s.get("chapter","")=="001" and g.cut<.02 and ("--air-only" in OS.get_cmdline_user_args() or "--check-air" in OS.get_cmdline_user_args() or air_device):
		if g.shell.panel=="notes" and g.shell.age>.16:snap("dawn_note_"+g.shell.note_id)
		if g.shell.panel=="" and g.s.get("mode","")=="bench":
			var instrument=g.s.bag
			if instrument.tool=="air" and mode_age>.1:
				var h=g.bench.air
				var k="dawn_"+instrument.air.place+"_"+str(instrument.tapped.size())
				if h.pressed and h.travel>21.:snap(k+"_touch")
				if not h.pressed and h.lifted>.78:snap(k)
				if instrument.air.place=="window" and instrument.air.shade>21 and instrument.air.shade<72:snap("dawn_half")
			if instrument.tool=="reports" and mode_age>.35:snap("dawn_reports_"+str(instrument.stage))
	if contact and "--scope-only" in OS.get_cmdline_user_args():
		if g.shell.panel=="optical" and g.shell.age>.13:
			var p=g.shell.print_reader
			snap("scope_folio_"+p.at+"_"+str(p.mark)+"_"+str(int(p.label))+"_"+str(p.scale_index))
		if g.shell.panel=="calibration" and g.shell.age>.15:snap("scope_measure_"+str(g.shell.note_leaf.rank))
		if g.s.get("mode","")=="talk" and g.s.key=="valve" and g.s.line==1 and g.flow.char_time>.15:snap("scope_write")
		if g.optics.active() and g.s.bag.step==2 and g.optics.effect<=.04:snap("scope_done_"+g.s.temp.pending)
	if contact and g.bench.pockets.active() and g.s.bag.pocket.id==2 and g.shell.panel=="":
		var own=g.bench.pockets.nib
		if own.opened(g.s.bag.pocket):
			if own.following and own.carried>3. and own.carried<10.1:snap("nib_trace_"+str(int(own.carried/3.)))
			elif own.reject!=-1 and not own.following:snap("nib_fault_"+str(own.reject))
			elif own.posing<=.0 and own.lift<=.0 and mode_age>.12:snap("nib_ready_"+str(g.s.bag.pocket.nib))
		elif mode_age>=.12:snap("nib_loose_"+str(g.s.bag.pocket.a))
	if contact and g.s.get("mode","")=="bench" and g.s.bag.tool=="dental" and g.shell.panel=="" and mode_age>.08:
		var m=g.bench.dentistry.seals
		var face=g.bench.dentistry.etch
		if face.episode(g.s.bag):
			var ee=g.s.bag.etched
			if face.fold>.05:snap("med_transfer_"+str(face.shelf)+"_"+str(floori(face.fold*8.)))
			elif face.flick==.0 and face.grip==.0 and g.cut<=.001:
				if g.s.bag.wrong>.01:snap("med_reject_form")
				elif face.closed_gate:snap("med_lost_edge")
				else:snap("med_etched_"+str(ee.open)+"_"+str(ee.paths[0])+"_"+str(ee.paths[1])+"_"+str(int(ee.linked)))
		elif m.flight>.0:
			if m.flight>.16 and m.flight<.25:snap("med_flight_"+str(m.flying)+"_"+str(int(m.taking)))
		elif m.circle_time>.0:snap("med_mark_"+str(g.s.bag.seals.side))
		elif g.s.bag.step==2 and m.wrong_line>=0:snap("med_wrong_"+str(g.s.bag.seals.side))
		elif m.turn==0. and m.held=="":snap(sc)
	if HandTests.enabled():HandTests.still(self,g)
	if contact and "--deck-stills" in OS.get_cmdline_user_args() and g.s.get("chapter","") in ["075","080"] and g.shell.panel=="" and g.cut<.02 and mode_age>.15:
		if g.s.mode=="field":snap("bd_field"+g.s.chapter)
		elif g.s.mode=="bench" and g.s.temp.get("pending","") in ["base","meter"]:
			var tool=g.bench.assay
			var b=g.s.bag
			if tool.retreat>0.:
				if tool.retreat>.93:snap("bd_held_"+str(b.assay.get("second",0)))
				elif tool.retreat<.26:snap("bd_withdrawn_"+str(b.assay.get("second",0)))
			elif tool.grabbed!="" and tool.amount>.51:snap("bd_held_"+tool.grabbed)
			elif tool.transition<.03:snap("bd_"+tool.key()+"_"+str(b.step)+"_"+str(b.assay.get("second",-1)))
	if page_check and contact:
		if g.shell.panel=="calibration":
			var book=g.shell.note_leaf
			if book.slid:snap("paper_drag_"+str(book.rank)+"_"+str(floori(4.*clampf(book.point.distance_to(book.start)/480.,.0,.99))))
			elif book.help:snap("paper_hint_"+str(book.rank))
			elif mode_age>.16:snap("paper_"+str(book.rank)+"_"+str(book.chalk)+"_"+str(book.rejected))
		if g.shell.panel=="notes" and g.shell.note_id=="delta" and mode_age>.11:snap("paper_ledger")
	if contact and g.shell.panel=="" and g.gauge.supply and g.cut<.03:
		var water=g.gauge.supply
		if g.s.get("mode","")=="bench" and g.s.bag.get("tool")=="valve" and mode_age>.18:
			if water.hand>.05:snap("flow_turn_"+str(roundi(water.angle/30.)))
			elif water.shown!="":snap("flow_watch_"+water.shown.get_slice(":",1)+"_"+str(g.s.bag.get("sight",0)))
			else:snap("flow_cam_"+str(roundi(water.angle/45.)))
		if water.runout>.0 and g.s.get("key","") in ["gauge_again","gauge_prior"]:
			snap("flow_drop_"+str(int(water.runout*11.)))
	if g.s.get("mode","")=="study" and g.shell.panel=="" and g.cut<.01 and g.cases.study.desk.change>.98 and phase!="drag":
		snap(sc)
	if g.cut>.055 or mode_age<.13: return
	if (contact or stamp_shots) and g.environs.active() and g.shell.panel=="":
		var state=g.s.annex
		if g.s.mode=="field" and g.stage.puppet.inspection and g.stage.puppet.action>g.stage.puppet.span*.80: snap("reach_"+g.stage.puppet.intent)
		if g.s.mode=="field" and not g.stage.walking and g.stage.target<0. and g.stage.field_age>.32: snap(sc)
		if g.s.mode=="field" and g.stage.walking and g.stage.field_age>.67: snap("stride_"+str(state.id)+"_"+str(state.room)+"_"+str(state.pilot)+"_"+str(int(g.stage.puppet.phase*6)%6))
		if g.s.mode=="annex" and g.environs.desk.age>.28: snap(sc)
		if g.s.mode=="talk" and g.s.shot!="" and g.stage.shot_age>.42: snap("room_shot"+str(state.id)+"_"+str(g.s.line))
	if (stamp_shots or contact or walk_photos) and g.street.active() and g.shell.panel=="":
		var p=g.s.walk
		if g.s.mode=="street":
			snap(sc)
			if g.street.craft.moving: snap("drag_"+p.step)
			if g.street.craft.playback>.49: snap("rhythm")
			if g.street.craft.playback>.0 and p.board.v==4: snap("marble"+str(int(g.street.craft.playback*4)))
			if g.street.craft.failed: snap("caught")
			if p.step=="bench" and p.board.v>=6:
				if g.street.craft.moving and g.street.craft.cursor.distance_to(g.street.craft.start)>74.: snap("circuit_held_"+g.down.get_slice(":",0))
				if g.street.craft.echo>.08: snap("circuit_press_"+str(p.board.dials))
				elif g.street.craft.playback<0: snap("circuit_at_"+str(p.board.dials)+"_"+str(p.board.slots[1]))
		if g.s.mode=="field":
			snap(sc)
			if g.stage.walking and g.stage.field_age>.9: snap("walk_"+p.step+"_"+str(int(g.s.stage_x*9.)))
		if g.s.mode=="talk" and g.flow.visible>=g.s.quote.length() and (g.s.who!="n" or g.s.line==0): snap("life_"+p.step+"_"+str(p.current)+"_"+g.s.who+"_"+g.s.mood)
	if (stamp_shots or contact) and g.rehearsals.active() and g.shell.panel=="":
		if g.s.mode=="rehearse":
			var model=g.rehearsals.table
			if g.s.rehearsal.step=="floor":
				if model.preview and fposmod(model.acc,1.)>.6 and fposmod(model.acc,1.)<.8: snap("flowing_"+str(floori(model.acc)))
				if model.moving: snap("piece_drag")
			snap(sc)
	if (table_stills or stamp_shots or contact) and g.partners.active() and g.shell.panel=="" and g.partners.workshop.active() and g.s.partner.src=="001" and g.cut<.05:
		var obs=g.partners.workshop
		var m=obs.meter()
		var before=obs.lunch.required(m)!=""
		var part="finish" if obs.ready() else "miss" if before and obs.lunch.problem!="" else "start" if before else "drag" if obs.dragger else "reveal"
		snap("meal_"+g.s.partner.actor+"_"+obs.task().kind+"_"+str(int(m.index))+"_"+part)
	if (stamp_shots or contact) and g.partners.active() and g.shell.panel=="":
		if g.s.mode=="partners": snap(sc)
		if g.s.mode=="field":
			var v=g.s.partner.actor
			if g.stage.walking and g.stage.field_age>.9: snap("split_"+v+"_walk")
			if g.stage.puppet.inspection and g.stage.puppet.action>.65*g.stage.puppet.span: snap("split_"+v+"_inspect")
		if g.s.mode=="talk" and g.s.who!="n" and g.flow.visible>=g.s.quote.length(): snap("split_"+g.s.who+"_"+g.s.mood)
	if (stamp_shots or contact) and g.shell.panel=="" and not g.s.is_empty():
		var response=g.stage.response
		if response.present():
			var cut=g.flow.active().id
			if g.down=="answer_loop" and age>.31:snap("tug_"+cut)
			if g.down=="answer_loop" and phase=="drop":snap("placed_"+cut)
			if g.keyboard and response.accepts(g.focus_id):snap("intent_"+cut+"_"+g.focus_id.get_slice(":",1))
			if mode_age>.22:snap("answer_"+cut)
		if response.outcome() and g.flow.char_time>.16:
			var cut=g.flow.active().id
			var slug="reply_"+cut+"_"+str(int(g.s.flags["001."+cut]))+"_"+str(int(g.s.line))
			if response.blink:snap(slug+"_blink")
			if response.speaking:snap(slug+"_voice")
			if g.flow.char_time>.60:snap(slug)
			if cut=="sign" and (g.s.line>0 or g.s.key=="sign_separate"):snap(slug+"_"+str(mini(15,int(g.flow.char_time*4.))))
			if cut=="permission" and g.s.line==2 and g.flow.char_time>1.43:snap(slug+"_hold")
		if g.imprint.rack.active():
			var r=g.imprint.rack
			if r.travel>.97 or g.s.temp.reed.opened<0:
				if r.flight<0 and (not g.s.temp.reed.visible or r.tactile>.97):snap(sc)
				if r.tug!="" and r.distance>37.:snap("reed_"+g.s.temp.reed.phase+"_drag")
		if g.gauge.carrier.active():
			var cradle=g.gauge.carrier
			if cradle.lid<1.:
				snap("cc_lid"+str(int(cradle.lid*4.)))
			elif cradle.held!="":
				snap("cc_drag"+str(cradle.data().phase)+"_"+str(cradle.data().slot))
			elif mode_age>.36:
				snap("cc_open"+str(cradle.data().phase)+"_"+str(cradle.data().slot)+"_"+str(cradle.data().misses))
		if g.s.mode=="talk" and g.stage.directing.uses(g.s.shot) and g.flow.char_time>(.57 if "--acted" in OS.get_cmdline_user_args() else .26):
			if g.s.shot=="coauthor20" and "--acted" in OS.get_cmdline_user_args():
				var signing=g.stage.directing.signatures
				if signing!=null:
					if g.s.line==5:snap("footers_"+str(mini(9,int(g.flow.char_time*3.))))
					else:snap("joint_"+str(int(g.s.line))+"_"+signing.gaze+"_"+signing.voice)
			var pic=g.stage.directing.during_lines(g.s.shot,g.s.line,g.flow.char_time-.09)
			if g.stage.directing.cel_key==pic:snap("story_"+pic+"_"+str(int(g.s.line)))
		if g.s.mode=="talk" and g.s.chapter=="030" and g.flow.active().get("wardrobe","") in ["receipt","rail","lock","seat","morning"] and g.flow.visible>=g.s.quote.length() and g.flow.char_time>.14:
			snap("ward_"+str(int(g.s.beat))+"_"+str(int(g.s.line))+"_"+str(g.s.who))
		if g.s.mode=="talk" and g.s.shot=="halflinen":
			snap("linen_"+str(0 if g.stage.shot_age<.93 else 1 if g.stage.shot_age<1.72 else 2))
		if g.s.mode=="talk" and "公共蒲垫架" in g.s.loc and g.s.ledger.has("i11_sun") and g.s.who=="n":snap("reed_returned")
	if stamp_shots:
		if g.s.get("mode","")=="talk" and g.shell.panel=="" and g.cut<.005 and g.flow.visible>=g.s.quote.length() and g.flow.char_time>.13 and g.s.get("who","") in g.stage.cast_data:
			snap("cast_"+str(int(g.s.beat))+"_"+str(int(g.s.line))+"_"+g.s.who)
		if g.shell.panel!="":
			snap(sc)
			if g.shell.panel=="tree" and g.branches.showing_scores: snap("scores")
			return
		if g.s.is_empty(): snap("title");return
		if g.bench.packet.on():
			snap(sc)
			if g.bench.packet.opened>.12: snap("packet_release")
			if g.bench.packet.failure!="": snap("packet_warn")
			if g.bench.packet.reading: snap("packet_scan"+str(g.s.bag.track.size()))
		if g.s.mode=="cross": snap(sc+("_proof" if g.s.temp.proof!="" else ""))
		if g.s.mode=="field":
			snap("field_"+g.s.bg)
			if g.s.chapter!="001": snap("evidence_"+g.s.bg)
		if g.s.mode=="bench" and g.s.bag.tool=="reading":
			var desc=g.bench.reading.entry()
			snap("surface_"+desc.way+("_done" if g.bench.is_ready() else ""))
		if g.s.mode in ["postal","device","route","finish","link","path","trace","order","choice"]: snap(sc)
		if g.s.mode=="talk" and g.s.shot!="": snap("scene_"+g.s.shot)
	if bench_only and g.s.get("mode","")=="bench" and g.s.bag.get("tool","")=="gauge" and g.shell.panel=="":
		var meter=g.gauge
		if not meter.busy() and meter.fringe.engaged(g.s.bag):
			if not g.cfg.motion or meter.fringe.elapsed>.415:
				snap(sc)
				if meter.fringe.failure>.0:snap("fringe_rejected")
		elif not meter.busy() and mode_age>.18:
			snap(sc)
			if meter.settle>.31:snap(sc+"_on_rim")
			if g.s.bag.detail!="":snap("same_imprints")
	if not contact: return
	if g.shell.panel!="":
		snap(sc)
		if g.shell.panel=="save" and g.files.heads.has(1): snap("written")
		if g.shell.panel=="jobcopy" and (not g.cfg.motion or g.shell.age-g.slip.local_jobs.copies.turn>.47):snap(sc+"_held")
		return
	var s=g.s
	if s.is_empty(): snap("title"); return
	if g.cases.folios.active():
		var f=g.cases.folios
		snap(sc)
		if f.moving and f.origin.distance_to(f.current)>99.:snap("foil_"+f.held.get_slice(":",0))
	if g.cases.transfer.active():
		snap(sc)
		var dock=g.cases.transfer
		if dock.moving and dock.at.distance_to(dock.from)>110:snap("moving_"+dock.held.get_slice(":",0))
		if s.temp.memo!="" and not s.temp.valid:snap("incorrect_"+s.mode+str(int(s.temp.transfer.phase)))
	if s.mode=="talk" and s.shot=="waterleaf20" and g.flow.char_time>.24:
		snap("ink_"+str(int(s.line))+"_"+str(mini(14,int(g.flow.char_time*3.))))
	if s.mode=="talk" and s.chapter=="003" and s.key=="callback" and s.line==2 and g.flow.char_time>.9:snap("callback_001")
	if s.mode=="talk" and s.bg=="feeport" and s.flags.has("001.rpnotice") and s.who=="n" and s.line==0:
		if g.flow.char_time>1.3:snap("fee_return")
		elif g.flow.char_time<.43:snap("fee_wait")
	if s.mode=="talk" and s.bg=="mealport" and s.line==5 and s.who=="n":snap("turn_rack_"+str(mini(5,int(g.flow.char_time*4))))
	if s.mode=="talk" and s.bg=="cargo" and s.flags.has("001.rkstamp"):
		snap("lift_"+str(int(s.beat))+"_"+str(int(s.line)))
		if s.line==2 and g.flow.char_time>2.55:snap("wheel_home")
	if s.mode=="bench" and s.bag.tool=="weigh":
		var tray=g.slip.rail
		if tray.explain:snap("rail_explain")
		if tray.run>.54:snap("rail_swing"+str(int(s.bag.step)))
		if tray.grabbed!="" and tray.cursor.distance_to(tray.start)>68.:snap("held_"+tray.grabbed.get_slice(":",1))
		if s.bag.wrong>.74:snap("rail_reject"+str(int(s.bag.step)))
	if s.mode=="talk":
		if s.chapter=="001" and "--evening-only" in OS.get_cmdline_user_args():supper_test.record(self,g)
		if g.flow.visible<s.quote.length(): return
		if s.get("remote","")==s.who: snap("phone_"+s.who)
		if s.bg in ["loft","kitchen"] and s.chapter in ["100","091","009","013","015","076","097"] and (s.who=="n" or s.chapter=="100"):
			snap("room_"+g.stage.residence(s.bg)+"_"+str(int(s.beat))+"_"+str(int(s.line)))
		if s.key=="soup" and s.line in [5,6,9,10]: snap("fan_"+str(s.line))
		if s.shot!="" and s.line>=1: snap("take_"+s.shot+"_"+str(int(s.line)))
		if s.shot!="": snap("shot_"+s.shot+("_open" if s.key=="wake" and s.line>1 else ""))
		if s.who!="n": snap("face_"+s.who+"_"+s.mood)
		if s.line==0 and s.key!="": snap("spot_"+s.key)
		if s.line==0 and s.key=="" and s.after=="field": snap("object_"+s.temp.pending)
		if s.line==1 and s.key=="rail": snap("rail_entry")
		if s.line==0 and s.after=="cross": snap("reply_"+str(int(s.beat)))
	elif s.mode=="field":
		snap("field_"+s.bg)
		if g.stage.walking: snap("walking_"+s.bg)
		if g.stage.puppet.inspection and g.stage.puppet.action>g.stage.puppet.span*.73: snap("pick_"+g.stage.puppet.intent)
	elif s.mode=="bench":
		if s.bag.tool=="reading":
			var rr=g.bench.reading
			if rr.survey.showing(s.bag):
				var suffix="_view" if s.bag.rdg.view else ("_drag" if rr.survey.held else ("_miss" if s.bag.wrong>.4 else "_pick"))
				snap("inspect_"+s.bag.rdg.key.replace(".","_")+suffix+str(s.bag.rdg.trace.size()))
				return
			if rr.grabbed!="":snap(sc+"_hand_"+str(int(rr.fraction*4.)));return
			if rr.ease>.0:return
			if s.bag.rdg.info:snap(sc+"_annotation");return
			if s.bag.rdg.view:snap(sc+"_object");return
			if s.bag.wrong>.4:snap(sc+"_wrong");return
		if s.bag.tool=="kept":
			var keep_=g.bench.kept
			if keep_.held!="":
				if keep_.length_done>18.:snap("use_"+keep_.held+"_"+str(floori(keep_.t*4.)))
				return
			if keep_.busy():return
			if s.bag.wrong>.35:snap(sc+"_wrong");return
		if s.bag.tool=="dental" and g.bench.dentistry.seals.flight>.0:return
		if s.bag.tool=="assay":
			var aid=g.bench.assay
			if aid.retreat>.0:
				snap("seat_return_"+aid.last+"_"+str(int(aid.retreat*3.)))
				return
			if aid.grabbed!="" and aid.from.distance_to(aid.at)>64:snap("grip_"+aid.grabbed+"_"+str(int(aid.amount*4.)))
			if aid.transition>.0:return
			if s.bag.assay.explain:snap(sc+"_explain");return
			if s.bag.wrong>.7:snap(sc+"_wrong");return
		if g.slip.local_jobs.on():
			var d=g.slip.local_jobs
			if d.grabbed!="":
				snap("grip_"+d.grabbed+"_"+str(int(d.amount*6)))
			if d.hold>.001:return
		snap(sc)
		if g.bench.is_ready(): snap("ready_"+s.bag.tool)
		if s.bag.tool=="reports": snap("reports"+str(int(s.bag.stage)))
	elif s.mode=="cross":
		snap(sc)
		if s.temp.proof!="": snap(sc+"_proof")
	elif s.mode=="link":
		if s.temp.solution.size()>1: snap("links"+str(s.temp.solution.size()))
	elif s.mode=="overlap": snap("compare"+str(s.temp.review))
	else: snap(sc)

func step(dt):
	if movie_end: return
	frame_id+=1
	pulse=maxf(0,pulse-dt)
	elapsed+=dt
	stalls+=dt
	observe()
	mode_age+=dt
	collect_photos()
	if stalls>32.0 or press_count>66000: finish(false,"交互超时 "+sc); return
	if phase!="look":
		perform(dt)
		return
	age+=dt
	if g.hots.is_empty() or g.cut>0 or mode_age<.05: return
	if g.shell.panel=="" and g.s.get("mode","")=="bench" and g.s.bag.get("tool","")=="dental" and g.bench.dentistry.seals.flight>.0:return
	if g.shell.panel=="" and g.s.get("mode","")=="bench" and g.bench.dentistry.etch.episode(g.s.bag):
		if g.bench.dentistry.etch.flick>0. or g.bench.dentistry.etch.fold>0. or g.bench.dentistry.etch.grip>.0:return
	if g.shell.panel=="tutorial":
		if age>(.13 if quick else 3.15 if guided else 4.55 if feature else 5.8): dispatch({"id":"back","wait":.0})
		return
	if course_keys and steps.is_empty() and course_keys.step(self,g):return
	if g.shell.panel=="notes" and steps.is_empty() and g.environs.number()==3 and g.shell.note_id in ["ledger_ship","ledger_lu"]:
		tap("back",3.5)
	if g.shell.panel=="confirm" and g.shell.action.begins_with("load:") and steps.is_empty(): tap("accept",1.4)
	# A prior optional interaction may already have written this isolated QA slot.
	if g.shell.panel=="confirm" and g.shell.action.begins_with("save:") and not steps.is_empty() and steps[0].id=="tab:load" and "quality/showcase/" in g.files.root.replace("\\","/"):
		steps.push_front({"id":"accept","wait":1.3})
	if quick and contact and g.s.get("key","") in ["gauge_again","gauge_prior"] and g.gauge.supply.runout>=0.:return
	if steps.is_empty():
		if g.shell.panel=="calibration" and page_check:
			review_leaf(g.shell.note_leaf)
			return
		if g.shell.panel=="fieldlab" and "--lab-check" in OS.get_cmdline_user_args():plan_lab()
		elif g.shell.panel=="museum" and museum_mode: plan_library()
		elif g.shell.panel!="": return
		elif desk_plan():return
		else: plan()
	if g.s.get("mode","")=="bench" and g.s.bag.has("net") and g.bench.circuit.lesson>=0.:return
	if not steps.is_empty():
		var op=steps[0]
		var delay=op.wait if not quick else (.25 if contact else .002)
		if quick and contact and g.shell.panel=="calibration":delay=.69
		if quick and enamel_test.enabled and g.shell.panel=="enamel_copy":delay=.57
		if quick and contact and g.shell.panel=="" and g.s.get("mode","")=="bench" and g.s.bag.tool=="air":delay=.68
		if quick and stamp_shots and g.stage.response.present():delay=.51
		if contact and quick and g.shell.panel=="jobcopy":delay=.93
		if bench_only and g.s.get("mode","")=="bench" and g.s.bag.get("tool","")=="gauge":delay=.64
		if quick and stamp_shots and g.s.get("mode","")=="study":delay=.37
		if quick and stamp_shots and g.s.get("mode","")=="link" and not trace_buttons and g.shell.panel=="":delay=.52
		if quick and "--acted" in OS.get_cmdline_user_args() and g.shell.panel=="" and g.s.get("mode","") in ["talk","study"]:
			delay=.73 if g.s.mode=="talk" else .50
		if table_stills and quick and g.partners.workshop.active():delay=.46
		if feature and not quick and op.id!="next" and op.id!="new":
			delay*=(.30 if guided else .78)
			if guided and g.s.get("mode")=="bench" and g.s.bag.get("tool")=="valve":
				delay=maxf(delay,6.86 if op.id=="rn:play" else 2.62 if op.id in ["rn:begin","rn:test","rn:save","rn:join"] else 2.08)
			if guided and op.id.begins_with("hf:"):delay=maxf(delay,2.46)
			if guided and g.s.get("bag",{}).get("tool")=="verdict":delay=maxf(delay,2.44 if op.id=="confirm" or op.id.begins_with("rule:") else 1.54)
			if guided and op.id.begins_with("reed:"):delay=maxf(delay,1.42 if op.id!="reed:catch" else 1.68)
			if guided and g.s.get("bag",{}).get("tool")=="writes":delay=maxf(delay,2.9 if g.s.bag.get("roll22",{}).get("lens",-1)>=0 or op.id=="confirm" else 1.18)
			if guided and g.s.get("bag",{}).get("tool")=="reports" and (op.id=="confirm" or g.s.bag.get("press22",{}).get("held",false)):delay=maxf(delay,3.72)
			if guided and op.id.begins_with("ml:"):delay=maxf(delay,2.68)
			if guided and op.id.begins_with("med_"):delay=maxf(delay,2.65 if op.id.begins_with("med_date") else 1.87)
			if guided and op.id=="unfold":delay=maxf(delay,3.73)
			if guided and op.id=="iw_ink:1":delay=maxf(delay,3.31)
			if guided and op.id=="iw_apply":delay=maxf(delay,2.18)
			if guided and op.id=="crown_view":delay=maxf(delay,3.48)
			if guided and g.shell.panel=="enamel_copy":
				delay=maxf(delay,4.73 if op.id in ["cf:sheet:2","back"] else 3.64)
			if guided and op.id.begins_with("nib:"):delay=maxf(delay,2.35)
			if guided and op.id=="back" and g.shell.panel=="calibration":delay=maxf(delay,4.35)
			if guided and op.id.begins_with("cc:"):delay=maxf(delay,1.62)
			if guided and op.id in ["flow:up","flow:down"]:delay=maxf(delay,1.21)
			# Readable branch prompts, full object turns and speech tails take
			# precedence over ordinary cursor dwell in the continuous run.
			if guided and g.stage.response.present() and op.id=="answer_loop":delay=maxf(delay,3.86 if g.s.mode=="route" else 2.29)
		if age>=delay: dispatch(op)

func plan():
	if g.screen=="title":
		tap("continue_last" if g.files.heads.has(0) else "new",title_delay)
		return
	var s=g.s
	var b=g.flow.active()
	if HandTests.plan(self,g):return
	if s.chapter=="001" and supper_test.plan(self,g):return
	if s.chapter=="001" and bow_test.critical(self,g):return
	if s.chapter=="001" and proof_test.critical(self,g):return
	if s.chapter=="001" and wake_test.critical(self,g):return
	if s.chapter=="001" and enamel_test.review(self,g):return
	if "--leaf-through" in OS.get_cmdline_user_args() and s.chapter=="001" and s.mode=="talk" and s.key=="dental_ok" and s.line>=1 and not marks.has("read_rubbing"):
		if not quick and g.vocals.busy():return
		if not preload("res://world/enamel_file.gd").accessible(s.ev):finish(false,"手册缺少原件");return
		once("read_rubbing")
		tap("notes",3.1)
		var leaf_page=floori(s.ev.keys().find("local")/8.)
		for j in range(floori((s.ev.size()-1)/8.)-leaf_page):tap("prev",3.1)
		chain([["clue:local",4.1],"crown_view","cf:spot:1","cf:clear","cf:clear","cf:sheet:1","cf:sheet:2","back",["back",4.8]])
		return
	if s.chapter=="001" and court_test.critical(self,g):return
	if "--nib-stills" in OS.get_cmdline_user_args() and quick and s.chapter=="001" and s.ev.has("oldpen") and g.shell.panel=="" and s.mode=="bench" and s.bag.tool=="bag" and not g.bench.pockets.active():
		var ok_="tracenib" in g.files.profile.ach and s.ev.oldpen.name=="夹芯笔摹片" and s.flags.get("001.nib",false) and not s.bag.has("pending_ink")
		finish(ok_,"摹片已存入手册" if ok_ else "笔尖缺页")
		return
	if "--deck-stills" in OS.get_cmdline_user_args() and s.chapter=="075" and s.ev.has("base"):
		report["survey"]=s.ev.base.get("station_mm",[])
		report["remeasure"]=s.ev.base.get("remeasure",{})
		if not g.bench.assay.dock.reseat.possible(report.remeasure):finish(false,"未能保存前右复测");return
	if legacy_pipe>=0 and not legacy_observed:
		var item=s.get("bag",{})
		if not qa_entry or s.mode!="bench" or item.get("tool","")!="gauge" or item.step!=legacy_pipe or not g.gauge.valid(s):
			finish(false,"未恢复指定的旧检定状态");return
		if item.curve.legacy!=(legacy_pipe>=5) or item.reads.size()!=maxi(0,legacy_pipe-4) or item.curve.ticks.size()!=item.reads.size():
			finish(false,"旧数和复核状态不符");return
		report["old_point"]=[legacy_pipe,item.reads.duplicate(),item.curve.legacy]
		legacy_observed=true
	if "--ink-check" in OS.get_cmdline_user_args() and s.chapter=="001" and s.beat>3:
		finish(s.ev.has("delta") and s.ev.has("mail") and "waterleaf20" in g.files.profile.get("cg",[]),"厨房读写验证")
		return
	if page_check and s.chapter=="001" and s.key=="valve" and s.mode=="talk":
		if s.line<2 and bench_only:
			tap("next",1.6)
			return
		if s.line==2 and not leaf_opened:
			if not quick and g.vocals.busy():return
			if not s.ev.has("delta") or not g.shell.LEAF.permitted(s,"001",s.ev.delta):
				finish(false,"纸本缺失或时序错误")
				return
			saved_leaf=s.ev.delta.duplicate(true)
			leaf_opened=true
			chain([["notes",1.74],["open_leaf",3.84]])
			return
		if s.line==2 and leaf_opened and not report.has("sheet"):
			var passed=s.flags.get("001.delta_review",0)==4 and g.shell.note_leaf.origin_rank==4 and "scale" in g.files.profile.ach and owner_tape.get_ref().same(s.ev.delta,saved_leaf)
			report["sheet"]={"rank":s.flags.get("001.delta_review",0),"original_intact":passed,"resumed":marks.has("leaf_save") and marks.has("leaf_back_at_1"),"old":g.shell.note_leaf.archive_copy}
			if not passed:finish(false,"纸本复查更改了原件");return
	if bench_only and s.chapter=="001" and s.beat>2:
		var proof=s.flags.get("001.optical",{})
		var passed=s.ev.has("delta") and str(proof.get("lines",[]))=="[3, 2]" and s.flags.get("001.gauge",[]).size()==2
		if legacy_pipe>=5:
			passed=legacy_observed and s.ev.has("delta") and proof.is_empty() and not "datum" in g.files.profile.ach and s.flags.get("001.gauge",[])==[1.98,2.02]
		passed=passed and s.mode=="talk" and s.key=="valve" and not g.environs.active()
		if "--tripod" in OS.get_cmdline_user_args():
			passed=passed and s.flags.get("001.support",false) and "tripod" in g.files.profile.ach
		if "--check-print" in OS.get_cmdline_user_args():
			passed=passed and s.flags.get("001.footprint",false) and "grazing" in g.files.profile.ach and s.ev.delta.has("study")
		if "--sight-trial" in OS.get_cmdline_user_args():
			passed=passed and proof.get("sighted",false) and "redsight" in g.files.profile.ach and s.flags.get("001.gauge",[])==[1.98,2.02]
			if input_desk=="" and control_test:passed=passed and marks.has("eye_resume")
		if page_check:passed=passed and report.get("sheet",{}).get("original_intact",false)
		finish(passed,"接头与纸本复查专项" if page_check else "首章接头实机专项，仅至收尺")
		return
	var t=s.temp
	var key=s.chapter+"_"+str(int(s.beat))
	if s.mode=="study":
		preload("res://game/study_checks.gd").plan(self,g)
		return
	if g.cases.transfer.active():
		plan_transfer(s,b,t)
		return
	if s.mode=="field" and s.bg in ["cargo","feeport","mealport"] and record_entries and once("cargo_backup"):
		chain([["save",1.14],["slot:2",1.61],["back",1.6]])
		return
	if g.partners.active(): key+="_"+s.partner.actor+"_"+s.partner.step
	match s.mode:
		"annex": plan_nook(s.annex)
		"street": plan_walk(s.walk)
		"partners": plan_duo(s.partner)
		"rehearse": plan_reconstruction(s.rehearsal)
		"slate":
			if record_entries and s.chapter.is_valid_int() and mode_age>=.8 and g.files.heads.has(0) and g.files.heads[0].chapter==s.chapter and once("entry"+s.chapter):
				var root=ProjectSettings.globalize_path(g.files.root)
				for nm in ["profile","slot00"]:
					if FileAccess.file_exists(root+nm+".json"):
						var suffix="_profile" if nm=="profile" else ""
						DirAccess.copy_absolute(root+nm+".json",root+"entry"+s.chapter+suffix+".json")
				print("ENTRY ",s.chapter," in ",g.files.root)
			if mode_age<(.87 if record_entries else .37): return
			if quick and (s.chapter!="001" or "--rush23" not in OS.get_cmdline_user_args()): tap("next",.3)
		"talk":
			if g.flow.visible<s.quote.length() and not quick: return
			if g.stage.paper_fit().present(s,b) and not g.stage.paper_fit().ready():
				var rim_state=s.temp.get("rim25",[0,-1])
				var start_point=1 if int(rim_state[0])==1 else 0
				var selected=int(rim_state[1])
				if selected>=0:
					start_point=selected^4 if selected in [0,1,4,5] else selected
				tap("rim:"+str(start_point),1.5)
				return
			if quick and contact and g.flow.visible<s.quote.length(): return
			if (not quick or "--acted" in OS.get_cmdline_user_args()) and g.stage.response.outcome():
				var keep={"sign_together":[1.53,.00,2.54,3.73],"sign_separate":[3.41,3.76,2.86],"limit":[1.58,.0,2.01],"permit":[1.52,.0,1.64]}
				if g.flow.char_time<(keep[s.key][int(s.line)] if s.key in keep else 1.28):return
			if (not quick or contact) and s.shot=="waterleaf20" and g.flow.char_time<(4.8 if s.line==7 else 4.37 if s.line==1 else 3.15):return
			if (not quick or "--acted" in OS.get_cmdline_user_args()) and s.shot=="coauthor20" and g.flow.char_time<({3:2.86,4:4.1,5:3.46,6:2.34}.get(int(s.line),.0)):return
			if quick and contact and g.stage.directing.uses(s.shot) and g.flow.char_time<2.33: return
			if quick and (contact or "--acted" in OS.get_cmdline_user_args()) and s.key=="wake" and s.line==3 and g.flow.char_time<1.65:return
			if quick and contact and s.key=="callback" and s.line==2 and g.flow.char_time<1.46:return
			if quick and contact and s.bg=="feeport" and s.flags.has("001.rpnotice") and s.line==0 and g.flow.char_time<1.91:return
			if quick and contact and s.bg=="cargo" and s.line==2 and s.flags.has("001.rkstamp") and g.flow.char_time<2.96:return
			if sample_voice and s.key=="wake" and s.line==4 and once("test_voice"):
				var id=g.vocals.keycode(s.who,s.quote)
				if id=="": finish(false,"no voice sample"); return
				chain([["log",2.1],["vplay:"+id,1.2],["back",6.2],["menu",1.2],["settings",1.3],["vplay:"+id,1.3],["back",6.3],["resume",1.3]])
				return
			if not guided and s.key=="paper_ok" and s.line==2 and (not feature or not g.vocals.busy()) and locate("term")!=INV and once("term"):
				chain([["term",2.95],["back",4.5]])
				return
			if not guided and s.key=="writes_ok" and s.line==1 and (not feature or not g.vocals.busy()) and once("log"):
				chain([["log",2.6],["back",4.1]])
				return
			if not quick and g.vocals.busy(): return
			var sec=1.36+.096*float(s.quote.length())+.46*int(s.line==0 and s.shot!="")+.23*int(s.who=="n")
			if s.key=="wake" and s.line==0: sec+=1.5
			if feature:
				sec=(.49 if guided else .63)+(.083 if guided else .097)*float(s.quote.length())+.52*int(s.line==0 and s.shot!="")+.14*int(s.who=="n")
				if s.key=="wake" and s.line==0:sec+=.98
			tap("next",clampf(sec,1.51 if guided else 1.77 if feature else 2.06,6.65))
		"field":
			if g.stage.target>=0 or g.stage.walking or g.stage.approaching!="" or g.stage.puppet.inspection: return
			if g.stage.field_age<.46: return
			if g.street.roaming(): plan_walk(s.walk);return
			if g.environs.roaming() and plan_grounds(s.annex): return
			if once("survey_"+key):
				tap("scan",1.6)
				return
			if s.chapter=="001" and "--cold-check" in OS.get_cmdline_user_args():
				for object in g.bench.Cold.PLATES:
					if not t.seen.has(object):continue
					var record=s.ev.get(object,{})
					if not record.has("contact_file") or not g.bench.Cold.check_item(object,record):
						finish(false,"缺少封存件 "+object)
						return
					if once("contact_"+object):
						cold_files[object]=record.contact_file.duplicate(true)
						chain([["notes",1.61],["cold_view",1.98],["cf:next",2.1],["cf:zoom",2.46],["cf:over",1.88],["cf:next",2.12],["cf:over",1.67]])
						if object=="body":chain([["cf:site:2",1.9],["cf:pair",1.79]])
						chain([["back",1.12],["back",1.09]])
						return
					if cold_files.get(object,{})!=record.contact_file:finish(false,"翻查后留影发生变化");return
			if s.chapter=="001" and "--check-air" in OS.get_cmdline_user_args() and s.bg=="loft":
				for object in ["heater","window"]:
					if t.seen.has(object) and once("morning_read_"+object):
						var info=s.ev.get(object,{})
						if not g.bench.Morning.seen(info):
							finish(false,"晨间手册缺项 "+object)
							return
						chain([["notes",1.51],["back",2.6]])
						return
			if s.chapter=="001" and "--check-folio" in OS.get_cmdline_user_args():
				for object in ["homebook","boots","seal","palm"]:
					if t.seen.has(object) and once("check_read_"+object):
						if not s.ev.get(object,{}).has("field_print"):
							finish(false,"实物手册缺项 "+object)
							return
						chain([["notes",1.28],["optical",1.78],["fp:spot:1",1.72],["fp:focal",1.34],["fp:layer",1.56],["back",1.35],["back",1.09]])
						return
			if not guided and s.chapter=="001" and s.bg=="morgue" and t.seen.has("boots") and once("scope_note"):
				chain([["notes",1.42],["optical",2.8],["back",3.4],["back",1.12]])
				return
			if s.bg=="morgue" and not t.seen.is_empty() and once("bookmark"):
				chain([["save",1.1],["slot:1",1.8],["tab:load",2.2],["slot:1",1.7],["accept",1.9]])
				return
			var ids=[]
			if s.chapter=="001" and s.bg=="loft" and not g.stage.spot_from_id("leak").is_empty(): ids=["heater","window","homebook","leak"]
			elif g.environs.number()==3: ids=["ledger_ship","ledger_lu","read_dental"]
			elif s.chapter=="001" and s.bg=="morgue" and not g.stage.spot_from_id("seal").is_empty(): ids=["seal","boots","bag","chair","body","palm"]
			else:
				for e in b.spots: ids.append(e.id)
			for x in ids:
				if s.chapter=="001" and guided and x=="boots" and g.stage.spot_from_id(x).get("optional",false) and "--field-notes" not in OS.get_cmdline_user_args():continue
				if s.chapter=="001" and feature and x in ["heater","window","seal","palm","ledger_ship","ledger_lu"] and g.stage.spot_from_id(x).get("optional",false) and not (x in ["seal","palm"] and "--field-notes" in OS.get_cmdline_user_args()) and not (x=="seal" and "--threshold-print" in OS.get_cmdline_user_args()) and not (x in ["heater","window"] and "--morning" in OS.get_cmdline_user_args()):continue
				if not t.seen.has(x):
					tap("spot:"+x,1.1)
					return
			tap("leave",1.9)
		"choice":
			var i=0
			if s.chapter=="001":
				if b.id=="fee": i=int(branch_combo[0])
				if b.id=="keeper": i=int(branch_combo[1])
				if b.id=="soup": i=1
				if "--reserve" in OS.get_cmdline_user_args() and b.id in ["soup","permission","sign"]:i=1-i
				if b.id in ["rpnotice","rlmeal","rkstamp"] and "--alternate-delivery" in OS.get_cmdline_user_args():i=1
			if b.id=="sign" and control_test and annex_code=="" and not qa_entry and once("inspectfork"):
				chain([["menu",1.1],["tree",1.3],["barview",.81],["barview",.62]])
				for _p in range(floori((s.decisions.size()-1)/4.)): tap("nextpage",1.37)
				chain([["inspectbranch:0",.76],["branchlabel:1",.47],["branchpin",.75],["accept",.82]])
				branching_started=true
				return
			if b.id=="fee" and branching_started:
				branching_started=false
				chain([["choose:1",1.3],["menu",1.5],["tree",1.0],["original",2.1],["accept",1.0]])
				return
			if b.id=="sign" and once("tree"):
				chain([["menu",2.3],["tree",1.3],["back",6.2],["resume",1.2]])
				return
			if not response_plan("choose:"+str(i),3.27):tap("choose:"+str(i),3.27)
		"route":
			if s.chapter=="001" and b.id=="rr" and "--cargo-return" in OS.get_cmdline_user_args() and once("store_choice"):
				# Preserve the normal autosave at the actual fork. A separate,
				# uncut playthrough can follow the request we leave open here.
				if not g.files.root.replace("\\","/").begins_with("user://quality/showcase/"):finish(false,"委托分歧不在回放目录");return
				g.flush(true)
				var copy_root=ProjectSettings.globalize_path(g.files.root)
				var pair_hash=[]
				for file in ["slot00","profile"]:
					var src=copy_root+file+".json"
					var dst=copy_root+("entrywalk001.json" if file=="slot00" else "entrywalk001_profile.json")
					if not FileAccess.file_exists(src) or FileAccess.file_exists(dst) or DirAccess.copy_absolute(src,dst)!=OK:finish(false,"保存委托入口失败");return
					if FileAccess.get_sha256(src)!=FileAccess.get_sha256(dst):finish(false,"委托入口副本不同");return
					pair_hash.append(FileAccess.get_sha256(dst))
				report["choice_save"]={"frame":frame_id,"sha256":pair_hash,"at":sc}
			var selection=0
			if b.id=="rr": selection={"00":1,"01":0,"10":2,"11":3}.get(branch_combo,1)
			if b.id=="rr" and s.chapter=="001" and "--return-to-case" in OS.get_cmdline_user_args():selection=3
			if b.id=="i11" and s.chapter=="001" and "--direct-morgue" in OS.get_cmdline_user_args():selection=1
			if not response_plan("route:"+str(selection),5.6):tap("route:"+str(selection),5.6)
		"bench": plan_bench(s,s.bag)
		"postal": plan_post(s,b,t)
		"device": plan_device(s,b,t)
		"cross":
			if g.cases.witness.editing():
				var r=t.testimony
				if r.case=="何盛然":
					if control_test and once("fee_issue"):chain([["iw_issue:1",2.22],["iw_apply",1.61]])
					elif r.keep!=0:tap("iw_issue:0",2.26)
					elif control_test and once("fee_wrong"):chain([["iw_right:0",2.52],["iw_apply",1.61]])
					elif r.marked!=1:tap("iw_right:1",2.27)
					else:tap("iw_apply",1.73)
				elif r.case=="w":
					if control_test and once("broad"):
						chain([["iw_keep:1",2.7],["iw_apply",1.3]])
						return
					if r.keep!=0:drag("iw_bar","@",3.36,.81,INV,Vector2(763,476))
					else:tap("iw_apply",2.38)
				elif quick and "--clinic-trial" in OS.get_cmdline_user_args() and once("pull_out"):
					drag("iw_fold","@",2.26,.94,INV,Vector2(1251,432))
				elif quick and "--clinic-trial" in OS.get_cmdline_user_args() and once("no_turn"):
					if r.verso or r.note=="":finish(false,"结算联外拉误翻");return
					drag("iw_fold","@",2.13,.83,INV,Vector2(929.,292.))
				elif quick and "--clinic-trial" in OS.get_cmdline_user_args() and once("short_turn"):
					if r.verso:finish(false,"结算联短拨误翻");return
					tap("iw_turn",1.9)
				elif not r.verso: drag("iw_fold","@",2.16,1.13,INV,Vector2(406,458))
				elif abs(g.cases.witness.side+1.)>.01:return
				elif quick and "--clinic-trial" in OS.get_cmdline_user_args() and once("turn_against"):
					drag("iw_fold","@",1.67,.74,INV,Vector2(9.,427.))
				elif quick and "--clinic-trial" in OS.get_cmdline_user_args() and once("turn_confirm"):
					if not r.verso or r.note=="":finish(false,"纸背朝外拉动误翻");return
					steps.append({"id":"iw_ink:0","wait":2.51,"from_pos":Vector2(375.,270.)})
					tap("iw_apply",1.6)
				elif quick and "--clinic-trial" in OS.get_cmdline_user_args() and once("lens_hit"):
					if not "ordinary" in r.errors:finish(false,"前半句误当定制");return
					steps.append({"id":"iw_ink:1","wait":2.82,"from_pos":Vector2(702.,295.)})
					marks["ordinary"]=true
				elif control_test and once("ordinary"):
					chain([["iw_ink:0",2.51],["iw_apply",1.67]])
				elif r.marked!=1:tap("iw_ink:1",2.83)
				else:tap("iw_apply",2.2)
				return
			if b.who=="w" and s.chapter=="001" and once("keys_in_hand"):
				chain([["iw_personal",1.55],["iw_personal",2.1]])
				return
			for i in range(b.statements.size()):
				if feature and i!=int(b.index):continue
				if not i in t.pressed:
					if t.selected!=i: tap("statement:"+str(i),1.6)
					else: tap("press",1.32)
					return
			if t.selected!=int(b.index): tap("statement:"+str(int(b.index)),1.44); return
			if s.chapter=="001" and b.who=="w" and not feature and not t.tries and once("cross_miss"):
				chain([["proof:0",1.21],["submit",2.69]])
				return
			if t.proof==b.proof:
				tap("submit",2.56)
				return
			var idx=t.pool.find(b.proof)
			if idx<0: finish(false,"证据缺失 "+b.proof); return
			var dst=floori(idx/5.)
			if dst>t.page: tap("nextpage",1.08)
			elif dst<t.page: tap("prevpage",1.08)
			elif s.chapter=="001": drag("proof:"+str(idx),"statement:"+str(int(b.index)),2.03,1.13,INV,INV,"link")
			else: tap("proof:"+str(idx),1.25)
		"link":
			if g.cases.plait.editing():
				var v=t.lacing
				var ix=g.cases.plait.index_of(b,v.a,v.b)
				if ix<0:
					if v.left<0:drag("line:left:1","line:right:0",2.11,.85,INV,INV,"link")
					else:tap("plait_ok",1.41)
					return
				var a=g.cases.plait.target25(v,v.a)
				var d=g.cases.plait.target25(v,v.b)
				var q=g.cases.plait.FINDINGS[g.cases.plait.finding(b.pairs[ix])]
				if v.phase=="read":
					if control_test and once("linen_miss"):
						chain([["line:left:"+str((a+1)%3),2.1],["line:right:"+str(d),1.2],["plait_ok",1.2]])
					elif v.left!=a or v.right!=d:
						drag("line:left:"+str(a),"line:right:"+str(d),3.61,1.02,INV,INV,"link")
					else: tap("plait_ok",1.92)
				elif control_test and once("claim_miss"):
					chain([["line:opinion:"+str((q.correct+1)%3),2.3],["plait_ok",1.5]])
				elif control_test and once("claim_backup"):
					chain([["save",1.14],["slot:6",1.7],["tab:load",1.6],["slot:6",1.4],["accept",1.7]])
				elif v.opinion!=q.correct:tap("line:opinion:"+str(q.correct),3.59)
				else:tap("plait_ok",1.91)
				return
			if s.chapter=="001" and b.pairs[0].a=="p7" and once("freeform"):
				drag("node:0","node:7",2.61,1.05,INV,INV,"link")
				return
			if s.chapter=="001" and b.pairs[0].a=="p7" and t.checked.size()>0 and once("unwind"):
				drag("node:0","node:7",2.14,.81,INV,INV,"link")
				return
			for q in b.pairs:
				if g.cases.pair_id(q.a,q.b) not in t.solution:
					drag("node:"+str(t.pool.find(q.a)),"node:"+str(t.pool.find(q.b)),2.72,.89,INV,INV,"link")
					return
			tap("submit",3.2)
		"grid":
			if b.has("act25") and t.has("dispatch25"):
				# The second task needs a separate selection and confirmation.
				for cell in b.act25.targets:
					if int(cell) not in t.dispatch25:
						tap("dispatch:"+str(int(cell)),1.46)
						return
				tap("submit",2.12)
				return
			if g.imprint.rack.active():
				reed_step(t)
				return
			var n=b.cols.size()
			for y in range(b.rows.size()):
				for x in range(n):
					if b.pattern[y][x]=="1" and t.marks[y*n+x]!=1:
						tap("cell:"+str(y*n+x),1.57)
						return
			tap("submit",2.12)
		"overlap":
			if not t.review:
				if int(b.shift[0])!=t.dx or int(b.shift[1])!=t.dy:
					var pos=Vector2(1134,442)
					drag("sheet","@",2.82,1.32,pos,pos+Vector2(int(b.shift[0])-t.dx,int(b.shift[1])-t.dy)*82.)
				else: tap("submit",1.51)
				return
			for x in g.imprint.coverage(b,t).new:
				if not x in t.selected:
					tap("imprint:"+str(x),1.45)
					return
			tap("submit",2.26)
		"match","sort":
			if g.cases.sky.active():
				var v=t.optical25
				if v.lock:tap("ref:8" if v.pick!=8 else "submit",2.63)
				elif v.roll!=0:tap("sky:ccw" if v.roll>0 else "sky:cw",1.1)
				elif v.shift_x or v.shift_y:drag("sky:plate","@",1.14,1.8,g.cases.sky.C,g.cases.sky.C-g.cases.sky.offset(v))
				else:tap("submit",2.2)
				return
			if g.cases.berth.active():
				var z=t.berth25
				if z.phase==0:tap("wharf:1" if not z.mask else "wharf:4" if z.mask==2 else "submit",2.56)
				elif z.phase==1:tap("wharf:4" if z.choose!=4 else "submit",2.46)
				else:tap("ruling:1" if z.conclusion!=1 else "submit",2.88)
				return
			if b.has("teachers25"):
				var next_place=g.cases.writ.sight().next(t)
				if next_place!="":
					tap(next_place,2.25)
					return
			if b.has("strontium25"):
				for j in [1,3]:
					if (int(t.get("water25",0)) & (1<<j))==0:
						tap("writ:sr"+str(j),2.1)
						return
			if t.has("original25") and t.original25.audit:
				var receipt=t.original25
				var proof=b.writ25
				if receipt.key==proof.answer:tap("submit",1.34)
				elif proof.all[int(receipt.page)]!=proof.answer:tap("writ:file"+str(proof.all.find(proof.answer)),2.13)
				else:tap("writ:pin",2.26)
				return
			if g.cases.flight.active():
				var f=t.flight25
				var model=b.flight25
				if not f.fixed:
					for k in 2:
						var end_minute=int(model.leg)*(k+1)
						if f.pins[k]==end_minute:continue
						var rail_=g.cases.flight
						drag("cursor25:"+str(k),"@",2.41,1.67,rail_.point(k,f.pins[k]),rail_.point(k,end_minute))
						return
					tap("submit",3.79)
				elif -1 not in f.answers:tap("submit",2.67)
				elif f.answers[f.q]<0:tap("conclude25:"+str(int(model.rows[f.q][3])),4.41)
				else:tap("next25",2.28)
				return
			if g.cases.exposures.active():
				var reel=t.exposure25
				if not reel.fixed:
					if reel.put[0]!=1:drag("packet:1","gap:0",1.53,.97)
					elif reel.put[1]!=0:drag("packet:0","gap:1",1.53,.97)
					else:tap("submit",2.72)
				elif reel.issue<0 and -1 not in reel.links:tap("submit",2.71)
				else:
					var ref_id=int(b.exposures.rows[int(t.selected)][1][0])
					if reel.view!=ref_id:tap("leaf:"+str(ref_id),2.71)
					else:tap("judge:"+str(int(b.items[int(t.selected)][1])),3.58)
				return
			if g.cases.minutes.active():
				var curr=t.minutes
				var line=b.minutes.rows[int(t.selected)]
				if curr.ready:tap("handoff",2.4)
				elif curr.issue<0 and not curr.marks.has(-1):tap("submit",1.87)
				elif curr.open!=line[1][0]:tap("leaf:"+str(int(line[1][0])),1.94)
				else:tap("judge:"+str(int(line[2])),3.85)
				return
			if g.cases.folios.active():plan_dual_sheet(t,b);return
			for j in range(t.slots.size()):
				if t.slots[j]!=-1: continue
				if b.type=="match": drag("left:"+str(j),"right:"+str(j),1.5,.91,INV,INV,"link")
				else: drag("item:"+str(j),"group:"+str(int(b.items[j][1])),1.38,.7)
				return
			tap("submit",1.73)
		"order":
			if t.has("proof25"):
				for v in b.well25.proof[1]:
					if int(v) not in t.proof25:
						tap("remove:"+str(t.slots.find(int(v))),2.65)
						return
				tap("submit",1.89)
			elif not g.cases.well.conflict(b.well25,t.slots).is_empty():tap("clear",1.2)
			elif t.slots.size()<b.events.size():
				if t.slots!=range(t.slots.size()):tap("clear",1.2)
				else:tap("pivot:"+str(t.slots.size()),1.8)
			else: tap("submit",1.93)
		"argue":
			if b.has("north25"):
				var arr=t.get("lamps25",[])
				for n in arr:
					if n in [16,24]:tap("bulb:"+str(n),.78);return
				for n in [15,18,20,23,26,17,21,22,25]:
					if n not in arr:tap("bulb:"+str(n),.95);return
				if once("night_service"):tap("waytest",6.9);return
			tap("arg:"+str(int(b.answer)),4.2)
		"dial":
			if g.cases.pulses.active():
				var d0=t.get("receiver25",g.cases.pulses.EMPTY)
				for j in 3:
					if (d0.viewed&(1<<j))==0:
						tap("pickup25:"+str(j),2.9)
						return
				var diff=d0.missing^g.cases.pulses.expected(b.pulses25)
				for j in 12:
					if diff&(1<<j):
						tap("dropout25:"+str(j),1.43)
						return
				tap("submit",2.06)
				return
			if g.cases.cash.active():
				var ledger=t.get("cash25",g.cases.cash.EMPTY)
				var pos=ledger.marks.find(-1)
				if pos==-1:tap("submit",2.3)
				elif pos!=ledger.pick:tap("paypick:"+str(pos),1.7)
				else:tap("payfile:"+str(g.cases.cash.disposition(b.cash25,pos)),2.4)
				return
			if g.cases.sky.active():
				tap("echo:2" if t.optical25.echo!=2 else "submit",3.23)
				return
			if b.has("quorum25"):
				if not t.get("proxies25",true):tap("quorum:proxy",2.25)
				elif t.n==b.answer:tap("submit",2.7)
				elif t.n==b.answer-1:tap("inc",1.94)
				else:drag("dial","@",1.72,1.76,g.cases.quorum.lamp(0),g.cases.quorum.lamp(int(b.answer)-2))
			elif b.has("chronometry"):
				var c=b.chronometry
				if t.slots.size()<c.pick:tap("read:"+str(int(c.targets[t.slots.size()])),2.9)
				elif t.selected<0:tap("interpret:"+str(int(c.right)),3.4)
				else:tap("submit",2.1)
			elif t.n==int(b.answer): tap("submit",1.9)
			else: drag("dial","@",2.7,1.22,INV,Vector2(240.+1120.*(b.answer-b.min)/(b.max-b.min),595.))
		"trace":
			if t.shift==int(b.offset): tap("submit",2.55)
			else: tap("traceleft" if t.shift>int(b.offset) else "traceright",1.14)
		"path":
			var trail=g.transit.solve(b,0,int(b.limit),[0])[0]
			if t.route.size()<trail.size():tap("loc:"+str(trail[t.route.size()]),1.66)
			elif t.get("cite25",[]).size()<b.dispatch25.need.size():
				var page=b.dispatch25.docs.find(b.dispatch25.need[t.get("cite25",[]).size()])
				if page!=t.get("read25",0):tap("trip_view:"+str(page),1.42)
				else:tap("trip_cite",1.85)
			else:tap("submit",2.66)
		"finish":
			if (control_test or "--jobcopy" in OS.get_cmdline_user_args()) and g.slip.local_jobs.copies.present() and once("check_copy"):
				chain([["jobcopy",1.35],["turncopy",3.41],["turncopykey",3.24],["back",1.72]])
				return
			if museum_mode and s.chapter=="001":
				if once("museum"):
					saved_story=s.duplicate(true)
					tap("museum",2.56)
					return
				if once("museum_return"):
					for part in ["ev","links","decisions","director","trust","flags","log"]:
						if JSON.stringify(saved_story[part])!=JSON.stringify(s[part]):finish(false,"图鉴改变调查 "+part);return
			if walk_code!="" and g.street.available(): tap("street",3.0);return
			if model_code!="" and g.rehearsals.available():
				tap("reconstruct",3.)
				return
			if control_test and s.chapter=="100" and not s.get("fates",{}).is_empty() and once("localfate"):
				chain([["fates",2.33],["after_read",2.3],["after_next",3.25],["after_leave",3.58],["after_all",1.5],["back",2.4]])
				return
			if duo_code!="" and g.partners.available():
				tap("split",2.4)
				return
			if control_test and s.chapter=="100" and once("aftermath"):
				chain([["afters",1.3],["afcard:1",2.],["after_read",1.1],["after_next",2.],["after_next",2.],["after_leave",2.],["after_all",1.5],["back",1.5]])
				return
			if control_test and s.chapter in ["003","010"] and once("mail"+s.chapter):
				chain([["mailbox",2.1],["collectionview",2.2],["collectionview",1.3],["back",2.2]])
				return
			if s.chapter!=chapter_stop: tap("continue",5.1)
			elif mode_age>(.65 if quick else 7.1):
				var good=s.chapter!="001" or (s.links.size()>=4 and (qa_entry or g.files.heads.has(1)) and s.ev.has("dental") and s.ev.has("twins") and s.ev.has("local") and s.flags.has("001.sign"))
				if walk_code!="" and g.street.rows.has(s.chapter): good=good and s.get("walks",{}).has(s.chapter)
				if model_code!="" and g.rehearsals.rows.has(s.chapter): good=good and s.get("fates",{}).has(s.chapter) and s.ev.has("scene_"+s.chapter+"_timeline")
				if duo_code!="" and g.partners.rows.has(s.chapter): good=good and s.get("outings",{}).has(s.chapter) and s.ev.has("split_"+s.chapter+"_j")
				finish(good,"正常通关，实机输入回放" if good else "章末指标未完成")
		_: finish(false,"未处理的输入模式 "+s.mode)

func plan_pocket(b):
	var desk=g.bench.pockets
	var q=b.pocket
	var n=int(q.id)
	if n==2 and q.a==3:
		var v=desk.nib
		if q.nib<0:
			tap("pv:point2",1.88)
			return
		if v.posing>.0 or v.lift>.0:return
		if q.nib<3:
			if control_test and once("nibfeed"):tap("nib:slot",1.62);return
			if control_test and once("inkover"):
				drag("nib:k0","@",1.21,1.49,v.spot(0),v.lens(v.VENT))
				return
			if "--nib-tap" in OS.get_cmdline_user_args():tap("nib:k"+str(q.nib),1.61)
			elif q.nib==0 and "--nib-restore" in OS.get_cmdline_user_args():
				drag("nib:k0","nib:k1",1.26,1.05,v.spot(0),v.spot(1))
			elif q.nib==2 and "--nib-restore" in OS.get_cmdline_user_args() and once("inksave"):
				HandTests.persist(self,6)
			elif q.nib==2 and "--nib-restore" in OS.get_cmdline_user_args() and once("inkreturn"):tap("pv:out",1.61)
			else:
				var k=maxi(q.nib-1,0)
				drag("nib:k"+str(k),"nib:k2",2.33,1.86,v.spot(k),v.spot(2),"inktrace")
			return
	if n==1 and g.cfg.motion and (q.a>=1 and desk.advance<.98 or q.a==3 and desk.ginkgo_angle<3.12):return
	if q.a==3:
		if once("proofpocket"+str(n)):snap("petal_"+str(n))
		tap("pv:keep",1.94)
		return
	match n:
		0:
			if q.a==0:tap("pv:point0",1.63)
			elif control_test and once("unclear_key"):tap("pv:point1",1.41)
			else:tap("pv:point3",1.61)
		1:
			if q.a==0:
				var p=locate("pv:pull")
				drag("pv:pull","@",1.35,1.14,p,p+Vector2(247.,-142.))
			else:
				var p=locate("pv:turn")
				drag("pv:turn","@",1.54,1.13,p,p+Vector2(-270.,0.))
		2:
			if q.a==0:drag("pv:light","@",1.51,1.4,desk.pt(2,0),desk.pt(2,1))
			else:tap("pv:light",1.01)
		4:
			if q.a==0:tap("pv:point0",1.42)
			else:
				var p=locate("pv:shadow")
				drag("pv:shadow","@",1.45,1.17,p,p+Vector2(-230,46))

var lab_before={}
var cold_files={}
var cold_control
var air_device
var course_keys
var lab_counts={}
var lab_attempts={}
var lab_untouched=false
func plan_lab():
	var p=g.guide.lab
	if age<.32 or absf(p.value-p.goal)>.001:return
	if once("lab_draw_"+str(p.k)):return
	if p.value<.999:
		lab_attempts[p.k]=lab_attempts.get(p.k,0)+1
		if lab_attempts[p.k]>14:finish(false,"练习操作未到位 "+str(p.k));return
		if "--point-only" in OS.get_cmdline_user_args():
			tap("lab:right",1.5)
			return
		var coords=[[316,348,690,354],[590,487,590,632],[207,209,854,227],[733,424,528,212],[556,377,777,422],[520,476,520,680],[197,450,327,450],[377,554,666,267],[482,208,268,635]][p.k]
		drag("lab:surface","@",1.28,1.84,Vector2(coords[0],coords[1]),Vector2(coords[2],coords[3]))
		return
	if once("lab_check_"+str(p.k)):return
	if not p.warm:finish(false,"练习没有完成 "+str(p.k));return
	lab_counts[str(p.k)]=p.origin_readout
	if p.k==p.PLATES.size()-1:
		chain([["back",1.71],["back",1.27]])
	else:tap("lab:next",2.82)

func field_proof(b):
	var v=b.scope
	var k=v.kind
	var drag_ok="--point-only" not in OS.get_cmdline_user_args()
	var check="--scope-check" in OS.get_cmdline_user_args()
	var name="scope_"+k
	var sample=name+"_"+str(b.step)+"_"+str(b.tapped.size())+"_"+str(int(v.open))+"_"+str(v.shift)+"_"+str(v.picked)
	if v.anchor!=-1: sample+="_pin"+str(v.anchor)
	if k=="palm":sample+="_"+str(b.track.size())
	if b.note!="":sample+="_note"
	if "--scope-only" in OS.get_cmdline_user_args():
		if once("draw_"+sample):return
		snap(sample)
	if b.step==2:
		record_field(b)
		tap("confirm",3.2)
		return
	if not v.open:
		if k=="homebook":
			if drag_ok:drag("lc:flap","@",2.57,1.24,Vector2(401.,205.),Vector2(367.,488.))
			else:tap("lc:flap",2.4)
		elif k=="boots":
			if drag_ok:drag("lc:light","@",2.8,1.56,Vector2(216.,663.),Vector2(492.,662.))
			else:tap("lc:light",1.97)
		elif k=="palm":
			if drag_ok:drag("lc:iris","@",2.5,1.21,Vector2(866.,575.),Vector2(805.,503.))
			else:tap("lc:iris",2.54)
		elif v.anchor!=-1:tap("lc:pin:"+str(1-v.anchor),1.9)
		elif drag_ok:drag("lc:pin:0","lc:pin:1",2.76,1.34)
		else:tap("lc:pin:0",1.97)
		return
	if b.step==0:
		if k=="homebook" and g.optics.shutter<.99:return
		if b.tapped.size()==1 and once(name+"detail"):tap("zoom",1.65);return
		if k=="homebook" and (not drag_ok or 0 in b.tapped) and 1 not in b.tapped:
			if v.anchor!=-1:tap("lc:pin:"+str(1-v.anchor),2.1)
			elif drag_ok:drag("lc:pin:0","lc:pin:1",2.07,1.15)
			else:tap("lc:pin:1",2.1)
			return
		for j in ([0,1] if drag_ok or k=="homebook" else [1,0]):
			if j in b.tapped:continue
			if k=="boots" and drag_ok:
				var p=g.optics.target(j)
				drag("lc:plate","@",2.55,1.56,p-Vector2(225.,-12.),p)
			else:tap("lc:sample:"+str(j),2.43)
			return
	if k=="palm":
		if g.cfg.motion and g.optics.effect>.39:return
		if check and once("press_center"):tap("lc:crease:1",2.27)
		elif b.track.is_empty() and drag_ok:drag("lc:crease:0","lc:crease:2",2.93,2.18,INV,INV,"halfmoon")
		else:tap("lc:crease:"+str(2-b.track.size() if b.track.is_empty() or b.track[0]==2 else b.track.size()),1.56)
	elif k=="homebook":
		if check and once("cover_old"):
			if drag_ok:drag("lc:lift:0","@",1.38,.84,INV,Vector2(1434.,329.))
			else:chain([["lc:lift:0",1.33],["lc:old",1.42]])
		elif v.picked==0:tap("lc:empty",1.57)
		elif drag_ok:drag("lc:lift:0","lc:empty",2.76,1.63)
		else:tap("lc:lift:0",2.5)
	elif k=="seal":
		if check and once("miss_frame"):tap("lc:take",1.65)
		elif v.shift!=0:
			if drag_ok:drag("lc:crop","@",2.23,1.69,Vector2(797.,476.),Vector2(797.-v.shift*123.,476.))
			else:tap("lc:left" if v.shift>0 else "lc:right",1.83)
		elif absf(g.optics.shift_px)<1.:tap("lc:take",1.89)
	else:
		if check and once("nobag"):
			if drag_ok:drag("lc:lift:0","lc:bag",1.41,.83)
			else:chain([["lc:lift:0",1.77],["lc:bag",1.43]])
		elif v.picked==1:tap("lc:bag",1.52)
		elif drag_ok:drag("lc:lift:1","lc:bag",2.41,1.82)
		else:tap("lc:lift:1",2.28)

func plan_bench(s,b):
	if g.bench.pockets.active():plan_pocket(b);return
	var k=b.tool
	if k=="registry":bow_test.desk(self,g,b);return
	if k=="reports":proof_test.desk(self,g,b);return
	if k=="writes":wake_test.desk(self,g,b);return
	if k=="verdict":court_test.desk(self,g,b);return
	if k=="optic":field_proof(b);return
	if k=="air":
		var shade=b.air.place=="window"
		if air_device:
			if age<.22:return
			if g.bench.is_ready():air_device.choose(self,g,"confirm");return
			for i in [2,0,1]:
				if i in b.tapped:continue
				var name="ma:"+str(i)
				if air_device.pad:air_device.choose(self,g,name)
				else:air_device.feed(self,g,KEY_1+i,JOY_BUTTON_A,name)
				return
		if g.bench.is_ready():
			tap("confirm",2.48)
		elif "--point-only" in OS.get_cmdline_user_args():
			for i in [1,2,0]:
				if i not in b.tapped:tap("ma:"+str(i),1.39);return
		elif not shade:
			if 0 not in b.tapped:drag("ma:0","@",1.82,1.75,Vector2(587,264),Vector2(686,637))
			elif 1 not in b.tapped:tap("ma:1",1.64)
			else:tap("ma:2",1.78)
		elif 0 not in b.tapped:drag("ma:0","@",1.62,1.15,Vector2(668,217),Vector2(700,461))
		elif 1 not in b.tapped:drag("ma:1","@",1.15,1.14,Vector2(911,480),Vector2(928,174))
		elif "--check-air" in OS.get_cmdline_user_args() and once("slide_test"):
			drag("ma:2","@",1.38,.61,Vector2(531,685),Vector2(355,685))
			chain([["save",1.07],["slot:3",1.41],["tab:load",1.25],["slot:3",1.2],["accept",1.12]])
		else:
			var at1=g.bench.air.aim("ma:2")
			if "--check-air" in OS.get_cmdline_user_args() and at1.x>400.:finish(false,"遮光舌丢失了中间位置");return
			drag("ma:2","@",1.51,1.49,at1,Vector2(178,686))
		return
	if k=="valve":
		if "--lab-check" in OS.get_cmdline_user_args():
			if once("open_teaching"):
				lab_before={"bag":b.duplicate(true),"ev":g.s.ev.duplicate(true),"log":g.s.log.duplicate(true)}
				chain([["hint",1.65],["openlab",1.65]])
				return
			if once("closed_teaching"):
				lab_untouched=b==lab_before.bag and g.s.ev==lab_before.ev and g.s.log==lab_before.log
				if not lab_untouched:finish(false,"练习改写了现场");return
		if b.step==0:
			if once("new_example"):tap("rn:demo",2.2)
			elif not b.net.seen:tap("rn:play",2.0)
			elif g.bench.circuit.pulse<0.:tap("rn:begin",1.4)
		elif b.step==1:
			if (not quick or contact) and once("new_rehearsal"):tap("rn:demo",1.8)
			elif once("new_dry"):chain([["port:0",1.2],["rn:test",1.8],["port:2",1.5],["port:1",1.8],["port:3",1.6],["rn:test",1.8]])
			else:tap("rn:test",1.3)
		elif b.step==2:
			if b.net.old==-1:tap("past:0",1.9)
			elif b.net.old!=1:tap("past:1",1.7)
			else:tap("rn:join",1.8)
		elif b.net.why!=1:tap("read:1",2.3)
		else:tap("rn:save",2.)
		return
	if k=="old_valve":
		var test_flow="--flow-check" in OS.get_cmdline_user_args()
		if test_flow and once("watch_rotor"):
			chain([["flow:up",1.58],["flow:down",2.3]])
			return
		if g.bench.is_ready():
			if (test_flow or guided) and once("watch_pin"):
				chain([["flow:down",2.72],["flow:up",2.47]])
			elif test_flow and once("sight_check"):
				chain([["save",1.8],["slot:6",1.33],["tab:load",1.27],["slot:6",1.2],["accept",1.57],["turn_left",1.37],["turn_right",1.38]])
			elif test_flow and once("watch_again"):
				chain([["flow:up",1.28],["flow:down",1.43]])
			else:tap("confirm",3.62 if guided else 2.4)
		elif b.angle<1.:
			var water=g.gauge.supply
			drag("wheel","@",2.8,2.51,water.CP+Vector2.RIGHT*water.PEG,water.CP+Vector2.UP*water.PEG,"arc")
		else:tap("turn_right",1.1)
		return
	if k=="kept":plan_kept(s,b);return
	if k=="gauge" and g.gauge.carrier.active():
		plan_fixture(b.fixture)
		return
	if k=="gauge" and g.gauge.underside.active():plan_shuttle();return
	if k=="gauge" and g.gauge.sidelight.active(b):
		var q=b.graze
		if control_test and q.slot==4 and once("one_foot"):
			var p=locate("shoe:body")
			drag("shoe:body","@",1.92,.92,p,p-Vector2(172.,6.))
		elif q.slot==2 and once("near_miss"):tap("shoe:l",1.55)
		elif q.slot!=8:
			var p=locate("shoe:body")
			drag("shoe:body","@",2.05,1.5,p,p+Vector2(621. if q.slot<3 else 405.,12.))
		elif q.seen==0:tap("shoe:l",2.05)
		elif q.seen==1 and control_test and once("print_save"):
			chain([["save",1.18],["slot:5",1.27],["tab:load",1.35],["slot:5",1.35],["accept",1.74]])
		elif q.seen!=3:tap("shoe:r" if q.seen==1 else "shoe:l",2.05)
		else:tap("g_detail",2.56)
		return
	if k=="gauge" and g.gauge.fringe.engaged(b):
		var meter=g.gauge.fringe
		var n=meter.specimen(b)
		if meter.oblique(b):
			if age<.12:return
			var v=meter.sight
			var value=v.slot(b)
			if control_test and n==198 and "--sight-trial" in OS.get_cmdline_user_args():
				if once("try_sight"):
					tap("eye:lens",1.29)
					tap("eye:right",1.73)
					return
				if once("save_sight"):
					if value!=-1 or b.curve.pick!=-1:finish(false,"错位读窗误采");return
					chain([["save",1.3],["slot:4",1.3],["tab:load",1.2],["slot:4",1.35],["accept",1.72]])
					return
				if once("eye_resume") and value!=-1:finish(false,"读档丢失视差");return
			if "--point-only" in OS.get_cmdline_user_args():tap("eye:half",2.11)
			else:
				var start_=v.BASE+Vector2(v.STEP*value,25.)
				drag("eye:half","@",1.96 if n==198 else 1.58,1.04,start_,v.BASE+Vector2(.0,24.))
			return
		var i=meter.phase(n)
		if control_test and n==198 and once("read_wrong"):
			chain([["g_lane:1",2.15],["g_read",1.35]])
			return
		if control_test and n==198 and b.curve.pick==1 and once("first_eye"):
			chain([["save",1.2],["slot:5",1.24],["tab:load",1.24],["slot:5",1.32],["accept",1.84]])
			return
		if b.curve.pick!=i:
			if n==198:drag("g_lane:0","g_lane:"+str(i),2.58,1.18)
			else:tap("g_lane:"+str(i),2.79)
		else:tap("g_read",1.65)
		return
	if k=="gauge" and b.step==3 and (g.gauge.fall>.001 or mode_age<.34):return
	if k=="gauge" and g.gauge.busy():
		if g.gauge.unfolding>.15+g.gauge.grip.HOLD and once("liftW"): snap("gauge_lift")
		if g.gauge.unfolding>.67+g.gauge.grip.HOLD and once("openW"):snap("unfurl")
		if g.gauge.closing>.63 and once("closeW"):snap("refold")
		if g.gauge.closing>1.08 and once("stowW"):snap("gauge_stow")
		if g.gauge.closing>1.47 and once("letgoW"):snap("gauge_letgo")
		return
	if k=="slip" and g.slip.local_jobs.on() and g.slip.local_jobs.hold>.0:return
	if k=="reading" and g.bench.reading.ease>.0:return
	if k=="assay" and (g.bench.assay.transition>.0 or g.bench.assay.retreat>.0):return
	if k=="body" and not g.bench.slides.stable():return
	if k=="chair" and not g.bench.cradle.settled(b):return
	if g.bench.is_ready():
		if k=="chair" and once("handbook"):
			chain([["notes",2.2],["back",3.51]])
			return
		tap("confirm",2.0)
		return
	match k:
		"assay":plan_assay(s,b)
		"weigh":
			var bench_=g.slip.rail
			if bench_.busy():return
			match int(b.step):
				0:
					if control_test and once("look_attr"):chain([["rail:why",1.3],["rail:why",4.1]])
					elif (int(b.rail.points)&1)==0:tap("rail:left",1.98)
					elif control_test and once("miss_attr"):tap("rail:copy",1.3)
					elif b.rail.points!=3:tap("rail:right",1.79)
					else:tap("rail:copy",1.84)
				1,4:
					var end_x=734 if b.step==1 and control_test and once("shortpull") else 837
					drag("rail:launch","@",2.35,1.21,Vector2(622,503),Vector2(end_x,504))
				2,5:
					if b.step==2 and control_test and once("halfway"):tap("rail:time:40",1.48)
					elif b.step==5 and control_test and once("extra"):tap("rail:time:240",1.46)
					elif b.step==5 and control_test and once("reuse_run"):tap("rail:replay",1.41)
					else:drag("rail:curve","@",2.82,1.46,Vector2(134,609),Vector2(468 if b.step==2 else 636,624))
				3:
					if control_test and once("rail_backup"):chain([["save",1.14],["slot:6",1.7],["tab:load",1.6],["slot:6",1.4],["accept",1.7]])
					elif control_test and once("miss_dock"):drag("rail:dock","@",1.51,.89,INV,Vector2(996.,354.))
					else:drag("rail:dock","@",2.61,1.39,INV,Vector2(625.,416.))
		"slip":
			if g.slip.local_jobs.on():plan_local(s,b)
			elif b.step==0: drag("slip","@",2.92,1.1,Vector2(549,367),Vector2(534,660))
			else: tap("extract:"+str(g.slip.RIBBONS[s.temp.pending][7]),3.57)
		"gauge":
			match int(b.step):
				0:
					if HandTests.enabled() and once("hf_touch"):tap("hf:001",2.13);return
					if HandTests.enabled() and not s.flags.has("001.touched_001"):finish(false,"未完成双翼触检");return
					if "--tripod" in OS.get_cmdline_user_args() and once("seat_view"):
						tap("cc:open",1.8)
						return
					if (feature or control_test) and once("spring_view"):
						tap("sh:view",1.11)
						return
					if "--seat-trial" in OS.get_cmdline_user_args():
						if once("seat_slip"):
							drag("g_open","@",1.7,.72,Vector2(395.,326.),Vector2(567.,375.))
							return
						if once("seat_drag"):
							report["pad_slip"]=g.gauge.slip_time>0. and not g.gauge.busy() and not b.get("lifting",false) and b.step==0
							if not report.pad_slip:finish(false,"拖蓝窗误开");return
							snap("gauge_slip")
							var from_=g.gauge.HOLSTER+g.gauge.Bed.pad(-1.)
							drag("g_open","@",2.,1.06,from_,from_+Vector2(246.,31.))
							return
					if feature or control_test:drag("g_open","@",2.,1.06,Vector2(588.,326.),Vector2(787.,369.))
					else:tap("g_open",2.)
				1,3: drag("g_handle","@",1.36,1.08,INV,Vector2(g.gauge.shown_x,555.))
				2:
					if b.n!=0:
						var loupe=branch_combo=="11"
						var lens=g.gauge.view_center(loupe)
						drag("g_amplify" if loupe else "g_window","@",1.37,1.1,lens+Vector2((27 if loupe else 12)*b.n,0),lens)
					else:
						if once("datum_set"): snap("optical_zero")
						tap("g_contact",1.68)
				4,5:
					if b.detail!="": tap("g_detail",2.4);return
					if b.step==4 and not b.curve.ref:
						if control_test and once("wrong_radius"):
							tap("g_contact",2.14)
							return
						if g.gauge.flash>0.:return
						drag("g_handle","@",2.26,1.36,INV,Vector2(598.,521.))
						return
					if g.gauge.settle>0.:return
					if b.step==4 and once("oldmarks"): tap("g_detail",2.);return
					if b.step==4 and control_test and once("support_error"): drag("g_handle","@",1.75,1.35,INV,Vector2(484.,521.));return
					if b.step==4 and control_test and g.gauge.flash>.05 and once("support_photo"): snap("support_rejected");return
					if b.step==4 and (control_test or guided) and once("datumwrong"): drag("g_handle","@",1.75,1.35,INV,Vector2(273.,521.));return
					if g.gauge.settle>0. or g.gauge.fall>.01 or absf(g.gauge.shown_x-b.gx)>3.:return
					drag("g_handle","@",1.74,1.32,INV,Vector2(940.,521.))
		"bag":
			if g.bench.packet.on():
				if g.bench.packet.opened>=.0: return
				if control_test and once("seal_warn"):
					drag("packet:1","@",1.62,.79,Vector2(582,288),Vector2(582,167))
				elif b.track.size()!=3:
					drag("low_light","@",2.35,2.51,Vector2(69,412),Vector2(1104,412))
				else:
					drag("packet:1","@",2.04,.87,Vector2(582,288),Vector2(582,167))
				return
			if g.bench.specimens.settling>0.: return
			if b.step in [1,2,3]:
				if control_test and b.step==2 and once("refold"): tap("refold",1.3);return
				var v=locate("crease")
				if v==INV: return
				drag("crease","@",1.68 if b.step<3 else 3.4,1.13,v,v+Vector2(278. if b.step==1 else -278.,0.))
				return
			if b.step==4: tap("unfold",3.13); return
			for part in [[0,"keys"],[1,"parkcard"],[2,"oldpen"],[4,"coat"]]:
				if feature and "--pockets" not in OS.get_cmdline_user_args() and part[0]!=4 and not (part[0]==2 and "--nib" in OS.get_cmdline_user_args()):continue
				if not s.ev.has(part[1]): tap("pick:"+str(part[0]),1.53); return
			tap("pick:3",1.85)
		"chair","body":plan_cold(b)
		"reading":plan_citations(s,b)
		"dental":
			if b.step==0:
				if control_test and once("other_side"): tap("tooth:17",2.54); return
				tap("tooth:27",3.68)
				return
			if b.step==1:
				if b.has("etched"):
					plan_etch(b)
					return
				if 0 not in b.tapped: drag("enamel","wear:0",2.,1.52,Vector2(868,498)); return
				if 1 not in b.tapped: tap("wear:1",3.96); return
				tap("set_dental",4.13)
				return
			plan_seals(b)
		_: finish(false,"未处理的操作台 "+k)



func plan_post(_s,b,t):
	if t.stage==1:
		tap("interpret:"+str(int(b.doc.correct)),5.2)
		return
	if t.stage==2:
		tap("mailpass",2.62)
		return
	if g.postal.solved(t):
		tap("readpost",2.22)
		return
	if t.has("suntrace25"):
		for k in 3:
			if not t.v[k]:
				tap("beam25:"+str(k),2.42)
				return
		drag("minute25:4","minute25:10",2.84,1.71)
		return
	if t.has("cloth25"):
		for i in g.postal.loom().expected(b.doc):
			if i in t.v:continue
			if t.cloth25=="a":drag("fabric:"+str(i),"fabric:"+str(i+4),2.36,1.22)
			else:tap("source25:"+str(i),3.26)
			return
		return
	match t.method:
		"tone":
			for i in range(3):
				if t.data[i]!=t.v[i]:
					drag("pitch:"+str(i),"@",1.28,.87,Vector2(178+t.v[i]*39.25,347+i*176),Vector2(178.+t.data[i]*39.25,347+i*176))
					return
		"strip":
			for i in range(5):
				if t.v[i]!=i:
					drag("slice:"+str(t.v.find(i)),"slice:"+str(i),1.12,.83)
					return
		"veil":
			for i in range(3):
				if t.v[i]!=0: tap("rotate:"+str(i),1.45);return
		"press":
			tap("pad:"+str(g.postal.press_solution(t.v)[0]),1.15)


func plan_citations(s,b):
	var d=g.bench.reading
	var v=d.entry()
	if b.step<2 and d.prism.active(b):
		if b.rdg.key=="058.bolt" and b.step==0:
			var spring=d.prism.freezer().state(b)
			if spring[1] & (1<<spring[0]):
				tap("rc:jam" if spring[0]==0 else "rc:good",1.7)
				return
		if control_test and once("prism25_example"):
			chain([["rc:example",3.8],["rc:example",1.1]])
			return
		tap("rc:"+d.current(),1.78)
		return
	if control_test and once("instruct_"+v.way):
		chain([["rc:info",1.1],["rc:info",3.1]])
		return
	if b.step<2:
		var part=d.current()
		var pos=locate("rc:"+part)
		if pos==INV:return
		var delta=d.MOVE[part][0]
		if control_test and once("short_"+part):
			drag("rc:"+part,"@",1.1,.72,pos,pos+delta*.37)
			return
		drag("rc:"+part,"@",1.8,1.3,pos,pos+delta,"unseal" if part=="turnring" else "line")
		return
	if b.rdg.view:tap("rc:item",1.68);return
	if d.survey.required(b):
		var row=d.survey.CASES[b.rdg.key]
		var count=b.rdg.trace.size()
		if count==2:tap("rc:item",3.4);return
		if control_test and once("tracebad_"+b.rdg.key):
			tap("rc:locus"+str(row.path[1]),1.42)
			return
		var dest="rc:locus"+str(row.path[count])
		var place=locate(dest)
		if place==INV:return
		var start=locate("rc:locus"+str(row.path[0])) if count else d.survey.panel(b.rdg).position+Vector2(32.,146.)
		if b.rdg.key=="R090.rlslope":start=d.survey.from_world(b.rdg,d.survey.GUARD)
		if b.rdg.key in ["090a.loop","090a.school"]:
			start=d.survey.from_world(b.rdg,Vector2(252.,d.survey.to_world(b.rdg,place).y))
		var source_=g.at(start)
		if not source_.begins_with("rc:"):tap(dest,2.48);return
		drag(source_,dest,2.64,1.98,start,place,"line")
		return
	var quote=int(v.need[b.rdg.quoted.size()])
	if control_test:
		if once("view_"+v.way):
			chain([["rc:item",1.74],["rc:item",1.38]])
			return
		if once("badmark_"+v.way):tap("rc:q"+str((quote+1)%v.anchors.size()),2.23);return
		if b.step==3:
			if once("slot_clip_"+v.way):
				chain([["save",1.12],["slot:6",1.12],["tab:load",1.1],["slot:6",1.4],["accept",1.47]])
				return
			if once("clip_again_"+v.way):tap("rc:backclip",1.3);return
	var label="rc:q"+str(quote)
	if b.step==2:drag("rc:clip",label,3.72,1.23,INV,INV,"link")
	else:tap(label,2.24)

func plan_assay(s,b):
	var desk=g.bench.assay
	var q=desk.next_part()
	if control_test and desk.key()=="base" and b.step<12 and b.step%3==0:q="foot"+str(3-int(b.step/3))
	var name2="aq:"+q
	if control_test:
		if once("learn_"+desk.key()):chain([["aq:learn",1.8],["aq:learn",3.71]]);return
		var bait={"popcover":"dye","backleaf":"front","unfinished":"passweld","handover":"blankweld","turnfilms":"slots","proofglass":"repairship2","refute":"proofnone","feed":"stampclaim","clockface":"notdate","signedby":"pretend","terminal":"ownerclaim","foot3":"clouds","foot1":"samefoot","gap3":"zeroonly","shim3":"paintlip","peak":"firsttwo","floor":"falsefloor","hairline":"reach","grazing":"direct","curl":"fold","drawn":"braid","hold":"wearout","rift":"printed","overlap":"inside","scope":"validwinch","redtail":"otherhandle","return":"keepwrench","orient":"backwards","carry":"stale","witness":"signedall","afterwork":"beforework","unseal":"centre","marshal":"single","value":"oldvalue","putative":"alias","maker":"other","fanout":"axle","counter":"nearby","firstparty":"onsite","reply":"double","bridge":"prefix","separate":"merged","docksite":"second","clinic":"same","salmon":"spark","fiducial":"reprint","low":"flat","ribbon":"peel","record":"label","heel":"pin","arcfirst":"straight","amber":"vents","iris":"open","empty":"owner","lip":"shine","path":"laminate","spindle":"report","seal":"face","late":"early","last":"after","span":"precise"}.get(q,"")
		if bait!="" and once("assay_"+bait):tap("aq:"+bait,1.85);return
		if q in ["returnsite","uncatch","mm2","repeatline3"] and once(q+"_decoy"):
			tap("aq:"+{"returnsite":"different","uncatch":"retained","mm2":"mm3","repeatline3":"repeatline4"}[q],1.72)
			return
		if q in ["uncatch","gapAgain","mm2","repeatline3"] and once(q+"_reopen"):
			HandTests.persist(self,6)
			return
		if q=="shimAgain" and once("tilted_return"):
			var a=locate(name2)
			drag(name2,"@",1.22,.94,a,a+desk.delta_for(q)+Vector2(0.,51.))
			return
		if q=="shim3" and once("tilted"):
			var a=locate(name2)
			drag(name2,"@",1.28,.96,a,a+desk.delta_for(q)+Vector2(0.,-64.))
			return
		if q=="gap3" and once("nogap"):
			var a=locate(name2)
			drag(name2,"@",1.22,.87,a,a+desk.delta_for(q)*.53)
			return
		if q in ["arcfirst","arcsecond"] and once(q+"_skip"):
			var a=locate(name2)
			if q=="arcfirst":drag(name2,"@",1.22,1.34,a,a+desk.delta_for(q),"airborne")
			else:drag(name2,"@",1.61,1.08,a,a+desk.delta_for(q)*.52)
			return
		if q in ["mark1","arcsecond","maker","clinic","gap3","peak","carry","proofglass","signedby"] and once(q+"_cut_save"):
			chain([["save",1.12],["slot:6",1.12],["tab:load",1.1],["slot:6",1.4],["accept",1.47]])
			return
	if q.begins_with("mark"):
		var ix=int(q.right(1))
		if control_test and b.step==1:ix=2
		if control_test and b.step==2:ix=0
		drag("aq:loupe","@",1.74,.96,INV,desk.PHOTOCENTER[ix])
	elif desk.SLIDES.has(q):
		var p=locate(name2)
		drag(name2,"@",2.84 if q in desk.RIDES else 1.98,2.11 if q in desk.RIDES else 1.26,p,p+desk.delta_for(q),"ride" if q in desk.RIDES else ("unseal" if q=="unseal" else "line"))
	else:tap(name2,2.4)



func plan_dual_sheet(t,b):
	var f=g.cases.folios
	var r=t.ruling
	if r.ready:
		if control_test and once("signed_save"):
			chain([["save",1.03],["slot:6",1.1],["tab:load",1.16],["slot:6",1.35],["accept",1.63]])
			return
		var p=locate("handoff")
		if control_test and once("nib_again"):tap("revise",1.3);return
		if control_test and once("nib_stays"):drag("handoff","@",1.46,.86,p,p+Vector2(93.,0.));return
		drag("handoff","@",3.2,1.51,p,p+Vector2(263.,0.))
		return
	if once("why_dual"):chain([["foliohelp",2.32],["foliohelp",4.86]]);return
	if t.selected>=0:
		var k=t.selected
		var arm=f.ASSOCIATED[k][0]
		if r.source!=arm:
			if control_test and k==0 and once("bad_cite"):chain([["cite:2",1.41],["group:0",1.47]])
			else:tap("cite:"+str(arm),1.75)
			return
		var dest="group:"+str(int(b.items[k][1]))
		if control_test and k==3 and once("bad_note"):dest="group:0"
		drag("cite:"+str(arm),dest,3.16,1.02)
		return
	for k in t.order:
		if t.slots[k]!=-1:continue
		var key="item:"+str(k)
		if k in [1,4]:
			drag(key,"cite:"+str(int(f.ASSOCIATED[k][0])),2.29,1.19)
		else:tap(key,1.77)
		return
	tap("submit",3.7)

func plan_assay_merge(t):
	var m=g.device.reader
	if m.timer>.0:return
	var a=t.reader
	if t.stage==0:
		if once("read_merge"):chain([["helpread",2.5],["helpread",4.8]]);return
		if a.review>=0:
			var n=a.review
			if control_test and n==1 and once("merge_leave"):tap("leave",2.);return
			if control_test and n==0 and once("merge_slot"):
				chain([["save",1.12],["slot:6",1.12],["tab:load",1.1],["slot:6",1.4],["accept",1.47]])
				return
			if control_test and n==2 and once("merge_wrong"):tap("param:2:0",1.8);return
			tap("param:%d:%d"%[n,g.device.KEYS["merge"][0][n]],3.36)
			return
		if control_test and once("seat_wrong"):drag("src:0","dock:0",1.91,.95);return
		for i in [1,2,0]:
			if a.seats[i]<0:
				if control_test and i==0:chain([["src:1",1.9],["dock:0",1.4]])
				else:drag("src:"+str(m.JOBS[i]),"dock:"+str(i),2.14,1.25)
				return
			if t.v[i]<0:tap("dock:"+str(i),1.72);return
		tap("devnext",3.2)
		return
	if once("read_duplex"):chain([["helpread",2.4],["helpread",5.1]]);return
	for i in [1,0]:
		var id="pull:"+str(i)
		if not a.used[i]:
			var p=locate(id)
			if control_test and once("short_pull"):
				drag(id,"@",1.8,.79,p,p+Vector2(0.,34.))
				return
			drag(id,"@",2.65,1.18,p,p+Vector2(0.,117.))
			return
		if control_test and i==1 and once("merge_slot2"):
			chain([["save",1.12],["slot:6",1.12],["tab:load",1.1],["slot:6",1.4],["accept",1.47]])
			return
	if t.v[2]==-1:
		if control_test and once("drum_wrong"):tap("param:2:0",2.3);return
		if control_test and once("duplex_where"):tap("ev:4",1.7);return
	if t.v[2]==0 and t.memo=="" and 700 in t.v and once("bad_value"):tap("devnext",1.96);return
	for i in 2:
		if t.v[i]!=20:
			var id="drum:"+str(i)
			var p=locate(id)
			drag(id,"@",2.14,1.13,p,p+Vector2(0.,-51.))
			return
	if t.v[2]!=1:
		if control_test and not marks.has("interval_error") and t.memo=="" and t.v[2]==0:
			marks["interval_error"]=true
			tap("devnext",1.85)
		else:tap("param:2:1",3.34)
		return
	tap("devnext",3.12)

func plan_device(_s,b,t):
	if b.id=="merge":plan_assay_merge(t);return
	var expected=g.device.KEYS[b.id][int(t.stage)]
	if b.id=="zero":
		if not t.stage:
			if not (t.audit25.seen&1):tap("zdigit:4",2.18);return
			if not (t.audit25.seen&2):tap("zgap:1",2.36);return
			for i in 4:
				if t.v[i]==expected[i]:continue
				if t.slot!=i:tap("zread:"+str(i),2.03)
				else:drag("zread:"+str(i),"zput:"+str(expected[i]),2.36,1.17)
				return
		elif t.v[0]!=1:tap("ztwin:1",2.61);return
		elif t.v[1]!=2:tap("zproof:2",2.94);return
		tap("devnext",2.63)
		return
	if b.id=="vote":
		if t.stage==0 and t.v!=expected:
			drag("leaf25:1","put25:1",2.16,1.19)
			return
		if t.stage:
			for i in 5:
				if t.v[i]==expected[i]:continue
				if t.slot!=i:tap("leaf25:"+str(i),2.52)
				else:tap("put25:"+str(expected[i]),1.66)
				return
		tap("devnext",2.64)
		return
	if int(t.stage)==0:
		for k in range(1,b.keys.size()):
			var read_key="read_"+b.id+str(k)
			if locate("ev:"+str(k))!=INV and once(read_key): tap("ev:"+str(k),1.65);return
		if b.id=="predict":
			for n in [0,1,2,3]:
				var mask=1<<n
				if (int(t.films)&mask)!=(g.device.clinic.ORIGINAL&mask):
					if n==2:tap("film:2",1.27)
					else:drag("film:"+str(n),"@",1.59,.91,INV,Vector2(338+110*n,468))
					return
	for i in range(expected.size()):
		if expected[i]==t.v[i]: continue
		var tag="param:%d:%d"%[i,expected[i]]
		if locate(tag)!=INV:
			tap(tag,1.8)
			return
		if locate("toggle:"+str(i))!=INV:
			tap("toggle:"+str(i),1.5)
			return
		if locate("slider:"+str(i))!=INV:
			var r=g.device.meter[i]
			var point=Vector2(r[0]+r[1]*inverse_lerp(float(r[2]),float(r[3]),float(expected[i])),locate("slider:"+str(i)).y)
			drag("slider:"+str(i),"@",1.55,.89,INV,point)
			return
		if locate("part:"+str(i))!=INV:
			drag("part:"+str(i),"bucket:"+str(expected[i]),2.1,1.15)
			return
		finish(false,"未找到校验控件 "+b.id+" "+tag)
		return
	tap("devnext",3.1)


func plan_duo(p):
	var key=g.s.chapter+"_"+p.actor
	var k=g.partners
	var w=k.workshop
	match p.step:
		"assign":
			if p.b<0:
				tap("station:"+duo_code[0],4.26)
			elif once("inspectpolicy"+key):
				chain([["assign_info",2.3],["assign_info",5.21]])
			elif p.j<0:
				if duo_code[1]=="a" or duo_code[0]==duo_code[1]: tap("assign_auto",2.66)
				else: tap("station:"+duo_code[1],2.8)
			else: tap("assign_go",2.31)
		"measure":
			var m=w.meter()
			var v=w.task()
			if w.ready():
				tap("accept_record",3.93)
				return
			if control_test and g.s.chapter=="001" and m.index==1 and once("measurebookmark"+key):
				chain([["save",1.32],["slot:"+("2" if p.actor=="b" else "3"),1.37],["tab:load",2.2],["slot:"+("2" if p.actor=="b" else "3"),1.7],["accept",1.9]])
				return
			if w.port.active():
				var mask=w.port.LABELS[w.port.which(m)][5]
				for k2 in 4:
					if (mask^m.get("port",0))&(1<<k2):
						tap("westray:"+str(k2),1.41)
						return
				tap("read_scale",1.69)
				return
			if w.lunch.special() and w.lunch.required(m)!="":
				var part=w.lunch.required(m)
				if control_test and once(key+part):tap("seat:"+w.lunch.TRAPS[part],1.21)
				else:tap("seat:"+part,2.44)
				return
			if v.kind=="sound" and not m.index in m.played: tap("listen",1.73);return
			if m.cursor!=v.aim:
				var vertical=v.kind in w.VERT
				var a=Vector2(617,w.value_to_y(m.cursor)) if vertical else Vector2(w.value_to_x(m.cursor),537)
				var b=Vector2(617,w.value_to_y(v.aim)) if vertical else Vector2(w.value_to_x(v.aim),537)
				drag("ws_slide","@",2.66,1.35,a,b)
			else: tap("read_scale",1.74)
		"note": tap("outgoing",4.4)
		"argue":
			var z=k.pair()
			if control_test and once("duofault"+key):
				tap("joint:"+str((int(z.answer)+1)%3),5.32)
				return
			tap("joint:"+str(int(z.answer)),6.54)
		"act": tap("joint:"+duo_code[2],4.5)


func plan_reconstruction(p):
	var key=g.s.chapter
	var k=g.rehearsals
	var tab=k.table
	var a=k.current()
	match p.step:
		"offer":
			if once("why"+key):
				chain([["scene_detail",4.42],["scene_detail",4.36]])
				return
			if p.proposal<0:
				tap("scene_auto" if model_code[0]=="a" else "scene_path:"+model_code[0],2.4)
				return
			tap("scene_go",2.89)
		"floor":
			if tab.preview: return
			if p.reading:
				if once("lookagain"+key):
					chain([["model_time:1",2.48],["model_time:2",2.5]])
					return
				tap("model_check",2.25)
				return
			if not recovered.has(key):
				var solutions=tab.rules.solve(a.layout,k.facts())
				if solutions.size()!=1: finish(false,"四刻不能唯一确定");return
				recovered[key]=solutions[0]
			var solution=recovered[key]
			var report_data=tab.status()
			if control_test and once("misplaced"+key):
				var rule=k.facts()[0].rule
				var t=int(rule[1])
				var w=int(rule[2])
				if rule[0]=="at":
					tap("model_fact:0",4.86)
					drag("model_actor:"+str(w),"model_socket:"+str((int(solution[t][w])+1)%4),2.17,1.26)
					tap("model_undo",2.7)
					return
			if report_data.filled==6 and control_test and once("modelround"+key):
				chain([["save",2.42],["nextpage",1.34],["slot:9",1.2]])
				if g.files.heads.has(9): tap("accept",1.)
				chain([["tab:load",2.1],["nextpage",1.22],["slot:9",1.49],["accept",1.5]])
				return
			if report_data.good:
				if once("rewind"+key): tap("model_play",2.66)
				else: tap("model_check",2.34)
				return
			if not report_data.issue.is_empty():
				finish(false,report_data.issue)
				return
			var next=0
			while next<4 and -1 not in p.slots[next]: next+=1
			if next!=p.frame:
				tap("model_time:"+str(next),1.58)
				return
			var actor=p.slots[next].find(-1)
			var dest=int(solution[next][actor])
			if next==2 and actor==2:
				tap("model_actor:2",1.17)
				tap("model_socket:"+str(dest),1.51)
			else: drag("model_actor:"+str(actor),"model_socket:"+str(dest),1.8,1.04,INV,INV,"link")
		"claim":
			if control_test and once("refute"+key):
				tap("scene_answer:"+str((int(a.answer)+1)%3),5.31)
				return
			if once("review"+key): tap("scene_review:2",4.35)
			else: tap("scene_answer:"+str(int(a.answer)),4.52)
		"action": tap("scene_answer:"+model_code[1],5.9)


func plan_walk(p):
	var k=g.street
	var ch=p.src
	var b=p.board
	var r=k.craft.rules
	if walk_code.length()<3:
		if p.step=="invite": tap("walk_decline",3.9)
		else: finish(false,"缺少街灯回放参数。")
		return
	match p.step:
		"invite":
			if quick and g.files.heads.has(0) and g.files.heads[0].mode=="street" and once("nightcopy"+ch):
				var src=ProjectSettings.globalize_path(g.files.root)
				for nm in ["profile","slot00"]:
					var suffix="_profile" if nm=="profile" else ""
					if FileAccess.file_exists(src+nm+".json"): DirAccess.copy_absolute(src+nm+".json",src+"entrywalk"+ch+suffix+".json")
			if control_test and once("walkstats"+ch):
				chain([["walk_explain",3.69],["walk_explain",5.18]])
				return
			if p.proposal<0:
				var how=walk_code[0]
				tap("walk_prefer" if how=="a" else ("walk_explore" if how=="b" else "walk_host:"+how),3.1)
				return
			tap("walk_start",2.61)
		"seek":
			if once("walkscan"+ch): tap("scan",1.9);return
			var order=[[0,1,2],[1,0,2],[2,1,0]][p.host]
			for i in order:
				if i not in p.people and i%2==0: tap("spot:talk"+str(i),1.91);return
				if i not in p.objects: tap("spot:item"+str(i),1.86);return
				if i not in p.people: tap("spot:talk"+str(i),2.13);return
				if i not in p.extras and not walk_code.ends_with("n"): tap("spot:extra"+str(i),1.94);return
			tap("spot:bench1",2.76)
		"inspect":
			if p.tested: tap("work_check",2.4)
			elif p.practice==0: drag("study_item","study:0",3.52,1.26)
			else: tap("study:1",1.75)
		"bench":
			var omitted=int(walk_code[1])
			var slots=[]
			for i in range(3):
				if i!=omitted: slots.append(i)
			if b.slots[0]!=slots[0]: drag("piece:"+str(slots[0]),"socket:0",4.11,1.34);return
			if b.slots[1]!=slots[1]: drag("piece:"+str(slots[1]),"socket:1",2.26,1.3);return
			if k.craft.playback>=0.: return
			if b.v in [2,4] and once("testobject"+ch): tap("listen",2.85);return
			if b.v==8 and once("crank"+ch):
				var pivot=k.craft.pivot8()
				drag("crank","@",2.1,1.36,pivot-Vector2(0,67),pivot+Vector2(67,0))
				return
			if b.v==8 and control_test and once("wrong_key"+ch):
				tap("spin:"+str((b.target[0]+1)%4)+":1",1.73)
				return
			if b.v==8 and control_test and once("listen_key"+ch):
				tap("pitch:0",1.65)
				return
			if b.v==7 and control_test and once("reject_handle"+ch):
				drag("kiln","@",2.58,1.24,Vector2(940,532),Vector2(940,641))
				return
			if b.v==6 and control_test and once("rope_distance"+ch):
				drag("strand:0","strand:3",1.9,1.07)
				return
			if b.v==5 and once("scoop_left"+ch):
				drag("scoop:1","scoop:0",2.43,1.12)
				return
			if b.v==5 and control_test and once("scoop_back"+ch):
				drag("scoop:0","scoop:1",1.64,1.01)
				return
			if b.v==4 and once("pull_ramp"+ch):
				var near1=k.craft.rail_end(b,0)-Vector2(26,0)
				drag("rocker:0","@",2.3,1.03,near1,near1+Vector2(0,43))
				return
			if b.v==3 and once("draw_down"+ch):
				var p1=k.craft.piston_at(b,0)
				drag("plunger:0","@",2.2,1.1,p1,p1+Vector2(0,54))
				return
			if control_test and b.v==2 and once("test_ring"):
				var c1=k.craft.hub(0)
				drag("rim:0","@",1.93,1.15,c1+Vector2(0,-140),c1+Vector2(140,0))
				return
			if control_test and b.v!=8 and once("tryhandle"+ch):
				chain([["spin:0:1",2.8],["work_undo",1.6]])
				return
			if control_test and not b.history.is_empty() and once("walksave"+ch):
				chain([["save",2.2],["slot:4",1.7]])
				if g.files.heads.has(4): tap("accept",1.4)
				chain([["tab:load",2.24],["slot:4",1.55],["accept",1.55]])
				return
			if r.solved(b):
				if b.v==7:
					drag("kiln","@",3.46,1.23,Vector2(940,532),Vector2(940,641))
				elif b.v==2 and once("hear"+ch): tap("listen",2.)
				else: tap("work_commit",3.63)
				return
			if b.v==4 and r.matches(b): tap("listen",1.91);return
			var step1=r.advice(b)
			if step1.is_empty(): finish(false,"试摆无解。");return
			if b.v==6:
				var part=step1[0]
				if b.state[part]==3:drag("strand:"+str(part+1),"strand:"+str(part),1.66,1.29)
				else:drag("strand:"+str(part),"strand:"+str(part+1),1.66,1.29)
				return
			if b.v==5:
				var kk=step1[0]
				var wing="scoop:0" if kk%2==0 else "scoop:2"
				drag("scoop:1" if kk<2 else wing,wing if kk<2 else "scoop:1",1.19,1.12)
				return
			tap("spin:"+str(step1[0])+":"+str(step1[1]),.91 if b.v==8 else 1.36)
		"resolve": tap("walk_reply:"+walk_code[2],5.64)
		"return":
			if control_test and once("walkreview"+ch):
				chain([["menu",1.68],["tree",1.31],["barview",3.1],["barview",4.1],["back",3.62],["resume",1.23]])
				return
			if p.board.v==8 and once("hearnotes"+ch):
				tap("spot:tune1",1.17)
				return
			if p.board.v==8 and g.s.temp.get("pending","")=="tune1": return
			if p.board.v==8 and g.street.craft.playback>=0.:
				if g.street.craft.index==4:snap("organ_recall")
				return
			tap("spot:door2",3.71)


func audit_depth(a,label):
	# Isolated only in explicit motion test. Use the normal keyboard path to
	# traverse the full walking plane before the usual mouse investigation.
	var mark=label+"_pilot"+str(a.pilot)
	if g.environs.low():return false
	for k in [KEY_W,KEY_S,KEY_W]:
		var suffix="_near" if k==KEY_S else "_far" if not marks.has(mark+"_near") else "_again"
		var tag=mark+suffix
		if marks.has(tag):continue
		if k==KEY_S and a.depth<.99 or k==KEY_W and suffix=="_again" and a.depth>.01:
			finish(false,"纵深移动未到达站位 "+tag)
			return true
		for on in [true,false]:
			var ev=InputEventKey.new()
			ev.keycode=k
			ev.pressed=on
			injected=true
			g.get_viewport().push_input(ev,true)
			injected=false
		event_note("key",{"id":"W" if k==KEY_W else "S","from_depth":a.depth,"pilot":a.pilot})
		marks[tag]=true
		press_count+=1
		age=.0
		stalls=.0
		return true
	return false

func plan_grounds(a):
	if annex_code.length()!=3 or annex_code[a.id-1] not in ["0","1"]: return false
	var label="annex"+str(a.id)
	if a.inside:
		tap("spot:e_keepsake" if a.choice==-1 else "leave",1.71)
		return true
	if a.choice!=-1:
		if a.pilot!=0: tap("a_swap",1.1);return true
		return false
	if check_pivots and audit_depth(a,label):return true
	if once(label+"show"):
		tap("scan",1.33)
		return true
	var c=g.environs.cur()
	if not a.egg and a.id==1:
		tap("spot:e_egg",1.34)
		return true
	if control_test and a.seen.is_empty() and once(label+"wrong"):
		var i=0 if c.rooms[0].agent==1 else 2
		tap("spot:e_obs"+str(i),1.11)
		return true
	for i in 3:
		if i in a.seen: continue
		if c.rooms[i].agent!=a.pilot:
			tap("a_swap",1.12)
			return true
		tap("spot:e_obs"+str(i),1.37)
		return true
	if not a.egg:
		if locate("spot:e_egg")==INV:
			if a.id==2: tap("a_nudge_r",1.07)
			else: tap("a_goto:"+str(c.egg.room),1.14)
			return true
		tap("spot:e_egg",1.31)
		return true
	tap("spot:e_door" if a.linked else "a_join",1.61)
	return true

func plan_nook(a):
	var tag="door"+str(a.id)
	if a.stage=="join":
		var order=["12","02","01"] if a.id!=2 else ["01","12","02"]
		for k in order:
			if k in a.pairs: continue
			if not control_test and not g.environs.cur().links[k].good: continue
			drag("a_item:"+k[0],"a_item:"+k[1],2.72,1.09,INV,INV,"link")
			return
		tap("a_back",1.6)
	elif a.stage=="inspect":
		if a.test.size()<2:
			if a.id!=1 and not a.east and 0 in a.test:
				drag("a_flip","@",1.74,.86,Vector2(542,394),Vector2(780,398))
			else: tap("a_touch:"+str(a.test.size()),1.69)
		else: tap("a_record",2.1)
	elif a.stage=="door":
		if control_test and once(tag+"slot"):
			chain([["save",1.1],["slot:"+str(2+a.id),1.63],["tab:load",1.41],["slot:"+str(2+a.id),1.3],["accept",1.9]])
			return
		if a.id==1:
			if not a.test.has(0): tap("a_touch:0",1.76)
			else: drag("a_touch:1","@",1.71,.99,Vector2(585,475),Vector2(584,348))
		elif a.id==2:
			if not a.east: tap("a_reverse",1.6)
			elif not g.environs.desk.ready(): drag("a_rotate","@",1.33,1.15,Vector2(591,402),Vector2(813,402))
			else: tap("a_open",1.23)
		else:
			match a.step:
				0: tap("a_act:prop",1.91)
				1: drag("a_act:carry","@",1.21,1.51,Vector2(302,377),Vector2(834,378))
				2:
					if control_test and once(tag+"drop"): tap("a_act:release",1.46)
					else: tap("a_act:receive",1.58)
				3: tap("a_act:release",1.59)
	elif a.stage=="decide": tap("a_choose:"+annex_code[a.id-1],3.36)


func museum_view():
	var m=g.museum
	if m.practice.running:return "gauge_school_"+("guide" if m.practice.notes else m.practice.state()+str(m.practice.material))
	var w=m.watch
	if w.running:
		if w.zoomed:return "original_stamp"
		if w.reel:return "watch_reel"
		return "watch_"+w.mode+"_"+str(w.pos)+"_"+str(w.option)+"_"+str(w.reading)
	var id="museum_%d_%d_%d"%[m.category,m.idx,m.gesture]+("_star" if m.marked_only else "")
	if m.zoom:id+="_zoom"
	if m.question:id+="_ask"+str(m.answer)
	elif m.target>=0:id+="_at"+str(m.target)
	if g.vocals.preview!="":id+="_heard"
	if m.section!=0:id+="_other"
	return id
func test_practice(p):
	if not p.steady():return
	var expected=["folded","lift","zero","lift","two","shade","lift","broken","broken","lift","two","two","two","folded"]
	var n=0
	while marks.has("practice"+str(n)):n+=1
	if n>=expected.size() or p.state()!=expected[n]:
		finish(false,"弧背练习状态不符 "+str(n)+" "+p.state());return
	once("practice"+str(n))
	snap("trial_"+str(n)+"_"+p.state())
	match n:
		0:drag("ga_grip","@",2.4,1.16,Vector2(879,321),Vector2(900,448))
		1:drag("ga_grip","@",1.78,.72,Vector2(594,262),Vector2(597,412))
		2:tap("ga_chip:1",2.68)
		3,6,9:tap("ga_latch",1.54)
		4:drag("ga_light","@",2.32,1.22,Vector2(213,103),Vector2(957,104))
		5:tap("ga_chip:2",3.1)
		7:drag("ga_light","@",2.66,1.23,Vector2(964,101),Vector2(230,95))
		8:tap("ga_chip:1",3.1)
		10:tap("ga_notes",1.53)
		11:tap("ga_resume",7.42)
		12:tap("ga_stow",2.29)
		13:
			if p.saw.size()!=4:finish(false,"漏验遮光或断边");return
			report["gauge_practice"]=p.saw.duplicate()
			tap("ga_exit",2.12)

func plan_library():
	var m=g.museum
	if m.practice.running:test_practice(m.practice);return
	var w=m.watch
	if w.running:
		if w.mode=="done":
			if visit==0 and not museum_solo:
				visit=1
				tap("mw_again",3.1)
			else:
				visit=2
				tap("mw_return",3.62)
			return
		if w.mode=="desk":
			if once("review_time"):
				chain([["mw_old",1.71],["mw_return",3.4]])
			elif once("error_time") and not museum_solo:
				chain([["mw_inc",1.5],["mw_ok",1.44]])
			elif w.reading!=22 and once("drag_time"+str(visit)):
				var from=Vector2(w.EDGE_R*.91,0.)
				drag("mw_ring","mw_ring",1.5,.96,w.HUB+from,w.HUB+from.rotated(-TAU*(22-w.reading)/60.))
			elif w.reading!=22: tap("mw_inc" if w.reading<22 else "mw_dec",.52)
			else: tap("mw_ok",1.34)
		elif w.mode=="ask":tap("mw_"+str(visit),3.84)
		else:
			if not quick and (w.seen<w.quote.length() or g.vocals.sample.playing):return
			if quick and contact and w.seen<w.quote.length():return
			if w.mode=="hold" and w.pos==2 and once("watch_hist") and not museum_solo:
				chain([["mw_reel",2.22],["mw_first",3.14],["mw_last",2.68],["mw_return",2.73]])
				return
			tap("mw_next",clampf(1.43+.105*w.quote.length(),2.91,6.3))
		return
	if visit==2:
		var count=g.cabinet.memo.bonus
		if "watch0" not in count or (not museum_solo and "watch1" not in count):finish(false,"未留两种副盘结果"); return
		if not museum_solo and ("watchful" not in g.files.profile.ach or "four" not in g.files.profile.ach):finish(false,"观察或副盘未通过"); return
		if once("stamp") and not museum_solo:
			chain([["mi_cat:5",2.1],["mi_pick:1",2.7]])
		else:tap("back",2.52)
		return
	if museum_solo:
		tap("mi_watch",3.64);return
	if once("portrait"):
		chain([["mi_star",3.02],["mi_section:1",1.11],["mi_pose",2.31],["mi_pose",1.32],["mi_only",1.34],["mi_all",1.73],["mi_cat:1",2.73]])
		return
	if m.category==1:
		if not m.record.get("got",false):
			finish(false,"首章见闻遗漏 "+str(m.record));return
		var k=m.idx
		var id=m.record.id
		if m.question:
			if m.answer<0 and k==7 and once("retry_quiz"):tap("mi_answer:"+str(1-int(m.record.page.test.good)),2.41)
			elif m.answer!=m.record.page.test.good:tap("mi_answer:"+str(int(m.record.page.test.good)),3.28)
			else:tap("mi_review",3.5)
			return
		if k==7 and once("gauge_school"):
			tap("mi_gauge",1.91)
			return
		if once("quiz"+id):
			chain([["mi_zoom",2.62],["mi_detail:0",1.42],["mi_detail:1",2.89],["mi_quiz",3.22]])
			return
		if m.zoom: tap("mi_end",1.54);return
		if not g.cabinet.memo.tests.has(id): finish(false,"见闻不通过 "+id);return
		if k==7: tap("nextpage",1.11)
		elif k>=8 and (k+1>=m.list.size() or not m.list[k+1].got or not m.list[k+1].page.has("test")): tap("mi_cat:2",1.71)
		else: tap("mi_pick:"+str(k+1),1.1)
		return
	if once("relics"):
		if m.got[2]>0:chain([["mi_zoom",2.8],["mi_end",2.3]])
		chain([["mi_cat:3",2.75],["mi_zoom",2.68],["mi_end",2.43],["mi_cat:4",2.19]])
		return
	if once("listen_in"):
		if m.got[4]>0: chain([["mi_play",2.17],["mi_who",7.48],["mi_all",1.71]])
		chain([["mi_cat:5",1.82],["mi_cat:0",2.4]])
		return
	if once("measure_both"):
		var j=m.list.map(func(a): return a.id).find("j")
		if j>=0 and j<8:tap("mi_pick:"+str(j),1.45)
		tap("mi_watch",3.1)

func reed_step(t):
	var v=t.reed
	var rack=g.imprint.rack
	if v.phase=="find":
		if v.opened<0:
			if control_test and once("test_nonwitness"):tap("reed:5",1.9);return
			var n=0 if not 0 in v.known else 6
			drag("reed:"+str(n),"@",2.2,.78,INV,Vector2(264,427))
		elif rack.travel>.98:
			if not v.visible:drag("tongue","@",1.64,.8,Vector2(813.,506.),Vector2(813.,641.))
			elif control_test and once("try_dry"):tap("classify:1",1.68)
			elif control_test and once("keeper_copy"):
				chain([["save",1.14],["slot:5",1.7],["tab:load",1.6],["slot:5",1.4],["accept",1.7]])
			else:tap("classify:"+str(int(v.opened==6)),2.)
	elif v.phase=="tally":
		if control_test and once("tally_wrong"):tap("submit",1.61);return
		if control_test and once("dry_note"):chain([["symbol:1",.8],["reed:4",1.2],["symbol:0",.9]]);return
		for n in [2,1,5]:
			if t.marks[n]!=1:tap("reed:"+str(n),1.69);return
		tap("submit",2.46)
	elif v.phase=="carry":
		if rack.flight>=0:return
		if control_test and once("wet_seat"):drag("reed:6","@",1.95,.83,INV,Vector2(223.,647.));return
		drag("reed:0" if not 0 in v.loans else "reed:3","@",1.84,.82,INV,Vector2(148 if not 0 in v.loans else 284,640))
	elif rack.flight<0:tap("submit",2.14)

func plan_transfer(s,b,t):
	var q=t.transfer
	if s.mode=="dial":
		match q.phase:
			0:
				if control_test and once("wrongbox"):tap("box:1",2.48)
				else:tap("box:0",3.2)
			1:
				if control_test and once("not_yellow"):drag("base","@",1.43,.97,INV,Vector2(704.,592.))
				else:drag("base","@",2.6,1.33,INV,Vector2(1122.,554.))
			_:
				if control_test and once("double_count"):tap("submit",2.6)
				elif t.n!=int(b.answer):drag("reel","@",2.67,1.55,Vector2(540,652),Vector2(540,652.+12.*(t.n-b.answer)))
				else:tap("submit",2.41)
	else:
		match q.phase:
			0:
				var code=0 if (q.marks&1)==0 else 1
				tap("band:"+str(code),2.82)
			1:
				if control_test and once("confused"):drag("imprint:"+str(1-q.open),"@",2.31,1.17,INV,Vector2(517,402))
				elif control_test and q.marks!=0 and once("test_stamp"):chain([["save",1.14],["slot:6",1.7],["tab:load",1.6],["slot:6",1.4],["accept",1.7]])
				else:drag("imprint:"+str(q.open),"@",3.28,1.54,INV,Vector2(514,409))
			2:
				for i in t.order:
					if t.slots[i]!=-1:continue
					var which=int(b.items[i][1])
					if control_test and once("switch_stamp"):which=1-which
					drag("stampdie:"+str(which),"folio:"+str(i),1.85,.91)
					return
				tap("submit",2.62)

# Accessibility regression uses only viewport key or joypad events within these desks.
var response_input=""
var intents=[]
func response_plan(id,delay):
	if not g.stage.response.present():return false
	if response_input!="":
		if age<.28:return true
		var key=g.flow.active().id
		var accept=g.keyboard and id==g.focus_id
		var last=input_desk
		input_desk=response_input
		desk_button(accept,id)
		input_desk=last
		if accept:intents.append([key,id])
		return true
	if "--answer-cancel" in OS.get_cmdline_user_args() and once("cancel_in_air"):
		drag("answer_loop","@",.57,.64,INV,Vector2(812.,238.))
		return true
	if guided and id!="route:3" and "--direct-tap" not in OS.get_cmdline_user_args():
		drag("answer_loop",id,delay*.82,1.03,INV,INV,"link")
		return true
	return false
var input_desk=""
var trace_buttons
var desk_count=0
var study_input=false
var study_orders={}
var study_bad=[]
func verify_study_buttons():
	# Counting navigation events confounds a short focus path with skipped
	# input. Check each transition against the per-tool route and its receipt.
	var catalog=preload("res://game/study.gd")
	var walk=preload("res://game/study_checks.gd").WALK
	report["confirmed_study"]=study_orders
	if study_orders.is_empty():return false
	for unit in study_orders:
		if study_orders[unit]!=walk[unit]:return false
		var flag=catalog.CODES[unit]+".study_"+unit
		if g.s.get("flags",{}).get(flag,false)!=true:return false
		if catalog.ACH[unit] not in g.files.profile.ach:return false
	for row in full:
		if "_study_" in row.get("screen","") and str(row.get("id","")).begins_with("study:") and row.get("kind","")!=input_desk:return false
	return study_bad.is_empty()
func desk_button(accept,wanted,on_approach=false):
	if study_input and accept and g.cases.study.active():
		var unit=g.cases.study.key
		if not study_orders.has(unit):study_orders[unit]=[]
		if g.focus_id!=wanted or not g.keyboard or study_orders[unit].size()!=g.s.temp.study.turns.size():
			study_bad.append(wanted)
		study_orders[unit].append(wanted.trim_prefix("study:"))
	if not on_approach and not g.hots.any(func(h):return h[0]==wanted):
		finish(false,"缺失的界面焦点 "+wanted)
		return
	for on in [true,false]:
		var ev
		if input_desk=="pad":
			ev=InputEventJoypadButton.new()
			ev.button_index=JOY_BUTTON_A if accept else JOY_BUTTON_DPAD_DOWN
		else:
			ev=InputEventKey.new()
			ev.keycode=KEY_ENTER if accept else KEY_TAB
		ev.pressed=on
		injected=true
		g.get_viewport().push_input(ev,true)
		injected=false
	event_note(input_desk,{"id":wanted,"accept":accept,"focus":g.focus_id})
	press_count+=1
	desk_count+=1
	if accept:stalls=0.
	if desk_count>500:finish(false,"焦点循环 "+wanted)
	age=.0

var scope_device=""
var field_events=0
var field_audit={}

func record_field(b):
	var k=b.scope.kind
	if field_audit.has(k):return
	var record={"chapter":"001","id":k}
	g.optics.Print.attach(g.s,record)
	if not record.has("field_print") or not g.optics.Print.valid_entry(k,record):
		finish(false,"缺少本次检视的工作副本 "+k)
		return
	field_audit[k]=record.field_print

func scope_buttons(b):
	var v=b.scope
	var k=v.kind
	if age<.16:return true
	if k=="homebook" and v.open and g.optics.shutter<.995:return true
	var want=""
	if b.step==2:
		record_field(b)
		want="confirm"
	elif not v.open:
		want={"homebook":"lc:flap","palm":"lc:iris","seal":"lc:pin:1" if v.anchor<0 else "lc:pin:0","boots":"lc:light"}[k]
	elif b.step==0:
		if b.tapped.size()==1 and b.q==0:want="zoom"
		elif k=="homebook" and 1 not in b.tapped:want="lc:pin:1" if v.anchor<0 else "lc:pin:0"
		elif 1 not in b.tapped:want="lc:sample:1"
		else:want="lc:sample:0"
	elif k=="palm":want="lc:crease:"+str(b.track.size())
	elif k=="seal":want="lc:take" if v.shift==0 else "lc:left"
	elif k=="boots":want="lc:bag" if v.picked==1 else "lc:lift:1"
	else:want="lc:empty" if v.picked==0 else "lc:lift:0"
	var old_input=input_desk
	var old_count=desk_count
	input_desk=scope_device
	desk_count=field_events
	var approaching=want=="lc:crease:0" and not g.keyboard and b.track.is_empty()
	desk_button(g.keyboard and g.focus_id==want,want,approaching)
	if approaching:
		if g.focus_id!=want or not b.track.is_empty():
			finish(false,"近照推镜时按键越过端点")
		else:report["first_focus"]=g.focus_id
	field_events=desk_count
	input_desk=old_input
	desk_count=old_count
	return true

func desk_plan():
	var s=g.s
	if cold_control and s.get("mode","")=="bench" and s.bag.tool in g.bench.Cold.PLATES:
		return cold_control.step(self,g,s.bag)
	if scope_device!="" and g.optics.active():return scope_buttons(s.bag)
	if input_desk!="" and s.get("mode","")=="bench" and s.bag.tool=="dental" and ("--med-pad" in OS.get_cmdline_user_args() or "--med-keys" in OS.get_cmdline_user_args()):
		return desk_seals(s.bag)
	if trace_buttons:
		if s.get("mode","")=="link" and s.get("chapter","")=="001":return trace_buttons.step(self,g)
		return false
	if bench_only and input_desk!="" and s.get("mode","")=="bench" and s.bag.tool=="valve":
		var water=g.gauge.supply
		var inspect="--flow-check" in OS.get_cmdline_user_args()
		var desired="turn_right"
		if inspect and water.open_sight<3:desired="flow:up" if water.open_sight==0 else "flow:down"
		elif g.bench.is_ready():desired=("flow:up" if water.gated_sight==0 else "flow:down") if inspect and water.gated_sight<3 else "confirm"
		if age>.13:desk_button(g.keyboard and desired==g.focus_id,desired)
		return true
	if bench_only and input_desk!="" and s.get("mode","")=="bench" and s.bag.tool=="gauge":
		var bench=s.bag
		var mx=g.gauge
		if mx.busy() or mx.settle>0.:return true
		var wanted="g_contact"
		if mx.carrier.active():
			var u=bench.fixture
			if mx.carrier.lid<1.:return true
			wanted=["cc:p0","cc:ring" if u.slot!=0 else "cc:test","cc:path2","cc:leave"][u.phase]
		elif bench.step==0 and "--tripod" in OS.get_cmdline_user_args() and not s.flags.get("001.support",false):
			wanted="cc:open"
		elif mx.sidelight.active(bench):
			var q=bench.graze
			wanted="g_next" if q.slot<8 else ("shoe:r" if q.seen==0 else "shoe:l" if q.seen==2 else "g_detail")
		elif mx.fringe.engaged(bench):
			var f=mx.fringe
			var tooth=f.phase(f.specimen(bench))
			if f.oblique(bench):wanted="eye:left" if f.sight.slot(bench)>0 else "eye:right"
			else:wanted="g_read" if bench.curve.pick==tooth else "g_lane:"+str(tooth)
		elif bench.step==0:wanted="g_down_label"
		elif bench.step==2 and bench.n!=0:wanted="g_prev"
		elif bench.step in [4,5]:
			if not bench.curve.ref:wanted="g_contact" if is_equal_approx(float(bench.gx),mx.saddle.ORIGIN) else "g_ref"
			elif bench.step==4 and not s.flags.get("001.footprint",false):wanted="g_detail"
			else:wanted="g_contact" if is_equal_approx(float(bench.gx),mx.RIGHT) else "g_b"
		elif bench.step==6:wanted="confirm"
		if age>.13:desk_button(g.keyboard and wanted==g.focus_id,wanted)
		return true
	if quick and input_desk!="" and s.get("mode","")=="study":
		var study=g.cases.study
		var way=preload("res://game/study_checks.gd").WALK[study.key]
		var step=s.temp.study.turns.size()
		if step>=way.size():finish(false,"物证动作记录异常");return true
		var target_id="study:"+way[step]
		if age>.12:desk_button(g.keyboard and target_id==g.focus_id,target_id)
		return true
	if not quick or input_desk=="" or s.get("bg","") not in ["cargo","feeport","mealport"]:return false
	var id=""
	if s.mode=="bench":
		var b=s.bag
		if g.bench.is_ready():id="confirm"
		elif g.slip.local_jobs.on():id="nh:"+g.slip.local_jobs.expected()
		elif b.tool=="slip":id="slip" if b.step==0 else "extract:"+str(g.slip.RIBBONS[s.temp.pending][7])
		elif b.tool=="weigh":
			if g.slip.rail.busy():return true
			match int(b.step):
				0:id="rail:right" if b.rail.points==0 else "rail:left" if b.rail.points!=3 else "rail:copy"
				1,4:id="rail:launch"
				2:id="rail:time:80"
				3:id="rail:dock"
				5:id="rail:time:120"
	elif g.cases.witness.editing() and s.temp.testimony.case=="何盛然":
		var d=s.temp.testimony
		id="iw_issue:0" if d.keep!=0 else "iw_right:1" if d.marked!=1 else "iw_apply"
	elif g.cases.transfer.active():
		var t=s.temp
		var q=t.transfer
		if s.mode=="dial":id=["box:0","base",("submit" if t.n==25 else "dec")][q.phase]
		elif q.phase==0:id="band:1" if q.marks==0 else "band:0"
		elif q.phase==1:id="imprint:"+str(q.open)
		else:
			id="submit"
			for j in range(4):
				if t.slots[j]!=-1:continue
				var k=0 if j<2 else 1
				id="stampdie:"+str(k) if q.stamp!=k else "folio:"+str(j)
				break
	else:return false
	if age<.11:return true
	desk_button(g.keyboard and id==g.focus_id,id)
	return true

# Do not inject case results. Use the living scene map as a pointer would.
func plan_local(s,b):
	var d=g.slip.local_jobs
	if d.hold>.0:return
	var id=d.key()
	var h=b.handling
	var part=d.expected()
	if h.law:
		tap("nh:law",3.72)
		return
	if h.other:
		tap("nh:other",2.53)
		return
	if control_test and once("explain_"+id):
		tap("nh:law",2.16)
		return
	if control_test and part in ["scope","lift","clasp","fold"] and once("persist_"+("meal" if id in d.KITCHEN else "fee")):
		chain([["save",1.54],["slot:6",1.49],["tab:load",1.67],["slot:6",1.41],["accept",1.7]])
		return
	var mist={"thread":"rope","line":"amount","signature":"office","original":"second","duration":"extra","rim":"sum","blank":"duplicate","stairs":"low","recipient":"green","repeat":"first","small":"other","empty1":"bill"}
	if control_test and mist.has(part) and once("wrong_"+part):
		tap("nh:"+mist[part],2.11)
		return
	var key2="nh:"+part
	if d.TRAVEL.has(part):
		var from=locate(key2)
		if from==INV:
			tap(key2,2.)
			return
		var delta=d.TRAVEL[part]
		if control_test and part in ["align","label","wipe"] and once("too_short_"+part):
			drag(key2,"@",1.97,.65,from,from+delta*.29)
		else:
			drag(key2,"@",2.62,1.13,from,from+delta)
	else:tap(key2,2.11)

func review_leaf(book):
	if bench_only and input_desk!="" and book.rank<4:
		var wanted=["ml:mark1" if book.chalk<0 else "ml:mark2","ml:mark3" if book.chalk<0 else "ml:mark0","ml:mark4","ml:mark5"][book.rank]
		if age>.13:desk_button(g.keyboard and wanted==g.focus_id,wanted)
		return
	match book.rank:
		0:
			if control_test and once("leaf_bait"):drag("ml:mark0","ml:mark1",2.3,1.36)
			elif control_test and once("leaf_takeback"):chain([["ml:mark0",1.44],["ml:off",1.63],["ml:clue",2.72]])
			else:drag("ml:mark1","ml:mark2",3.66,1.14)
		1:
			if control_test and once("leaf_save"):
				chain([["back",1.34],["back",1.28],["save",1.05],["slot:4",1.61],["tab:load",1.41],["slot:4",1.39],["accept",1.1],["notes",1.31],["open_leaf",2.12]])
			elif control_test and once("leaf_doubt"):
				if book.origin_rank!=1 or g.s.flags.get("001.delta_review",0)!=1:
					finish(false,"复查断点丢失")
					return
				marks.leaf_back_at_1=true
				chain([["ml:mark0",1.53],["ml:mark2",1.24]])
			else:drag("ml:mark0","ml:mark3",4.1,1.76)
		2:
			if control_test and once("leaf_spread"):tap("ml:mark6",1.91)
			else:tap("ml:mark4",3.74)
		3:
			if control_test and once("leaf_where"):tap("ml:mark1",1.83)
			else:tap("ml:mark5",3.84)
		4:
			if control_test and once("leaf_rolling"):tap("ml:again",2.26)
			else:chain([["back",5.37],["back",1.34]])

func plan_fixture(q):
	var a=g.gauge.carrier
	if a.lid<1.:return
	match q.phase:
		0:
			if control_test and once("test_seat_first"):tap("cc:p1",2.72)
			elif control_test and once("test_seat_third"):tap("cc:p2",2.)
			else:tap("cc:p0",3.8)
		1:
			if control_test and once("test_seat_slot"):tap("cc:test",2.33)
			elif q.slot!=0 and once("drag_seat"):
				drag("cc:ring","@",3.1,1.18,a.B+Vector2(.0,89.),a.B+Vector2(86.,.0))
			elif q.slot!=0:tap("g_prev",1.51)
			elif control_test and once("test_seat_disk"):
				chain([["save",1.5],["slot:6",1.33],["tab:load",1.27],["slot:6",1.2],["accept",1.57]])
			else:tap("cc:test",2.76)
		2:
			if control_test and once("test_seat_push"):tap("cc:path0",2.1)
			else:drag("cc:foot","cc:path2",3.9,1.26)
		3:
			if control_test and once("test_seat_finish"):
				chain([["save",1.4],["slot:6",1.2],["tab:load",1.35],["slot:6",1.3],["accept",1.89]])
			else:tap("cc:leave",4.32)

func plan_shuttle():
	var o=g.gauge.underside
	if o.busy():return
	var v=o.current()
	if once("underside_view_"+str(v)):snap(["shell_face","shell_base","shell_rear","shell_spring","shell_stop","shell_hand"][v])
	match v:
		0:
			if control_test and once("short_turn"):drag("sh:turn","@",.87,.82,Vector2(899.,442.),Vector2(899.,396.))
			else:drag("sh:turn","@",2.12,1.06,Vector2(899.,442.),Vector2(902.,258.))
		1:
			if control_test and once("toe_error"):tap("sh:toe1",1.96)
			else:tap("sh:probe",2.59)
		2:
			drag("sh:cut","@",2.28,1.08,Vector2(552.,442.),Vector2(552.,575.))
		3:
			if control_test and once("short_spring"):drag("sh:travel","@",.86,.83,Vector2(886.,473.),Vector2(886.,536.))
			else:drag("sh:travel","@",2.14,1.39,Vector2(886.,473.),Vector2(886.,617.))
		4:
			if control_test and once("spring_read"):
				chain([["save",1.12],["slot:6",1.12],["tab:load",1.1],["slot:6",1.4],["accept",1.47]])
			elif control_test and once("misplace"):tap("sh:live",1.85)
			elif control_test and once("again_spring"):tap("sh:travel",1.14)
			else:tap("sh:stop",2.55)
		5:
			if not "leaves" in g.files.profile.ach or not "restlens" in g.files.profile.cg or not g.s.flags.get(o.FLAG,false) or not g.s.bag.reads.is_empty() or g.s.bag.old!=1.5:
				finish(false,"空行程更动了实测或未收录。")
				return
			if control_test or "--seat-trial" in OS.get_cmdline_user_args():tap("sh:leave",3.81)
			else:tap("sh:deploy",4.35)

func plan_kept(s,b):
	var d=g.bench.kept
	if d.busy():return
	var state=b.kept
	if d.ready():tap("confirm",2.96);return
	var name=d.kind()
	if control_test and (name=="hand" and b.step==2 or name=="plate" and b.step==2 or name=="shared" and state.hang.size()==1) and once("read_kept_"+name):
		chain([["save",1.31],["slot:6",1.26],["tab:load",1.17],["slot:6",1.42],["accept",1.45]])
		return
	match name:
		"plate":tap("kp:"+["blue","map","seat"][b.step],2.6)
		"hand":
			for j in 5:
				if not (state.count&(1<<j)):
					tap("kp:part"+str(j),1.7)
					return
			tap("kp:personal",2.1)
		"shared":tap("kp:"+("pale" if state.hang.is_empty() else "deep"),2.)

func plan_seals(b):
	var m=g.bench.dentistry.seals
	if absf(m.turn)>.001 or m.flight>.0 or m.circle_time>.0:return
	var opt=OS.get_cmdline_user_args()
	var taps="--med-tap" in opt
	var q=b.seals
	var j=q.side
	if j<0:
		if q.dates==3:
			if control_test and once("med_short"):drag("med_pin:0","@",1.2,.83,m.PIN[0],Vector2(759,626))
			elif taps:
				if m.shadow<0:tap("med_pin:1",2.1)
				else:tap("med_pin:"+str(1-m.shadow),1.46)
			else:drag("med_pin:1","med_pin:0",2.9,1.43)
			return
		for z in ([0,1] if "--med-reverse" in opt else [1,0]):
			if not m.dated(q,z):
				tap("med_open:"+str(z),2.08)
				return
		return
	if m.dated(q,j):
		tap("med_close",2.44)
		return
	if "--med-save" in opt and b.placed.size() in [2,5] and once("med_save_"+str(j)):
		chain([["save",1.1],["slot:"+str(4+j),1.1],["tab:load",1.1],["slot:"+str(4+j),1.1],["accept",1.1]])
		return
	if control_test and b.placed.size()==2 and once("med_return"):
		chain(["med_close","back_crown","set_dental"])
		return
	if not m.full(b,j):
		if taps:
			if j==1:tap("med_leaf:"+str(1 if not m.read_at(b,1,1) else 2),2.)
			else:tap("med_prev",1.51)
		elif j==1:
			var start_=m.ROLL+Vector2(171,36)
			var d=1 if q.roll<2 else -1
			drag("med_roll","@",2.6,.99,start_,start_+Vector2.UP*m.PITCH*d)
		else:
			var pt=m.DIAL+Vector2.RIGHT*191.
			drag("med_ring","@",2.81,1.24,pt,m.DIAL+(pt-m.DIAL).rotated(-m.STEP),"sealturn")
		return
	if control_test and once("med_wrong_"+str(j)):
		tap("med_date:"+str(0 if j==1 else 2),2.83)
		return
	tap("med_date:"+str(2 if j==1 else 1),3.75)


func plan_etch(b):
	var q=b.etched
	var e=g.bench.dentistry.etch
	var fault="--etch-trial" in OS.get_cmdline_user_args()
	var touch="--point-only" in OS.get_cmdline_user_args()
	if q.open>=0:
		var i=q.open
		var start_=q.paths[i]
		var p=e.point(i,start_)
		if i in b.tapped:tap("med_trace:back",3.1);return
		if fault and i==1:
			if once("slip_both"):
				drag("med_trace:pen","@",2.,.56,p,p+Vector2(-74.,-129.))
				return
			if once("recover_side"):
				if start_!=0 or e.fail_count==0:finish(false,"锚检指套未挡住偏移");return
				drag("med_trace:pen","@",2.,1.7,p,e.point(i,6.),"enamel")
				return
			if once("trace_half"):
				if start_!=6:finish(false,"半程描线丢失");return
				chain([["save",1.22],["slot:6",1.37],["tab:load",1.18],["slot:6",1.31],["accept",1.4]])
				return
			if once("etch_resume") and start_!=6:finish(false,"描线接续状态不符");return
		if touch:tap("med_trace:next",1.1)
		else:drag("med_trace:pen","@",2.8,1.83 if i==0 else 2.6,p,e.point(i,e.last(i)),"enamel")
		return
	if b.tapped.size()<2:
		var first=1 if "--etch-swap" in OS.get_cmdline_user_args() else 0
		tap("wear:"+str(1-first if first in b.tapped else first),3.6)
		return
	if not q.linked:
		if fault and once("false_proof"):
			tap("med_trace:0",3.4)
			return
		if fault and once("refuted") and b.note.is_empty():finish(false,"错联未反馈");return
		if touch:tap("med_trace:1",3.3)
		else:drag("med_trace:ticket","med_trace:1",3.7,1.2,Vector2(359.,683.),e.PADS[1])
		return
	report["trace"]={"paths":q.paths.duplicate(),"linked":q.linked,"slips":e.fail_count,"resumed":marks.has("etch_resume"),"denied":marks.has("refuted"),"samples":e.tip_samples,"error":e.max_error,"contacts":e.split_samples,"margin":e.gap_min if e.split_samples else null}
	tap("set_dental",4.2)

func desk_seals(b):
	var med=g.bench.dentistry.seals
	if age<.11 or med.flight>0. or med.circle_time>0. or absf(med.turn)>.001:return true
	var wanted=""
	if b.step==0:wanted="tooth:27"
	elif b.step==1 and b.has("etched"):
		var ec=b.etched
		if ec.open!=-1:wanted="med_trace:back" if ec.open in b.tapped else "med_trace:next"
		elif b.tapped.size()<2:wanted="wear:1" if 1 not in b.tapped else "wear:0"
		elif not ec.linked:wanted="med_trace:1"
		else:wanted="set_dental"
	elif b.step==1:
		wanted="wear:0" if 0 not in b.tapped else "wear:1" if 1 not in b.tapped else "set_dental"
	else:
		var q=b.seals
		if q.side==med.HOME:
			if q.dates!=3:wanted="med_open:"+str(0 if q.dates==0 else 1)
			elif not q.paired:wanted="med_pin:"+str(0 if med.shadow<0 else 1)
			else:wanted="confirm"
		elif med.dated(q,q.side):wanted="med_close"
		elif med.full(b,q.side):wanted="med_date:"+str(1 if q.side==0 else 2)
		else:
			var inc=q.side==1
			for on in [true,false]:
				var ev
				if input_desk=="pad":
					ev=InputEventJoypadButton.new()
					ev.button_index=JOY_BUTTON_DPAD_RIGHT if inc else JOY_BUTTON_DPAD_LEFT
				else:
					ev=InputEventKey.new()
					ev.keycode=KEY_RIGHT if inc else KEY_LEFT
				ev.pressed=on
				injected=true
				g.get_viewport().push_input(ev,true)
				injected=false
			event_note(input_desk,{"id":"med_next" if inc else "med_prev","detent":med.index(q,q.side)})
			age=.0
			desk_count+=1
			press_count+=1
			return true
	desk_button(g.keyboard and g.focus_id==wanted,wanted)
	return true

func plan_cold(b):
	var R=g.bench.Cold
	var c=b.cold
	if not R.valid(g.s):finish(false,"检视状态与现场不符");return
	var check="--cold-check" in OS.get_cmdline_user_args()
	var by_button="--point-only" in OS.get_cmdline_user_args()
	if once("cold_"+sc):return
	if b.tool=="chair":
		var eye=g.bench.cradle
		if check and once("smooth_joint"):
			chain([["cm:site:302",2.21],["cm:take",1.8]])
			return
		for j in ([1,2,0] if by_button else R.ORDER):
			if j in b.tapped:continue
			var target_u=R.SEAT[j]
			if c.u!=target_u:
				if c.u in R.SEAT and not by_button:
					drag("cm:site:"+str(c.u),"cm:site:"+str(target_u),1.89,1.78,INV,INV,"cradle")
				else:tap("cm:site:"+str(target_u),2.46)
				return
			if check and j==2 and once("end_other"):
				tap("cm:take",1.7)
				return
			if not R.inside(j,c.turn):
				var origin=eye.CENTER
				var end=origin+Vector2.from_angle(deg_to_rad(R.desired(j)))*199.
				if by_button:steps.append({"id":"cm:glass","from_pos":origin+(R.FLAKE[j]-R.LOCUS[j])*(eye.RADIUS/116.),"wait":1.85})
				else:drag("cm:glass","@",2.42,1.32,origin+Vector2.from_angle(deg_to_rad(c.turn))*199.,end,"collar")
				return
			if check and j==2 and once("mid_glass_save"):
				chain([["save",1.2],["slot:3",1.24],["tab:load",1.24],["slot:3",1.32],["accept",1.84]])
				return
			tap("cm:take",1.79)
			return
		return
	if c.zone<0:
		for j in ([2,1,0] if by_button else [0,1,2]):
			if j in b.tapped:continue
			tap("bx:part:"+str(3 if j==2 and by_button else j),2.5)
			return
	if c.zone==2:
		if c.pair.is_empty() and check and once("half_pair"):
			chain([["bx:joint:0",1.42],["bx:take",1.1],["bx:undo",1.92]])
			return
		if c.pair.is_empty() and not by_button:drag("bx:joint:0","bx:joint:1",2.46,1.72,INV,INV,"link")
		elif c.pair.size()<2:tap("bx:joint:"+str(0 if 1 in c.pair else 1),1.71)
		else:tap("bx:take",1.57)
		return
	if check and once("aim_wrong_"+str(c.zone)):
		tap("bx:take",1.39)
		return
	if c.slot!=1:
		if by_button:tap("bx:slot:1",2.49)
		else:drag("bx:slot:"+str(c.slot),"bx:slot:1",2.5,1.64)
		return
	if check and c.zone==1 and once("mid_body_save"):
		chain([["save",1.2],["slot:4",1.24],["tab:load",1.24],["slot:4",1.32],["accept",1.84]])
		return
	tap("bx:take",2.03)


extends SceneTree
# Controlled travel in the actual chapter-one field. Set destinations the
# floor input uses, leave all motion, projection and pose choices to gameplay.
class Walk extends "res://game/tape.gd":
	var file
	var n=-1
	var origin=.0
	var depth=.0
	var duration=.0
	var cue=0
	var last_pose="start"
	var last_snap=-1.
	var script_id=""
	var to_shoot=false
	var field_started=false
	var fps=60
	# A long approach, a small correction, a change of mind while braking,
	# and a second reversal after coming to rest. Last mark moves in depth.
	const MARKS=[[1.2,360],[3.62,10],[4.98,-21],[5.76,540],[6.18,-101],[6.55,292],[7.07,-190],[9.65,190],[11.64,0,.84],[13.7,0,.23],[15.8,128]]

	func install(player,argv):
		setup(player,argv)
		for a in argv:
			if a.begins_with("--lens="):script_id=a.get_slice("=",1)
			if a.begins_with("--fps="):fps=int(a.get_slice("=",1))
		var path=OS.get_environment("ST_REPLAY_ROOT").replace("\\","/").simplify_path()
		var dir=ProjectSettings.globalize_path("res://../qa/frames").replace("\\","/").simplify_path()
		if path.to_lower()!=dir.to_lower() or not capture_space25(path) or not script_id.is_valid_identifier() or not g.files.root.begins_with("user://quality/verify/"):
			fail("select isolated drive");return
		root=path+"/"+script_id+"/"
		if DirAccess.dir_exists_absolute(root) or DirAccess.make_dir_recursive_absolute(root)!=OK:
			fail("new observation directory required");return
		file=FileAccess.open(root+"trace.jsonl",FileAccess.WRITE)
		if not file:fail("trace");return
		qa_start=Time.get_ticks_msec()
		run=-1
		begin_run()

	func sample(seq,instant):
		await RenderingServer.frame_post_draw
		var st=g.stage
		var a=g.s.annex
		var p=st.puppet
		var lane=g.environs.lane
		var r=lane.world_rect(st.camera)
		var name=p.facing_pose
		var pic=""
		var change=last_pose!=name
		var with_photo="--stills" in args and (change or instant-last_snap>.149 or ((instant>5.86 and instant<7.85 or instant>13.64 and instant<14.15) and instant-last_snap>.042))
		if with_photo:
			pic="motion_%04d.jpg"%seq
			var frame_=g.get_viewport().get_texture().get_image()
			if not capture_space25(root) or frame_.is_empty() or frame_.save_jpg(root+pic,.94)!=OK:fail("viewport");return
			last_snap=instant
		last_pose=name
		file.store_line(JSON.stringify({"n":seq,"t":instant,"cue":cue,"view":name,"world":g.s.stage_x,"depth":a.depth,"x":st.actor.x,"ground":st.actor.y,"scale":p.rig_scale,"width":r.size.x,"lens":-r.position.x/r.size.x,"gaze":(lane.framing.aim-g.s.stage_x)*r.size.x,"camera":st.camera,"speed":lane.speed,"target":st.target,"turn":p.flip_time,"face":p.direct,"phase":p.phase,"travel":p.drawn_travel,"moving":p.was_walking,"feet":p.foot_samples,"settling":p.settling,"shot":pic}))

	func step(dt):
		if not active:return
		while not field_started:
			if g.s.mode=="field" and g.s.chapter=="001" and g.environs.roaming():
				field_started=true
				g.cfg.motion=true
				g.toasts.clear()
				origin=g.s.stage_x
				depth=g.s.annex.depth
				return
			play_action()
			if count>120 or not active:fail("unreached room");return
		if g.cut>0.:return
		if g.s.mode!="field" or g.shell.panel!="":fail("unexpected exit");return
		n+=1
		duration=n/float(fps)
		if n>18*fps:
			file.close()
			print("WALK END ",script_id," frames ",n," cues ",cue)
			active=false
			g.shutdown()
			return
		var a=g.s.annex
		if cue<MARKS.size() and duration>=MARKS[cue][0]:
			var c=MARKS[cue]
			var lane=g.environs.lane
			lane.request(g.s.stage_x+c[1]/(952.*2.197*3.),"",c[2] if c.size()>2 else a.depth)
			cue+=1
		sample(n,duration)

func _initialize():
	if not "--qa" in OS.get_cmdline_user_args() or DisplayServer.get_name()=="headless":
		quit(1);return
	call_deferred("boot")

func boot():
	var player=load("res://main.tscn").instantiate()
	root.add_child(player)
	player.recorder=Walk.new()
	player.recorder.install(player,OS.get_cmdline_user_args())

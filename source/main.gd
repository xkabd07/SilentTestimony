extends Control
# All player and demonstration inputs go through this dispatcher.
var files
var demo=OS.has_feature("chapterone")
var flow
var routes
var bridge
var stage
var bench
var gauge
var handling
var exhibits
var optics
var slip
var afters
var cases
var device
var transit
var imprint
var sound
var vocals
var shell
var bay
var guide
var letters
var postal
var partners
var rehearsals
var street
var environs
var cabinet
var museum
var branches
var recorder
var s={}
var cfg={}
var screen="title"
var texture_cache={}
var kitchen_print
var pad_active=false
var recent=[]
var known_tex={}
var fonts={}
var wrap_cache={}
var hots=[]
var mouse=Vector2(-100,-100)
var hover=""
var keyboard=false
var focus_id=""
var auto_hover=""
var current_hint=""
var hint_depth=0
var text_hidden=false
var fast=false
var auto=false
var time=0.
var cut=0.
var cut_period=.01
var persist=-1.
var play_seconds=0.
var down=""
var down_mode=""
var pressed_at=Vector2.ZERO
var toasts=[]
var is_replay=false
var is_test=false
var stick_time=0.
var press_wait=.0
var title_time=0.
var auto_book=""
var last_process=""
var gui_scale=Vector2.ONE
var perf=[]
var step_id=0
var pending_action=""
var last_save_time=0.
var top_mode=""
var last_guide=""
var is_dirty=false
const PAUSE_KEYS=["museum","menu","pause","load","save","log","notes","help","settings","tree","cast","album","ach","chapter","about","training","dictionary","hint","revisit","mailbox"]

func font_instance(name,weight=400.):
	var f=FontVariation.new()
	f.base_font=load("res://fonts/"+name+".ttf")
	f.variation_opentype={2003265652:float(weight)}
	return f

func _ready():
	var args=OS.get_cmdline_user_args()
	if "--qa" not in args and Array(args).any(func(v):return v.begins_with("--qa-") and not v.begins_with("--qa-load=")):
		push_error("QA suite requires --qa before its subcommand.")
		get_tree().quit(2)
		return
	is_test="--qa" in args or "--inspect" in args
	is_replay="--showcase" in args or is_test
	get_tree().auto_accept_quit=false
	fonts={"ui":font_instance("SourceSans",435),"bold":font_instance("SourceSans",655),"mono":font_instance("Mono",500),"serif":font_instance("SourceSerif",520),"heading":font_instance("SourceSerif",715),"title":font_instance("SourceSerif",840),"en":font_instance("Barlow",700)}
	fonts.mono.fallbacks=[fonts.ui]
	fonts.en.fallbacks=[fonts.bold]
	fonts.display=fonts.en
	texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	files=preload("res://game/files.gd").new(self)
	var base="user://chapter1/" if demo else "user://"
	if is_replay: base="user://quality/%s/%s/"%["verify" if is_test else "showcase",str(OS.get_process_id())+"-"+str(int(Time.get_unix_time_from_system()))]
	var qa_restore=false
	if is_replay and "--showcase" in args:
		for arg in args:
			if arg.begins_with("--qa-load="):
				var stem=arg.get_slice("=",1)
				var from_slot="slot00.json"
				if "@" in stem:
					var num=stem.get_slice("@",1)
					var walk=num.begins_with("walk")
					num=num.trim_prefix("walk")
					if not num.is_valid_int() or int(num)<1 or int(num)>100: continue
					from_slot=("entrywalk%03d.json" if walk else "entry%03d.json")%int(num)
					stem=stem.get_slice("@",0)
				if stem.get_slice_count("-")!=2 or not stem.get_slice("-",0).is_valid_int() or not stem.get_slice("-",1).is_valid_int(): continue
				var previous="user://quality/showcase/"+stem+"/"
				DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(base))
				if not FileAccess.file_exists(previous+from_slot): continue
				for copy in ["profile.json","slot00.json"]:
					var src=from_slot if copy=="slot00.json" else copy
					if src!="profile.json" and from_slot!="slot00.json": src=from_slot
					if from_slot!="slot00.json" and copy=="profile.json": src=from_slot.trim_suffix(".json")+"_profile.json"
					if FileAccess.file_exists(previous+src):
						DirAccess.copy_absolute(ProjectSettings.globalize_path(previous+src),ProjectSettings.globalize_path(base+copy))
				qa_restore=FileAccess.file_exists(base+"slot00.json")
	files.setup(base)
	cfg=files.profile.settings
	if is_replay and not qa_restore:
		cfg=files.SETTINGS.duplicate(true)
		files.profile.settings=cfg
		files.profile.ach=[]
		files.profile.read={}
		files.profile.cabinet={}
		files.profile.scrapbook={}
		files.profile.cg=[]
		files.profile.unlocked=["001"]
		files.profile.complete=[]
		files.profile.echo=[]
		files.profile.runs=0
		files.heads.clear()
		files.profile["tutorials"]=[]
		files.profile["ends"]=[]
	bridge=preload("res://game/platform.gd").new()
	if not is_replay:
		bridge.attach(files.read_json("res://data/platform.json"))
		bridge.sync(files.profile.ach)
	sound=preload("res://game/sound.gd").new()
	add_child(sound)
	sound.setup(self)
	vocals=preload("res://game/vocals.gd").new()
	add_child(vocals)
	vocals.setup(self)
	routes=preload("res://game/routes.gd").new(self)
	routes.setup()
	letters=preload("res://game/letters.gd").new(self)
	letters.setup()
	branches=preload("res://game/branches.gd").new(self)
	branches.setup()
	partners=preload("res://game/partners.gd").new(self)
	partners.setup()
	rehearsals=preload("res://game/rehearsals.gd").new(self)
	rehearsals.setup()
	street=preload("res://game/streets.gd").new(self)
	street.setup()
	postal=preload("res://world/postal.gd").new(self)
	afters=preload("res://game/afters.gd").new(self)
	afters.setup()
	flow=preload("res://game/flow.gd").new(self)
	cases=preload("res://game/cases.gd").new(self)
	device=preload("res://world/device.gd").new(self)
	transit=preload("res://world/transit.gd").new(self)
	imprint=preload("res://world/imprint.gd").new(self)
	slip=preload("res://world/receipt.gd").new(self)
	exhibits=preload("res://world/exhibits.gd").new(self)
	optics=preload("res://world/optics.gd").new(self)
	optics.setup()
	gauge=preload("res://world/gauge.gd").new(self)
	handling=preload("res://world/handling.gd").new(self)
	gauge.setup()
	if DisplayServer.get_name()!="headless":
		kitchen_print=preload("res://world/seat_photo.gd").new().mount(self)
	bench=preload("res://world/bench.gd").new(self)
	stage=preload("res://world/stage.gd").new(self)
	stage.response=preload("res://world/response.gd").new(self)
	stage.supper=preload("res://world/supper.gd").new(self)
	stage.supper.install()
	stage.directing=preload("res://world/incidents.gd").new(self)
	stage.puppet=preload("res://world/performer.gd").new(self)
	stage.layer=preload("res://world/depth.gd").new(self)
	environs=preload("res://game/environs.gd").new(self)
	cabinet=preload("res://game/cabinet.gd").new(self)
	museum=preload("res://ui/museum.gd").new(self)
	shell=preload("res://ui/shell.gd").new(self)
	bay=preload("res://world/bay.gd").new(self)
	guide=preload("res://ui/guide.gd").new(self)
	guide.setup()
	stage.acting=preload("res://world/acting.gd").new(self)
	stage.acting.setup()
	stage.cast_data=files.read_json("res://data/cast.json")
	flow.roles.merge(files.read_json("res://data/cast_titles.json"))
	if cfg.fullscreen and not is_replay: set_fullscreen(true)
	if not is_replay:
		get_window().min_size=Vector2i(960,540)
		if not cfg.fullscreen:
			var area=DisplayServer.screen_get_usable_rect(get_window().current_screen)
			var scale_unit=clampi(mini((area.size.x-80)/16,(area.size.y-85)/9),60,100)
			get_window().size=Vector2i(16,9)*scale_unit
			get_window().position=area.position+(area.size-get_window().size)/2
		bridge.sync(files.profile.ach)
	enter_title()
	if is_replay:
		recorder=preload("res://game/tape.gd").new()
		recorder.setup(self,args)
	set_process(true)
	queue_redraw()

func has_tex(id):
	if id=="": return false
	if not known_tex.has(id): known_tex[id]=ResourceLoader.exists("res://art/"+id+".png")
	return known_tex[id]

func tex(id):
	if id=="sockcorners":id="travelkit25"
	if id in ["x","xhome"]:id="red23"
	if id=="bsleep":id="day23"
	if id=="soupcg":id="arrival23"
	if id in ["supper20","dinnerlid20"]:id="table23"
	if id=="caseheart":id="pocket23"
	if id=="seamclosing21":id="duet23"
	if id=="rightbrace21":id="supper24"
	var cells=preload("res://world/shifts.gd")
	if cells.CELL.has(id):
		var entry=cells.CELL[id]
		return cells.frame_at(tex(entry[0]),entry[1])
	if id=="annex1a":id="sling23"
	if id=="quietroom":id="quiettable22"
	if id=="brass" and kitchen_print!=null:return kitchen_print
	if id in ["nest","brass"]:id="keel22"
	if id in ["bag","belongings21"]:id="clinicaltray22"
	if id=="clamp":id="cradle22"
	if not has_tex(id): return null
	if not texture_cache.has(id):
		texture_cache[id]=load("res://art/"+id+".png")
		if texture_cache.size()>18 and not recent.is_empty():
			texture_cache.erase(recent.pop_front())
	if recent.is_empty() or recent.back()!=id:
		recent.erase(id)
		recent.append(id)
	return texture_cache[id]

func set_fullscreen(on):
	cfg.fullscreen=on
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if on else DisplayServer.WINDOW_MODE_WINDOWED)
	files.dirty=true

func reset_focus():
	focus_id=""
	hover=""
	down=""
	hots.clear()
	keyboard=false

func clear_transient():
	vocals.stop_all()
	fast=false
	auto=false
	text_hidden=false
	current_hint=""
	hint_depth=0
	toasts.clear()
	shell.clear()
	reset_focus()

func enter_title():
	if screen=="play": flush(true)
	screen="title"
	s={}
	title_time=0.
	bay.active=false
	clear_transient()
	sound.music("theme")
	sound.set_scene("title")
	fade_cut(.22)

func in_play():
	screen="play"
	clear_transient()
	persist=-1.
	fade_cut(.39)

func start_game(ch="001"):
	if not files.books.has(ch): return
	if screen=="play": flush(true)
	flow.fresh(ch)

func fade_cut(length=.33):
	if not cfg.motion: return
	cut=length
	cut_period=length

func notify(message,iserror=false):
	toasts.append({"message":message,"alert":iserror,"age":0.})
	while toasts.size()>3: toasts.pop_front()

func checkpoint():
	if screen!="play": return
	if persist<0: persist=.53

func flush(force=false):
	if screen=="play" and not s.is_empty() and (force or persist>=0.):
		if not is_dirty: files.put(0)
		persist=-1.
		last_save_time=time
	files.flush()

func _notification(what):
	if what==NOTIFICATION_WM_CLOSE_REQUEST:
		if files and shell: flush(true)
		shutdown()
	elif what==NOTIFICATION_APPLICATION_FOCUS_OUT and files and not is_replay:
		down=""
		if screen=="play":
			if s.mode=="order":cases.well.reset()
			if s.mode in ["grid","overlap"]:imprint.recover()
			if s.mode=="rehearse": rehearsals.table.cancel_drag()
			if s.mode=="street": street.craft.reset()
			if s.mode=="bench" and s.bag.get("tool","")=="gauge": gauge.restore()
			if s.mode=="bench" and bench.dentistry.etch.episode(s.bag):bench.dentistry.etch.reset()
			if bench.bow.active():bench.bow.cancel()
			bench.press_case.cancel()
			bench.brief.cancel()
			stage.supper.door.cancel()
			stage.supper.cancelled()
			if s.mode=="annex": environs.desk.reset()
			flush(true)

func _process(dt):
	time+=dt
	step_id+=1
	press_wait=maxf(0,press_wait-dt)
	stick_time=maxf(0,stick_time-dt)
	bridge.tick()
	if cut>0.: cut=maxf(0.,cut-dt)
	if screen=="title":
		title_time+=dt
		bay.step(dt)
	sound.suspended=shell.panel!=""
	shell.process(dt)
	for n in toasts: n.age+=dt
	while not toasts.is_empty() and toasts.front().age>2.82: toasts.pop_front()
	if screen=="play" and shell.panel=="":
		stage.update(dt)
		if s.mode=="annex": environs.desk.update(dt)
		if s.mode=="bench": bench.update(dt)
		if s.mode=="handling" or s.mode=="talk" and handling.active(): handling.step(dt)
		if s.mode=="device": device.update(dt)
		if s.mode=="postal": postal.step(dt)
		if s.mode=="partners": partners.workshop.update(dt)
		if street.active(): street.step(dt)
		if s.mode=="rehearse": rehearsals.step(dt)
		if s.mode in ["trace","path"]: transit.update(dt)
		if s.mode in ["grid","overlap"]: imprint.update(dt)
		if not text_hidden: flow.process(dt)
		if s.mode not in ["slate","talk","finish"]: guide.watch()
		if cases.witness.active(): cases.witness.update(dt)
		if s.mode=="link": cases.plait.update(dt)
		if s.mode=="study":cases.study.update(dt)
		if cases.transfer.active():cases.transfer.update(dt)
		if cases.reserve.active():cases.reserve.update(dt)
		cases.age+=dt
		cases.fx_age=maxf(0,cases.fx_age-dt)
		cases.hit_time=maxf(0,cases.hit_time-dt)
		if time-last_save_time>47. and persist<0: checkpoint()
	if persist>=0.:
		persist-=dt
		if persist<=0.:
			persist=.0
			flush()
	if files.dirty and step_id%450==0: files.flush()
	if recorder: recorder.step(dt)
	queue_redraw()

func _draw():
	hots.clear()
	if stage and stage.face_trace25!=null:stage.face_trace25.clear()
	if screen=="title":
		shell.title_screen()
	else:
		match s.mode:
			"talk": stage.conversation()
			"slate": stage.draw_slate()
			"annex": environs.desk.draw()
			"field":
				if environs.roaming(): environs.lane.draw_field()
				elif street.roaming(): street.lane.draw_field()
				else:
					stage.draw_field()
					partners.badge()
			"street": street.draw()
			"partners": partners.draw()
			"rehearse": rehearsals.draw()
			"choice": stage.draw_choice()
			"bench": bench.draw()
			"handling": handling.draw()
			"postal": postal.draw(flow.active())
			"finish": shell.chapter_result()
			_: cases.draw()
		if s.mode!="finish" and not text_hidden:
			stage.header()
			guide.badge()
	if shell.panel!="":
		hots.clear()
		shell.draw()
	shell.toast()
	if keyboard:
		for a in hots:
			if a[0]==focus_id:
				if shell.panel=="" and stage.response.accepts(focus_id):break
				if focus_id.begins_with("wr:") and not focus_id.begins_with("wr:read:"):break
				if focus_id.begins_with("wing:") and not focus_id.begins_with("wing:read:"):break
				if focus_id.begins_with("reed:") and focus_id!="reed:glass":break
				if focus_id.begins_with("op:") and (shell.panel=="bow_copy" or shell.panel=="" and bench.bow.active()):break
				if shell.panel=="" and s.get("mode","")=="bench" and s.bag.tool=="valve" and a[0] in ["wheel","flow:up","flow:down"]:break
				if shell.panel=="" and s.get("mode","")=="bench" and s.bag.tool=="gauge" and gauge.is_focus_drawn(a[0]):break
				if shell.panel=="" and cases.plait.editing() and cases.plait.row_pins.has(focus_id):
					var focus_pin=cases.plait.row_pins[focus_id]
					draw_arc(focus_pin,28.,0.,TAU,40,Color("ffca7c"),3.,true)
					break
				draw_rect(a[1].grow(3.),Color("ffce7e"),false,2.6)
				break
	if cut>0 and shell.panel=="" and cfg.motion:
		var v=clampf(cut/cut_period,0.,1.)
		draw_rect(Rect2(0,0,1600,900),Color(.018,.052,.084,v*v*(.34 if cut_period<=.34 else .71)))
	hover=at(mouse) if not keyboard else ""
	if recorder and recorder.driver:
		recorder.driver.pose_metrics()
		recorder.driver.draw()
	if not is_replay:
		Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND if hover not in ["","floor","next","sample"] else Input.CURSOR_ARROW)

func at(where):
	for j in range(hots.size()-1,-1,-1):
		if hots[j][1].has_point(where):
			if hots[j][0].begins_with("wharf:") and not cases.berth.eligible(hots[j][0],where):continue
			if hots[j][0]=="wheel" and not gauge.supply.eligible(where):continue
			if hots[j][0]=="med_ring" and where.distance_to(bench.dentistry.seals.DIAL)>238.:continue
			if hots[j][0].begins_with("lc:") and not optics.eligible(hots[j][0],where):continue
			if hots[j][0].begins_with("cm:") and not bench.cradle.eligible(hots[j][0],where):continue
			return hots[j][0]
	return ""

func center_for(id):
	for a in hots:
		if a[0]==id: return a[1].get_center()
	return mouse

func move_focus(dir):
	if screen=="play" and shell.panel=="" and optics and optics.offer_end(dir):return
	var ids=[]
	for h in hots:
		if h[0]=="rim:glass":continue
		if h[0] not in ids and h[0] not in ["floor","sample","shade","rc:field","bay:track","g_sweep","eye:lens","answer_loop","lc:plate","lc:skin","lc:crop","fp:surface","cm:scan","bx:field","bx:rail","ma:field","reed:glass"]: ids.append(h[0])
	if ids.is_empty(): return
	keyboard=true
	var i=ids.find(focus_id)
	focus_id=ids[posmod(i+dir,ids.size())] if i>=0 else (ids.front() if dir>0 else ids.back())
	hover=""
	sound.fx("move",.41)

func open_note(id):
	shell.open("notes")
	shell.notebook=s.chapter
	shell.note_id=id
	shell.page=maxi(0,floori(s.ev.keys().find(id)/8.))

func open_shortcut(id):
	if id=="menu" or id=="pause": shell.open("pause")
	elif id=="hint": guide.hint()
	else: shell.open(id)

func activate(id,where=Vector2.ZERO):
	if id=="" or id=="shade": return
	if id=="leaf:open" and shell.panel=="" and screen=="play" and not text_hidden:
		stage.supper.door.proceed()
		return
	if id.begins_with("cup:") and shell.panel=="" and screen=="play" and not text_hidden:
		stage.supper.take()
		return
	if not id in ["next","floor","sample","wheel","measure","dial","minus","plus"] and not id.begins_with("scratch:") and not id.begins_with("op:"): sound.fx("tap",.58)
	if shell.panel!="":
		shell.click(id,where)
		return
	if screen=="title" and bay.active:
		bay.click(id)
		return
	if text_hidden:
		text_hidden=false
		return
	if id.begins_with("hf:"):handling.click(id);return
	if id.begins_with("inspect25:"):stage.poll_room().switch_track(id);return
	if id.begins_with("rim:"):stage.paper_fit().tap(id);return
	if id=="street": street.invite();return
	if id=="reconstruct": rehearsals.begin();return
	if id=="fates": shell.open("fates");return
	if id=="split": partners.begin();return
	if id=="afters": shell.open("afters");return
	if id in PAUSE_KEYS:
		open_shortcut(id)
		return
	if screen=="title":
		shell.title_click(id)
		return
	match id:
		"next":
			if s.mode in ["talk","slate"]: flow.advance()
		"hide":
			auto=false
			fast=false
			text_hidden=true
		"auto":
			auto=not auto
			fast=false
		"fast":
			fast=not fast
			auto=false
			if fast and cfg.skip_read and not flow.used_before:
				fast=false
				notify("当前是未读内容。可在设置中更改快进范围。")
		"continue":
			var next_ch=flow.following()
			if s.mode=="finish" and files.books.has(next_ch): flow.fresh(next_ch,true)
			elif s.mode=="finish": enter_title()
		"title": shell.confirm("title")
		"term": guide.open_term()
		"jobcopy":slip.local_jobs.copies.open()
		_:
			if id.begins_with("choose:"): flow.choose(int(id.get_slice(":",1)))
			elif id.begins_with("route:"): routes.choose(int(id.get_slice(":",1)))
			elif s.mode=="street" or street.roaming(): street.click(id,where)
			elif s.mode=="annex": environs.desk.click(id,where)
			elif environs.roaming(): environs.lane.input(id,where)
			elif s.mode=="field": stage.input(id,where)
			elif s.mode=="partners": partners.click(id,where)
			elif s.mode=="rehearse": rehearsals.click(id,where)
			elif s.mode=="bench": bench.click(id,where)
			elif s.mode=="postal": postal.click(id,where)
			elif s.mode=="device": device.click(id,where)
			elif s.mode in ["trace","path"]: transit.click(id,where)
			elif s.mode in ["grid","overlap"]: imprint.click(id,where)
			elif s.mode not in ["finish","talk","slate","choice","route"]: cases.click(id,where)

func pointer_down(id,point):
	down=id
	down_mode=s.get("mode","") if shell.panel=="" else "ui"
	pressed_at=point
	if screen=="title" and bay.active and id=="bay:track":bay.scrub(point.x);return
	if id=="" or screen!="play" and shell.panel=="": return
	if shell.panel!="":
		if shell.panel=="fieldlab":
			guide.lab.begin(id,point)
			return
		shell.move(id,point)
		return
	if id in PAUSE_KEYS or text_hidden: return
	if s.mode=="field" and stage.lens25().active():stage.lens25().start_drag(id,point)
	if id=="leaf:open":stage.supper.door.grab(point);return
	if id.begins_with("cup:"):stage.supper.grab(id,point);return
	if s.mode=="handling":handling.start_drag(id,point)
	elif s.mode=="study":cases.study.press(id,point)
	elif cases.witness.active(): cases.witness.down(id,point)
	elif s.mode=="annex": environs.desk.down(id,point)
	elif s.mode=="street": street.craft.down(id,point)
	elif s.mode=="rehearse" and s.rehearsal.step=="floor": rehearsals.table.start_drag(id,point)
	elif s.mode=="partners" and s.partner.step=="measure": partners.workshop.start_drag(id,point)
	elif s.mode=="bench": bench.start_drag(id,point)
	elif s.mode=="postal": postal.begin_drag(id,point)
	elif s.mode=="device": device.start_drag(id,point)
	elif s.mode in ["trace","path"]: transit.start_drag(id,point)
	elif s.mode in ["grid","overlap"]: imprint.begin(id,point)
	elif s.mode in ["order","dial","sort","link","match"]: cases.start_drag(id,point)

func pointer_move(pos):
	if down=="": return
	if screen=="title" and bay.active and down=="bay:track":bay.scrub(pos.x);return
	if shell.panel!="":
		shell.move(down,pos)
		return
	if screen!="play" or s.mode!=down_mode: return
	if s.mode=="field" and stage.lens25().active():stage.lens25().pan(pos)
	if down=="leaf:open":stage.supper.door.slide(pos);return
	if down.begins_with("cup:"):stage.supper.move(pos);return
	if s.mode=="handling":handling.move(down,pos)
	elif s.mode=="study":cases.study.motion(down,pos)
	elif cases.witness.active(): cases.witness.move(down,pos)
	elif s.mode=="annex": environs.desk.move(down,pos)
	elif s.mode=="street": street.craft.move(down,pos)
	elif s.mode=="rehearse" and s.rehearsal.step=="floor": rehearsals.table.move(down,pos)
	elif s.mode=="partners" and s.partner.step=="measure": partners.workshop.move(down,pos)
	elif s.mode=="bench": bench.move(down,pos)
	elif s.mode=="postal": postal.move(down,pos)
	elif s.mode=="device": device.move(down,pos)
	elif s.mode in ["trace","path"]: transit.move(down,pos)
	elif s.mode in ["grid","overlap"]: imprint.move(down,pos)
	elif s.mode in ["order","dial","sort","link","match"]: cases.move(down,pos)

func pointer_up(dest,pos):
	var id=down
	down=""
	if text_hidden:
		text_hidden=false
		return
	if id=="": return
	if screen=="title" and bay.active and id=="bay:track":bay.scrub(pos.x);return
	if shell.panel=="fieldlab" and guide.lab.release(id,pos):return
	if shell.panel=="calibration" and shell.note_leaf.finish_drag(id,dest):return
	if shell.panel=="museum" and museum.practice.release(id,pos):return
	if shell.panel!="" or screen=="title" or id in PAUSE_KEYS or id=="term":
		if id==dest: activate(id,pos)
		return
	if s.mode!=down_mode: return
	if s.mode=="field" and stage.lens25().active() and stage.lens25().drop(pos):return
	if stage.supper.door.release(id,pos):return
	if stage.supper.up(id,pos):return
	if s.mode=="handling" and handling.release(id,pos):return
	if id=="answer_loop" and stage.response.up(id,dest,pos):return
	if s.mode=="study" and id.begins_with("study:"):cases.study.release(id,dest,pos);return
	if cases.witness.active() and cases.witness.release(id,dest,pos):return
	if s.mode=="annex" and environs.desk.up(id,dest,pos): return
	if s.mode=="street" and street.craft.up(id,dest,pos): return
	if s.mode=="rehearse" and s.rehearsal.step=="floor":
		if rehearsals.table.drop(id,dest,pos): return
	if s.mode=="partners" and s.partner.step=="measure":
		if partners.workshop.drop(id,dest,pos): return
	if s.mode=="bench":
		if bench.pockets.up(id,dest,pos):return
		if s.bag.tool=="reading" and bench.reading.release(id,dest,pos):return
		if s.bag.tool=="air" and bench.air.let_go(id,pos):return
		if s.bag.tool=="kept" and bench.kept.release(id,pos):return
		if s.bag.tool=="assay" and bench.assay.release(id,pos):return
		if s.bag.tool=="verdict" and bench.brief.up(id,dest,pos): return
		if s.bag.tool=="dental" and bench.dentistry.release(id,dest,pos): return
		if bench.packet.on() and bench.packet.up(id,dest,pos): return
		if s.bag.tool=="bag" and not bench.packet.on() and bench.specimens.up(id,dest,pos): return
		if s.bag.tool=="reports" and bench.folio.up(id,dest,pos): return
		if s.bag.tool=="gauge" and gauge.up(id,pos): return
		if s.bag.tool=="writes" and bench.counters.up(id,dest,pos,s.bag):return
		if id.begins_with("piece:"):
			if dest.begins_with("dest:") or dest.begins_with("ref:"): activate(dest,pos)
			return
		if s.bag.tool=="slip" and slip.local_jobs.on() and slip.local_jobs.drop(id,pos):return
		if s.bag.tool in ["weigh","slip"] and id in ["slip","rail:curve","rail:launch","rail:dock"]:
			slip.drop(id,pos)
			return
		if s.bag.tool=="optic" and optics.up(id,dest,pos):return
		if s.bag.tool in bench.Cold.PLATES and bench.cold_station(s.bag.tool).release(id,pos,s.bag):return
		if s.bag.tool=="registry" and bench.bow.release(id,dest,pos,s.bag):return
		if id=="wheel" and s.bag.get("tool","")=="valve":gauge.supply.let_go(s.bag)
		if id=="wheel" and bench.drag_drag:
			checkpoint()
			return
	elif s.mode in ["order","dial","sort","link","match"]:
		cases.drop(id,dest,pos)
		return
	elif s.mode=="postal":
		postal.drop(id,dest,pos)
		return
	elif s.mode=="device":
		device.drop(id,dest,pos)
		return
	elif s.mode in ["trace","path"]:
		transit.drop(id,dest,pos)
		return
	elif s.mode in ["grid","overlap"]:
		imprint.drop(id,dest,pos)
		return
	if id==dest: activate(id,pos)

func wheel(dir):
	if shell.panel!="": shell.wheel(dir)
	elif screen=="title" and bay.active:bay.set_time(bay.seconds+.25*dir)
	elif screen=="play":
		if s.mode=="field" and stage.lens25().active():stage.lens25().zoom(stage.lens25().level-dir,mouse)
		elif s.mode=="rehearse" and s.rehearsal.step=="floor": rehearsals.table.turn(dir)
		elif s.mode=="cross": cases.step_page(dir)
		elif s.mode=="talk" and dir<0: shell.open("log")
		elif s.mode=="dial": cases.click("inc" if dir<0 else "dec",mouse)
		elif s.mode=="bench" and s.bag.tool=="gauge" and (s.bag.step==2 or gauge.sidelight.active(s.bag) or gauge.fringe.engaged(s.bag)): gauge.click("g_prev" if dir<0 else "g_next",mouse)
		elif s.mode=="bench" and s.bag.tool=="valve" and gauge.supply.eligible(mouse):bench.click("turn_left" if dir<0 else "turn_right",mouse)
		elif s.mode=="bench" and s.bag.tool=="optic": bench.click("plus" if dir<0 else "minus",mouse)
		elif s.mode=="bench" and s.bag.tool in bench.Cold.PLATES:bench.cold_station(s.bag.tool).key(KEY_PAGEUP if dir<0 else KEY_PAGEDOWN,s.bag)
		elif s.mode=="bench" and bench.dentistry.seals.turnable(s.bag): bench.click("med_next" if dir<0 else "med_prev",mouse)

func go_back():
	if text_hidden:
		text_hidden=false
		return
	if shell.panel!="": shell.back()
	elif screen=="title" and bay.active:bay.leave()
	elif screen=="play" and s.mode=="handling" and handling.leave():return
	elif screen=="play" and s.mode=="path" and transit.desk.back():return
	elif screen=="play" and bench.pockets.back():return
	elif screen=="play" and s.mode=="bench" and s.bag.tool=="body" and bench.slides.go_back(s.bag):return
	elif screen=="play" and s.mode=="bench" and bench.dentistry.seals.turnable(s.bag):bench.click("med_close",mouse);return
	elif screen=="play" and s.mode=="bench" and bench.dentistry.etch.back(s.bag):return
	elif screen=="play" and imprint.rack.up():return
	elif cases.witness.back():return
	elif cases.plait.cancel():return
	elif screen=="play" and s.mode=="bench" and s.bag.tool=="gauge" and gauge.dismiss():return
	elif screen=="play" and s.mode=="annex" and s.annex.stage!="decide": environs.resume()
	elif screen=="title": shell.confirm("quit")
	else: shell.open("pause")

func key_event(code,shift=false):
	if code==KEY_F11: set_fullscreen(not cfg.fullscreen); return
	if shell.panel=="museum" and museum.key(code): return
	if code==KEY_ESCAPE: go_back(); return
	if screen=="title" and shell.panel=="":
		if bay.active and bay.key(code):return
		if not bay.active and code==KEY_H:bay.enter();return
		if bay.active and code in [KEY_I,KEY_F1]:return
	if text_hidden: text_hidden=false; return
	if shell.panel=="fieldlab" and guide.lab.key(code):return
	if shell.panel=="" and (cases.witness.key(code) or cases.plait.key(code)):return
	if shell.panel=="" and stage.response.choose_key(code):return
	if code==KEY_TAB: move_focus(-1 if shift else 1); return
	if code in [KEY_ENTER,KEY_KP_ENTER,KEY_SPACE]:
		if keyboard and focus_id!="" and hots.any(func(h): return h[0]==focus_id): activate(focus_id,center_for(focus_id))
		elif shell.panel=="afters" and afters.playing: afters.advance()
		elif shell.panel=="fates" and rehearsals.fates.playing: rehearsals.fates.advance()
		elif shell.panel!="": shell.accept()
		elif screen=="title": move_focus(1)
		elif s.mode in ["talk","slate"]: activate("next")
		elif s.mode=="field": activate("act")
		elif s.mode=="finish": activate("continue")
		elif s.mode=="bench" and bench.is_ready(): activate("confirm")
		else: move_focus(1)
		return
	if shell.panel!="":
		match code:
			KEY_DOWN,KEY_RIGHT: move_focus(1)
			KEY_UP,KEY_LEFT: move_focus(-1)
			KEY_PAGEUP: shell.wheel(-1)
			KEY_PAGEDOWN: shell.wheel(1)
			KEY_L,KEY_B,KEY_S,KEY_T,KEY_F1: shell.back()
		return
	if screen=="title":
		if code==KEY_I: shell.open("museum"); return
		if code==KEY_F1: shell.open("help"); return
		if code in [KEY_UP,KEY_LEFT]: move_focus(-1)
		elif code in [KEY_DOWN,KEY_RIGHT]: move_focus(1)
		return
	if s.mode=="sort" and cases.flight.key(code):return
	if s.mode=="bench" and s.bag.tool=="reports" and bench.folio.key(code): return
	if s.mode=="bench" and s.bag.tool=="verdict" and bench.brief.wing.key(code,s.bag):return
	if s.mode=="bench" and s.bag.tool=="registry" and bench.bow.key(code,s.bag):return
	if s.mode=="bench" and s.bag.tool=="writes" and bench.counters.key(code,s.bag):return
	if s.mode=="bench" and s.bag.tool=="air" and bench.air.key(code):return
	if s.mode=="bench" and s.bag.tool=="optic" and optics.key(code):return
	if s.mode=="bench" and s.bag.tool in bench.Cold.PLATES and bench.cold_station(s.bag.tool).key(code,s.bag):return
	if s.mode=="bench" and bench.dentistry.seals.turnable(s.bag) and code in [KEY_LEFT,KEY_RIGHT]:
		activate("med_next" if code==KEY_RIGHT else "med_prev")
		return
	if device.port_hearing.active() and device.port_hearing.key(code):return
	if device.flyby.active() and device.flyby.key(code):return
	if cases.sky.active() and cases.sky.key(code):return
	if cases.cash.active() and cases.cash.key(code):return
	if cases.quorum.active() and cases.quorum.key(code):return
	if cases.north.active() and cases.north.key(code):return
	if device.ballots.active() and device.ballots.key(code):return
	if device.scores.active() and device.scores.key(code):return
	if environs.roaming() and environs.lane.key(code): return
	if s.mode=="annex" and environs.desk.key(code): return
	if s.mode=="street" and street.craft.key(code): return
	if s.mode=="rehearse":
		if rehearsals.key(code): return
	if s.mode=="partners" and s.partner.step=="measure" and code in [KEY_LEFT,KEY_RIGHT]:
		if partners.workshop.port.active():move_focus(-1 if code==KEY_LEFT else 1)
		else:activate("ws_minus" if code==KEY_LEFT else "ws_plus")
		return
	if s.mode=="overlap" and not s.temp.review and code in [KEY_LEFT,KEY_RIGHT,KEY_UP,KEY_DOWN]:
		activate({KEY_LEFT:"shiftx:-1",KEY_RIGHT:"shiftx:1",KEY_UP:"shifty:-1",KEY_DOWN:"shifty:1"}[code])
		return
	if s.mode=="field" and code in [KEY_LEFT,KEY_RIGHT,KEY_A,KEY_D] and flow.active().has("bedtray25"):
		stage.cot().shift(-1 if code in [KEY_LEFT,KEY_A] else 1)
		return
	if code in [KEY_UP,KEY_DOWN]: move_focus(1 if code==KEY_DOWN else -1); return
	if code in [KEY_LEFT,KEY_RIGHT]:
		if s.mode=="dial": activate("dec" if code==KEY_LEFT else "inc")
		elif s.mode=="trace": activate("traceleft" if code==KEY_LEFT else "traceright")
		elif s.mode=="bench" and s.bag.tool=="gauge": activate("g_prev" if code==KEY_LEFT else "g_next")
		elif s.mode=="bench" and s.bag.tool=="valve":activate("turn_left" if code==KEY_LEFT else "turn_right")
		elif s.mode!="field": move_focus(-1 if code==KEY_LEFT else 1)
		return
	var shortcuts={KEY_I:"museum",KEY_B:"notes",KEY_L:"log",KEY_T:"tree",KEY_F1:"help",KEY_S:"save",KEY_F5:"save",KEY_F9:"load",KEY_G:"dictionary",KEY_M:"mailbox",KEY_SLASH:"hint"}
	if demo: shortcuts.erase(KEY_M)
	if shortcuts.has(code): activate(shortcuts[code]); return
	if s.mode=="field":
		if code==KEY_Q: stage.scan()
		elif code==KEY_E: activate("act")
		elif code==KEY_R and stage.lens25().active():activate("tablezoom25")
		elif code in [KEY_PAGEUP,KEY_PAGEDOWN] and stage.lens25().active():stage.lens25().zoom(stage.lens25().level+(1 if code==KEY_PAGEUP else -1))
	elif s.mode=="talk":
		if flow.active().has("rim25") and stage.paper_fit().present(s,flow.active()) and code in [KEY_A,KEY_F]:return
		if code in [KEY_1,KEY_2,KEY_3] and flow.active().has("huai25") and stage.poll_room().window(s,flow.active())!="":
			activate("inspect25:"+str(code-KEY_1+1))
			return
		if code==KEY_A: activate("auto")
		if code==KEY_F: activate("fast")
		if code==KEY_H: activate("hide")
	elif code in [KEY_1,KEY_2,KEY_3,KEY_4] and s.mode in ["choice","route","argue"]:
		var index=code-KEY_1
		if s.mode=="route":
			if stage.response.present():
				activate("route:"+str(index))
				return
			if index<s.temp.rank.size(): activate("route:"+str(int(s.temp.rank[index])))
			elif index==3 and s.temp.rank.size()==3: activate("route:3")
		elif index<flow.active().options.size(): activate(("choose:" if s.mode=="choice" else "arg:")+str(index))

func _input(event):
	if not shell: return
	if is_replay and recorder and recorder.driver and not recorder.driver.injected: return
	if event is InputEventKey and event.pressed:
		if event.echo and event.keycode not in [KEY_UP,KEY_DOWN,KEY_LEFT,KEY_RIGHT,KEY_TAB]: return
		pad_active=false
		key_event(event.keycode,event.shift_pressed)
	elif event is InputEventJoypadButton and event.pressed:
		pad_active=true
		handling.vibration=event.device
		if event.button_index==JOY_BUTTON_X and shell.panel=="" and screen=="play" and s.get("mode")=="bench" and s.bag.tool in bench.Cold.PLATES:
			key_event(KEY_F)
			return
		var map={JOY_BUTTON_A:KEY_ENTER,JOY_BUTTON_B:KEY_ESCAPE,JOY_BUTTON_X:KEY_E,JOY_BUTTON_Y:KEY_B,JOY_BUTTON_START:KEY_ESCAPE,JOY_BUTTON_DPAD_DOWN:KEY_DOWN,JOY_BUTTON_DPAD_UP:KEY_UP,JOY_BUTTON_DPAD_LEFT:KEY_LEFT,JOY_BUTTON_DPAD_RIGHT:KEY_RIGHT,JOY_BUTTON_LEFT_SHOULDER:KEY_PAGEUP,JOY_BUTTON_RIGHT_SHOULDER:KEY_PAGEDOWN}
		if map.has(event.button_index): key_event(map[event.button_index])
	elif event is InputEventMouse:
		if event is InputEventMouseButton or event.relative.length()>1.:pad_active=false
		mouse=event.position
		keyboard=false
		hover=at(mouse)
		if event is InputEventMouseMotion: pointer_move(mouse)
		elif event is InputEventMouseButton:
			if event.button_index==MOUSE_BUTTON_LEFT:
				if event.pressed: pointer_down(hover,mouse)
				else: pointer_up(hover,mouse)
			elif event.button_index==MOUSE_BUTTON_RIGHT and event.pressed: go_back()
			elif event.pressed and event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
				wheel(-1 if event.button_index==MOUSE_BUTTON_WHEEL_UP else 1)



var closing=false
# Let the audio mix thread retire active Vorbis decoders before SceneTree exits.
func shutdown(code=0):
	if closing: return
	closing=true
	set_process(false)
	set_process_input(false)
	if vocals:
		vocals.set_process(false)
		vocals.stop_all()
	if sound:
		sound.set_process(false)
		for player in sound.get_children():
			player.stop()
			player.stream=null
		sound.map.clear()
	for i in range(5):
		await get_tree().process_frame
	var start_ms=Time.get_ticks_msec()
	while Time.get_ticks_msec()-start_ms<105 and not OS.has_feature("movie"):
		OS.delay_msec(8)
		await get_tree().process_frame
	get_tree().quit(code)

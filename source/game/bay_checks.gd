extends RefCounted
var g
var tape
var take=""
var frame=0
var verification={"mouse":0,"keys":0,"joy":0,"photos":[],"wrong":0,"pairs":0}
var base
var prev
func _init(parent,game):
	tape=parent
	g=game
	g.cfg.motion=true
	g.cut=0
	tape.qa_start=Time.get_ticks_msec()
	tape.tests.bay=verification
	for v in tape.args:
		if v.begins_with("--plates="):
			var tag=v.get_slice("=",1)
			if tag.is_valid_identifier():
				take=tag+"/"
				DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(tape.root+take))

func photo(id):
	if take!="":
		verification.photos.append(id)
		tape.snap(take+id)

func key(k,joy=false):
	for press in [true,false]:
		var ev
		if joy:
			ev=InputEventJoypadButton.new()
			ev.button_index=k
			verification.joy+=1
		else:
			ev=InputEventKey.new()
			ev.keycode=k
			verification.keys+=1
		ev.pressed=press
		g.get_viewport().push_input(ev,true)
func point(pos,k=-1):
	var ev
	if k<0:ev=InputEventMouseMotion.new()
	else:
		ev=InputEventMouseButton.new()
		ev.button_index=MOUSE_BUTTON_LEFT
		ev.pressed=bool(k)
	ev.position=pos
	ev.global_position=pos
	g.get_viewport().push_input(ev,true)
	verification.mouse+=1
func tap(id):
	var p=g.center_for(id)
	if g.at(p)!=id:return tape.fail("Missing "+id+" found "+g.at(p)+" on "+g.shell.panel)
	point(p)
	point(p,1)
	point(p,0)
func process():
	frame+=1
	var bay=g.bay
	match frame:
		2:base=g.center_for("new");point(base)
		13:
			if g.center_for("new")!=base:return tape.fail("moving target")
			photo("01_front")
		14:key(KEY_DOWN)
		15:
			if not g.keyboard or g.focus_id!="new":return tape.fail("late keyboard focus")
			photo("02_focus")
		16:g.title_time=2.34
		17:g.title_time=2.34;photo("03_first")
		18:g.title_time=3.38;photo("04_second")
		20:tap("bay")
		22:key(KEY_SPACE)
		23:
			if not bay.active or bay.running:return tape.fail("bay not paused")
			photo("05_still")
		24:tap("bay:spot0")
		25:tap("bay:spot2")
		26:
			if bay.lock!=0 or bay.solved.has(true):return tape.fail("should reject two lamps")
			verification.wrong+=1
			photo("06_error")
		27:key(KEY_3)
		28:tap("bay:spot1")
		29:
			if bay.solved.has(true):return tape.fail("need second frame")
			verification.wrong+=2
			photo("07_clue")
		30:point(g.center_for("bay:track"),1)
		31:point(Vector2(566,818))
		32:point(Vector2(566,816),0)
		33:
			if absf(bay.seconds-5.)>.03 or not bay.observed[0]:return tape.fail("cursor left timeline")
			photo("08_silk")
		34:tap("bay:spot1")
		35:
			if not bay.solved[0] or bay.solved[1]:return tape.fail("lamp 1")
			verification.pairs+=1
		36:key(JOY_BUTTON_RIGHT_SHOULDER,true)
		37:
			if bay.seconds!=10. or not bay.observed[1]:return tape.fail("joy jump")
			photo("09_post")
		38:key(JOY_BUTTON_DPAD_DOWN,true)
		39:key(JOY_BUTTON_A,true)
		40:
			if bay.lock!=2:return tape.fail("joy selection")
			key(JOY_BUTTON_DPAD_DOWN,true)
		41:key(JOY_BUTTON_A,true)
		42:
			var profile=g.files.read_protected("profile")
			if not profile.ach.has("twinlight") or not profile.cg.has("baydawn20") or not g.s.is_empty() or not g.files.heads.is_empty():return tape.fail("profile or story")
			verification.pairs+=1
			photo("10_done")
		43:tap("bay:clean")
		44:photo("11_clean")
		45:tap("bay:clean")
		46:key(KEY_ESCAPE)
		48:tap("collection")
		50:tap("album")
		52:tap("view:baydawn20")
		54:
			if g.shell.panel!="picture" or g.shell.album_id!="baydawn20":return tape.fail("gallery")
			photo("12_gallery")
		55,57,59:key(KEY_ESCAPE)
		60:g.cfg.motion=false
		61:key(KEY_H)
		62:
			if bay.running or not bay.active:return tape.fail("motion toggle")
			prev=bay.seconds
		65:
			if bay.seconds!=prev:return tape.fail("record runs when reduced")
			key(KEY_SPACE)
		66:key(KEY_4);key(KEY_1)
		67:tap("bay:next")
		68:key(KEY_2);key(KEY_3)
		69:
			if bay.solved.has(false) or g.files.profile.ach.count("twinlight")!=1 or g.files.profile.cg.count("baydawn20")!=1:return tape.fail("reduced replay")
			verification.pairs+=2
		70:key(JOY_BUTTON_B,true)
		73:tap("new")
		76:
			if g.screen!="play" or g.s.chapter!="001":return tape.fail("new after gallery")
			g.is_dirty=false
			g.flush(true)
			g.enter_title()
		80:
			if not g.files.heads.has(0) or not g.hots.any(func(a):return a[0]=="continue_last"):return tape.fail("no resume")
			photo("13_continue")
		81:tap("continue_last")
		84:
			if g.screen!="play" or g.s.chapter!="001" or g.bay.active:return tape.fail("resume")
			tape.active=false
			tape.write_results()
			print("BAY PASS ",verification)
			g.shutdown(0)
	if frame>132:tape.fail("timeout")


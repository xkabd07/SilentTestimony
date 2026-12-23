extends SceneTree
# Use the actual 0.24 PCK with the 4.8 console. Only opt-in quality slots.
class Prior extends "res://game/tape.gd":
	var copied={}
	var output
	func checkpoint24(s,label):
		var name=s.chapter+"_"+label
		if name in copied:return
		var first=g.files.put(10)
		var path=output.path_join("slot_%s.json"%name)
		if not first or FileAccess.file_exists(path) or DirAccess.copy_absolute(ProjectSettings.globalize_path(g.files.root+"slot10.json"),path)!=OK:
			fail("cannot stage "+name)
			return
		copied[name]=true
	func step(dt):
		if not active:return
		if run<0:
			qa_start=Time.get_ticks_msec()
			output=ProjectSettings.globalize_path("user://quality/showcase/"+g.files.root.trim_suffix("/").get_file()+"/")
			if not g.files.root.begins_with("user://quality/verify/") or g.files.revision!="0.24.0" or DirAccess.dir_exists_absolute(output) or DirAccess.make_dir_recursive_absolute(output)!=OK:
				fail("use unmodified 0.24 PCK, --qa and clean QA folder")
				return
			print("Prior ",output)
			if "--fork-second" in args:run=0
			begin_run()
		for i in 140:
			if not active:return
			var s=g.s
			if "--fork-fixtures" in args:
				var b=g.flow.active()
				if s.mode=="talk" and s.line==0:
					if b.has("reunion"):checkpoint24(s,"reunion_"+b.reunion)
					if b.has("fork"):checkpoint24(s,"origin_"+b.fork)
				if b.has("fork") and s.mode in ["grid","overlap","order","match","dial","cross","link"]:
					checkpoint24(s,"active_"+b.fork)
				if s.mode=="finish" and s.chapter=="100":
					print("FORK FIXTURES 24 ",copied.size()," chapters=",total_chapters+1," actions=",count)
					active=false
					g.shutdown()
					return
				play_action()
				continue
			if s.mode=="talk" and s.line==1:checkpoint24(s,"dialogue")
			if s.mode=="dial":checkpoint24(s,"meter")
			if s.mode=="bench" and s.chapter in ["013","014"] and s.bag.get("tool")=="reading":
				checkpoint24(s,s.temp.pending+str(s.bag.step))
			if s.mode=="talk" and s.chapter in ["008","017","025","036","076","096"] and s.beat in [0,1,16,18] and s.line in [2,5,6,9]:
				checkpoint24(s,"stage"+str(s.beat)+"_"+str(s.line))
			if s.mode=="finish" and s.chapter in ["013","014","096","100"]:checkpoint24(s,"closed")
			if s.mode=="finish" and s.chapter=="100":
				print("FIXTURES 24 ",copied.size()," chapters=",total_chapters+1," actions=",count)
				active=false
				g.shutdown()
				return
			play_action()

func _initialize():
	if "--qa" not in OS.get_cmdline_user_args() or ProjectSettings.get_setting("application/config/version")!="0.24.0":
		quit(2)
		return
	call_deferred("boot")

func boot():
	var game=load("res://main.tscn").instantiate()
	root.add_child(game)
	game.recorder=Prior.new()
	game.recorder.setup(game,OS.get_cmdline_user_args())

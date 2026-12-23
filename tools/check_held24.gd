extends SceneTree
# Runs against an already exported .pck. Only the command sequence of the
# test driver is replaced. The UI, game transitions and validator come from it.
class CurrentHands extends "res://game/hand_audit.gd":
	func test_one(id,number):
		if id!="pair":return super.test_one(id,number)
		var who="b" if number==0 else "j"
		var tag="pair24"+who
		if not start(id):return false
		if not inspect(tag+"open"):return false
		tape.finish_lines()
		if not inspect(tag+"ready"):return false
		tap(who)
		tape.finish_lines()
		tap("leave")
		if not returned(true):return false
		checks.abandon+=1
		g.handling.start(id)
		tape.finish_lines()
		tap(who)
		if not inspect(tag+"actor"):return false
		tape.finish_lines()
		tap("full" if number==0 else "file")
		if not inspect(tag+"overreach"):return false
		tape.finish_lines()
		if g.s.examine.phase!=1 or g.s.examine.actor!=who:return bad("overreach accepted")
		tap("seal")
		if not inspect(tag+"permit"):return false
		tape.finish_lines()
		for wrong in ["annex","stamp"]:
			tap(wrong)
			if not inspect(tag+wrong):return false
			if g.s.examine.phase!=2:return bad("wrong time")
		tap("time")
		if not inspect(tag+"transfer"):return false
		tap("revoke")
		if not inspect(tag+"withdrawn"):return false
		tape.finish_lines()
		if not returned():return false
		if g.s.flags.get("001.touched_pair")!=who or not g.s.flags.get("001.hand_"+who,false):return bad("credit")
		if not g.files.profile.ach.has(g.handling.TROPHY[id]):return bad("pair reward")
		checks["permits"]=checks.get("permits",0)+1
		return true

func _initialize():
	var args=OS.get_cmdline_user_args()
	if "--qa" not in args or "--qa-held" not in args:
		quit(1)
		return
	call_deferred("boot")

func boot():
	var player=load("res://main.tscn").instantiate()
	root.add_child(player)
	if not player.is_test or not player.files.root.begins_with("user://quality/verify/"):
		quit(2)
		return
	player.recorder.hand_tests=CurrentHands.new(player.recorder,player)
	print("HAND AUDIT 24 ",ProjectSettings.get_setting("application/config/version")," ",player.files.root)

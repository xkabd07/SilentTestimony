extends SceneTree
# Samples the live actor renderer at uniformly spaced distances. No camera
# motion, environmental effects or labels over the actor's outline.
class Stage extends Node2D:
	const Actor=preload("res://world/performer.gd")
	var cfg={"motion":true}
	var s={"solo":"b","facing":1,"chapter":"001"}
	var entries={}
	var bench
	var reading
	func spot_from_id(id):return {"id":id,"name":"住户手记"}
	func mark_for(ch,id):return ch+"."+id
	var time=0.
	var rack={}
	var profiles=["sleeprig","articulation","jrig","trig","homerig"]
	var profile=0
	var environs
	var stage
	var is_replay=true
	var subjects=[]
	var poses=[]
	var large=false
	var marking=false
	func _ready():
		texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		environs=self
		stage=self
		bench=self
		reading=self
		for i in 16:
			subjects.append(Actor.new(self))
		for name in profiles+["linen23","glovecels23"]:rack[name]=load("res://art/"+name+".png")
	func number():return 1 if profile==0 else 0
	func in_home():return profile==4
	func position_on(xy):return Vector2(xy[0],xy[1])
	func tex(key):return rack.get(key)
	func _draw():
		var screen=get_viewport_rect().size
		var people=["b","b","j","t","b"]
		var num=3 if large else 6
		var h=minf(screen.y*.472,screen.x/num*1.94)
		var w=screen.x/num
		draw_rect(Rect2(0,0,screen.x,screen.y),Color("99a8ba"))
		poses=[]
		for n in 2:
			var y=(n+.97)*screen.y*.5
			draw_rect(Rect2(0,y,screen.x,screen.y*.015),Color("758897"))
			draw_line(Vector2(0,y),Vector2(screen.x,y),Color("183651"),1.)
			for k in num:
				var i=n*num+k
				var rig=subjects[i]
				rig.reset()
				rig.since_start=5e3
				rig.phase=(i+.5)/(num*2.)
				rig.direct=s.facing
				rig.mix=1.
				rig.was_walking=true
				rig.settling=0.
				time=.869*rig.phase
				var foot=Vector2((k+.5)*w,y)
				if large:
					rig.phase=[.014,.186,.384,.651,.766,.905][i]
				if marking:
					var z=rig.HEIGHT
					var target_height=z*[.23,.385,.47,.59,.67,.805][i]
					var distance=rig.Reach.distance_to_prop(target_height,profiles[profile],"inspect_homebook")*h
					if distance>w*.35:foot.x-=distance-w*.35
					var p=foot+Vector2(distance,-target_height*h/z)
					rig.perform("inspect_homebook",p)
					rig.action=rig.span*.82
					rig.mix=.0
					rig.was_walking=false
					draw_circle(p,6.,Color("952842"))
				rig.draw_actor(foot,h,Color.WHITE,true,people[profile],s.facing)
				poses.append([rig.rig_id,rig.phase,rig.foot_samples,rig.last_hip])
	func clear():
		bench=null
		reading=null
		environs=null
		stage=null
		subjects.clear()

var model
func _initialize():call_deferred("begin")
func begin():
	var a=OS.get_cmdline_user_args()
	var dest=OS.get_environment("ST_REPLAY_ROOT")
	if not DirAccess.dir_exists_absolute(dest) or a.is_empty() or not a[0].is_valid_identifier():
		quit(1)
		return
	var base=dest.path_join(a[0])
	if DirAccess.dir_exists_absolute(base):
		push_error("Not overwriting "+base)
		quit(2)
		return
	DirAccess.make_dir_recursive_absolute(base)
	root.content_scale_mode=Window.CONTENT_SCALE_MODE_DISABLED
	model=Stage.new()
	root.add_child(model)
	var results={}
	for j in model.profiles.size():
		if "--short" in a and not j in [0,1]:continue
		model.profile=j
		for n in 3:
			var label=model.profiles[j]+["_cycle","_step","_reach"][n]
			model.large=n!=0
			model.marking=n==2
			model.queue_redraw()
			await process_frame
			await RenderingServer.frame_post_draw
			var img=root.get_texture().get_image()
			if img.save_png(base.path_join(label+".png"))!=OK:quit(3);return
			results[label]=model.poses
			print(label, " ",img.get_size())
	FileAccess.open(base.path_join("fixtures.json"),FileAccess.WRITE).store_string(JSON.stringify(results))
	model.clear()
	quit(0)

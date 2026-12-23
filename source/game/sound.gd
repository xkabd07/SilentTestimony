extends Node
var g
var map={}
var tracks=[]
var fx_pool=[]
var ambience=[]
var voice=""
var room=""
var pointer=0
var current_song=0
var current_ambient=0
var levels=[0.,0.,0.,0.]
var targets=[0.,0.,0.,0.]
var suspended=false
var next_drop=1.8
var last_drop=9.
var muted=false
var contact_tally={}
const BEDS=["theme","home","sea","after","noir","lab","pulse","trial","hush","abyss","assembly","signalnight","inside","rain","machine","leafwind","quay","citywind"]

func setup(game):
	g=game
	for i in range(16):
		var pl=AudioStreamPlayer.new()
		add_child(pl)
		if i<2: tracks.append(pl)
		elif i<4: ambience.append(pl)
		else: fx_pool.append(pl)
	update_settings()

func get_clip(id):
	if not map.has(id):
		var path="res://audio/"+id+".ogg"
		if not ResourceLoader.exists(path): return null
		var sound=load(path)
		if sound is AudioStreamOggVorbis: sound.loop=id in BEDS
		map[id]=sound
	return map[id]

func update_settings():
	if not g: return
	var cfg=g.files.profile.settings
	AudioServer.set_bus_volume_db(0,linear_to_db(maxf(.0001,float(cfg.volume))))
	AudioServer.set_bus_mute(0,muted or cfg.volume<.001)

func set_scene(id):
	var am="inside"
	if id in ["mealport","yard","street","tower","title","loft","blackout","kitchen","duo2","rainledge25"]: am="rain"
	if id in ["feeport","orbit","cargo","well","relay","morgue","lab","clinic","archive","root","observatory","transit","deep","audit"]: am="machine"
	if id in ["garden","duo4","theatre4","theatre5"]: am="leafwind"
	if id in ["dawn","harbor","duo7","rationbay25","fishglass","gazette","theatre1","theatre6"]: am="quay"
	if id in ["city","border","duo8","theatre2"]: am="citywind"
	if id in ["duo3","theatre3"]: am="machine"
	if id.begins_with("arc") and g.street and g.street.active(): am=g.street.current().map.air
	if am==room: return
	room=am
	current_ambient=1-current_ambient
	blend(ambience,am,current_ambient,2)

func blend(which,id,idx,off):
	if muted: return
	targets[off+1-idx]=0.
	var pl=which[idx]
	var clip=get_clip(id)
	if not clip:
		targets[off+idx]=0.
		return
	if pl.stream!=clip or not pl.playing:
		pl.stream=clip
		pl.volume_db=-75.
		levels[off+idx]=0.
		pl.play()
	targets[off+idx]=1.

func music(id):
	if id==voice: return
	voice=id
	current_song=1-current_song
	blend(tracks,id,current_song,0)

func fx(id,volume=1.0,pitch=1.):
	if muted: return
	var sound=get_clip(id)
	if g.is_replay and id.ends_with("22"):
		if not sound:push_error("未导入触物音效 "+id)
		else:contact_tally[id]=contact_tally.get(id,0)+1
	if sound==null: return
	var player=fx_pool[pointer]
	pointer=(pointer+1)%fx_pool.size()
	player.stream=sound
	player.volume_db=linear_to_db(maxf(.0001,volume*float(g.cfg.fx)))
	player.pitch_scale=pitch
	player.play()

func _process(delta):
	if not g or g.cfg.is_empty(): return
	for i in range(4):
		var pl=tracks[i] if i<2 else ambience[i-2]
		if not pl.playing: continue
		levels[i]=move_toward(levels[i],targets[i],delta*(.52 if i<2 else .75))
		var v=levels[i]*(float(g.cfg.music) if i<2 else float(g.cfg.amb))
		pl.volume_db=linear_to_db(maxf(.0001,v*(.55 if suspended else 1.)*(g.vocals.duck if g.vocals else 1.)))
		if levels[i]<=.0001 and targets[i]==0.: pl.stop()
	if not g.s.is_empty() and g.screen=="play" and not suspended and g.gauge:
		var g1=g.gauge.supply
		if g.s.chapter!="001" or g.s.beat!=2 or g.s.get("key","")=="room_entry":
			last_drop=9.
			next_drop=1.8
			return
		var b=g.s.get("bag",{})
		if b.get("tool","")=="gauge":
			last_drop=9.
			next_drop=1.8
			g1.tick_drain(delta)
			return
		last_drop+=delta
		if b.get("tool","")=="valve" and g1.closed(b):
			next_drop=1.8
			return
		next_drop-=delta
		if next_drop<=0:
			last_drop=0.
			next_drop=2.51+sin(g.time*.33)*.32
			fx("water",.60,.96)

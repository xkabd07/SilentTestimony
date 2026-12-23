extends Node
# Per-line authored text is the immutable playback key. Missing or rejected takes stay unvoiced.
var g
var index={}
# Spoken roles are text-only in this edition. Only on-device notices
# with a matching, already recorded line can be auditioned, by opt-in.
var current=""
var preview=""
var timer=-1.
var player
var sample
var duck=1.
var plays=0
var log_plays=0

func setup(game):
	g=game
	var records=g.files.read_json("res://data/voices.json")
	for key in records:
		if key in ["e407fb09248b923dcc","66d65a368e602aac51","b46cc26bed1981e0f1"] and records[key].get("actor","")=="s":index[key]=records[key]
	player=AudioStreamPlayer.new()
	sample=AudioStreamPlayer.new()
	add_child(player)
	add_child(sample)

func stop_all():
	stop_line()
	stop_preview()

func stop_line():
	current=""
	timer=-1.
	player.stream_paused=false
	player.stop()

func stop_preview():
	sample.stop()
	preview=""

func keycode(who,quote):
	var actor=g.flow.names_back.get(who,who)
	if actor=="智核": actor="s"
	if actor=="许其安": actor="老许"
	if actor=="" or actor=="n" or not quote: return ""
	var key=(actor+"|"+quote).sha256_text().left(18)
	return key if index.has(key) else ""

func line(who,quote,delay):
	stop_line()
	if g.is_test or g.sound.muted or g.fast or not g.cfg.voiced or g.cfg.dialogue<=.001: return
	current=keycode(who,quote)
	if current!="": timer=maxf(.01,delay)

func busy():
	return current!="" and (timer>=0. or player.playing)

func moving():
	return active_mouth(current,player)

func active_mouth(token,channel):
	if not channel.playing or token=="" or not index.has(token): return false
	var v=index[token].lips
	if v.is_empty(): return false
	var seconds=channel.get_playback_position()+AudioServer.get_time_since_last_mix()-AudioServer.get_output_latency()
	var frame=clampi(int((seconds+.028)*30.),0,v.length()-1)
	var cutoff=6+int(sin(seconds*29.)>.50)*4
	return "0123456789abcdef".find(v[frame])>=cutoff

func start(id,channel):
	if not index.has(id): return false
	var path="res://voices/"+id+".ogg"
	if not ResourceLoader.exists(path): return false
	channel.stream=load(path)
	if not channel.stream: return false
	channel.stream.loop=false
	channel.volume_db=linear_to_db(maxf(.0001,float(g.cfg.dialogue)))
	channel.play()
	return true

func listen(id):
	if id!="" and preview==id and sample.playing:
		stop_preview()
		return
	stop_preview()
	if g.cfg.dialogue<.001: g.notify("请先在设置里调高人声音量。"); return
	if start(id,sample):
		preview=id
		log_plays+=1

func _process(dt):
	if not g or not g.shell: return
	if sample.playing and g.shell.panel not in ["log","museum","settings","cast","voices"]:
		stop_preview()
	player.stream_paused=g.shell.panel!=""
	if current!="":
		if g.screen!="play" or g.s.get("mode","")!="talk" or not g.cfg.voiced or g.cfg.dialogue<.001:
			stop_line()
		elif timer>=0 and g.shell.panel=="":
			timer-=dt
			if timer<=0:
				timer=-1.
				if start(current,player): plays+=1
				else: stop_line()
	var loud=sample.playing or (player.playing and not player.stream_paused)
	duck=move_toward(duck,.57 if loud else 1.,dt*(3.8 if loud else .92))
	for chan in [sample,player]:
		if chan.playing: chan.volume_db=linear_to_db(maxf(.0001,float(g.cfg.dialogue)))

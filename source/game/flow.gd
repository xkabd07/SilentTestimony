extends RefCounted
# Runtime story interpreter. All mutable narrative state lives in g.s and survives save/load.
var g
var first_script={}
var timer=0.
var visible=0.
var text_time=0.
var used_before=false
var char_time=0.
var speech_clock=-1.
var lit_time=0.
var last_actor=""
var lead_delay=0.
var cfg_time=0.
var last_line=""
var names={"b":"白序","j":"纪行舟","x":"白栩","l":"陆原","t":"谭峻","w":"老廖","s":"智核","n":"","清洁员颜雯":"颜雯"}
var roles={"b":"因果证据重建师","j":"星际条约监察官","x":"港区信号维护员","l":"织女三号 · 返航人","t":"望津治安署 · 警正","w":"第三殡仪馆 · 馆员","s":"本地记录","n":""}
var names_back={"白序":"b","纪行舟":"j","白栩":"x","谭峻":"t","陆原":"l","老廖":"w"}

func _init(game):
	g=game
	first_script=g.files.read_json("res://data/ch1.json")

func fresh(ch="001",carry=false):
	var old=g.s
	var book=g.files.books[ch]
	g.s={"chapter":ch,"beat":-1,"mode":"begin","bg":book.bg,"date":book.date,"clock":"04:40" if ch=="001" else "","loc":book.loc,"music":"noir","shot":"","key":"","who":"n","mood":"calm","quote":"","line":0,"dialogue":[],"after":"next","face":{"b":"calm"},"other":"","bag":{},"temp":{},"ev":{},"links":[],"flags":{},"log":[],"decisions":[],"trust":0,"play":0.0,"bad":0,"notes":[],"ledger":{},"vol":int(book.vol),"stage_x":.40,"facing":1,"mark":"", "hints":0,"found":[],"start_from":ch,"saved_chapters":[],"chapter_time":0.,"focuses":[]}
	var s=g.s
	s.director=g.routes.director.empty()
	# Old saves inside 028 had their mailbox after the bridge. Never
	# renumber a live player's beat to satisfy a new directing choice.
	if ch=="028":s["mail_before_bridge"]=true
	if ch=="033":s["mail_during_wait25"]=true
	if ch in ["044","047","048"]:s["after_hearing25"]=true
	# Neither an evacuation nor the rescue is a place to read messages.
	# The old 029 layout delivered this reply on the bridge. Only carry
	# the request one chapter across an actual new-layout transition.
	if ch=="029":
		s["quiet_receipt25"]=true
	elif ch=="030" and carry and old.get("chapter","")=="029" and old.get("quiet_receipt25",false):
		s["quiet_receipt25"]=true
	s.arches={}
	s.mail={}
	s.outings={}
	s.fates={}
	s.walks={}
	s.explored={}
	s.arc_results={}
	s.traces={}
	s.prior_links={}
	if carry and not old.is_empty():
		for key in ["play","flags","trust","ledger","decisions","saved_chapters","start_from","found","director","traces","prior_links","arches","arc_results","mail","outings","fates","walks","explored"]:
			s[key]=old.get(key,s[key])
		if not old.ev.is_empty():
			s.ledger[old.chapter]=old.ev.duplicate(true)
			s.prior_links[old.chapter]=old.links.duplicate(true)
		s.traces[old.chapter]=old.log.duplicate(true)
		s.chapter_time=s.play
	if g.routes.variant(s)!=book:
		book=g.routes.variant(s)
		s.loc=book.loc
		s.date=book.date
		s.bg=book.bg
	g.files.unlock(ch)
	g.in_play()
	g.stage.reset_scene()
	if ch=="001":
		next()
	else:
		s.mode="slate"
		timer=0.
		s.music=["","noir","sea","abyss","signalnight","hush","assembly","abyss","trial"][s.vol]
		g.sound.music(s.music)
		g.sound.set_scene(s.bg)
		g.sound.fx("shift")
		g.checkpoint()

func signature(value={}):
	var s=g.s if value.is_empty() else value
	var ch=s.get("chapter","")
	if not g.files.books.has(ch): return ""
	if not g.environs.history_ok(s) or not s.get("annex",{}) is Dictionary: return "invalid"
	if not g.optics.valid(s):return "invalid"
	if not g.bench.Cold.valid(s):return "invalid"
	if not g.bench.Morning.valid(s):return "invalid"
	if not g.stage.supper.valid(s):return "invalid"
	if s.has("mail_during_wait25") and (ch!="033" or not s.mail_during_wait25 is bool):return "invalid"
	if s.has("after_hearing25") and (ch not in ["044","047","048"] or not s.after_hearing25 is bool):return "invalid"
	if s.has("mail_before_bridge") and (ch!="028" or not s.mail_before_bridge is bool):return "invalid"
	if s.has("quiet_receipt25") and (ch not in ["029","030"] or not s.quiet_receipt25 is bool):return "invalid"
	var a=g.routes.compile(s)
	# Some isolated QA fixtures stage an alternate location without playing the
	# preceding fifty chapters. Only the dedicated fixtures omit the history.
	var fixture=g.is_test and s.get("start_from","001")!="001" and not s.flags.has("050.appeal_event") and not "050" in s.get("saved_chapters",[])
	if not fixture and not g.routes.Appeal.valid(s,a.size()):return "invalid"
	var signature_held=g.handling.signature(s,a.size())
	if signature_held=="invalid":return "invalid"
	if signature_held!="":
		# Validate the desk we will actually return to, not just the detour.
		var outer=s.duplicate(false)
		g.handling.put_back(outer)
		var parent=signature(outer)
		if parent=="" or parent=="invalid":return "invalid"
		return signature_held+"/"+parent
	if not s.get("annex",{}).is_empty():
		if not g.environs.valid(s): return "invalid"
		var q=s.annex
		return "interior1/"+str(q.id)+"/"+q.stage+"/"+q.key+"/"+str(int(q.inside))+"/"+str(q.choice)
	if not s.get("walk",{}).is_empty():
		if not g.street.valid(s): return "invalid"
		return "walk1/"+s.walk.src+"/"+s.walk.step+"/"+str(s.walk.host)+"/"+str(s.walk.missing)
	if not s.get("rehearsal",{}).is_empty():
		if not g.rehearsals.valid(s): return "invalid"
		return "table1/"+s.rehearsal.src+"/"+s.rehearsal.step+"/"+str(s.rehearsal.path)
	if not s.get("partner",{}).is_empty():
		if not g.partners.valid(s): return "invalid"
		return "split1/"+s.partner.src+"/"+s.partner.step+"/"+str(s.partner.get("key",""))
	if s.beat<0: return ch+"-entry"
	if s.beat>=a.size(): return ch+"-done"
	var b=a[int(s.beat)]
	if not g.stage.paper_fit().valid(s,b):return "invalid"
	if not g.imprint.survey.valid(s,b):return "invalid"
	if not g.postal.loom().valid(s,b):return "invalid"
	if not g.bench.bow.valid(s,b):return "invalid"
	if not g.bench.press_case.valid(s,b):return "invalid"
	if not g.bench.counters.valid(s,b):return "invalid"
	if not g.bench.brief.wing.valid(s,b):return "invalid"
	if not g.cases.chrono.valid(s,b) or not g.cases.minutes.valid(s,b):return "invalid"
	if not g.cases.berth.valid(s,b):return "invalid"
	if not g.cases.sky.valid(s,b):return "invalid"
	if not g.cases.pulses.valid(s,b):return "invalid"
	if not g.cases.cash.valid(s,b):return "invalid"
	if not g.cases.quorum.valid(s,b):return "invalid"
	if not g.cases.north.valid(s,b):return "invalid"
	if not g.cases.flight.valid(s,b):return "invalid"
	if not g.cases.exposures.valid(s,b):return "invalid"
	if not g.cases.writ.valid(s,b):return "invalid"
	if not g.cases.study.valid(s,b):return "invalid"
	if not g.cases.well.valid(s,b):return "invalid"
	if not g.cases.folios.valid(s,b) or not g.cases.transfer.valid(s,b):return "invalid"
	if not g.gauge.valid(s) or not g.gauge.underside.valid(s):return "invalid"
	if not g.bench.pockets.valid(s) or not g.bench.reading.valid(s,b):return "invalid"
	if not g.bench.kept.valid(s,b) or not g.bench.dentistry.seals.valid(s,b):return "invalid"
	if not g.bench.assay.valid(s,b) or not g.device.reader.valid(s,b) or not g.device.clinic.valid(s,b):return "invalid"
	if not g.transit.desk.valid(s,b):return "invalid"
	if not g.device.path_clock.valid(s,b):return "invalid"
	if not g.device.port_hearing.valid(s,b):return "invalid"
	if not g.device.flyby.valid(s,b):return "invalid"
	if not g.device.ballots.valid(s,b):return "invalid"
	if not g.device.scores.valid(s,b):return "invalid"
	if not g.slip.rail.valid(s) or not g.slip.local_jobs.valid(s,b):return "invalid"
	if not g.cases.witness.valid(s,b) or not g.cases.plait.valid(s,b):return "invalid"
	return (str(int(s.beat))+str(b.type)+str(b.get("id",""))+str(b.get("key",""))+str(b.get("goal",""))).sha256_text().left(12)

func restored():
	var s=g.s
	g.handling.reset()
	timer=.42
	if not s.has("outings"): s.outings={}
	if not s.has("fates"): s.fates={}
	if not s.has("walks"): s.walks={}
	g.street.craft.reset()
	g.street.cached=""
	g.rehearsals.table.reset()
	g.partners.workshop.recover()
	s.beat=int(s.beat)
	s.line=int(s.line)
	s.vol=int(s.vol)
	s.trust=int(s.trust)
	s.facing=int(s.facing)
	var room=active().get("recover_room25",[])
	if room.size()==4 and s.mode in ["talk","link","transition","order","field","bench","argue","choice","postal","sort","match","study","path","cross","dial","route","device","trace","grid","overlap"]:
		s.bg=room[0]
		s.loc=room[1]
		s.date=room[2]
		s.clock=room[3]
	elif room.size()==2 and s.mode in ["talk","link","transition"]:
		s.bg=room[0]
		s.loc=room[1]
	var trip=active()
	if trip.get("privacy25",false) and s.mode in ["talk","bench"] and s.temp.get("pending","") in ["roster","route"]:
		s.loc="槐安 · 长明厅限阅席"
	if trip.has("watch_room25") and s.flags.get("042.watch",0)==1:
		s.bg=trip.watch_room25[0]
		s.loc=trip.watch_room25[1]
	if trip.has("rim25") and g.stage.paper_fit().present(s,trip):g.stage.paper_fit().begin()
	if trip.has("huai25"):g.stage.poll_room().reset_playback(true)
	# Rebuild a cut inside a conversation without replaying its sound or
	# revealing the room at the end of the scene. Preserve legacy slots.
	if s.mode=="talk" and room.size()==4 and (trip.get("type","")=="talk" or (trip.has("crossing25") or trip.has("arrival25")) and s.dialogue==trip.get("done",[])):
		for line in range(s.line+1):
			var at=str(line)
			if trip.get("switches",{}).has(at):s.bg=trip.switches[at]
			if trip.get("places",{}).has(at):s.loc=trip.places[at]
			if trip.get("dates",{}).has(at):s.date=trip.dates[at]
			if trip.get("clocks25",{}).has(at):s.clock=trip.clocks25[at]
	if s.chapter=="025":
		if trip.get("id","")=="delay" and s.mode in ["device","talk"]:
			s.date=trip.date
			s.clock="09:50" if s.mode=="talk" and s.line>=3 else trip.time
	g.stage.reset_scene()
	g.cases.drag_node=-1
	g.cases.north.reset()
	g.cases.well.reset()
	g.cases.drag_show=false
	g.cases.witness.reset()
	g.cases.plait.reset()
	g.cases.transfer.reset()
	g.cases.folios.init()
	g.cases.minutes.init()
	g.cases.flight.init()
	g.cases.exposures.init()
	g.cases.sky.cancel()
	g.cases.berth.cancel()
	g.cases.writ.init()
	g.cases.study.recover()
	g.bench.drag_drag=false
	g.bench.assay.reset()
	g.bench.kept.reset()
	if s.chapter=="039" and s.loc=="槐安 · 长明厅" and s.bg=="hall":s.bg="gingkohall"
	if s.chapter=="097" and s.bg=="tower":s.bg="signalspine"
	g.bench.reading.recover()
	g.device.reader.recover()
	g.device.port_hearing.reset()
	g.device.clinic.recover()
	g.device.path_clock.reset()
	g.device.ballots.reset()
	g.device.scores.recover()
	if s.chapter in ["075","080"] and (active().get("bg","") in ["tugstern","claimport"] or (s.bg=="yard" and s.loc in ["望津 · 旧港北船坞","津渡七号 · 事故甲板","北船坞 · 临时理赔台","旧港区 · 津渡七号临时理赔台"])):
		s.bg="tugstern" if s.chapter=="075" else "claimport"
		if s.mode=="bench" and s.temp.get("pending","") in g.bench.assay.dock.KEYS:g.bench.assay.prepare()
	if s.chapter=="006" and (active().get("bg","")=="mintdeck" or (s.bg=="lab" and s.loc in ["锚检站 · 同型台实验室","锚检站 · 隔罩实验位"])):
		s.bg="mintdeck"
		if s.mode=="bench" and s.temp.get("pending","") in g.bench.assay.TEACH:g.bench.assay.prepare()
	if s.chapter=="012" and (active().get("bg","")=="mandateroom" or (s.bg=="court" and s.loc in ["身份法庭 · 归并庭","归并庭 · 原件质证桌"])):
		s.bg="mandateroom"
		if s.mode=="bench" and s.temp.get("pending","") in g.bench.assay.COURT:g.bench.assay.prepare()
	if s.chapter=="008" and active().get("bg","")=="assayhall":
		s.bg="assayhall"
		if s.mode=="bench" and s.temp.get("pending","") in g.bench.assay.ORDER:g.bench.assay.prepare()
	if s.chapter=="008" and s.bg=="lab" and s.loc=="锚检站 · 证据复核室":s.bg="assayhall"
	g.bench.folio.reset()
	g.bench.press_case.prepare(s.bag,true)
	g.bench.specimens.reset()
	g.bench.cold_reset(s.bag)
	g.bench.air.restore(s.bag)
	g.bench.pockets.resume()
	g.bench.counters.reset(s.bag)
	g.bench.bow.begin(s.bag,true)
	g.bench.dentistry.reset()
	g.bench.brief.reset()
	if s.bag.get("tool","")=="verdict": g.bench.brief.normalise(s.bag)
	g.gauge.restore()
	g.bench.circuit.restore()
	g.optics.clear_drag()
	if g.optics.active():g.optics.start()
	g.slip.reset()
	if s.chapter=="001" and s.mode in ["field","bench","talk","cross","link","choice"]:
		var where=active().get("route_title","")
		if where in ["两联缴费单","没有送到的热饭"]:
			s.bg="feeport" if where=="两联缴费单" else "mealport"
			if s.mode=="bench" and g.slip.local_jobs.known(s.temp.get("pending","")):
				s.bag.tool="slip"
				g.slip.local_jobs.start_object()
			if s.shot=="lurecord" and where=="两联缴费单":s.shot="heshift"
	g.environs.restored()
	if not g.is_test: g.cabinet.restore(s)
	g.transit.dragging=false
	g.postal.recover()
	if s.mode=="path": g.transit.desk.reset(active())
	if s.mode in ["grid","overlap"]: g.imprint.recover()
	g.sound.music(s.music)
	g.sound.set_scene(s.bg)
	if s.mode=="talk":
		g.stage.directing.recover()
		g.stage.supper.on_line(true)
		char_time=2.5 if s.shot=="messpair25" and s.line==7 else .0
		if s.shot in ["cg_home","cg_lastmeal"]:char_time=3.5
		if trip.has("canal25") or s.chapter=="001" and s.key in ["wake","room_entry"]:char_time=3.
		if trip.has("dock25") or (s.chapter=="057" and int(trip.get("shore25",-1)) in [2,7]) or (s.chapter in ["059","060","061","062"] and trip.has("shore25")):
			# Resume with the same receipt/door the completed caption describes.
			char_time=3.
		speech_clock=-1.
		lead_delay=.0
		visible=0. if g.stage.supper.waiting() else s.quote.length()
		last_actor=s.who
		last_line=(s.chapter+"|"+s.dialogue[s.line]).sha256_text().left(16)
		used_before=g.files.profile.read.has(last_line)
	text_time=0.
	g.checkpoint()

func active():
	var s=g.s
	if s.is_empty() or not g.files.books.has(s.chapter): return {}
	if g.handling.active():return {}
	if g.environs.active(): return g.environs.field_data()
	if g.street.active(): return g.street.field_data() if s.mode=="field" else {}
	if g.partners.active() and s.partner.step=="explore": return g.partners.active_field()
	var a=g.routes.compile(s)
	return a[int(s.beat)] if s.beat>=0 and s.beat<a.size() else {}

func switch_bg(id,loc=""):
	if loc!="": g.s.loc=loc
	if id=="" or id==g.s.bg: return
	g.s.bg=id
	g.s.other=""
	g.s.face={"b":"calm"}
	g.stage.reset_scene()
	g.sound.set_scene(id)
	g.fade_cut()
	if id=="morgue": g.s.stage_x=.60
	elif id=="cargo": g.s.stage_x=.235
	elif id=="feeport": g.s.stage_x=.386
	elif id=="mealport": g.s.stage_x=.315
	else: g.s.stage_x=.36

func next():
	var s=g.s
	s.beat+=1
	s.key=""
	s.mark=""
	s.shot=""
	s.erase("remote")
	s.dialogue=[]
	s.temp={}
	s.bag={}
	s.mode="transition"
	clear_timing()
	g.auto_hover=""
	g.current_hint=""
	g.reset_focus()
	if s.beat>=g.routes.compile(s).size() and not g.routes.extend(s):
		finish()
		return
	var b=active()
	if b.has("watch_room25") and s.flags.get("042.watch",0)==1:
		switch_bg(b.watch_room25[0],b.watch_room25[1])
	elif b.has("bg"): switch_bg(b.bg,b.get("loc",""))
	elif b.has("loc"): s.loc=b.loc
	if b.has("time"): s.clock=b.time
	if b.has("date"): s.date=b.date
	if b.has("music"): s.music=b.music
	if s.vol==3 and s.music in ["pulse","sea"] and s.bg in ["well","deep","orbit"]: s.music="abyss"
	if s.music in ["noir","pulse"] and s.bg in ["relay","observatory","blackout","tower"]: s.music="signalnight"
	if s.vol>=4 and s.music in ["trial","lab"] and s.bg in ["audit","court","hall"]: s.music="assembly"
	if b.has("cue"): g.sound.fx(b.cue)
	g.sound.music(s.music)
	g.sound.set_scene(s.bg)
	s.key=b.get("key","")
	var kind=b.type
	if kind=="return":
		if b.get("result","")!="":
			s.arc_results[b.arc]=b.result
			s.log.append([b.name,b.result,s.loc])
			g.notify(b.name+"    /    "+b.result)
		next()
		return
	elif kind=="talk":
		if b.has("reunion"):
			s.arc_results[b.reunion+".return"]=s.chapter
			g.notify("回访    /    "+b.headline)
		if b.has("callback"):
			s.director.trail.append([s.chapter,b.callback,b.headline])
			g.notify("委托回访    /    "+b.headline)
		if b.has("cg"): set_shot(b.cg)
		talk(b.lines)
	elif kind=="get":
		obtain(b)
		if s.chapter=="001" and b.id=="contract" and g.environs.begin(3): return
		if s.chapter=="001" and b.id=="gap" and g.street.invite("next"): return
		next()
		return
	elif kind=="if":
		var chosen=int(s.flags.get(s.chapter+"."+b.id,0))
		if chosen!=int(b.index):
			next()
			return
		if b.has("item"): obtain(b.item)
		talk(b.lines)
	elif kind=="echo":
		if s.chapter=="008" and b.id=="006.copy":
			switch_bg("lab","锚检站 · 交接窗")
			s.clock="清晨"
		var flag=b.id if "." in b.id else s.chapter+"."+b.id
		var chosen=clampi(int(s.flags.get(flag,0)),0,b.branches.size()-1)
		talk(b.branches[chosen])
	elif kind=="slate":
		s.mode="slate"
		g.sound.fx("shift")
	elif kind=="field":
		s.mode=kind
		s.temp={"seen":[],"pending":"","goal":b.goal}
		if b.has("entry_x25"):
			s.stage_x=float(b.entry_x25)
			s.facing=-1
		if b.get("bg","") in ["loft","kitchen"]:
			var entrance={"013":.631,"091":.616,"100":.548}.get(s.chapter,-1.)
			if entrance>0.:
				s.stage_x=entrance
				s.facing=-1
		for e in b.spots:
			if e.get("optional",false): s.director.extra+=1
		if s.chapter=="001" and b.get("bg","") in ["loft","morgue"] and g.environs.begin(1 if b.bg=="loft" else 2): return
		g.stage.begin_field()
	elif kind in ["link","match","sort"] and b.has("study"):
		g.cases.study.open(b.study)
	elif kind=="bench":
		g.bench.begin(b.tool)
	elif kind=="delivery":
		g.letters.file_end(b)
		next()
		return
	elif kind=="postal":
		g.postal.begin(b)
	elif kind=="choice":
		s.mode=kind
		if (b.has("arc") or b.has("mail")) and b.has("style"): s.temp=g.routes.recommend(b)
		g.sound.fx("prompt")
	else:
		g.cases.start(b)
	g.checkpoint()

func set_shot(id):
	if g.has_tex(id):
		g.s.shot=id
		if not g.stage.directing.uses(id):g.files.mark_cg(id)
		g.stage.shot_age=0.
		g.fade_cut(.32)
	else: g.s.shot=""

func key_line(k,after="next"):
	g.s.key=k
	talk(first_script.get(k,[]),after)

func talk(lines,after="next"):
	var s=g.s
	s.dialogue=lines
	s.ensemble=[]
	# An empty room or a call has no carry-over portrait. Bystanders
	# only stay if the line set actually contains them.
	if s.chapter=="001" and not g.environs.active() and not g.handling.active():
		var heard=[]
		for row in lines:
			var k=row.get_slice("|",0)
			if k not in ["s","n","b"]:heard.append(names_back.get(k,k))
		if s.other not in heard:s.other=""
		if s.key=="registry":
			s.other=""
			s.shot=""
	if s.chapter!="001" or g.partners.active() or g.street.active() or g.environs.active() or s.key.begins_with("visit_"):
		for row in lines:
			var key=row.get_slice("|",0)
			key=names_back.get(key,key)
			if key=="许其安": key="老许"
			if key not in ["n","s"] and key not in s.ensemble: s.ensemble.append(key)
		# A previous interlocutor is never silently carried into a different cut.
		if s.other not in s.ensemble: s.other=""
		if s.key=="reunion" and s.other not in ["b","j"]: s.other=""
	s.after=after
	s.line=0
	s.mode="talk"
	g.reset_focus()
	if lines.is_empty(): complete_talk()
	else: set_line()

func clear_timing():
	timer=0.
	text_time=0.
	char_time=0.
	g.hint_depth=0

func set_line():
	var s=g.s
	var b=active()
	if b.get("canal25","")=="a01" and b.get("shore25",-1)==3 and s.line==3:g.files.mark_cg("quaykey25")
	if s.chapter=="090" and b.get("lab25",-1)==8 and s.line==3:g.files.mark_cg("dutykey25")
	if s.chapter=="094" and b.get("threshold25",-1)==12 and s.line==10:g.files.mark_cg("stillroom25")
	if s.chapter=="062" and b.get("shore25",-1)==13 and s.line==0 and s.dialogue==b.get("done",[]):g.files.mark_cg("foursleeves25")
	if s.chapter=="071" and b.get("dock25",-1)==5 and s.line==2 and s.dialogue==b.get("lines",[]):g.files.mark_cg("oldanswer25")
	if s.chapter=="066" and b.get("dock25",-1)==6 and s.line==1 and s.dialogue==b.get("done",[]):g.files.mark_cg("rememberlight25")
	if s.chapter=="065" and b.get("dock25",-1)==3 and s.line==4 and s.dialogue==b.get("lines",[]):g.files.mark_cg("namecuff25")
	if s.chapter=="063" and b.get("dock25",-1)==0 and s.line==0 and s.dialogue==b.get("lines",[]):g.files.mark_cg("shoeberth25")
	if s.chapter=="062" and b.get("shore25",-1)==15 and s.line==7 and s.dialogue==b.get("lines",[]):g.files.mark_cg("eastpair25")
	if b.has("huai25"):g.stage.poll_room().reset_playback()
	if s.chapter=="051" and b.get("shore25",-1)==5 and s.line==0:g.files.mark_cg("jiangward25")
	if s.chapter=="054" and b.get("shore25",-1)==10 and s.line==3:g.files.mark_cg("supperfold25")
	if s.chapter=="056" and b.get("shore25",-1)==11 and s.line==5:g.files.mark_cg("coachcall25")
	if s.chapter=="057" and b.get("shore25",-1)==7 and s.line==3:g.files.mark_cg("staystep25")
	if s.chapter=="058" and b.get("shore25",-1)==17 and s.line==1:g.files.mark_cg("twobowls25")
	if s.chapter=="058" and b.get("intercept25",false) and b.get("shore25",-1)==3 and s.line==0 and s.dialogue==b.done:g.files.mark_cg("stepdown25")
	if s.chapter=="059" and b.get("invite25",false) and s.line==1:g.files.mark_cg("tomorrow25")
	if s.chapter=="061" and not b.get("intercept25",false) and b.get("shore25",-1)==4 and s.line==7:g.files.mark_cg("firstslip25")
	if s.chapter=="059" and not b.get("intercept25",false) and b.get("shore25",-1)==0 and s.line==0:g.files.mark_cg("visitorpane25")
	if s.chapter=="050" and b.get("huai25",-1)==14 and s.line==0:g.files.mark_cg("homepass25")
	if s.chapter=="046" and b.get("huai25",-1)==6 and s.line==0:g.files.mark_cg("stoneproof25")
	if b.has("registry25vote") and s.dialogue==b.done and s.line==0:
		g.files.mark_cg("lastballot25")
		g.sound.fx("scan",.51)
		g.fade_cut(.21)
	if b.has("registry25vote") and s.dialogue==b.done and s.line==3:g.sound.fx("tick",.62)
	var parts=s.dialogue[int(s.line)].split("|",true,2)
	if b.get("clocks25",{}).has(str(int(s.line))):s.clock=b.clocks25[str(int(s.line))]
	if parts.size()!=3:
		push_error("Bad speaker format: "+s.chapter+" / "+str(s.beat))
		parts=PackedStringArray(["n","calm",s.dialogue[int(s.line)]])
	if s.chapter=="042" and b.get("huai25",-1)==6 and s.line==0 and b.get("done",[])==s.dialogue:
		g.sound.fx("train",.49)
	if b.get("type","")=="talk" or (b.has("arrival25") and b.get("done",[])==s.dialogue):
		if b.get("cuts",{}).has(str(int(s.line))): set_shot(b.cuts[str(int(s.line))])
		if b.get("until",-1)==s.line and s.shot!="":
			s.shot=""
			g.fade_cut(.24)
		if g.stage.directing.uses(s.shot):g.stage.directing.collect(s.shot)
		var frame=str(int(s.line))
		if b.has("remote") and b.remote.has(frame):
			s.remote=b.remote[frame]
			s.other=""
		if b.get("unpair",[]).any(func(index):return int(index)==s.line):
			s.other=""
			s.erase("remote")
		if b.get("switches",{}).has(frame): switch_bg(b.switches[frame])
		if b.get("dates",{}).has(frame): s.date=b.dates[frame]
		if b.get("places",{}).has(frame): s.loc=b.places[frame]
		if b.get("sound_on",{}).has(frame): g.sound.fx(b.sound_on[frame],.82)
		if b.get("switch_at",-1)==s.line:
			switch_bg(b.switch_bg,b.switch_loc)
	g.environs.shot()
	if s.chapter=="001" and s.key=="paper" and s.line==0: s.loc="旧港公寓   /   窗边工作台"
	if s.chapter=="001" and s.key=="salt" and s.line==2:s.loc="旧港公寓  /  家"
	if s.key=="registry" and s.line==3: g.sound.fx("signal")
	if s.chapter=="001":g.stage.supper.on_line()
	if s.key=="knock" and s.line==2: g.sound.fx("paper",.7)
	if s.key=="knock" and s.line==4: g.sound.fx("step",.48)
	if s.key=="opening" and s.line==2: g.sound.fx("train",.48)
	if s.chapter=="001" and s.key=="rail" and s.line==3: switch_bg("foyer","第三殡仪馆  /  门厅")
	if s.key=="visitor" and s.line==1: g.fade_cut(.17)
	if s.key=="closing" and s.line==1: g.sound.fx("tick",.38)
	s.who=names_back.get(parts[0],parts[0])
	s.mood=parts[1]
	if s.chapter=="001" and b.get("type","")=="cross":
		var face={"w":"liaorecord","l":"lurecord","何盛然":"heshift"}.get(b.who,"")
		var look=s.who==b.who or s.who=="n"
		if look and s.shot!=face: set_shot(face)
		elif not look and s.shot==face: set_shot("")
	if s.chapter=="001" and b.get("key","")=="keeper" and b.get("type","")=="talk":
		if s.line in [0,4]: set_shot("liaorecord")
		if s.line==2: set_shot("")
	s.quote=parts[2]
	if b.get("type","")=="field" and s.chapter in ["097","100"]:
		var cut=g.stage.directing.kept_cut(s)
		if cut!="":
			if s.shot!=cut:
				set_shot(cut)
				g.sound.fx("focus" if cut=="caseheart" else "indigochime",.58)
			g.stage.directing.collect(cut)
		elif s.shot in ["caseheart","hookcouple"]:s.shot=""
	if s.chapter=="075" and b.get("type","")=="field" and s.temp.get("pending","")=="base":
		if s.line==0 and "四张测量纸条" in s.quote:
			set_shot("draftiron")
			g.stage.directing.collect("draftiron")
			g.sound.fx("pocketseam",.59)
		elif s.shot=="draftiron":
			s.shot=""
			g.fade_cut(.28)
	if s.chapter=="008" and b.get("type","")=="sort" and s.line==2 and "纪行舟的笔" in s.quote:
		set_shot("niboffer")
		g.stage.directing.collect("niboffer")
		g.sound.fx("pencil",.53)
	if s.chapter=="001" and b.get("type","")=="talk" and b.get("route_title","") in ["两联缴费单","没有送到的热饭"]:
		var shot=""
		if s.bg=="feeport":
			if s.flags.has("001.rpnotice"):
				if s.line==0:g.sound.fx("placard",.69)
				if s.line==1:shot="freenote"
			elif s.line==0:shot="spareseat"
		elif s.bg=="mealport" and s.flags.has("001.rlmeal") and s.line==0:
			shot="mealwalk" if s.flags["001.rlmeal"]==0 else "mealhold"
			g.sound.fx("mealrise",.44)
		if shot!="":
			set_shot(shot)
			g.stage.directing.collect(shot)
		elif s.shot in ["spareseat","freenote","mealwalk","mealhold"]:
			s.shot=""
			g.fade_cut(.25)
	if s.chapter=="001" and s.bg=="cargo" and b.get("route_title","")=="交接中失踪的盒子":
		if b.type=="dial" and s.line==0:
			set_shot("twinprint")
			g.stage.directing.collect("twinprint")
			g.sound.fx("pencil",.5)
		if b.type=="talk" and s.flags.has("001.rkstamp"):
			if s.line==0:
				set_shot("loaderhand")
				g.stage.directing.collect("loaderhand")
				g.sound.fx("dockreturn",.78)
			elif s.line==1:
				s.shot=""
				g.fade_cut(.25)
			elif s.line==2:
				g.sound.fx("wheelhome",.82)
				g.fade_cut(.21)
	if s.who=="许其安": s.who="老许"
	var distant=""
	if b.has("deposition25") and b.deposition25.has(s.who):
		distant=s.who
		s.other=""
	if b.has("channel") and s.dialogue==b.get("lines",[]):
		for v in b.channel:
			if v[0]<=s.line and s.line<=v[1]:distant=v[4]
			if s.line==int(v[0]) or s.line==int(v[1])+1:s.other=""
	if s.who not in ["n","s"]:
		s.face[s.who]=s.mood
		if s.who!="b" and s.who!=distant and s.get("remote","")!=s.who and not (s.chapter=="001" and s.key=="registry"):s.other=s.who
	if s.who!=last_actor and s.who not in ["n","s"]:
		lit_time=0.
		last_actor=s.who
	last_line=(s.chapter+"|"+s.dialogue[int(s.line)]).sha256_text().left(16)
	used_before=g.files.profile.read.has(last_line)
	visible=s.quote.length() if g.cfg.instant and not g.stage.supper.waiting() else 0.
	text_time=0.
	char_time=0.
	speech_clock=.0
	lead_delay=g.cut*.45
	g.vocals.line(s.who,s.quote,lead_delay)
	s.log.append([names.get(s.who,s.who),s.quote,s.loc])
	if s.log.size()>3500: s.log.pop_front()
	g.sound.fx("type",.23,1.10 if s.who=="s" else .88 if s.who=="b" else 1.0)
	if b.has("rim25") and g.stage.paper_fit().present(s,b):g.stage.paper_fit().begin()

func mark_read():
	g.cabinet.read(g.s)
	if last_line!="":
		g.files.profile.read[last_line]=true
		g.files.dirty=true

func advance():
	var s=g.s
	if s.mode=="slate":
		next()
		return
	if s.mode!="talk": return
	if g.stage.supper.before_next():return
	if s.chapter=="041" and g.stage.paper_fit().present(s,active()):
		if not g.stage.paper_fit().ready():
			g.stage.paper_fit().tap("rim:glass")
			return
		s.temp.erase("rim25")
		g.reset_focus()
	if visible<s.quote.length():
		visible=s.quote.length()
		speech_clock=-1.
		text_time=0.
		return
	mark_read()
	s.erase("tray22")
	g.vocals.stop_line()
	if g.handling.stow_before_next():return
	if s.chapter=="025" and s.after=="next" and active().get("walk_after_line",-1)==s.line and g.street.invite("line"): return
	s.line+=1
	if s.line>=s.dialogue.size():
		complete_talk()
	else:
		set_line()
		if s.line%5==0: g.checkpoint()

func complete_talk():
	var s=g.s
	var previous=s.key
	if s.chapter=="001" and previous=="salt":g.files.earn("salt")
	s.dialogue=[]
	s.shot=""
	s.quote=""
	s.key=""
	clear_timing()
	g.reset_focus()
	if s.after=="next" and previous=="shut_end" and s.chapter=="012" and g.cases.study.open("custody"):return
	if s.after=="next" and g.environs.reply(previous): return
	match s.after:
		"handwork": g.handling.after_talk()
		"annex": g.environs.finish_talk()
		"next": next()
		"field": g.stage.return_field()
		"bag": g.bench.reopen_bag()
		"gauge": g.gauge.finish()
		"gauge_stow": g.gauge.stow()
		"resume_bench": s.mode="bench"
		"cross": s.mode="cross"
		"partners": g.partners.after_talk()
		"street": g.street.after_talk()
		"rehearse": g.rehearsals.after_talk()
		"verdict": s.mode="bench"
		"cases": s.mode=active().type
		_: next()
	g.checkpoint()

func record_decision(b,i,ask,label,value,labels,extra={}):
	var s=g.s
	var info={"id":b.id,"key":s.chapter+"."+b.id,"index":int(i),"labels":labels,"scene":s.loc,"time":s.play,"kind":b.type,"relation":s.trust+value}
	info.merge(extra,true)
	info["pin"]=g.branches.take_code()
	s.decisions.append([s.chapter,ask,label,value,info])

func choose(i):
	var b=active()
	var s=g.s
	if b.type!="choice" or i<0 or i>=b.options.size(): return
	g.branches.store_point()
	var opt=b.options[i]
	var value=int(opt.get("delta",0))
	s.flags[s.chapter+"."+b.id]=i
	if b.has("mail"): g.letters.decide(b,i)
	elif b.has("arc") and b.has("style"): g.routes.arc_choice(b,i)
	else:
		var tag=s.chapter+"."+b.id
		var tags=g.routes.director.TAGS.get(tag,"")
		if tags.length()==b.options.size():
			var goals=[]
			for c in tags: goals.append({"policy":"oplq".find(c)})
			g.routes.invitations.learn(s,goals,i)
		g.routes.director.mark(s,tag,i)
	var labels=[]
	for item in b.options: labels.append(item.label)
	record_decision(b,i,b.ask,opt.label,value,labels,{"arc":b.get("arc",""),"step":b.get("node_id",""),"tag":b.get("arc_title",""),"mail":b.get("mail",""),"place":b.get("prefix","")})
	s.log.append(["选择",opt.label,s.loc])
	s.trust+=value
	if value!=0: g.notify("纪行舟    /    "+("协作更默契" if value>0 else "保留分歧"))
	elif s.chapter=="001" and b.id=="keeper": g.notify("老廖    /    "+("愿意补述" if i==0 else "签字确认"))
	s.key=opt.get("key","")
	g.sound.fx("link")
	talk(opt.lines)
	g.checkpoint()

func obtain(e,quiet=false):
	var s=g.s
	if e.id in s.ev: return
	var source=e.get("source",s.loc)
	var c={"id":e.id,"name":e.name,"source":source,"note":e.note,"kind":e.get("kind","现场"),"loc":s.loc,"date":s.date+"  "+s.clock,"time":s.play,"person":e.get("person",""),"certainty":e.get("certainty",""),"chapter":s.chapter,"at":s.beat}
	if e.has("carrier"): c["carrier"]=e.carrier
	if e.has("unread"):
		c.note=e.unread
		c["after_study"]=e.note
	if s.mode=="bench" and g.bench.reading.active() and s.temp.get("pending","")==e.id and g.bench.reading.ready():g.bench.reading.attach(c)
	if s.chapter=="001" and g.optics.active() and g.optics.ready():g.optics.Print.attach(s,c)
	if s.chapter=="001" and s.mode=="bench" and s.bag.get("tool","") in g.bench.Cold.PLATES:g.bench.Cold.attach(s,c)
	if s.chapter=="001" and s.mode=="bench" and s.bag.get("tool")=="air":g.bench.air.attach(c)
	if s.chapter=="001" and e.id=="twins":g.bench.bow.attach_to(c)
	if s.chapter=="001" and e.id=="p7":g.bench.press_case.attach(c)
	if s.chapter=="001" and e.id=="writes":g.bench.counters.attach(c)
	if s.chapter=="001" and e.id=="local":preload("res://world/enamel_file.gd").bind(s,c)
	if g.bench.kept.active() and s.temp.get("pending","")==e.id and g.bench.kept.ready():g.bench.kept.stamp(c)
	if s.chapter=="075" and e.id=="base" and s.bag.get("tool","")=="assay" and g.bench.assay.ready():
		var berth=g.bench.assay.dock
		c.station_mm=berth.stored(s.bag)
		var pair=berth.reseat.record(s.bag)
		if not pair.is_empty():
			c["remeasure"]=pair
			c["study"]="前右垫脚换了照明角度，两次间隙均为 2.3 毫米。只记今天看得见的缝口。"
	s.ev[e.id]=c
	g.cabinet.evidence(c)
	if s.chapter=="001":
		if s.ev.has("rpreceipt") and s.ev.has("rpcounter") and s.ev.has("rpadd"):g.files.earn("dryfold")
		if s.ev.has("rlplate") and s.ev.has("rlstub") and s.ev.has("rlcab"):g.files.earn("nightmeal")
	if e.get("optional",false): s.director.discovered+=1
	s.log.append(["取证",c.name+"   /   "+source,s.loc])
	if not quiet:
		g.sound.fx("clue")
		g.notify("已收录   /   "+c.name)
	if s.chapter=="001" and s.ev.has("palm") and s.ev.has("seal") and s.ev.has("boots"): g.files.earn("full")

func finish():
	var s=g.s
	if s.chapter=="050":g.routes.Appeal.file(s,g.routes.compile(s).size())
	g.cabinet.chapter(s.chapter)
	s.mode="finish"
	if not g.files.profile.complete.has(s.chapter):
		g.files.profile.complete.append(s.chapter)
		g.files.dirty=true
	if not s.saved_chapters.has(s.chapter): s.saved_chapters.append(s.chapter)
	match s.chapter:
		"001": g.files.earn("sign")
		"012": g.files.earn("arc")
		"087": g.files.earn("night")
		"100":
			g.letters.close_run()
			g.afters.seal()
			g.rehearsals.fates.seal()
			g.files.profile.runs+=1
			if not g.files.profile.has("ends"): g.files.profile.ends=[]
			if not g.files.profile.ends.has(s.director.end): g.files.profile.ends.append(s.director.end)
			g.files.dirty=true
			g.files.earn("ending")
	var done=0
	for k in g.files.profile.complete:
		if g.files.books.has(k) and g.files.books[k].get("side",0)>0: done+=1
	if done>=18: g.files.earn("side")
	g.files.unlock(following())
	if g.partners.later_due(): return
	g.auto=false
	g.fast=false
	g.sound.fx("stamp")
	g.files.flush()
	g.checkpoint()

func following():
	if g.demo: return ""
	var id=g.s.chapter
	if id=="090" or id=="096": return id+"a"
	return "%03d"%(int(id.left(3))+1) if id!="100" else ""

func process(dt):
	timer+=dt
	var s=g.s
	s.play+=dt
	if s.mode=="slate":
		var length=4.3
		if s.chapter=="001" and g.cfg.motion:
			g.stage.cinema().advance(timer,dt)
			length+=g.stage.cinema().START
		if timer>length:advance()
	if s.mode!="talk":
		g.fast=false
		return
	lit_time+=dt
	var before=char_time
	char_time+=dt
	if g.stage.supper.step(before,char_time,dt):return
	if s.chapter=="035" and s.mode=="talk" and active().has("mending25"):
		g.stage.mend().cue(int(active().mending25),int(s.line),before,char_time)
	if s.chapter=="040" and s.line==3 and g.stage.poll_room().window(s,active())=="relay":
		g.stage.poll_room().cue()
	if s.chapter=="028" and s.line in [6,8] and active().get("shaft25","")=="tape" and g.cfg.motion:
		if s.line==6:
			for sound in [[.64,.38,1.16],[.98,.17,1.23],[1.115,.11,1.27]]:
				if before<sound[0] and char_time>=sound[0]:g.sound.fx("tick",sound[1],sound[2])
		elif before<1.69 and char_time>=1.69:g.sound.fx("tick",.27,.86)
	if s.chapter=="090" and s.line==1 and active().get("lab25",-1)==8 and g.cfg.motion and before<1.04 and char_time>=1.04:
		g.sound.fx("tick",.42,1.04)
	if s.shot=="cg_home" and g.cfg.motion:
		if s.line==7 and before<1.12 and char_time>=1.12:g.sound.fx("tick",.23,1.18)
		if s.line==8 and before<1.87 and char_time>=1.87:g.sound.fx("paper",.32,.82)
	if s.chapter=="056" and s.line==5 and s.get("loc","")=="宁川 · 北线返程公交" and g.cfg.motion:
		if before<.22 and char_time>=.22:g.sound.fx("paper",.29,1.18)
		if before<.87 and char_time>=.87:g.sound.fx("tick",.17,.92)
	if s.shot=="cg_lastmeal" and s.line==8 and g.cfg.motion:
		if before<.94 and char_time>=.94:g.sound.fx("bowl",.21,1.12)
	if s.shot=="messpair25" and s.line==7 and g.cfg.motion:
		if before<.62 and char_time>=.62:g.sound.fx("paper",.17,1.27)
		if before<1.4 and char_time>=1.4:g.sound.fx("pocketseam",.16,1.14)
	if s.chapter=="001" and s.key in ["wake","room_entry"]:
		g.stage.cinema().home_sounds25(s,before,char_time)
	if s.shot=="coauthor20" and s.line==5 and g.cfg.motion:
		if before<.46 and char_time>=.46:g.sound.fx("paperweight",.31,1.12)
		if before<1.69 and char_time>=1.69:g.sound.fx("pocketseam",.4,1.16)
	if s.shot=="waterleaf20" and s.line==7 and g.cfg.motion:
		if before<3.05 and char_time>=3.05:g.sound.fx("paperweight",.43,.94)
		if before<3.86 and char_time>=3.86:g.sound.fx("pocketseam",.47,1.24)
	if lead_delay>0:
		lead_delay-=dt
		return
	if speech_clock>=.0 and s.mode=="talk":speech_clock+=dt
	if visible<s.quote.length():
		visible+=dt*float(g.cfg.speed)
	elif s.mode=="talk":
		text_time+=dt
	if g.fast and (not g.cfg.skip_read or used_before) and char_time>.09:
		visible=s.quote.length()
		advance()
	elif g.auto and not g.vocals.busy() and text_time>float(g.cfg.delay)+s.quote.length()*.065:
		advance()

extends RefCounted
# Captures originate in this build's viewport. Test slots use a different user:// folder.
var g
var root="user://quality/"
var tick=0
var time=0.
var args=[]
var job="title"
var previous=""
var frame=0
var events=[]
var ending=false
var active=true
var snaps=0
var driver
var interior_tests
var gallery_tests
var reading_tests
var room_tests
var bay_tests
var hand_tests

func capture_space25(target):
	var drive=target.left(3).to_lower()
	if drive not in ["c:/","d:/"]:return false
	var volume=DirAccess.open(drive)
	return volume and volume.get_space_left()>(151 if drive=="c:/" else 51)*1073741824

func setup(game,argv):
	g=game
	args=argv
	# Direct only ephemeral screen captures outside user:// when the
	# local QA tool requests it. Do not move or redirect actual saves.
	var output=OS.get_environment("ST_REPLAY_ROOT").replace("\\","/").simplify_path()
	if ("--qa" not in args and ("--showcase" in args or "--inspect" in args)) or "--qa-bay" in args or "--qa-rooms" in args or ("--qa-readings" in args and Array(args).any(func(x):return x.begins_with("--plates="))):
		if output.is_absolute_path() and output.get_file()=="frames" and output.get_base_dir().get_file()=="qa" and not "://" in output:
			root=output+"/"
	var created=DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(root))
	if created!=OK:
		push_error("Cannot create capture folder "+root)
		active=false
		g.shutdown(3)
		return
	print("REPLAY ARTIFACTS ",root)
	if "--inspect" in args: job="inspect"
	if "--qa" in args: job="qa"
	if "--showcase" in args: job="showcase"
	if job=="showcase":
		driver=preload("res://game/screenplay.gd").new(g)
		driver.setup(self,args)
	if job=="qa":
		g.cfg.instant=true
		g.cfg.motion=false
		g.cfg.help=false
		g.is_dirty=true
		g.sound.muted=true
		g.sound.update_settings()
	print("RUN ",job," / ",OS.get_name()," ",Engine.get_version_info().string," / ",g.get_viewport_rect().size," / ",OS.get_user_data_dir())

func snap(id):
	if DisplayServer.get_name()=="headless": return
	await RenderingServer.frame_post_draw
	var img=g.get_viewport().get_texture().get_image()
	if img and not img.is_empty():
		var p=root+id+".png"
		var n=img.save_png(p)
		snaps+=1
		print("CAPTURE ",id," ",img.get_size()," ",n)
	else: push_error("Empty viewport "+id)

func step(dt):
	if not active: return
	tick+=1
	time+=dt
	if driver:
		driver.step(dt)
		return
	if job=="qa":
		if "--qa-import23" in args:
			active=false
			preload("res://game/check_upgrade23.gd").new().run(g)
			return
		if "--qa-held" in args:
			if not hand_tests:hand_tests=preload("res://game/hand_audit.gd").new(self,g)
			hand_tests.process()
		elif "--qa-bay" in args:
			if not bay_tests:bay_tests=preload("res://game/bay_checks.gd").new(self,g)
			bay_tests.process()
		elif "--qa-rooms" in args:
			if not room_tests:room_tests=preload("res://game/room_checks.gd").new(self,g)
			room_tests.process()
		elif "--qa-readings" in args:
			if not reading_tests:reading_tests=preload("res://game/reading_checks.gd").new(self,g)
			reading_tests.process()
		elif "--qa-nooks" in args:
			if not interior_tests: interior_tests=preload("res://game/nook_checks.gd").new(self,g)
			interior_tests.process()
		elif "--qa-museum" in args:
			if not gallery_tests:gallery_tests=preload("res://game/museum_checks.gd").new(self,g)
			gallery_tests.process()
		elif "--qa-invite" in args: check_invitation()
		elif "--qa-street" in args: check_street()
		elif "--qa-rehearsal" in args: check_rehearsal()
		elif "--qa-split" in args: check_split()
		else: qa()
	if job=="inspect":
		if tick==50: snap("title")
		if tick==57: g.start_game()
		if tick==90: snap("slate")
		if tick==100: g.flow.advance()
		if tick==162: snap("opening")
		if tick==174:
			g.cfg.help=false
			g.cfg.instant=true
			while g.s.mode=="talk": g.flow.advance()
		if tick==216: snap("startwalk")
		if tick==220: g.stage.input("spot:leak",Vector2.ZERO)
		if tick in [226,229,232,236,240,245,250,256,268,275,282,288,293,300,306,312,318,324,330]: snap("walk"+str(tick))
		if tick==337:
			g.s.mode="field"
			g.s.stage_x=.53
			g.stage.begin_field()
			g.stage.input("spot:heater",Vector2.ZERO)
		if tick in [344,351,360,370,376,382,387,394,400]: snap("kneel"+str(tick))
		if tick==412:
			print("INSPECTION ",snaps)
			active=false
			g.shutdown()

# Structural runs deliberately use the same command handlers with known answers.
# These tests exercise authored branching and state, not unaided human solve time.
var run=-1
var count=0
var previous_key=""
var stuck=0
var exercised={}
var savechecks={}
var total_chapters=0
var operations=0
var tests={}
var plan=[]
var intended=-1
var qa_start
var failures=[]
var checked={}
var cont=""
var post_branches={}
var post_checks={}
var validated_pins={}
var decision_before={}

var current_choice=0
var marked={}
var last_checkpoint=""
const ACCEPT_KEY=(11<<24)|(7<<10)|3

func fail(msg):
	var line=str([run,count,g.s.get("chapter",""),g.s.get("beat",-1),g.s.get("mode","")])+" "+str(msg)
	print("FAIL ",line)
	failures.append(line)
	active=false
	write_results()
	g.shutdown(2)

func write_results():
	var path="structural"
	for name in ["held","bay","rooms","nooks","street","rehearsal","invite","split","museum","tools","readings"]:
		if "--qa-"+name in args: path+="_"+name; break
	var f=FileAccess.open(root+path+".json",FileAccess.WRITE)
	f.store_string(JSON.stringify({"counts":exercised,"completed":total_chapters,"events":count,"records":plan,"saves":savechecks.keys(),"failures":failures,"tests":tests,"milliseconds":Time.get_ticks_msec()-qa_start},"  "))
	f.close()

func same(a,b,p=""):
	if typeof(a) in [TYPE_FLOAT,TYPE_INT] and typeof(b) in [TYPE_FLOAT,TYPE_INT]:
		if absf(a-b)<=1.e-11: return true
		print("numeric difference ",p," ",a," ",b)
		return false
	if typeof(a)!=typeof(b): return false
	if a is Array or a is Dictionary:
		if a.size()!=b.size(): return false
		for key in (a.keys() if a is Dictionary else range(a.size())):
			if b is Dictionary and not b.has(key): return false
			if not same(a[key],b[key],p+"/"+str(key)): return false
		return true
	return a==b

func roundtrip(name):
	if savechecks.has(name): return
	var snap_state=g.files.normalized(g.s.duplicate(true))
	var signature=g.flow.signature()
	if not g.files.put(11): fail("slot 11 write failed"); return
	if not g.files.resume(11): fail("slot 11 resume failed "+name); return
	for k in ["mode","chapter","beat","line","flags","director","links","bag","temp","ev","partner","outings","rehearsal","fates","walk","walks","annex","explored","examine"]:
		if k not in snap_state and k not in g.s: continue
		if not same(g.s[k],snap_state[k],k):
			if JSON.stringify(g.s[k])!=JSON.stringify(snap_state[k]):
				fail("save drift "+name+"/"+k+" "+str(g.s[k]).left(135)+" <> "+str(snap_state[k]).left(135))
				return
	if signature!=g.flow.signature(): fail("lost signature "+name); return
	savechecks[name]=true

func test_policy():
	var d=g.routes.director
	var cnt=0
	for h in range(16):
		for m in range(16):
			for l in range(16):
				if d.window((h<<24)+(m<<10)+l): cnt+=1
	tests["gate_hits_4096"]=cnt
	if cnt!=1 or not d.window(ACCEPT_KEY): fail("rare window imbalance")
	var sample=[.5,.5,.5,.5,.5,.5,.5,.5,.5,.5,.25,.25,.25,.25]
	var v=d.forward(sample)
	tests["neutral"]=v
	var refs="res://../qa/route_reference.json"
	if not OS.has_feature("editor"): return
	var f=FileAccess.open(ProjectSettings.globalize_path("res://").path_join("../qa/route_reference.json"),FileAccess.READ)
	if not f: return
	var rows=JSON.parse_string(f.get_as_text())
	var delta=0.
	for row in rows:
		var guess=d.forward(row.x)
		for i in range(4): delta=maxf(delta,absf(guess[i]-row.p[i]))
	tests["numerical_parity"]=delta
	tests["vectors"]=rows.size()
	if delta>.00005: fail("runtime inference mismatch")

func check_aftermath(s):
	var keys=g.afters.decode(s)
	if keys.size()!=8: fail("incomplete finale choices "+str(keys));return
	var raw=s.flags.duplicate(true)
	if not g.afters.decode({"chapter":"100","mode":"finish","flags":{}}).is_empty(): fail("invented choices"); return
	var counter=0
	for vol in g.afters.rows:
		var gate=g.afters.rows[vol].keys
		for branch in ["00","01","10","11"]:
			var f=raw.duplicate(true)
			f[gate[0]]=int(branch[0])
			f[gate[1]]=int(branch[1])
			var result=g.afters.decode({"chapter":"100","mode":"finish","flags":f})
			if result.get(vol,"")!=branch: fail("aftermath wrong code "+vol);return
			for v in keys:
				if v!=vol and result[v]!=keys[v]: fail("crossed independent decisions");return
			f.erase(gate[1])
			if g.afters.decode({"chapter":"100","mode":"finish","flags":f}).has(vol): fail("invented second flag"); return
			counter+=1
	if run==0:
		g.activate("afters")
		if g.shell.panel!="afters" or g.afters.deck.size()!=8: fail("no epilogue deck");return
		for v in keys:
			g.activate("afcard:"+v)
			g.activate("after_read")
			if not g.afters.playing or g.afters.code!=v+keys[v]: fail("missing scene");return
			for i in range(245):
				if not g.afters.playing: break
				g.activate("after_next")
			if not g.files.profile.after_read.has(v+keys[v]): fail("lost played vignette");return
		g.activate("back")
		if g.shell.panel!="" or not same(raw,g.s.flags): fail("aftermath state leak");return
	if not tests.has("epilogues"): tests.epilogues=[]
	tests.epilogues.append({"run":run,"keys":keys,"local_routes":counter,"no_default":true})

func audit_appeal():
	var s=g.s
	if not g.routes.Appeal.requested(s):return
	if not s.director.has("appeal"):fail("appeal entry missing");return
	var width=g.routes.compile(s).size()
	var index=6+s.beat-width if s.chapter=="050" else 7
	var done=index>=6
	if s.director.gate!=done or not g.routes.Appeal.valid(s,width):
		fail("appeal certificate wrong at "+str([index,s.mode,s.after,s.director.appeal]));return
	var key="appeal%02d"%index
	if index in [2,3,4] and s.mode=="talk" and s.after=="next":key+="success"
	if savechecks.has(key):return
	roundtrip(key)
	if not active:return
	s=g.s
	if not tests.has("custody50"):tests.custody50={"legacy":[],"blocked":0,"pin":false}
	var audit=tests.custody50
	var copy=s.duplicate(true)
	copy.director.gate=not done
	if g.flow.signature(copy)!="invalid":fail("unchecked early or lost route");return
	audit.blocked+=1
	if index>=2:
		var missing=s.duplicate(true)
		g.routes.Appeal.papers(missing).erase("right")
		if g.flow.signature(missing)!="invalid":fail("missing limitation accepted");return
		audit.blocked+=1
	if index>=3:
		var broken=s.duplicate(true)
		broken.director.appeal.checks[0]="dial:09"
		if g.flow.signature(broken)!="invalid":fail("misread time accepted");return
		audit.blocked+=1
	var legacy=g.files.read_protected("slot11")
	legacy.meta.version="0.19.0"
	legacy.session.director.erase("appeal")
	legacy.session.director.gate=true
	if not g.files.write_protected("slot10",legacy) or not g.files.resume(10) or not same(g.s.director,s.director):fail("legacy appeal load "+key);return
	audit.legacy.append(key)
	if index==7 and "--pins" in args:
		for n in range(g.s.decisions.size()):
			var choice=g.s.decisions[n]
			if choice[4].get("id","")=="appeal_event":
				var prior=g.branches.former(n)
				if prior.is_empty() or prior.director.gate or prior.director.has("appeal") or prior.flags.get("050.appeal_event",0)!=-1 or prior.ev.has("summary"):fail("contaminated appeal rollback");return
				audit.pin=true
		if not audit.pin:fail("lost appeal pin")

func begin_run():
	run+=1
	if run>=8:
		tests["letter_branches"]=post_branches
		tests["letter_nodes"]=post_checks.size()
		tests["branch_recoveries"]=validated_pins.size()
		if total_chapters!=816: fail("chapter count")
		print("QA PASS ",count," actions / ",total_chapters," chapter playthroughs / ",savechecks.size()," slot restores / ",tests)
		write_results()
		active=false
		g.shutdown()
		return
	g.start_game()
	g.s.director.seed=ACCEPT_KEY if run in [4,5,6,7] else 0
	intended=run if run<4 else (run-4)%3
	current_choice=0
	marked={}
	print("QA ROUTE ",run," at ",count)

func qa():
	if run<0:
		qa_start=Time.get_ticks_msec()
		test_policy()
		begin_run()
	for k in range(180):
		if not active: return
		play_action()
		if count>500000: fail("action budget"); return

func capture_alternate_entry(s):
	if not (s.chapter in ["050","051","079","084","092"] and s.beat==0 and s.mode=="talk" and s.line==0):return true
	var id="entry"+s.chapter
	if tests.has(id):return true
	if not g.files.root.begins_with("user://quality/verify/") or (int(s.chapter)>50 and not s.director.gate):return false
	var dest="user://quality/showcase/"+g.files.root.trim_suffix("/").get_file()+"/"
	var base=ProjectSettings.globalize_path(dest)
	if DirAccess.make_dir_recursive_absolute(base)!=OK:return false
	if not g.files.put(8) or not g.files.write_protected("profile",g.files.profile):return false
	for pair in [["slot08.json",id+".json"],["profile.json",id+"_profile.json"]]:
		var to=base.path_join(pair[1])
		if FileAccess.file_exists(to) or DirAccess.copy_absolute(ProjectSettings.globalize_path(g.files.root+pair[0]),to)!=OK:return false
	tests[id]=dest
	print("QA alternate entry ",s.chapter," ",dest)
	return true

func play_action():
	if run==4 and g.s.get("chapter","") in ["050","051"]:
		audit_appeal()
		if not active:return
	count+=1
	if g.s.is_empty(): fail("empty state"); return
	var s=g.s
	var b=g.flow.active()
	var t=s.temp
	if run==4 and "--entry-alternate" in args and not capture_alternate_entry(s):
		fail("alternate QA entry "+s.chapter)
		return
	var key=s.chapter+"/"+str(s.beat)+"/"+s.mode+"/"+str(s.line)+"/"+str(s.bag.get("tool",""))+"/"+str(t.get("stage",-1))
	if g.cases.sky.active():key+=str(t.optical25)
	if g.cases.berth.active():key+=str(t.berth25)
	if s.mode=="study":key+="/"+g.cases.study.serial()
	if g.cases.flight.active():key+="/flight/%s/%s/%s"%[t.flight25.pins,t.flight25.q,t.flight25.answers]
	if g.cases.minutes.active():key+="/draft/%s/%s/%s"%[t.minutes.marks,t.minutes.links,t.minutes.ready]
	stuck=stuck+1 if previous_key==key else 0
	previous_key=key
	if stuck>11:
		fail("stuck "+key+" "+str(t).left(300))
		return
	if run==0 and ("--pins" in args) and not try_snapshots(s): return
	var check=s.mode
	if s.mode=="study":check+=g.cases.study.key
	if check=="bench": check+=s.bag.tool
	if check=="device": check+=b.id+str(t.stage)
	if check=="talk": check+=s.after
	if check=="postal": check+=s.temp.method+str(s.temp.stage)
	exercised[check]=exercised.get(check,0)+1
	if not savechecks.has(check):
		roundtrip(check)
		if not active: return
		s=g.s
		t=s.temp
		b=g.flow.active()
	if s.mode=="study":
		preload("res://game/study_checks.gd").exercise(self,g)
		return
	if s.mode=="finish":
		if s.chapter=="001" and (not s.has("explored") or not s.explored.has("1") or not s.explored.has("2") or not s.explored.has("3")):
			fail("chapter one has bypassed an entire walkable investigation")
			return
		total_chapters+=1
		if s.chapter=="050":
			if (run in [4,5,6])!=bool(s.director.gate): fail("rare route mismatch "+str([s.flags.get("009.preserve"),s.flags.get("023.reclock"),s.flags.get("027.keepstamp"),s.director.errors,s.director.route_count,s.director.discovered,s.flags.get("050.appeal_event")]))
			if run==7 and s.flags.get("050.appeal_event",-2)!=1: fail("rare refusal not offered")
			if run==4: roundtrip("raretransition")
		if s.chapter=="100":
			check_aftermath(s)
			if not active: return
			if g.letters.rows.size()!=8 or post_branches.size()>8: fail("incomplete correspondence");return
			for id in g.letters.rows:
				if not s.mail.has(id) or s.mail[id].length()!=4 or not s.arc_results.has(id):
					fail("unsealed letter "+id);return
				var code=s.mail[id].substr(1)
				if not id in post_branches: post_branches[id]=[]
				if code in post_branches[id]: fail("repeated letter "+id+code);return
				post_branches[id].append(code)
			if s.saved_chapters.size()!=102: fail("missing finished chapters")
			if s.director.visits!=16 or s.director.trail.size()!=s.director.route_count: fail("route follow-up count "+str([s.director.trail.size(),s.director.visits,s.director.route_count]))
			if (s.director.end=="rare")!=(run in [4,5,6]): fail("ending mismatch")
			var r={"id":run,"end":s.director.end,"trust":s.trust,"decisions":s.decisions.size(),"gate":s.director.gate,"callbacks":s.director.trail.size(),"errors":s.director.errors,"chapters":s.saved_chapters.size(),"optional":s.director.discovered,"checks":s.director.checks}
			print("PASS ",r)
			plan.append(r)
			begin_run()
			return
		if not g.files.books.has(g.flow.following()): fail("no next chapter"); return
		g.activate("continue")
		return
	if s.chapter=="001" and s.mode=="talk" and s.key=="valve" and not tests.has("return_log"):
		if not s.ev.has("delta") or not s.flags.has("001.return_net"):fail("no local observation");return
		tests["return_log"]=true
	if s.chapter=="042" and s.mode=="talk" and b.has("watch_room25") and s.line==0:
		var station=s.flags.get("042.watch",-1)
		var here=["槐安 · 总统府交接室","槐安 · 边区保障站中车台"]
		if station not in [0,1] or s.loc!=here[station] or not s.date.begins_with("11843.02.01"):fail("wrong watch post");return
		var trial="watch_"+str(int(b.huai25))+"_"+str(int(station))
		if not savechecks.has(trial):
			roundtrip(trial)
			if g.s.loc!=here[station] or g.s.date!=s.date or g.s.bg!=s.bg or g.s.clock!=s.clock:fail("watch restoration");return
			print("WATCH ",trial," ",g.s.loc," ",g.s.clock)
			return
	if s.chapter=="045" and s.mode=="talk" and b.has("huai25") and b.type=="talk":
		var index=int(b.huai25)
		var check_key="%d.%d"%[index,int(s.line)]
		var rooms={"0.5":"门廊","0.6":"二楼","2.0":"地下二层","5.0":"二楼","8.0":"门廊","13.3":"门廊","13.4":"旅社客房"}
		if rooms.has(check_key):
			var tag="proxy_"+check_key
			if not s.loc.ends_with(rooms[check_key]):fail("proxy location "+tag+" "+s.loc);return
			if not savechecks.has(tag):
				var from=[s.bg,s.loc,s.date,s.clock,g.stage.residence(s.bg)]
				roundtrip(tag)
				if [g.s.bg,g.s.loc,g.s.date,g.s.clock,g.stage.residence(g.s.bg)]!=from:fail("proxy restore "+tag);return
				print("PROXY ",tag," ",from)
				return
	if s.chapter in ["044","047","048"] and b.has("huai25") and b.huai25=={"044":10,"047":9,"048":10}[s.chapter] and s.mode=="talk" and s.line==0:
		var hearing_key="hearing_"+s.chapter
		if not savechecks.has(hearing_key):
			var old_layout=s.duplicate(true)
			old_layout.erase("after_hearing25")
			var early=g.routes.compile(old_layout)
			var late=g.routes.compile(s)
			if early.size()!=late.size() or int(s.beat)!=int(b.huai25) or early[-1].get("huai25",-1)!=b.huai25:
				fail("hearing order "+s.chapter);return
			# An unanswered offer alone did not take the player out of the room.
			var went_out=early.any(func(e):return e.has("arc_title") or e.has("route_title"))
			if early[-1].time.begins_with("稍早")!=went_out or b.time.begins_with("稍早"):
				fail("revisit collision "+s.chapter);return
			if s.chapter=="048":
				for decision in [0,1,2,3]:
					var probe=s.duplicate(true)
					probe.flags["048.rr"]=decision
					var modern=g.routes.compile(probe)
					probe.erase("after_hearing25")
					var classic=g.routes.compile(probe)
					if classic.size()!=modern.size() or classic[-1].time.begins_with("稍早")!=(decision!=3) or modern[10].time!="15:30":
						fail("proxy optional branch "+str(decision));return
			roundtrip(hearing_key)
			if g.s.loc!=s.loc or g.s.clock!=s.clock or g.flow.active().get("huai25",-1)!=b.huai25:fail("hearing restore "+s.chapter);return
			print("HEARING ",hearing_key," ",g.s.loc," ",g.s.clock," extra=",early.size()-s.beat-1)
			return
	if s.chapter=="046" and b.has("crossing25") and s.mode=="talk":
		var step="garden_out_"+str(int(s.line))
		var when=["10:58","11:00","11:02"][int(s.line)]
		if s.clock!=when:fail("bad crossing time "+step);return
		if not savechecks.has(step):
			roundtrip(step)
			if g.s.clock!=when or not g.s.loc.ends_with("议事台阶"):fail("gate restoration "+step);return
			print("PASSAGE ",step," ",when)
			return
	if s.chapter=="041" and g.stage.paper_fit().present(s,b) and not g.stage.paper_fit().ready():
		if not marked.has("rim_invalid"):
			var broken_rim=s.duplicate(true)
			for stray in [null,{},[0],["0",1],[2.5,1],[1,4],[2,1],[3,0],[4,-1],[0,-2],[0,7],[1e33,-1]]:
				broken_rim.temp.rim25=stray
				if g.flow.signature(broken_rim)!="invalid":fail("accepted stray rim "+str(stray));return
			broken_rim.temp.rim25=[3,-1]
			broken_rim.line=2
			if g.flow.signature(broken_rim)!="invalid":fail("early paper evidence");return
			broken_rim.line=3
			broken_rim.chapter="042"
			if g.stage.paper_fit().valid(broken_rim,b):fail("misplaced paper evidence");return
			marked.rim_invalid=true
		var rim=t.get("rim25",[0,-1])
		if int(rim[0])==0 and int(rim[1])==-1 and not marked.has("stray_point"):
			g.activate("rim:2")
			g.activate("rim:5")
			if g.stage.paper_fit().warning=="" or t.rim25!=[0,-1]:fail("stray ink marked");return
			marked.stray_point=true
			return
		var probe=1 if int(rim[0])==1 else 0
		g.activate("rim:"+str(probe+(4 if int(rim[1])>=0 else 0)))
		if g.stage.paper_fit().ready():roundtrip("both_paper_marks")
		elif t.rim25[0]==1 and t.rim25[1]==-1:roundtrip("one_paper_mark")
		return
	if s.mode=="talk" or s.mode=="slate": g.flow.advance(); return
	if s.mode=="street" and s.walk.step=="invite": g.activate("walk_decline");return
	if b.is_empty(): fail("empty beat"); return
	var token=s.chapter+":"+str(int(s.beat))
	var misuse=run==3 and not marked.has(token)
	match s.mode:
		"field":
			if g.environs.number()==3:
				g.stage.approach_done("read_dental")
				return
			if s.chapter=="080" and b.get("bg","")=="claimport" and s.get("ledger",{}).has("075") and g.bench.assay.dock.from_page().size()!=4:
				fail("Lost measurement record")
				return
			# Exercise the actual free order on both investigation desks,
			# including signatures first, instead of a single scripted order.
			var points=b.spots
			if b.has("bedtray25") or b.get("loc","") in ["望津卫生署 · 听证阅件席","中央医疗中心 · 床位调度复核","望津医事法庭 · 三处原档并置"]:
				points=b.spots.duplicate()
				if run%3==1:points.reverse()
				if run%3==2:points.push_back(points.pop_front())
			for point in points:
				if point.get("side",false): continue
				if point.get("optional",false) and run==2: continue
				if point.id in s.temp.seen: continue
				if b.has("bedtray25"):g.stage.input("spot:"+point.id,Vector2.ZERO)
				else:g.stage.approach_done(point.id)
				return
			if not g.stage.ready_to_exit(): fail("mandatory items not collectible"); return
			g.stage.input("leave",Vector2.ZERO)
		"choice":
			var pick=run%2
			var tag=s.chapter+"."+b.id
			if g.routes.director.TAGS.has(tag):
				var z=g.routes.director.TAGS[tag].find("oplq"[intended])
				if z>=0: pick=z
			if run>=4 and tag in ["009.preserve","023.reclock","027.keepstamp"]: pick=0
			if b.has("mail"):
				var level=b.prefix.length()-1
				pick=(run>>(2-level))&1
			if b.has("node_id"): pick=(floori(run/2.)%2 if b.node_id=="a" else run%2)
			g.activate("choose:"+str(pick%b.options.size()))
		"route":
			if b.get("group","")=="mail":
				g.activate("route:0")
				return
			if b.get("group","")=="fork":
				g.activate("route:"+str(int(run==2)))
				return
			var pick=intended if b.id=="rr" else int(run==7)
			g.activate("route:"+str(pick))
		"postal":
			execute_post(b,t)
		"grid":
			if b.has("act25") and t.has("dispatch25"):
				for dest in b.act25.targets:
					if int(dest) not in t.dispatch25:g.activate("dispatch:"+str(int(dest)))
				roundtrip("survey25_"+s.chapter+"_"+b.act25.name)
				g.activate("submit")
				return
			if g.imprint.rack.active():
				var reed=t.reed
				if reed.phase=="find":
					var pick=0 if not 0 in reed.known else 6
					if reed.opened<0:g.activate("reed:"+str(pick))
					elif not reed.visible:g.activate("tongue")
					else:g.activate("classify:"+str(int(pick==6)))
				elif reed.phase=="tally":
					for pick in [1,2,5]:
						if t.marks[pick]!=1:g.activate("reed:"+str(pick))
					g.activate("submit")
				elif reed.phase=="carry":
					g.activate("reed:0" if not 0 in reed.loans else "reed:3")
				else:g.activate("submit");return
				roundtrip("reed_"+g.s.temp.reed.phase+"_"+str(g.s.temp.reed.opened)+"_"+str(int(g.s.temp.reed.visible))+"_"+str(g.s.temp.reed.loans.size()))
				return
			var n=b.cols.size()
			for row in range(b.pattern.size()):
				for column in range(n):
					var idx=row*n+column
					if b.pattern[row][column]=="1" and t.marks[idx]!=1: g.activate("cell:"+str(idx))
			g.activate("submit")
		"overlap":
			if not t.review:
				for j in range(absi(int(b.shift[0]))): g.activate("shiftx:1" if b.shift[0]>0 else "shiftx:-1")
				for j in range(absi(int(b.shift[1]))): g.activate("shifty:1" if b.shift[1]>0 else "shifty:-1")
				g.activate("submit")
				if not t.review: fail("overlay shift not accepted "+str(b.shift))
				else: roundtrip("registered")
			else:
				for n in g.imprint.coverage(b,t).new: g.activate("imprint:"+str(n))
				g.activate("submit")
		"trace":
			for i in range(absi(int(b.offset))): g.activate("traceleft" if b.offset<0 else "traceright")
			g.activate("submit")
		"path":
			var acceptable=g.transit.solve(b,0,int(b.limit),[0])
			if acceptable.size()!=1: fail("unexpected path count "+str(acceptable)); return
			preload("res://game/dispatch_checks25.gd").exercise(self,g,acceptable[0])
		"bench": known_bench()
		"cross":
			if g.cases.witness.editing():
				roundtrip("crosscheck"+b.who)
				if not active:return
				if b.who=="何盛然":
					g.activate("iw_issue:0")
					g.activate("iw_right:1")
				elif b.who=="w":g.activate("iw_keep:0")
				else:
					g.activate("iw_turn")
					g.activate("iw_ink:1")
				roundtrip("selected"+b.who)
				g.activate("iw_apply")
				return
			if not s.ev.has(b.proof): fail("missing proof "+b.proof); return
			if run in [0,4] and t.pressed.size()<b.statements.size():
				g.activate("statement:"+str(t.pressed.size()))
				g.activate("press")
				return
			g.activate("statement:"+str((int(b.index)+1)%b.statements.size() if misuse else int(b.index)))
			g.activate("proof:"+str(t.pool.find(b.proof)))
			if misuse: marked[token]=true
			g.activate("submit")
		"link":
			if g.cases.plait.editing():
				var v=t.lacing
				var left=g.cases.plait.target25(v,v.a)
				var d=g.cases.plait.target25(v,v.b)
				var q=g.cases.plait.FINDINGS[g.cases.plait.finding(b.pairs[g.cases.plait.index_of(b,v.a,v.b)])]
				if v.phase=="read":
					g.activate("line:left:"+str(left))
					roundtrip("thread_one"+v.a)
					if not active:return
					g.activate("line:right:"+str(d))
					g.activate("plait_ok")
					roundtrip("thread_claim"+v.b)
					if not active:return
				if run==2 and v.failed.is_empty():
					g.activate("line:opinion:"+str((q.correct+1)%3))
					g.activate("plait_ok")
					if not g.cases.plait.editing():fail("unsupported claim sealed");return
				g.activate("line:opinion:"+str(q.correct))
				g.activate("plait_ok")
				return
			for pair in b.pairs:
				if not s.ev.has(pair.a) or not s.ev.has(pair.b): fail("missing link "+str(pair)); return
				if pair.a not in t.pool or pair.b not in t.pool: fail("missing link item in pool"); return
				if g.cases.pair_id(pair.a,pair.b) in t.solution: continue
				g.activate("node:"+str(t.pool.find(pair.a)))
				g.activate("node:"+str(t.pool.find(pair.b)))
				if g.cases.plait.editing():return
			g.activate("submit")
		"order":
			if not b.has("well25"):fail("ordering with no documentation");return
			if t.has("proof25"):
				if t.proof25.size()==1:
					roundtrip("wellproof_"+s.chapter+"_"+str(s.beat))
					if not active:return
					t=g.s.temp
				for i in b.well25.proof[1]:
					if int(i) not in t.proof25:
						g.activate("remove:"+str(t.slots.find(int(i))))
						return
				g.activate("submit")
				return
			var target=range(b.events.size())
			var reverse=target.duplicate()
			reverse.reverse()
			if g.cases.well.conflict(b.well25,reverse).is_empty():fail("reverse accepted "+s.chapter);return
			if run%2==1 and b.well25.parallel:
				var changed=false
				for k in range(1,target.size()):
					var trial=target.duplicate()
					trial.insert(k-1,trial.pop_at(k))
					if g.cases.well.conflict(b.well25,trial).is_empty():
						target=trial
						changed=true
						break
				if not changed:fail("unexpected precedence constraints");return
			if target.slice(0,t.slots.size())!=t.slots:
				g.activate("clear")
				return
			for i in target.slice(t.slots.size()):g.activate("pivot:"+str(i))
			g.activate("submit")
		"match","sort":
			if g.cases.sky.active():
				var v=t.optical25
				var sky=g.cases.sky
				if not tests.has("registration"):
					var accepted=0
					for x in range(-4,5):
						for y in range(-4,5):
							for roll in range(-4,5):
								var test={"roll":roll,"shift_x":x,"shift_y":y}
								var near=0
								for i in 9:
									var p=sky.pt(i,test)
									if p.distance_to(sky.C)>288.:fail("plate bounds");return
									if p.distance_to(sky.C+sky.FIELD[i])<3.5:near+=1
								if (near==8)!=sky.aligned(test):fail("optical false lock");return
								if near==8:accepted+=1
					if accepted!=1:fail("optical solutions");return
					for invalid in [{"lock":true,"pick":8,"roll":1,"shift_x":0,"shift_y":0},{"shift_x":5},{"lock":false,"pick":4,"roll":0,"shift_x":0,"shift_y":0}]:
						if sky.valid({"mode":"match","temp":{"optical25":invalid}},b):fail("illegal registration");return
					tests.registration=true
					print("OPTICAL 729 orientations, one solution, 3 illegal states rejected")
				if not marked.has("sky_attempt"):
					var before=s.director.errors
					g.activate("submit")
					if t.memo=="" or v.lock or s.director.errors!=before:fail("unlocked plate");return
					marked.sky_attempt=true
				if v.lock:
					if v.pick==-1:
						g.activate("ref:3")
						g.activate("submit")
						if t.memo=="" or s.mode!="match":fail("wrong star");return
						roundtrip("astral:lock")
					elif v.pick!=8:g.activate("ref:8")
					else:g.activate("submit")
				elif v.roll:g.activate("sky:ccw" if v.roll>0 else "sky:cw")
				elif v.shift_y:g.activate("sky:n" if v.shift_y>0 else "sky:s")
				elif v.shift_x:
					g.activate("sky:w" if v.shift_x>0 else "sky:e")
					roundtrip("astral:offset")
				else:g.activate("submit")
				return
			if g.cases.berth.active():
				var checker=g.cases.berth
				var berth=t.berth25
				if not marked.has("berthproof"):
					var first=[]
					var second=[]
					var answers=[]
					for i in 64:
						if checker.issue({"phase":0,"mask":i})=="":first.append(i)
					for j in 6:
						if first.has(checker.matching()) and ((1<<j)&int(first[0])) and checker.issue({"phase":1,"mask":18,"choose":j})=="":second.append(j)
					for r in 3:
						if checker.issue({"phase":2,"conclusion":r})=="":answers.append(r)
					if first!=[18] or second!=[4] or answers!=[1]:fail("berth solutions");return
					for fault in [{"phase":0,"mask":64,"choose":-1,"conclusion":-1},{"phase":2,"mask":18,"choose":1,"conclusion":-1},{"phase":1,"mask":18,"choose":5,"conclusion":-1},{"phase":1,"mask":18,"choose":1,"conclusion":2}]:
						if checker.valid({"temp":{"berth25":fault},"mode":"match"},b):fail("berth guard");return
					marked.berthproof=true
					print("BERTH 64 + 2 + 3 choice checks, 4 illegal states")
				if berth.phase==0:
					if not berth.mask:
						g.activate("wharf:0")
						g.activate("submit")
						if t.memo=="" or t.berth25.phase!=0:fail("turn mismatch");return
						g.activate("clear")
						g.activate("wharf:1")
						roundtrip("berth:one")
					elif berth.mask==2:g.activate("wharf:4")
					else:g.activate("submit")
				elif berth.phase==1:
					if berth.choose==-1:
						g.activate("wharf:1")
						g.activate("submit")
						if t.memo=="" or t.berth25.phase!=1:fail("transit mismatch");return
						roundtrip("berth:arrival")
					elif berth.choose==1:g.activate("wharf:4")
					else:g.activate("submit")
				elif berth.conclusion==-1:
					g.activate("ruling:2")
					g.activate("submit")
					if t.memo=="" or t.berth25.phase!=2:fail("overreach");return
					roundtrip("berth:evidence")
				elif berth.conclusion==2:g.activate("ruling:1")
				else:g.activate("submit")
				return
			if b.has("teachers25"):
				var rays=g.cases.writ.sight()
				if not marked.has("wallcheck"):
					var accepted=[]
					for ix in 3:
						for jx in 3:
							if rays.issue({"watch25":[ix,jx,0]})=="":accepted.append([ix,jx])
					if accepted!=[[1,0]] or rays.state_ok([3,1,0]) or rays.state_ok([0,1,2]) or rays.state_ok([0,false,1]):fail("blind spot validity");return
					for ix in 3:
						if rays.blocked(rays.POSTS[ix],Vector2(1267,353))!=(ix!=1):fail("bad shadow");return
					g.activate("writ:post2")
					g.activate("writ:post0")
					g.activate("submit")
					if t.memo=="" or g.s.mode!="sort":fail("behind the door");return
					marked.wallcheck=true
					roundtrip("teachers_wrong")
					return
				var act25=rays.next(t)
				if act25!="":
					g.activate(act25)
					return
				if not marked.has("wallsolved"):
					marked.wallsolved=true
					roundtrip("school_correct")
					print("SCHOOL 9 placements, occlusion, bad states, wrong and restored")
					return
			if b.has("strontium25"):
				var reader=g.stage.dock().water()
				if not marked.has("water_test"):
					var accepted_masks=[]
					for test in 16:
						if reader.check({"water25":test})=="":accepted_masks.append(test)
					if accepted_masks!=[10]:fail("water references "+str(accepted_masks));return
					marked.water_test=true
				if (int(t.get("water25",0)) & 2)==0:
					g.activate("writ:sr1")
					if t.get("water25",0)!=2:fail("water switch");return
					roundtrip("water_band")
					return
				if int(t.get("water25",0))==2:
					g.activate("writ:sr3")
					if t.water25!=10:fail("water group");return
			if b.has("crossing25") and not marked.has("widths"):
				marked.widths=true
				var checker=g.cases.writ.gate()
				var plans=0
				var solutions=0
				var accepted=[]
				for p in 4:
					for q in 4:
						for r in 4:
							for u in 4:
								var order=[p,q,r,u]
								if order.count(p)+order.count(q)+order.count(r)+order.count(u)!=4:continue
								plans+=1
								var ok=true
								for j in 4:
									if checker.conflict(b.crossing25,order,j)!="":ok=false
								if ok:
									solutions+=1
									accepted=order
				if plans!=24 or solutions!=1 or accepted!=[0,1,2,3]:fail("unjustified dispatch "+str([plans,solutions,accepted]));return
				var old_draft={"slots":[0,1,3,2],"selected":2}
				checker.prepare(old_draft)
				if old_draft.slots!=[0,1,-1,-1] or old_draft.selected!=-1:fail("old notices reinterpreted");return
				if run==3:
					var before=s.director.errors
					t.slots=[1,0,2,3]
					g.activate("submit")
					if g.s.mode!="match" or s.director.errors!=before or t.memo=="" or t.slots!=[-1,0,2,3]:fail("unsafe rehearsal");return
					g.activate("clear")
				print("GATE permutations=",plans," solutions=",solutions," legacy OK")
			if b.has("writ25") and not t.has("original25"):
				fail("missing earlier records for "+str(b.writ25.all)+" in "+s.chapter)
				return
			if t.has("original25") and t.original25.audit:
				var required=b.writ25.all.find(b.writ25.answer)
				if required<0:fail("missing original");return
				# Only the dedicated error run makes a false attestation.
				# A real rejection counts against the hidden route limit.
				if run==3:
					var prior=t.slots.duplicate()
					g.activate("writ:file"+str((required+1)%b.writ25.all.size()))
					g.activate("writ:pin")
					roundtrip("read_original_"+s.chapter+"_"+str(s.beat))
					if not active:return
					g.activate("submit")
					if g.s.mode!=b.type or g.s.temp.original25.key!="" or g.s.temp.slots!=prior:
						fail("wrong provenance or lost findings");return
				g.activate("writ:file"+str(required))
				g.activate("writ:pin")
				g.activate("submit")
				if g.s.mode!="talk":fail("unaccepted provenance");return
				return
			if g.cases.flight.active():
				var f=t.flight25
				var plate=g.cases.flight
				if not f.fixed:
					if misuse:
						g.activate("submit")
						if f.fixed or t.memo=="":fail("premature echo");return
						marked[token]=true
						roundtrip("premature_echo")
						return
					plate.set_pin(0,14)
					if run==0:roundtrip("station_arrival")
					plate.set_pin(1,28)
					g.activate("submit")
					if not g.s.temp.flight25.fixed:fail("light-time bounds");return
					if run==0:roundtrip("station_reply")
					return
				if -1 in f.answers or f.error>=0:
					var idx=int(f.q)
					var answer_=[1,2,0,1,2][idx]
					if run==3 and idx==3 and f.error<0:answer_=0
					g.activate("conclude25:"+str(answer_))
					if -1 in f.answers:g.activate("next25")
					if run==0 and idx==2:roundtrip("station_third")
					return
				g.activate("submit")
				if run==3 and not marked.has(token+"_remote"):
					if g.s.mode!="sort" or f.error!=3:fail("invalid remote confirmation");return
					marked[token+"_remote"]=true
					roundtrip("bad_receipt")
				elif g.s.mode!="talk":fail("light-time conclusion missing")
				return
			if g.cases.exposures.active():
				var reel=t.exposure25
				var material=b.exposures
				if not reel.fixed:
					if misuse:
						for k in 2:
							g.activate("packet:"+str(k))
							g.activate("gap:"+str(k))
						g.activate("submit")
						if reel.fixed or t.memo=="":fail("inverted frames accepted");return
						marked[token]=true
						roundtrip("wrong_exposure")
						return
					if reel.put!=[1,0]:
						g.activate("packet:1")
						g.activate("gap:0")
						if run==0:roundtrip("first_exposure")
						g.activate("packet:0")
						g.activate("gap:1")
					g.activate("submit")
					if not g.s.temp.exposure25.fixed:fail("bad replay restoration")
					if run==0:roundtrip("exposure_restored")
					return
				if -1 in reel.links or reel.issue>=0:
					var q=int(t.selected)
					var src=int(material.rows[q][1][0])
					var result=int(b.items[q][1])
					if run==3 and reel.issue<0:
						if q==int(t.order[0]):
							while g.cases.exposures.cited(material,q,src):src=(src+1)%3
						if q==int(t.order[1]):result=1-result
					g.activate("leaf:"+str(src))
					g.activate("judge:"+str(result))
					if run==0 and q==int(t.order[0]):roundtrip("star_citation")
					return
				g.activate("submit")
				if run==3 and not marked.has(token+"_badref"):
					if reel.issue!=int(t.order[0]) or g.s.mode!="sort":fail("unrelated source accepted");return
					marked[token+"_badref"]=true
					roundtrip("wrong_reference")
				elif run==3 and not marked.has(token+"_badresult"):
					if reel.issue!=int(t.order[1]) or g.s.mode!="sort":fail("unsupported judgment accepted");return
					marked[token+"_badresult"]=true
				elif g.s.mode!="talk":fail("exposure review failed")
				return
			if g.cases.minutes.active():
				var check_=t.minutes
				var current=int(t.selected)
				var book=b.minutes
				if check_.ready:
					g.activate("handoff")
					return
				var check_key="draft_"+token
				var first=int(t.order[0])
				var second=int(t.order[1])
				if check_.marks.has(-1) or check_.issue!=-1:
					var row=book.rows[current]
					var src=int(row[1][0])
					if misuse and current==first:
						while g.cases.minutes.cites(row,src) and row[1].size()<3:src=(src+1)%3
					if int(check_.open)!=src:
						g.activate("leaf:"+str(src))
						if run==0 and current==first:roundtrip(check_key+"_opened")
						return
					var judge=int(row[2])
					if misuse and current==second:judge=(judge+1)%3
					g.activate("judge:"+str(judge))
					if run==0 and current==second:roundtrip(check_key+"_marked")
					return
				g.activate("submit")
				if misuse:
					marked[token]=true
					if check_.ready or check_.issue!=first:fail("draft accepted unrelated source");return
					roundtrip(check_key+"_disputed")
				elif run==3 and check_.issue>=0:
					if check_.issue!=second or check_.ready:fail("draft accepted unsupported conclusion")
				elif check_.ready and run==0:roundtrip(check_key+"_ready")
				elif not check_.ready:fail("rejected complete draft "+JSON.stringify(check_)+" / "+t.memo+" live "+JSON.stringify(g.s.temp.get("minutes",{})))
				return
			if g.cases.folios.active():
				if t.ruling.ready:
					g.activate("handoff")
					return
				for i in 6:
					if t.slots[i]!=-1 and t.ruling.correction!=i:continue
					if t.selected!=i:g.activate("item:"+str(i))
					g.activate("cite:"+str(2 if misuse and i==0 else g.cases.folios.ASSOCIATED[i][0]))
					g.activate("group:"+str(int(b.items[i][1])))
				g.activate("submit")
				if misuse:
					marked[token]=true
					if t.ruling.ready:fail("wrong original accepted")
					return
				if not t.ruling.ready:fail("no handoff");return
				roundtrip("dual_sheet")
				if active:g.activate("handoff")
				return
			if g.cases.transfer.active():
				for id in ["band:0","imprint:0","band:1","imprint:1"]:g.activate(id)
				for i in range(b.items.size()):
					g.activate("stampdie:"+str(int(b.items[i][1])))
					g.activate("folio:"+str(i))
				g.activate("submit")
				return
			if misuse:
				marked[token]=true
				t.slots.fill(-1)
				g.activate("submit")
				return
			for i in range(t.slots.size()):
				if t.slots[i]!=-1: continue
				g.activate(("left:" if b.type=="match" else "item:")+str(i))
				g.activate("right:"+str(i) if b.type=="match" else "group:"+str(int(b.items[i][1])))
			g.activate("submit")
		"argue":
			if b.has("north25"):
				var way=g.cases.north
				if not tests.has("north25"):
					tests.north25=true
					var count=0
					for a in range(15,27):
						for z in range(a+1,27):
							if 19 in [a,z]:continue
							var plan=[]
							for n in range(15,27):
								if n not in [a,z,19]:plan.append(n)
							var safe=a not in way.CRITICAL and z not in way.CRITICAL and z>a+1
							if safe!=(way.reason(plan)==""):fail("north safety");return
							if safe:count+=1
					if count!=12:fail("north options");return
					var test_save=s.duplicate(true)
					test_save.temp.erase("lamps25")
					if not way.valid(test_save,b):fail("legacy lights");return
					for bad in [[15,15],[14],[27],[13],[28],[1.1],"lamp"]:
						test_save.temp.lamps25=bad
						if way.valid(test_save,b):fail("invalid lamps accepted");return
					print("NORTH 55 layouts, 12 pass, legacy and 7 malformed OK")
				var err=s.bad
				if misuse and not t.used.has(0):
					g.activate("arg:0")
					return
				if misuse:
					marked[token]=true
					g.activate("arg:1")
					return
				g.activate("wayclear")
				g.activate("bulb:14")
				g.activate("arg:2")
				if s.mode!="argue" or t.memo=="" or s.bad!=err:fail("dark road");return
				for n in [15,18,20,23,26,21,22,24,25]:g.activate("bulb:"+str(n))
				g.activate("arg:2")
				if s.mode!="argue" or not "16 和 17" in t.memo or s.bad!=err:fail("dark section");return
				g.activate("bulb:25")
				roundtrip("north_8")
				if not active:return
				g.activate("bulb:17")
				g.activate("waytest")
				g.activate("arg:2")
				if g.s.mode!="talk" or g.s.flags.get("050.north_wait25",0)!=1625:fail("lost deferred lights");return
				roundtrip("north_carry")
				return
			var pick=(int(b.answer)+1)%b.options.size() if misuse else int(b.answer)
			if misuse: marked[token]=true
			g.activate("arg:"+str(pick))
		"dial":
			if g.cases.pulses.active():
				var pulse=g.cases.pulses
				if not marked.has("echo_holes"):
					marked.echo_holes=true
					var accepted=0
					for v in 4096:
						if pulse.feedback(b.pulses25,{"viewed":7,"missing":v})=="":accepted+=1
					if accepted!=1 or pulse.expected(b.pulses25)!=1633:fail("receive ring key");return
					g.activate("submit")
					if s.mode!="dial" or t.memo=="":fail("accepted unread channel");return
					g.activate("pickup25:1")
					g.activate("pickup25:2")
					for v in [0,5,6,9,8]:g.activate("dropout25:"+str(v))
					g.activate("submit")
					if s.mode!="dial" or t.n!=5 or t.memo=="":fail("accepted wrong serial");return
					roundtrip("pulse number trap")
					if not active or g.s.temp.receiver25.missing!=865:fail("pulse mark lost");return
					print("PULSES 4096 subsets, one valid. Rejected bare number, wrong equal count. Restored 865.")
				else:
					g.activate("dropout25:8")
					g.activate("dropout25:10")
					g.activate("submit")
					if g.s.mode!="talk":fail("cannot sign delayed samples")
				return
			if g.cases.cash.active():
				var book=g.cases.cash
				var tx=b.cash25
				if not marked.has("three_signed"):
					marked.three_signed=true
					var wins=0
					for q in range(243):
						var m=[]
						var c=q
						for j in 5:
							m.append(c%3)
							c=floori(c/3.)
						if book.reject(tx,m)=="":
							wins+=1
							if m!=[1,0,2,0,0] or book.total(tx,m)!=12:fail("incorrect remittance");return
					if wins!=1:fail("ambiguous receipts");return
					g.activate("submit")
					if g.s.temp.memo=="":fail("empty ledger");return
					for j in 5:
						g.activate("paypick:"+str(j))
						g.activate("payfile:"+str([0,0,2,0,1][j]))
					g.activate("submit")
					if g.s.mode!="dial" or g.s.temp.n!=12 or g.s.temp.memo=="":fail("duplicate receipt counted");return
					roundtrip("signed_twice")
					if not active or g.s.temp.get("cash25",{}).get("marks",[])!=[0,0,2,0,1]:fail("lost receipt progress");return
					print("RELIEF 243 assignments / unique paid set, right amount with duplicate rejected, restored")
				else:
					g.activate("paypick:0")
					g.activate("payfile:1")
					g.activate("paypick:4")
					g.activate("payfile:0")
					g.activate("submit")
					if g.s.mode!="talk":fail("receipt release")
				return
			if g.cases.sky.active():
				var v=t.optical25
				if not marked.has("echo_proof"):
					for i in [0,1,3]:
						g.activate("echo:"+str(i))
						g.activate("submit")
						if v.tested or t.memo=="" or s.mode!="dial":fail("false signal");return
					marked.echo_proof=true
					roundtrip("astral:signal")
				elif v.echo!=2:g.activate("echo:2")
				elif not v.tested:
					g.activate("submit")
					if not v.tested:fail("lost echo");return
					roundtrip("astral:tested")
				else:g.activate("submit")
				return
			if g.cases.quorum.active():
				var seats=g.cases.quorum
				if not tests.has("quorum"):
					var test={"n":144}
					if not seats.valid({"mode":"dial","temp":test},b) or seats.solved(test):fail("legacy desk");return
					for invalid in [{"n":-1},{"n":218},{"n":15.5},{"n":145,"proxies25":2},{"n":157,"proxies25":false}]:
						if seats.valid({"mode":"dial","temp":invalid},b):fail("bad mandate load");return
					var win=[]
					for proxy in [false,true]:
						for total in range(0,218 if proxy else 157):
							if total>0 and seats.pick(seats.lamp(total-1))!=total:fail("misplaced vote");return
							if seats.solved({"proxies25":proxy,"n":total}):win.append([proxy,total])
					if win!=[[true,int(b.answer)]]:fail("quorum nonunique");return
					print("QUORUM 375 totals, 217 lamps, 1 solution, legacy OK")
					tests["quorum"]=true
				var prior_errors=s.director.errors
				g.activate("dial",seats.lamp(103))
				g.activate("submit")
				if t.memo=="" or t.n!=104 or s.mode!="dial":fail("small electorate");return
				g.activate("quorum:proxy")
				g.activate("dial",seats.lamp(143))
				g.activate("submit")
				if t.memo=="" or s.mode!="dial" or t.n!=144:fail("too few votes");return
				if not savechecks.has("vote144"):
					roundtrip("vote144")
					if g.s.temp.n!=144 or not g.s.temp.proxies25 or g.s.clock!="中午":fail("vote reload");return
				g.activate("inc")
				g.activate("inc")
				g.activate("submit")
				if g.s.mode!="dial" or g.s.temp.memo=="" or g.s.director.errors!=prior_errors:fail("rehearsal penalty");return
				g.activate("dec")
				g.activate("submit")
				if g.s.mode!="talk":fail("failed quorum")
				return
			if g.cases.chrono.active():
				var c=b.chronometry
				var uid="clock_"+token+("_r" if s.director.gate else "")
				if t.slots.size()<c.pick:
					g.activate("read:"+str(int(c.targets[t.slots.size()])))
					roundtrip(uid+"_"+str(t.slots.size()))
				elif t.selected<0:
					g.activate("interpret:"+str((int(c.right)+1)%3 if misuse else int(c.right)))
					roundtrip(uid+"_interpret")
				else:
					g.activate("submit")
					if misuse:
						marked[token]=true
						if g.s.mode!="dial" or t.selected!=-1 or t.memo=="":fail("clock admitted unsupported inference")
					elif g.s.mode!="talk":fail("clock rejected supported reading")
				return
			if g.cases.transfer.active():
				g.activate("box:0")
				g.activate("base")
				for i in range(8):g.activate("dec")
				g.activate("submit")
				return
			g.activate("dial",Vector2(240.+1120.*(b.answer-b.min)/(b.max-b.min),480.))
			g.activate("submit")
		"device":
			for eid in b.keys:
				if not s.ev.has(eid): fail("missing device evidence "+eid); return
			if b.id=="gravity":
				var fly=g.device.flyby
				if not fly.valid(s,b):fail("invalid flight state");return
				if not tests.has("fly_invalid"):
					var bad_states=0
					for q in [[0,[31,1]],[0,[1.5,1]],[1,[51,1,0]],[1,[20,2,0]],[0,[-1,-1]],[1,[1,0]]]:
						if fly.valid({"mode":"device","temp":{"stage":q[0],"read":0,"v":q[1]}},b):fail("bad flyby state");return
						bad_states+=1
					print("FLIGHT states rejected ",bad_states)
					tests.fly_invalid=true
				var choice=g.device.KEYS.gravity[t.stage]
				for n in choice.size():
					g.activate("param:%d:%d"%[n,choice[n]])
				if t.v!=choice:fail("flyby mapping");return
				roundtrip("signal_stage"+str(t.stage))
				if active:g.activate("devnext")
				return
			if b.id=="zero":
				var zi=g.device.scores
				var bad=s.bad
				if not t.stage:
					if misuse:
						var old=s.duplicate(true)
						old.temp.erase("audit25")
						if not zi.valid(old,b):fail("old zero");return
						for entry in [["places",5],["empty",1],["seen",4],["places",4],["empty",true]]:
							var broken=s.duplicate(true)
							broken.temp.audit25[entry[0]]=entry[1]
							if zi.valid(broken,b):fail("bad setting accepted "+str(entry));return
						for k in 4:
							if zi.display(k,2,false)!=["0.00","0.00","0.24","0.00"][k] or zi.display(k,4,true)!=["0.0037","—","0.2400","—"][k]:
								fail("render score "+str(k));return
						if zi.display(0,3,false)!="0.004":fail("rounding");return
						g.activate("devnext")
						if t.memo=="" or t.stage or s.bad!=bad:fail("did not require precision");return
					g.activate("zdigit:4")
					if misuse:
						g.activate("devnext")
						if not "空栏" in t.memo or s.bad!=bad:fail("zero empty test");return
					g.activate("zgap:1")
					if misuse:
						var correct=0
						for combo in 16:
							var stamp=t.duplicate(true)
							for i in 4:stamp.v[i]=(combo>>i)&1
							if zi.objection(stamp)=="":
								if combo!=5:fail("incorrect pairing mask");return
								correct+=1
						if correct!=1:fail("no unique zero");return
					for i in 4:
						g.activate("zread:"+str(i))
						g.activate("zput:"+str([1,0,1,0][i]))
					roundtrip("score_work")
					if not active:return
					g.activate("devnext")
					if g.s.mode!="device" or g.s.temp.stage!=1:fail("score classifications");return
					return
				if misuse:
					var old=s.duplicate(true)
					old.temp.erase("audit25")
					if not zi.valid(old,b):fail("legacy conclusions");return
					var broken=s.duplicate(true)
					broken.temp.audit25.seen=0
					if zi.valid(broken,b):fail("incomplete trial");return
					broken=s.duplicate(true)
					broken.temp.log[0][3]=1
					if zi.valid(broken,b):fail("changed history");return
					for row in 3:
						for e in 4:
							var stamp=t.duplicate(true)
							stamp.v=[row,e]
							if (zi.objection(stamp)=="")!=(row==1 and e==2):fail("unsound score pair");return
					g.activate("ztwin:1")
					g.activate("zproof:1")
					g.activate("devnext")
					if s.mode!="device" or t.memo=="" or s.bad!=bad:fail("model given medical weight");return
					g.activate("ztwin:1")
					print("ZERO 16 sets, 12 pairings, 7 malformed rejected, both old pages, 3 precisions OK")
					marked[token]=true
				g.activate("ztwin:1")
				g.activate("zproof:2")
				roundtrip("score_proof")
				if not active:return
				g.activate("devnext")
				if g.s.mode!="talk":fail("score not solved")
				return
			if b.id=="vote":
				var d=g.device.ballots
				var bad=s.bad
				if not t.stage:
					if misuse:
						g.activate("leaf25:0")
						g.activate("put25:1")
						g.activate("devnext")
						if t.stage or t.memo=="" or s.bad!=bad:fail("accepted old hall");return
					g.activate("leaf25:1")
					g.activate("put25:1")
					roundtrip("roll_chosen")
					if not active:return
					g.activate("devnext")
					if g.s.mode!="device" or g.s.temp.stage!=1:fail("wrong roll stage");return
					return
				if misuse:
					var solves=0
					var equal=0
					for mask in 32:
						var v=[]
						for i in 5:v.append((mask>>i)&1)
						if d.total(v)==145:equal+=1
						if d.objection({"v":v,"stage":1})=="":solves+=1
					if solves!=1 or equal!=3:fail("unproven vote split");return
					var old=s.duplicate(true)
					old.temp.v=[1,1,0,0,0]
					if not d.valid(old,b):fail("legacy vote");return
					old.temp.v[2]=2
					if d.valid(old,b):fail("illegal count");return
					for i in 5:
						g.activate("leaf25:"+str(i))
						g.activate("put25:"+str([1,1,1,0,0][i]))
					g.activate("devnext")
					if s.mode!="device" or not "经理" in t.memo or s.bad!=bad:fail("payment counted");return
					g.activate("leaf25:2")
					g.activate("put25:0")
					g.activate("leaf25:3")
					g.activate("put25:1")
					g.activate("devnext")
					if s.mode!="device" or not "代办" in t.memo or s.bad!=bad:fail("revoked vote counted");return
					print("BALLOTS 32 combinations, 3 total 145, 1 valid, legacy OK")
					marked[token]=true
				for i in 5:
					g.activate("leaf25:"+str(i))
					g.activate("put25:"+str(g.device.KEYS.vote[1][i]))
				roundtrip("ballot_boxes")
				if not active:return
				g.activate("devnext")
				if g.s.mode!="talk":fail("valid votes rejected")
				return
			if b.id=="predict":
				var clinic=g.device.clinic
				if t.stage==0:
					if int(t.films)==0:
						g.activate("film:0")
						clinic.down("film:1",Vector2(440,341))
						clinic.release("film:1","",Vector2(490,464))
						if t.films!=3:fail("reading plate gesture");return
						roundtrip("clinic_half")
						return
					if t.films==3:
						g.activate("param:0:1")
						g.activate("param:1:0")
						if run==3:
							g.activate("film:2")
							g.activate("devnext")
							if s.mode!="device" or t.stage!=0 or not "增强" in t.memo:fail("unmatched acquisition accepted");return
							g.activate("film:2")
						g.activate("film:3")
						if run==3:
							g.activate("param:1:1")
							g.activate("devnext")
							if t.stage!=0 or not "校准" in t.memo:fail("confounded replay accepted");return
							g.activate("param:1:0")
						if not clinic.valid(s,b):fail("failed clinic signature");return
					g.activate("devnext")
					if t.stage!=1:fail("comparable scans rejected");return
					roundtrip("clinic_report")
				else:
					g.activate("param:0:1")
					if run==3:
						g.activate("param:1:0")
						g.activate("devnext")
						if s.mode!="device" or not "疗效" in t.memo:fail("unfounded outcome accepted");return
					g.activate("param:1:2")
					g.activate("devnext")
					if s.mode!="talk":fail("valid simulation rejected")
				marked[token]=true
				return
			if b.id=="merge":
				if t.stage==0:
					for i in 3:
						if t.reader.seats[i]<0:
							g.activate("src:"+str(g.device.reader.JOBS[i]))
							g.activate("dock:"+str(i))
						if t.v[i]==-1 or t.reader.review==i:
							if t.reader.review!=i:g.activate("dock:"+str(i))
							g.activate("param:%d:%d"%[i,0 if misuse and i==0 else g.device.KEYS.merge[0][i]])
				else:
					if not t.reader.used[1]:g.activate("pull:1")
					if not t.reader.used[0]:
						roundtrip("reader_original")
						if not active:return
						t=g.s.temp
						g.activate("pull:0")
					for i in 2:
						for n in 3:
							if t.v[i]!=20:g.activate("drum:"+str(i))
					g.activate("param:2:0" if misuse else "param:2:1")
				if misuse:marked[token]=true
				g.activate("devnext")
				return
			if not misuse: t.v=g.device.KEYS[b.id][t.stage].duplicate()
			else: marked[token]=true
			g.activate("devnext")
		_: fail("unknown command "+str(b))

func check_pocket():
	var b=g.s.bag
	var q=b.pocket
	var id=q.id
	var old=g.s.duplicate(true)
	old.bag.pocket.a=9
	if g.bench.pockets.valid(old):fail("invalid pocket flags");return
	g.activate("pv:keep")
	if not g.bench.pockets.active():fail("unread pocket accepted");return
	if id==0:
		g.activate("pv:point1")
		if q.a!=0:fail("wrong leaf");return
	if id==4:
		g.activate("pv:point1")
		if q.a!=0:fail("wrong stud");return
	var actions=[["pv:point0","pv:point3"],["pv:pull","pv:turn"],["pv:light","pv:light"],[],["pv:point0","pv:shadow"]][id]
	for n in 2:
		roundtrip("pocket_"+str(id)+"_"+str(n))
		if not active:return
		g.activate(actions[n])
	if id==2:
		var pen=g.bench.pockets
		var oldpen=g.s.duplicate(true)
		oldpen.bag.pocket.erase("nib")
		if not pen.valid(oldpen):fail("lost pen from 0.20");return
		g.activate("pv:keep")
		if not pen.active():fail("missing cover");return
		g.activate("pv:point2")
		if not pen.nib.opened(g.s.bag.pocket):fail("macro not engaged");return
		g.activate("nib:slot")
		g.activate("nib:vent")
		if g.s.bag.pocket.nib!=0:fail("straightened the split");return
		for i in 3:
			if i==1:
				g.activate("pv:out")
				roundtrip("inkaside")
				if not active:return
				g.activate("pick:2")
			roundtrip("tracepen"+str(i))
			if not active:return
			g.activate("nib:k"+str(i))
			if g.s.bag.pocket.nib!=i+1:fail("lost stroke "+str(i));return
		tests.nib=true
	roundtrip("pocket_"+str(id)+"_found")
	if not active:return
	g.activate("pv:keep")
	if g.bench.pockets.active() or not g.s.ev.has(g.bench.pockets.KEYS[id]):fail("no recording");return
	if id==0 and g.s.ev.has("parkcard"):fail("keys revealed wallet");return
	if id==1 and "十七排" not in g.s.quote:fail("wallet missing reverse");return

func check_measurement_leaf():
	var cls=preload("res://world/measurement_leaf.gd")
	var original=g.s.ev.delta.duplicate(true)
	var logs=g.s.log.size()
	var amount=g.s.trust
	if not original.has("measures") or not cls.permitted(g.s,"001",original) or not cls.valid(g.s):fail("missing measurement leaflet");return
	var old=original.duplicate(true)
	old.erase("measures")
	var q=cls.new(g)
	if not q.begin(g.s,"001",old) or not q.archive_copy or q.remembered:fail("lost old measurement or invented witnesses");return
	if q.begin(g.s,"003",original) or q.begin(g.s,"001",{"id":"letter"}):fail("shared measurement across evidence");return
	var bad=2
	for j in [0,1]:
		var too_soon=g.s.duplicate(true)
		too_soon.line=j
		if cls.permitted(too_soon,"001",original) or not cls.valid(too_soon):fail("paper writing order");return
		too_soon.flags[cls.STATUS]=1
		if cls.valid(too_soon):fail("early worksheet saved");return
		bad+=2
	for pair in [false,[],[1.98],[2.02,1.98],[1.98,2.0],["1.98",2.02],[NAN,2.02],[1.98,INF],[1.98,2.02,2.02]]:
		var broken=g.s.duplicate(true)
		broken.flags["001.gauge"]=pair
		if cls.permitted(broken,"001",old) or cls.valid(broken):fail("malformed archived reading");return
		broken=g.s.duplicate(true)
		broken.ev.delta.measures.pair=pair
		if cls.valid(broken):fail("malformed current reading");return
		bad+=2
	for i in [-1,5,1.5,"3",true,[]]:
		var broken=g.s.duplicate(true)
		broken.flags[cls.STATUS]=i
		if cls.valid(broken):fail("malformed paper position");return
		bad+=1
	for k in ["month","seat","previous","estimate","witness"]:
		var broken=g.s.duplicate(true)
		broken.ev.delta.measures[k]=false if k=="witness" else 77
		if cls.valid(broken):fail("bad paper field "+k);return
		bad+=1
	for i in 4:
		q=cls.new(g)
		if not q.begin(g.s,"001",g.s.ev.delta) or q.archive_copy or not q.remembered or q.rank!=i:fail("resume sheet "+str(i));return
		q.choose(-1)
		q.choose(7)
		if i<2:
			q.choose(1)
			q.choose(1)
			if q.chalk!=-1:fail("release thread");return
			q.choose(5)
		q.choose(6)
		if q.rank!=i or q.rejected!=1:fail("wrong ink accepted");return
		if i<2:q.choose([2,3][i])
		q.choose([1,0,4,5][i])
		if q.rank!=i+1 or g.s.flags.get(cls.STATUS,0)!=i+1:fail("sheet step");return
		roundtrip("measurement_leaf_"+str(i+1))
		if not active:return
	q=cls.new(g)
	if not q.begin(g.s,"001",g.s.ev.delta) or q.rank!=4 or "scale" not in g.files.profile.ach:fail("sheet missing");return
	q.click("ml:again")
	q.choose(1)
	q.choose(2)
	if q.rank!=1 or g.s.flags.get(cls.STATUS)!=4 or not same(original,g.s.ev.delta) or g.s.log.size()!=logs or g.s.trust!=amount:
		fail("paper replay changed evidence or score");return
	var later=g.s.duplicate(true)
	later.chapter="002"
	later.ledger["001"]=later.ev.duplicate(true)
	later.ev={}
	if not cls.valid(later) or not cls.permitted(later,"001",later.ledger["001"].delta):fail("cannot read prior volume");return
	later.ledger["001"].erase("delta")
	if cls.valid(later):fail("unearned restoration");return
	tests["measurement_leaf"]={"invalid":bad+1,"resumes":4,"mistakes":4,"prior":true,"legacy":true,"no_change":true}

func check_water():
	var v=g.gauge.supply
	var start=g.s.ev.duplicate(true)
	var r=1.e6
	for i in 271:
		var n=v.throat(float(i)/270.)
		if n>r or n<.0:fail("non-monotone waterway");return
		r=n
	var b=g.s.bag
	if r!=.0 or v.eligible(v.CP) or v.eligible(v.CP-Vector2.RIGHT*239.) or not v.eligible(v.arc_catch()):fail("hub hit");return
	# A path crossing through the axis must not apply an incidental half-turn.
	v.down(v.arc_catch(),b)
	v.move(v.CP,b)
	v.move(v.CP-Vector2.RIGHT*239.,b)
	v.let_go(b)
	if not is_zero_approx(b.angle):fail("backlash on centre crossing");return
	g.activate("flow:up")
	g.activate("flow:down")
	if b.get("sight",0)!=0 or g.s.flags.get(v.FLAG,false):fail("released witness at full flow");return
	for i in 3:g.activate("turn_right")
	roundtrip("water_half")
	if not active:return
	if g.bench.is_ready() or g.s.bag.angle!=135:fail("moved from 135 degrees");return
	g.activate("confirm")
	if g.s.bag.tool!="valve":fail("accepted half closure");return
	v.tooth(g.s.bag,264.99,true)
	if g.bench.is_ready():fail("click before detent");return
	v.tooth(g.s.bag,265.,true)
	v.let_go(g.s.bag)
	if not g.bench.is_ready() or g.s.bag.angle!=270.:fail("missed detent");return
	g.activate("flow:down")
	roundtrip("water_still")
	if not active:return
	if g.s.bag.get("sight",0)!=2:fail("missing rotor");return
	g.activate("turn_left")
	if g.s.bag.has("sight") or g.bench.is_ready():fail("stale sight");return
	var invalid=0
	for pair in [[-1,0],[271,0],[NAN,0],["90",0],[225,1],[270,4],[270,-4],[270,3],[270,1.2]]:
		var x=g.s.duplicate(true)
		x.bag.angle=pair[0]
		x.bag.sight=pair[1]
		if v.valid(x):fail("unverified water "+str(pair));return
		invalid+=1
	g.activate("turn_right")
	g.activate("flow:up")
	g.activate("flow:down")
	roundtrip("water_verified")
	if not active:return
	if not same(start,g.s.ev) or "diaphragm" not in g.files.profile.ach or not g.s.flags.get(v.FLAG,false) or not v.valid(g.s):
		fail("premature evidence or lost flow comparison");return
	tests["water"]={"positions":271,"invalid":invalid,"open":true,"backtrack":true,"checks":3}

func check_tripod():
	var carrier=g.gauge.carrier
	var untouched=g.s.bag.duplicate(true)
	var prior=g.s.ev.duplicate(true)
	var log_size=g.s.log.size()
	var missed=0
	var peak=.0
	for i in 201:
		var t=float(i)/200.
		var r=carrier.rocker(t)
		var drift=absf(r.length()-carrier.ROCKER)
		var roll=r.x+8.*t
		peak=maxf(peak,drift)
		if drift>.0001 or roll<20. or roll+22.>101. or absf(r.y+5.+t*carrier.RISE-carrier.SLOPE*roll)>.0001:
			fail("plate lever geometry");return
	for i in 3:
		if carrier.nearest(carrier.DIRECTIONS[i])!=i:fail("projected support rays");return
	g.activate("cc:open")
	g.activate("cc:p1")
	g.activate("cc:p2")
	if not carrier.active() or carrier.data().phase!=0 or carrier.data().misses!=2:fail("fixed a free bearing");return
	g.activate("g_open")
	if not carrier.active() or g.s.bag.step!=0:fail("uncover interrupted by open");return
	roundtrip("seat_unfixed")
	if not active:return
	g.activate("cc:p0")
	g.activate("cc:test")
	if carrier.data().phase!=1 or carrier.data().misses!=3:fail("perpendicular groove took ball");return
	for i in 2:g.activate("g_prev")
	g.activate("cc:test")
	if carrier.data().slot!=1 or carrier.data().misses!=4:fail("oblique groove took ball");return
	roundtrip("seat_oblique")
	if not active:return
	for code in ["out_of_range","bad_type","reversed","omitted","at_once","lost_origin","polluted","negative","tool","started","not_confirmed","during_lift"]:
		var t=g.s.duplicate(true)
		var v=t.bag.fixture
		match code:
			"out_of_range":v.slot=6
			"bad_type":v.misses=1.7
			"reversed":v.phase=-1
			"omitted":v.erase("phase")
			"at_once":t.bag.shuttle=0
			"lost_origin":v.phase=0
			"polluted":v.forced=true
			"negative":v.misses=-1
			"tool":t.bag.tool="valve"
			"started":t.bag.step=1
			"not_confirmed":
				t.flags.erase("001.support")
				v.slot=0
				v.phase=3
			"during_lift":t.bag.lifting=true
		if g.gauge.valid(t):fail("accepted corrupt support "+code);return
		missed+=1
	if not g.gauge.dismiss() or carrier.active() or not same(g.s.bag,untouched) or g.s.flags.get("001.support",false):fail("early close credited");return
	g.activate("cc:open")
	g.activate("cc:p0")
	for i in 3:g.activate("g_next")
	g.activate("cc:test")
	g.activate("cc:path0")
	g.activate("cc:path1")
	if carrier.data().phase!=2 or carrier.data().misses!=2:fail("slip not relative to cone");return
	roundtrip("seat_on_flat")
	if not active:return
	g.activate("cc:path2")
	roundtrip("seat_complete")
	if not active:return
	if not g.s.flags.get("001.support",false) or "tripod" not in g.files.profile.ach or carrier.data().phase!=3:fail("support lost");return
	g.activate("cc:again")
	if carrier.data().phase!=0 or carrier.data().misses!=0:fail("retry polluted");return
	g.activate("cc:leave")
	if carrier.active() or not same(g.s.bag,untouched) or not same(g.s.ev,prior) or g.s.log.size()!=log_size or not g.s.flags.get("001.support",false):
		fail("support exercise changed actual measurements");return
	tests["tripod"]={"stations":201,"max_drift":peak,"rejected_states":missed,"faults":6,"slots":4,"retained":true}

func test_optic():
	var desk=g.optics
	var key=g.s.temp.pending
	var prefix="scope_"+key+"_"
	var path_={
		"homebook":["flap","sample:0","pin:0","pin:1","lift:0","empty"],
		"palm":["iris","nail","sample:1","crease:2","crease:1","crease:0"],
		"seal":["pin:0","pin:1","sample:0","sample:1","left","take"],
		"boots":["light","sample:0","sample:1","lift:1","bag"]
	}[key].duplicate()
	if run==1:
		if key=="homebook":path_=["flap","pin:1","pin:0","sample:0","lift:0","empty"]
		if key=="seal":path_=["pin:1","pin:0","sample:1","sample:0","left","take"]
		if key=="boots":path_=["light","sample:1","sample:0","lift:1","bag"]
		if key=="palm":path_=["iris","sample:1","sample:0","crease:0","crease:1","crease:2"]
	# Only complete observations on a prior print survive the transition
	# from the old loupe. No comparison result is inferred on load.
	if run==0 and key!="palm":
		for taps in [[],[0],[1],[1,0]]:
			var prior=g.s.bag.duplicate(true)
			g.s.bag.erase("scope")
			g.s.bag.tapped=taps.duplicate()
			g.s.bag.selected=-1 if taps.is_empty() else taps.back()
			g.s.bag.step=1 if taps.size()==2 else 0
			if g.flow.signature()=="invalid" or not g.files.put(11) or not g.files.resume(11):
				fail(prefix+"prior restore "+str(taps));return
			if not same(g.s.bag.tapped,taps) or g.s.bag.scope.open!=not taps.is_empty() or desk.ready():
				fail(prefix+"prior awarded points");return
			g.s.bag=prior
			desk.start()
		tests[prefix+"prior"]=4
	for i in path_.size():
		if desk.ready() or not desk.valid(g.s):fail(prefix+"premature or invalid "+str(i));return
		var broken=g.s.duplicate(true)
		broken.bag.scope.shift=-2
		if g.flow.signature(broken)!="invalid":fail(prefix+"scale bounds");return
		broken=g.s.duplicate(true)
		broken.bag.tapped=[0,0]
		if desk.valid(broken):fail(prefix+"duplicate point");return
		broken=g.s.duplicate(true)
		broken.bag.scope.kind="boots" if key!="boots" else "seal"
		if desk.valid(broken):fail(prefix+"unrelated plate");return
		if i==0:
			g.activate("lc:sample:0")
			if not g.s.bag.tapped.is_empty():fail(prefix+"closed examination");return
		if key=="palm":
			for bogus in [[1],[2,0],[0,1,0],[2,"1",0],null]:
				broken=g.s.duplicate(true)
				broken.bag.track=bogus
				if desk.valid(broken):fail(prefix+"arbitrary marks");return
			if run==1 and i==4:
				g.activate("lc:erase")
				if not g.s.bag.track.is_empty():fail("crease undo");return
				g.activate("lc:crease:0")
		if run==3 and i==path_.size()-2:
			var misuse={"homebook":["lift:0","old"],"seal":["take"],"boots":["lift:0","bag"],"palm":["crease:0"]}[key]
			for part in misuse:g.activate("lc:"+part)
			if desk.ready() or g.s.bag.step!=1 or g.s.bag.wrong<=0. or g.s.bag.scope.picked!=-1:
				fail(prefix+"wrong deposit accepted");return
			roundtrip(prefix+"mistake")
			if not active:return
		roundtrip(prefix+("reverse_" if run==1 else "")+str(i))
		if not active:return
		g.activate("lc:"+path_[i])
	if not desk.ready() or not desk.valid(g.s):fail(prefix+"result lost");return
	var record={"id":key,"chapter":"001"}
	desk.Print.attach(g.s,record)
	if not record.has("field_print") or not desk.Print.valid_entry(key,record) or record.field_print.order!=g.s.bag.tapped:
		fail(prefix+"unrecorded sequence");return
	for corrupt in [["datum",""],["zoom",3],["order",[1,1]],["order",[0,0]],["order",["0",1]],["ridge",[2,1,2]],["ridge",false]]:
		var torn=record.duplicate(true)
		torn.field_print[corrupt[0]]=corrupt[1]
		if desk.Print.valid_entry(key,torn):fail(prefix+"forged print");return
	roundtrip(prefix+"done")
	if active:tests[prefix+"examined"]=true

func known_bench():
	if g.bench.pockets.active():check_pocket();return
	var b=g.s.bag
	var s=g.s
	match b.tool:
		"gauge":
			var f=g.gauge.fringe
			var arc=g.gauge.saddle
			if f.engaged(b):
				if g.gauge.ready():fail("gauge jumped vernier");return
				var n=f.specimen(b)
				if f.oblique(b):
					var prev=f.sight.slot(b)
					var idx=b.reads.size()-1
					var before=b.curve.misses
					var start=b.reads.duplicate()
					g.activate("g_lane:2")
					g.activate("g_read")
					if not f.oblique(b) or b.curve.pick!=-1 or b.curve.misses!=before or start!=b.reads:fail("slanted reading accepted");return
					var invalids=0
					for tweak in [[],{},[1,2,3],null,[true],[3.3]]:
						var bad=g.s.duplicate(true)
						bad.bag.curve.sights=tweak
						if g.gauge.valid(bad):fail("bad sight saved");return
						invalids+=1
					var skew=g.s.duplicate(true)
					skew.bag.curve.sights[idx]=4
					if g.gauge.valid(skew):fail("beyond lens");return
					var forged=g.s.duplicate(true)
					forged.bag.curve.pick=1
					if g.gauge.valid(forged):fail("reading without sight");return
					var old=g.s.duplicate(true)
					old.bag.curve.erase("sights")
					if not g.gauge.valid(old):fail("0.21 optical save");return
					g.activate("eye:right" if prev<0 else "eye:left")
					if f.sight.slot(b)!=signi(prev):fail("sight did not move one stop");return
					roundtrip("rear_image_"+str(n))
					if not active:return
					g.activate("eye:half")
					if f.oblique(g.s.bag) or g.s.bag.reads!=start or g.s.bag.old!=1.5:fail("sighting changed contact");return
					tests["sight_"+str(n)]={"first":prev,"aligned":true,"rejected":invalids+2,"legacy":true,"unmoved":start}
					roundtrip("normal_incidence_"+str(n))
					return
				var choice=f.phase(n)
				var ok=0
				for i in 5:
					if f.residual(n,i)==0:ok+=1
				if ok!=1 or choice not in [3,2]:fail("vernier not unique");return
				if run==3 and b.curve.pick<0:
					g.activate("g_lane:0")
					g.activate("g_read")
					if not f.engaged(b) or b.curve.misses<1:fail("false fringe accepted");return
					var invalid=g.s.duplicate(true)
					invalid.bag.curve.ticks.append(0)
					if g.gauge.valid(invalid):fail("bad tooth loaded");return
					roundtrip("off_fringe_"+str(n))
					return
				g.activate("g_lane:"+str(choice))
				roundtrip("set_fringe_"+str(n))
				if not active:return
				g.activate("g_read")
				return
			if b.step==4 and not b.curve.ref:
				if run==3:
					var max_error=.0
					for j in 105:
						var station=lerpf(g.gauge.LEFT,g.gauge.RIGHT,j/104.)
						for pinch in [Vector2(-145.,4.),Vector2(145.,4.),Vector2(0.,17.)]:
							var pos=arc.pivot(station,.0)+pinch.rotated(arc.angle(station))
							var recovered=arc.slide_for_x(pos.x,pinch)
							max_error=maxf(max_error,absf(station-recovered))
						var pin=arc.pivot(station,1.)
						for dir2 in [-1.,1.]:
							var toe=pin+Vector2(arc.ARM*dir2,112.*g.gauge.ARM/g.gauge.TOE).rotated(arc.angle(station))
							if toe.distance_to(arc.footprint(station,dir2))>.003:fail("feet did not follow cylinder");return
					if max_error>.003:fail("grip drift "+str(max_error));return
					tests["pipe_mount"]={"stations":105,"anchors":315,"max_error":max_error}
					for i in ["g_a","g_b"]:
						g.activate(i)
						g.activate("g_contact")
						if b.curve.ref or not b.reads.is_empty():fail("notch used as an intact surface");return
					for j in [-1,1]:
						var unsafe=arc.ORIGIN+j*(arc.HALF-arc.OFFSET/arc.EXTENT)
						if arc.supported(unsafe)!=j:fail("bad foot geometry");return
						g.gauge.drop_at(unsafe)
						if not b.get("rocked",false) or b.curve.ref:fail("mis-seated datum accepted");return
				g.activate("g_ref")
				g.activate("g_contact")
				if not b.curve.ref or b.old!=1.5 or not b.reads.is_empty():fail("no reference");return
				roundtrip("curve_read")
				return
			if b.step==4 and run==4 and not tests.has("grazing"):
				var v=g.gauge.sidelight
				if not v.active(b):
					g.activate("g_detail")
					var single=[]
					var both=[]
					for i in 9:
						var n=v.overlaps(v.station(i))
						if n==1:single.append(i)
						if n==2:both.append(i)
					if single!=[2] or both!=[8]:fail("unexpected impression geometry");return
					g.activate("g_prev");g.activate("g_prev");g.activate("shoe:l")
					if b.graze.seen!=0 or s.flags.get("001.footprint",false):fail("single scar accepted");return
					for j in 6:g.activate("g_next")
					g.activate("shoe:r");g.activate("shoe:r")
					if b.graze.seen!=2 or not b.reads.is_empty():fail("one direction proved two");return
					var invalid=s.duplicate(true)
					invalid.bag.graze.slot=2
					if g.gauge.valid(invalid):fail("other impression accepted");return
					invalid=s.duplicate(true)
					invalid.bag.graze.seen=3
					if g.gauge.valid(invalid):fail("unconfirmed pair accepted");return
					roundtrip("trace_right")
					return
				if b.graze.slot!=8 or b.graze.seen!=2:fail("lost sideways light");return
				g.activate("shoe:l")
				if not s.flags.get("001.footprint",false) or "grazing" not in g.files.profile.ach:fail("paired prints forgotten");return
				var count_before=s.log.size()
				g.activate("shoe:r")
				g.gauge.dismiss()
				if v.active(b) or b.step!=4 or b.old!=1.5 or not b.reads.is_empty() or not b.curve.ref or count_before!=s.log.size():fail("side lighting affected measurements");return
				tests["grazing"]={"positions":9,"single":[2],"both":[8],"invalid":2,"saved_on_first_light":true}
				return
			match int(b.step):
				0:
					if run==5 and not tests.has("tripod"):
						check_tripod()
						return
					if run!=2:g.activate("g_open");return
					var t=g.gauge.underside
					if not t.active():g.activate("sh:view");return
					var stage=t.current()
					if not t.valid(s):fail("shuttle state");return
					var inconsistent=s.duplicate(true)
					inconsistent.bag.shuttle=9
					if t.valid(inconsistent):fail("shuttle invalid page accepted");return
					if not b.reads.is_empty() or b.old!=1.5 or b.n!=4:fail("dry run polluted the instrument");return
					roundtrip("shuttle_"+str(stage))
					if not active:return
					if stage==1:
						g.activate("sh:toe1")
						if t.current()!=1:fail("toe is not the retracted stylus");return
					if stage==4:
						g.activate("sh:live")
						if t.current()!=4:fail("moving hand cannot hold the old value");return
					if stage==5:
						if not g.s.flags.get(t.FLAG,false) or not "leaves" in g.files.profile.ach or not "restlens" in g.files.profile.cg:fail("shuttle collection");return
						tests["shuttle"]=true
					g.activate(["sh:turn","sh:probe","sh:cut","sh:travel","sh:stop","sh:deploy"][stage])
					return
				1,3: g.activate("g_contact")
				2:
					for j in range(abs(int(b.n))): g.activate("g_prev" if b.n>0 else "g_next")
					g.activate("g_contact")
				4,5:
					if run==3 and b.faults.is_empty(): g.activate("g_a")
					else: g.activate("g_b")
					g.activate("g_contact")
				6:
					if str(b.curve.ticks)!="[3, 2]" or not g.gauge.ready():fail("fringe pair");return
					tests["vernier"]={"lines":b.curve.ticks.duplicate(),"readings":b.reads.duplicate(),"reference":b.curve.ref,"bad_hits":b.curve.misses}
					g.activate("confirm")
			return
		"valve":
			var sys=g.bench.circuit
			if b.step==0:
				var ok=0
				for m in range(64):
					var val=[]
					for j in range(6):val.append(bool(m & (1<<j)))
					var flow=sys.diagnose(val)
					if flow.ok:ok+=1
					if val[2] and val[4]!=val[5] and (flow.left!=val[0] or flow.right!=val[1]):fail("bypass pressure "+str(m));return
					if not val[4] and not val[5] and (flow.left or flow.right):fail("pressure from closed mains");return
				if ok!=1:fail("circuit solutions");return
				g.activate("rn:play")
				sys.tick(1.5)
				g.activate("rn:begin")
				roundtrip("loop-start")
			elif b.step==1:
				var original=b.duplicate(true)
				g.activate("rn:demo")
				for i in range(4):
					sys.tick(.7 if i==0 else sys.EXAMPLE_STEP)
					if sys.example!=i or b!=original:fail("preview writes to circuit");return
					var trial=sys.diagnose(sys.example_net(i))
					if not trial.loop or trial.ok!=(i==3) or (i==1 and (trial.left or not trial.right)):fail("preview physics");return
				g.activate("rn:test")
				if b!=original or sys.lesson>=.0:fail("preview submitted");return
				g.activate("port:0")
				var changed=b.duplicate(true)
				g.activate("rn:demo")
				sys.tick(5.)
				g.activate("rn:demo")
				if b!=changed:fail("cancel overwrote player's routing");return
				g.activate("rn:test")
				if b.step!=1 or b.net.attempt==0:fail("bypass");return
				g.activate("port:2")
				g.activate("port:3")
				g.activate("rn:test")
				if b.step!=1:fail("backfeed");return
				g.activate("port:1")
				g.activate("rn:test")
				if b.step!=2:fail("isolation");return
				roundtrip("loop-isolated")
			elif b.step==2:
				g.activate("past:2")
				g.activate("rn:join")
				if b.step!=2:fail("missing reference");return
				g.activate("past:1")
				g.activate("rn:join")
			else:
				g.activate("read:0")
				g.activate("rn:save")
				if b.net.why!=0 or not sys.valid(g.s):fail("time inference");return
				tests["return_loop"]={"tested":64,"solutions":1,"wrong":b.net.attempt,"rehearsal":4,"isolated":true}
				g.activate("read:1")
				g.activate("rn:save")
			return
		"air":
			var kind=b.air.place
			var morning=g.bench.Morning
			if not morning.valid(s) or g.bench.is_ready():fail("air state "+kind);return
			for i in ([2,1,0] if run%2==1 else [0,1,2]):
				g.activate("ma:"+str(i))
				if not morning.valid(g.s) or i not in g.s.bag.tapped:fail("air item "+kind+str(i));return
				if run==0:
					var broken=g.s.duplicate(true)
					broken.bag.tapped.append(i)
					if morning.valid(broken):fail("air repetition "+kind);return
					broken=g.s.duplicate(true)
					if kind=="heater":broken.bag.air.tips[i]=1
					else:broken.bag.air.marks.append(-1)
					if morning.valid(broken):fail("air sample "+kind);return
					roundtrip("morning_"+kind+str(i))
					if not active:return
			if not g.bench.is_ready():fail("air ready "+kind);return
			if kind=="window":
				g.activate("ma:2")
				if g.bench.is_ready():fail("shade in front of lamp");return
				g.activate("ma:2")
				if not g.bench.is_ready():fail("shade could not close");return
			tests["morning_"+kind]=g.s.bag.tapped.duplicate()
		"reports":
			for n in [0,1,2,1,0,1,2]:
				g.activate("leaf:"+str(n))
				if b.stage==2:
					for i in range(6):
						var delta=g.bench.folio.aim(b)-g.bench.folio.pupil(b)
						if is_zero_approx(delta): break
						g.activate("glass_l" if delta<0 else "glass_r")
				g.activate("report:"+str(n))
			for n in [2,5,8]:g.activate("reed:field:"+str(n))
			g.activate("reed:catch")
			roundtrip("press_shared")
			if not active:return
		"body","chair":
			if not cold_bench():return
		"bag":
			if g.bench.packet.on():
				g.activate("packet:2")
				g.activate("pouch_open")
				if not g.bench.packet.on(): fail("unverified sleeve opened");return
				roundtrip("unseal/side")
				g.activate("packet:0")
				g.activate("packet:1")
				g.activate("pouch_open")
				if g.bench.packet.on() or g.s.mode!="talk" or not g.s.temp.packet_open: fail("pouch handoff")
				return
			if not s.ev.has("receipt"):
				if run!=2:
					for p in [[0,"keys"],[1,"parkcard"],[2,"oldpen"],[4,"coat"]]:
						if not s.ev.has(p[1]): g.activate("pick:"+str(p[0])); return
				g.activate("pick:3")
				for i in range(4): g.activate("unfold")
				if run!=2 and not g.files.profile.ach.has("fivefold"):fail("incomplete tray")
				return
		"writes":
			for n in ([2,1,0] if run%2 else [0,1,2]):
				g.activate("wr:top:"+str(n))
				g.activate("wr:base:"+str(n))
				g.activate("wr:lock")
			g.activate("wr:base:3")
			g.activate("wr:lock")
			if not b.roll22.opened or g.bench.is_ready():fail("未签收的折层算入签章");return
			roundtrip("train slips")
			for n in [3,4]:
				g.activate("wr:top:"+str(n))
				g.activate("wr:filter")
				g.activate("wr:lock")
			if not g.bench.is_ready():fail("两项待查未保存");return
		"registry":
			for i in ([1,0] if int(g.s.bad)%2 else [0,1]):g.activate("op:unfold:"+str(i))
			for i in 2:g.activate("op:right")
			for action in ["corner","sample:2","sample:7","file:1","date","time:3"]:
				g.activate("op:"+action)
		"dental":
			g.activate("tooth:27")
			if g.s.bag.has("etched"):
				if not audit_enamel():return
			else:
				g.activate("wear:1")
				g.activate("wear:0")
			g.activate("set_dental")
			var med=g.bench.dentistry.seals
			if run==0 and not audit_early_sheets(med):return
			for j in ([0,1] if run==2 else [1,0]):
				g.activate("med_open:"+str(j))
				g.activate("med_next")
				g.activate("med_date:"+str(med.ANSWER[j]))
				if g.s.bag.seals.dates & (1<<j):fail("date before sources");return
				roundtrip("original_"+str(j))
				if not active:return
				g.activate("med_next")
				if not med.full(g.s.bag,j):fail("lost seals "+str(j));return
				if run==3:
					g.activate("med_date:"+str(0 if j==1 else 2))
					if med.dated(g.s.bag.seals,j):fail("stock or ship elapsed year accepted");return
				g.activate("med_date:"+str(med.ANSWER[j]))
				if not med.dated(g.s.bag.seals,j):fail("date not recorded");return
				g.activate("med_close")
			if g.bench.is_ready():fail("unlinked provenance");return
			g.activate("med_pin:0")
			g.activate("med_pin:1")
			if not g.bench.is_ready():fail("source link");return
			roundtrip("seals_joined")
			if not active:return
			tests.seals=true
		"verdict":
			for i in 3:
				if b.columns[i]!=-1: continue
				g.activate("clause:"+str(i))
				if not g.bench.brief.cited(b,i): g.activate("cite:"+str([1,3,0][i]))
				if run==3 and not marked.has("overreach") and i==2:
					g.activate("rule:4")
					marked["overreach"]=true
				else: g.activate("rule:"+str([1,2,5][i]))
			if run==0 and not marked.has("wing_slip"):
				marked.wing_slip=true
				g.activate("wing:grip:0")
				var old_bad=g.s.bad
				g.activate("stamp")
				g.activate("impress")
				if g.bench.is_ready() or not g.s.bag.wing22.slipped or g.s.bad!=old_bad:fail("two leaves moved");return
				roundtrip("trial_clasp")
				if not active:return
			if g.s.bag.wing22.grip!=1:g.activate("wing:grip:1")
			g.activate("stamp")
			g.activate("impress")
			if g.bench.is_ready():fail("lower leaf not revealed");return
			roundtrip("dry_back")
			if not active:return
			g.activate("wing:lift")
			roundtrip("carbon_leaf")
			if not active:return
		"weigh":
			for value in ["left","right","copy","launch","time:80","dock","launch","time:120"]:
				g.activate("rail:"+value)
			if not is_equal_approx(float(g.slip.rail.total_cs(b.rail)),8.):fail("rail mass");return
		"slip":
			var desk=g.slip.local_jobs
			if desk.on():
				for q in desk.OP[s.temp.pending]:
					if q=="align" or q=="lid" or q=="scope":roundtrip("object_"+q)
					if not active:return
					g.activate("nh:"+q)
			else:
				g.activate("slip")
				g.activate("extract:"+str(g.slip.RIBBONS[s.temp.pending][7]))
		"optic":
			test_optic()
			if not active:return
		"kept":
			var model=g.bench.kept
			var object=model.kind()
			var path_={"plate":["blue","map","seat"],"hand":["part0","part1","part2","part3","part4","personal"],"shared":["pale","deep"]}[object].duplicate()
			if object=="hand" and run==3:path_=["part3","part4","part2","part0","part1","personal"]
			if object=="shared" and run==3:path_=["deep","pale"]
			for action in path_:
				if not model.valid(g.s,g.flow.active()) or model.ready():fail("invalid starting state "+action);return
				var stale=g.s.duplicate(true)
				stale.bag.kept.count=32
				if model.valid(stale,g.flow.active()):fail("unknown inventory flag");return
				stale=g.s.duplicate(true)
				stale.temp.pending="other"
				if model.valid(stale,g.flow.active()):fail("unrelated examination");return
				if run==1 and action=="personal":
					g.activate("kp:station")
					if g.s.bag.step!=1:fail("no station receipt");return
				if run==1 and action=="blue":g.activate("kp:fern")
				if run==4 and action=="seat":g.activate("kp:other")
				roundtrip("kept_"+object+"_"+action)
				if not active:return
				g.activate("kp:"+action)
			if not model.valid(g.s,g.flow.active()) or not model.ready():fail("incomplete "+object);return
			roundtrip("kept_"+object+"_ready")
			if not active:return
			tests["kept_"+object]=true
		"assay":
			var desk=g.bench.assay
			var path=desk.ORDER[s.temp.pending].duplicate()
			if s.temp.pending=="base":
				path=path.slice(0,3)+["peak"]+desk.dock.reseat.WAY+path.slice(13)
			for part in path:
				if part in desk.dock.reseat.WAY:
					if desk.next_part()!=part:fail("wrong second "+str(part));return
					if not desk.valid(g.s,g.flow.active()):fail("invalid second "+str(part));return
					var broken=g.s.duplicate(true)
					broken.bag.assay.second=-1
					if desk.valid(broken,g.flow.active()):fail("invalid detent accepted");return
					if part in ["returnsite","uncatch","mm2","repeatline3"]:
						g.activate("aq:"+{"returnsite":"different","uncatch":"retained","mm2":"mm3","repeatline3":"repeatline4"}[part])
						if desk.next_part()!=part:fail("incorrect reading accepted");return
					roundtrip("aboard_"+str(part))
				if part in ["path","seal","span","fiducial","fore","arcfirst","arcsecond","empty","marshal","maker","firstparty","separate","clinic","gap0","shim0","hairline","drawn","scope","witness","proofglass","signedby","backleaf"]:roundtrip("read_"+part)
				if not active:return
				g.activate("aq:"+part)
		"reading":
			var desk=g.bench.reading
			var v=desk.entry()
			if desk.ready():fail("reading starts complete");return
			g.activate("rc:q0")
			if b.step!=0:fail("unopened citation");return
			if b.rdg.key=="058.bolt":
				var rev=run%2
				g.activate("rc:jam" if rev else "rc:good")
				g.activate("rc:"+desk.current())
				if b.step or not desk.valid(g.s,g.flow.active()):fail("empty cabinet first trial");return
				roundtrip("spring_a")
				g.activate("rc:good" if rev else "rc:jam")
				b=g.s.bag
			for action in desk.STEPS[v.way]:
				if g.s.bag.rdg.key=="061.oldpass" and g.s.bag.step==1:
					g.activate("rc:otherpass" if run%2 else "rc:"+action)
					if g.s.bag.step!=1 or not desk.valid(g.s,g.flow.active()):fail("terminal untested key");return
					roundtrip("shift_pass")
					b=g.s.bag
				g.activate("rc:"+action)
				if b.step==1:roundtrip("open_"+v.way)
				if not active:return
			b=g.s.bag
			if desk.survey.required(b):
				var trace_case=desk.survey.CASES[b.rdg.key]
				g.activate("rc:q"+str(v.need[0]))
				g.activate("rc:item")
				if not desk.survey.required(b) or b.step!=2 or not b.rdg.quoted.is_empty():fail("premature excerpt");return
				for i in trace_case.path:
					b=g.s.bag
					g.activate("rc:locus"+str(i))
					if b.rdg.trace.back()!=i:fail("trace "+b.rdg.key);return
					roundtrip("location_"+b.rdg.key+"_"+str(b.rdg.trace.size()))
					if not active:return
				g.activate("rc:item")
				b=g.s.bag
				if desk.survey.required(b):fail("still tracing");return
			if run==3:
				var bad=(int(v.need[0])+1)%v.anchors.size()
				g.activate("rc:q"+str(bad))
				if desk.ready() or g.s.bag.step!=2:fail("bad citation accepted "+str(v));return
				roundtrip("incorrect_"+v.way)
			g.activate("rc:item")
			g.activate("rc:item")
			for n in v.need.size():
				g.activate("rc:q"+str(v.need[n]))
				if n==0:roundtrip("cited_"+v.way)
				if not active:return
			if run==0:
				g.activate("rc:backclip")
				if desk.ready():fail("clip not removed");return
				g.activate("rc:q"+str(v.need.back()))
			roundtrip("fullclip_"+v.way)
			if not active:return
	if not g.bench.is_ready(): fail("bench not ready "+str(g.s.bag)); return
	var cold_name=b.tool if b.tool in g.bench.Cold.PLATES else ""
	var impression=s.temp.get("pending","") if b.tool=="optic" else ""
	g.activate("confirm")
	if cold_name!="":
		if not g.s.ev.get(cold_name,{}).has("contact_file") or not g.bench.Cold.documents(g.s):fail("missing inspection "+cold_name);return
		roundtrip("photos_"+cold_name)
		if not active:return
		var broken=g.s.duplicate(true)
		broken.ev[cold_name].contact_file.frames[0][2]=389
		if g.bench.Cold.documents(broken):fail("accepted invalid angle or site");return
		broken.ev[cold_name].erase("contact_file")
		if not g.bench.Cold.documents(broken):fail("rejected pre-inspection evidence");return
		tests["original_"+cold_name]=g.s.ev[cold_name].contact_file.duplicate(true)
		var saved_record=g.s.ev[cold_name].duplicate(true)
		g.open_note(cold_name)
		g.activate("cold_view")
		if g.shell.panel!="cold_album" or g.shell.cold_album.order!=saved_record.contact_file.frames.map(func(row):return row[0]):fail("incorrect contact order");return
		for cmd in ["cf:next","cf:zoom","cf:over","cf:prev","cf:site:2","cf:pair","back"]:g.activate(cmd)
		if g.shell.panel!="notes" or g.shell.note_id!=cold_name or not same(saved_record,g.s.ev[cold_name]):fail("changed observation");return
		g.activate("back")
	if impression!="":
		if not g.s.ev.get(impression,{}).has("field_print") or not g.optics.Print.valid_records(g.s):fail(impression+" absent print");return
		roundtrip("journal_print_"+impression)
		if not active:return
		var original=g.s.ev.duplicate(true)
		g.open_note(impression)
		g.activate("optical")
		if g.shell.panel!="optical" or g.shell.print_reader.source_order!=g.s.ev[impression].field_print.order:fail("print recalled in wrong order");return
		for toggle in ["fp:spot:1","fp:focal","fp:layer","fp:spot:0","back"]:g.activate(toggle)
		if g.shell.panel!="notes" or g.shell.note_id!=impression or not same(original,g.s.ev):fail("print change");return
		g.activate("back")
		if g.shell.panel!="":fail("print not closed");return



func execute_post(b,t):
	if t.stage==2:
		if not g.s.ev.has(b.id): fail("material not in ledger "+b.id);return
		post_checks[b.id]=true
		g.activate("mailpass")
		return
	if t.stage==1:
		if run==3 and t.failed.is_empty():
			g.activate("interpret:"+str((int(b.doc.correct)+1)%3))
			roundtrip("postwrong")
		else: g.activate("interpret:"+str(int(b.doc.correct)))
		return
	if t.moves==0 and run==0:
		if g.postal.solved(t): fail("already solved letter "+b.id);return
		g.activate("readpost")
		if t.stage!=0: fail("bad record pass "+b.id);return
	if t.has("suntrace25"):
		if run==0:
			var trial=t.duplicate(true)
			var fits=0
			for mask in 8:
				for start in 11:
					for finish in range(start+1,12):
						trial.v=[mask&1,(mask>>1)&1,(mask>>2)&1,start,finish]
						if g.postal.sunlight().done(trial):
							fits+=1
							if mask!=7 or start!=4 or finish!=10:fail("daylight false hit");return
			if fits!=1:fail("daylight alternatives");return
			print("SUNROOM 528 exposure and access combinations, matches=",fits)
		g.activate("beam25:2")
		g.activate("beam25:0")
		g.activate("minute25:1")
		g.activate("minute25:10")
		g.activate("readpost")
		if t.stage!=0 or t.feedback=="":fail("missed door scan");return
		g.activate("beam25:1")
		g.activate("readpost")
		if t.stage!=0 or t.feedback=="":fail("counted test light");return
		roundtrip("closed_door25")
		g.activate("minute25:10")
		roundtrip("sun_edge25")
		g.activate("minute25:4")
		t=g.s.temp
	if t.has("cloth25"):
		if t.cloth25=="a":
			g.activate("fabric:1")
			g.activate("fabric:4")
			if t.feedback=="" or t.sel!=1:fail("fabric alignment");return
			g.activate("fabric:5")
			if t.feedback=="" or not t.v.is_empty():fail("pockets prove no length");return
			g.activate("fabric:2")
			roundtrip("before_pair")
			g.activate("fabric:6")
			g.activate("fabric:3")
			g.activate("fabric:7")
			g.activate("readpost")
			if g.s.temp.stage!=0:fail("no anchor");return
			g.activate("fabric:4")
			g.activate("fabric:0")
		else:
			var ids=g.postal.loom().expected(b.doc)
			for a in 4:
				for c in range(a+1,4):
					if a in ids and c in ids:continue
					g.activate("source25:"+str(a))
					g.activate("source25:"+str(c))
					g.activate("readpost")
					t=g.s.temp
					if t.stage!=0 or t.feedback=="" or t.v!=[a,c]:fail("false match "+b.prefix);return
					g.activate("restartpost")
			g.activate("source25:"+str(ids[1]))
			roundtrip("source25_"+b.prefix)
			g.activate("source25:"+str(ids[0]))
	match t.method:
		"tone":
			for i in range(3):
				g.activate("pitch:"+str(i),Vector2(178.+39.25*t.data[i],364))
				if i==0: roundtrip("postalworktone"); t=g.s.temp
		"press":
			var steps=g.postal.press_solution(t.v)
			for i in steps:
				g.activate("pad:"+str(i))
				roundtrip("postalworkpress")
		"strip":
			for i in range(5):
				if t.v[i]!=i:
					g.activate("slice:"+str(i))
					roundtrip("postalworkstrip")
					t=g.s.temp
					g.activate("slice:"+str(t.v.find(i)))
		"veil":
			for i in range(3):
				g.activate("isolate:"+str(i))
				for j in range(posmod(4-int(t.v[i]),4)):
					g.activate("rotate:"+str(i))
					roundtrip("postalworkveil")
					t=g.s.temp
	if not g.postal.solved(g.s.temp): fail("invalid letter "+b.id);return
	g.activate("mailundo")
	if g.postal.solved(g.s.temp): fail("undo failed "+b.id);return
	t=g.s.temp
	match t.method:
		"sun25":g.activate("minute25:4")
		"cloth25":
			if t.cloth25=="a":
				g.activate("fabric:0")
				g.activate("fabric:4")
			else:g.activate("source25:"+str(g.postal.loom().expected(b.doc)[0]))
		"tone": g.activate("pitch:2",Vector2(178.+39.25*t.data[2],364))
		"press": g.activate("pad:"+str(g.postal.press_solution(t.v)[0]))
		"strip":
			for i in range(5):
				if t.v[i]!=i:
					g.activate("slice:"+str(i))
					g.activate("slice:"+str(t.v.find(i)))
					break
		"veil":
			for i in range(3):
				if t.v[i]!=0: g.activate("rotate:"+str(i))
	if not g.postal.solved(g.s.temp): fail("resolving failed "+b.id);return
	g.activate("readpost")


func try_snapshots(s):
	if s.mode in ["choice","route"]:
		decision_before[s.decisions.size()]=[s.director.seed,s.trust,s.ev.keys().duplicate(),s.flags.duplicate(),g.flow.signature(),s.log.size(),s.ledger.keys().duplicate(),s.director.record.size(),s.mail.duplicate(),s.director.gate]
	if s.mode=="finish":
		for i in range(s.decisions.size()):
			if validated_pins.has(i): continue
			var b=g.branches.former(i)
			if b.is_empty(): fail("branch not restorable "+str(i));return false
			var restored=[b.director.seed,b.trust,b.ev.keys(),b.flags,g.flow.signature(b),b.log.size(),b.ledger.keys(),b.director.record.size(),b.mail,b.director.gate]
			if not same(decision_before[i],restored):
				fail("branch drift at "+str(i));return false
			validated_pins[i]=true
		if s.chapter=="100":
			var q=g.branches.former(0)
			if q.is_empty() or q.chapter!="001" or q.ledger.size()!=0 or q.traces.size()!=0 or q.mail.size()!=0 or q.director.record.size()!=0 or q.director.gate:
				fail("future information leaked");return false
			tests["initial_fork_from_100"]=true
	return true


# All ordered assignments at all 8 events with both causes and outcomes, and
# alternative continuity where installed. These are isolated gameplay fixtures.
var duet_jobs=[]
var duet_tests={}
func exercise_preference(ch,station):
	var k=g.partners
	var s=g.s
	if not k.valid(s):fail("unusable assignment");return
	roundtrip("choice_"+ch+str(station))
	if not active:return
	var doc=g.s.duplicate(true)
	var scores=doc.partner.scores
	scores.version="unrelated-old-version"
	if not k.valid(doc):fail("re-ranked saved decision");return
	duet_tests.chart_old+=1
	for fault in [["order",[4,2,0]],["order",[0,0,0]],["stars",[.0,.0,.0,.0]],["stars",["none",.2,.4,.4]],["blocked",4],["feature",8],["effect",[0]],["scope","rehearsal"],["gap", -1.],["cold",3],["winner",null],["order",["",0,1]],["feature","0"],["effect",[0,0,0,0,INF,0,0,0]],["gap",NAN]]:
		var old=scores[fault[0]]
		scores[fault[0]]=fault[1]
		if k.valid(doc):fail("malformed preference "+str(fault));return
		scores[fault[0]]=old
		duet_tests.chart_bad+=1

func check_split():
	if run<0:
		qa_start=Time.get_ticks_msec()
		run=0
		duet_tests={"paths":0,"observations":0,"readings":0,"wrong":0,"snapshots":0,"callbacks":0,"rare":0,"manual":0,"delegate":0,"corrupt":0,"backward":0,"pictured":0,"chart_bad":0,"chart_old":0}
		tests["split"]=duet_tests
		for ch in g.partners.rows:
			for first in [0,1]:
				for i in range(4):
					for j in range(4):
						if i==j: continue
						for end in [0,1]:
							duet_jobs.append([ch,first,i,j,end,false])
							if g.routes.rare.has(ch): duet_jobs.append([ch,first,i,j,end,true])
					duet_jobs.append([ch,first,i,-1,1,false])
	if run>=duet_jobs.size():
		write_results()
		print("SPLIT PASS ",duet_tests," / round trips ",savechecks.size())
		active=false
		g.shutdown()
		return
	var job_args=duet_jobs[run]
	test_assignment(job_args)
	run+=1

func finish_lines():
	for k in range(128):
		if g.s.mode!="talk": return
		count+=1
		g.activate("next")
	fail("stalled split dialogue")

func end_fixture(s):
	s.beat=g.routes.compile(s).size()
	s.mode="finish"
	s.temp={}
	s.quote=""
	s.key=""
	s.shot=""
	s.dialogue=[]
	s.saved_chapters.append(s.chapter)

func exercise_bad_meter():
	# Never save a damaged fixture to disk. Verify that rejecting one cannot
	# poison the canonical tasks or the actor who still holds a staged item.
	for fault in ["actor","pilot","station","pair","index","next","cursor","reference","duplicate","wrong_owner","type","kind","scale","target","unit","volume","sound","future","level","attempts"]:
		var simulated=g.s.duplicate(true)
		var p=simulated.partner
		var m=p.meter
		match fault:
			"actor":p.actor="none"
			"pilot":simulated.solo="j" if p.actor=="b" else "b"
			"station":p.j=p.b
			"pair":p.key="33"
			"index":m.index=-1
			"next":m.next=2
			"cursor":m.cursor=m.tasks[m.index].high+1
			"reference":m.support=8
			"duplicate":m.stamps=[1,1,1]
			"wrong_owner":
				p.actor="j" if p.actor=="b" else "b"
				simulated.solo=p.actor
			"type":m.tasks[m.index]=null
			"kind":m.tasks[m.index].kind="unknown"
			"scale":m.tasks[m.index].high=0
			"target":m.tasks[m.index].aim+=1
			"unit":m.tasks[m.index].unit="?"
			"volume":simulated.vol=30
			"sound":m.played=[0,0]
			"future":m.support=2 if m.index==0 else -1
			"level":m.index=.4
			"attempts":m.attempts=-1
		if g.partners.valid(simulated):fail("bad meter accepted: "+fault+" "+g.s.chapter+" "+p.actor);return
		duet_tests.corrupt+=1
	var old=g.s.duplicate(true)
	old.partner.meter.erase("support")
	if not g.partners.valid(old) or old.partner.meter.stamps!=g.s.partner.meter.stamps:fail("legacy reading lost");return
	duet_tests.backward+=1
	if not g.partners.valid(g.s):fail("live measurement drift");return

func test_assignment(spec):
	var ch=spec[0]
	var first=spec[1]
	var i=spec[2]
	var j=spec[3]
	var option=spec[4]
	var rare=spec[5]
	var k=g.partners
	var a=k.rows[ch]
	var w=k.workshop
	g.flow.fresh(ch)
	g.s.director.gate=rare
	g.s.flags[a.cause]=first
	g.s.clock="10:26"
	end_fixture(g.s)
	var origin=g.s.loc
	if not k.available(): fail("no event "+ch);return
	g.activate("split")
	if g.s.dialogue!=a.open+a.causes[first]: fail("immutable setup");return
	finish_lines()
	if not active: return
	if i==0 and j==1 and option==0:
		roundtrip(ch+"assign")
		if not active: return
		g.activate("assign_leave")
		if k.active() or g.s.loc!=origin: fail("could not withdraw");return
		g.activate("split")
		finish_lines()
	g.activate("station:"+str(i))
	g.activate("station:"+str(i))
	if g.s.partner.j>=0: fail("duplicated agent");return
	var chart=g.s.partner.scores
	if chart.order.size()!=3 or chart.stars[i]>0 or i in chart.order: fail("unconstrained ranker");return
	if j<0:
		exercise_preference(ch,i)
		if not active:return
	if j<0:
		j=chart.order[0]
		duet_tests.delegate+=1
		g.activate("assign_auto")
	else:
		duet_tests.manual+=1
		g.activate("station:"+str(j))
	g.activate("assign_go")
	if g.s.partner.b!=i or g.s.partner.j!=j or g.s.mode!="field": fail("wrong assignment");return
	if rare: duet_tests.rare+=1
	var area="%s%s"%[mini(i,j),maxi(i,j)]
	var z=a.pairs[area]
	if k.pair()!=z: fail("pair mismatch");return
	for who in ["b","j"]:
		var n=i if who=="b" else j
		if g.s.solo!=who or g.s.partner.actor!=who: fail("split viewpoint");return
		var spot=g.flow.active().spots[0]
		g.stage.approach_done(spot.id)
		if not w.active(): fail("no measurement");return
		for e in range(2):
			var q=w.task()
			if first==0 and option==0 and not rare:
				exercise_bad_meter()
				if not active:return
			g.activate("read_scale")
			if w.meter().stamps.size()!=e: fail("unearned measurement");return
			if w.port.active():
				var target=w.port.LABELS[w.port.which(w.meter())][5]
				var correct=[]
				var wrong=[]
				for k2 in 4:
					if target&(1<<k2):correct.append(k2)
					else:wrong.append(k2)
				for k2 in wrong:g.activate("westray:"+str(k2))
				g.activate("read_scale")
				if w.meter().stamps.size()!=e or w.fade_fail<=0.:fail("wrong rim accepted");return
				g.activate("westray:"+str(correct[1]))
				roundtrip("080 single mark")
				if not active:return
				if w.meter().get("port",0)!=(1<<correct[1]):fail("lost single mark");return
				g.activate("westray:"+str(correct[0]))
				g.activate("read_scale")
				if w.meter().stamps.size()!=e+1:fail("scan refused");return
				duet_tests.readings+=1
				continue
			if w.lunch.special() and w.lunch.required(w.meter())!="":
				var key=w.lunch.required(w.meter())
				g.activate("seat:"+w.lunch.TRAPS[key])
				if w.lunch.required(w.meter())!=key or w.lunch.problem.is_empty(): fail("wrong prop yielded datum");return
				g.activate("seat:"+key)
				if w.lunch.required(w.meter())!="":fail("support refused");return
				roundtrip(ch+" reference "+key)
				if not active:return
				if w.lunch.required(w.meter())!="":fail("reference lost");return
			if q.kind=="sound": g.activate("listen")
			var pt=Vector2(w.value_to_x(q.aim),489)
			if q.kind in w.VERT: pt=Vector2(690,w.value_to_y(q.aim))
			g.pointer_down("ws_slide",pt)
			g.pointer_move(pt)
			g.pointer_up("ws_slide",pt)
			if w.meter().cursor!=q.aim: fail("bad cursor "+q.title);return
			roundtrip(ch+"_"+q.title)
			if not active: return
			g.activate("read_scale")
			duet_tests.readings+=1
		if not w.ready(): fail("not ready");return
		g.activate("accept_record")
		roundtrip(ch+"_report_"+who)
		if not active:return
		if g.s.dialogue!=a.sites[n][who].lines: fail("wrong solo lines"); return
		finish_lines()
		if g.s.partner.step!="note" or not g.s.ev.has("split_"+ch+"_"+who): fail("no field notes");return
		var item=g.s.ev["split_"+ch+"_"+who]
		if ch=="080":
			var spec25=g.exhibits.sprite(item)
			if spec25[0]!=w.port.PLATE or spec25[1]!=w.port.cell(n):fail("wrong west shed plate");return
			duet_tests.pictured+=1
		if ch=="001":
			var evidence=g.exhibits.sprite(item)
			var asset=w.lunch.ITEMS[[0,1,3,4][n]]
			if evidence[0]!=asset[0] or evidence[1]!=w.lunch.cut(asset[0],asset[1]):fail("carrier mismatch");return
			duet_tests.pictured+=1
		if not a.sites[n][who].extra in item.note or a.sites[n].item!=item.name: fail("wrong notes");return
		var before=g.s.ev.size()
		g.activate("review_meter")
		g.activate("ws_view:0")
		g.activate("accept_record")
		if g.s.ev.size()!=before or g.s.partner.step!="note": fail("review duplication");return
		g.activate("outgoing")
		duet_tests.observations+=1
	if g.s.dialogue!=z.meet or g.s.has("solo"): fail("meeting");return
	finish_lines()
	for x in range(3):
		if x==z.answer: continue
		g.activate("joint:"+str(x))
		if g.s.dialogue!=z.responses[x]: fail("no counterexample");return
		finish_lines()
		duet_tests.wrong+=1
	if g.s.partner.wrong.size()!=2 or g.s.partner.step!="argue": fail("argue drift");return
	roundtrip(ch+"_argue"+area)
	if not active: return
	g.activate("joint:"+str(int(z.answer)))
	finish_lines()
	g.activate("joint:"+str(option))
	finish_lines()
	if not g.s.has("outings") or not g.s.outings.has(ch): fail("missing result");return
	var mark=g.s.outings[ch]
	if k.active() or k.available() or g.s.mode!="finish" or g.s.ev.size()!=2 or g.s.trust!=z.options[option].delta or mark.title!=z.options[option].title or g.s.loc!=origin: fail("result mismatch");return
	if not g.demo and a.after!=ch:
		if mark.viewed: fail("premature callback");return
		g.flow.fresh(a.after,true)
		end_fixture(g.s)
		if not k.later_due(): fail("callback lost");return
		roundtrip(ch+"_callback"+str(option))
		if not active:return
		if g.s.dialogue!=z.options[option].later: fail("wrong callback");return
		finish_lines()
	if not g.s.outings[ch].viewed or k.later_due(): fail("duplicate callback");return
	duet_tests.callbacks+=1
	if "--pins" in args:
		var baseline=g.s
		for n in range(3):
			var then=g.branches.former(n)
			if then.is_empty() or then.decisions.size()!=n or then.ev.size()!=(2 if n==2 else 0) or then.outings.has(ch) or then.director.record.size()!=(1 if n==2 else 0): fail("pin drift "+str(n));return
			if n==1 and then.partner.b!=i: fail("wrong fixed post");return
			duet_tests.snapshots+=1
		if i==0 and j==1 and option==0:
			var then=g.branches.former(1)
			g.branches.change_to(then)
			g.activate("station:3")
			g.activate("assign_go")
			if g.s.decisions.size()!=2 or g.s.partner.b!=0 or g.s.partner.j!=3: fail("restored assignment drift");return
			g.s=baseline
	duet_tests.paths+=1
	count+=21
	total_chapters+=1


var scene_jobs=[]
var scene_tests={}
var scene_solved={}
var future_flags={}
var future_states={}

func check_rehearsal():
	var k=g.rehearsals
	if run<0:
		qa_start=Time.get_ticks_msec()
		run=0
		scene_tests={"paths":0,"problems":0,"places":0,"hints":0,"wrong":0,"snapshots":0,"archives":0,"rare":0,"manual":0,"delegate":0,"variants":[]}
		tests["rehearsal"]=scene_tests
		var rules=k.table.rules
		if k.rows.is_empty(): fail("missing rehearsal data");return
		for ch in k.rows:
			var a=k.rows[ch]
			var l=a.layout
			if rules.solve(l,l.facts).size()<2: fail("exclusive information not necessary "+ch);return
			var answer=[]
			for m in range(3):
				var full=rules.solve(l,l.facts+a.paths[m].facts)
				if full.size()!=1: fail("no unique route "+ch+str(m));return
				if answer!=[] and full[0]!=answer: fail("channel changed events "+ch);return
				answer=full[0]
				scene_tests.problems+=1
			scene_solved[ch]=answer.duplicate(true)
			print("MODEL ",ch," ",answer)
			for earlier in range(2):
				for who in range(3):
					for d in range(2):
						scene_jobs.append([ch,earlier,who,d,false])
						if g.routes.rare.has(ch): scene_jobs.append([ch,earlier,who,d,true])
				scene_jobs.append([ch,earlier,-1,earlier,false])
	if run>=scene_jobs.size():
		final_shelf()
		if not active: return
		write_results()
		print("REHEARSAL PASS ",scene_tests," / round trips ",savechecks.size())
		active=false
		g.shutdown()
		return
	test_rehearsal(scene_jobs[run])
	run+=1

func test_rehearsal(spec):
	var ch=spec[0]
	var first=spec[1]
	var who=spec[2]
	var decision=spec[3]
	var rare=spec[4]
	var k=g.rehearsals
	var table=k.table
	var a=k.rows[ch]
	var l=a.layout
	var solution=scene_solved[ch]
	var detailed=(first==0 and who==0 and decision==0 and not rare)
	g.flow.fresh(ch)
	g.s.director.gate=rare
	if rare: scene_tests.rare+=1
	g.s.clock="10:26"
	end_fixture(g.s)
	var origin=g.s.loc
	if k.available(): fail("assumed preceding decision"); return
	g.s.flags[a.cause]=first
	if not k.available(): fail("no reconstruction "+ch);return
	g.activate("reconstruct")
	if g.s.dialogue!=a.open+a.causes[first]: fail("wrong preceding decision");return
	if detailed: roundtrip(ch+"_intro")
	if not active:return
	finish_lines()
	if detailed:
		roundtrip(ch+"_offer")
		g.activate("scene_exit")
		if not k.available() or k.active() or g.s.loc!=origin: fail("cannot cancel");return
		g.activate("reconstruct")
		finish_lines()
	if not active:return
	g.activate("scene_detail")
	var rec=g.s.rehearsal.chart
	if rec.order.size()!=3 or not is_equal_approx(rec.stars[0]+rec.stars[1]+rec.stars[2],1.): fail("model scoring");return
	var automatic=who<0
	if automatic:
		who=int(rec.order[0])
		g.activate("scene_auto")
		scene_tests.delegate+=1
	else:
		g.activate("scene_path:"+str(who))
		scene_tests.manual+=1
	if g.s.rehearsal.proposal!=who: fail("wrong proposal");return
	g.activate("scene_go")
	if g.s.dialogue!=a.paths[who].lines or g.s.director.record.size()!=1: fail("wrong channel");return
	if detailed: roundtrip(ch+"_witness")
	if not active:return
	finish_lines()
	if g.s.mode!="rehearse" or g.s.rehearsal.step!="floor" or g.s.ev.size()!=1: fail("missing interview");return
	if detailed:
		var note=table.hint(true)
		if l.locations[solution[0][0]] not in note: fail("wrong hint "+note);return
		scene_tests.hints+=1
		g.activate("model_fact:0")
		if g.s.rehearsal.proof!=0: fail("cannot trace evidence");return
		g.activate("model_time:0")
		table.plant(0,0)
		table.plant(1,0)
		if table.status().filled!=1: fail("overlap");return
		table.undo()
		if table.status().filled!=0: fail("bad undo");return
		var bad=g.s.duplicate(true)
		bad.rehearsal.slots[1]=[1,1,3]
		if k.valid(bad): fail("invalid board accepted");return
	for t in range(4):
		g.activate("model_time:"+str(t))
		if detailed and t==1:
			g.activate("model_copy")
			if table.status().invalid!=[1]: fail("stationary");return
			g.activate("model_undo")
		for actor in range(3):
			g.activate("model_actor:"+str(actor))
			g.activate("model_socket:"+str(solution[t][actor]))
			scene_tests.places+=1
			if t==2 and actor==1 and first==0 and decision==0: roundtrip(ch+"_placing"+str(who))
			if not active:return
	if not table.status().good: fail("physical result "+str(table.status()));return
	g.activate("model_play")
	table.step(1.55)
	if not table.preview: fail("playback");return
	table.step(5.)
	if table.preview or g.s.rehearsal.slots!=solution: fail("preview board mutation");return
	g.activate("model_check")
	if detailed: roundtrip(ch+"_meeting")
	if not active:return
	finish_lines()
	if g.s.rehearsal.step!="claim" or g.s.ev.size()!=2: fail("no timeline");return
	for i in range(3):
		if i==a.answer: continue
		g.activate("scene_answer:"+str(i))
		if g.s.dialogue!=a.responses[i]: fail("wrong counter-evidence");return
		finish_lines()
		scene_tests.wrong+=1
	if g.s.rehearsal.wrong.size()!=2: fail("refutations");return
	g.activate("scene_review:2")
	if detailed: roundtrip(ch+"_review")
	if not active:return
	table.clear(1)
	if not g.s.rehearsal.reading or g.s.rehearsal.frame!=2 or g.s.rehearsal.slots!=solution: fail("review side effect");return
	g.activate("model_check")
	if not k.valid(g.s): fail("invalid review exit");return
	g.activate("scene_answer:"+str(a.answer))
	finish_lines()
	if not active:return
	if g.s.rehearsal.step!="action": fail("missing verdict");return
	if detailed: roundtrip(ch+"_action")
	var o=a.paths[who].options[decision]
	g.activate("scene_answer:"+str(decision))
	if g.s.dialogue!=o.lines: fail("wrong local action");return
	if detailed: roundtrip(ch+"_closing")
	if not active:return
	finish_lines()
	if k.active() or k.available() or g.s.mode!="finish" or g.s.loc!=origin or g.s.trust!=o.delta or g.s.decisions.size()!=2 or g.s.fates[ch].title!=o.title: fail("reconstruction receipt");return
	if g.s.fates[ch].automatic!=automatic or g.s.fates[ch].wrong.size()!=2: fail("bad metadata");return
	if "--pins" in args:
		for i in range(2):
			var then=g.branches.former(i)
			if then.is_empty() or then.fates.has(ch) or then.ev.size()!=2*i or then.director.record.size()!=i or then.rehearsal.step!=["offer","action"][i] or not k.valid(then): fail("snapshot content drift "+str(i));return
			scene_tests.snapshots+=1
		if detailed:
			var prev=g.s
			g.branches.play_from(0)
			g.activate("scene_path:1")
			g.activate("scene_go")
			finish_lines()
			if g.s.ev.size()!=1 or g.s.ev["scene_"+ch+"_extra"].name!=a.paths[1].title: fail("alternate evidence leak");return
			g.branches.restore()
			if g.s.fates[ch].title!=prev.fates[ch].title or g.s.director.seed!=prev.director.seed: fail("snapshot return failed");return
	g.flow.fresh("100",true)
	end_fixture(g.s)
	var vol=str(int(a.vol))
	var future=k.fates
	var code="5"+str(who)+str(decision)
	if future.decode(g.s)!={vol:code} or future.rows[vol].variants[code].lines!=o.later: fail("later story lost"); return
	future.seal()
	future_flags.merge(g.s.flags,true)
	future_states.merge(g.s.fates,true)
	if vol+code not in scene_tests.variants: scene_tests.variants.append(vol+code)
	scene_tests.paths+=1
	total_chapters+=1
	count+=38

func final_shelf():
	var f=g.rehearsals.fates
	if not f.decode({"chapter":"100","mode":"finish","fates":future_states,"flags":{}}).is_empty(): fail("invented state");return
	g.s.flags=future_flags
	g.s.fates=future_states
	g.activate("fates")
	if f.deck.size()!=8 or f.archive: fail("missing current shelf");return
	g.activate("after_all")
	if not f.archive or f.deck.size()!=8: fail("missing archive");return
	for v in f.rows:
		if f.available(v).size()!=6: fail("missing edition");return
		for c in f.available(v):
			g.activate("afcard:"+v)
			g.activate("afedition:"+c)
			g.activate("after_read")
			if f.code!=v+c or not f.playing: fail("wrong edition");return
			if f.data.lines.size()>1:
				g.activate("after_next")
				g.activate("after_leave")
				g.activate("after_read")
				if f.pos!=1: fail("lost bookmark");return
			for i in range(56):
				if f.show_answer: break
				g.activate("after_next")
			if f.answer_strings().size()!=2 or not f.show_answer: fail("missing choices");return
			g.activate("after_next")
			if f.playing or not g.files.profile.after_read.has(v+c): fail("missing read seal");return
			scene_tests.archives+=1
	if not "neighbors" in g.files.profile.ach or "dispatch" in g.files.profile.ach: fail("achievement contamination");return
	g.shell.back()


func check_invitation():
	qa_start=Time.get_ticks_msec()
	var inv=g.routes.invitations
	# The QA fixtures sit outside the playable project, also on packaged runs.
	var ref_path=OS.get_environment("ST_QA_BRANCH_REFERENCE")
	if ref_path.is_empty():
		ref_path=ProjectSettings.globalize_path("res://").path_join("../qa/branch_reference.json").simplify_path()
	var ref=FileAccess.open(ref_path,FileAccess.READ)
	if not ref: fail("no reference file");return
	var samples=g.files.normalized(JSON.parse_string(ref.get_as_text()))
	var traces={}
	var err=.0
	for r in samples:
		if not traces.has(r.ep): traces[r.ep]=inv.state()
		var m=traces[r.ep]
		if m.steps!=r.t or not inv.valid(m): fail("invalid belief");return
		var q=inv.estimate(m,r.mass,r.policies)
		err=maxf(err,absf(m.odds-r.log_odds))
		for i in range(3): err=maxf(err,absf(q.score[i]-r.score[i]))
		for i in range(4):
			err=maxf(err,absf(m.mean[i]-r.mean[i]))
			for j in range(4): err=maxf(err,absf(m.cov[i][j]-r.cov[i][j]))
		inv.observe(m,r.mass,r.policies,r.chosen)
		if err>1.e-8: fail("policy numerical drift "+str(err));return
	g.flow.fresh("001")
	var s=g.s
	var c=[{"policy":0,"name":"A"},{"policy":1,"name":"B"},{"policy":3,"name":"D"}]
	var counts=[0,0,0]
	var fixed=inv.offer(s,c,"001")
	var seed1=s.director.seed
	var a=inv.load_state(s).duplicate(true)
	inv.learn(s,c,1,true)
	if a!=inv.load_state(s): fail("automatic feedback learning");return
	inv.learn(s,c,1,false)
	if inv.load_state(s).steps!=1: fail("no choice recorded");return
	var test_data=inv.offer(s,c,"archive")
	if s.director.seed!=seed1: fail("rare draw changed");return
	for n in range(4096):
		s.director.invitation_nonce=str(n)
		var v=inv.offer(s,c,"test")
		counts[v.novel]+=1
		if v!=inv.offer(s,c,"test") or v.novel not in range(3) or v.suggested not in range(3): fail("nonrepeatable selection");return
		if not is_equal_approx(v.novelty[0]+v.novelty[1]+v.novelty[2],1.): fail("bad weights");return
	for i in range(3):
		if absf(counts[i]/4096.-test_data.novelty[i])>.033: fail("frequency mismatch");return
	tests["invitation"]={"vectors":samples.size(),"error":err,"counts":counts,"expected":test_data.novelty}
	write_results()
	print("INVITATION PASS ",tests.invitation)
	active=false
	g.shutdown()


var street_tests={}
var street_jobs=[]

func check_street():
	var k=g.street
	if run<0:
		qa_start=Time.get_ticks_msec()
		run=0
		street_tests={"sites":[],"manual":0,"prefer":0,"explore":0,"paths":0,"devices":0,"items":0,"echoes":0,"crossings":0,"pins":0,"reject_early":0,"rare":0}
		tests["streets"]=street_tests
		for ch in k.rows:
			if not k.has_site(ch): continue
			street_tests.sites.append(ch)
			for host in range(3):
				for skip in range(3):
					for act in range(2):
						for note in range(2):
							street_jobs.append([ch,host,skip,act,note,false])
							if g.routes.rare.has(ch): street_jobs.append([ch,host,skip,act,note,true])
			for mode in [-1,-2]: street_jobs.append([ch,mode,1,1,1,false])
		if street_jobs.is_empty(): fail("no open sites");return
	if run>=street_jobs.size():
		write_results()
		print("STREET PASS ",street_tests," / round trips ",savechecks.size())
		active=false
		g.shutdown()
		return
	test_street(street_jobs[run])
	run+=1
	
func test_street(spec):
	var ch=spec[0]
	var host=spec[1]
	var missing=spec[2]
	var act=spec[3]
	var use_note=spec[4]==1
	var rare=spec[5]
	var inspect1=host==missing and host==0 and act==0 and not use_note and not rare
	var k=g.street
	var craft=k.craft
	var rules=craft.rules
	var a=k.rows[ch]
	g.flow.fresh(ch)
	g.s.director.gate=rare
	if rare: street_tests.rare+=1
	var sites=g.routes.compile(g.s)
	var original=g.s.loc
	if ch=="001":
		var n=sites.find_custom(func(e):return e.get("id","")=="gap")
		g.s.beat=n-1
		g.flow.next()
		if not g.s.ev.has("gap"): fail("night entered before call");return
	elif ch=="025":
		var n=sites.find_custom(func(e):return e.has("walk_after_line"))
		g.s.beat=n-1
		g.flow.next()
		if "杯" not in g.s.quote: fail("lodging before cup");return
		g.activate("next")
	else:
		end_fixture(g.s)
		if not k.available(): fail("street unavailable "+ch);return
		g.activate("street")
	if not k.active() or not k.valid(g.s): fail("street not active");return
	if inspect1: roundtrip(ch+"_streetInvite")
	if not active:return
	var chart=g.s.walk.chart
	var mode="manual" if host>=0 else ("prefer" if host==-1 else "explore")
	street_tests[mode]+=1
	if host<0:
		host=chart.suggested if mode=="prefer" else chart.novel
		g.activate("walk_"+mode)
	else: g.activate("walk_host:"+str(host))
	var seed_sample=g.s.director.seed
	g.activate("walk_start")
	if not k.valid(g.s) or g.s.dialogue!=a.open: fail("no opening");return
	if g.s.walk.host!=host or g.routes.invitations.load_state(g.s).steps!=(1 if mode=="manual" else 0): fail("implicit training");return
	if inspect1: roundtrip(ch+"_streetIntro")
	finish_lines()
	if not k.roaming() or g.s.walk.step!="seek": fail("no field");return
	g.stage.approach_done("bench1")
	if not k.roaming() or k.ready(g.s.walk): fail("early puzzle");return
	street_tests.reject_early+=1
	if inspect1:
		roundtrip(ch+"_lane")
		g.activate("walk_back")
		g.activate("walk_continue")
	if not active: return
	for i in [host,(host+2)%3,(host+1)%3]:
		for role in (["talk","item","extra"] if i%2==0 else ["extra","item","talk"]):
			if role=="extra" and i==missing and not use_note: continue
			g.stage.approach_done(role+str(i))
			if role=="item":
				if g.s.walk.step!="inspect": fail("not inspecting");return
				g.activate("study:1")
				g.activate("work_check")
				if g.s.walk.tested or g.s.walk.step!="inspect": fail("accepted single reading");return
				g.activate("study:0")
				if inspect1: roundtrip(ch+"_inspect"+str(i))
				g.activate("study:1")
				g.activate("work_check")
				street_tests.items+=1
			if g.s.dialogue!=a.people[i][{"talk":"talk","item":"observe","extra":"aside"}[role]]: fail("wrong interaction "+role);return
			finish_lines()
	if not k.ready(g.s.walk): fail("missing participation");return
	g.stage.approach_done("bench1")
	finish_lines()
	if g.s.walk.step!="bench": fail("no bench");return
	g.activate("work_commit")
	if g.s.walk.step!="bench": fail("premature acceptance");return
	var which=[posmod(missing+1,3),posmod(missing+2,3)]
	if act==1: which.reverse()
	for i in range(2):
		g.activate("piece:"+str(which[i]))
		g.activate("socket:"+str(i))
	if g.s.walk.board.slots!=which: fail("wrong hands");return
	if inspect1:
		roundtrip(ch+"_craft")
		var corrupt=g.s.duplicate(true)
		corrupt.walk.board.slots[1]=corrupt.walk.board.slots[0]
		if k.valid(corrupt): fail("duplicate item");return
		g.activate("walk_roam")
		g.stage.approach_done("bench1")
		if g.s.walk.board.slots!=which: fail("lost trial");return
	var b=g.s.walk.board
	if b.v in [2,4,8]:
		craft.listen(b)
		for i in range(80): craft.update(.1)
	for iteration in range(50):
		if rules.solved(b): break
		if b.v==4 and rules.matches(b):
			g.activate("listen")
			for i in range(32):
				craft.update(.1)
				if craft.playback<0.:break
			if craft.playback>=0. or not b.checked:fail("marble did not reach exit");return
			continue
		var step=rules.advice(b)
		if step.is_empty(): fail("no way to finish");return
		g.activate("spin:"+str(step[0])+":"+str(step[1]))
		count+=1
		if inspect1 and iteration==0:
			roundtrip(ch+"_trial")
			if not active: return
			b=g.s.walk.board
			g.activate("work_undo")
	if not rules.solved(b): fail("blocked device "+str(b));return
	street_tests.devices+=1
	g.activate("work_commit")
	var crossid=str(host)+str(missing)
	if g.s.walk.missing!=missing or g.s.dialogue!=a.crossings[crossid].lines: fail("crossing mismatch "+crossid);return
	if inspect1: roundtrip(ch+"_cross")
	finish_lines()
	if inspect1: roundtrip(ch+"_resolve")
	if not active:return
	street_tests.crossings+=1
	g.activate("walk_reply:"+str(act))
	if g.s.dialogue!=a.people[missing].actions[act].lines: fail("unrelated response");return
	finish_lines()
	var result=g.s.walks[ch]
	if not k.roaming() or g.s.walk.step!="return" or result.echo!=use_note: fail("wrong echo");return
	if result.echo: street_tests.echoes+=1
	if result.host!=host or result.action!=act or result.missing!=missing: fail("wrong record");return
	if inspect1: roundtrip(ch+"_view")
	g.stage.approach_done("door2")
	if g.s.dialogue!=a.exit: fail("exit");return
	for i in range(a.exit.size()): g.activate("next")
	if k.active() or k.available(): fail("looped visit");return
	if ch=="001":
		if not g.s.ev.has("gap") or g.s.key!="morning": fail("skipped morning");return
	elif ch=="025":
		if not "二十二点四十七" in g.s.quote or g.s.line!=1: fail("lost transfer");return
	elif g.s.mode!="finish" or g.s.loc!=original: fail("not restored");return
	if g.s.director.seed!=seed_sample or g.s.director.gate!=rare: fail("seed changed");return
	if g.s.decisions.size()!=3: fail("decision count");return
	if "--pins" in args:
		for n in range(3):
			var earlier=g.branches.former(n)
			if earlier.is_empty() or not k.valid(earlier) or earlier.walk.step!=["invite","bench","resolve"][n] or earlier.walks.has(ch) or earlier.director.record.size()!=mini(1,n) or earlier.decisions.size()!=n: fail("street snapshot "+str(n));return
			if n==0 and not earlier.walk.people.is_empty(): fail("backfilled observations");return
			if n==1 and earlier.walk.missing>=0: fail("backfilled outcome");return
			street_tests.pins+=1
	if not g.demo:
		g.flow.fresh(g.flow.following(),true)
		if g.s.walks[ch].title!=result.title: fail("carry");return
	street_tests.paths+=1


func audit_early_sheets(med):
	var sheet=g.s.bag
	var beat=g.flow.active()
	var checks={"legacy":0,"forged":0,"valid":0}
	var before=sheet.duplicate(true)
	# A 0.20 save could contain any subset of the six provenance tags.
	for mask in 64:
		var state=g.s.duplicate(false)
		state.bag=sheet.duplicate(true)
		var b=state.bag
		b.erase("seals")
		b.erase("etched")
		for k in 6:
			if mask & (1<<k):b.placed[str(k)]=k%2
		var tags=b.placed.duplicate()
		if not med.valid(state,beat):fail("lost legacy tags "+str(mask));return false
		med.init_sheet(b)
		if not med.valid(state,beat) or b.placed!=tags or med.ready(b)!=(mask==63):fail("reassigned prior date "+str(mask));return false
		checks.legacy+=1
		for v in 4:
			b.seals.dates=v
			b.seals.paired=false
			var can=(v&1==0 or mask&21==21) and (v&2==0 or mask&42==42)
			if med.valid(state,beat)!=can:fail("wrong dated subset "+str([mask,v]));return false
			if can:checks.valid+=1
			else:checks.forged+=1
	for name in ["owner","tooth","dates","turn","pair","mode","type","missing","field","version","wrong_set","extra","side","bad_roll","slot","side_step"]:
		var state=g.s.duplicate(false)
		state.bag=sheet.duplicate(true)
		var b=state.bag
		match name:
			"owner":state.chapter="075"
			"tooth":b.tapped=[1,1]
			"dates":b.seals.dates=4
			"turn":b.seals.dial=1
			"pair":b.seals.paired=true
			"mode":state.mode="talk"
			"type":b.seals.paired=1
			"missing":b.seals.erase("roll")
			"field":b.placed["3"]=0
			"version":b.seals.v=3
			"wrong_set":b.placed["5"]=true
			"extra":b.placed["6"]=0
			"side":b.seals.side=99
			"bad_roll":b.seals.roll=-1
			"slot":b.slot=3
			"side_step":b.seals.side=0
		if med.valid(state,beat):fail("accepted invalid docket "+name);return false
		checks.forged+=1
	if sheet!=before:fail("dental audit changed active case");return false
	tests["seals_archive"]=checks
	return true

func cold_bench():
	var card=g.bench.Cold
	var k=g.s.bag.tool
	var order=[[0,1,2],[0,2,1],[1,2,0],[1,0,2],[2,0,1],[2,1,0]][posmod(run,6)]
	var start=g.s.duplicate(true)
	start.bag.erase("cold")
	start.bag.erase("imprints")
	start.bag.tapped=[1]
	if not card.valid(start):fail("old state rejected "+k);return false
	card.prepare(start.bag)
	if not card.valid(start) or start.bag.imprints.prior!=[1] or not start.bag.imprints.frames.is_empty():fail("invented position on old save");return false
	# Do not deliberately add mistakes to the rare qualification checks.
	# The ordinary cases independently exercise all rejected operations.
	if k=="chair" and run<4:
		g.activate("cm:site:302")
		g.activate("cm:take")
		if not g.s.bag.tapped.is_empty():fail("seam recorded");return false
	for j in order:
		if k=="chair":
			g.activate("cm:site:"+str(card.SEAT[j]))
			var middle=card.desired(j)
			var off=Vector2.from_angle(deg_to_rad(middle+180.))*152.
			if run<4:
				g.activate("cm:glass",g.bench.cradle.CENTER+off)
				g.activate("cm:take")
				if j in g.s.bag.tapped:fail("wrong side of arc");return false
			g.activate("cm:glass",g.bench.cradle.CENTER-off)
		else:
			g.activate("bx:part:"+str(j))
			if j==2:g.activate("bx:joint:"+str(run%2))
			elif j==1:g.activate("bx:slot:2")
			if run<4:
				g.activate("bx:take")
				if j in g.s.bag.tapped:fail("invalid field accepted");return false
			if j==2:g.activate("bx:joint:"+str(1-run%2))
			else:g.activate("bx:slot:1")
		if not card.valid(g.s):fail("invalid in-progress registration "+k);return false
		roundtrip("forensic_position_"+k+str(j))
		if not active:return false
		g.activate("cm:take" if k=="chair" else "bx:take")
		if not j in g.s.bag.tapped or not card.valid(g.s):fail("failed to reproduce finding "+str([k,j,g.s.bag]));return false
		var clone=g.s.duplicate(true)
		clone.bag.imprints.frames[-1][2]=-1
		if card.valid(clone):fail("accepted wrong element");return false
		clone=g.s.duplicate(true)
		clone.temp.pending="bag"
		if card.valid(clone):fail("accepted unrelated exhibit");return false
		clone=g.s.duplicate(true)
		clone.bag.tapped.append(j)
		if card.valid(clone):fail("repeated evidence");return false
		clone=g.s.duplicate(true)
		clone.bag.cold["u" if k=="chair" else "zone"]=1001
		if card.valid(clone):fail("out of range");return false
		roundtrip("forensic_held_"+k+str(j))
		if not active:return false
	return g.bench.is_ready() and g.s.bag.tapped==order


func audit_enamel():
	var e=g.bench.dentistry.etch
	var med=g.bench.dentistry.seals
	var beat=g.flow.active()
	if not e.episode(g.s.bag) or not med.valid(g.s,beat):fail("trace init");return false
	var wrong=0
	for k in 10:
		var alt=g.s.duplicate(false)
		alt.bag=g.s.bag.duplicate(true)
		var q=alt.bag.etched
		match k:
			0:q.open=2
			1:q.paths[1]=e.last(1)
			2:q.paths[0]=-1
			3:q.paths=[1,true]
			4:q.linked=true
			5:alt.bag.placed["1"]=1
			6:alt.bag.erase("etched")
			7:alt.bag.seals.v=1
			8:alt.bag.step=2
			9:q.paths=[2]
		if med.valid(alt,beat):fail("accepted bad enamel state "+str(k));return false
		wrong+=1
	g.activate("set_dental")
	if g.s.bag.step!=1:fail("unread image");return false
	var count=0
	for i in ([1,0] if run%2 else [0,1]):
		g.activate("wear:"+str(i))
		if g.s.bag.etched.open!=i:fail("zoom surface");return false
		for j in e.last(i):
			if e.nearest(i,e.point(i,j))!=float(j):fail("bad plate transform");return false
			if not e.follows(i,float(j),j+1.,e.point(i,j+1)):fail("rejected known contour");return false
			if e.follows(i,float(j),j+1.,e.point(i,j+1)+Vector2(0,61)):fail("off crest credited");return false
			count+=1
		if i==1 and e.follows(i,0.,e.last(i),e.point(i,e.last(i))):fail("shortcut across enamel");return false
		g.activate("med_trace:next")
		roundtrip("crown_mid_"+str(i))
		if not active:return false
		g.activate("med_trace:back")
		g.activate("wear:"+str(i))
		if g.s.bag.etched.paths[i]!=e.SPLIT[i]:fail("held trace section not retained");return false
		for part in range(e.SPLIT[i],e.last(i),e.SPLIT[i]):g.activate("med_trace:next")
		if i not in g.s.bag.tapped:fail("rubbing not collected");return false
		g.activate("med_trace:back")
	if run==3:
		g.activate("med_trace:0")
		if g.s.bag.etched.linked:fail("wear mistaken for shape");return false
	g.activate("set_dental")
	if g.s.bag.step!=1:fail("missing handwritten link");return false
	g.activate("med_trace:1")
	roundtrip("crown_receipt")
	if not active or not g.s.bag.etched.linked:fail("unrecorded shape proof");return false
	tests["enamel"]={"denied":wrong,"probes":count,"slots":3,"no_chord":true}
	return true

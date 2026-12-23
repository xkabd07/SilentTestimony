extends RefCounted
# Structural companion to the pointer replays. Uses isolated QA storage.
var t
var g
var report={"masks":[],"doors":0,"pairs":0,"readbacks":0,"different_views":0,"replays":0,"returns":0,"bad_states":0,"backup_reads":0,"keyboard":0,"pauses":0,"separate_ledgers":0}
var visited=[]
var mask=0
func _init(tape,game):
	t=weakref(tape)
	g=game
func require(ok,reason):
	if not ok and t.get_ref().active: t.get_ref().fail("interior "+str(mask)+" / "+reason)
	return ok
func story():
	t.get_ref().finish_lines()
	return t.get_ref().active
func same_data(a,b):
	return t.get_ref().same(a,b)
func save(tag):
	if not require(g.flow.signature()!="invalid","cannot serialize "+tag): return false
	t.get_ref().roundtrip(tag)
	return t.get_ref().active
func invalids(n):
	var active_session=g.s
	var test_source={"meta":{"chapter":"001","signature":g.flow.signature()},"session":g.s.duplicate(true)}
	for part in ["id","seen","pairs","room","angle","step","hand","key","look","choice","position","entry","inside","door","seat","depth","stage","pilot","note","test","back","carry","lit","brought","extra","next","inset","east","pick","alternate"]:
		var copy=test_source.duplicate(true)
		copy.session.annex.erase(part)
		if not require(not g.environs.valid(copy.session),"accepted missing "+part): return false
		report.bad_states+=1
	for pair in [["annex",null],["test",{}],["inside",true],["id",8],["depth",-1],["key",null],["position",[0]],["position",[.2,".6"]],["seen",[1,1]],["pairs",["00"]],["room",19],["step",10],["stage","unknown"],["pilot",2],["choice",0],["next",4],["entry",[]]]:
		var copy=test_source.duplicate(true)
		if pair[0]=="annex": copy.session.annex=pair[1]
		else: copy.session.annex[pair[0]]=pair[1]
		if not require(g.files.write_protected("slot12",copy),"could not make QA fixture"): return false
		if not require(not g.files.resume(12) and is_same(active_session,g.s),"invalid loaded "+str(pair)): return false
		report.bad_states+=1
	if not g.files.put(12) or not g.files.put(12):
		require(false,"cannot stage backup")
		return false
	var path=g.files.root+"slot12.json"
	if not require(path.begins_with("user://quality/verify/"),"unsuitable test location"): return false
	var f=FileAccess.open(path,FileAccess.WRITE)
	f.store_string('{"schema":5,"data":"incomplete","sha256":"invalid"}')
	f.close()
	if not require(g.files.resume(12) and g.files.unreadable.has("slot12") and g.s.annex.id==n,"backup "+str(n)): return false
	if not require(g.files.put(12) and not g.files.unreadable.has("slot12"),"recover "+str(n)): return false
	report.backup_reads+=1
	return true
func pause():
	var s=g.s.duplicate(true)
	g.activate("menu")
	if not require(g.shell.panel=="pause","pause"): return false
	g.key_event(KEY_ESCAPE)
	if not require(g.shell.panel=="" and same_data(s.annex,g.s.annex),"pause drift"): return false
	report.pauses+=1
	return true
func inspect(n,i,tag):
	var c=g.environs.cur()
	var need=c.rooms[i].agent
	var place="e_obs"+str(i)
	if g.s.annex.pilot==need:
		g.key_event(KEY_R)
		if not story(): return false
	g.stage.approach_done(place)
	if not require(g.s.mode=="talk" and g.s.annex.key=="surface","insufficient viewpoint"): return false
	if not story(): return false
	g.key_event(KEY_R)
	if not story(): return false
	if not require(g.s.annex.pilot==need and i not in g.s.annex.seen,"view changed credit"): return false
	g.stage.approach_done(place)
	if not require(g.s.mode=="annex" and g.s.annex.stage=="inspect","observation failed"): return false
	g.key_event(KEY_RIGHT)
	g.activate("a_record")
	if not require(g.s.annex.stage=="inspect" and g.s.annex.test==[1],"one side accepted"): return false
	if mask==0:
		if not save(tag+"_sample"+str(i)): return false
		g.key_event(KEY_Q)
		if not require(g.s.annex.test.is_empty(),"reset sampling"): return false
		g.key_event(KEY_RIGHT)
	g.key_event(KEY_LEFT)
	if not require(g.environs.desk.ready(),"second side"): return false
	g.activate("a_record")
	if not story(): return false
	var id="room%d_%d"%[n,i]
	if not require(g.s.ev.has(id) and i in g.s.annex.seen and g.files.profile.cabinet.has("A%dobs%d"%[n,i]),"unregistered "+id): return false
	var old=g.s.director.discovered
	g.stage.approach_done(place)
	g.activate("a_record")
	if not require(g.s.director.discovered==old and g.s.mode=="field","duplicate discovery"): return false
	report.different_views+=1
	report.keyboard+=2
	return true
func joins(n,tag):
	g.key_event(KEY_C)
	var c=g.environs.cur()
	var order=["12","02","01"] if n!=2 else ["01","12","02"]
	for code in order:
		if not require(g.s.annex.stage=="join","join menu closed early"): return false
		g.activate("a_item:"+code[0])
		if mask==0 and not save(tag+"_link"+code): return false
		g.activate("a_item:"+code[1])
		if not require(g.s.annex.linked==c.links[code].good,"wrong pair "+code): return false
		if not story(): return false
		if not require(code in g.s.annex.pairs,"pair forgotten"): return false
		report.pairs+=1
	return require(g.s.mode=="field" and g.s.annex.linked,"cannot leave join")
func latch(n,tag):
	g.stage.approach_done("e_door")
	if not story(): return false
	if not require(g.s.annex.stage=="door","door absent"): return false
	if mask==0:
		if not pause() or not save(tag+"_door") or not invalids(n): return false
		g.key_event(KEY_ESCAPE)
		if not require(g.s.mode=="field","exit latch"): return false
		g.stage.approach_done("e_door")
		if not require(g.s.annex.stage=="door","latch reentry"): return false
	if n==1:
		g.key_event(KEY_RIGHT)
		g.activate("a_open")
		if not require(not g.s.annex.inside,"only heard one sound"): return false
		g.key_event(KEY_LEFT)
		g.activate("a_open")
		if not require(not g.s.annex.inside,"wrong final hold"): return false
		g.key_event(KEY_RIGHT)
		if mask==0 and not save(tag+"_quiet"): return false
		g.activate("a_open")
	elif n==2:
		for i in 12: g.key_event(KEY_RIGHT)
		g.activate("a_open")
		if not require(not g.s.annex.inside,"light from wrong side"): return false
		g.activate("a_reverse")
		g.key_event(KEY_LEFT)
		g.activate("a_open")
		if not require(not g.s.annex.inside,"unmatched arcs"): return false
		if mask==0 and not save(tag+"_lamp"): return false
		g.key_event(KEY_RIGHT)
		g.activate("a_open")
	else:
		for x in ["carry","receive","prop","carry","release"]: g.activate("a_act:"+x)
		if not require(not g.s.annex.inside and g.s.annex.step==0,"premature release"): return false
		for x in ["prop","carry","receive","release_r"]:
			g.activate("a_act:"+x)
			if mask==0 and not save(tag+"_tray_"+x): return false
		if not require(not g.s.annex.inside and g.s.annex.step==2,"wrong hand"): return false
		g.activate("a_act:receive")
		g.activate("a_act:release")
	if not require(g.s.annex.inside and g.s.annex.room==3 and g.s.annex.door,"still closed"): return false
	if mask==0 and not save(tag+"_inside"): return false
	g.stage.approach_done("e_back")
	if not require(not g.s.annex.inside and g.s.annex.door,"door not retained"): return false
	g.stage.approach_done("e_door")
	if not require(g.s.annex.inside,"second visit"): return false
	report.doors+=1
	return true
func choose(n,tag):
	g.stage.approach_done("e_keepsake")
	if not story(): return false
	var p=(mask>>(n-1))&1
	if not require(g.s.annex.stage=="decide","no choice"): return false
	if mask==0 and (not save(tag+"_decision") or not pause()): return false
	var before=g.s.decisions.size()
	var count=g.s.director.record.size()
	var prefs=g.s.director.prefs.duplicate()
	var policy=int(g.environs.cur().secret.options[p].policy)
	var learnt=g.s.director.get("attentions",{}).duplicate(true)
	g.activate("a_choose:"+str(p))
	if mask<2 and not save(tag+"_made"+str(p)): return false
	if not story(): return false
	var key="001.nook"+str(n)
	if not require(not g.s.annex.inside and g.s.flags.get(key,-1)==p and g.s.director.record.size()==count and g.s.decisions.size()==before+1 and is_equal_approx(g.s.director.prefs[policy],prefs[policy]+2.25) and learnt!=g.s.director.attentions,"missing decision"): return false
	if "--pins" in t.get_ref().args:
		var y=g.branches.former(before)
		if not require(not y.is_empty() and not y.flags.has(key) and y.annex.choice==-1 and y.annex.stage=="decide" and y.director.record.size()==count and same_data(y.director.prefs,prefs) and same_data(y.director.get("attentions",{}),learnt),"bad pre-choice"): return false
		g.branches.play_from(before)
		if not require(g.s.mode=="annex" and g.s.annex.choice==-1,"replaying"): return false
		g.activate("a_choose:"+str(1-p))
		if not story(): return false
		if not require(g.s.flags[key]==1-p,"other option"): return false
		g.branches.restore()
		if not require(g.s.flags[key]==p and g.s.annex.choice==p and g.s.decisions.size()==before+1,"lost present"): return false
		report.replays+=1
		report.returns+=1
	g.stage.approach_done("e_door")
	g.stage.approach_done("e_keepsake")
	if not require(g.s.mode=="field" and g.s.decisions.size()==before+1,"second choice in same run"): return false
	g.stage.approach_done("e_back")
	if n==3:
		for id in ["ledger_ship","ledger_lu"]:
			g.stage.approach_done(id)
			if not require(g.shell.panel=="notes" and g.s.ev.has(id),"ledger read"): return false
			g.activate("back")
			if not require(g.shell.panel=="","cannot close note"): return false
			report.separate_ledgers+=1
	return true
func one(n):
	visited.append(n)
	var tag="nook"+str(n)
	if mask==0:
		if not save(tag+"_floor"): return false
		if not pause(): return false
	if not require(g.s.annex.choice==-1 and g.s.annex.pairs.is_empty(),"progress leaked across runs"): return false
	g.stage.approach_done("e_egg")
	if not story(): return false
	if not require(g.s.annex.egg and g.files.profile.cabinet.has("A%degg"%n),"missing egg"): return false
	for i in ([0,2,1] if mask%2==0 else [2,1,0]):
		if not inspect(n,i,tag): return false
	if not joins(n,tag) or not latch(n,tag) or not choose(n,tag): return false
	return require(g.files.profile.cabinet.has("A%dspecial"%n),"no keepsake")
func process():
	var a=t.get_ref()
	if a.run<0:
		a.qa_start=Time.get_ticks_msec()
		a.run=0
		a.tests["interiors"]=report
	if mask==8:
		a.write_results()
		print("INTERIORS PASS ",report," slots ",a.savechecks.size())
		a.active=false
		g.shutdown()
		return
	a.run=1
	a.intended=mask%4
	visited=[]
	a.marked={}
	a.current_choice=0
	g.start_game()
	for i in 2200:
		if not a.active: return
		if g.s.mode=="finish":
			if not require(visited==[1,2,3],"missing visit"): return
			for n in range(1,4):
				var old=g.s.explored[str(n)]
				if not require(old.replied and old.choice==((mask>>(n-1))&1) and old.pairs.size()==3 and old.egg,"wrong callback"): return
				var expected=g.environs.atlas[str(n)].secret.options[old.choice].title
				if not require(g.s.log.any(func(row): return row[0]=="回访" and row[1]==expected),"wrong memory"): return
				report.readbacks+=1
			if not require(g.s.ev.has("dental") and g.s.ev.has("local") and g.s.ev.has("twins"),"lost main investigation"): return
			a.total_chapters+=1
			report.masks.append(mask)
			print("MASK ",mask," OK ",a.count," / ",g.s.decisions.size())
			mask+=1
			return
		var n=g.environs.number()
		if n>0 and n not in visited and g.s.mode=="field":
			if not one(n): return
		else: a.play_action()
	a.fail("interior action budget")

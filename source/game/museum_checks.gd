extends RefCounted
# Run only in the disposable verify directory. Test profile migration and
# show that the scrapbook can never set a current case flag or clue.
var report={"questions":0,"wrong_retries":0,"pins":0,"cast":0,"photos":0,"samples":0,"routes":0,"preserved":0,"migrated":0}
var t
var g
var first={}
func _init(tape,game):
	t=weakref(tape)
	g=game
func require(ok,msg):
	if not ok and t.get_ref().active: t.get_ref().fail("museum "+msg)
	return ok
func process():
	var a=t.get_ref()
	if a.run>=0:return
	a.run=1
	a.qa_start=Time.get_ticks_msec()
	a.tests["museum"]=report
	var c=g.cabinet
	var m=g.museum
	if not require(g.files.root.begins_with("user://quality/verify/"),"unexpected folder"):return
	if not require(c.memo.proof.is_empty() and c.memo.people.is_empty(),"new profile has spoilers"):return
	if not verify_old_reads(c):return
	g.key_event(KEY_I)
	if not require(g.shell.panel=="museum" and not m.record.got and not m.can_view(),"title library"):return
	g.key_event(KEY_ESCAPE)
	if not require(g.shell.panel=="","early exit"):return
	g.start_game()
	a.intended=0
	if not require(g.files.put(8),"no early file"):return
	first=g.s.duplicate(true)
	a.current_choice=0
	for k in 2800:
		if not a.active:return
		if g.s.mode=="finish":break
		a.play_action()
	if not require(g.s.mode=="finish","end"):return
	a.total_chapters=1
	for i in 9:
		if not require("L1_%02d"%i in c.memo.places,"missing "+str(i)):return
	for e in g.s.ev:
		if not require("001/"+e in c.memo.proof,"missing evidence "+e):return
	if not require(c.memo.bonus.has("watch"),"watch hidden"):return
	a.roundtrip("gallery")
	if not a.active:return
	var s=g.s.duplicate(true)
	g.key_event(KEY_I)
	if not require(g.shell.panel=="museum" and not g.auto and not g.fast,"pause"):return
	if not require(m.data.size()==6 and m.record.got and m.data[2].size()==15,"layout"):return
	for k in 6:
		m.library(k)
		if not m.record.get("got",false):continue
		g.key_event(KEY_F)
		if not require(m.record.key in c.memo.star,"favorite"):return
		report.pins+=1
		g.activate("mi_only")
		if not require(m.list.size()==1 and m.record.got,"filter"):return
		g.activate("mi_all")
	# Unlock only scrapbook teaching samples, using no case flags or evidence.
	for job in c.JOB_SIGHTS.values():c.unlock(job)
	m.load_data()
	m.library(1)
	for i in [9,10,11,0,1,2,3,4,5,6,7,8]:
		var expected=("L1_%02d" if i<9 else "J1_%02d")%i
		var index=-1
		for k in m.list.size():
			if m.list[k].id==expected:index=k
		if not require(index>=0,"missing "+expected):return
		m.show(index)
		if not require(m.plot_number()==i,"wrong observation for "+expected):return
		g.activate("mi_zoom")
		if not require(m.zoom,"inspection"):return
		g.activate("mi_detail:0")
		g.activate("mi_quiz")
		if not require(not m.question,"skipped second point"):return
		g.activate("mi_label:1")
		g.activate("mi_quiz")
		if not require(m.question,"cannot answer"):return
		var correct=int(m.record.page.test.good)
		g.activate("mi_answer:"+str(1-correct))
		if not require(not c.memo.tests.has(m.record.id),"accepted false answer"):return
		report.wrong_retries+=1
		g.activate("mi_answer:"+str(correct))
		if not require(c.memo.tests.has(m.record.id),"right answer rejected"):return
		if not require(("watchful" in g.files.profile.ach)==(i==8),"wrong award for "+expected):return
		if not require(("thirdhand" in g.files.profile.ach)==(i==11 or i<9),"job award "+expected):return
		report.questions+=1
		g.activate("mi_review")
		g.key_event(KEY_ESCAPE)
		if not require(g.shell.panel=="museum" and not m.zoom,"zoom escape"):return
	m.library(0)
	for index in 2:
		g.activate("mi_watch")
		var w=m.watch
		if not require(w.running and w.reading==18,"watch start"):return
		for k in 35:
			if w.mode=="desk":break
			g.key_event(KEY_SPACE)
		if not require(w.mode=="desk","read scene"):return
		g.key_event(KEY_LEFT)
		g.key_event(KEY_ENTER)
		if not require(w.mode=="wrong","missed error"):return
		for k in 8:
			if w.mode=="desk":break
			g.key_event(KEY_SPACE)
		g.activate("mw_old")
		g.key_event(KEY_ESCAPE)
		if not require(w.running and w.reading==17 and w.mode=="desk","stamp restoration"):return
		for k in 5:g.key_event(KEY_RIGHT)
		g.key_event(KEY_ENTER)
		if not require(w.mode=="right" and w.reading==22,"success"):return
		for k in 14:
			if w.mode=="ask": break
			g.key_event(KEY_SPACE)
		g.key_event(KEY_1+index)
		if not require(w.option==index and w.mode=="branch","choose"):return
		g.activate("mw_reel")
		g.key_event(KEY_ESCAPE)
		for k in 31:
			if w.mode=="done":break
			g.key_event(KEY_SPACE)
		if not require(w.mode=="done" and c.memo.bonus.has("watch"+str(index)),"branch completion"):return
		g.key_event(KEY_ESCAPE)
		if not require(not w.running and g.shell.panel=="museum" and g.vocals.preview=="","scene exit"):return
		report.routes+=1
	if not require("watchful" in g.files.profile.ach and "four" in g.files.profile.ach,"awards"):return
	g.key_event(KEY_I)
	if not require(g.shell.panel=="" and a.same(g.s,s),"leak to story"):return
	report.preserved+=1
	if not require(g.files.resume(8),"resume earlier file"):return
	if not require(g.s.ev.is_empty() and g.s.flags==first.flags and a.same(g.s.director,first.director) and c.memo.proof.size()>=s.ev.size(),"leak to slot"):return
	report.preserved+=1
	g.files.flush()
	var archived=g.files.read_protected("profile")
	if not require(archived.scrapbook.has("star") and a.same(archived.scrapbook,c.memo),"profile write"):return
	g.files.profile.erase("scrapbook")
	var migrated=preload("res://game/cabinet.gd").new(g)
	migrated.restore(s)
	if not require(migrated.memo.proof.size()>=s.ev.size() and "b" in migrated.memo.people and "j" in migrated.memo.people and "watch" in migrated.memo.bonus,"upgrade"):return
	report.migrated=migrated.memo.voice.size()
	g.files.profile.scrapbook=c.memo
	for code in c.db.voices:
		var clip=c.db.voices[code]
		c.remember(clip.who,clip.text)
		if not require(code in c.memo.voice,"key "+code):return
	for id in c.db.cast: c.meet(id)
	for id in c.life:c.unlock(id)
	m.load_data()
	m.library(1)
	var inspected=0
	for i in m.list.size():
		if not m.list[i].page.has("close25"):continue
		m.show(i)
		m.click("mi_lens",Vector2.ZERO)
		if not require(m.zoom and not m.use_lens and m.key(KEY_E) and m.use_lens,"close detail"):return
		m.click("mi_focus25:pic",Vector2.ZERO)
		if not require(not m.use_lens and m.back() and not m.zoom,"close picture toggle"):return
		inspected+=1
	if not require(inspected>=12,"missing life details"):return
	report.inspect_life=inspected
	for item in c.objects: g.files.profile.cabinet[item.id]=true
	var all=c.gather()
	report.cast=all[0].size()
	report.samples=all[4].size()
	report.photos=all[3].size()
	report.life=c.memo.places.size()
	for k in [0,1,2,3,4]:
		for item in all[k]:
			if not require(item.got,"locked "+item.id):return
	if not require(a.same(g.s.ev,first.ev) and g.s.chapter=="001","collection changed case"):return
	a.write_results()
	print("MUSEUM PASS ",report)
	a.active=false
	g.shutdown()

func verify_old_reads(c):
	var profile=g.files.profile
	var history=c.db.get("history",{})
	if history.is_empty():
		return require(g.files.books.size()==1,"missing recall in full game")
	var stored=profile.read
	var marks=profile.scrapbook
	var voice=c.db.voices.values()[0].read[0]
	var empty={}
	empty[voice]=false
	empty["d379e7ccc8023230"]=false
	empty["ff450df2cfd36a56"]=0
	empty["9999999999999999"]=true
	empty["2067f3e749aaf831"]="true"
	empty["ed70c4305c50f7a8"]=1
	profile.read=empty
	profile.scrapbook={}
	var old=preload("res://game/cabinet.gd").new(g)
	if not require(old.memo.people.is_empty() and old.memo.voice.is_empty(),"unread false flag revealed a character"):return false
	old.recall({"d379e7ccc8023230":true})
	if not require(old.memo.people=={"袁顺生":true} and old.memo.voice.is_empty(),"0.19 single read"):return false
	var n=old.memo.people.size()
	var second=history["桑芮"][0]
	var test={}
	test["ff450df2cfd36a56"]=true
	test[second]=true
	old.recall(test)
	old.recall(test)
	if not require(old.memo.people.size()==n+2 and old.memo.people.has("桑芮") and old.memo.people.has("范伯"),"new and old merged twice"):return false
	if not require(old.memo.proof.is_empty() and old.memo.bonus.is_empty() and old.memo.items.is_empty() and old.memo.places.is_empty(),"actor recall leaked a result"):return false
	report.recall_actors=old.memo.people.size()
	report.strict_negative=6
	var doors=["门房","静水门房","北岸门房","书记员","宁川书记员","宁川接诊护士","护士","三合口引导员","三合口送药员"]
	var tested=0
	for key in doors:
		for stamp in history[key]:
			var flags={}
			flags[stamp]=true
			old.memo.people.clear()
			old.recall(flags)
			if not require(old.memo.people.size()==1 and key in old.memo.people,"other porter unlocked"):return false
			tested+=1
	for line in g.files.books["053"].beats[4].lines:
		var bits=line.split("|")
		if bits[0]!="门房":continue
		old.memo.people.clear()
		old.remember("门房",bits[2])
		if not require(old.memo.people=={"静水门房":true},"porter saved under wrong identity"):return false
		tested+=1
	for line in g.files.books["073"].beats[0].lines:
		var bits=line.split("|")
		if bits[0]!="护士":continue
		old.memo.people.clear()
		old.remember("护士",bits[2])
		if not require(old.memo.people=={"护士":true},"ward nurse linked to night shift"):return false
		tested+=1
	if not require(tested>=7,"no live porter lines"):return false
	report.porter_lines=tested
	var aliases=0
	for alias in old.SAME_PERSON:
		var target=old.SAME_PERSON[alias]
		if not c.db.cast.has(alias) or not c.db.cast.has(target):continue
		profile.read={}
		profile.scrapbook={"people":{alias:true},"star":{"0_"+alias:true},"seen":{"0_"+alias:true}}
		var upgraded=preload("res://game/cabinet.gd").new(g)
		if not require(upgraded.memo.people.has(target) and upgraded.memo.seen.has("0_"+target) and upgraded.memo.star.has("0_"+target),"lost prior read or favorite "+alias):return false
		if not require(not upgraded.memo.star.has("0_"+alias) and not upgraded.memo.seen.has("0_"+alias),"stale favorite "+alias):return false
		upgraded.memo.people.clear()
		upgraded.meet(alias)
		upgraded.meet(target)
		if not require(upgraded.memo.people.size()==1 and upgraded.memo.people.has(target),"same witness split "+alias):return false
		aliases+=1
	report.aliases=aliases
	if not require(aliases==8,"alias map drift"):return false
	profile.read=stored
	profile.scrapbook=marks
	return require(c.memo.people.is_empty(),"test carried over")


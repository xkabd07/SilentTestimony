extends RefCounted
# Automated state tests, isolated user://quality/verify/<id> profile only.
# Check both speakers, all spring offsets, out-of-order touches, cancellation,
# old records, corrupted return destinations and changes to case data.
var g
var tape
var last={}
var checks={"palm":0,"permits":0,"clock":0,"abandon":0,"damaged":0,"legacy":0,"bounds":[]}
var rank=0

func _init(t,game):
	tape=t
	g=game

func bad(label):
	if tape.active:tape.fail("held / "+label)
	return false

func start(id):
	g.screen="play"
	g.flow.fresh(g.handling.OWNER[id])
	var s=g.s
	if id=="001":
		s.beat=2
		s.temp={"pending":"valve","seen":[]}
		g.gauge.enter()
		tape.finish_lines()
	else:
		tape.end_fixture(s)
		s.loc="归档现场"
		s.clock="10:26"
	last=s.duplicate(true)
	if not g.handling.ready_for(id):return bad("no access "+id)
	g.handling.start(id)
	return g.handling.active()

func returned(empty=false):
	if g.handling.active():return bad("unable to leave")
	var a=g.s
	for name in g.handling.RETURN+["mode","chapter","beat","ev","ledger","temp","trust","links","bag","decisions","saved_chapters","director","outings"]:
		if not tape.same(a.get(name),last.get(name),name):return bad("return changed "+name)
	if empty and a.flags!=last.flags:return bad("abandonment marked complete")
	if g.flow.signature()=="invalid":return bad("invalid return destination")
	return true

func inspect(label):
	if not tape.active:return false
	var sig=g.flow.signature()
	if sig=="invalid" or not sig.begins_with("hand3/"):return bad("signature "+label+" "+sig)
	var historic=g.s.duplicate(true)
	historic.examine.v=1
	historic.examine.erase("origin")
	historic.examine.erase("stow")
	if not g.handling.closing(g.s.examine):
		if not g.flow.signature(historic).begins_with("hand1/"):return bad("backward compatibility")
		checks.legacy+=1
	for k in ["return","moved","talk","wrong","subpart","ensemble","remote","callback","origin","stow","dials","direction","flags","attempt","owner","concurrent","inside","plot","bag"] + (["voice","actor","line"] if g.s.mode=="talk" else ["part"]):
		var flawed=g.s.duplicate(true)
		var item=flawed.examine
		match k:
			"return":item.old.loc="意外地点"
			"moved":flawed.loc="意外地点"
			"talk":item.old.dialogue=["n|calm|x"]
			"wrong":item.old.line=-1
			"subpart":item.old["examine"]={}
			"ensemble":item.old.ensemble=[{}]
			"remote":item.old.remote=17
			"callback":item.old.after="handwork"
			"origin":item.origin=false
			"stow":item.stow=4
			"dials":item.first=4
			"direction":item.swapped=2
			"flags":item.marks=8
			"attempt":item.attempts=-1
			"owner":item.id="001" if item.id!="001" else "pair"
			"concurrent":flawed.walk={"id":"leak"}
			"inside":flawed.after="next"
			"plot":item.phase=9
			"bag":
				if item.id=="001":flawed.bag.gx=-87.
				else:flawed.saved_chapters=[]
			"voice":flawed.quote+="?"
			"actor":flawed.who="invalid"
			"line":flawed.line=99999
			"part":item.part="touch"
		if g.flow.signature(flawed)!="invalid":return bad(label+" accepted "+k)
		checks.damaged+=1
	tape.roundtrip(label)
	if not tape.active:return false
	if g.flow.signature()!=sig:return bad("signature lost "+label)
	return true

func tap(id):
	if not tape.active:return
	tape.count+=1
	if g.s.mode!="handling":bad("not ready "+id);return
	g.handling.click("hf:"+id)
	g.handling.step(.3)

func test_one(id,number):
	if not start(id):return false
	var tag=id+str(number)
	var m=g.handling
	if not inspect(tag+"open"):return false
	tape.finish_lines()
	if not inspect(tag+"ready"):return false
	if id=="pair":
		tap("b" if number==0 else "j")
		tape.finish_lines()
	tap("leave")
	if not returned(true):return false
	checks.abandon+=1
	m.start(id)
	tape.finish_lines()
	match id:
		"001":
			tap("body")
			if not inspect(tag+"wrong"):return false
			tape.finish_lines()
			tap("left" if number==0 else "right")
			if not inspect(tag+"one"):return false
			tap("right" if number==0 else "left")
			tape.finish_lines()
			tap("press")
			checks.palm+=1
		"pair":
			var who="b" if number==0 else "j"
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
			if g.s.flags.get("001.touched_pair")!=who or not g.s.flags.get("001.hand_"+who,false):return bad("credit")
			checks.permits+=1
		"098":
			g.s.examine.offset=number
			tap("clock")
			tap("fan1")
			if not inspect(tag+"fan"):return false
			tap("fan0")
			tape.finish_lines()
			tap("trace1")
			if not inspect(tag+"first"):return false
			tap("trace0")
			tap("one")
			tape.finish_lines()
			tap("swap")
			tap("trace0")
			if not inspect(tag+"swap"):return false
			tap("trace1")
			if not inspect(tag+"strip"):return false
			tap("rule")
			tap("pick_1")
			if not inspect(tag+"zero"):return false
			for row in [false,true]:
				var dial=m.surface.clocks
				var gap=dial.reading(g.s.examine,1,row)-dial.reading(g.s.examine,0,row)
				if gap!=number+(1 if row else -1):return bad("wrong interval")
			checks.bounds.append([number-.5,number+.5])
			tap("common")
			checks.clock+=1
	if id!="pair":
		if not inspect(tag+"finish"):return false
		tape.finish_lines()
	if not returned():return false
	if not g.files.profile.ach.has(m.TROPHY[id]):return bad("achievement "+id)
	return true

func process():
	if rank==0:
		tape.qa_start=Time.get_ticks_msec()
		tape.run=0
		tape.tests["held"]=checks
	var all=[["001",0],["001",1],["pair",0],["pair",1]]
	if g.files.books.has("098"):all+=[["098",2],["098",3],["098",4]]
	if rank>=all.size():
		tape.write_results()
		print("HELD PASS ",checks," saves=",tape.savechecks.size())
		tape.active=false
		g.shutdown()
		return
	if not test_one(all[rank][0],all[rank][1]):bad("case "+str(rank));return
	rank+=1
	tape.run=rank

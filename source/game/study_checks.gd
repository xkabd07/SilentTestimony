extends RefCounted
# QA paths live here only. They pass through the same actionable hot spots
# as all other inputs. The recording path also tests unsuccessful inferences.
const WALK={
	"readerfocus":["insert","sharper","sharper","sharper","capture","matte","softer","softer","softer","capture","headInk","hookGap","signTest","record"],
	"trackglass":["regMinus","regMinus","combine","westPlus","westPlus","eastMinus","eastMinus","span","copy","original","adopt","outside","inside","retain","record"],
	"rivertext":["topRead","preface","under","bassRead","bindreed","peel","intro","outer","huai","hold","annex","record"],
	"wellproof":["worker","shoes","flange","flipwell","printnum","lateink","flipwell","wellletter","wellcrate","flange","separate","record"],
	"astrometry":["leaf","middle","level","bind","sample0","sample1","sample2","sample3","where","index","flyby","source","insert","record"],
	"custodygap":["skim","fan","code2","pair","a1","b1","measureGap","retain","record"],
	"exposure":["zhou","jiang","ear","flip","flip","trial","east","rightMatch","composite","record"],
	"pressure":["film1","film2","level","rest","mechanic","record"],
	"grain":["skim","rim","leaf1","rim","leaf2","rim","ink","flip","sample","ink","limit","record"],
	"sleeve":["next","detailA","detailB","blank","cite","next","detailA","detailB","cite","next","detailA","detailB","cite","record"],
	"parallax":["east","east","lock","lamp2","earlier","earlier","compare","measure","asset0","asset2","asset1","admit","asset0","admit","asset2","admit","record"],
	"custody":["lock0","mouth1","lock1","mouth2","lock2","mouth0","single","record"],
	"vacancy":["slip0","bed2","slip2","bed1","slip1","bed0","test","bed0","verify","record"]}
const RETRY={
	"readerfocus":["insert","capture","ring6","capture","ring0","matte","capture","capture","ring4","matte","capture","signTest","tailInk","hookGap","signTest","headInk","signTest","record"],
	"trackglass":["combine","regAt3","combine","span","westAt4","span","eastAt4","span","copy","adopt","original","copy","adopt","original","adopt","outside","retain","inside","outside","retain","inside","retain","record"],
	"rivertext":["topRead","bassRead","before","bindreed","under","bindreed","preface","cell0","cell4","after","under","bindreed","peel","travelcopy","allcopy","intro","hold","huai","outer","port","void","annex","record"],
	"wellproof":["flipwell","lateink","printnum","flipwell","shoes","worker","flange","wellletter","wellcrate","worker","shoes","flange","rename","undo","migrate","separate","record"],
	"astrometry":["leaf","bind","left","middle","bind","lower","level","bind","sample3","sample0","sample2","sample1","beacon","repeat","where","flyby","index","source","flyby","index","source","ninth","absent","insert","record"],
	"custodygap":["fan","skim","code1","pair","code0","pair","code2","pair","a2","b0","measureGap","a1","measureGap","b1","measureGap","fraud","vote","retain","record"],
	"exposure":["ear","jiang","zhou","flip","flip","trial","west","leftMatch","east","leftMatch","undo","rightMatch","consent","stand","composite","record"],
	"pressure":["film0","film2","level","film1","rest","level","identity","undo","mechanic","record"],
	"grain":["rim","skim","rim","leaf1","rim","leaf2","rim","flip","ink","flip","ink","flip","cross","sample","ink","deny","limit","record"],
	"sleeve":["detailA","detailB","cite","next","detailA","detailB","blank","cite","next","detailA","detailB","cite","next","cite","record"],
	"parallax":["lock","stop2","lock","point1","lamp1","compare","lamp3","compare","lamp2","compare","earlier","earlier","compare","revise","measure","asset0","asset1","asset2","admit","asset1","admit","asset0","admit","asset2","admit","record"],
	"custody":["lock0","mouth3","mouth1","lock1","mouth2","lock2","mouth0","three","single","record"],
	"vacancy":["slip0","bed0","slip2","bed1","slip1","bed2","test","slip1","bed0","test","bed1","verify","bed0","verify","record"]}
const PULL={
	"readerfocus":{"insert":[1240,638,"testpaper"],"ring6":[995,338,"sharper"],"ring0":[60,705,"softer"],"ring4":[558,244,"barrel"],"headInk":[558,314,"sight"],"hookGap":[514,440,"sight"]},
	"trackglass":{"regAt3":[676,397,"reg"],"westAt4":[560,399,"west"],"eastAt4":[1040,399,"east"]},
	"rivertext":{"preface":[1225,576,"lever"],"before":[514,665],"under":[593,668],"after":[669,671],"peel":[1010,540]},
	"wellproof":{"worker":[400,356],"shoes":[482,503],"flange":[801,385],"printnum":[206,607,"slider"],"lateink":[808,601,"slider"]},
	"astrometry":{"leaf":[673,365],"middle":[865,268,"hinge"],"level":[296,541,"grip"],"sample3":[812,500,"veil"],"sample2":[654,547,"veil"],"sample1":[493,479,"veil"],"sample0":[294,433,"veil"]},
	"custodygap":{"skim":[570,371],"fan":[949,381],"code2":[694,446,"selector"],"a2":[587,333,"top"],"b0":[1044,510,"bottom"],"a1":[481,350,"top"],"b1":[1213,510,"bottom"]},
	"exposure":{"zhou":[271,670],"jiang":[427,670],"ear":[319,279],"east":[1128,435],"west":[861,435]},
	"pressure":{"film1":[341,288],"film2":[859,268],"level":[455,619],"rest":[610,529]},
	"grain":{"leaf2":[751,375],"flip":[1043,408]},
	"sleeve":{"detailA":[541,333],"detailB":[488,275],"next":[875,415]},
	"parallax":{"east":[1010,503],"asset0":[1120,191]},
	"custody":{"lock0":[411,457],"lock1":[807,302],"lock2":[1373,392]},
	"vacancy":{}}
static func exercise(tape,g):
	var d=g.cases.study
	var name=d.key
	var step=g.s.temp.study.turns.size()
	var tags=tape.tests.get("study",{})
	if tags.is_empty():
		tape.tests["study"]=tags
	if not tags.has(name):tags[name]={"completed":0,"inputs":0,"reload":0,"invalid":0}
	var r=tags[name]
	if name=="parallax" and step==0 and not r.has("traces"):
		if not cadence_checks(d,r):
			tape.fail("observation, phase, inference, or 0.24 recovery")
			return
	if name=="vacancy" and step==0 and not r.has("permutations"):
		if not dispatch_checks(d,r):
			tape.fail("bed replay, drag, dispatch, or 0.24 recovery")
			return
	if step>=WALK[name].size():
		tape.fail("study progress lost "+d.serial())
		return
	if step==int(WALK[name].size()*.5) and r.reload==0:
		var saved=d.state.duplicate(true)
		var before=g.flow.signature()
		if before=="invalid":tape.fail("study signature "+name);return
		tape.roundtrip("study_mid_"+name)
		if not tape.active:return
		if not saved==d.state or d.desk.pressed!="" or before!=g.flow.signature():tape.fail("study drift "+name);return
		r.reload+=1
		for fault in range(6):
			var s=g.s.duplicate(true)
			match fault:
				0:s.temp.study.turns=["record"]
				1:s.temp.study.turns=["invented"]
				2:s.temp.study.version=0
				3:s.temp.study.turns=[{}]
				4:s.temp.study.unit="sleeve" if name!="sleeve" else "pressure"
				5:s.temp.study["done"]=true
			if g.flow.signature(s)!="invalid":tape.fail("unearned study "+name+"/"+str(fault));return
			r.invalid+=1
	var token=WALK[name][step]
	g.activate("study:"+token)
	r.inputs+=1
	if token=="record":
		if g.s.mode=="study" or d.ACH[name] not in g.files.profile.ach:tape.fail("study archive "+name);return
		r.completed+=1
	elif not d.active() or d.state.error or g.s.temp.study.turns.size()!=step+1:tape.fail("study step "+name+" "+token+" "+str(d.state));return
static func cadence_checks(d,r):
	var legacy=["east","east","lock","point4","point5","asset0","asset2","asset1","admit","asset0","admit","asset2","admit"]
	for k in range(legacy.size()+1):
		var old=d.replay({"unit":"parallax","version":1,"turns":legacy.slice(0,k)})
		if old.is_empty() or old[0].done(old[1])!=(k==legacy.size()):return false
	if not d.replay({"unit":"parallax","version":2,"turns":legacy}).is_empty():return false
	var m=d.new_desk("parallax",2)
	var right=0
	var chosen=0
	for n in range(1,4):
		for phase in range(8):
			var v=m.begin()
			for premature in ["measure","earlier","compare","asset0","lamp2","slip8","slipjunk","point4"]:
				if m.react(v,premature):return false
			var ops=["stop2","lock","lamp"+str(n),"slip"+str(phase),"compare"]
			for k in ops:
				if not m.react(v,k):return false
			var reload=d.replay({"unit":"parallax","version":2,"turns":ops})
			if reload.is_empty() or reload[1]!=v:return false
			if v.paired!=(n==2 and phase==2) or v.found or v.error==v.paired:return false
			if not v.paired:
				if m.react(v,"measure") or m.react(v,"asset1"):return false
				continue
			right+=1
			for op in ["keep","revise","measure"]:
				var w=v.duplicate(true)
				if not m.react(w,op) or w.found!=(op=="measure") or w.error==w.found:return false
				if w.found:chosen+=1
	r.traces=24
	r.matches=right
	r.conclusions=chosen
	r.legacy_prefixes=legacy.size()+1
	return right==1 and chosen==1

static func dispatch_checks(d,r):
	var count=0
	var paths=0
	var success=0
	var unit="vacancy"
	var m=d.new_desk(unit,2)
	var v=m.begin()
	if m.react(v,"record") or m.react(v,"verify") or m.react(v,"test") or m.react(v,"drop21junk"):return false
	var legacy=["rail0","rail1","rail2","tag0","tag1","tag2","tag1","verify"]
	for n in range(legacy.size()+1):
		var old=d.replay({"unit":unit,"version":1,"turns":legacy.slice(0,n)})
		if old.is_empty() or old[0].done(old[1])!=(n==legacy.size()):return false
	for ix in [[0,1,2],[0,2,1],[1,0,2],[1,2,0],[2,0,1],[2,1,0]]:
		count+=1
		var steps=[]
		v=m.begin()
		for i in 3:
			var a="slip"+str(ix[i])
			var b="bed"+str(i)
			var op=m.gesture(v,a,b,Vector2(0,-280),Vector2(m.BAY[i],421))
			if not m.react(v,op):return false
			steps.append(op)
		if not m.react(v,"test"):return false
		steps.append("test")
		var loaded=d.replay({"unit":unit,"version":2,"turns":steps})
		if loaded.is_empty() or loaded[1]!=v:return false
		if v.aligned!=(ix==[1,2,0]) or v.error==v.aligned:return false
		for pick in 3:
			var w=v.duplicate(true)
			paths+=1
			if not m.react(w,"bed"+str(pick)):return false
			var tried=m.react(w,"verify")
			if tried!=v.aligned:return false
			if w.sent:
				if ix!=[1,2,0] or pick!=0 or m.react(w,"bed1"):return false
				success+=1
			elif v.aligned and not w.error:return false
	v=m.begin()
	for op in ["drop00","drop21","drop12","test","drop10","test","bed1","verify","bed0","verify"]:
		if not m.react(v,op):return false
	r.permutations=count
	r.evaluated=paths
	r.authorized=success
	r.legacy_prefixes=legacy.size()+1
	return success==1 and m.done(v)

static func plan(driver,g):
	var name=g.cases.study.key
	var desk=g.cases.study
	var pattern=RETRY[name] if driver.control_test else WALK[name]
	if driver.once("desk_"+name):
		var i=0
		for op in pattern:
			var id="study:"+op
			var hold=3.04 if i==0 or op in ["record","cite","single","verify","mechanic","admit","limit"] else 1.92
			if driver.control_test and i==3 and "--desk-save" in OS.get_cmdline_user_args():
				driver.chain([["save",1.16],["slot:4",1.65],["tab:load",1.42],["slot:4",1.64],["accept",1.55]])
			if driver.input_desk=="" and name=="wellproof" and op=="flange" and i>8:
				driver.drag("study:template","@",hold,.93,driver.INV,Vector2(801,385))
			elif driver.input_desk=="" and PULL[name].has(op):
				var q=PULL[name][op]
				driver.drag("study:"+q[2] if q.size()>2 else id,"@",hold,.93,driver.INV,Vector2(q[0],q[1]))
			else:driver.tap(id,hold)
			i+=1
	elif desk.active():driver.finish(false,"复核中途停止 "+desk.serial())


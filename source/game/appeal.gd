extends RefCounted
# Records a local chain of custody. A request is distinct from the five exhibits,
# the three checks and filing the narrow objection at the end of the chapter.
const CHOICE="050.appeal_event"
const SOURCES=["summary","unlock","cal","prop","right"]
const RESULTS=["dial:24","cross:1:right","argue:2"]

static func requested(s):
	return s.get("flags",{}).get(CHOICE,-2)==0

static func accept(s,take):
	s.flags[CHOICE]=take
	s.director.gate=false
	s.director.erase("appeal")
	if take==0:
		s.director.appeal={"first":s.beat+1,"checks":[],"filed":false,"seed":int(s.director.seed)}

static func papers(s):
	return s.ev if s.chapter=="050" else s.ledger.get("050",{})

static func has_sources(s,first):
	var records=papers(s)
	if not records is Dictionary:return false
	for id in SOURCES:
		var row=records.get(id,{})
		if not row is Dictionary or row.get("id","")!=id or row.get("chapter","")!="050" or row.get("at",-1)!=first+1:return false
	return true

static func success(s,b):
	if s.chapter!="050" or not requested(s) or not s.director.has("appeal"):return
	var entry=s.director.appeal
	var pos=s.beat-entry.first-2
	if pos!=entry.checks.size() or pos<0 or pos>=3 or not has_sources(s,entry.first):return
	var result=""
	match b.type:
		"dial":result="dial:"+str(int(s.temp.n))
		"cross":result="cross:"+str(int(s.temp.selected))+":"+s.temp.proof
		"argue":result="argue:"+str(int(b.answer))
	if result==RESULTS[pos]:entry.checks.append(result)

static func after_check(s,first):
	if s.chapter!="050":return 3
	var offset=int(s.beat)-first
	var resolved=s.mode=="talk" and s.after=="next" and offset in [2,3,4]
	return clampi(offset-2+(1 if resolved else 0),0,3)

static func chosen(s):
	for d in s.get("decisions",[]):
		if d is Array and d.size()>4 and d[0]=="050" and d[4] is Dictionary and d[4].get("id","")=="appeal_event":
			return d[4].get("index",-1)==0
	return false

static func accrued(s,total):
	if not requested(s) or not chosen(s):return false
	var entry=s.director.get("appeal",{})
	if not entry is Dictionary or not entry.get("first") is int or not entry.get("checks") is Array:return false
	if entry.get("seed",-1)!=s.director.get("seed",-2) or entry.first<1:return false
	if s.chapter=="050" and (entry.first!=total-6 or s.beat<entry.first or s.beat>total):return false
	var expected=after_check(s,entry.first)
	if entry.checks.size()!=expected or entry.checks!=RESULTS.slice(0,expected):return false
	var need=s.chapter!="050" or s.beat>=entry.first+2
	return not need or has_sources(s,entry.first)

static func file(s,total):
	if s.chapter!="050" or not requested(s):return
	s.director.gate=false
	if s.beat!=total or not accrued(s,total):return
	s.director.appeal.filed=true
	s.director.gate=true

static func valid(s,total):
	if not requested(s):return not s.director.get("gate",false) and not s.director.has("appeal")
	if not accrued(s,total):return false
	var filed=s.chapter!="050" or s.beat==total
	if s.chapter!="050" and ("050" not in s.get("saved_chapters",[]) or int(s.chapter.left(3))<51):return false
	return s.director.get("gate",false)==filed and s.director.appeal.get("filed")==filed

static func recover(s,total):
	# Legacy 0.19 only set a boolean on choosing 'stay'. Infer an in-flight
	# check from the successful reply, never from an incorrect reply or press.
	if not requested(s) or s.director.has("appeal") or not chosen(s):return
	var first=total-6
	if s.chapter!="050":
		var rows=papers(s)
		if not rows is Dictionary or not rows.get("summary") is Dictionary:return
		first=int(rows.summary.get("at",-1))-1
	var filed=s.chapter!="050" or s.beat==total
	s.director.appeal={"first":first,"checks":RESULTS.slice(0,after_check(s,first)),"filed":filed,"seed":int(s.director.seed)}
	s.director.gate=filed


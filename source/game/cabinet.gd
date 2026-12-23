extends RefCounted
# Profile entries are memories, never session evidence. This is a one-way projection.
# Only aliases with matched name, job and scene provenance. Homonyms stay separate.
const SAME_PERSON={"颜雯":"清洁员颜雯","周姨":"家属会周姨","旅客邬梅":"邬梅","负责干柜的苟艾":"苟艾","宣梨":"译铃员宣梨","石牧":"木匠石牧","胡尾":"运纸员胡尾","梅杜":"北区代表梅杜"}
const GROUPS=["人物","见闻","珍藏","证物","原声","成就"]
const SECTIONS=["人物簿","港口见闻","走访珍藏","证物留影","声音收藏","纪念印"]
const FIRST=["雾里的两根缆","夜里的轮供","耳后短振","象牙色外层","右侧两枚蓝晶","铭刻凭证","船钟与港钟","住舱扫描","冷柜常亮小号"]
const JOB_SIGHTS={"rpreceipt":"J1_09","rklocal":"J1_10","rlcab":"J1_11"}
const EVIDENCE={"window":0,"heater":1,"mail":2,"keys":5,"local":6,"delta":7,"seal":8}
const CLUE_ART={"rpreceipt":"ticketbag","rpcounter":"feeslot","rpadd":"heshift","rlcab":"mealtray","rlplate":"stair27","rlstub":"mealport","receipt":"unfold","seal":"witness22","keys":"bag","parkcard":"bag","oldpen":"bag","coat":"bag","chair":"clamp","body":"bodycg","boots":"tidestep22","p7":"papercg","dental":"twocalendars","ledger_ship":"twocalendars","local":"crown","stub":"sealspool","writes":"wakeclip22","delta":"pulse23","homebook":"pulse23","window":"rainsound22","heater":"sling23","mail":"behindear","twins":"readingbow22","contract":"annex3c","palm":"fingerprint22","ledger_lu":"annex3c","claim":"doorcg"}
var g
var db
var memo
var life={}
var objects=[]
func _init(game):
	g=game
	db=g.files.read_json("res://data/museum.json")
	var user=g.files.profile
	for k in ["cabinet","scrapbook"]:
		if not user.get(k) is Dictionary: user[k]={}
	memo=user.scrapbook
	for k in ["people","places","items","star","seen","tests","bonus","voice","proof","study"]:
		if not memo.get(k) is Dictionary: memo[k]={}
	for old in SAME_PERSON:
		var canon=SAME_PERSON[old]
		if not db.cast.has(canon) or not db.cast.has(old):continue
		if memo.people.get(old,false)==true:record("people",canon,true)
		for section in ["seen","star"]:
			var token="0_"+old
			if memo[section].has(token):
				record(section,"0_"+canon,memo[section][token])
				memo[section].erase(token)
				g.files.dirty=true
	for r in db.life: life[r.id]=r
	for id in JOB_SIGHTS:
		if memo.proof.has("001/"+id):unlock(JOB_SIGHTS[id])
	for code in db.voices:
		var row=db.voices[code]
		for h in row.read:
			if user.read.get(h) is bool and user.read[h]:
				meet(row.who)
				if not memo.voice.has(code): memo.voice[code]=true
				break
	recall(user.read)
	for ch in g.files.profile.complete: chapter(ch)
	for n in range(1,4):
		var p="A"+str(n)
		var c=g.environs.preview(n)
		if c.is_empty(): continue
		for i in 3:
			var r=c.rooms[i]
			objects.append({"id":p+"obs"+str(i),"title":r.item,"area":r.name,"desc":r.use,"detail":r.note,"asset":"echoitem"+str(n),"sprite":i,"chapter":"001"})
		objects.append({"id":p+"egg","title":c.egg.name,"area":c.rooms[c.egg.room].name,"desc":c.egg.note,"detail":c.place,"asset":"quiet23" if n==3 else "echoextra"+str(n),"sprite":1 if n==3 else 0,"chapter":"001"})
		objects.append({"id":p+"special","title":c.secret.keepsake,"area":c.secret.name,"desc":c.secret.note,"detail":c.place,"asset":"echoextra"+str(n),"sprite":0 if n==3 else 1,"chapter":"001"})
func recall(reads):
	if not reads is Dictionary or reads.is_empty():return
	for actor in db.get("history",{}):
		if actor in memo.people:continue
		for key in db.history[actor]:
			if reads.get(key) is bool and reads[key]:
				meet(actor)
				break

func record(section,key,value):
	if memo[section].has(key): return
	memo[section][key]=value
	g.files.dirty=true
func meet(actor):
	actor=g.flow.names_back.get(actor,actor)
	if actor=="许其安": actor="老许"
	if db.cast.has(SAME_PERSON.get(actor,"")):actor=SAME_PERSON[actor]
	if actor in db.cast: record("people",actor,true)
func unlock(id):
	if id in life: record("places",id,true)
func first(i): unlock("L1_%02d"%i)
func remember(actor,quote):
	if actor=="n" or not quote: return
	if actor=="许其安": actor="老许"
	var token=(actor+"|"+quote).sha256_text().left(18)
	meet(db.get("local25",{}).get(token,actor))
	if db.voices.has(token): record("voice",token,true)
func read(s):
	if s.mode!="talk": return
	remember(s.who,s.quote)
	if s.chapter!="001": return
	match s.key:
		"window": first(0)
		"heater": first(1)
		"wake":
			if s.line>=3: first(4)
		"paper","rail","visitor","morning": first(3)
		"seal": first(8)
		"keys": first(5)
func evidence(v):
	if not v.has("id") or not v.has("chapter"): return
	if v.chapter=="001" and v.id in EVIDENCE: first(EVIDENCE[v.id])
	if v.chapter=="001" and v.id in JOB_SIGHTS:unlock(JOB_SIGHTS[v.id])
	var key=v.chapter+"/"+v.id
	if memo.proof.has(key): return
	# Keep first discovery details, not flags, relationship scores, private save data or branch links.
	var safe={}
	for k in ["name","source","date","note","chapter","loc","id","kind","certainty"]:
		safe[k]=str(v.get(k,""))
	record("proof",key,safe)
func chapter(ch):
	if not g.files.books.has(ch): return
	if ch=="001":
		for i in [2,3,4,6,7]: first(i)
		for actor in ["b","j","x","t","w","l"]: meet(actor)
		record("bonus","watch",true)
	else:
		for r in db.life:
			if r.chapter==ch: unlock(r.id)
func restore(s):
	# Old slots are upgraded strictly from their own history and only after validation.
	if s.is_empty(): return
	for row in s.ev.values():
		if row is Dictionary: evidence(row)
	for l in s.log:
		if l is Array and l.size()>=2 and typeof(l[0])==TYPE_STRING and typeof(l[1])==TYPE_STRING:
			var w=g.flow.names_back.get(l[0],l[0])
			if w=="智核": w="s"
			if w=="许其安":w="老许"
			if w in db.cast: remember(w,l[1])
func get_voice(k):
	return db.voices.get(k,{})
func toggle(key):
	if memo.star.has(key): memo.star.erase(key)
	else: memo.star[key]=true
	g.files.dirty=true
	g.sound.fx("ink")
func test_result(id):
	record("tests",id,true)
	var base_set=true
	for n in 9:
		if not memo.tests.has("L1_%02d"%n):base_set=false
	if base_set:g.files.earn("watchful")
	for code in JOB_SIGHTS.values():
		if not memo.tests.has(code):return
	g.files.earn("thirdhand")
func learn(id,k):
	if not memo.study.has(id): memo.study[id]=[]
	if k not in memo.study[id]:
		memo.study[id].append(k)
		g.files.dirty=true
func still_missing():
	return ["去窗边看看","检查供暖的地方","读完清晨委托","随白序出门","看看床尾的东西","翻查随身件","对照医疗记录","试着修漏","勘验柜门"]
func show_card(id):
	return {"id":id,"title":db.cast[id].name,"got":memo.people.has(id),"hint":"继续走访，听一听对方说话。","who":id}
func gather():
	# Unlock order is populated once per visit. Avoid building an entire archive each frame.
	var data=[[],[],[],[],[],[]]
	var order=db.first.duplicate()
	for k in db.cast:
		if k not in order: order.append(k)
	for k in order:
		if db.cast.has(SAME_PERSON.get(k,"")):continue
		if k in db.cast:
			data[0].append(show_card(k))
	var n=0
	for r in db.life:
		var hint=r.get("hint","读完第 "+r.chapter+" 章")
		if n<9: hint=still_missing()[n]
		n+=1
		data[1].append({"id":r.id,"title":r.title,"got":r.id in memo.places,"hint":hint,"page":r})
	for r in objects:
		data[2].append({"id":r.id,"title":r.title,"got":r.id in g.files.profile.cabinet,"hint":["","在旧港公寓换个视角","走进第三殡仪馆外廊","到附件库寻找空托"][int(r.id[1])],"page":r})
	for k in memo.proof:
		var row=memo.proof[k]
		if not row is Dictionary or not g.files.books.has(row.get("chapter","")): continue
		data[3].append({"id":k,"title":row.name,"got":true,"hint":"","page":row})
	for k in db.voices:
		if not g.vocals.index.has(k): continue
		var v=db.voices[k]
		data[4].append({"id":k,"title":v.text,"got":k in memo.voice,"who":v.who,"hint":"在剧情中读完这句有声对白。","page":v})
	for k in g.files.ACHIEVES:
		var a=g.files.ACHIEVES[k]
		data[5].append({"id":k,"title":a[0],"got":k in g.files.profile.ach,"hint":"在调查或重访中点亮。","desc":a[1]})
	for i in 6:
		var enabled=[]
		var locked=[]
		for r in data[i]:
			r.key=str(i)+"_"+r.id
			if r.got: enabled.append(r)
			else: locked.append(r)
		if i==3 or i==4: enabled.reverse()
		data[i]=enabled+locked
	return data

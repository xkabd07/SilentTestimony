extends RefCounted
# A save stores only committed hand movements. Neither a selected answer nor
# a count of finished marks is trusted when loading a partially examined piece.
const PARTS={
	"readerfocus":preload("res://world/readerfocus.gd"),
	"trackglass":preload("res://world/trackglass.gd"),
	"rivertext":preload("res://world/rivertext.gd"),
	"wellproof":preload("res://world/wellproof.gd"),
	"astrometry":preload("res://world/astrometry.gd"),
	"custodygap":preload("res://world/custodygap.gd"),
	"exposure":preload("res://world/exposure.gd"),
	"pressure":preload("res://world/pressure.gd"),
	"grain":preload("res://world/grain.gd"),
	"vacancy":preload("res://world/vacancy.gd"),
	"custody":preload("res://world/custody_leaf.gd"),
	"sleeve":preload("res://world/sleeve.gd"),
	"parallax":preload("res://world/parallax.gd")}
const LABEL={
	"readerfocus":"弯钩里的光",
	"trackglass":"轮迹上的两把尺",
	"rivertext":"词序与转写",
	"wellproof":"工务照原袋",
	"astrometry":"星图上的第三十一槽",
	"custodygap":"跨日的空档",
	"exposure":"照片里的窗光",
	"pressure":"落笔的轻重","grain":"斜照纸背","vacancy":"当班能接哪一床",
	"custody":"留存的三处","sleeve":"干柜中的签条","parallax":"舷窗上的第二盏灯"}
const PROOF={"readerfocus":["reading"],"trackglass":["original","extract","outside","second"],"rivertext":["lesson","wall","map","cargo"],"wellproof":["dates","words","ship"],"astrometry":["fourth","sixth","eleven"],"custodygap":["paper","mirror","roll","seal"],"exposure":["photo"],"pressure":["compare"],"grain":["prints"],"vacancy":["broken","held","edge"],"custody":[],"sleeve":["emergency","actual","notice"],"parallax":["mirror","broadcast","yardbits","crosscheck"]}
const CODES={"readerfocus":"084","trackglass":"092","rivertext":"064","wellproof":"064","astrometry":"068","custodygap":"039","exposure":"011","pressure":"007","custody":"012","grain":"018","vacancy":"022","sleeve":"030","parallax":"032"}
const ACH={"readerfocus":"threeline","trackglass":"trackbasis","rivertext":"reednote","wellproof":"unmarked","astrometry":"studpin","custodygap":"twodates","exposure":"backlight","pressure":"stroke","grain":"obverse","vacancy":"notempty","custody":"threefold","sleeve":"dryproof","parallax":"starfix"}
var g
var desk
var key=""
var state={}
var track=[]
func _init(game):
	g=game
func active():
	return g.s.get("mode","")=="study"
func open(which):
	if not which in PARTS:return false
	var s=g.s
	var b=g.flow.active()
	if b.get("study","")!=which:return false
	s.mode="study"
	s.temp.study={"version":2 if which in ["vacancy","parallax","wellproof"] else 1,"unit":which,"turns":[]}
	recover()
	g.sound.fx("paper")
	g.fade_cut(.21)
	g.reset_focus()
	g.checkpoint()
	return true
func new_desk(unit,version=1):
	# An in-progress 0.24 reel still belongs to the original instrument.
	if unit=="vacancy" and version==2:return preload("res://world/intake25.gd").new(g)
	if unit=="parallax" and version==2:return preload("res://world/blink25.gd").new(g)
	var result=PARTS[unit].new(g)
	if unit=="wellproof":result.legacy=version==1
	return result
func replay(saved):
	var unit=saved.unit
	var device=new_desk(unit,saved.version)
	var v=device.begin()
	var walk=[v.duplicate(true)]
	for step in saved.turns:
		if not step is String or step.length()>45 or not step.is_valid_identifier() or not device.react(v,step):return []
		walk.append(v.duplicate(true))
	return [device,v,walk]
func valid(s,b):
	var info=s.temp.get("study")
	if s.mode!="study":return not s.temp.has("study")
	if not info is Dictionary or info.size()!=3 or not info.get("version") is int or not info.get("unit") is String or not info.unit in PARTS:return false
	if info.version!=1 and not (info.unit in ["vacancy","parallax","wellproof"] and info.version==2):return false
	if not info.get("turns") is Array or info.turns.size()>384:return false
	if b.get("study","")!=info.unit or CODES[info.unit]!=s.chapter:return false
	if b.type=="field":
		if not s.temp.get("seen") is Array or s.temp.get("pending","")!=PROOF[info.unit][0] or s.temp.pending in s.temp.seen or s.ev.has(s.temp.pending):return false
		if not b.spots.any(func(e):return e.id==s.temp.pending and e.get("study","")==info.unit):return false
	else:
		for id in PROOF[info.unit]:
			if not s.ev.has(id):return false
		if b.type=="talk" and (b.get("key","")!="shut_end" or not s.dialogue.is_empty()):return false
	return not replay(info).is_empty()
func recover():
	desk=null
	key=""
	track=[]
	state={}
	if not active():return
	var a=g.s.temp.study
	key=a.unit
	var result=replay(a)
	if result.is_empty():return
	desk=result[0]
	state=result[1]
	track=result[2]
func serial():
	return key+"_%d_%s"%[g.s.temp.study.turns.size(),desk.stamp(state)]
func hint(deep):
	return desk.hint(state,deep)
func title():
	if key=="parallax" and g.s.temp.study.version==2:return "舷窗里的同一盏灯"
	if key=="vacancy" and g.s.temp.study.version==2:return "哪张床只差调度批准？"
	return LABEL.get(key,"复核")
func update(dt):
	desk.elapsed+=dt
	if desk.has_method("pulse"):desk.pulse(dt)
	desk.change=minf(1.,desk.change+dt/.218) if g.cfg.motion else 1.
func press(id,pos):
	if not id.begins_with("study:"):return
	desk.pressed=id.trim_prefix("study:")
	desk.from=pos
	desk.dragged=Vector2.ZERO
func motion(id,pos):
	if desk.pressed!="" and id.begins_with("study:"):desk.dragged=pos-desk.from
func release(id,dest,pos):
	if not id.begins_with("study:") or not active():return
	var token=id.trim_prefix("study:")
	var delta=pos-desk.from
	var op=""
	if desk.pressed==token and delta.length()>9.:
		op=desk.gesture(state,token,dest.trim_prefix("study:"),delta,pos)
	elif id==dest:
		op=desk.filter_click(state,token,pos)
	desk.pressed=""
	desk.dragged=Vector2.ZERO
	if op!="":act(op)
func click(id):
	if id.begins_with("study:") and active():act(desk.key_action(state,id.trim_prefix("study:")))
func act(op):
	if not active():return
	var a=g.s.temp.study
	if op=="record":
		if desk.done(state):complete()
		return
	if op=="restart" and not a.turns.is_empty():
		a.turns.clear()
		recover()
		g.sound.fx("paper")
		g.checkpoint()
		return
	if op=="undo" and not a.turns.is_empty():
		a.turns.pop_back()
		track.pop_back()
		desk.old=state
		state=track.back().duplicate(true)
		desk.change=.0 if g.cfg.motion else 1.
		g.sound.fx("paper")
		g.checkpoint()
		return
	var after=state.duplicate(true)
	if not op.is_valid_identifier() or not desk.react(after,op):return
	desk.old=state
	desk.change=.0 if g.cfg.motion else 1.
	state=after
	# Forget closed loops, e.g. rotating the drum a full turn. The investigator's
	# actual error count lives outside this stack, so undo cannot erase a mistake.
	var n=track.find(state)
	if n<0:
		if a.turns.size()>=384:
			state=desk.old
			g.notify("这一页夹满了。可按「退一步」或重新检视。")
			return
		a.turns.append(op)
		track.append(state.duplicate(true))
	else:
		track.resize(n+1)
		a.turns.resize(n)
	if state.error:
		g.s.bad+=1
		g.s.director.errors+=1
	if state.error:g.sound.fx("fault")
	elif desk.has_method("sound_action"):desk.sound_action(op,state)
	else:g.sound.fx(state.get("sound","paper"))
	g.checkpoint()
func complete():
	var s=g.s
	var b=g.flow.active()
	var unit=key
	var receipt=desk.receipt(state)
	var heading=title()
	s.temp.erase("study")
	s.flags[s.chapter+".study_"+unit]=true
	s.log.append(["核验 · "+heading,receipt,s.loc])
	g.sound.fx("confirm")
	g.reset_focus()
	match b.type:
		"field":
			s.mode="field"
			g.stage.collect()
		"link","sort": g.cases.start(b)
		"match": g.cases.say_after(b.done)
		"talk": g.flow.next()
	for code in PROOF[unit]:
		if not s.ev.has(code):continue
		var doc=s.ev[code]
		doc.study=receipt
		if doc.has("after_study"):
			doc.note=doc.after_study
			doc.erase("after_study")
	if s.chapter==CODES[unit] and unit=="sleeve" and state.get("unclaimed",false):
		s.flags["030.no_claim"]=true
		g.files.earn("no_claim")
	g.files.earn(ACH[unit])
	recover()
	g.checkpoint()
func draw():
	desk.draw_state(state)
	desk.footer(state,g.s.temp.study.turns.size())


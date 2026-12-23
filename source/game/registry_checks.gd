extends RefCounted
# All recorded choices and all three drags use the gameplay viewport.
var args=OS.get_cmdline_user_args()
var testing="--bow-only" in args
var detailed="--bow-times" in args or testing
var tricky="--bow-errors" in args
var loaded="--bow-restore" in args
var reverse="--bow-reverse" in args
var wrong_count=-1
var checkpoint={}
var reviewed=false
var old=false
var rejected=0
var faults={}
var trial=0
var device
var tap_only="--point-only" in args
var sequence=[]

func record(r,g):
	if not testing:return
	var s=g.s
	var d=g.bench.bow
	if g.shell.panel=="bow_copy" and g.shell.age>.14:
		r.snap("op_revisit_"+str(d.select))
		if d.select==4:reviewed=true
	if g.shell.panel=="notes" and g.shell.note_id=="twins" and g.shell.age>.13:r.snap("op_notes")
	if g.shell.panel!="" or s.is_empty():return
	if s.get("key")=="registry" and s.get("mode")=="talk":r.snap("op_home")
	if not d.active():return
	var b=s.bag
	var z=b.film22
	if d.age<1.0:
		r.snap("op_iris_"+str(int(d.age*6.)))
		return
	if d.crossed:
		r.snap("op_hold_"+d.held.replace(":","_")+"_"+str(int(5.*r.age/maxf(.02,r.drag_duration))))
		return
	if not d.settled(b):
		for i in 2:
			if d.pull[i]>.08 and d.pull[i]<.96:r.snap("op_turn_"+str(i)+"_"+str(int(d.pull[i]*5.)))
		if d.peel>.01 and d.peel<1.:r.snap("op_peel_"+str(int(d.peel*5.)))
		return
	if b.wrong>.2:r.snap("op_error_"+str(g.s.bad))
	elif z.pins.size()<2:r.snap("op_closed_"+str(z.pins.size()))
	elif not b.turn:r.snap("op_set_"+str(b.offset))
	elif not z.pair:r.snap("op_pick_"+str(z.first))
	elif z.filing!=1:r.snap("op_classify")
	else:r.snap("op_dated_"+str(z.chron))

func critical(r,g):
	if not testing or g.s.get("mode","")!="talk" or g.s.key!="registry":return false
	var e=g.s.ev.get("twins",{})
	var d=g.bench.bow
	if not d.entry_ok(e) or g.s.clock!="21:03" or (detailed!=e.film22.dated):
		r.finish(false,"缺公示记录、时刻或夹层存根")
		return true
	if r.once("check_bow_page"):
		r.chain([["notes",.52],["bow_view",.83],["op:read:1",.65],["op:read:4",.78],["back",.86],["back",.68]])
		return true
	var cues=g.sound.contact_tally
	r.report["copies"]={"read":reviewed,"archive":e.film22,"checks":rejected,"faults":faults,"restored":loaded,"old":old,"input":("pad" if device.pad else "keys") if device else "tap" if tap_only else "pointer","commands":device.count if device else 0}
	var ok=reviewed and rejected>=6 and (not tricky or faults.size()==6)
	if not old and (cues.get("opseat22",0)!=3 or cues.get("opfold22",0)!=2 or cues.get("opjoin22",0)!=2 or cues.get("opturn22",0)<2):ok=false
	if loaded and not checkpoint.has("pair"):ok=false
	r.finish(ok,"公示双片、复核建议、写入对照与夹层复查" if ok else "未覆盖所有操作或触音")
	return true

func choose(r,g,id,pause):
	if device:
		device.choose(r,g,id)
		return g.keyboard and g.focus_id==id and device.histogram.get(id,0)>=1
	r.tap(id,pause)
	return true

func tamper_checks(r,g):
	# Exercise the parser with isolated in-memory copies, never a real save.
	var d=g.bench.bow
	var beat=g.flow.active()
	var s=g.s.duplicate(true)
	var b=s.bag
	b.turn=true
	b.offset=0
	b.film22={"pins":[0,1],"pair":false,"first":-1,"chron":0,"filing":-1}
	if not d.valid(s,beat):r.finish(false,"灰注打开时无法存档");return
	for wrong in [{"first":10},{"first":.5},{"pins":[1,1]},{"pins":[1]},{"pins":[0,2]},{"pair":1},{"chron":2},{"pins":null},{"filing":1},{"filing":2}]:
		var q=s.duplicate(true)
		q.bag.film22.merge(wrong,true)
		if not d.valid(q,beat):rejected+=1
	b.erase("film22")
	for scope in [-1,0,1]:
		b.scope=scope
		if not d.valid(s,beat) or g.flow.signature(s)=="invalid":r.finish(false,"旧版公示中途档不能恢复");return
	b.offset=1
	if d.valid(s,beat):r.finish(false,"错位的旧层错误通过校验");return
	rejected+=1

func desk(r,g,b):
	var d=g.bench.bow
	var z=b.film22
	if not g.is_test and (d.age<1.01 or not d.settled(b)):return
	if r.age<.112:return
	# The mesh settles in _process. The current frame's hot regions are
	# committed in _draw, one frame later on the slower GPU path.
	if z.chron==1 and not g.hots.any(func(h):return h[0]=="op:time:4"):return
	if d.ready(b) and not g.hots.any(func(h):return h[0]=="confirm"):return
	if z.pair and z.filing==-1 and not g.hots.any(func(h):return h[0]=="op:file:1"):return
	if testing and g.flow.signature()=="invalid":r.finish(false,"查档整体签名无效");return
	if wrong_count<0:
		if testing:tamper_checks(r,g)
		wrong_count=g.s.bad
		old=not z.pins.is_empty()
		if "--bow-keys" in args or "--bow-pad" in args:
			device=preload("res://game/cold_controls.gd").new("--bow-pad" in args)
		if tricky:
			for pair in [[0,5],[6,1],[4,9],[8,0]]:
				sequence.append("op:sample:"+str(pair[0]))
				sequence.append("op:sample:"+str(pair[1]))
	if testing and b.note!="" and g.s.bad>wrong_count:
		faults[b.note]=true
		wrong_count=g.s.bad
	if z.pins.size()<2:
		var j=(1 if reverse else 0) if not z.pins else 1-int(z.pins[0])
		var id="op:unfold:"+str(j)
		if tap_only or device:choose(r,g,id,1.47)
		else:r.drag(id,"@",1.61,.77,Vector2(516.,532.) if j else Vector2(1082.,305.),Vector2(1406.,446.) if j else Vector2(187.,404.))
	elif b.offset!=0:
		if device:device.slide(r,g,b.offset<0)
		elif tap_only:r.tap("op:right" if b.offset<0 else "op:left",1.14)
		else:r.drag("op:slide","@",2.4,1.19,Vector2(610.,530.),Vector2(610.-b.offset*d.STEP,530.))
	elif not b.turn:
		if tap_only or device:choose(r,g,"op:corner",1.33)
		else:r.drag("op:corner","@",1.61,.89,Vector2(1417.,436.),Vector2(999.,661.))
	elif not z.pair:
		if not sequence.is_empty():
			var id=sequence.front()
			if device:
				var n=device.histogram.get(id,0)
				device.choose(r,g,id)
				if device.histogram.get(id,0)>n:sequence.pop_front()
			else:r.tap(sequence.pop_front(),.64)
			return
		if device or tap_only or loaded or z.first>=0:
			if z.first<0:choose(r,g,"op:sample:7" if reverse else "op:sample:2",1.39)
			else:
				if loaded and r.once("save_bow_first"):
					checkpoint=z.duplicate(true)
					r.chain([["save",1.24],["slot:5",1.55],["tab:load",1.35],["slot:5",1.41],["accept",1.33]])
					return
				if loaded and checkpoint!=z:r.finish(false,"已取的一栏未在读档时保留");return
				choose(r,g,"op:sample:2" if z.first>=5 else "op:sample:7",1.52)
		else:r.drag("op:sample:2","op:sample:7",2.63,.98)
	elif z.filing!=1:
		if (tricky or r.control_test) and z.filing==-1:
			choose(r,g,"op:file:0",2.41)
		elif device or tap_only:choose(r,g,"op:file:1",2.42)
		else:r.drag("op:class","op:file:1",2.59,1.07,Vector2(809.,732.),Vector2(128.,429.))
	elif detailed and z.chron==0:choose(r,g,"op:date",1.81)
	elif z.chron==1:
		if tricky and b.note!="十月六日确实没有签收。往前还有一笔更早的写入。":choose(r,g,"op:time:4",1.23)
		else:choose(r,g,"op:time:3",2.55)
	else:choose(r,g,"confirm",1.88)

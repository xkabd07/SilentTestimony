extends RefCounted
# Submitted through the viewport. Faults are applied to deep copies only.
var args=OS.get_cmdline_user_args()
var testing="--proof-only" in args
var all="--proof-all" in args
var mixed="--proof-mix" in args
var restore="--proof-load" in args
var reverse="--proof-reverse" in args
var tap_only="--point-only" in args
var device
var review=[]
var wrong_count=-1
var rejected=0
var fault=0
var checkpoint={}
var checked=false
var held_age=.0
var logged=false
var controls=0
var effect=0

func record(r,g):
	if not testing:return
	var s=g.s
	var d=g.bench.press_case
	if g.shell.panel=="press_copy" and g.shell.age>.116:
		r.snap("pf_review_"+str(d.panel))
		if d.panel not in review:review.append(d.panel)
	if g.shell.panel=="notes" and g.shell.note_id=="p7" and g.shell.age>.11:
		r.snap("pf_notes")
		if not review.is_empty() and g.shell.link_from=="p7":logged=true
	if s.get("mode")!="bench" or s.bag.get("tool")!="reports" or g.shell.panel!="":return
	var b=s.bag
	var z=b.press22
	if b.stage<3:
		if g.bench.folio.slide<.04 and r.age>.11:
			r.snap("pf_page_%d_%d_%d"%[b.stage,b.slot,b.tapped.size()])
		if b.stage==2 and is_equal_approx(g.bench.folio.pupil(b),g.bench.folio.aim(b)):r.snap("pf_light_"+str(b.slot))
		return
	if d.spread<1.:
		r.snap("pf_open_"+str(int(d.spread*5.)))
		return
	if d.held!="" and (d.to-d.from).length()>17.:
		r.snap("pf_drag_"+d.held.replace(":","_")+"_"+str(int(5.*r.age/maxf(.01,r.drag_duration))))
		return
	if not d.settled(b):
		if d.press>.01 and d.press<.96:r.snap("pf_press_"+str(int(d.press*5.)))
		return
	if b.note!="":r.snap("pf_fault_"+str(fault))
	if z.held:r.snap("pf_locked_"+str(d.tested(z)))
	elif z.chosen.count(-1)>0:r.snap("pf_idle_"+str(z.chosen.count(-1)))
	else:r.snap("pf_set_"+str(d.tested(z)))

func corrupt(r,g):
	var s=g.s.duplicate(true)
	var z=s.bag.press22
	var clean=g.flow.signature(s)
	if clean in ["invalid",""]:r.finish(false,"合印前存档不可读");return
	var changes=[{"chosen":[1,2]},{"chosen":[1,-2,0]},{"chosen":[1,2,.5]},{"chosen":[3,2,2]},{"chosen":[null,0,0]},{"origin":[1,1,0]},{"matches":[2,1]},{"seen":[1,2,1]},{"held":1},{"held":true,"chosen":[-1,2,2]},{"held":true,"chosen":[2,2,2],"seen":[2]}]
	for change in changes:
		var item=s.duplicate(true)
		item.bag.press22.merge(change,true)
		if g.flow.signature(item)=="invalid":rejected+=1
	for passed in [false,true]:
		var old=s.duplicate(true)
		old.bag.erase("press22")
		old.bag.turn=passed
		if g.flow.signature(old)!=clean:r.finish(false,"旧计数版签名改变");return
	if rejected!=changes.size():r.finish(false,"合印校验未拒绝损坏档 "+str(rejected))
	
func choose(r,g,id,pause):
	if device:
		var n=device.histogram.get(id,0)
		if id=="reed:catch":device.feed(r,g,KEY_F,JOY_BUTTON_X,id)
		else:device.choose(r,g,id)
		return device.histogram.get(id,0)>n
	r.tap(id,pause)
	return true

func prepare(r,g,b):
	if wrong_count>=0:return
	wrong_count=g.s.bad
	if "--proof-pad" in args or "--proof-keys" in args:device=preload("res://game/cold_controls.gd").new("--proof-pad" in args)
	effect=g.sound.contact_tally.get("reedlock22",0)
	if testing and g.flow.signature() in ["","invalid"]:r.finish(false,"报告存档签名无效")

func leaves(r,g,b):
	if r.age<.11:return
	prepare(r,g,b)
	if testing and g.flow.signature() in ["","invalid"]:r.finish(false,"摘录时不能恢复");return
	var i=int(b.slot)
	var go=[2,0,1] if reverse else [0,1,2]
	if b.stage==1:
		if r.control_test and i!=1 and r.once("method"):r.tap("report:"+str(i),2.8)
		elif i!=1:choose(r,g,"leaf:1",1.72)
		else:choose(r,g,"report:1",3.62)
		return
	var k=i
	if i+int(b.stage)*3 in b.tapped or reverse and b.tapped.is_empty():
		for j in go:
			if j+int(b.stage)*3 not in b.tapped:k=j;break
	if k!=i:choose(r,g,"leaf:"+str(k),2.16);return
	var f=g.bench.folio
	if b.stage==2 and not is_equal_approx(f.pupil(b),f.aim(b)):
		if device:device.slide(r,g,f.aim(b)>f.pupil(b))
		elif tap_only:r.tap("glass_l" if f.aim(b)<f.pupil(b) else "glass_r",1.19)
		else:r.drag("glass","@",1.95,1.33,Vector2(f.pupil(b),646),Vector2(f.aim(b),646))
	elif b.stage==0 and i!=1 and not device and not tap_only:r.drag("report:"+str(i),"jot",2.51,1.27)
	else:
		if b.stage==2 and not g.hots.any(func(h):return h[0]=="report:"+str(i)):return
		choose(r,g,"report:"+str(i),2.55)
	
func desk(r,g,b):
	if b.stage<3:leaves(r,g,b);return
	prepare(r,g,b)
	var d=g.bench.press_case
	var z=b.press22
	if r.age<.124 or not d.settled(b) or not g.hots.any(func(h):return h[0]=="reed:catch"):return
	if testing:
		if g.flow.signature() in ["","invalid"]:r.finish(false,"合印后存档签名无效");return
		if r.once("corrupt_proof"):corrupt(r,g)
	if mixed and fault<5:
		var seq=["reed:catch","reed:field:0","reed:field:4","reed:field:8","reed:catch"]
		if choose(r,g,seq[fault],1.76):fault+=1
		return
	if mixed and fault==5:
		if not z.held or d.tested(z)!=-1 or g.bench.is_ready() or wrong_count!=g.s.bad:r.finish(false,"试印应能安全撤回");return
		if choose(r,g,"reed:catch",1.63):fault+=1
		return
	if mixed and fault==6:
		if choose(r,g,"reed:clear:1",1.69):fault+=1
		return
	if restore and not checked and z.chosen.count(-1)==1:
		if r.once("proof_restore"):
			checkpoint=z.duplicate(true)
			r.chain([["save",1.24],["slot:5",1.55],["tab:load",1.35],["slot:5",1.41],["accept",1.33]])
			return
		if checkpoint!=z:r.finish(false,"取印次序或未压下的字丢失");return
		checked=true
	if b.turn:
		if not g.hots.any(func(h):return h[0]=="confirm"):return
		choose(r,g,"confirm",4.04)
		return
	var j=0 if all and 0 not in z.seen else 1 if (all or r.control_test or "--proof-times" in args) and 1 not in z.seen else 2
	for i in ([2,1,0] if reverse else [0,1,2]):
		if j==z.chosen[i]:continue
		var id="reed:field:"+str(i*3+j)
		if device or tap_only:choose(r,g,id,1.9)
		else:r.drag(id,"@",3.84 if z.held else 1.8,.87,d.view.source_point(i*3+j),d.view.outlet(i))
		return
	if tap_only or device:choose(r,g,"reed:catch",2.17)
	else:r.drag("reed:catch","@",2.15,.8,d.view.CATCH,d.view.CATCH-Vector2(68.,2.))
	
func critical(r,g):
	if not testing or g.s.get("mode")!="talk" or g.s.key!="paper_ok":return false
	var d=g.bench.press_case
	var e=g.s.ev.get("p7",{})
	if not d.entry_ok(e):r.finish(false,"三张时间页没有印痕");return true
	if r.once("proof_read"):
		r.chain([["notes",.76],["clue:p7",.82],["connect",.71],["press_view",.87]])
		for j in e.press22.tests:r.tap("reed:read:"+str(j),.84)
		r.chain([["back",.7],["back",.7],["back",.7]])
		return true
	var ok=(logged and review.size()==e.press22.tests.size() and rejected==11 and (not restore or checked) and (not mixed or fault==7))
	var cues=g.sound.contact_tally.get("reedlock22",0)-effect
	var earned="allpapers" in g.files.profile.ach
	if all and (not earned or e.press22.tests.size()!=3):ok=false
	if not all and earned:ok=false
	if g.s.bad!=wrong_count:ok=false
	if cues<e.press22.tests.size():ok=false
	r.report["proof"]={"archive":e.press22,"review":review,"checks":rejected,"retry":fault,"reload":checked,"instrument":("pad" if device.pad else "keys") if device else "tap" if tap_only else "pointer","inputs":device.count if device else 0,"earned":earned,"press_sound":cues,"bad":[wrong_count,g.s.bad]}
	r.finish(ok,"三张拓片、合印与纸本回看" if ok else "印痕或复查缺失")
	return true

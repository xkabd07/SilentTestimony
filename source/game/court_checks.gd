extends RefCounted
# Only inspected copies are disturbed. All actions enter through the viewport.
var args=OS.get_cmdline_user_args()
var testing="--court-only" in args
var tapping="--point-only" in args
var errors="--court-errors" in args
var exchange="--court-swap" in args
var saves="--court-load" in args
var repeat="--court-repeat" in args
var device
var pending=[]
var retest=false
var restored={}
var baseline=-1
var slip=-1
var rejected=0
var seen=[]
var dry=false
var write_test=-1
var over=false
var hand_count=0
var corrected=false
var separate="--reserve" in args
var reread=false
var missed=false
var change=0
var evidence={}
var reviewed=false
var flattened=0

func choose(r,g,id,t):
	if device:
		var n=device.histogram.get(id,0)
		device.choose(r,g,id)
		return device.histogram.get(id,0)>n
	r.tap(id,t)
	return true

func record(r,g):
	if not testing:return
	var w=g.bench.brief.wing
	var s=g.s
	if g.shell.panel!="":
		if g.shell.panel=="wing_copy" and g.shell.age>.10:
			r.snap("cw_review_"+str(w.selected_report))
			if w.selected_report not in seen:seen.append(w.selected_report)
		if g.shell.panel=="notes" and g.shell.age>.14 and g.shell.note_id=="contract":r.snap("cw_notes")
		return
	if s.get("mode")=="talk":
		if s.get("after")=="verdict":r.snap("cw_remedy")
		if s.key in ["sign_together","sign_separate"] and g.flow.char_time>.1:
			r.snap("cw_story_%s_%d_%d"%[s.key,int(s.line),int(g.flow.char_time*3.)])
		return
	if s.get("mode")!="bench" or s.bag.get("tool")!="verdict":return
	var b=s.bag
	var q=b.wing22
	if w.arm>.05 and w.quill>=0:
		r.snap("cw_write_%d_%d"%[w.quill,int(w.arm*5.)])
	elif w.holding=="wing:lift":
		r.snap("cw_reveal_"+str(int(w.lift*6.)))
	elif w.holding.begins_with("rule:"):r.snap("cw_pull_"+str(int(b.slot)))
	elif g.down=="stamp":r.snap("cw_stamp_"+str(int(4.*r.age/maxf(.01,r.drag_duration))))
	elif w.asserted<.998:r.snap("cw_press_"+str(int(w.asserted*5.)))
	elif b.note!="":r.snap("cw_catch_"+str(b.stage)+"_"+str(int(q.slipped)))
	elif q.state==2 and w.stable(b):r.snap(("cw_flat_" if w.reread_flat else "cw_lower_")+str(b.tapped.size()))
	elif r.age>.107 and r.phase=="look":r.snap("cw_phase_%d_%d_%d_%d_%d_%d"%[b.stage,b.slot,q.state,q.grip,q.support,b.tapped.size()])

func check(r,g):
	var s=g.s.duplicate(true)
	var b=s.bag
	var valid=g.flow.signature(s)
	if valid in ["","invalid"]:r.finish(false,"压纹前签名无效");return
	for diff in [{"tested":[0,0]},{"grip":3},{"tested":[null]},{"support":.125},{"writers":[1,2,-1]},{"filed":[1,2]},{"state":3},{"slipped":1},{"state":1,"grip":-1},{"state":2,"tested":[1],"grip":1},{"retained":true}]:
		var c=s.duplicate(true)
		c.bag.wing22.merge(diff,true)
		if g.flow.signature(c)=="invalid":rejected+=1
	for diff in [{"labels":{"0":1,"1":3,"2":2}},{"stage":-1},{"turn":true},{"columns":[0,1]},{"columns":[-1,0,1]},{"tapped":[1,1]}]:
		var c=s.duplicate(true)
		c.bag.merge(diff,true)
		if g.flow.signature(c)=="invalid":rejected+=1
	if rejected!=17:r.finish(false,"未拦住无效校样 "+str(rejected));return
	b.erase("wing22")
	if g.flow.signature(s)!=valid:r.finish(false,"未压旧稿不能读取");return
	b.turn=true
	if g.flow.signature(s)!=valid:r.finish(false,"已压旧稿不能读取");return

func save_at(r,g,b,tag,slot):
	if not saves:return false
	if r.once("court_save_"+tag):
		restored[tag]=b.duplicate(true)
		var key="slot:"+str(slot)
		r.chain([["save",1.3],[key,1.48],["tab:load",1.35],[key,1.6],["accept",1.32]])
		return true
	if r.once("court_load_"+tag):
		var before=restored[tag]
		if before.wing22!=b.wing22 or before.columns!=b.columns or before.tapped!=b.tapped or before.labels!=b.labels or before.turn!=b.turn or before.pressed!=b.pressed:
			r.finish(false,"读档时两联改变 "+tag)
			return true
		restored[tag]="read"
	return false

func desk(r,g,b):
	var w=g.bench.brief.wing
	var v=b.wing22
	if r.age<.104:return
	if baseline==-1:
		if "--court-pad" in args or "--court-keys" in args:
			device=preload("res://game/cold_controls.gd").new("--court-pad" in args)
		baseline=g.s.bad
	if testing and g.flow.signature() in ["","invalid"]:r.finish(false,"无法恢复意见页");return
	if w.arm>.025 or w.place_age<.997 or w.who!=v.support or w.asserted<.997:return
	if v.grip!=-1 and w.touch[v.grip]<.99:return
	if g.bench.is_ready():
		if not w.stable(b) or not g.hots.any(func(h):return h[0]=="confirm"):return
		if (testing or "--court-reread" in args) and flattened<2:
			if w.reread_flat!=(flattened==1):
				r.finish(false,"校样翻面状态不符");return
			if choose(r,g,"wing:fold" if flattened==1 else "wing:peek",2.38):flattened+=1
			return
		if repeat and not retest:
			if choose(r,g,"wing:again",2.14):retest=true
			return
		if save_at(r,g,b,"proof",4):return
		if not r.guided and not testing and b.columns[2]==0:over=true
		choose(r,g,"confirm",3.52)
		return
	var i=int(b.slot)
	var point=tapping or device!=null
	if b.stage==0:
		if (r.control_test or errors) and not missed:
			if choose(r,g,"cite:2",2.35):missed=true
			return
		var id="cite:"+str([1,3,0][i])
		if point:choose(r,g,id,2.52)
		else:r.drag(id,"clause:"+str(i),2.82,1.03)
	elif b.stage==1:
		if testing and b.tapped.is_empty() and i==1 and r.once("recall_court"):
			r.chain([["wing:recall:1",1.22],["back",1.6]])
			return
		if exchange and i==1 and v.support==1:
			choose(r,g,"wing:pass",1.55)
			return
		if exchange and i==2 and v.support==0:
			choose(r,g,"wing:pass",1.66)
			return
		var id="rule:"+str([1,2,5][i])
		if i==2 and (errors or (not testing and not r.guided)) and 2 not in b.tapped:id="rule:4"
		if point or (i!=0 and not testing):choose(r,g,id,3.35)
		else:r.drag(id,"clause:"+str(i),3.29,.94)
	else:
		if testing and r.once("check_draft"):check(r,g)
		if v.state==1:
			if g.bench.is_ready():r.finish(false,"揭页前即可送交");return
			if save_at(r,g,b,"dry",5):return
			if w.paper>.003:return
			if point:choose(r,g,"wing:lift",2.11)
			elif errors and r.once("half_unfold"):
				r.drag("wing:lift","@",1.4,.75,Vector2(989,776),Vector2(944,734))
			else:r.drag("wing:lift","@",2.5,1.18,Vector2(989,776),Vector2(785,580))
			return
		if (exchange or errors) and v.tested.is_empty():
			choose(r,g,"wing:grip:0",2.28)
			return
		if errors and not v.slipped:
			if slip<0:slip=g.s.bad
			if b.pressed:choose(r,g,"impress",1.67)
			else:choose(r,g,"stamp",1.67)
			return
		if slip>=0 and not dry:
			if slip!=g.s.bad:r.finish(false,"试压误当误判");return
			dry=true
		if v.grip!=1:
			choose(r,g,"wing:grip:1",2.16)
			return
		if save_at(r,g,b,"held",6):return
		if not point:r.drag("stamp","impress",2.92,1.42)
		elif not b.pressed:choose(r,g,"stamp",1.8)
		else:choose(r,g,"impress",1.69)

func critical(r,g):
	if not testing:return false
	var w=g.bench.brief.wing
	var s=g.s
	if s.get("mode")=="talk" and s.get("after")=="verdict":
		corrected=true
		if g.flow.signature() in ["","invalid"]:r.finish(false,"退回对话无法存读");return true
	if s.get("mode")=="choice" and g.flow.active().id=="sign" and not reviewed:
		var e=s.ev.get("contract",{})
		if not w.valid_entry(e):r.finish(false,"未保留校样");return true
		evidence=e.draft22
		if r.once("court_archive"):
			r.tap("notes",1.28)
			var page=floori(s.ev.keys().find("contract")/8.)
			for i in range(floori((s.ev.size()-1)/8.)-page):r.tap("prev",1.18)
			r.chain([["clue:contract",1.5],["wing_view",1.32],["wing:read:0",1.23],["wing:read:1",1.27],["wing:read:2",1.24],["wing:read:-1",1.23],["back",1.18],["back",1.02]])
			return true
		reviewed=true
	if s.get("mode")!="talk" or s.key!="closing":return false
	var earned="secondleaf" in g.files.profile.ach
	var count=0
	for k in restored:
		if restored[k]=="read":count+=1
	var ok=flattened==2 and rejected==17 and seen.size()==4 and (not saves or count==3) and (not repeat or retest)
	if errors and not (dry and corrected and 2 in evidence.returned and evidence.slip):ok=false
	if exchange and -1 not in evidence.writers and evidence.writers.has(0) and evidence.writers.has(1) and evidence.checked.size()==2 and not earned:ok=false
	if separate!=bool(s.flags["001.sign"]):ok=false
	r.report["court"]={"daylight":flattened,"pressure":evidence,"exchange":earned,"rejected":rejected,"sample":dry,"corrected":corrected,"retry":retest,"restored":count,"review":seen,"separate":separate,"commands":device.count if device else 0,"control":("pad" if device.pad else "keys") if device else "point" if tapping else "pointer"}
	r.finish(ok,"压脚、落笔、下联压痕与签名" if ok else "复核或署名状态未覆盖")
	return true

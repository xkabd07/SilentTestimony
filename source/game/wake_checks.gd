extends RefCounted
# Only viewport events manipulate the rail. Corruption probes use deep copies.
var args=OS.get_cmdline_user_args()
var testing="--wake-only" in args
var reverse="--wake-reverse" in args
var inspect="--wake-look" in args
var saves="--wake-load" in args
var errors="--wake-errors" in args
var point="--point-only" in args
var device
var checked=false
var invalid=0
var baseline=-1
var restored={}
var reversed=false
var trial=false
var visited=[]
var keep={}
var reading=false
var dry=false
var active_error=false
var kept_link=false
var one_more=-1
var withdrawn=false
var early=false
var done=false
var opened=false

func record(r,g):
	if not testing:return
	if g.shell.panel!="":
		if g.shell.panel=="wake_copy" and g.shell.age>.06:
			var n=g.bench.counters.copy_lens
			r.snap("wk_review_"+str(n))
			if n not in visited:visited.append(n)
		if g.shell.panel=="notes" and g.shell.age>.10 and g.shell.note_id=="writes":
			if visited.size()==5 and g.shell.link_from=="writes":
				kept_link=true
				r.snap("wk_intent")
			r.snap("wk_handbook")
		return
	var s=g.s
	if s.get("mode")=="talk":
		if s.key=="writes_ok":r.snap("wk_after_"+str(s.line))
		return
	if s.get("mode")!="bench" or s.bag.get("tool")!="writes":return
	var b=s.bag
	var z=b.roll22
	var viewer=g.bench.counters
	if viewer.dock<.97:r.snap("wk_dock_"+str(int(viewer.dock*6)))
	elif viewer.hand!="":r.snap("wk_hand_%s_%d"%[viewer.hand.get_slice(":",1),int(4.*r.age/maxf(.05,r.drag_duration))])
	elif viewer.fail>.05:r.snap("wk_rebound")
	elif viewer.flap>.01 and viewer.flap<.97:r.snap("wk_pending_"+str(int(viewer.flap*5)))
	elif viewer.gate>.06:r.snap("wk_stroke_"+str(int(viewer.gate*5)))
	elif viewer.stable(b) and r.age>.086:
		r.snap("wk_desk_%d_%d_%d_%d_%d_%d"%[z.at[0],z.at[1],int(z.opened),z.lens,b.placed.size(),b.track.size()])

func probe(r,g):
	var s=g.s.duplicate(true)
	var sig=g.flow.signature(s)
	if sig in ["","invalid"]:r.finish(false,"窗槽状态无法恢复");return
	for change in [{"at":[4,4]},{"at":[-1,0]},{"at":[0]},{"at":[2.0,3]},{"lens":6},{"lens":0,"at":[2,2]},{"past":"?"},{"look":[4,4]},{"look":[null]},{"opened":[]},{"links":[1,2,3]},{"links":[1,1]}]:
		var bad=s.duplicate(true)
		bad.bag.roll22.merge(change,true)
		if g.flow.signature(bad)=="invalid":invalid+=1
	for change in [{"placed":{"0":"1"}},{"placed":{"3":"3"}},{"track":[3,3]},{"track":[0,1]},{"selected":6}]:
		var bad=s.duplicate(true)
		bad.bag.merge(change,true)
		if g.flow.signature(bad)=="invalid":invalid+=1
	s.bag.erase("roll22")
	if invalid!=17 or g.flow.signature(s)!=sig:r.finish(false,"旧档或损坏样本未识别 "+str(invalid));return
	checked=true

func save(r,g,b,k,n):
	if not saves:return false
	if r.once("wake_save_"+k):
		restored[k]=b.duplicate(true)
		var slot="slot:"+str(n)
		r.chain([["save",1.], [slot,1.], ["tab:load",1.], [slot,1.], ["accept",1.]])
		return true
	if r.once("wake_restore_"+k):
		var old=restored[k]
		for key in ["roll22","placed","track","selected"]:
			if old[key]!=b[key]:r.finish(false,"恢复后两卷不同 "+key);return true
		restored[k]="read"
	return false

func seek(r,g,b,i,n,slow=false):
	var z=b.roll22
	var p=int(z.at[i])
	if p==n:return false
	var viewer=g.bench.counters
	var direction=1 if p<n else -1
	var prefix="wr:"+("top:" if not i else "base:")
	if device:
		if viewer.axis!=i:device.feed(r,g,KEY_DOWN if i else KEY_UP,JOY_BUTTON_DPAD_DOWN if i else JOY_BUTTON_DPAD_UP,"row:"+str(i))
		else:device.slide(r,g,direction==1)
	elif point or not slow and not testing and abs(n-p)==1 and i==1:
		r.tap(prefix+str(p+direction*mini(2,absi(n-p))),1.82)
	else:
		var d=mini(2,absi(n-p))
		var origin=Vector2(800.,318. if not i else 431.)
		r.drag(prefix+str(p),"@",2.13,1.08 if d>1 else .78,origin,origin-Vector2(209.*d*direction,.0))
	return true

func button(r,g,optical=false,slow=false):
	if device:
		if optical:device.feed(r,g,KEY_R,JOY_BUTTON_RIGHT_SHOULDER,"blue")
		else:device.take(r,g,"clip")
	elif point or not slow and not testing:r.tap("wr:filter" if optical else "wr:lock",2.12)
	elif optical:r.drag("wr:filter","@",1.98,.91,Vector2(127.,333.),Vector2(231.,333.))
	else:r.drag("wr:lock","@",2.22,.72,Vector2(1452.,346.),Vector2(1446.,427.))

func desk(r,g,b):
	var viewer=g.bench.counters
	var z=b.roll22
	if baseline==-1:
		baseline=g.s.bad
		if "--wake-pad" in args or "--wake-keys" in args:device=preload("res://game/cold_controls.gd").new("--wake-pad" in args)
	if r.age<.107 or not viewer.stable(b):return
	if testing:
		if not checked:probe(r,g)
		if g.flow.signature() in ["","invalid"]:r.finish(false,"对读状态无效");return
	if errors and not trial:
		if seek(r,g,b,0,2) or seek(r,g,b,1,0):return
		trial=true
		button(r,g)
		return
	if errors and not dry:
		if g.s.bad!=baseline or not "错开" in b.note:r.finish(false,"试对失效");return
		dry=true
	if errors and not early:
		if seek(r,g,b,1,3):return
		if not z.opened:
			button(r,g)
			return
		early=true
		button(r,g)
		return
	if errors and not active_error:
		if not b.track.is_empty() or g.s.bad!=baseline:r.finish(false,"申请不应折算签章");return
		active_error=true
	if b.placed.size()>=1 and save(r,g,b,"seal",3):return
	for n in ([2,1,0] if reverse else [0,1,2]):
		if str(n) in b.placed:continue
		if seek(r,g,b,0,n) or seek(r,g,b,1,n):return
		button(r,g,false,n==0)
		return
	if seek(r,g,b,1,3,true):return
	if not z.opened:button(r,g,false,true);return
	if save(r,g,b,"edge",4):return
	for n in ([4,3] if reverse else [3,4]):
		if n in b.track:
			if errors and not withdrawn:
				withdrawn=true
				one_more=n
				button(r,g)
				return
			continue
		if one_more==n:reversed=true
		if seek(r,g,b,0,n):return
		if (testing or inspect) and n not in z.look:button(r,g,true,n==3);return
		if save(r,g,b,"lookup",5):return
		button(r,g,false,n==4)
		return
	if not g.bench.is_ready() or g.s.bad!=baseline:r.finish(false,"待查记录没有保全");return
	if save(r,g,b,"ready",6):return
	if device:device.feed(r,g,KEY_ENTER,JOY_BUTTON_A,"keep")
	else:r.tap("confirm",3.28)

func critical(r,g):
	if not testing:return false
	var s=g.s
	if s.get("mode")!="talk" or s.key!="writes_ok" or s.line<1:return false
	var e=s.ev.get("writes",{})
	var viewer=g.bench.counters
	if not viewer.valid_entry(e) or not e.has("roll22"):r.finish(false,"手册内缺少车窗标记");return true
	if not reading:
		keep=e.roll22.duplicate(true)
		reading=true
		r.tap("notes",1.2)
		var page=floori(s.ev.keys().find("writes")/8.)
		for i in range(floori((s.ev.size()-1)/8.)-page):r.tap("prev",1.18)
		r.chain([["clue:writes",1.27],["connect",1.1],["wake_view",1.31]])
		for i in range(5):r.tap("wr:read:"+str(i),1.06)
		r.chain([["back",1.],["back",1.],["back",1.]])
		return true
	var count=0
	for k in restored:
		if restored[k]=="read":count+=1
	var earned=g.files.profile.ach.has("wakepair")
	var ok=earned and kept_link and visited.size()==5 and keep==e.roll22 and checked and (not saves or count==4) and (not errors or dry and early and active_error and reversed)
	r.report["wake"]={"source":e.roll22,"intent":kept_link,"earned":earned,"order":visited,"blank_checked":active_error,"proof_undo":reversed,"rejected":invalid,"restored":count,"control":("pad" if device.pad else "keys") if device else "point" if point else "drag","number":device.count if device else 0}
	r.finish(ok,"车窗双卷、空位和证据复查" if ok else "车窗复核不全")
	return true

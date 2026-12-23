extends RefCounted
# The second cold-room run uses discrete viewport events only. No mutation
# of the gauge, film, statements or helper flags from this test.
var pad=false
var count=0
var histogram={}
var kept={}
var wrong={}
func _init(use_pad):
	pad=use_pad
func feed(r,g,key,button,label,commit=true):
	var kind="pad" if pad else "keys"
	var before=g.focus_id
	for pressed in [true,false]:
		var ev
		if pad:
			ev=InputEventJoypadButton.new()
			ev.button_index=button
		else:
			ev=InputEventKey.new()
			ev.keycode=key
		ev.pressed=pressed
		r.injected=true
		g.get_viewport().push_input(ev,true)
		r.injected=false
	r.event_note(kind,{"id":label,"control":button if pad else key,"accept":commit,"focus":before,"next_focus":g.focus_id})
	r.age=.0
	r.press_count+=1
	count+=1
	if commit:
		r.stalls=.0
		histogram[label]=histogram.get(label,0)+1
	if count>320:r.finish(false,"夹持器或阅片匣焦点卡住 "+label)
func choose(r,g,id):
	if not g.hots.any(func(h):return h[0]==id):
		r.finish(false,"无法通过按键选取 "+id)
		return
	if g.keyboard and g.focus_id==id:feed(r,g,KEY_ENTER,JOY_BUTTON_A,id)
	else:
		feed(r,g,KEY_TAB,JOY_BUTTON_DPAD_DOWN,id,false)
		if g.focus_id in ["cm:scan","bx:field","bx:rail",""]:r.finish(false,"落在不可操作的空白处")
func slide(r,g,forward):
	if forward:feed(r,g,KEY_RIGHT,JOY_BUTTON_DPAD_RIGHT,"step+")
	else:feed(r,g,KEY_LEFT,JOY_BUTTON_DPAD_LEFT,"step-")
func ring(r,g,forward):
	if forward:feed(r,g,KEY_E,JOY_BUTTON_RIGHT_SHOULDER,"ring+")
	else:feed(r,g,KEY_Q,JOY_BUTTON_LEFT_SHOULDER,"ring-")
func take(r,g,tool):
	feed(r,g,KEY_F,JOY_BUTTON_X,tool+":take")
func test_fail(r,g,b):
	if wrong.has(b.tool):return false
	take(r,g,b.tool)
	if b.note=="" or not b.tapped.is_empty():
		r.finish(false,"误拍没有得到反馈")
	else:wrong[b.tool]=b.note
	return true
func step(r,g,b):
	if r.age<.125:return true
	var R=g.bench.Cold
	if not R.valid(g.s):r.finish(false,"实物检视存档损坏");return true
	if b.tool=="chair" and not g.bench.cradle.settled(b):return true
	# The slide reaches its stop in physics processing. Its controls
	# become addressable only when the exposed sheet has actually drawn.
	if b.tool=="body" and (not g.bench.slides.stable() or not g.hots.any(func(h):return h[0].begins_with("bx:part:") if b.cold.zone<0 else h[0]=="bx:take")):return true
	if g.bench.is_ready():
		kept[b.tool]=b.imprints.frames.duplicate(true)
		choose(r,g,"confirm")
		return true
	var c=b.cold
	if b.tool=="chair":
		if test_fail(r,g,b):return true
		for j in ([1,0,2] if pad else [2,1,0]):
			if j in b.tapped:continue
			if c.u!=R.SEAT[j]:slide(r,g,c.u<R.SEAT[j])
			elif not R.inside(j,c.turn):ring(r,g,wrapf(R.desired(j)-c.turn,-180.,180.)>.0)
			else:take(r,g,b.tool)
			return true
	elif c.zone<0:
		for j in ([1,0,2] if pad else [0,2,1]):
			if j in b.tapped:continue
			choose(r,g,"bx:part:"+str(j))
			return true
	elif c.zone==2:
		if c.pair.size()<2:
			var ix=1 if pad else 0
			choose(r,g,"bx:joint:"+str(1-ix if ix in c.pair else ix))
		else:take(r,g,b.tool)
	elif test_fail(r,g,b):return true
	elif c.slot!=1:slide(r,g,c.slot<1)
	else:take(r,g,b.tool)
	return true

func verified(r):
	r.report["cold_controls"]={"device":"pad" if pad else "keys","inputs":count,"commands":histogram,"rejected":wrong,"observed":kept}
	if kept.size()!=2 or wrong.size()!=2:return false
	for id in ["step+","step-","ring+","ring-","bx:joint:0","bx:joint:1"]:
		if histogram.get(id,0)==0:return false
	for k in ["chair","body"]:
		if kept[k].size()!=3 or kept[k]!=r.cold_files.get(k,{}).get("frames",[]):return false
		if histogram.get(k+":take",0)!=4:return false
	return true

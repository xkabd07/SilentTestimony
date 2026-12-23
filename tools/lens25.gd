extends SceneTree
# Isolated Godot viewport contact sheets. Uses the real story interpreter
# and QA input driver. Sparse review frames, never sold as gameplay footage.
class Lens extends "res://game/tape.gd":
	var index
	var seen={}
	var hold=0
	var job_id=""
	var waiting={}
	var target_route=0
	var post=""
	var mail_trial=-1
	var mail_results=[]
	var receipt_proof={}
	func play_action():
		# Test independent decisions, including combinations the default
		# policy does not pick. Always select via the game's own controls.
		if "--cross-path" in args and g.s.get("mode","") in ["route","choice"]:
			var b=g.flow.active()
			if b.get("arc","")=="7" and g.s.mode=="route" and b.id=="episode":
				g.activate("route:0")
				count+=1
				return
			if b.get("arc","")=="7" and g.s.mode=="choice" and b.id in ["vstart","vnext","vsplit"]:
				var idx=(run>>1)&1 if b.id=="vstart" else run&1
				print("LOCAL EPISODE ",b.node_id," ",idx)
				g.activate("choose:"+str(idx))
				count+=1
				return
			var tok=g.s.chapter+"."+b.get("id","")
			if g.s.mode=="choice" and tok in ["075.gate","075.register","076.reserve","079.carrier","080.insurance","081.alias"]:
				var first=tok in ["075.gate","076.reserve","080.insurance"]
				var n=(run>>1)&1 if first else run&1
				g.activate("choose:"+str(n))
				print("LOCAL TEST ",tok," ",n)
				count+=1
				return
			if g.s.mode=="route" and b.id in ["i71","i72","i73"]:
				print("LOCAL ROUTE ",b.id," ",b.code)
				if b.code!=str((run>>1)&1)+str(run&1):fail("fork mismatch");return
				g.activate("route:0")
				count+=1
				return
		super.play_action()
	var receive_tick=-1
	var serials_ok=false
	func receiver_check():
		if g.cut>.001:return
		var z=receive_tick
		if z in [1,16,24,30,42,53,67,77,88,94,103]:touch_frame("channel%03d"%z)
		if z==3:
			g.guide.example_key="pulses25"
			g.guide.show_tip="pulses25"
			g.shell.open("tutorial")
			g.guide.demo.choose(0)
		if z==18:g.guide.demo.choose(1)
		if z==26:g.guide.demo.choose(2)
		if z==33:g.shell.back()
		if z==37:tap_real("submit")
		if z==41 and g.s.temp.memo=="":fail("accepted unseen receivers");return
		if z==45:press_key(KEY_RIGHT)
		if z==51 and g.s.temp.receiver25.slot!=1:fail("missed 2nd receiver");return
		if z==55:tap_real("pickup25:2")
		if z==58:tap_real("dropout25:2")
		if z==61:tap_real("resetpulse")
		if z==64 and g.s.temp.receiver25.missing!=0:fail("orphan tag");return
		if z in [68,70,72,74,76]:tap_real("dropout25:"+str([0,5,6,8,9][(z-68)>>1]))
		if z==79:tap_real("submit")
		if z==84:
			if g.s.mode!="dial" or g.s.temp.n!=5 or "09" not in g.s.temp.memo:fail("bad retry");return
			roundtrip("wrong_same_total")
		if z==89:tap_real("dropout25:8")
		if z==91:tap_real("submit")
		if z==96:
			if "11" not in g.s.temp.memo:fail("bad missing");return
			tap_real("dropout25:10")
		if z==99:
			if g.s.temp.receiver25.missing!=1633:fail("bad corrected");return
			roundtrip("pulse_ready")
		if z==106:
			tap_real("submit")
			if g.s.mode!="talk":fail("held correct");return
			serials_ok=true
			receive_tick=-1
			print("CHANNEL 3 demos, stale, wrong count, wrong id, clear, keyboard and mouse, 2 restores")
			return
		receive_tick+=1
	var till=-1
	var paid=false
	func till_test():
		var m=g.cases.cash
		if g.cut>.001:return
		if till in [1,16,24,30,43,50,68,84,100]:
			touch_frame("till%03d"%till)
		if till==3:
			g.guide.example_key="cash25"
			g.guide.show_tip="cash25"
			g.shell.open("tutorial")
			g.guide.demo.choose(0)
		if till==18:g.guide.demo.choose(1)
		if till==26:g.guide.demo.choose(2)
		if till==33:g.shell.back()
		if till==36:tap_real("submit")
		if till==39 and g.s.temp.memo=="":fail("accepted partial bill");return
		if till==41:
			drag_from=g.center_for("paypick:0")
			drag_to=g.center_for("payfile:0")
			press_mouse(drag_from,true)
		if till>41 and till<=54:
			var ev=InputEventMouseMotion.new()
			ev.position=drag_from.lerp(drag_to,smoothstep(41.,54.,till))
			ev.button_mask=MOUSE_BUTTON_MASK_LEFT
			g._input(ev)
		if till==55:press_mouse(drag_to,false)
		if till==58:
			if g.s.temp.cash25.marks[0]!=0:fail("could not drag first");return
			press_key(KEY_RIGHT)
		if till==60:press_key(KEY_A)
		if till==62:press_key(KEY_3)
		if till==64:press_key(KEY_F)
		if till==67:tap_real("paypick:3")
		if till==70:tap_real("payfile:0")
		if till==73:tap_real("paypick:4")
		if till==76:press_key(KEY_D)
		if till==79:
			if g.s.temp.cash25.marks!=[0,0,2,0,1] or g.s.temp.n!=12:fail("wrong inputs "+str(g.s.temp));return
			tap_real("submit")
		if till==85:
			if g.s.mode!="dial" or g.s.temp.memo=="":fail("copy accepted");return
			roundtrip("till_copy")
		if till==88:press_key(KEY_A)
		if till==91:press_key(KEY_1)
		if till==94:press_key(KEY_D)
		if till==97:
			if g.s.temp.cash25.marks!=[1,0,2,0,0] or g.s.temp.n!=12:fail("tray reset");return
			roundtrip("till_correct")
		if till==103:
			tap_real("submit")
			if g.s.mode!="talk":fail("bill rejected");return
			paid=true
			till=-1
			print("TILL 3 demo panels, keys, drag, receipt conflict, payment and 2 restores")
			return
		till+=1

	var reserve_tick=-1
	func exercise_reserve():
		var q=g.cases.reserve
		var t=g.s.temp
		if g.cut>.001:return
		if reserve_tick in [1,16,69,148,228,241,254,266,279,297,306]:touch_frame("oil_%03d"%reserve_tick)
		if reserve_tick==3:
			if t.n!=0:fail("new assignment");return
			tap_real("oil:try")
		elif reserve_tick==148:
			if q.demo_left<=0. or q.preview()!=3 or t.n!=0:fail("demo changed work");return
		elif reserve_tick==217:
			if q.demo_left>0. or t.n!=0:fail("non-returning demo");return
			tap_real("submit")
		elif reserve_tick==229:
			if t.memo=="":fail("early start accepted");return
			drag_from=Vector2(240,594)
			drag_to=Vector2(1360,594)
			if g.at(drag_from)!="dial":fail("not draggable");return
			press_mouse(drag_from,true)
		elif reserve_tick in range(230,247):
			var ev=InputEventMouseMotion.new()
			ev.position=drag_from.lerp(drag_to,(reserve_tick-230)/16.)
			ev.relative=ev.position-g.mouse
			ev.button_mask=MOUSE_BUTTON_MASK_LEFT
			g._input(ev)
		elif reserve_tick==247:press_mouse(drag_to,false)
		elif reserve_tick==251:
			if t.n!=10 or t.memo!="":fail("drag did not land on 10");return
			tap_real("submit")
		elif reserve_tick==260:
			if t.memo=="":fail("ran tank dry");return
			roundtrip("reserve_empty")
		elif reserve_tick==270:
			if g.s.temp.n!=10:fail("dial restore");return
			tap_real("dec")
		elif reserve_tick==272:tap_real("oil:rate")
		elif reserve_tick==286:
			if not q.compare or t.n!=9:fail("simulation changed assignment");return
			tap_real("oil:rate")
		elif reserve_tick==292:roundtrip("reserve_wait_9")
		elif reserve_tick==307:
			if t.n!=9 or q.compare or t.memo!="":fail("assignment lost");return
			tap_real("submit")
		elif reserve_tick==312:
			if g.s.mode!="talk" or g.s.who!="j":fail("assignment submission");return
			print("RESERVE demo, 0, drag, 10, 9, rate, reload, submit PASS")
			reserve_tick=313
			play_action()
			return
		reserve_tick+=1
	var winch_row=-1
	var winch_tick=0
	var winch_wait=0
	var winch_pre=""
	var winch_deck=[]
	func winch_control():
		var a=g.bench.assay
		var s=g.s
		var b=s.bag
		if g.cut>.001:return
		if winch_wait>0:
			winch_wait-=1
			return
		if a.retreat>.0:
			if a.retreat<.95 and a.retreat>.92:touch_frame("scan_replay"+str(b.step))
			return
		if winch_tick==0:
			winch_deck=[
				["foot0","clouds"],["foot0","foot3"],["shim3","paintlip"],["shim3","shim3",.96,47.],["shim3","shim3",1.,.0],
				["gap3","zeroonly"],["gap3","gap3",.48,.0],["gap3","gap3",1.,.0],["peak","firsttwo"],["peak","peak"],
				["returnsite","different"],["returnsite","returnsite"],["uncatch","retained"],["uncatch","uncatch",1.,.0],
				["shimAgain","shimAgain",1.,.0],["gapAgain","gapAgain",1.,.0],
				["mm2","mm3"],["mm2","mm1"],["mm2","mm2"],["repeatline3","repeatline4"],["repeatline3","repeatline3"],
				["floor","falsefloor"],["floor","floor"],["hairline","reach"],["hairline","hairline"],["","confirm"]]
			if winch_row==0 and "--old-winch" in args:
				# Simulate a saved 0.24 survey with two complete passes and a third in progress.
				b.assay.observed=["foot2","shim2","gap2","foot0","shim0","gap0","foot3"]
				b.step=b.assay.observed.size()
				roundtrip("two_old_passes")
				winch_row=2
				winch_wait=8
				return
		var step=winch_deck[winch_row]
		var real=step[1] if step[1]=="confirm" else "aq:"+step[1]
		if winch_tick==0:
			if a.next_part()!=step[0] or not a.valid(s,g.flow.active()):fail("survey "+str(winch_row)+" "+a.next_part());return
			if winch_row==8:
				var list=a.dock.inspected(b)
				if list!=([2,0,3,1] if "--old-winch" in args else [3,0,1,2]):fail("new scan changed previous order "+str(list));return
				print("SCAN READ ",a.dock.stored(b))
			touch_frame("scan_%02d"%winch_row)
			winch_pre=a.next_part()
			if step.size()==2:
				tap_real(real)
				winch_tick=15
			else:
				drag_from=g.center_for(real)
				if g.at(drag_from)!=real:fail("no scan pad "+real);return
				drag_to=drag_from+a.delta_for(step[1])*step[2]+Vector2(.0,step[3])
				press_mouse(drag_from,true)
				if a.grabbed!=step[1]:fail("not captured "+real);return
		elif winch_tick<15:
			var e=InputEventMouseMotion.new()
			e.position=drag_from.lerp(drag_to,winch_tick/14.)
			e.relative=e.position-g.mouse
			e.button_mask=MOUSE_BUTTON_MASK_LEFT
			g._input(e)
			if winch_tick==10:touch_frame("scan_move_%02d"%winch_row)
		elif winch_tick==15:press_mouse(drag_to,false)
		else:
			if winch_row==25:
				if not s.ev.has("base") or s.ev.base.get("station_mm",[]).size()!=4 or not a.dock.reseat.possible(s.ev.base.get("remeasure",{})):fail("not filed "+str(s.mode));return
				print("WINCH RESULT ",s.ev.base.station_mm," ",s.ev.base.remeasure)
				winch_row=26
				g.cfg.motion=false
				play_action()
				return
			var reject=winch_row in [0,2,3,5,6,8,10,12,16,17,19,21,23]
			if (a.next_part()==winch_pre)!=reject or (reject and b.note==""):fail("decision "+str(winch_row)+" "+a.next_part()+" "+str(b.note));return
			if winch_row in [4,7,11,13,14,17,19,22,24]:
				roundtrip("witness_scan_"+str(winch_row))
				if not active:return
			print("WINCH TEST ",winch_row," ",real," ",reject)
			winch_tick=0
			winch_row+=1
			winch_wait=29
			return
		winch_tick+=1
	var mail_snapshot={}
	func post_practice():
		var t=g.s.temp
		var b=g.flow.active()
		if g.cut>.001:return
		var quiet="--still" in args
		var tt=mail_trial
		mail_trial+=1
		if tt==1:
			if t.method=="strip":
				drag_from=g.center_for("slice:0")
				drag_to=g.center_for("slice:1")
				press_mouse(drag_from,true)
			if t.method=="press":tap_real("pad:5")
			if t.method=="veil":tap_real("rotate:0")
			if t.method=="tone":tap_real("pitchadd:0:1" if t.v[0]<16 else "pitchadd:0:-1")
		if tt==4 and t.method=="strip":
			var e=InputEventMouseMotion.new()
			e.position=drag_to
			e.relative=drag_to-drag_from
			e.button_mask=MOUSE_BUTTON_MASK_LEFT
			g._input(e)
		if tt==8 and t.method=="strip":press_mouse(drag_to,false)
		if tt==11:
			if t.method=="strip" and (t.v[0]!=t.initial[1] or t.v[1]!=t.initial[0]):fail("slice movement lost");return
			if t.moves<1:fail("no move "+b.id);return
			mail_snapshot=t.duplicate(true)
			tap_real("example")
		var tests=[16,22,28] if quiet else [16,116,217]
		if tt in tests:
			if g.postal.model_start<0.:fail("premature close "+b.id);return
			touch_frame("tutorial_"+b.id+"_"+str(tests.find(tt)))
			if quiet and tests.find(tt)<2:tap_real("example_next")
			elif tt==tests[-1]:tap_real("example")
		if tt==tests[-1]+4:
			if g.postal.model_start>=0. or not same(t,mail_snapshot):fail("practice altered progress "+b.id);return
			tap_real("mailundo")
		if tt==tests[-1]+7:
			if t.v!=t.initial:fail("unrestored "+b.id);return
			roundtrip("try_mail_"+b.id)
			if not active:return
			mail_results.append(b.id)
			print("POST PRACTICE ",b.id," ",t.method," unchanged ",quiet)
			mail_trial=-1
			g.cfg.motion=false
			play_action()
	var only=[]
	var last_ch=""
	var shot_no=0
	var serial=0
	var keyframe=false
	var practice=-1
	var drag_step=0
	var drag_from=Vector2.ZERO
	var drag_to=Vector2.ZERO
	var before_drag=0
	# Send mouse events to the game, with destinations obtained from
	# the same hot spots that were drawn, never a solved game state.
	const REHEARSE=[
		["slip0","outside"],["slip0","bed0"],["slip2","bed1"],["slip1","bed2"],
		["test","test"],["bed2","bed0"],["test","test"],["bed1","bed1"],
		["verify","verify"],["bed0","bed0"],["verify","verify"],["record","record"]]
	var restrict_to=""
	var shots=[]
	var timing=[]
	var timed_index=0
	var poll_test=""
	var poll_choice=0
	var poll_wait=0
	var seat_tick=-1
	var seat_logged=false
	var box_tick=-1
	var zero_tick=-1
	var zero_logged=false
	var zero_bad=-1
	var north_clock=-1
	var north_done=false
	var north_bad=-1
	var box_bad=-1
	var box_logged=false
	var rim_test=-1
	var rim_ticks=0
	var requests_seen=[]
	# Controlled viewport input for the six-record hearing. Each state
	# below is an expectation, never supplied as the contents of a save.
	const ORDER_TRIAL=[
		["order_demo","order_demo",[]],
		["pivot:0","outside",[]],
		["pivot:1","rail0",[1]],
		["pivot:0","rail1",[1,0]],
		["pivot:2","pivot:2",[1,0,2]],
		["pivot:4","rail3",[1,0,2,4]],
		["pivot:3","remove:3",[1,0,2,3,4]],
		["pivot:5","key",[1,0,2,3,4,5]],
		["submit","submit",[1,0,2,3,4,5]],
		["remove:0","remove:1",[0,1,2,3,4,5]],
		["clear","clear",[]],
		["stepback","stepback",[0,1,2,3,4,5]],
		["submit","submit",[]],
		["remove:1","remove:3",[1,3]],
		["submit","submit",[1,3]],
		["remove:3","remove:3",[1]],
		["pivot:0","key",[1,0]],
		["submit","submit",[]]]
	var order_step=-1
	var freight_step=-1
	var freight_checks=0
	var door_restores=[]
	var door_open=false
	var door_closed=false
	var door_blink=false
	var door_wait=0
	var door_mouth_frames=0
	var visit_restores=[]
	var visit_steps=0
	var visit_seen={}

	func verify_visit():
		var s=g.s
		var b=g.flow.active()
		if not b.has("shore25"):return false
		var part=int(b.shore25)
		var token=""
		if s.mode=="talk":
			if b.get("invite25",false) and s.line in [0,5,8,11]:token="room_"+str(int(s.line))
			elif not b.get("intercept25",false) and part==11 and s.line==5:token="open"
			elif part==0 and s.line==1:token="first"
		if s.mode=="choice":token="choice"
		if b.has("service25"):
			if s.clock!="下午" or s.loc!=b.loc or s.date!=b.recover_room25[2]:
				fail("service clock "+str([s.loc,s.clock,s.date]));return true
			if s.mode in ["field","choice"] or (s.mode=="talk" and s.line==0):
				token="service_"+b.service25+"_"+str(part)+"_"+s.mode+str(s.temp.get("pending",""))
		if s.chapter=="061":
			token=""
			if s.mode=="talk" and (part==3 and s.line in [0,7,8] or part==4 and s.line in [4,7] or part==5 and s.temp.get("pending","")=="oldpass" or part==12 and s.line in [0,1,3]):
				token="relay_"+str(part)+"_"+str(int(s.line))
			if s.mode in ["field","choice","argue"]:token="relay_"+s.mode+str(part)
		if s.chapter=="062":
			token=""
			var expected=b.recover_room25.duplicate()
			if part==15 and s.mode=="talk" and s.line>=1:expected[1]="宁川 · 东堤出城客车"
			if [s.bg,s.loc,s.date,s.clock]!=expected:
				fail("farewell address "+str([part,s.bg,s.loc,s.date,s.clock,expected]));return true
			if s.mode in ["field","choice","match","link","sort"] or s.mode=="talk" and (s.line==0 or (part==15 and s.line in [1,4,7]) or (part==3 and s.line==7)):
				token="farewell_"+str(part)+"_"+s.mode+"_"+str(int(s.line))+"_"+s.temp.get("pending","")
			if b.get("intercept25",false) and s.mode=="talk" and ("死亡证明今日" in s.quote or "凌晨三点十七分" in s.quote):
				fail("wrong fate "+s.quote);return true
		if b.has("transport25"):
			token=""
			if s.mode=="talk" and part==0 and s.line<2:token="departure_"+str(int(s.line))
			if s.mode=="talk" and part in [8,10,12] and s.line==0:token="transfer_"+str(part)
			if s.mode=="talk" and part==9:token="scan_"+str(s.temp.get("pending",""))
			if s.mode=="choice":token="transfer_choice"
			if s.mode=="talk" and part==10 and s.loc!="宁川 · 市立医院急诊入口":
				fail("reception address "+s.loc);return true
		if b.has("canal25"):
			var addr=[s.bg,s.loc,s.date,s.clock]
			var expected=b.recover_room25.duplicate()
			var ride=b.canal25=="a01" and part==2 and s.mode=="talk" and b.done==s.dialogue
			if ride:expected[1]="宁川 · 药站接驳车内" if s.line==0 else "宁川 · 过渡公房落客台"
			if addr!=expected or s.date!=g.routes.variant(s).date:
				fail("canal address "+str([addr,expected]));return true
			token=""
			if s.mode!="talk" or s.line==0:token="quay_"+b.canal25+"_"+s.mode+str(part)+"_"+s.temp.get("pending","")
			if ride:token="quay_arrival_"+str(s.line)
		if token=="" or token in visit_restores:return false
		var before=[s.mode,s.bg,s.loc,s.clock,s.date,s.quote]
		roundtrip("visit_"+token)
		if not active:return true
		var c=g.s
		if before!=[c.mode,c.bg,c.loc,c.clock,c.date,c.quote]:
			fail("visit changed "+token+str([before,c.loc,c.clock]));return true
		if c.mode=="talk" and (g.flow.char_time<2. or g.flow.visible<c.quote.length()):
			fail("visit repeated action "+token);return true
		visit_restores.append(token)
		print("VISIT RESTORE ",token," ",c.loc," ",c.date," ",c.clock)
		waiting.file="resume_"+token+".jpg"
		hold=5
		return true

	func visit_glass(dye=false,pier=false):
		var t=g.s.temp
		var p=g.cases.plait
		var b=g.flow.active()
		var wanted=""
		if not p.editing():
			if t.solution.size()==2:
				var records=g.s.flags.get(g.s.chapter+".grounds",{})
				var goals=["pier_time","pier_crates"] if pier else ["courtyard_when","courtyard_what"] if dye else ["scale_receipt","scale_raw"]
				if records.size()!=2 or not records.has(goals[0]) or not records.has(goals[1]) or visit_seen.size()!=12:
					fail("scale proofs "+str([records,visit_seen]));return
				for pair in goals:
					if int(records[pair][2])<2:fail("no challenge for "+pair);return
				print("PIER GLASS " if pier else "DYE GLASS " if dye else "SCALE GLASS ",visit_steps," clicks ",visit_seen.size()," features ",records)
				tap_real("submit")
				return
			var order=["bank","bank","plan"] if pier else ["stamp","map","tag"] if dye else ["extension","receipt","raw"]
			var a=order[t.solution.size()+1 if not t.checked.is_empty() else 0]
			var first=t.pool.find(a)
			var rhs=("plan" if t.checked.is_empty() else "dock" if t.solution.is_empty() else "cargo") if pier else "civil" if dye else "thermal"
			wanted="node:"+str(first if t.selected!=first else t.pool.find(rhs))
		else:
			var v=t.lacing
			var id=v.a
			var ix=p.index_of(b,v.a,v.b)
			if v.phase=="read":
				for side in ["left","right"]:
					var key=v.a if side=="left" else v.b
					for j in 3:
						var slot="line:"+side+":"+str(j)
						if g.at(g.center_for(slot))!=slot or g.at(p.row_pins[slot])!=slot:
							fail("overlap "+key+" "+slot);return
					if v[side]>=0:visit_seen[key+"."+str(int(v[side]))]=true
					for j in 3:
						if not visit_seen.has(key+"."+str(j)):
							wanted="line:"+side+":"+str(j)
							break
					if wanted!="":break
				if wanted=="":
					if ix<0:
						# A directory shares a prefix with the slip. It should
						# remain only a hypothesis, even when read in reverse.
						wanted="plait_ok"
					elif v.left==-1:wanted="line:left:2"
					elif v.right==-1:wanted="line:right:0"
					elif v.failed.is_empty() and v.left==p.target25(v,v.a) and v.right==p.target25(v,v.b):wanted="line:left:"+str((int(v.left)+1)%3)
					elif v.failed.is_empty():wanted="plait_ok"
					elif v.left!=p.target25(v,v.a):wanted="line:left:"+str(p.target25(v,v.a))
					elif v.right!=p.target25(v,v.b):wanted="line:right:"+str(p.target25(v,v.b))
					else:wanted="plait_ok"
			else:
				var correct=p.FINDINGS[p.finding(b.pairs[ix])].correct
				var pick=(correct+1)%3 if v.failed.size()<2 else correct
				wanted="plait_ok" if v.opinion==pick else "line:opinion:"+str(pick)
			var checkpoint=id+v.phase
			if ix>=0 and (v.phase=="claim" or v.left!=-1) and checkpoint not in visit_restores:
				var held=v.duplicate(true)
				roundtrip("glass_"+checkpoint)
				if not active:return
				if g.s.temp.lacing!=held:fail("lost mark "+checkpoint);return
				visit_restores.append(checkpoint)
				print("GLASS RESTORE ",checkpoint)
				return
		visit_steps+=1
		if visit_steps>60:fail("stuck on "+wanted);return
		tap_real(wanted)
	# Observe actual composited features across several render frames. Don't
	# substitute a raw eye crop for the player's view. Check once per sheet cell.
	var cel_complete={}
	var cel_sample=""
	var cel_frames=0
	var cel_kinds={}
	var cel_held={}
	func observe_cel():
		var a=g.stage.acting
		var actor=g.s.who
		cel_frames+=1
		if cel_frames>460:
			fail("cel timeout "+actor+" "+str(cel_kinds))
			return false
		if g.cut>.001:return false
		var eyes=a.blink_at(actor) and a.evidence.has("blink_"+cel_sample)
		var lips=a.utter(actor) and a.evidence.has("speech_"+cel_sample)
		var kind="blink" if eyes else "mouth" if lips else "rest" if g.flow.visible>=g.s.quote.length() else ""
		for k in ["blink","mouth","rest"]:
			cel_held[k]=cel_held.get(k,0)+1 if kind==k else 0
		if kind!="" and cel_held[kind]>=3 and not cel_kinds.has(kind):
			cel_kinds[kind]=g.flow.char_time
			touch_frame("cel_"+cel_sample+"_"+kind)
		if cel_kinds.size()<3:return false
		cel_complete[cel_sample]=actor
		print("FEATURES ",actor," ",cel_sample," ",cel_kinds)
		cel_sample=""
		return true
	var door_blink_frames=0
	func check_door_frame():
		var s=g.s
		if s.mode!="talk" or s.who!="x" or s.line!=10:return
		var age=g.flow.char_time
		var mouth=g.stage.acting.utter("x")
		var shut=g.stage.acting.blink_at("x")
		# The viewport contains the previous draw. Sample inside each hold.
		door_mouth_frames=door_mouth_frames+1 if mouth and not shut else 0
		door_blink_frames=door_blink_frames+1 if shut else 0
		if g.stage.portrait_info("x",s.mood)[1].position.x!=621.:
			fail("wrong portrait in directions");return
		var id=""
		if not door_open and door_mouth_frames>=4:
			door_open=true
			id="speaking"
		elif not door_closed and not mouth and not shut and age>1.8 and g.flow.visible>=s.quote.length():
			door_closed=true
			id="rest"
		elif not door_blink and door_blink_frames>=4 and g.stage.acting.evidence.get("blink_red231",false):
			door_blink=true
			id="blink"
		if id!="":
			touch_frame("xu_"+id)
			print("XU ",id," t=",age," visible=",g.flow.visible," mouth=",mouth," eyes shut=",shut)
	func door_restore():
		var part=int(g.flow.active().get("shore25",-1))
		var s=g.s
		var id=""
		if part==2 and s.mode=="talk" and s.temp.get("pending","")=="watch":id="receipt"
		if part==7 and s.line in [3,5,10]:id="door_"+str(int(s.line))
		if part==8 and s.mode=="choice":id="choice"
		if part==8 and s.mode=="talk" and s.who=="x":id="reply"
		if id=="" or id in door_restores:return false
		var quote=s.quote
		roundtrip("door_restore_"+id)
		if not active:return true
		if s.mode=="talk" and (g.s.quote!=quote or g.stage.acting.utter("x") or g.flow.visible<quote.length()):
			fail("talking after restore "+id);return true
		if part in [2,7] and g.flow.char_time<2.:
			fail("door or receipt replay "+id);return true
		door_restores.append(id)
		waiting.file="resume_"+id+".jpg"
		hold=6
		return true
	func check_freight():
		var t=g.s.temp
		var tool=g.cases.well
		var light=g.s.chapter=="073"
		var near=0 if light else 1
		var file=root+("light%d.jpg" if light else "dispatch%d.jpg")%freight_step
		if freight_step in [0,3,5,8,9]:
			var image=g.get_viewport().get_texture().get_image()
			if image.is_empty() or image.save_jpg(file,.96)!=OK:fail("dispatch view");return
		if freight_step==0:
			for k in 5:
				var key="pivot:%d"%k
				if g.at(g.center_for(key))!=key:fail("dispatch point "+key);return
			tap_real("pivot:3")
		elif freight_step==1:tap_real("pivot:0")
		elif freight_step==2:tap_real("submit")
		elif freight_step==3:
			if t.memo=="" or t.proof25!=[3,0]:fail("dispatch error or lost marks");return
			tap_real("clear")
		elif freight_step==4:
			if t.proof25!=[]:fail("dispatch clear");return
			tap_real("pivot:"+str(near))
		elif freight_step==5:
			roundtrip("dispatch_one")
			if g.s.temp.proof25!=[near]:fail("dispatch retry");return
		elif freight_step==6:tap_real("stepback")
		elif freight_step==7:
			if t.proof25!=[]:fail("dispatch undo");return
			drag_from=g.center_for("pivot:2")
			drag_to=g.center_for("pivot:"+str(near))
			press_mouse(drag_from,true)
			var event=InputEventMouseMotion.new()
			event.position=drag_to
			event.relative=drag_to-drag_from
			event.button_mask=MOUSE_BUTTON_MASK_LEFT
			g._input(event)
			if not tool.dragging:fail("dispatch drag");return
		elif freight_step==8:
			press_mouse(drag_to,false)
			if t.proof25!=[2,near]:fail("dispatch drag missed");return
		elif freight_step==9:
			roundtrip("dispatch_two")
			if g.s.temp.proof25!=[2,near]:fail("dispatch lost proof");return
		elif freight_step==10:
			tap_real("submit")
			if g.s.mode!="talk" or g.s.dialogue!=g.flow.active().done:fail("dispatch verdict");return
			freight_checks+=1
			print("PHOTONS 073 five points, wrong pair, two saves, drag, handover" if light else "DISPATCH 056 checked five objects, wrong pair, two saves, drag, handover")
		freight_step+=1
	var example_ticks=0
	const CLOTH_TEST=[
		["tailor_demo","tailor_demo",[]],["fabric:0","outside",[]],
		["fabric:1","fabric:5",[]],["fabric:2","fabric:6",[2]],
		["fabric:0","key",[2]],["fabric:4","key",[2,0]],
		["mailundo","mailundo",[2]],["readpost","readpost",[2]],
		["fabric:4","fabric:0",[2,0]],["fabric:3","fabric:7",[2,0,3]],
		["readpost","readpost",[2,0,3]],["interpret:0","interpret:0",[2,0,3]],
		["interpret:1","key",[2,0,3]],["mailpass","mailpass",[]]]
	var seam=-1
	var dawn=-1
	const SUN_TEST=[
		["sun_demo","sun_demo",[0,0,0,-1,-1]],
		["minute25:0","outside",[0,0,0,-1,-1]],
		["beam25:2","key",[0,0,1,-1,-1]],
		["beam25:0","beam25:0",[1,0,1,-1,-1]],
		["minute25:1","minute25:10",[1,0,1,1,10]],
		["readpost","readpost",[1,0,1,1,10]],
		["beam25:1","beam25:1",[1,1,1,1,10]],
		["readpost","readpost",[1,1,1,1,10]],
		["minute25:11","minute25:4",[1,1,1,4,11]],
		["readpost","readpost",[1,1,1,4,11]],
		["restartpost","restartpost",[0,0,0,-1,-1]],
		["mailundo","mailundo",[1,1,1,4,11]],
		["minute25:4","key",[1,1,1,4,-1]],
		["minute25:10","key",[1,1,1,4,10]],
		["mailundo","mailundo",[1,1,1,4,-1]],
		["minute25:10","minute25:4",[1,1,1,4,10]],
		["readpost","readpost",[1,1,1,4,10]],
		["interpret:0","interpret:0",[1,1,1,4,10]],
		["interpret:1","key",[1,1,1,4,10]],
		["mailpass","mailpass",[]]]
	var scan_step=-1
	var light_step=-1
	var light_wait=0
	var reel_step=-1
	var ray_step=-1
	const BEAM=[
		["demo25"],["demoNext25"],["demoNext25"],["demo25"],["cursor25:0",-1],
		["submit"],["cursor25:0",13],[KEY_RIGHT],[KEY_UP],[KEY_LEFT],["nudge25:1"],["submit"],
		["cursor25:1",14],["submit"],["cursor25:1",28],["submit"],
		["next25"],["conclude25:1"],["next25"],["conclude25:2"],["next25"],
		["conclude25:0"],["next25"],["conclude25:0"],["next25"],["conclude25:2"],["submit"],
		["conclude25:1"],["review25:1"],["review25:3"],["submit"]]
	func test_ray():
		if light_wait>0:
			light_wait-=1
			return
		var board=g.cases.flight
		var cmd=BEAM[ray_step]
		var k=ray_step
		if drag_step==0 or (drag_step==6 and k in [6,14]):
			var im=g.get_viewport().get_texture().get_image()
			if im.save_jpg(root+"ray_%02d_%d.jpg"%[k,drag_step],.95)!=OK:fail("ray photo");return
		if cmd[0] is int:press_key(cmd[0])
		elif drag_step==0:
			drag_from=g.center_for(cmd[0])
			drag_to=drag_from
			if g.at(drag_from)!=cmd[0]:fail("ray hit "+str(k)+" "+str(cmd)+" on "+g.at(drag_from));return
			if cmd.size()==2:
				drag_to=Vector2(32,677) if cmd[1]<0 else board.point(int(cmd[0].get_slice(":",1)),cmd[1])
			press_mouse(drag_from,true)
			drag_step=1
			return
		elif drag_step<=10 and drag_from!=drag_to:
			var evt=InputEventMouseMotion.new()
			evt.position=drag_from.lerp(drag_to,smoothstep(0.,10.,float(drag_step)))
			evt.relative=evt.position-g.mouse
			evt.button_mask=MOUSE_BUTTON_MASK_LEFT
			g._input(evt)
			drag_step+=1
			return
		else:press_mouse(drag_to,false)
		drag_step=0
		if k==BEAM.size()-1:
			if g.s.mode!="talk" or g.s.dialogue!=g.flow.active().done:fail("wrong handover");return
			g.cfg.motion=false
		else:
			if not board.active():fail("left ray puzzle "+str(k));return
			var t=g.s.temp
			var m=t.flight25
			if board.lesson!=(k<3):fail("demo state leaked");return
			if k<=5 and m.pins!=[7,19]:fail("lesson or out-of-track drift");return
			if k==6 and m.pins!=[13,19]:fail("missing drop");return
			if k==7 and m.pins!=[14,19]:fail("right key");return
			if k==9 and m.pins!=[14,18]:fail("key switch");return
			if k in [10,11] and m.pins!=[14,19]:fail("increment");return
			if k in [12,13] and m.pins!=[14,14]:fail("simultaneous pins");return
			if k in [5,11,13,16,26] and t.memo=="":fail("missing guidance "+str(k));return
			if m.fixed!=(k>=15):fail("accepted impossible return");return
			if k==26 and (m.error!=3 or m.q!=3 or -1 in m.answers):fail("wrong claim not saved");return
			if k==28 and (m.q!=1 or m.answers[3]!=1):fail("review drift");return
			if k in [6,13,15,22,26,29]:
				var expected=m.duplicate(true)
				roundtrip("ray_%02d"%k)
				if not active or g.s.temp.flight25!=expected:fail("ray save");return
		print("LIGHT RAY ",k," ",cmd," OK")
		light_wait=52 if k in [1,2,15] else 6
		ray_step+=1

	# Derived from the signed exposure offsets, independent of the sort driver.
	const REEL=[
		["explain25"],["preview_step:1"],["back"],
		["packet:0","outside"],["packet:0","gap:0"],["packet:1","gap:1"],["submit"],
		["packet:1","gap:0"],["gap:1"],["gap:1"],["clear"],["packet:1","key"],
		["gap:0"],["packet:0","gap:1"],["submit"],["orbitrewind"],["inspectframe:5"],
		["item:0"],["leaf:0"],["judge:0"],["item:1"],["leaf:2"],["judge:1"],
		["item:2"],["leaf:0"],["judge:1"],["item:3"],["leaf:2"],["judge:1"],
		["item:4"],["leaf:0"],["judge:1"],["submit"]]

	func test_reel():
		if g.cut>.001:return
		if light_wait>0:
			light_wait-=1
			return
		var t=g.s.temp
		var r=t.exposure25
		var cmd=REEL[reel_step] if reel_step<REEL.size() else []
		if cmd.is_empty():
			if r.issue<0:cmd=["submit"]
			elif r.issue==0:cmd=["leaf:1"] if r.view!=1 else ["judge:0"]
			elif r.issue==1:cmd=["judge:0"]
			else:fail("unrelated dispute "+str(r.issue));return
		if reel_step>41:fail("no progress in exposure test");return
		if drag_step==0 or (drag_step==5 and reel_step==7):
			var im=g.get_viewport().get_texture().get_image()
			if im.save_jpg(root+"orbit_%02d_%02d.jpg"%[reel_step,drag_step],.94)!=OK:fail("orbit photo");return
		if cmd.size()==2 and cmd[1]=="key":
			if g.keyboard and g.focus_id==cmd[0]:press_key(KEY_ENTER)
			elif drag_step<42:
				press_key(KEY_TAB)
				drag_step+=1
				return
			else:fail("key missing "+str(cmd));return
		elif drag_step==0:
			drag_from=g.center_for(cmd[0])
			drag_to=drag_from if cmd.size()==1 else (Vector2(106,407) if cmd[1]=="outside" else g.center_for(cmd[1]))
			if g.at(drag_from)!=cmd[0] or (cmd.size()>1 and cmd[1]!="outside" and g.at(drag_to)!=cmd[1]):
				fail("reel hit "+str(cmd)+" got "+g.at(drag_from)+" and "+g.at(drag_to)+" panel "+g.shell.panel);return
			press_mouse(drag_from,true)
			drag_step=1
			return
		elif drag_step<=9 and drag_from!=drag_to:
			var evt=InputEventMouseMotion.new()
			evt.position=drag_from.lerp(drag_to,smoothstep(0.,9.,float(drag_step)))
			evt.relative=evt.position-g.mouse
			evt.button_mask=MOUSE_BUTTON_MASK_LEFT
			g._input(evt)
			drag_step+=1
			return
		else:press_mouse(drag_to,false)
		if reel_step<=2 and (g.shell.panel=="hint")!=(reel_step<2):fail("reel help");return
		if reel_step in [3,10,11] and r.put!=[-1,-1]:fail("external drop");return
		if reel_step==4 and r.put!=[0,-1]:fail("missing early drop");return
		if reel_step==6 and (r.fixed or t.memo==""):fail("inversion allowed");return
		if reel_step in [7,9,13] and r.put!=[1,0]:fail("swap or place failed");return
		if reel_step==8 and (r.put!=[1,-1] or r.picked!=0):fail("pick from slot");return
		if reel_step==11 and r.picked!=1:fail("keyboard select");return
		if reel_step==14 and not r.fixed:fail("refused ordered track");return
		if reel_step==16 and g.cases.exposures.frame_index!=5:fail("frame scrub");return
		if reel_step in [6,8,14,19,32]:
			var expected=r.duplicate(true)
			roundtrip("reel_%02d"%reel_step)
			if not active or g.s.temp.exposure25!=expected:fail("reel save drift");return
		if reel_step==32 and r.issue not in [0,1]:fail("accepted false evidence");return
		if g.s.mode!="sort":
			if g.s.mode!="talk" or reel_step!=37 or g.s.dialogue!=g.flow.active().done:fail("premature result "+str(reel_step));return
			g.cfg.motion=false
		print("REEL ",reel_step," ",cmd," OK")
		drag_step=0
		light_wait=9 if reel_step in [0,1,14,15] else 4
		reel_step+=1
		count+=1
	const PHOTON=[
		["light_example"],["light_pause"],["light_replay"],["light_close"],
		["ev:2"],["devnext"],["slider:0",14],["slider:1",6],["dialshift:1:1"],
		["ev:3"],["slider:2",10],["devnext"],
		["slider:0",28],["slider:1",28],["param:2:1"],["devnext"],
		["slider:1",38],["devnext"],["param:2:0","key"],["devnext"]]

	func test_return():
		if g.cut>.001:return
		if light_wait>0:
			light_wait-=1
			return
		var cmd=PHOTON[light_step]
		var t=g.s.temp
		if drag_step==0:
			var shot=g.get_viewport().get_texture().get_image()
			if shot.save_jpg(root+"signal_%02d.jpg"%light_step,.94)!=OK:fail("signal photo");return
		if cmd.size()==2 and cmd[1] is String:
			if g.keyboard and g.focus_id==cmd[0]:press_key(KEY_ENTER)
			elif drag_step<48:
				press_key(KEY_TAB)
				drag_step+=1
				return
			else:fail("focus "+str(cmd));return
		elif drag_step==0:
			drag_from=g.center_for(cmd[0])
			drag_to=drag_from
			if cmd[0].begins_with("slider:"):
				var r=g.device.meter[int(cmd[0].get_slice(":",1))]
				drag_to.x=r[0]+r[1]*inverse_lerp(float(r[2]),float(r[3]),cmd[1])
			if g.at(drag_from)!=cmd[0] or g.at(drag_to)!=cmd[0]:fail("lamp hit "+str(cmd));return
			press_mouse(drag_from,true)
			drag_step=1
			return
		elif drag_step<=7:
			var m=InputEventMouseMotion.new()
			m.position=drag_from.lerp(drag_to,float(drag_step)/7.)
			m.button_mask=MOUSE_BUTTON_MASK_LEFT
			m.relative=m.position-g.mouse
			g._input(m)
			drag_step+=1
			return
		else:press_mouse(drag_to,false)
		var panel=g.device.path_clock
		if light_step==19:
			if g.s.mode!="talk" or g.s.dialogue!=g.flow.active().done:fail("delay conclusion");return
			g.cfg.motion=false
		else:
			if panel.lesson!=(light_step<3):fail("wrong lesson");return
			if light_step==1 and not panel.frozen:fail("not paused");return
			if light_step<=5 and t.v!=[7,0,0]:fail("lesson changed answer");return
			if light_step in [5,15,17] and t.memo=="":fail("no correction");return
			if cmd[0].begins_with("slider:") and t.v[int(cmd[0].get_slice(":",1))]!=cmd[1]:fail("drag failed");return
			if light_step==8 and t.v[1]!=7:fail("clock increment");return
			if g.s.mode!="device" or t.stage!=(1 if light_step>=11 else 0):fail("phase moved");return
			if light_step in [8,11,15,18]:
				var previous=t.duplicate(true)
				roundtrip("light_%02d"%light_step)
				if not active:return
				if g.s.temp.v!=previous.v or g.s.temp.log!=previous.log:fail("recovery drift");return
				var bad=g.s.duplicate(true)
				bad.temp.v[1]=51
				if panel.valid(bad,g.flow.active()):fail("outside clock");return
			if light_step==11:
				var off=g.s.duplicate(true)
				off.temp.log[0][1]=8
				if panel.valid(off,g.flow.active()):fail("prior calibration missing");return
		print("PHOTON ",light_step," ",cmd," OK")
		light_wait=22 if light_step in [0,2] else 4
		light_step+=1
		drag_step=0
		count+=1
	# Exercise the real tool cabinet's controls at the chosen viewport size.
	# The left and middle hooks of the last row have only one tool between
	# them. The test makes and then removes an extra mark with a single drag.
	const CABINET=[
		["survey_example","survey_example"],["submit","submit"],
		["symbol:1","symbol:1"],["cell:4","cell:4"],["symbol:0","symbol:0"],
		["cell:6","cell:7"],["cell:6","cell:6"],["cell:2","cell:5"],
		["submit","submit"],["dispatch:2","dispatch:2"],["submit","submit"],
		["wipe","wipe"],["back_survey","back_survey"],["submit","key"],
		["dispatch:5","key"],["submit","submit"]]

	func test_cabinet():
		if g.cut>.001:return
		var cmd=CABINET[scan_step]
		if scan_step==1 and example_ticks<130:
			if example_ticks in [13,60,118]:
				var sample=g.get_viewport().get_texture().get_image()
				if sample.save_jpg(root+"cabdemo_%03d.jpg"%example_ticks,.96)!=OK:fail("example");return
			example_ticks+=1
			return
		if drag_step==0:
			var shot=g.get_viewport().get_texture().get_image()
			if shot.save_jpg(root+"cab_%02d.jpg"%scan_step,.96)!=OK:fail("cabinet");return
		if cmd[1]=="key":
			if g.keyboard and g.focus_id==cmd[0]:press_key(KEY_ENTER)
			elif drag_step<35:
				press_key(KEY_TAB)
				drag_step+=1
				return
			else:fail("key "+str(cmd));return
		elif drag_step==0:
			drag_from=g.center_for(cmd[0])
			drag_to=g.center_for(cmd[1])
			if g.at(drag_from)!=cmd[0] or g.at(drag_to)!=cmd[1]:fail("cabinet hit "+str(cmd));return
			press_mouse(drag_from,true)
			drag_step=1
			return
		elif drag_step<=9:
			var event=InputEventMouseMotion.new()
			event.position=drag_from.lerp(drag_to,float(drag_step)/9.)
			event.button_mask=MOUSE_BUTTON_MASK_LEFT
			event.relative=event.position-g.mouse
			g._input(event)
			drag_step+=1
			return
		else:press_mouse(drag_to,false)
		var t=g.s.temp
		if scan_step==15:
			if g.s.mode!="talk" or g.s.dialogue!=g.flow.active().done:fail("wrong follow-up");return
			g.cfg.motion=false
		else:
			var reviewing=scan_step in [8,9,10,11,13,14]
			if g.s.mode!="grid" or t.has("dispatch25")!=reviewing:fail("review phase "+str(scan_step)+" "+str(t));return
			if t.marks[0]!=1 or t.marks[8]!=-1 or scan_step<2 and t.marks.count(1)!=1:fail("sample wrote evidence");return
			if scan_step in [1,10] and t.memo=="":fail("feedback missing");return
			if scan_step==3 and t.marks[4]!=-1:fail("pencil");return
			if scan_step==5 and (t.marks[6]!=1 or t.marks[7]!=1):fail("paint");return
			if scan_step==14 and t.dispatch25!=[5]:fail("selection");return
			if scan_step in [3,6,8,10,14]:
				roundtrip("cabinet_%02d"%scan_step)
				if not active:return
		print("CABINET ",scan_step," ",cmd," OK")
		scan_step+=1
		drag_step=0
		count+=1

	func test_sun():
		var op=SUN_TEST[dawn]
		var board=g.postal.sunlight()
		if g.cut>.001:return
		if dawn==1 and example_ticks<111:
			if example_ticks in [23,77,104]:
				var pic=g.get_viewport().get_texture().get_image()
				if pic.save_jpg(root+"demo_%03d.jpg"%example_ticks,.94)!=OK:fail("demo");return
			example_ticks+=1
			return
		if drag_step==0 or drag_step==6 and dawn in [4,8,15]:
			var image=g.get_viewport().get_texture().get_image()
			if image.save_jpg(root+"sun_%02d_%02d.jpg"%[dawn,drag_step],.94)!=OK:fail("sun");return
		if op[1]=="key":
			if g.keyboard and g.focus_id==op[0]:press_key(KEY_ENTER)
			elif drag_step<42:
				press_key(KEY_TAB)
				drag_step+=1
				return
			else:fail("no focus "+str(op));return
		elif drag_step==0:
			drag_from=g.center_for(op[0])
			drag_to=g.center_for(op[1]) if op[1]!="outside" else Vector2(598,406)
			if g.at(drag_from)!=op[0] or op[1]!="outside" and g.at(drag_to)!=op[1]:fail("sun control "+str(op));return
			press_mouse(drag_from,true)
			drag_step=1
			return
		elif drag_step<=9:
			var shift=InputEventMouseMotion.new()
			shift.position=drag_from.lerp(drag_to,drag_step/9.)
			shift.button_mask=MOUSE_BUTTON_MASK_LEFT
			shift.relative=shift.position-g.mouse
			g._input(shift)
			if drag_step==6 and drag_from!=drag_to and board.held==-1:fail("lost time mark");return
			drag_step+=1
			return
		else:press_mouse(drag_to,false)
		if dawn==19:
			if g.s.mode!="talk" or g.s.dialogue!=g.flow.active().doc.after:fail("bad handback");return
			g.cfg.motion=false
		else:
			var t=g.s.temp
			var expected_stage=0 if dawn<16 else 1 if dawn<18 else 2
			if g.s.mode!="postal" or t.stage!=expected_stage or t.v!=op[2] or board.held!=-1:
				fail("sun mismatch "+str(op)+" got "+str(t));return
			if dawn in [5,7,9,17] and t.feedback=="":fail("missing guidance");return
			if dawn in [4,7,12,15,16,17,18]:
				roundtrip("sun_drag"+str(dawn))
				if not active:return
		print("DAYLIGHT ",dawn," ",op," OK")
		dawn+=1
		count+=1
		drag_step=0

	func test_seams():
		var test=CLOTH_TEST[seam]
		var device=g.postal.loom()
		if seam==1 and example_ticks<84:
			if example_ticks in [15,37,68]:
				var demo=g.get_viewport().get_texture().get_image()
				if demo.save_jpg(root+"sample_%02d.jpg"%example_ticks,.96)!=OK:fail("sample image");return
			example_ticks+=1
			return
		if drag_step==0 or drag_step==6:
			var image=g.get_viewport().get_texture().get_image()
			if image.save_jpg(root+"loom_%02d_%02d.jpg"%[seam,drag_step],.96)!=OK:fail("needle image");return
		if test[1]=="key":
			if g.keyboard and g.focus_id==test[0]:press_key(KEY_ENTER)
			elif drag_step<27:
				press_key(KEY_TAB)
				drag_step+=1
				return
			else:fail("unfocusable "+str(test));return
		elif drag_step==0:
			drag_from=g.center_for(test[0])
			drag_to=g.center_for(test[1]) if test[1]!="outside" else Vector2(934,604)
			if g.at(drag_from)!=test[0]:fail("seam hotspot "+str(test));return
			press_mouse(drag_from,true)
			drag_step=1
			return
		elif drag_step<=11:
			var shift=InputEventMouseMotion.new()
			shift.position=drag_from.lerp(drag_to,smoothstep(.0,11.,float(drag_step)))
			shift.button_mask=MOUSE_BUTTON_MASK_LEFT
			shift.relative=shift.position-g.mouse
			g._input(shift)
			if drag_step==6 and drag_from!=drag_to and device.held==-1:fail("needle drag lost");return
			drag_step+=1
			return
		else:press_mouse(drag_to,false)
		if seam==13:
			if g.s.mode!="talk" or g.s.dialogue!=g.flow.active().doc.after:fail("missing reply");return
			g.cfg.motion=false
		else:
			var t=g.s.temp
			var expected_stage=0 if seam<10 else 1 if seam<12 else 2
			if g.s.mode!="postal" or t.stage!=expected_stage or t.v!=test[2] or device.held!=-1:
				fail("bad pairs "+str(test)+" got "+str(t));return
			if seam in [2,7,11] and t.feedback=="":fail("missing guidance");return
			if seam in [4,7,9,11,12]:
				roundtrip("cloth_drag"+str(seam))
				if not active:return
		print("CLOTH ",seam," ",test," OK")
		seam+=1
		count+=1
		drag_step=0

	func press_key(code):
		var input=InputEventKey.new()
		input.keycode=code
		input.pressed=true
		g._input(input)

	func inspect_rail():
		var sample=ORDER_TRIAL[order_step]
		var well=g.cases.well
		if drag_step in [0,7,12] and (order_step!=1 or example_ticks>=103):
			var image=g.get_viewport().get_texture().get_image()
			if image.is_empty() or image.save_jpg(root+"rail_%02d_%02d.jpg"%[order_step,drag_step],.96)!=OK:fail("rail image");return
		if order_step==1 and example_ticks<103:
			if example_ticks in [20,52,90]:
				var pic=g.get_viewport().get_texture().get_image()
				if pic.save_jpg(root+"demo_%02d.jpg"%example_ticks,.95)!=OK:fail("demo");return
			example_ticks+=1
			return
		if sample[1]=="key":
			if g.keyboard and g.focus_id==sample[0]:press_key(KEY_ENTER)
			elif drag_step<23:
				press_key(KEY_TAB)
				drag_step+=1
				return
			else:fail("key target "+str(sample));return
		elif drag_step==0:
			drag_from=g.center_for(sample[0])
			drag_to=g.center_for(sample[1])
			if sample[1]=="outside":drag_to=Vector2(1495,741)
			if sample[1].begins_with("rail"):
				drag_to=well.mark(int(sample[1].right(1)),6)+Vector2(57.,38.)
			if g.at(drag_from)!=sample[0]:fail("order hit "+str(sample)+" got "+g.at(drag_from));return
			press_mouse(drag_from,true)
			if well.pressed!=sample[0]:fail("order press "+str(sample));return
			drag_step+=1
			return
		elif drag_step<=12:
			var move=InputEventMouseMotion.new()
			move.position=drag_from.lerp(drag_to,smoothstep(.0,12.,float(drag_step)))
			move.button_mask=MOUSE_BUTTON_MASK_LEFT
			move.relative=move.position-g.mouse
			g._input(move)
			if drag_step==10 and drag_from!=drag_to and not well.dragging:fail("order drag");return
			drag_step+=1
			return
		else:press_mouse(drag_to,false)
		if order_step==17:
			if g.s.mode!="talk" or g.s.dialogue!=g.flow.active().done:fail("no testimony");return
			g.cfg.motion=false
		else:
			var t=g.s.temp
			if g.s.mode!="order" or (order_step>=12)!=t.has("proof25") or t.get("proof25",t.slots)!=sample[2]:
				fail("order position "+str(sample)+" got "+str(t.get("proof25",t.slots)));return
			if order_step in [8,14] and t.memo=="":fail("missing explanation");return
			if order_step in [3,8,10,15]:
				roundtrip("rail_"+str(order_step))
				if not active or well.pressed!="" or well.dragging:fail("rail reload");return
		print("RAIL ",order_step," ",sample," OK")
		drag_step=0
		order_step+=1
		count+=1

	func press_mouse(point,pressed):
		var e=InputEventMouseButton.new()
		e.position=point
		e.pressed=pressed
		e.button_index=MOUSE_BUTTON_LEFT
		e.button_mask=MOUSE_BUTTON_MASK_LEFT if pressed else 0
		g._input(e)

	func do_drag():
		var d=g.cases.study
		var pair=REHEARSE[practice]
		if drag_step==0:
			before_drag=g.s.temp.study.turns.size()
			drag_from=g.center_for("study:"+pair[0])
			drag_to=Vector2(43.,155.) if pair[1]=="outside" else g.center_for("study:"+pair[1])
			if g.at(drag_from)!="study:"+pair[0] or (pair[1]!="outside" and g.at(drag_to)!="study:"+pair[1]):
				fail("lost hit "+str(pair)+" / "+str(g.at(drag_from))+" / "+str(g.at(drag_to)))
				return
			press_mouse(drag_from,true)
			if d.desk.pressed!=pair[0]:fail("lost press");return
		elif drag_step<=12:
			var move=InputEventMouseMotion.new()
			move.position=drag_from.lerp(drag_to,smoothstep(.0,12.,float(drag_step)))
			move.relative=move.position-g.mouse
			move.button_mask=MOUSE_BUTTON_MASK_LEFT
			g._input(move)
			if drag_step==10 and drag_from!=drag_to and d.desk.dragged.length()<40.:fail("lost drag");return
		else:
			press_mouse(drag_to,false)
			if pair[0]=="record":
				if d.active() or not g.s.flags.get("022.study_vacancy",false):fail("did not archive");return
			else:
				if not d.active() or d.desk.pressed!="" or g.s.temp.study.turns.size()!=before_drag+(0 if practice==0 else 1):
					fail("lost release "+str(pair));return
				if (practice in [4,8])!=d.state.error:fail("wrong error feedback "+str(pair));return
				if practice==5 and d.state.slots!=[1,2,0]:fail("swap");return
				if practice==6:
					roundtrip("drag_reassigned")
					if not active or not d.state.aligned or d.desk.pressed!="":fail("lost assignment");return
				if practice==10 and not d.state.sent:fail("receipt");return
			count+=1
			print("POINTER ",practice," ",pair," OK")
			practice+=1
			drag_step=0
			if practice==REHEARSE.size():g.cfg.motion=false
			return
		drag_step+=1
	var direct_active=false
	var direct_stage=0
	var direct_timer=0
	var direct_item=""
	var direct_initial=0.
	var direct_done={}
	var blink_skip=0
	const LAMP_TEST=[
		["lock"],["pane",-86],["lock"],["lamp1"],["compare"],["lamp3"],["compare"],
		["lamp2"],["ribbon",0],["earlier","key"],["later"],["ribbon",-68],["compare"],
		["revise"],["keep"],["measure"],["asset0"],["asset1"],["asset2"],["admit"],
		["asset1"],["admit"],["asset0"],["admit"],["asset2"],["admit"],["record"]]
	func touch_frame(name):
		var im=g.get_viewport().get_texture().get_image()
		if im.is_empty() or im.save_jpg(root+name+".jpg",.945)!=OK:fail("missing touch frame")
	func tab_through(id):
		if g.keyboard and g.focus_id==id:return true
		press_key(KEY_TAB)
		return false
	func test_lamps():
		var k=direct_stage
		var m=g.cases.study
		var command=LAMP_TEST[k]
		var id="study:"+command[0]
		if drag_step==0:touch_frame("blink_%02d"%k)
		if command.size()>1 and command[1] is String:
			if not tab_through(id):return
			press_key(KEY_ENTER)
		elif drag_step==0:
			drag_from=g.center_for(id)
			if g.at(drag_from)!=id:fail("bad spot "+id+" got "+g.at(drag_from));return
			drag_to=drag_from
			if command.size()==2:
				drag_to+=Vector2(float(command[1]),120 if command[1]==0 else 0)
			press_mouse(drag_from,true)
			drag_step=1
			return
		elif drag_step<=11 and drag_to!=drag_from:
			var ev=InputEventMouseMotion.new()
			ev.position=drag_from.lerp(drag_to,smoothstep(.0,11.,float(drag_step)))
			ev.relative=ev.position-g.mouse
			ev.button_mask=MOUSE_BUTTON_MASK_LEFT
			g._input(ev)
			if drag_step==8:touch_frame("blink_moving_%02d"%k)
			drag_step+=1
			return
		else:press_mouse(drag_to,false)
		drag_step=0
		if k==LAMP_TEST.size()-1:
			if g.s.mode!="talk" or g.s.dialogue!=g.flow.active().done or not g.s.flags.has("032.study_parallax"):fail("missing navigation warning");return
			direct_active=false
			g.cfg.motion=false
			direct_done["032"]=k+1
		else:
			if not m.active():fail("left study at "+id);return
			var v=m.state
			if v.locked!=(k>=2) or v.paired!=(k>=12) or v.found!=(k>=15):fail("stage after "+str(k));return
			if k==0 and (v.memo.is_empty() or v.locked or v.error):fail("alignment feedback");return
			if k in [4,6,13,14,19] and not v.error:fail("unproven fact "+str(k));return
			if k in [7,8,10] and v.phase!=0 or k==9 and v.phase!=1 or k==11 and v.phase!=2:fail("track drag "+str(k)+" "+str(v));return
			if k in [1,4,9,11,14,20,25]:
				var check=v.duplicate(true)
				roundtrip("beacon_%02d"%k)
				if not active or m.state!=check:fail("lost lamp state");return
			if k==10:g.cfg.motion=false
		print("LAMP ",k," ",command," OK")
		direct_stage+=1
		direct_timer=0
		light_wait=7

	var glass_clock=-1
	var glass_done=false
	var glass_start
	var glass_source
	var glass_point
	func try_glass25():
		if g.cut>.001:return
		var lens=g.stage.lens25()
		if not lens.active() or g.stage.walking or g.stage.puppet.inspection:fail("desk walk or false action");return
		var st=g.stage
		var b=g.flow.active()
		if glass_clock==0:
			g.cfg.motion=true
			glass_start=g.s.temp.seen.duplicate()
			var r=st.bg_rect(g.s.bg)
			glass_point=r.position+r.size*Vector2(b.spots[1].at[0],b.spots[1].at[1])
			glass_source=(glass_point-r.position)/r.size
			if g.at(glass_point)!="spot:"+b.spots[1].id:fail("bad cursor "+str(glass_point)+" "+g.at(glass_point));return
			var ev=InputEventMouseButton.new()
			ev.position=glass_point
			ev.button_index=MOUSE_BUTTON_WHEEL_UP
			ev.pressed=true
			g._input(ev)
		if glass_clock==31:
			var r=st.bg_rect(g.s.bg)
			if lens.level!=1 or lens.mag!=1.5 or (r.position+r.size*glass_source).distance_to(glass_point)>.01:fail("focus drift "+str([r,glass_source,glass_point,lens.mag]));return
			press_mouse(glass_point,true)
		if glass_clock>31 and glass_clock<=45:
			var mv=InputEventMouseMotion.new()
			mv.position=glass_point+Vector2(-231.,-103.)*smoothstep(31.,45.,float(glass_clock))
			mv.relative=mv.position-g.mouse
			mv.button_mask=MOUSE_BUTTON_MASK_LEFT
			g._input(mv)
		if glass_clock==46:press_mouse(shifted25(),false)
		if glass_clock==48:
			if g.s.temp.seen!=glass_start or st.approaching!="" or st.target>=0. or lens.grabbed or lens.dragged:fail("pan collected");return
			var r=st.bg_rect(g.s.bg)
			if (r.position+r.size*glass_source).distance_to(shifted25())>.01:fail("wrong scroll "+str(r));return
			press_key(KEY_R)
		if glass_clock==77:
			if lens.mag!=2.25:fail("R magnification");return
			press_key(KEY_Q)
		if glass_clock==94:
			tap_real("tablezoom25")
		if glass_clock==125:
			if lens.level!=0 or lens.mag!=1.:fail("magnifier reset");return
			g.cfg.motion=false
			press_key(KEY_PAGEUP)
		if glass_clock==128:
			if lens.mag!=1.5 or lens.changing:fail("reduced motion");return
			press_key(KEY_PAGEDOWN)
		if glass_clock in [29,47,76,90,122]:
			var pic=g.get_viewport().get_texture().get_image()
			if not capture_space25(root) or not pic or pic.is_empty() or pic.save_jpg(root+"zoom%03d.jpg"%glass_clock,.96)!=OK:fail("lens photo");return
		if glass_clock>=131:
			if lens.mag!=1. or lens.changing or g.s.temp.seen!=glass_start:fail("desk loop");return
			glass_done=true
			glass_clock=-1
			print("TABLE real wheel, pointer lock, pan, release, R, Q, reset, reduced motion OK")
			roundtrip("desk_after_zoom")
			if active:play_action()
			return
		glass_clock+=1
	func shifted25():
		return glass_point+Vector2(-231.,-103.)

	func tap_real(id):
		var pos=g.center_for(id)
		if g.at(pos)!=id:fail("no real hotspot "+id+" at "+str(pos)+" hit "+g.at(pos));return
		press_mouse(pos,true)
		press_mouse(pos,false)
	func desk_trial():
		direct_timer+=1
		if direct_timer>450:fail("controls timeout "+str([g.s.chapter,direct_stage,direct_item,g.shell.panel,g.s.mode,g.s.temp.get("pending")]));return
		if g.cut>.001:return
		if light_wait>0:
			light_wait-=1
			return
		if g.s.mode=="study":
			test_lamps()
			return
		var s=g.s
		var st=g.stage
		var b=g.flow.active()
		var remote=b.get("linkup25",false)
		var key=s.chapter
		if b.has("ward_guest25"):key+="_"+b.bedtray25.art
		var i=direct_stage
		var got=s.temp.seen.size()
		if not remote and not is_equal_approx(direct_initial,s.stage_x):fail("patient moved");return
		if remote and st.walking:fail("feet on video feed");return
		if i==0:
			roundtrip("desk_"+key+"_"+str(got))
			var total=b.spots.size()
			direct_item=b.spots[0 if got==total else (got+1)%total].id
			press_key(KEY_Q)
			if st.beam<.99:fail("no sweep");return
		elif i==1:
			touch_frame("desk_"+key+"_"+str(got))
			if got==b.spots.size():
				if not st.ready_to_exit():fail("failed to collect");return
				tap_real("spot:"+direct_item)
			elif remote:
				tap_real("spot:"+direct_item)
			elif got==0:
				press_key(KEY_A)
			elif got==1:
				if not tab_through("spot:"+direct_item):return
				if st.cot().next_id(b)!=direct_item:fail("wrong tab choice");return
				press_key(KEY_ENTER)
			else:tap_real("spot:"+direct_item)
		elif i==2:
			if got==b.spots.size() and s.mode=="field" and st.ready_to_exit() and g.shell.panel=="notes":
				if g.shell.note_id!=direct_item:fail("wrong revisit");return
				touch_frame("revisit_"+key)
				press_key(KEY_ESCAPE)
				direct_stage=4
				light_wait=11
				return
			if remote:
				if st.target>=0:return
			elif s.mode=="field" and got==0:
				if st.cot().next_id(b)!=b.spots.back().id:fail("wrong left");return
				press_key(KEY_D)
				direct_stage=5
				light_wait=3
				return
		elif i==3:
			if s.mode=="field" and st.target>=0:return
			if s.mode=="field" and g.shell.panel=="notes":
				direct_stage=2
				return
			if s.mode not in ["talk","bench"] or s.temp.get("pending","")!=direct_item:fail("lost selection "+str([s.mode,s.temp.get("pending",""),direct_item,g.shell.panel]));return
			if remote and absf(s.stage_x-st.spot_from_id(direct_item).at[0])>.0001:fail("lost camera target");return
			print("DESK ",key," ",direct_item," ",s.mode," OK")
			direct_done[key]=direct_done.get(key,0)+1
			direct_active=false
			g.cfg.motion=false
			return
		elif i==4:
			if g.shell.panel!="":fail("revisit overlay");return
			if not remote and st.cot().next_id(b)!="":fail("E stuck on read item");return
			var before=s.beat
			press_key(KEY_E)
			if g.s.mode=="field" and g.s.beat==before:fail("failed to leave");return
			print("DESK EXIT ",key," OK")
			direct_done[key]+=1
			direct_active=false
			g.cfg.motion=false
			return
		elif i==5:
			if st.cot().next_id(b)!=b.spots[0].id:fail("wrong right");return
			var button=InputEventJoypadButton.new()
			button.button_index=JOY_BUTTON_DPAD_RIGHT
			button.pressed=true
			g._input(button)
			if st.cot().next_id(b)!=direct_item:fail("pad drift");return
			direct_stage=6
			light_wait=4
			return
		elif i==6:
			press_key(KEY_E)
			direct_stage=3
			light_wait=9
			return
		direct_stage+=1
		light_wait=9

	var trip_trial=[]
	var trip_index=0
	var trip_seen=[]
	var trip_leg=0
	var trip_clock=0
	var trip_old=0
	var trip_place=""
	var trip_stage=0

	func begin_trip():
		var b=g.flow.active()
		var d=b.dispatch25
		trip_place=g.s.chapter
		var stamps=g.transit.desk.marks
		if stamps.size()!=b.edges.size():fail("map not drawn");return
		for a in stamps.size():
			for i in a:
				if stamps[i][0].distance_to(stamps[a][0])<43.:
					fail("overlap on "+trip_place+" "+str([stamps[i],stamps[a]]));return
			for p in g.transit.desk.at:
				if stamps[a][0].distance_to(p)<68.:
					fail("obscured by landmark "+trip_place);return
		trip_seen.append(trip_place)
		var all_paths=g.transit.solve(b,0,100,[0])
		var ok=g.transit.solve(b,0,int(b.limit),[0])[0]
		var late=all_paths.filter(func(p):return p!=ok)[0]
		trip_trial=[]
		trip_old=g.s.director.errors
		trip_index=0
		trip_clock=3
		trip_stage=0
		trip_leg=0
		g.cfg.motion=not "--still" in args
		var bad=""
		for id in d.docs:
			if id not in d.need:bad=id
		var route=[0]
		trip_trial.append(["trip_lesson",route])
		trip_trial.append(["trip_step:1",route])
		trip_trial.append(["trip_step:2",route])
		trip_trial.append([KEY_ESCAPE,route])
		trip_trial.append([[0,ok[1],-1],route])
		if g.s.vol==8:trip_trial.append(["loc:1",route,"memo"])
		trip_trial.append(["loc:"+str(b.nodes.size()-1),route,"memo"])
		trip_trial.append([late,late,"save"])
		trip_trial.append(["submit",late,"wrong"])
		trip_trial.append(["trip_keep",route,"save"])
		trip_trial.append(["loc:"+str(ok[1]),ok.slice(0,2)])
		trip_trial.append(["pathundo",route])
		trip_trial.append([ok,ok,"save"])
		trip_trial.append(["trip_swap",late])
		trip_trial.append(["trip_swap",ok])
		trip_trial.append(["submit",ok,"memo"])
		if d.need.size()==2:
			trip_trial.append(["trip_view:"+str(d.docs.find(d.need[1])),ok])
			trip_trial.append(["trip_cite",ok,"save"])
		trip_trial.append(["trip_view:"+str(d.docs.find(bad)),ok])
		trip_trial.append(["trip_cite",ok])
		trip_trial.append(["submit",ok,"wrong"])
		trip_trial.append(["trip_cite",ok])
		trip_trial.append(["trip_view:"+str(d.docs.find(d.need[0])),ok])
		trip_trial.append(["trip_cite",ok,"save"])
		trip_trial.append(["submit",ok,"end"])

	func snap_trip():
		var im=g.get_viewport().get_texture().get_image()
		if im.save_jpg(root+"map_%s_%02d_%d.jpg"%[trip_place,trip_index,trip_stage],.94)!=OK:fail("map capture error")

	func drive_trip():
		if trip_clock>0:
			trip_clock-=1
			return
		var op=trip_trial[trip_index]
		var cmd=op[0]
		if trip_stage==0:snap_trip()
		if cmd is int:press_key(cmd)
		elif cmd is String:
			var pos=g.center_for(cmd)
			if g.at(pos)!=cmd:fail("missing "+cmd+" on "+g.at(pos));return
			press_mouse(pos,true)
			press_mouse(pos,false)
		elif trip_stage==0:
			trip_leg=0
			drag_from=g.center_for("loc:0")
			if g.at(drag_from)!="loc:0":fail("start hit");return
			press_mouse(drag_from,true)
			trip_stage=1
			return
		else:
			var stop=cmd[trip_leg+1]
			drag_to=Vector2(31,728) if stop<0 else g.center_for("loc:"+str(stop))
			if trip_stage<=10:
				var evt=InputEventMouseMotion.new()
				evt.position=drag_from.lerp(drag_to,trip_stage*.1)
				evt.relative=evt.position-g.mouse
				evt.button_mask=MOUSE_BUTTON_MASK_LEFT
				g._input(evt)
				if trip_leg==1 and trip_stage==7:snap_trip()
				trip_stage+=1
				return
			if trip_leg<cmd.size()-2:
				trip_stage=1
				trip_leg+=1
				drag_from=drag_to
				return
			press_mouse(drag_to,false)
			trip_stage=0
		if op.size()==3 and op[2]=="end":
			if g.s.mode!="talk" or g.s.dialogue!=g.flow.active().done or g.s.director.errors!=trip_old+2:
				fail("dispatch did not finish");return
			g.cfg.motion=false
			print("MAP INPUT ",trip_place," ",trip_trial.size()," OK")
			trip_trial=[]
			return
		if g.s.mode!="path" or g.s.temp.route!=op[1] or not g.transit.desk.valid(g.s,g.flow.active()):
			fail("route drift "+str([trip_place,trip_index,op,g.s.temp]));return
		if g.transit.desk.lesson!=(trip_index<3):fail("demo touched map");return
		if op.size()==3 and op[2]=="save":
			roundtrip("dispatch_"+trip_place+"_"+str(trip_index))
			if not active:return
		if op.size()==3 and op[2] in ["memo","wrong"] and g.s.temp.memo=="":fail("missed feedback "+str(op));return
		trip_index+=1
		trip_clock=6

	func install(game,argv):
		setup(game,argv)
		for arg in args:
			if arg.begins_with("--lens="):job_id=arg.get_slice("=",1)
			if arg.begins_with("--pick="):only=arg.get_slice("=",1).split(",")
			if arg.begins_with("--alternate"):target_route=4
			if arg=="--second-branch":target_route=1
			if arg=="--third-branch":target_route=2
			if arg.begins_with("--portrait="):restrict_to=arg.get_slice("=",1)
			if arg.begins_with("--shots="):shots=Array(arg.get_slice("=",1).split(","))
			if arg=="--lens-all":keyframe=true
			if arg.begins_with("--target-route="):target_route=clampi(int(arg.get_slice("=",1)),0,7)
			if arg.begins_with("--only-mail="):post=arg.get_slice("=",1)
		var out=OS.get_environment("ST_REPLAY_ROOT").replace("\\","/").simplify_path()
		# Only the project's isolated QA folder. Recheck space after loading scenes.
		var intended=ProjectSettings.globalize_path("res://../qa/frames").replace("\\","/").simplify_path()
		if out.to_lower()!=intended.to_lower() or not capture_space25(out) or not job_id.is_valid_identifier() or not g.files.root.begins_with("user://quality/verify/"):
			active=false
			g.shutdown(2)
			return
		root=out+"/"+job_id+"/"
		if DirAccess.dir_exists_absolute(root) or DirAccess.make_dir_recursive_absolute(root)!=OK:
			active=false
			push_error("Use a new destination for each take")
			g.shutdown(2)
			return
		g.stage.face_trace25=[]
		index=FileAccess.open(root+"frames.jsonl",FileAccess.WRITE)
		if not index:
			active=false
			g.shutdown(2)
			return
		qa_start=Time.get_ticks_msec()
		run=target_route-1
		begin_run()

	var writ_step=-1
	var writ_clock=0
	var writ_wait=0
	var writ_key=""
	var writ_correct=[]
	var writ_done=[]
	var wall_step=0
	func writ_start():
		wall_step=0
		var b=g.flow.active()
		writ_key=g.s.chapter+"_"+str(g.s.beat)
		writ_correct=[]
		for i in g.s.temp.slots.size():
			writ_correct.append(i if b.type=="match" else int(b.items[i][1]))
		writ_step=0
		writ_clock=0
		writ_wait=0
	func writ_test():
		writ_clock+=1
		if writ_clock>940:fail("writ timeout "+str([writ_key,writ_step,g.focus_id,g.hover,g.shell.panel]));return
		if g.cut>.001:return
		if writ_wait>0:writ_wait-=1;return
		var b=g.flow.active()
		var t=g.s.temp
		var w=g.cases.writ
		var first="left:" if b.type=="match" else "item:"
		var link="right:" if b.type=="match" else "group:"
		var k=writ_step
		var total=writ_correct.size()
		if k==0:
			if b.has("writ25") and not t.has("original25"):fail("missing collected source "+writ_key);return
			tap_real("writ:demo")
			writ_wait=14
		elif k==1:
			if w.demo<.0 or not t.slots.has(-1):fail("example not running");return
			touch_frame("demo_"+writ_key)
			tap_real("writ:close")
		elif k==2:
			if w.demo>=.0:fail("example stuck");return
			if not w.records(b).is_empty():tap_real("writ:review" if b.has("teachers25") else "writ:glass")
			else:tap_real("log")
		elif k==3:
			if not w.records(b).is_empty():
				if not w.probe:fail("missing source");return
				touch_frame("read_"+writ_key)
				tap_real("writ:prev")
				roundtrip("open_page_"+writ_key)
			else:
				if g.shell.panel!="log":fail("reader log not open");return
				g.shell.back()
		elif k==4:
			if not w.records(b).is_empty():
				if not w.probe or w.cursor!=w.records(b).size()-1:fail("previous source");return
				var broken=g.s.duplicate(true)
				broken.temp.reader25.id="nonexistent25"
				if w.valid(broken,b):fail("foreign reading accepted");return
				tap_real("writ:review")
			elif g.shell.panel!="":fail("log stayed open");return
		elif k==5:
			drag_from=g.center_for(first+"0")
			drag_to=g.center_for(link+str(writ_correct[0]))
			if g.at(drag_from)!=first+"0" or g.at(drag_to)!=link+str(writ_correct[0]):fail("no writ grip");return
			press_mouse(drag_from,true)
		elif k<14:
			var move=InputEventMouseMotion.new()
			move.position=drag_from.lerp(drag_to,smoothstep(5.,13.,float(k)))
			move.relative=move.position-g.mouse
			move.button_mask=MOUSE_BUTTON_MASK_LEFT
			g._input(move)
			if k==11:touch_frame("drag_"+writ_key)
		elif k==14:press_mouse(drag_to,false)
		elif k==15:
			if t.slots[0]!=writ_correct[0]:fail("unregistered drag");return
			roundtrip("undo_after_reload_"+writ_key)
			if not g.s.temp.has("undo25"):fail("lost undo");return
			var broken=g.s.duplicate(true)
			broken.temp.undo25.slots[0]=900
			if w.valid(broken,b):fail("bad undo accepted");return
			writ_wait=2
		elif k==16:
			tap_real("writ:undo")
		elif k==17:
			if t.slots[0]!=-1:fail("undo");return
			if not tab_through(first+"0"):return
			press_key(KEY_ENTER)
		elif k==18:
			if t.selected!=0:fail("keyboard lost");return
			tap_real(link+str((writ_correct[0]+1)%(total if b.type=="match" else b.groups.size())))
		elif k==19:
			if t.slots[0] in [-1,writ_correct[0]]:fail("lost intentional error");return
			roundtrip("incomplete_"+writ_key)
		elif k==20:
			tap_real("clear")
		elif k==21 and b.has("prints25") and wall_step<6:
			match wall_step:
				0:
					touch_frame("prints_front")
					tap_real("writ:flip2")
				1:
					if t.get("backs25")!=4:fail("wrong print");return
					tap_real("writ:flip0")
				2:
					if t.backs25!=5:fail("print pair");return
					roundtrip("plates_turned")
					writ_wait=2
				3:
					if t.backs25!=5:fail("photos not restored");return
					var invalid=g.s.duplicate(true)
					invalid.temp.backs25=8
					if w.valid(invalid,b):fail("phantom print");return
					touch_frame("prints_compare")
					if not tab_through("writ:flip1"):return
					press_key(KEY_ENTER)
					writ_wait=21
				4:
					if t.backs25!=7:fail("keyboard flip");return
					touch_frame("prints_match")
					tap_real("writ:flip2")
				5:
					if t.backs25!=3:fail("flip back");return
					print("PRINTS fronts, backs, keyboard and recover OK")
			wall_step+=1
			return
		elif k==21 and b.has("teachers25") and wall_step<9:
			if wall_step>=6:
				match wall_step:
					6:tap_real("clear")
					7:
						if t.watch25!=[-1,-1,0]:fail("reset before answers");return
						tap_real("writ:undo")
					8:
						if t.watch25!=[2,0,1]:fail("reset restore");return
						print("SCHOOL reset empty ledger OK")
				wall_step+=1
				return
			match wall_step:
				0:tap_real("writ:post2")
				1:
					if t.watch25!=[2,-1,1]:fail("deep door");return
					tap_real("writ:post0")
				2:
					roundtrip("both_teachers")
					if g.s.temp.watch25!=[2,0,1]:fail("teachers lost");return
					writ_wait=2
				3:
					tap_real("writ:view0")
				4:
					if t.watch25!=[2,0,0]:fail("person not selected");return
					touch_frame("school_before_undo")
					tap_real("writ:undo")
				5:
					if t.watch25!=[2,-1,1]:fail("undo teacher");return
					tap_real("writ:post0")
			wall_step+=1
			return
		elif k<21+total*2:
			var index=floori((k-21)/2.)
			var answer=int(writ_correct[index])
			if b.type=="match" and index<2:answer=1-index
			if b.type=="sort" and index==0:answer=(answer+1)%b.groups.size()
			if k%2==1:tap_real(first+str(index))
			else:tap_real(link+str(answer))
		else:
			var n=k-21-total*2
			if b.has("teachers25") and n==1 and wall_step<13:
				match wall_step-3:
					6:
						if "深门" not in t.memo or t.slots.has(-1):fail("occlusion lost");return
						touch_frame("school_blocked")
						tap_real("writ:view0")
					7:
						if not tab_through("writ:post1"):return
						press_key(KEY_ENTER)
					8:
						if t.watch25!=[1,0,0]:fail("key station");return
						roundtrip("view_restored")
						writ_wait=2
					9:
						touch_frame("school_correct")
						tap_real("submit")
						print("SCHOOL direct mouse keyboard restore undo and wall OK")
				wall_step+=1
				return
			if b.has("strontium25") and n>=6 and n<=12:
				match n:
					6:
						if t.memo=="" or g.s.mode!="sort" or t.slots!=writ_correct:fail("missing measurements accepted");return
						tap_real("writ:sr0")
					7:tap_real("submit")
					8:
						if "甲" not in t.memo or t.slots!=writ_correct:fail("interval conflict lost");return
						touch_frame("water_conflict")
						tap_real("writ:undo")
					9:
						if t.get("water25",-1)!=0:fail("water undo");return
						tap_real("writ:sr1")
						roundtrip("water_selected")
					10:
						if t.water25!=2:fail("water interval lost");return
						var broken=g.s.duplicate(true)
						broken.temp.water25=16
						if w.valid(broken,b):fail("bad selection accepted");return
						if not tab_through("writ:sr3"):return
						press_key(KEY_ENTER)
					11:
						if t.water25!=10:fail("water keyboard selection");return
						touch_frame("water_result")
					12:tap_real("submit")
				writ_step+=1
				return
			match n:
				0:
					if t.slots.has(-1):fail("missing result "+str(t.slots));return
					touch_frame("filled_"+writ_key)
					tap_real("submit")
				1:
					if not w.active() or t.slots[0]!=-1 or t.slots.back()!=writ_correct.back():fail("bad partial rollback");return
					touch_frame("wrong_"+writ_key)
					tap_real(first+"0")
				2:tap_real(link+str(writ_correct[0]))
				3:
					if b.type=="match":tap_real(first+"1")
				4:
					if b.type=="match":tap_real(link+"1")
				5:
					if t.slots!=writ_correct:fail("lost corrections");return
					tap_real("submit")
					if not b.has("writ25") and not b.has("strontium25"):writ_step+=7
				6:
					if not t.original25.audit or not w.probe:fail("no audit");return
					tap_real("writ:file"+str((b.writ25.all.find(b.writ25.answer)+1)%b.writ25.all.size()))
				7:tap_real("writ:pin")
				8:
					roundtrip("earmark_"+writ_key)
				9:
					if not w.probe or not t.original25.audit:fail("lost audit");return
					touch_frame("pinned_"+writ_key)
					tap_real("submit")
				10:
					if t.original25.key!="" or t.slots!=writ_correct:fail("bad audit");return
					touch_frame("misread_"+writ_key)
					tap_real("writ:file"+str(b.writ25.all.find(b.writ25.answer)))
				11:tap_real("writ:pin")
				12:tap_real("submit")
				13:
					if g.s.mode!="talk":fail("desk failed to exit");return
					print("HAND CHECK ",writ_key," inputs=",writ_step," restored and confirmed")
					writ_done.append(writ_key)
					g.cfg.motion=false
					writ_step=-1
					return
		writ_step+=1
	func take(s):
		if not only.is_empty() and not s.chapter in only:return false
		if "--observe-faces" in args:
			g.cfg.instant=false
			g.cfg.speed=22
		if "--relief-only" in args and s.chapter=="083" and not g.flow.active().has("relief25") and not g.flow.active().get("filing83",false):return false
		if "--grey-only" in args and s.chapter=="082" and int(g.flow.active().get("dark25",-1)) not in [7,8]:return false
		if "--grey-only" in args and s.chapter=="086" and not g.flow.active().has("blue25"):return false
		if "--seam-only" in args and g.flow.active().get("blue25","") not in ["a0","a1","a00","a01","a10","a11"]:return false
		if "--door-film" in args and s.chapter=="057":
			g.cfg.instant=not (int(g.flow.active().get("shore25",-1)) in [7,8])
			g.cfg.speed=22
		if "--request25" in args:
			var page=g.flow.active()
			if s.chapter=="035":
				if s.mode=="talk" and page.get("mending25",-1)==8 and s.line==0:
					var branch=s.flags["035.request"]
					if s.dialogue!=page.options[branch].lines:fail("request does not match selection");return false
					requests_seen.append(branch)
					print("REQUEST CHOICE ",branch," ",s.quote)
			elif s.chapter=="037":
				if page.get("id","")!="035.request" or s.mode!="talk":return false
				var branch=s.flags["035.request"]
				if requests_seen!=[branch] or s.dialogue!=page.branches[branch]:
					fail("request continuity");return false
				print("REQUEST RESPONSE ",branch," ",s.quote)
				if s.line==1:requests_seen.append("complete")
			else:return false
		if "--cot-scene" in args and s.chapter=="035" and (s.mode!="talk" or not g.flow.active().has("mending25")):return false
		if "--writ-input" in args or "--writ" in args:
			if not g.cases.writ.active():return false
			if "--with-sources" in args and not g.flow.active().has("writ25"):return false
		if s.mode=="field" and g.flow.active().has("walker25"):
			var walk_id=g.flow.active().walker25
			if g.stage.puppet.costume()!={"x":"xrig25","j":"jrig"}[walk_id]:
				fail("wrong controlled actor at "+s.chapter+" / "+s.loc+" expected "+walk_id)
				return false
		if "--ward-input" in args:
			var b=g.flow.active()
			if s.mode=="field" and b.get("walker25","")=="j" and g.stage.puppet.costume()!="jrig":
				fail("patient used at "+s.chapter)
				return false
			if not ((s.mode=="field" and (b.has("bedtray25") or b.get("linkup25",false))) or (s.mode=="study" and g.cases.study.key=="parallax")):return false
		if "--map-input" in args and s.mode!="path":return false
		if s.mode in ["slate","finish"]:return false
		if not shots.is_empty() and (s.mode!="talk" or not s.shot in shots):return false
		if "--only-survey" in args and (s.mode!="grid" or not g.flow.active().has("act25")):return false
		if "--only-forks" in args and not (g.flow.active().has("fork") or g.flow.active().has("reunion") or g.flow.active().get("group","")=="fork"):return false
		if post!="":
			var a=g.flow.active()
			if a.get("mail",a.get("letter",""))!=post and not a.get("key","").begins_with(post+"_"):return false
		if "--reunions" in args:
			if s.mode!="talk" or s.key!="reunion":return false
			if not g.stage.channels:g.stage.channels=preload("res://world/channels.gd").new(g)
			var a=g.stage.channels.reunion_source(g.flow.active(),s)
			if a.is_empty() or a.entries.is_empty():
				fail("wrong archived response "+s.chapter+" "+str(a))
				return false
			if s.line==0:print("RETURN ",a.case," ",a.code," ",a.title," ",a.pic," ",a.site)
		if "--callbacks" in args:
			if s.mode!="talk" or s.key!="callback":return false
			var b=g.flow.active()
			if not g.stage.channels:g.stage.channels=preload("res://world/channels.gd").new(g)
			var source=g.stage.channels.follow_up_source(b,s)
			if source.is_empty() or source.index!=target_route or source.chapter!=g.routes.prior(s.chapter):
				fail("wrong callback "+s.chapter+" "+str(source))
				return false
			if s.line==0:print("FOLLOW ",source.chapter," ",source.title," ",source.pic," ",source.site)
		if "--only-ray" in args and not g.cases.flight.active():return false
		if "--only-trees" in args and not g.flow.active().get("linkup25",false):return false
		if "--only-remote" in args and not (g.flow.active().has("channel") or g.flow.active().get("linkup25",false)):return false
		if "--only-dials" in args and s.mode!="dial":return false
		if "--only-order" in args and s.mode!="order":return false
		var token=s.chapter+"_"+str(s.beat)+"_"+s.mode
		if s.mode=="talk":
			if restrict_to!="" and s.who!=restrict_to:return false
			if "--every-line" in args or not shots.is_empty():token+="_"+str(s.line)+"_"+s.quote
			elif g.flow.active().has("channel"):token+="_channel"+str(s.line)
			elif s.shot!="":token+="_"+s.shot+("_"+str(s.line) if keyframe else "")
			elif s.who in ["s","n"]:
				if not keyframe and s.line>0:return false
				token+="_"+s.bg
			elif keyframe:token+="_"+s.who+"_"+s.mood+"_"+s.other
			else:token=s.chapter+"_"+s.who+"_"+s.mood+"_"+s.bg+"_"+s.other
		elif restrict_to!="":return false
		elif s.mode=="link" and ("--visit-film" in args or "--dye-film" in args or "--pier-film" in args) and g.flow.active().has("pairglass25"):
			token+="_"+str(visit_steps)+"_"+str(visit_restores.size())+"_"+str(s.temp.get("lacing",{}))
		elif s.mode=="sort" and g.flow.active().has("teachers25"):token+="_"+str(s.temp.get("watch25",[]))+str(s.temp.slots)+str(s.temp.memo)
		elif s.mode=="grid" and g.flow.active().has("act25"):token+="_"+str(s.temp.get("dispatch25","scan"))
		elif s.mode=="postal":token+="_"+str(int(s.temp.stage))+"_"+str(s.temp.failed)
		elif s.mode=="study" and "--study-steps" in args:token+="_"+g.cases.study.serial()
		elif s.mode=="field" and ("--field-steps" in args or "--ward-input" in args):token+="_"+str(s.temp.seen)
		elif s.mode=="order":token+="_"+str(s.temp.slots)+"_"+str(s.temp.get("proof25",""))
		elif g.cases.minutes.active():token+="_draft_%d_%d_%d_%d"%[s.temp.minutes.marks.count(-1),s.temp.selected,s.temp.minutes.open,int(s.temp.minutes.ready)]
		elif g.cases.berth.active():token+=str(s.temp.berth25)
		elif g.cases.sky.active():token+=str(s.temp.optical25)
		elif s.mode=="dial" and g.cases.cash.active():token+="_"+str(s.temp.cash25)
		elif s.mode=="dial":token+="_"+str(s.temp.slots.size())+"_"+str(s.temp.selected)
		elif s.mode=="device":token+="_"+str(s.temp.get("stage",0))+"_"+str(s.temp.get("films",""))
		if seen.has(token):return false
		seen[token]=true
		shot_no+=1
		timing=[]
		if s.chapter=="065" and s.mode=="talk" and g.flow.active().get("dock25",-1)==3 and s.line==4:timing=[.36,1.21,1.37,2.81,3.17]
		if "--observe-faces" in args and s.mode=="talk":
			var pm=g.stage.portrait_info(s.who,s.mood)
			var follow=s.key in ["callback","reunion"]
			if follow and s.who not in ["n","s","b","j"]:
				var relay=preload("res://world/channels.gd").new(g)
				var mail=relay.follow_up_source(g.flow.active(),s) if s.key=="callback" else relay.reunion_source(g.flow.active(),s)
				if mail.is_empty() or not g.has_tex(mail.pic):
					fail("reply with no scene provenance "+s.chapter+" / "+s.who)
					return false
				print("FOLLOW UP ",s.who," ",mail.pic," ",mail.site)
			if not follow and not pm.is_empty() and (g.stage.acting.regions.get(pm[0],[]).size()==8 or pm[0] in ["orbitalcrew25","chartcrew25","ringcrew25","mailcrew25","courtcrew25","portward25","portlast25","portpastry25","dockhands25","watchcrew25","sunward25","wharfmed25","dockcivic25","darkneighbors25","prosthesis25","civics25","dyecourt25","southsteps25","southmeal25","tugclaim25","civilwatch25","freightshift25","correction25","oldtenants25","bookfamily25","weircrew25","eastnight25","nightclass25","workshoplast25","regworkers25","shiftclear25","morninghall25"]) and g.flow.visible<s.quote.length() and s.quote.length()>=14:
				var tag=pm[0]+str(g.stage.acting.cell_index(pm[0],pm[1],g.tex(pm[0])))
				if s.chapter=="076" and s.who in ["孙伯","寇琳"] and (g.flow.active().get("dark25",-1)==0 and s.line in [1,3] or g.flow.active().get("dark25",-1)==1 and g.stage.dock().file_at(s,g.flow.active()).get("id","")=="queue"):
					tag="oldsun25_"+s.who
				if g.flow.active().has("liner25") and g.flow.active().dark25==0 and s.who in ["柳舫","骆麦冬"]:
					tag="liners25_"+s.who
				if s.chapter=="077" and int(g.flow.active().get("dark25",-1)) in [0,13] and s.who=="阿湛":tag="stepboy25_"+s.who
				if s.chapter=="087" and g.flow.active().get("hall25",-1)==15 and s.who=="阿湛":tag="starboy25_阿湛"
				if s.chapter=="090" and g.flow.active().get("lab25",-1)==7 and s.who in ["运纸员胡尾","胡尾","x"]:tag="keyservice25_"+s.who
				if not cel_complete.has(tag):
					cel_frames=0
					cel_held={}
					cel_kinds={}
					cel_sample=tag
			if s.chapter=="087" and not follow and g.flow.active().get("hall25",-1)==15:
				if s.line in [4,5] and "--observe-faces" in args:
					cel_frames=0
					cel_held={}
					cel_kinds={}
					cel_sample="twoways25_"+s.who
				if s.line==6:timing=[.08,.38,.97,1.41,2.89]
			if s.chapter=="083" and not follow and int(g.flow.active().get("desk83",-1))==9 and int(s.line)>=5:timing=[.08,.22,.35,.57,.81,1.2,2.57]
			if s.chapter=="085" and not follow and (g.flow.active().get("bag25","")=="01" and g.flow.active().get("dark25",-1)==3 and s.line==3 or g.flow.active().get("pier25",-1)==12 and s.line==8):timing=[.11,.315,.59,.923,2.33]
			if s.chapter=="086" and not follow and [int(g.flow.active().get("dark25",-1)),int(s.line)] in [[0,0],[2,0],[3,3],[5,2],[6,7],[11,6],[14,1],[14,3]]:timing=[.12,.63,1.67,2.67]
			if s.chapter=="084" and not follow and [int(g.flow.active().get("dark25",-1)),int(s.line)] in [[4,0],[5,3],[6,0],[10,1],[10,4],[12,3]]:timing=[.09,.437,.969,1.61,2.89]
			if s.chapter=="082" and not follow and [int(g.flow.active().get("dark25",-1)),int(s.line)] in [[2,7],[9,3],[10,3],[12,4]]:timing=[.09,.354,.726,1.26,2.275]
			if s.chapter=="081" and not follow and [int(g.flow.active().get("dark25",-1)),int(s.line)] in [[0,8],[1,0],[16,3]]:timing=[.2,.75,1.39,1.97]
			if s.chapter=="080" and not follow and [int(g.flow.active().get("dark25",-1)),int(s.line)] in [[3,0],[11,5],[13,5]]:timing=[.19,.69,1.28,2.19]
			if s.chapter=="079" and not follow and int(g.flow.active().get("dark25",-1))==6 and s.line==0:timing=[.10,.35,.74,1.11,1.6]
			if s.chapter=="077" and not follow and [int(g.flow.active().get("dark25",-1)),int(s.line)] in [[0,0],[0,2],[1,0],[9,1],[13,0],[13,7]]:timing=[.19,.57,1.06,1.61,2.18]
			if s.chapter=="076" and not follow and g.flow.active().has("dark25"):
				var detail=[int(g.flow.active().dark25),int(s.line)]
				if detail in [[0,0],[0,2],[2,4],[3,4],[8,0],[10,2],[12,0],[16,4]]:timing=[.18,.68,1.21,2.01]
			if s.chapter=="075" and not follow and [int(g.flow.active().get("dark25",-1)),int(s.line)] in [[3,8],[10,2],[13,3],[13,5],[13,7],[16,8],[17,5]]:timing=[.25,.47,.95,1.24,2.21]
			if s.chapter=="074" and not follow and not g.flow.active().has("pastry25"):
				var wh=[int(g.flow.active().get("dock25",-1)),int(s.line)]
				if wh in [[13,0],[13,9],[14,0],[14,3]]:timing=[.18,.65,1.11,1.68,2.49]
				if wh in [[13,1],[13,2],[14,2]]:timing=[.13,.26,.39,1.84,2.56]
			if s.chapter=="073" and g.flow.active().get("dock25",-1)==0 and s.line==0:timing=[.18,.57,.91,1.5]
			if s.chapter=="068" and g.flow.active().get("dock25",-1)==10 and s.line==4:timing=[.22,.51,.92]
		if "--observe-faces" in args and s.mode=="talk" and s.chapter=="069":
			if g.flow.active().get("dock25",-1)==5 and s.line==5:timing=[.25,1.1,1.98]
			if g.flow.active().get("dock25",-1)==2 and s.who=="n":timing=[.29,1.26,2.03]
		if "--observe-faces" in args and s.mode=="talk" and s.chapter=="072":
			if [int(g.flow.active().get("dock25",-1)),int(s.line)] in [[13,0],[13,3],[5,4]]:timing=[.17,.56,1.42]
		if "--observe-faces" in args and s.mode=="talk" and s.chapter=="071":
			var at_71=[int(g.flow.active().get("dock25",-1)),int(s.line)]
			if at_71==[3,0] and g.flow.active().get("petition25",-1)==2:timing=[.21,.54,.62,.81,1.09,1.65]
			if at_71 in [[0,6],[5,2],[9,5],[15,5]]:timing=[.14,.48,.9,1.26,1.65]
		if "--observe-faces" in args and s.mode=="talk" and s.chapter=="070" and s.who=="n":
			if int(g.flow.active().get("dock25",-1)) in [3,4,8] and int(s.line) in [0,4,5]:timing=[.13,.81,1.55]
		timed_index=0
		if "--rising-film" in args and s.chapter=="001" and s.mode=="talk":
			if s.key=="wake" and s.line==3:timing=[.12,.24,.4,.61,.94,1.08,1.32,1.68]
			if s.key=="room_entry":
				if s.line==0:timing=[.12,.25,.34,.51,.79]
				if s.line==1:timing=[.42,.65,.82,1.19]
				if s.line==3:timing=[.04,.15,.31,.64,.92,1.04,1.2,1.47]
		if "--canal-film" in args and g.flow.active().has("canal25") and s.mode=="talk" and s.line==0:
			if g.flow.active().canal25.begins_with("bus") and g.flow.active().shore25==3:timing=[.16,.69,1.19,1.68,2.2]
			if s.temp.get("pending","") in ["v5machine","v5tag","v5tap","v5time"]:timing=[.28,1.15]
		if "--canal-film" in args and g.flow.active().get("canal25","")=="a00" and s.mode=="talk" and g.flow.active().shore25==3 and s.line==2:
			timing=[.11,.53,.94]
		if "--door-film" in args and s.chapter=="057" and s.mode=="talk" and g.flow.active().get("shore25",-1)==7:
			if s.line==3:timing=[.09,.32,.55,.87,1.26]
			if s.line in [5,8,12]:timing=[.12,.32,.55,1.69]
			if s.line==10:timing=[.09,.25,.52,1.79]
		if "--visit-film" in args and s.chapter=="059" and s.mode=="talk":
			if g.flow.active().get("shore25",-1)==11 and s.line==5:timing=[.17,.46,.91]
			if g.flow.active().get("invite25",false) and s.line==0:timing=[.27,.73,.97]
		if "--relay-film" in args and s.chapter=="061" and s.mode=="talk":
			var relay=g.flow.active().get("shore25",-1)
			if relay==4 and s.line==7:timing=[.16,.437,.51,.61,.71,.85,1.16,2.31]
			if relay==4 and s.line==5:timing=[.11,.26,.44]
			if relay in [7,9] and s.who=="n" and (s.line==5 or relay==9):timing=[.03,.45,.89]
			if relay==5 and s.temp.get("pending","")=="oldpass":timing=[.15,.7,1.28]
		if "--east-film" in args and g.flow.active().has("transport25") and s.mode=="talk" and s.line==0:
			if g.flow.active().shore25==8:timing=[.08,.31,.47,.72,.941,1.21,1.55,1.86,2.12,2.39,2.61,2.95]
			if g.flow.active().shore25==4:timing=[.12,.74,1.36,1.99]
		if "--review-picks" in args and s.mode=="talk" and g.flow.active().has("examine37"):
			var spot=int(g.flow.active().examine37)
			if (spot==0 and s.line in [2,3,5]) or spot==1:timing=[.21,.83,1.53,2.78]
			if spot==7 and s.line==3:timing=[.52,1.32,1.79]
		if "--poll-picks" in args and s.mode=="talk" and g.flow.active().has("huai25"):
			var at_site=int(g.flow.active().huai25)
			if s.chapter=="040" and at_site==4 and s.line==3:
				timing=[.04,.42,.73,.85,1.14,2.72]
			elif s.chapter=="039" and ((at_site==1 and s.line==2) or (at_site==11 and s.line==5) or (at_site==12 and s.line==1) or (at_site==0 and s.line in [3,6])):
				timing=[.26,.94,1.37,2.10]
			elif s.chapter=="040" and ((at_site==1 and s.line==3) or (at_site==4 and s.line==5)):
				timing=[.29,.66,1.14]
		if "--ice-picks" in args and s.mode=="talk":
			var b=g.flow.active()
			if b.get("shaft25","")=="tape" and s.line in [6,8]:
				timing=[.04,.28,.45,.58,.65,.76,.98,1.07,1.18,1.70,2.25]
			elif b.get("shaft25","")=="collapse" and s.line in [5,6,11]:timing=[.09,.3,.55,.8,1.1,1.91,2.9]
			elif b.get("shaft25","")=="cold" and s.line in [0,5,6]:timing=[.07,.33,.7,1.32,1.8]
			elif b.get("shaft25","") in ["passage","triage"] and s.line in [0,3,5]:timing=[.08,.47,1.04,1.89,2.7]
			elif b.get("wardrobe","")=="lamp" and s.line in [1,2,8]:timing=[.21,.58,1.05,2.25]
			elif b.get("shaft25","")=="ladder" and s.line in [0,1,2,6,7]:timing=[.1,1.32,2.84]
			elif b.get("originals25",false) and s.line==0:timing=[.16,.63,1.52]
		if "--timed" in args and s.mode=="talk":
			if s.shot=="messpair25" and s.line==7:
				timing=[.03,.29,.47,.63,.86,1.09,1.33,1.407,1.5,1.61,1.77,2.,2.35,2.55,2.92]
			elif s.shot=="soupsettle25":timing=[.24,1.10,1.5,1.91,2.2,3.1,4.3]
			elif s.shot=="cg_home":
				timing=[.06,.69,1.25,1.82,2.03,2.32,2.65,2.96,3.47]
			elif s.shot in ["cg_threshold","cg_ashes","cg_lastmeal","halflinen","cabinpair25"]:
				timing=[.06,.63,1.56,2.95]
			elif s.shot=="underpier25" and s.line in [3,4,5,6,7]:
				timing=[.06,.64,1.2,1.84,2.68,3.14]
			else:timing=[.07,.81,1.84]
		if "--dispatch-film" in args and s.chapter=="042" and s.mode=="talk" and s.line==0 and g.flow.active().get("huai25",-1)==6:
			timing=[.05,.41,.72,1.32,1.95,2.41,2.69,3.14]
		if "--gate-film" in args and s.chapter=="046" and s.mode=="talk" and g.flow.active().has("crossing25") and s.line==0:
			timing=[.04,.65,1.25,1.74,2.2,2.54,2.83,3.12,3.88]
		if "--bank-film" in args and s.chapter=="053" and s.mode=="talk":
			var bank=int(g.flow.active().get("shore25",-1))
			if bank==11 and s.line==4:timing=[.39,.59,.71,1.92]
			if bank==11 and s.line==2:timing=[.2,.59,.87,1.6]
			if bank==1 and s.line==6:timing=[.32,.51,.69]
		if "--ramp-film" in args and s.chapter=="056" and s.mode=="talk" and int(g.flow.active().get("shore25",-1))==11:
			if s.line==5:timing=[.04,.25,.48,.7,.87,1.37,2.3,3.01]
			if s.line in [2,3,4]:timing=[.18,.61,1.21]
		if "--cot-scene" in args and g.flow.active().has("mending25"):
			var at=int(g.flow.active().mending25)
			if at==0 and s.line==9 or at==9 and s.line==4:timing=[.12,.49,.67,.81,.91,1.04,1.32,2.64,2.9]
			if at==9 and s.line in [2,5,6]:timing=[.07,.65,1.15,1.76,3.6]
			if at==5 and s.line==8 or at==6 and s.line in [0,4] or at==7 and s.line==2:timing=[.36,2.79]
			if at==6 and s.line==8:timing=[.58,1.33,1.42,2.89]
		waiting={"file":"%s_%03d_%s_%04d.jpg"%[s.chapter,s.beat,s.mode,shot_no],"action":count,"v":s.vol,"chapter":s.chapter,"beat":s.beat,"mode":s.mode,"line":s.line,"speaker":s.who,"other":s.other,"cast":s.get("ensemble",[]).duplicate(),"mood":s.mood,"quote":s.quote if s.mode=="talk" else "","loc":s.loc,"bg":s.bg,"date":s.date,"clock":s.clock,"key":s.key,"cg":s.shot,"remote":s.get("remote","")}
		return true

	func try_rim():
		var panel=g.stage.paper_fit()
		if not panel.present(g.s,g.flow.active()):fail("unexpected page turn during paper test");return
		rim_ticks+=1
		if rim_ticks>420:fail("rim input timeout "+str([rim_test,g.focus_id]));return
		if poll_wait>0:
			poll_wait-=1
			return
		var a=g.s.temp.get("rim25",[0,-1])
		match rim_test:
			0:
				press_key(KEY_ENTER)
				if panel.warning=="":fail("missing instructions");return
			1:
				tap_real("rim:demo")
				poll_wait=111
			2:
				if panel.example<0 or a!=[0,-1]:fail("tutorial changed paper");return
				touch_frame("paper_demo")
				tap_real("rim:demo")
			3:tap_real("rim:6")
			4:tap_real("rim:3")
			5:
				if panel.warning=="" or a!=[0,-1]:fail("reflection accepted");return
				touch_frame("paper_warning")
				tap_real("rim:2")
			6:tap_real("rim:5")
			7:
				if panel.warning=="" or a!=[0,-1]:fail("stain accepted");return
				tap_real("rim:0")
			8:
				tap_real("rim:reset")
				if g.s.temp.has("rim25"):fail("unreset paper");return
			9:tap_real("rim:5")
			10:
				if a!=[0,5]:fail("wrong side of paper");return
				roundtrip("partial_reverse_rim")
			11:tap_real("rim:1")
			12:
				if a!=[2,-1]:fail("reverse ink lost");return
				roundtrip("reverse_rim")
			13:
				touch_frame("paper_ink")
				tap_real("rim:5")
				if panel.warning=="":fail("ink accepted twice");return
			14,15:
				var target="rim:4" if rim_test==14 else "rim:0"
				if g.focus_id=="rim:glass":fail("background in keyboard traversal");return
				if g.keyboard and g.focus_id==target:press_key(KEY_ENTER)
				else:
					press_key(KEY_RIGHT)
					return
			16:
				if a!=[3,-1] or not panel.ready():fail("missing edge match");return
				roundtrip("reverse_complete")
			17:
				if not panel.ready():fail("completed evidence missing");return
				touch_frame("paper_ready")
				tap_real("next")
				if panel.present(g.s,g.flow.active()) or g.s.temp.has("rim25"):fail("marks survived page");return
				print("CONTROL paper demo, reflection, stain, reset, reverse, keyboard, 3 saves OK")
				rim_test=-1
				return
		rim_test+=1
		poll_wait=maxi(4,poll_wait)

	func try_channels():
		if poll_wait>0:
			poll_wait-=1
			return
		var room=g.stage.poll_room()
		if room.window(g.s,g.flow.active())!=poll_test:fail("unexpected page turn "+poll_test);return
		if poll_choice>0:
			if room.selection!=poll_choice:fail("bad layer "+poll_test+" "+str(poll_choice));return
			if poll_test=="relay" and room.spoken!=(poll_choice!=2):fail("incorrect channel cue");return
			touch_frame("check_"+poll_test+str(poll_choice))
		if poll_choice==3:
			roundtrip("channels_"+poll_test)
			if room.selection!=0:fail("preview bled into save");return
			print("CONTROL ",poll_test," mouse, key, composite, restored")
			poll_test=""
			return
		poll_choice+=1
		if poll_choice==2:press_key(KEY_2)
		elif poll_test=="relay":
			var p=Vector2(211,390) if poll_choice==1 else Vector2(867,416)
			if g.at(p)!="inspect25:"+str(poll_choice):fail("wrong instrument");return
			press_mouse(p,true)
			press_mouse(p,false)
		else:tap_real("inspect25:"+str(poll_choice))
		poll_wait=65 if poll_choice<3 else 124

	func drive_north():
		if g.cut>.001:return
		var t=g.s.temp
		if north_clock==0:
			north_bad=g.s.bad
			tap_real("bulb:19")
		if north_clock==5:
			if not t.lamps25.is_empty() or t.memo=="":fail("working lights lost");return
			tap_real("arg:2")
		if north_clock==10:
			if not "15" in t.memo or g.s.mode!="argue":fail("north critical");return
			touch_frame("road_blank")
		if north_clock>=12 and north_clock<39 and north_clock%3==0:
			tap_real("bulb:"+str([15,18,20,23,26,16,17,24,25][floori((north_clock-12)/3.)]))
		match north_clock:
			44:tap_real("arg:2")
			54:
				if g.s.mode!="argue" or not "21 和 22" in t.memo:fail("gap not shown");return
				touch_frame("road_gap")
				tap_real("bulb:24")
			65:roundtrip("north_late")
			73:
				if g.s.loc!="槐安 · 第七墓园新账实地复核" or g.s.clock!="傍晚" or t.lamps25.size()!=8:fail("north cold load");return
				tap_real("bulb:22")
			77:press_key(KEY_R)
			105:
				if not g.cases.north.test_mode or g.s.bad!=north_bad:fail("night drive");return
				touch_frame("road_ok")
				tap_real("arg:2")
				if g.s.mode!="talk" or g.s.flags.get("050.north_wait25",0)!=2124:fail("wrong deferred IDs");return
				roundtrip("north_filed")
				north_done=true
				north_clock=-1
				print("NORTH lit 19, unsafe 15, dark 21-22, load, retest, 21+24 filed")
				return
		north_clock+=1

	func try_score():
		if g.cut>.001:return
		var t=g.s.temp
		match zero_tick:
			0:
				zero_bad=g.s.bad
				press_key(KEY_Q)
			11:
				if t.audit25.places!=3:fail("wrong third precision");return
				tap_real("zdigit:4")
			40:
				touch_frame("z_four")
				press_key(KEY_E)
				press_key(KEY_1)
			77:
				touch_frame("z_read")
				drag_from=g.center_for("zread:0")
				drag_to=g.center_for("zput:1")
				press_mouse(drag_from,true)
			98:press_mouse(drag_to,false)
			106:
				if t.v[0]!=1 or t.slot!=1:fail("drag sample");return
				press_key(KEY_A)
				press_key(KEY_D)
				press_key(KEY_D)
			119:tap_real("devnext")
			129:
				if t.memo=="" or t.stage!=0:fail("false score");return
				touch_frame("z_no")
				roundtrip("score_reject")
			146:
				if t.audit25.seen!=3 or t.slot!=3 or t.memo=="":fail("lost display");return
				tap_real("zput:0")
			160:tap_real("devnext")
			175:
				if t.stage!=1:fail("missing section");return
				press_key(KEY_1)
				press_key(KEY_6)
			186:tap_real("devnext")
			195:
				if t.memo=="" or g.s.bad!=zero_bad:fail("accepted rounding");return
				touch_frame("z_twin")
				tap_real("ztwin:1")
			207:tap_real("ev:3")
			220:
				if t.v!=[1,2] or t.read!=3:fail("score source");return
				touch_frame("z_report")
				roundtrip("score_doc")
			235:
				tap_real("devnext")
				if g.s.mode!="talk" or g.s.bad!=zero_bad:fail("score rejected");return
				zero_logged=true
				zero_tick=-1
				print("ZERO pointer, keys, reading, correction, save/load and medical separation OK")
				return
		if zero_tick>77 and zero_tick<98:
			var e=InputEventMouseMotion.new()
			e.position=drag_from.lerp(drag_to,(zero_tick-77.)/21.)
			e.relative=e.position-g.mouse
			e.button_mask=MOUSE_BUTTON_MASK_LEFT
			g._input(e)
		zero_tick+=1

	func try_boxes():
		var t=g.s.temp
		if g.cut>.001:return
		match box_tick:
			0:
				box_bad=g.s.bad
				press_key(KEY_1)
				press_key(KEY_D)
			22:tap_real("devnext")
			31:
				if t.memo=="" or t.stage:fail("old docket");return
				touch_frame("roll_old")
				drag_from=g.center_for("leaf25:1")
				drag_to=g.center_for("put25:1")
				press_mouse(drag_from,true)
			48:press_mouse(drag_to,false)
			70:
				if t.v!=[217,145]:fail("docket drag");return
				tap_real("devnext")
			80:
				if t.stage!=1:fail("roll check");return
				tap_real("leaf25:0")
			90:tap_real("put25:1")
			110:
				press_key(KEY_2)
				press_key(KEY_D)
				press_key(KEY_3)
				press_key(KEY_A)
				press_key(KEY_4)
				press_key(KEY_R)
			131:
				if t.slot!=3 or t.pane!=1 or t.read!=3:fail("wrong source");return
				touch_frame("roll_back")
				roundtrip("voter")
			144:
				if t.v!=[1,1,0,-1,-1] or not "名册厅" in g.s.loc or g.s.clock!="正午":fail("roll position");return
				press_key(KEY_D)
				press_key(KEY_5)
				press_key(KEY_A)
			164:tap_real("devnext")
			174:
				if g.s.mode!="device" or t.memo=="" or g.device.ballots.total(t.v)!=145:fail("invalid vote accepted");return
				touch_frame("roll_bad")
				press_key(KEY_4)
				press_key(KEY_BACKSPACE)
			182:
				if t.v[3]!=-1:fail("undo old card");return
				press_key(KEY_A)
				drag_from=g.center_for("leaf25:4")
				drag_to=g.center_for("put25:1")
				press_mouse(drag_from,true)
			199:press_mouse(drag_to,false)
			224:
				if t.v!=[1,1,0,0,1] or g.s.bad!=box_bad:fail("roll verdict");return
				touch_frame("roll_pass")
				tap_real("devnext")
				if g.s.mode!="talk":fail("roll unconfirmed");return
				box_logged=true
				box_tick=-1
				print("BALLOTS pointer, keys, verify, undo, load, valid and revoked 145")
				return
		if (box_tick>31 and box_tick<48) or (box_tick>182 and box_tick<199):
			var e=InputEventMouseMotion.new()
			e.position=drag_from.lerp(drag_to,(box_tick-(31. if box_tick<48 else 182.))/17.)
			e.relative=e.position-g.mouse
			e.button_mask=MOUSE_BUTTON_MASK_LEFT
			g._input(e)
		box_tick+=1

	var berth_tick=-1
	func inspect_berth():
		var t=g.s.temp
		var m=g.cases.berth
		match berth_tick:
			0:
				for j in 6:
					var points=m.geometry(j)
					for pt in points:
						if g.at(pt)!="wharf:"+str(j):fail("edge "+str(j)+" at "+str(pt)+" bound to "+g.at(pt));return
					for k in 2:
						for n in 21:
							var at=points[k].lerp(points[k+1],n/20.)
							if g.at(at)!="wharf:"+str(j):fail("disjoint berth "+str(j)+" "+str(at));return
				if g.at(m.HUB).begins_with("wharf:"):fail("inactive center");return
				tap_real("hint")
			42:
				if g.guide.example_key!="berth25":fail("berth guide");return
				touch_frame("berth_guide")
				press_key(KEY_ESCAPE)
			52:tap_real("writ:demo")
			145:
				touch_frame("berth_demo")
				tap_real("writ:close")
			151:
				if t.berth25.mask:fail("demo wrote answer");return
				tap_real("wharf:2")
			173:tap_real("submit")
			181:
				if t.memo=="" or t.berth25.phase!=0:fail("water side mismatch");return
				touch_frame("berth_water")
				tap_real("clear")
			185:
				var p=m.geometry(1)[2]
				press_mouse(p,true)
				press_mouse(p,false)
				if t.berth25.mask!=2:fail("elbow click");return
			200:roundtrip("berth_edge")
			216:
				if t.berth25.mask!=2:fail("mask restore");return
				tap_real("wharf:4")
			229:tap_real("submit")
			235:tap_real("wharf:1")
			240:tap_real("submit")
			248:
				if t.memo=="" or t.berth25.phase!=1:fail("time check");return
				touch_frame("berth_late")
				roundtrip("berth_time")
			262:
				if t.berth25.choose!=1 or t.berth25.phase!=1:fail("time restore");return
				tap_real("clear")
			266:
				if t.berth25.mask!=18 or t.berth25.phase!=0:fail("undo lost inclusion");return
				tap_real("submit")
			272:tap_real("wharf:4")
			286:tap_real("submit")
			292:tap_real("ruling:0")
			299:tap_real("submit")
			304:
				if t.memo=="" or t.berth25.phase!=2:fail("rider inferred");return
				touch_frame("berth_claim")
				roundtrip("berth_claim")
			319:
				if t.berth25.conclusion!=0:fail("verdict lost");return
				tap_real("ruling:1")
			329:
				touch_frame("berth_answer")
				tap_real("submit")
				if g.s.mode!="talk":fail("cannot finish berth");return
				print("BERTH POINTER 276 probes, 3 errors, undo, demo, 3 saves")
				berth_tick=-1
				return
		berth_tick+=1
	var sound_tick=-1
	func check_wind():
		var t=g.s.temp
		match sound_tick:
			20:tap_real("tracego")
			182:
				if not t.playing or g.transit.age<2.1:fail("wind audio did not start");return
				tap_real("tracego")
			190:
				if t.playing or g.transit.age>2.8:fail("wind pause");return
				tap_real("tracepos:3")
			200:tap_real("submit")
			214:
				if g.s.mode!="trace" or t.memo=="":fail("positive shift accepted");return
				tap_real("tracepos:-3")
			218:roundtrip("wind_channel")
			231:
				if t.shift!=-3:fail("wind restore");return
				tap_real("tracego")
			608:touch_frame("wind_track")
			1100:
				if t.playing:fail("wind playback restarted");return
				tap_real("submit")
				if g.s.mode!="talk":fail("wind correct shift blocked");return
				print("WIND: play / pause / error / restore / full playback OK")
				sound_tick=-1
				return
		sound_tick+=1

	var report_tick=-1
	var part_id=""
	var report_before=[]
	func check_report():
		var t=g.s.temp
		var b=g.flow.active()
		var reader=g.device.port_hearing
		var right_page=g.device.KEYS[b.id][t.stage]
		var tag="leaf_"+b.id+"_"+str(t.stage)
		var style=1 if b.id=="accord" else 0
		if report_tick==24:tap_real("hint")
		if report_tick==39:
			if not reader.guide()==g.guide.example_key:fail("report lesson missing");return
			touch_frame(tag+"_help")
			press_key(KEY_ESCAPE)
		if report_tick<52:
			report_tick+=1
			return
		var at_tick=report_tick-52
		if not t.stage:
			var ids=reader.ORDER[style]
			var page=floori(at_tick/10.)
			if page<ids.size():
				var item=ids[page]
				var target=right_page[item] if page!=1 else 1
				var origin=Vector2(138.+581.*(page+.5)/ids.size(),654.)
				var destination=g.center_for("bucket:"+str(target))
				var pos=at_tick%10
				if pos==0:
					if g.at(origin)!="part:"+str(item):fail("report filing slot "+str(origin));return
					if page%2==0:press_mouse(origin,true)
					else:press_key(KEY_1+page)
				if page%2==0 and pos in [1,2,3,4]:
					var move=InputEventMouseMotion.new()
					move.position=origin.lerp(destination,pos/4.)
					move.relative=move.position-g.mouse
					move.button_mask=MOUSE_BUTTON_MASK_LEFT
					g._input(move)
				if pos==5:
					if page%2==0:press_mouse(destination,false)
					else:tap_real("bucket:"+str(target))
				if pos==7:
					if t.v[item]!=target:fail("report classification rejected "+str(item)+" "+str(t.v));return
					if page==3:
						report_before=t.v.duplicate()
						roundtrip(tag+"_filing")
				if pos==9 and page==3 and t.v!=report_before:fail("partial filing restore");return
			else:
				match at_tick-ids.size()*10:
					3:tap_real("devnext")
					10:
						if t.stage!=0 or t.slot!=ids[1] or not t.memo:fail("report wrong category");return
						touch_frame(tag+"_error")
						tap_real("bucket:"+str(right_page[t.slot]))
					29:
						if t.v!=right_page:fail("report correction");return
						touch_frame(tag+"_ready")
						tap_real("devnext")
						if t.stage!=1:fail("report transition");return
						print("REPORT ",tag," mixed drag/key, wrong source and restore OK")
						report_tick=-1
						return
		else:
			if not style:
				match at_tick:
					0:
						var p=Vector2(1083.5,301)
						if g.at(p)!="slider:0":fail("clock 0 hotspot");return
						press_mouse(p,true)
						press_mouse(p,false)
					6:press_key(KEY_DOWN)
					8:press_key(KEY_RIGHT)
					13:tap_real("dialshift:2:1")
					16:tap_real("dialshift:2:1")
					18:press_key(KEY_2)
					24:
						if t.v!=[-2,1,2,1]:fail("clock shift "+str(t.v));return
						tap_real("devnext")
					36:
						if t.memo=="":fail("short timeline accepted");return
						touch_frame(tag+"_error")
						press_key(KEY_RIGHT)
					41:tap_real("param:3:0")
					45:tap_real("devnext")
					50:
						if t.memo=="":fail("one person");return
						tap_real("param:3:1")
			else:
				match at_tick:
					0:tap_real("toggle:0")
					7:press_key(KEY_2)
					11:tap_real("toggle:2")
					15:tap_real("toggle:3")
					24:tap_real("devnext")
					35:
						if t.memo=="":fail("published medical number");return
						touch_frame(tag+"_error")
						press_key(KEY_4)
					38:tap_real("toggle:4")
					42:tap_real("devnext")
					50:
						if t.memo=="":fail("discarded original");return
						tap_real("toggle:4")
			if at_tick==57:roundtrip(tag+"_select")
			if at_tick==74:
				if t.v!=right_page:fail("lost final options "+str(t.v));return
				touch_frame(tag+"_ready")
				tap_real("devnext")
				if g.s.mode!="talk":fail("report refused");return
				print("REPORT ",tag," two objections and restore OK")
				report_tick=-1
				return
		report_tick+=1
		if report_tick>190:fail("filing timeout")

	var fly_tick=-1
	func fly_check():
		var t=g.s.temp
		var test=g.device.flyby
		var slot=t.stage
		var start=Vector2(282,363) if slot==0 else Vector2(157.68,351)
		var end=Vector2(634,363) if slot==0 else Vector2(458,351)
		var needed=17 if slot==0 else 20
		match fly_tick:
			0:
				if slot==0:tap_real("hint")
			37:
				if slot==0:
					if g.guide.example_key!="flyby25":fail("flyby guide");return
					touch_frame("fly_guide")
					press_key(KEY_ESCAPE)
			47:
				if g.at(start)!="slider:0":fail("flyby control");return
				press_mouse(start,true)
			62:
				press_mouse(end,false)
				if t.v[0]!=needed-1:fail("flight drag "+str(t.v));return
			66:tap_real("param:1:1")
			70:
				if slot:tap_real("param:2:0")
			75:tap_real("devnext")
			82:
				if g.s.mode!="device" or t.stage!=slot or t.memo=="":fail("range accepted too early");return
				touch_frame("fly_short"+str(slot))
				press_key(KEY_RIGHT)
			86:
				if t.v[0]!=needed:fail("flyby nudge");return
				tap_real("ev:2" if slot==0 else "ev:1")
			89:roundtrip("flyby_input"+str(slot))
			98:
				if t.v[0]!=needed or t.read!=(2 if slot==0 else 1):fail("flyby restore");return
				tap_real("param:1:0" if slot==0 else "param:2:1")
			104:tap_real("devnext")
			108:
				if t.memo=="":fail("early/overclaim");return
				touch_frame("fly_source"+str(slot))
				tap_real("param:1:1" if slot==0 else "param:2:0")
			119:
				touch_frame("fly_ready"+str(slot))
				tap_real("devnext")
				if (slot==0 and (g.s.mode!="device" or t.stage!=1)) or (slot==1 and g.s.mode!="talk"):fail("blocked flight submission");return
				print("FLYBY control ",slot," plus mistake, receipt and resume")
				fly_tick=-1
				return
		if fly_tick>47 and fly_tick<62:
			var move=InputEventMouseMotion.new()
			move.position=start.lerp(end,(fly_tick-47.)/15.)
			move.relative=move.position-g.mouse
			move.button_mask=MOUSE_BUTTON_MASK_LEFT
			g._input(move)
		fly_tick+=1
		if fly_tick>124:fail("flyby control timeout")
	var sky_tick=-1
	func test_glass():
		var t=g.s.temp
		var sky=g.cases.sky
		var v=t.optical25
		if g.s.mode=="match":
			match sky_tick:
				0:tap_real("hint")
				39:
					if g.guide.example_key!="sky25" or g.shell.panel!="hint":fail("chart help");return
					touch_frame("guide_plate")
					press_key(KEY_ESCAPE)
				45:tap_real("submit")
				48:
					if t.memo=="" or v.lock:fail("unregistered");return
					press_key(KEY_Q)
					press_key(KEY_E)
					press_key(KEY_Q)
				50:tap_real("sky:ccw")
				52:tap_real("sky:ccw")
				54:
					if v.roll!=0:fail("turn");return
					press_mouse(sky.C,true)
				63:touch_frame("drag_mid")
				70:press_mouse(sky.C+Vector2(-60,40),false)
				72:
					if not sky.aligned(v):fail("drag "+str(v));return
					press_key(KEY_RIGHT)
				75:roundtrip("sky_keyed")
				82:
					if v.shift_x!=1:fail("resume chart");return
					press_key(KEY_LEFT)
				87:tap_real("submit")
				90:
					if not v.lock:fail("registration");return
					tap_real("ref:4")
				94:tap_real("submit")
				97:
					if t.memo=="":fail("reference accepted");return
					touch_frame("wrong_star")
					tap_real("sky:free")
				102:tap_real("submit")
				106:tap_real("ref:8")
				111:roundtrip("sky_tapped")
				119:
					if v.pick!=8:fail("off-axis source");return
					touch_frame("chosen_star")
					tap_real("submit")
					if g.s.mode!="talk":fail("star submit");return
					print("PLATE mouse + keyboard, unlocked, 2 restores")
					sky_tick=-1
					return
			if sky_tick>54 and sky_tick<70:
				var event=InputEventMouseMotion.new()
				event.position=sky.C+Vector2(-60,40)*(sky_tick-54.)/16.
				event.relative=event.position-g.mouse
				event.button_mask=MOUSE_BUTTON_MASK_LEFT
				g._input(event)
		else:
			match sky_tick:
				0:press_key(KEY_SLASH)
				35:
					if g.guide.example_key!="echo25":fail("echo help");return
					touch_frame("guide_echo")
					press_key(KEY_ESCAPE)
				42:tap_real("echo:1")
				45:tap_real("submit")
				49:
					if t.memo=="" or v.tested:fail("bad waveform");return
					touch_frame("wrong_signal")
					press_key(KEY_LEFT)
				53:
					if v.echo!=0:fail("left pulse");return
					tap_real("submit")
				58:tap_real("echo:3")
				61:tap_real("submit")
				67:
					if t.memo=="" or v.tested:fail("bad delay");return
					touch_frame("late_signal")
					press_key(KEY_HOME)
				70:
					if v.echo!=-1:fail("reset");return
					tap_real("echo:2")
				73:tap_real("submit")
				83:
					if not v.tested:fail("unverified");return
					roundtrip("optical:echo")
				101:
					if v.echo!=2 or not v.tested:fail("lost signal");return
					touch_frame("valid_signal")
					tap_real("submit")
					if g.s.mode!="talk":fail("echo submit");return
					print("ECHO mouse + keyboard, four channels, one restore")
					sky_tick=-1
					return
		sky_tick+=1
		if sky_tick>124:fail("optical probe timeout")

	func try_votes():
		var seats=g.cases.quorum
		var t=g.s.temp
		match seat_tick:
			0:
				if g.at(seats.lamp(103))!="dial":fail("seat hit map");return
				press_mouse(seats.lamp(103),true)
				press_mouse(seats.lamp(103),false)
			4:tap_real("submit")
			12:
				if t.n!=104 or t.memo=="" or t.proxies25:fail("wrong basis");return
				touch_frame("seats_104")
				tap_real("quorum:proxy")
			16:
				press_mouse(seats.lamp(104),true)
			32:
				press_mouse(seats.lamp(143),false)
				tap_real("submit")
			41:
				if t.n!=144 or t.memo=="" or not t.proxies25:fail("one short");return
				touch_frame("seats_144")
				roundtrip("seat_tally")
			48:
				if t.n!=144 or g.s.clock!="中午":fail("vote load");return
				press_key(KEY_Q)
			51:
				if t.proxies25:fail("toggle seats");return
				press_key(KEY_Q)
				press_key(KEY_RIGHT)
				press_key(KEY_RIGHT)
			56:tap_real("submit")
			68:
				if t.n!=146 or t.memo=="":fail("too many");return
				touch_frame("seats_146")
				tap_real("dec")
			78:
				if t.n!=145 or not seats.solved(t):fail("not minimal");return
				touch_frame("seats_145")
				tap_real("submit")
				if g.s.mode!="talk":fail("lost submission");return
				seat_tick=-1
				seat_logged=true
				g.cfg.motion=false
				print("CHAIR mouse drag, keyboard, 104/144/146/145, restored")
				return
		if seat_tick>16 and seat_tick<32:
			var move=InputEventMouseMotion.new()
			move.position=seats.lamp(104).lerp(seats.lamp(143),(seat_tick-16.)/16.)
			move.relative=move.position-g.mouse
			move.button_mask=MOUSE_BUTTON_MASK_LEFT
			g._input(move)
		seat_tick+=1

	# Album QA runs only in the isolated verify profile after the final
	# requested chapter. Never grants anything to the player's collection.
	var view_volume=0
	var view_position=-1
	var view_rows=[]
	var view_delay=0
	func enter_gallery(vol):
		view_volume=vol
		var m=g.museum
		for entry in g.cabinet.life.values():
			if int(entry.vol)==vol and entry.has("close25"):g.cabinet.unlock(entry.id)
		g.shell.open("museum")
		m.library(1)
		for k in m.list.size():
			var entry=m.list[k]
			if int(entry.page.vol)==vol and entry.page.has("close25") and entry.got:view_rows.append(k)
		if view_rows.is_empty():fail("album has no pictures");return
		g.cfg.motion=true
		view_position=0
		prepare_gallery()
	func prepare_gallery():
		var m=g.museum
		if view_position>=view_rows.size()*2:
			print("LIFE LENS ",view_volume," pages=",view_rows.size()," frames=",view_position)
			index.close()
			active=false
			g.shutdown()
			return
		if view_position%2==0:
			m.show(view_rows[floori(view_position*.5)])
		else:
			g.activate("mi_zoom")
			if not m.key(KEY_E) or not m.zoom or not m.use_lens:fail("gallery focus unavailable");return
		view_delay=22 if view_position%2 else 9
	func capture_gallery():
		view_delay-=1
		if view_delay>0:return
		var v=g.museum.record
		var code="detail_gallery_%s_%02d.jpg"%[v.id,view_position]
		var pic=g.get_viewport().get_texture().get_image()
		if not pic or pic.is_empty() or pic.save_jpg(root+code,.93)!=OK:fail("no album frame");return
		index.store_line(JSON.stringify({"file":code,"chapter":v.page.chapter,"mode":"museum","line":view_position,"beat":-1,"speaker":"","quote":v.title,"loc":"见闻","clock":"","bg":v.page.close25[0],"cg":""}))
		index.flush()
		view_position+=1
		prepare_gallery()

	var dock_frame=0
	var dock_site=-1
	func west_test():
		if g.cut>.002:return
		var w=g.partners.workshop
		if dock_frame==0:
			dock_site+=1
			if dock_site>=4:
				print("WEST PASS ",savechecks.size()," reloads")
				active=false
				index.close()
				g.shutdown()
				return
			g.flow.fresh("080")
			g.s.flags["080.insurance"]=dock_site%2
			end_fixture(g.s)
			g.activate("split")
			finish_lines()
			g.cfg.motion=dock_site%2==0
			g.cfg.size=2
		if dock_frame==7:
			touch_frame("map%d"%dock_site)
			tap_real("station:"+str(dock_site))
		if dock_frame==13:tap_real("station:"+str((dock_site+1)%4))
		if dock_frame==17:tap_real("assign_go")
		if dock_frame==28:
			touch_frame("walk%d"%dock_site)
			if g.s.mode!="field":fail("missed field");return
			g.stage.approach_done(g.flow.active().spots[0].id)
		if dock_frame==35 and dock_site==0:
			g.guide.show_tip="westshed25"
			g.guide.example_key="westshed25"
			g.shell.open("tutorial")
			g.guide.demo.choose(0)
		if dock_frame in [44,51,58] and dock_site==0:
			touch_frame("demo"+str(dock_frame))
			if dock_frame==58:g.shell.back()
			else:g.guide.demo.choose(1 if dock_frame==44 else 2)
		if dock_frame>=64 and dock_frame<164:
			var idx=dock_site*2+int((dock_frame-64)/50.)
			var seq=(dock_frame-64)%50
			var expected=[9,6,12,3,9,6,3,9][idx]
			var valid_pts=[]
			var traps=[]
			for code in 4:
				if expected&(1<<code):valid_pts.append("westray:"+str(code))
				else:traps.append("westray:"+str(code))
			if seq==0:
				if not w.active():fail("scan not started");return
				touch_frame("open%d"%idx)
				tap_real(traps[0])
			if seq==4:tap_real(traps[1])
			if seq==8:tap_real("read_scale")
			if seq==13:
				touch_frame("wrong%d"%idx)
				if w.meter().next!=idx%2 or w.fade_fail<=0.:fail("wrong sample");return
				tap_real(valid_pts[0])
			if seq==16:tap_real(valid_pts[0])
			if seq==18:
				if w.meter().get("port",0)!=0:fail("undo");return
				tap_real(valid_pts[1])
			if seq==22:
				roundtrip("west mark "+str(idx))
				if not active:return
			if seq==28:
				if idx%2==0:tap_real(valid_pts[0])
				else:press_key(KEY_RIGHT)
			if seq>=29 and seq<38 and idx%2==1 and g.focus_id!=valid_pts[0]:
				press_key(KEY_RIGHT)
			if seq==38 and idx%2==1:
				if g.focus_id!=valid_pts[0]:fail("focus "+g.focus_id);return
				press_key(KEY_ENTER)
			if seq==43:
				touch_frame("picked%d"%idx)
				if w.meter().get("port",0)!=expected:fail("wrong selection");return
				tap_real("read_scale")
			if seq==48 and w.meter().next!=idx%2+1:fail("rejected valid");return
		if dock_frame==166:
			touch_frame("file%d"%dock_site)
			tap_real("ws_view:0")
		if dock_frame==174:
			if w.meter().index!=0:fail("review");return
			tap_real("accept_record")
			finish_lines()
		if dock_frame==181:
			touch_frame("note%d"%dock_site)
			roundtrip("west report "+str(dock_site))
			dock_frame=0
			return
		dock_frame+=1
	func step(dt):
		if not active:return
		if "--west-input" in args:
			west_test()
			return
		if view_volume>0:capture_gallery();return
		if freight_step>=0 and freight_step<=10:
			check_freight()
			return
		if north_clock>=0:
			drive_north()
			return
		if zero_tick>=0:
			try_score()
			return
		if box_tick>=0:
			try_boxes()
			return
		if berth_tick>=0:
			inspect_berth()
			return
		if report_tick>=0:
			check_report()
			return
		if sound_tick>=0:
			check_wind()
			return
		if fly_tick>=0:
			fly_check()
			return
		if sky_tick>=0:
			test_glass()
			return
		if seat_tick>=0:
			try_votes()
			return
		if rim_test>=0:
			try_rim()
			return
		if poll_test!="":
			try_channels()
			return
		if writ_step>=0:
			writ_test()
			return
		if not trip_trial.is_empty():
			drive_trip()
			return
		if direct_active:
			desk_trial()
			return
		if ray_step>=0 and ray_step<BEAM.size():
			test_ray()
			return
		if reel_step>=0 and g.cases.exposures.active():
			test_reel()
			return
		if light_step>=0 and light_step<PHOTON.size():
			test_return()
			return
		if scan_step>=0 and scan_step<CABINET.size():
			test_cabinet()
			return
		if glass_clock>=0:
			try_glass25()
			return
		if receive_tick>=0:
			receiver_check()
			return
		if till>=0:
			till_test()
			return
		if reserve_tick>=0 and reserve_tick<313:
			exercise_reserve()
			return
		if winch_row>=0 and winch_row<26:
			winch_control()
			return
		if mail_trial>=0:
			post_practice()
			return
		if dawn>=0 and dawn<SUN_TEST.size():
			test_sun()
			return
		if seam>=0 and seam<CLOTH_TEST.size():
			test_seams()
			return
		if order_step>=0 and order_step<ORDER_TRIAL.size():
			inspect_rail()
			return
		if practice>=0 and practice<REHEARSE.size():
			if drag_step in [0,7,12]:
				var pic=g.get_viewport().get_texture().get_image()
				var dest=root+"pointer_%02d_%02d.jpg"%[practice,drag_step]
				if pic.is_empty() or pic.save_jpg(dest,.94)!=OK:fail("drag image");return
			do_drag()
			return
		if hold>0:
			if cel_sample!="" and not observe_cel():return
			if "--door-film" in args and waiting.get("chapter","")=="057" and g.flow.active().get("shore25",-1)==7 and waiting.line==10:
				door_wait+=1
				check_door_frame()
				if door_wait>420:fail("door mouth/eye timeout");return
				if timed_index==timing.size() and not (door_blink and door_closed and door_open):return
			hold-=1
			if hold>0:return
			if timed_index<timing.size():
				if g.s.mode!="talk" or g.s.line!=waiting.line or g.s.shot!=waiting.cg:
					fail("unexpected line change");return
				if g.flow.char_time<timing[timed_index]:
					hold=1
					return
				var sample=g.get_viewport().get_texture().get_image()
				var code="detail_%s_%03d_%02d_%02d.jpg"%[waiting.chapter,waiting.beat,waiting.line,timed_index]
				if not capture_space25(root) or not sample or sample.is_empty() or sample.save_jpg(root+code,.95)!=OK:fail("stills");return
				var timed=waiting.duplicate()
				timed.file=code
				timed.elapsed=g.flow.char_time
				timed.fade=g.cut
				index.store_line(JSON.stringify(timed))
				timed_index+=1
				hold=1
				return
			if g.cut>0.001:
				hold=1
				return
			var pic=g.get_viewport().get_texture().get_image()
			if not capture_space25(root) or not pic or pic.is_empty() or pic.save_jpg(root+waiting.file,.94)!=OK:
				fail("frame write")
				return
			waiting.faces=g.stage.face_trace25.duplicate(true)
			if waiting.chapter=="077" and waiting.mode=="talk" and int(g.flow.active().get("dark25",-1))==13 and int(waiting.line)==2:
				if waiting.speaker!="t" or not waiting.faces.any(func(person):return person[0]=="t" and person[1] in ["guests","guestfocus"] and person[2]):
					fail("missing Tan on the steps");return
				print("STEPS TAN ",waiting.faces)
			index.store_line(JSON.stringify(waiting))
			index.flush()
			if "--receipt-review" in args and waiting.chapter=="074" and g.flow.active().get("dock25",-1)==10 and g.s.mode=="talk":
				var b=g.flow.active()
				var signed=g.s.who=="年轻档案工" or g.s.who=="j" and "头班船" in g.s.quote
				if g.stage.dock().application_sent(g.s,b,10)!=signed:fail("wrong receipt after line "+g.s.quote);return
				roundtrip("receipt074_"+g.s.who)
				if not active:return
				if g.stage.dock().application_sent(g.s,g.flow.active(),10)!=signed:fail("wrong receipt after restore");return
				receipt_proof[int(signed)]=true
				print("LEGIT RECEIPT ",g.s.who," ",signed," ",g.s.quote)
			if "--door-film" in args and waiting.chapter=="057" and door_restore():return
			if "--canal-film" in args and g.flow.active().has("canal25") and verify_visit():return
			if "--east-film" in args and waiting.chapter=="060" and verify_visit():return
			if "--relay-film" in args and waiting.chapter=="061" and verify_visit():return
			if "--farewell-film" in args and waiting.chapter=="062" and verify_visit():return
			if "--pier-film" in args and waiting.chapter=="085" and g.s.mode=="link" and g.flow.active().has("pairglass25"):
				waiting={}
				visit_glass(false,true)
				return
			if "--dye-film" in args and waiting.chapter=="078" and g.s.mode=="link" and g.flow.active().has("pairglass25"):
				waiting={}
				visit_glass(true)
				return
			if "--visit-film" in args and waiting.chapter=="059":
				if verify_visit():return
				if g.s.mode=="link" and g.flow.active().has("pairglass25"):
					waiting={}
					visit_glass()
					return
			if "--glass-input" in args and not glass_done and g.s.mode=="field" and g.stage.lens25().active():
				waiting={}
				glass_clock=0
				return
			if "--channel-input" in args and g.cases.pulses.active() and not serials_ok:
				waiting={}
				receive_tick=0
				return
			if "--till-input" in args and g.cases.cash.active() and not paid:
				waiting={}
				till=0
				return
			if "--north-input" in args and g.cases.north.active():
				waiting={}
				north_clock=0
				return
			if "--zero-input" in args and g.device.scores.active():
				waiting={}
				zero_tick=0
				return
			if "--ballot-input" in args and g.device.ballots.active():
				waiting={}
				box_tick=0
				return
			if "--berth-input" in args and g.cases.berth.active():
				waiting={}
				berth_tick=0
				return
			if "--report-input" in args and g.device.port_hearing.active():
				waiting={}
				report_tick=0
				return
			if "--wind-input" in args and g.s.mode=="trace" and g.flow.active().get("carrier25","")=="a1":
				waiting={}
				sound_tick=0
				return
			if "--flight-input" in args and g.device.flyby.active():
				waiting={}
				fly_tick=0
				return
			if "--star-input" in args and g.cases.sky.active():
				waiting={}
				sky_tick=0
				return
			if "--vote-input" in args and g.cases.quorum.active():
				seat_tick=0
				return
			waiting={}
			if (("--photons" in args and g.s.chapter=="073" and g.flow.active().get("dock25",-1)==5) or ("--freight" in args and g.s.chapter=="056")) and g.s.mode=="order" and g.s.temp.has("proof25") and freight_step<0:
				freight_step=0
				return
			if "--rim-controls" in args and g.stage.paper_fit().present(g.s,g.flow.active()):
				rim_test=0
				rim_ticks=0
				poll_wait=2
				return
			if "--poll-controls" in args and g.s.mode=="talk" and g.flow.active().has("huai25"):
				poll_test=g.stage.poll_room().window(g.s,g.flow.active())
				if poll_test!="":
					poll_choice=0
					poll_wait=2
					return
			if "--writ-input" in args:
				writ_start()
				return
			if "--map-input" in args:
				begin_trip()
				return
			if "--ward-input" in args:
				direct_active=true
				direct_initial=g.s.stage_x
				direct_stage=0
				direct_timer=0
				light_wait=2
				drag_step=0
				if "--still" in args:g.cfg.motion=false
				return
			if "--ray" in args and ray_step<0 and g.cases.flight.active():
				ray_step=0
				return
			if "--reel" in args and reel_step<0 and g.cases.exposures.active():
				reel_step=0
				return
			if "--signal-return" in args and light_step<0 and g.s.mode=="device" and g.s.chapter=="025":
				light_step=0
				return
			if "--cabinet" in args and scan_step<0 and g.s.mode=="grid" and g.s.chapter=="006":
				scan_step=0
				return
			if "--oil-trial" in args and reserve_tick<0 and g.cases.reserve.active():
				g.cfg.motion=not ("--still" in args)
				reserve_tick=0
				return
			if "--winch-trial" in args and winch_row<0 and g.s.chapter=="075" and g.s.mode=="bench" and g.s.temp.get("pending","")=="base":
				winch_row=0
				return
			if "--mail-trial" in args and g.s.mode=="postal" and g.s.temp.stage==0 and g.flow.active().get("letter","")=="mail6":
				g.cfg.motion=not ("--still" in args)
				mail_trial=0
				return
			if "--test-sun" in args and dawn<0 and g.s.mode=="postal" and g.s.temp.has("suntrace25"):
				dawn=0
				if "--still" in args:g.cfg.motion=false
				return
			if "--drag-cloth" in args and seam<0 and g.s.mode=="postal" and g.s.temp.get("cloth25","")=="a":
				seam=0
				return
			if "--drag-rail" in args and order_step<0 and g.s.mode=="order" and g.s.chapter=="024":
				order_step=0
				return
			if "--drag-beds" in args and practice<0 and g.s.mode=="study" and g.cases.study.key=="vacancy":
				practice=0
				return
			g.cfg.motion=false
			play_action()
		for k in range(80):
			if not active:return
			var s=g.s
			if s.chapter!=last_ch:
				print("VISIT ",s.chapter," / ",count," / ",shot_no)
				last_ch=s.chapter
			if s.chapter=="100" and s.mode=="finish" or (not only.is_empty() and s.chapter==only[-1] and s.mode=="finish"):
				if "--glass-input" in args and not glass_done:fail("missed tabletop");return
				if "--channel-input" in args and not serials_ok:fail("missed channel");return
				if "--till-input" in args and not paid:fail("missed window");return
				if "--oil-trial" in args and reserve_tick!=313:fail("missed oil");return
				if "--winch-trial" in args and winch_row!=26:fail("missed winch");return
				if "--receipt-review" in args and receipt_proof.size()!=2:fail("missed wrong receipt");return
				if "--mail-trial" in args and mail_results.size()!=3:fail("missing mail practice");return
				if "--vote-input" in args and not seat_logged:fail("no quorum trial");return
				if ("--freight" in args or "--photons" in args) and freight_checks!=1:fail("no ramp check");return
				if "--door-film" in args:
					print("DOOR ",door_restores)
					if door_restores!=["receipt","door_3","door_5","door_10","choice","reply"] or not (door_blink and door_open and door_closed):
						fail("missing check at door");return
				if "--ballot-input" in args and not box_logged:fail("no ballot trial");return
				if "--zero-input" in args and not zero_logged:fail("no score trial");return
				if "--north-input" in args and not north_done:fail("no north map");return
				if "--request25" in args and requests_seen!=[s.flags["035.request"],"complete"]:
					fail("no matching reply");return
				if "--ward-input" in args:
					for c in only:
						if c in ["031","032","034","035","036"] and direct_done.get(c,0)!=(LAMP_TEST.size() if c=="032" else 5 if c=="034" else 4):
							fail("missed control test "+str(direct_done))
							return
					for desk_key in direct_done:
						if desk_key.begins_with("035_") and direct_done[desk_key]!=4:
							fail("incomplete visitor tray "+str(direct_done))
							return
					print("CONTROL TEST ",direct_done)
				if "--map-input" in args and Array(only)!=trip_seen:
					fail("missing transfer "+str([only,trip_seen]));return
				if "--test-sun" in args and dawn!=SUN_TEST.size():fail("skipped exercise");return
				if "--writ-input" in args and writ_done.size()!=shot_no:fail("unvisited desks");return
				if "--writ-input" in args and "--with-sources" in args:
					var expected=0
					for chapter in only:
						for beat in g.files.books[chapter].beats:
							if not beat.has("writ25"):continue
							if s.director.gate and g.routes.rare.has(chapter):continue
							expected+=1
					if expected!=writ_done.size():
						fail("expected "+str(expected)+" source desks, got "+str(writ_done));return
				print("LENS END ",job_id," frames=",shot_no," actions=",count," saves=",savechecks.size()," route=",run)
				for arg in args:
					if arg.begins_with("--album-vol="):
						enter_gallery(int(arg.get_slice("=",1)))
						return
				index.close()
				active=false
				g.shutdown()
				return
			if take(s):
				g.cfg.motion=not "--still" in args
				waiting.motion=g.cfg.motion
				if "--read-large" in args:g.cfg.size=2
				g.toasts.clear()
				hold=9 if timing.is_empty() else 1
				return
			play_action()
			if count>50000:
				fail("overrun")
				return

func _initialize():
	var argv=OS.get_cmdline_user_args()
	if not "--qa" in argv or DisplayServer.get_name()=="headless":
		quit(1)
		return
	call_deferred("boot")

func boot():
	var player=load("res://main.tscn").instantiate()
	root.add_child(player)
	player.recorder=Lens.new()
	player.recorder.install(player,OS.get_cmdline_user_args())

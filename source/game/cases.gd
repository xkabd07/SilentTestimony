extends "res://ui/ink.gd"
# Reusable play spaces, including free hypotheses. A bad hypothesis is not a failed ending.
var witness
var reserve
var transfer
var plait
var folios
var study
var chrono
var sky
var berth
var quorum
var cash
var pulses
var north
var well
var minutes
var flight
var exposures
var writ
func _init(game):
	super(game)
	reserve=preload("res://world/reserve25.gd").new(g)
	writ=preload("res://world/writ25.gd").new(g)
	flight=preload("res://world/flight25.gd").new(g)
	exposures=preload("res://world/exposures25.gd").new(g)
	well=preload("res://world/timewell25.gd").new(g)
	minutes=preload("res://world/minutes.gd").new(g)
	chrono=preload("res://world/chronometry.gd").new(g)
	berth=preload("res://world/berth25.gd").new(g)
	sky=preload("res://world/starsight25.gd").new(g)
	pulses=preload("res://world/receiver25.gd").new(g)
	cash=preload("res://world/cash25.gd").new(g)
	quorum=preload("res://world/quorum25.gd").new(g)
	north=preload("res://world/northway25.gd").new(g)
	study=preload("res://game/study.gd").new(g)
	folios=preload("res://world/assay_folios.gd").new(g)
	transfer=preload("res://world/transfer.gd").new(g)
	plait=preload("res://world/plait.gd").new(g)
	witness=preload("res://world/interview.gd").new(g)
var coords={}
var match_coords={}
var shadow_pos=Vector2.ZERO
var age=0.
var fx_age=0.
var over_id=""
var drag_node=-1
var drag_origin=Vector2.ZERO
var drag_show=false
var hit_time=0.
func start(b):
	var s=g.s
	s.mode=b.type
	s.temp={"page":0,"q":0,"selected":-1,"proof":"","index":0,"tries":0,"checked":[],"slots":[],"solution":[],"order":[],"slots_r":[],"memo":"","valid":false,"tip":"","n":0,"pool":[],"pressed":[],"confirm":false,"mode":0,"used":[]}
	var t=s.temp
	var blank=[]
	age=0.
	drag_show=false
	drag_node=-1
	var seedgen=RandomNumberGenerator.new()
	seedgen.seed=absi(hash(s.chapter+str(s.beat)))
	match b.type:
		"cross":
			witness.reset()
			if s.chapter=="001":g.files.mark_cg("liaorecord" if b.who=="w" else "lurecord")
			s.director.examined+=b.statements.size()
			t.pool=s.ev.keys()
			t.pool.reverse()
			g.sound.fx("prompt")
			if b.who in ["j","x","l","w","t"]: s.other=b.who
		"link":
			plait.reset()
			t.pool=b.get("pool",s.ev.keys()).duplicate()
			if t.pool.size()>10:
				var use=[]
				for p in b.pairs:
					for k in [p.a,p.b]:
						if k not in use: use.append(k)
				for k in t.pool:
					if k not in use and use.size()<10: use.append(k)
				t.pool=shuffled(use,seedgen)
			g.sound.fx("paper")
		"order":
			well.reset()
			t.order=shuffled(range(b.events.size()),seedgen)
			if t.order==range(b.events.size()): t.order.reverse()
		"match":
			t.order=shuffled(range(b.pairs.size()),seedgen)
			if t.order==range(b.pairs.size()): t.order.reverse()
			for j in t.order: t.slots.append(-1)
		"sort":
			for p in b.items: t.slots.append(-1)
			t.order=shuffled(range(b.items.size()),seedgen)
		"dial":
			t.n=int(b.min)
			if b.has("cash25"):cash.init(t)
			if b.has("quorum25"):t.proxies25=false
			if t.n==b.answer: t.n=int(b.max)
		"argue":
			if b.has("north25"):
				north.reset()
				t.lamps25=[]
		"device": g.device.start(b)
		"trace","path": g.transit.start(b)
		"grid","overlap": g.imprint.start(b)
		"route": g.routes.launch(b)
		_: push_error("Missing mode "+str(b.type))
	if s.mode in ["sort","dial"]:transfer.reset()
	reserve.clear()
	if s.mode=="sort":
		folios.init()
		minutes.init()
		flight.init()
		exposures.init()
	if b.has("optical25"):sky.reset(t,b)
	if b.has("berth25"):berth.reset(t)
	if s.mode in ["match","sort"]:writ.init()
	g.reset_focus()

func shuffled(items,rng):
	var result=items.duplicate()
	for idx in range(result.size()-1,0,-1):
		var p=rng.randi_range(0,idx)
		var a=result[idx]
		result[idx]=result[p]
		result[p]=a
	return result

func say_after(lines):
	if g.s.chapter=="050":g.routes.Appeal.success(g.s,g.flow.active())
	g.s.director.checks+=1
	g.sound.fx("confirm")
	g.flow.talk(lines,"next")
	g.checkpoint()

func miss(msg):
	var t=g.s.temp
	g.s.bad+=1
	g.s.director.errors+=1
	t.tries+=1
	t.memo=msg
	t.valid=false
	fx_age=1.15
	g.sound.fx("fault")
	g.checkpoint()

func pair_id(a,b):
	return a+"|"+b if a<b else b+"|"+a

func file_pair(a,b,reason,result,proved):
	var key=pair_id(a,b)
	for item in g.s.links:
		if pair_id(item.a,item.b)==key:
			if proved:
				item.proved=true
				item.why=reason
				item.text=result
			return
	g.s.links.append({"a":a,"b":b,"why":reason,"text":result,"proved":proved})

func check_link(a,c,inspected=false):
	var s=g.s
	var t=s.temp
	t.selected=-1
	if a==c: return
	if not inspected and plait.begin(a,c):return
	var tag_pair=pair_id(a,c)
	for pair in g.flow.active().pairs:
		if tag_pair==pair_id(pair.a,pair.b):
			t.memo=pair.result
			t.valid=true
			t.tip=""
			if tag_pair not in t.solution:
				t.solution.append(tag_pair)
				file_pair(a,c,pair.why,pair.result,true)
				s.log.append(["关联",pair.result,s.loc])
				t.checked.erase(tag_pair)
				g.sound.fx("link")
				hit_time=.54
				g.checkpoint()
			return
	if tag_pair in t.checked:
		t.checked.erase(tag_pair)
		t.memo="已从待证中取下这组关系。"
		t.valid=true
		g.checkpoint()
	else:
		t.checked.append(tag_pair)
		t.valid=false
		t.memo="记为待证。两项之间还缺同一来源、时间或行为上的直接联系。再连一次可取下。"
		if t.checked.size()>4: t.checked.pop_front()
		g.sound.fx("pencil")
		g.checkpoint()

func submit(b,questioned=false):
	if pulses.active():pulses.click("submit");return
	if cash.active():cash.choose("submit");return
	if berth.active():berth.apply("submit");return
	if sky.active():sky.click("submit");return
	if quorum.active():quorum.click("submit",Vector2.ZERO);return
	if writ.active():writ.finish(b,g.s.temp);return
	if flight.active():flight.click("submit");return
	if exposures.active():exposures.click("submit");return
	if minutes.active():minutes.click("submit");return
	if chrono.active():chrono.click("submit");return
	if folios.active():folios.click("submit");return
	var t=g.s.temp
	match b.type:
		"cross":
			if t.proof=="" or t.selected<0: return
			if not questioned and witness.begin(b):return
			if t.proof==b.proof and t.selected==int(b.index):
				g.s.log.append(["质证成功",b.statements[int(b.index)].claim+" · "+g.s.ev[b.proof].name,g.s.loc])
				if b.who=="w" and g.s.chapter=="001": g.files.earn("voice")
				say_after(b.hit)
			else:
				var txt_wrong="物证没有否定这句陈述。可先追问证人亲自看见的部分。"
				if t.selected==int(b.index): txt_wrong="这份证物不能检验该判断。检查证据的来源与范围。"
				miss(txt_wrong)
				t.proof=""
				if not b.wrong.is_empty() and t.tries<=2: g.flow.talk(b.wrong,"cross")
		"link":
			if plait.editing():return
			if t.solution.size()==b.pairs.size():
				for k in t.checked:
					var p=k.split("|")
					file_pair(p[0],p[1],"待复核","作为假设留存，仍缺直接证据。",false)
				say_after(b.done)
		"order":well.submit(b,t)
		"sort":
			var missed=[]
			for i in range(b.items.size()):
				if b.items[i][1]!=t.slots[i]: missed.append(i)
			if missed.is_empty(): say_after(b.done)
			else:
				miss(b.hint)
				for i in missed: t.slots[i]=-1
		"match":
			if t.slots==range(b.pairs.size()): say_after(b.done)
			else:
				miss(b.hint)
				for i in range(t.slots.size()):
					if t.slots[i]!=i: t.slots[i]=-1
		"dial":
			if reserve.active() and (reserve.compare or reserve.demo_left>0.):reserve.change("submit")
			elif t.n==b.answer: say_after(b.done)
			elif reserve.active():miss(reserve.reject(int(t.n)))
			else: miss(b.hint)

func step_page(n):
	if witness.editing(): return
	var t=g.s.temp
	t.page=clampi(int(t.page)+n,0,maxi(0,ceili(t.pool.size()/5.)-1))

func click(id,where):
	if pulses.active():pulses.click(id);return
	if cash.active():cash.choose(id);return
	if berth.active():berth.apply(id);return
	if sky.active():sky.click(id);return
	if north.active():north.click(id);return
	if quorum.active():quorum.click(id,where);return
	if writ.active():writ.touch(g.flow.active(),g.s.temp,id);return
	if flight.active():flight.click(id);return
	if exposures.active():exposures.click(id);return
	if g.s.mode=="order":well.click(id);return
	if minutes.active():minutes.click(id);return
	if chrono.active():chrono.click(id);return
	if study.active():study.click(id);return
	if folios.active():folios.click(id);return
	if reserve.change(id):return
	if transfer.click(id,where):return
	if witness.active() and witness.click(id):return
	if plait.click(id):return
	var b=g.flow.active()
	var s=g.s
	var t=s.temp
	var act=id.get_slice(":",0)
	var p=id.get_slice(":",1)
	var i=int(p)
	if id=="submit":
		submit(b)
		return
	match act:
		"statement": t.selected=i;t.memo=""
		"press":
			if t.selected<0: return
			if t.selected not in t.pressed:
				t.pressed.append(t.selected)
				g.s.director.presses+=1
			g.sound.fx("paper")
			g.flow.talk(b.statements[int(t.selected)].press,"cross")
		"proof": t.proof=t.pool[i];t.memo=""
		"prevpage": step_page(-1)
		"nextpage": step_page(1)
		"node":
			if t.selected==-1: t.selected=i
			else: check_link(t.pool[int(t.selected)],t.pool[i])
		"why":
			t.q=i
			t.memo=""
			t.tip=""
		"clear":
			if s.mode in ["sort","match"]: t.slots.fill(-1)
			t.selected=-1
			t.memo=""
		"item","left": t.selected=i
		"group":
			if t.selected>=0:
				t.slots[int(t.selected)]=i
				t.selected=-1
				g.sound.fx("ink")
		"right":
			if t.selected>=0:
				if i in t.slots: t.slots[t.slots.find(i)]=-1
				t.slots[int(t.selected)]=i
				t.selected=-1
				g.sound.fx("link")
		"dial": set_dial(where)
		"dec","inc": t.n=clampi(int(t.n)+(1 if act=="inc" else -1),int(b.min),int(b.max))
		"arg":
			if i==b.answer: say_after(b.options[i].lines)
			else:
				miss("保留异议。重新检查可支持这项结论的条件。")
				if i not in t.used: t.used.append(i)
				g.flow.talk(b.options[i].lines,"cases")
	g.checkpoint()

func set_dial(pos):
	if quorum.active():quorum.aim(pos);return
	if reserve.active():reserve.change("dial")
	var b=g.flow.active()
	g.s.temp.n=roundi(lerpf(float(b.min),float(b.max),clampf((pos.x-240.)/1120.,0,1)))

func hint(deep=false):
	if pulses.active():return pulses.hint(deep)
	if cash.active():return cash.hint(deep)
	if berth.active():return berth.hint(deep)
	if sky.active():return sky.hint(deep)
	if reserve.active():return reserve.hint(deep)
	if quorum.active():return quorum.hint(deep)
	if writ.active():return writ.hint(g.flow.active(),g.s.temp,deep)
	if flight.active():return flight.hint(deep)
	if exposures.active():return exposures.hint(deep)
	if g.s.mode=="order":return well.hint(g.flow.active(),g.s.temp,deep)
	if minutes.active():return minutes.hint(deep)
	if folios.active():return folios.info(deep)
	if transfer.active():return transfer.hint(deep)
	if witness.editing():return witness.handling_hint(deep)
	if plait.editing():return plait.tip(deep)
	var b=g.flow.active()
	var t=g.s.temp
	if b.type=="cross":
		if deep: return "比对第 %d 句与「%s」。追问后选中对应证物，点击出示。"%[int(b.index)+1,g.s.ev[b.proof].name]
		return "从证人亲见与推测的差别入手。选择一句话追问，再找能检验这一句的原件。"
	if b.type=="link":
		for p in b.pairs:
			if pair_id(p.a,p.b) not in t.solution:
				if deep: return "从「%s」和「%s」入手。"%[g.s.ev[p.a].name,g.s.ev[p.b].name]
				return p.why
		return "关键关联已经闭合，可以提交。"
	if b.type=="argue": return "先排除那些需要额外前提的说法。不要把相关性当因果关系。"
	return b.get("hint","打开证物查看来源。")

func start_drag(id,pos):
	if cash.active():cash.hand(id,pos);return
	if sky.active():sky.down(id,pos);return
	if flight.active():flight.down(id,pos);return
	if exposures.active():exposures.down(id,pos);return
	if g.s.mode=="order":well.down(id,pos);return
	if minutes.active():return
	if chrono.active():return
	if folios.active():folios.press(id,pos);return
	if transfer.start(id,pos):return
	plait.start(id,pos)
	drag_origin=pos
	drag_node=-1
	drag_show=false
	if id.get_slice(":",0) in ["node","left","item"]: drag_node=int(id.get_slice(":",1))
	elif id=="dial": set_dial(pos)

func move(id,pos):
	if cash.active():return
	if sky.active():sky.move_to(pos);return
	if flight.active():flight.move(pos);return
	if exposures.active():exposures.move(pos);return
	if g.s.mode=="order":well.move(pos);return
	if minutes.active():return
	if chrono.active():return
	if folios.active():folios.motion(id,pos);return
	if transfer.move(id,pos):return
	plait.move(id,pos)
	if id=="dial": set_dial(pos)
	elif drag_node>=0 and drag_origin.distance_to(pos)>6: drag_show=true

func drop(id,dest,pos):
	if cash.active():cash.up(id,dest);return
	if sky.active():sky.release(id,dest,pos);return
	if quorum.active():
		if id=="dial":quorum.click(id,pos)
		elif id==dest:quorum.click(id,pos)
		return
	if flight.active():flight.drop(id,dest,pos);return
	if exposures.active():exposures.drop(id,dest,pos);return
	if g.s.mode=="order":well.drop(id,dest,pos);return
	if minutes.active():
		if id==dest:minutes.click(id)
		elif id.begins_with("item:") and dest.begins_with("leaf:"):
			minutes.click(id)
			minutes.click(dest)
		return
	if chrono.active():
		if id==dest:chrono.click(id)
		elif id.get_slice(":",0) in ["arc","read"] and dest.get_slice(":",0) in ["arc","read"] and g.flow.active().chronometry.pick==2:
			var first=int(id.get_slice(":",1))
			var second=int(dest.get_slice(":",1))
			if first!=second:
				chrono.click("clear")
				chrono.click(id)
				chrono.click(dest)
		return
	if folios.active():folios.release(id,dest,pos);return
	if transfer.release(id,dest,pos):return
	if plait.end(id,dest,pos):return
	var t=g.s.temp
	if drag_show and id!=dest and drag_node>=0:
		if id.begins_with("node:") and dest.begins_with("node:"):
			check_link(t.pool[drag_node],t.pool[int(dest.get_slice(":",1))])
		elif (id.begins_with("left:") and dest.begins_with("right:")) or (id.begins_with("item:") and dest.begins_with("group:")):
			t.selected=drag_node
			click(dest,pos)
	elif id==dest: click(id,pos)
	drag_show=false
	drag_node=-1

func draw(dt=0.):
	if pulses.active():pulses.draw();return
	if cash.active():cash.draw(g.flow.active(),g.s.temp);return
	if berth.active():berth.draw();return
	if sky.active():sky.draw();return
	if north.active():north.draw();return
	if quorum.active():quorum.draw();return
	if writ.active():writ.draw(g.flow.active(),g.s.temp);return
	if flight.active():flight.draw();return
	if exposures.active():exposures.draw();return
	if g.s.mode=="order":well.draw(g.flow.active(),g.s.temp);return
	if minutes.active():minutes.draw();return
	if chrono.active():chrono.paint();return
	if study.active():study.draw();return
	if folios.active():folios.draw();return
	if transfer.active():transfer.draw();return
	var b=g.flow.active()
	var s=g.s
	var t=s.temp
	if g.imprint.rack.active():
		g.imprint.draw(b)
		return
	if witness.active():
		witness.draw(b,t)
		return
	if s.mode=="link":
		plait.draw(b,t)
		return
	if not b.has("act25") and not b.has("reserve25"):
		g.stage.ambient_frame(s.bg,true)
		rect(0,0,W,H,fade(DEEP,.835 if s.mode!="cross" else .63))
	match s.mode:
		"cross": draw_cross(b,t)
		"sort": draw_sort(b,t)
		"match": draw_match(b,t)
		"dial": draw_dial(b,t)
		"argue": draw_argue(b,t)
		"device": g.device.draw(b)
		"trace","path": g.transit.draw(b)
		"grid","overlap": g.imprint.draw(b)
		"route": g.routes.draw_route(b)
	if drag_show and s.mode in ["sort","match"]:
		ln(drag_origin.x,drag_origin.y,g.mouse.x,g.mouse.y,SUN,2.)
		disc(g.mouse.x,g.mouse.y,8,SUN)
	if t.get("memo","")!="" and s.mode not in ["link","device","path"]:
		var xx=63 if s.mode=="cross" else 88
		var width=1148 if s.mode=="cross" else 917
		rect(xx-9,779,width,98,fade(DEEP,.9))
		para(t.memo,xx,817,width-18,20,32,RED if not t.valid else MINT,"ui",2)

func wide_note(title2,detail,x,y,width):
	txt(title2,x,y,15,MINT,"mono")
	fit(detail,x,y+36,width,22,PAPER,"bold")

func draw_cross(b,t):
	var person=g.flow.names_back.get(b.who,b.who)
	var known=g.stage.portrait_info(person,"calm")
	var right_side=g.s.vol==6 and not known.is_empty() and person in g.stage.dock().RIGHT
	var label_x=1182 if right_side else 0
	var slide=-376 if right_side else 0
	if not known.is_empty():
		var pose="shock" if t.tries>0 and person=="w" else ("focus" if t.tries>0 or t.pressed.size()>0 else "calm")
		# Keep hair, insignia and scars on the same side as in conversation.
		g.stage.portrait(person,pose,1368 if right_side else 254,true,.953,912)
	else:
		g.stage.ambient_frame(g.s.bg,false)
		gradient(0,0,827,H,fade(DEEP,.27),fade(DEEP,.95),true)
		rect(825,0,775,H,fade(DEEP,.94))
		emblem(210,379,60,MINT)
		for k in range(70):
			var hh=8.+sin(k*.51+g.time*3.)*cos(k*.067)*50.
			ln(54+k*5,523-hh,54+k*5,523+hh,fade(MINT,.68),1.5)
	gradient(label_x,506,461,394,fade(DEEP,0),fade(DEEP,.97))
	txt("证言    /    TESTIMONY",label_x+56,642,16,SUN,"bold")
	fit(g.flow.names.get(person,person),label_x+54,705,360,42,PAPER,"heading")
	txt(g.flow.roles.get(person,"现场陈述"),label_x+58,745,18,DIM)
	var col=439+slide
	rect(419+slide,128,617,607,fade(DEEP,.86))
	rect(1060+slide,128,477,607,fade(DEEP,.9))
	wide_note("01    /    STATEMENT","选择一句陈述，可以追问细节。",col+18,167,533)
	wide_note("02    /    EVIDENCE","用哪份证物检验这句话？",1087+slide,167,430)
	var hh=clampf(423./maxi(1,b.statements.size()),72.,126.)
	for k in range(b.statements.size()):
		var y=234+k*hh
		var a=b.statements[k]
		var active=hit("statement:"+str(k),col,y,573,hh-12)
		var selected=t.selected==k
		var ink=MINT if selected else PAPER
		rect(col,y,573,hh-12,fade(MINT,.24 if selected else .135 if active else .043))
		if selected: rect(col,y,3,hh-12,MINT)
		txt("%02d"%(k+1),col+18,y+35,16,ink,"mono")
		var fs=20 if a.claim.length()<39 else 18
		if k in t.pressed: dia(col+28,y+52,4,SUN)
		para(a.claim,col+68,y+32,481,fs,27,ink,"ui",3)
	var begin=int(t.page)*5
	for k in range(begin,mini(t.pool.size(),begin+5)):
		var key=t.pool[k]
		var y=227+(k-begin)*49
		var a=hit("proof:"+str(k),1081+slide,y,431,44)
		if a or key==t.proof: rect(1081+slide,y,431,44,fade(SUN,.17))
		txt("%02d"%(k+1),1095+slide,y+29,16,DIM,"mono")
		fit(g.s.ev[key].name,1149+slide,y+29,331,20,SUN if t.proof==key or a else PALE,"bold")
		if key==t.proof: dia(1491+slide,y+22,5,SUN)
	pill("prevpage","‹",1085+slide,479,72,38,false,t.page>0,23)
	pill("nextpage","›",1441+slide,479,72,38,false,begin+5<t.pool.size(),23)
	center("%d   /   %d"%[int(t.page)+1,ceili(t.pool.size()/5.)],1165+slide,506,272,16,DIM,"mono")
	if t.proof!="":
		var e=g.s.ev[t.proof]
		fit(e.source,1087+slide,554,420,17,SUN)
		para(e.note,1087+slide,592,407,18,29,PALE,"ui",5)
	else:
		para("点选证物查看出处与原始观察，可用滚轮翻页。",1087+slide,591,396,20,33,DIM)
	pill("press","追问这一句",col+8,661,218,54,false,t.selected>=0,20)
	pill("log","回看证言",col+245,661,188,54)
	pill("submit","出示证物    ›",1273,787,263,63,true,t.selected>=0 and t.proof!="",23)
	if t.memo=="": fit("质疑一句陈述的依据，不必证明证人在说谎。",447+slide,830,775,21,DIM)

func desk_title(title,text):
	txt(title,99,155,17,MINT,"mono")
	fit(text,96,204,1380,28,PAPER,"heading")
	ln(98,227,1502,227,LINE,1.2)

func desk_card(id,label,n,x,y,w,h,accent,active,small=false):
	var hot=hit(id,x,y,w,h)
	var selected=hot or active
	var fg=DEEP if selected else PAPER
	var fg2=INK if selected else accent
	rect(x,y,w,h,accent if selected else fade(DARK,.95))
	rect(x,y,4,h,accent)
	var baseline=y+h*.5+6
	center(n,x+9,baseline,56,18,fg2,"mono")
	ln(x+67,y+10,x+67,y+h-10,fade(fg2,.42))
	fit(label,x+87,baseline+2,w-104,20 if small else 22,fg,"bold")
	return selected

func draw_sort(b,t):
	desk_title("REVIEW    /    证物分拣",b.goal)
	var hues=[MINT,SUN,Color("b4baff")]
	var row=minf(79.,483./b.items.size())
	for idx in range(t.order.size()):
		var i=int(t.order[idx])
		var y=255+idx*row
		var bucket=int(t.slots[i])
		var c=hues[bucket] if bucket>=0 else PALE
		var mark=String.chr(65+bucket) if bucket>=0 else "·"
		desk_card("item:"+str(i),b.items[i][0],mark,97,y,709,row-9,c,t.selected==i)
	var height=481./b.groups.size()
	for i in range(b.groups.size()):
		var y=255+i*height
		var h=height-12
		var c=hues[i]
		var hot=hit("group:"+str(i),865,y,635,h)
		rect(865,y,635,h,fade(c,.22 if hot else .077))
		corner(865,y,635,h,c if hot else fade(c,.59),18)
		txt(String.chr(65+i),896,y+52,32,c,"mono")
		fit(b.get("group_labels25",b.groups)[i],957,y+52,440,26,PAPER,"bold")
		right("%02d"%t.slots.count(i),1384,y+50,77,22,c,"mono")
		var n=0
		for j in range(t.order.size()):
			if t.slots[int(t.order[j])]==i:
				var xx=904+n*70
				disc(xx,y+h-43,21,fade(c,.15))
				center("%02d"%(j+1),xx-25,y+h-37,50,17,c,"mono")
				n+=1
	draw_actions(t,"把左侧各项拖入符合的类别，也可以依次点选。",not t.slots.has(-1))

func draw_actions(t,helptext,ready,reset=true):
	if t.memo=="": fit(helptext,99,824,855,20,DIM)
	if reset: pill("clear","重排",1051,785,146,62)
	pill("submit","确认判断    ›",1222,785,280,62,true,ready,22)

func draw_match(b,t):
	desk_title("PAIRING    /    证物对照",b.get("brief25",b.goal))
	var row=minf(134.,495./b.pairs.size())
	var h=minf(row-17.,95.)
	for k in range(t.slots.size()):
		var v=int(t.slots[k])
		if v<0: continue
		var sy=257+k*row+h*.5
		var ey=257+t.order.find(v)*row+h*.5
		var pts=PackedVector2Array()
		for j in range(33):
			pts.append(Vector2(657,sy).bezier_interpolate(Vector2(817,sy),Vector2(783,ey),Vector2(943,ey),j/32.))
		g.draw_polyline(pts,DEEP,7.,true)
		g.draw_polyline(pts,PALE,1.8,true)
		dia(pts[16].x,pts[16].y,5,SUN)
	for k in range(b.pairs.size()):
		var i=int(t.order[k])
		var y=257+k*row
		var left_on=t.selected==k
		var right_on=t.selected>=0 and t.slots[int(t.selected)]==i
		var labels=b.get("pair_labels25",b.pairs)
		desk_card("left:"+str(k),labels[k][0],"%02d"%(k+1),97,y,560,h,MINT,left_on)
		desk_card("right:"+str(i),labels[i][1],String.chr(65+k),943,y,560,h,SUN,right_on)
		for x in [657,943]:
			disc(x,y+h*.5,9,DEEP)
			dia(x,y+h*.5,6,MINT if x==657 else SUN)
	draw_actions(t,"拖线或依次选择左右两列，一一配对。重连会替换旧关系。",not t.slots.has(-1))

func draw_dial(b,t):
	if b.has("reserve25"):reserve.draw(b,t);return
	desk_title("CALIBRATE    /    校准标尺",b.get("brief25",b.goal))
	var val=int(t.n)
	center(b.label,237,340,1126,24,PALE,"bold")
	center(str(val),434,486,732,112,SUN,"mono")
	txt(b.unit,823+measure(str(val),112,"mono")*.5,483,25,SUN)
	pill("dec","−",240,390,110,80,false,val>b.min,40)
	pill("inc","＋",1250,390,110,80,false,val<b.max,38)
	var span=int(b.max)-int(b.min)
	var major=10 if span>50 else 5 if span>18 else 2 if span>10 else 1
	ln(240,616,1360,616,LINE,2)
	for i in range(span+1):
		var x=240+1120.*i/span
		var large=i%major==0 or i==span
		var c=MINT if int(b.min)+i<=val else DIM
		ln(x,615,x,575 if large else 601,c,2 if large else 1)
		if large and (span-i>=major*.54 or i==span):
			center(str(int(b.min)+i),x-51,656,102,19,c,"mono")
	var slide=240+1120.*(val-b.min)/span
	var hot=hit("dial",223,537,1154,123)
	ln(240,616,slide,616,MINT,3)
	ln(slide,532,slide,631,SUN,2.)
	dia(slide,554,13 if hot else 11,SUN)
	draw_actions(t,"拖动刻度或用左右方向键微调。可打开证物簿查阅原始数据。",true,false)

func draw_argue(b,t):
	desk_title("OBJECTION    /    论证",b.ask)
	for k in range(b.options.size()):
		var y=282+132*k
		var used=k in t.used
		var hot=hit("arg:"+str(k),187,y,1226,100)
		var accent=DIM if used else MINT
		var c=INK if hot else accent
		rect(187,y,1226,100,accent if hot else fade(DARK,.93))
		rect(187,y,4,100,accent)
		txt(String.chr(65+k),226,y+63,34,c,"mono")
		ln(288,y+22,288,y+78,fade(c,.4))
		fit(b.options[k].label,334,y+60,962,25,INK if hot else PAPER,"bold")
		if used: txt("存疑",1321,y+57,18,c)
		else: arrow(1356,y+52,c)
	if t.memo=="": center("仅提交经得起已有材料检验的说法。",210,770,1180,20,DIM)

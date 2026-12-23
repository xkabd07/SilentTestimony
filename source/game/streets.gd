extends "res://ui/ink.gd"
# These scenes are excursions from existing beats. A save still points at the
# underlying book, even if its optional chapters have been composed differently.
const UI_STEPS=["invite","inspect","bench","resolve","withdraw"]
const NARRATED=["intro","summon","talk","inspect_done","notice","setup","crossing","resolve_done","echo","exit"]
const METHODS={"manual":"亲自选择","prefer":"依照偏好","explore":"试试别处"}
var rows={}
var lane
var craft
var clock=.0
var footprints={}
var cached=""
var field={}

func setup():
	rows=g.files.normalized(g.files.read_json("res://data/streets.json"))
	footprints=g.files.read_json("res://data/stands.json")
	lane=preload("res://world/promenade.gd").new(g)
	craft=preload("res://world/handwork.gd").new(g)

func active():
	return not g.s.get("walk",{}).is_empty()

func roaming():
	return g.s.get("mode","")=="field" and active()

func current():
	return rows[g.s.walk.src]

func has_site(src):
	return rows.has(src) and not rows[src].map.is_empty()

func available():
	var s=g.s
	return s.mode=="finish" and has_site(s.chapter) and s.chapter not in ["001","025"] and not s.get("walks",{}).has(s.chapter)

func ready(p):
	for i in range(3):
		if i not in p.people or i not in p.objects: return false
	return true

func valid(s):
	var p=s.get("walk",{})
	if not p is Dictionary: return false
	if p.is_empty(): return s.mode!="street" and not (s.mode=="talk" and s.get("after","")=="street")
	if not has_site(p.get("src","")) or p.src!=s.chapter or not p.has("origin") or not p.has("chart"): return false
	if p.get("step","") in UI_STEPS:
		if s.mode!="street": return false
	elif p.get("step","") in NARRATED:
		if s.mode!="talk" or s.after!="street" or s.dialogue.is_empty(): return false
	elif p.get("step","") in ["seek","return"]:
		if s.mode!="field": return false
	else: return false
	if p.get("next","") not in ["finish","next","line"]: return false
	for k in ["people","objects","extras"]:
		if not p.get(k) is Array: return false
		for item in p[k]:
			if item not in range(3) or p[k].count(item)>1: return false
	if p.get("current",-1) not in range(3) or p.get("place",-1) not in range(3): return false
	if p.proposal not in [-1,0,1,2] or not METHODS.has(p.method) or p.chart.score.size()!=3: return false
	if p.step=="invite": return p.host==-1 and not s.get("walks",{}).has(s.chapter)
	if p.get("host",-1) not in range(3) or s.flags.get(p.src+".street_host",-1)!=p.host: return false
	if p.board.v!=rows[p.src].vol or not craft.valid(p.board): return false
	if p.step in ["setup","bench","crossing","resolve","resolve_done","echo","return","exit"] and not ready(p): return false
	if p.step in ["crossing","resolve","resolve_done","echo","return","exit"]:
		if p.missing not in range(3) or p.missing!=s.flags.get(p.src+".street_pair",-1): return false
		if not craft.solved(p.board) or p.missing in p.board.slots: return false
	if p.step in ["resolve_done","echo","return","exit"] and not s.get("walks",{}).has(p.src): return false
	return true

func invite(back="finish"):
	var s=g.s
	if back=="finish" and not available(): return false
	if not has_site(s.chapter) or s.get("walks",{}).has(s.chapter) or active(): return false
	var a=rows[s.chapter]
	s.walks=s.get("walks",{})
	var origin={}
	for k in ["bg","loc","date","clock","music","face","other","stage_x","facing","key","who","mood","ensemble","line","after","shot","quote","dialogue","mark","temp"]:
		if s.has(k): origin[k]=s[k]
	var chart=g.routes.invitations.offer(s,a.people,"street_"+s.chapter)
	s.walk={"src":s.chapter,"origin":origin,"next":back,"host":-1,"proposal":-1,"chart":chart,"method":"manual","explain":false,"people":[],"objects":[],"extras":[],"current":0,"place":1,"missing":-1,"x":.42,"notice":false,"tested":false,"tried":0,"practice":0,"board":craft.fresh(a.vol),"exit_reason":""}
	s.shot=""
	s.temp={}
	g.sound.fx("bell",.32)
	show_step("invite")
	return true

func resume():
	var s=g.s
	var p=s.walk
	for k in p.origin: s[k]=p.origin[k]
	s.erase("walk")
	cached=""
	g.auto=false
	g.fast=false
	g.stage.reset_scene()
	g.sound.music(s.music)
	g.sound.set_scene(s.bg)
	g.reset_focus()
	g.fade_cut(.24)
	match p.next:
		"next": g.flow.next()
		"line":
			s.mode="talk"
			s.line+=1
			g.flow.set_line()
		_:
			s.mode="finish"
			s.dialogue=[]
			s.quote=""
			s.key=""
			s.after="next"
	g.checkpoint()

func show_step(key):
	var s=g.s
	s.mode="street"
	s.walk.step=key
	s.key=""
	s.quote=""
	s.shot=""
	s.line=0
	s.dialogue=[]
	g.auto=false
	g.fast=false
	clock=.0
	craft.reset()
	g.fade_cut(.20)
	g.reset_focus()
	g.checkpoint()

func art_id(i):
	return "arc"+str(current().vol)+"abc"[i]

func loc(i):
	return current().place+"    /    "+current().people[i].landmark

func say(phase,lines,i=-1):
	var s=g.s
	var p=s.walk
	if i>=0:
		p.place=i
		g.partners.place(art_id(i),loc(i))
	p.step=phase
	s.key="walk_"+phase
	s.clock=current().when
	g.flow.talk(lines,"street")
	g.checkpoint()

func after_talk():
	var s=g.s
	var p=s.walk
	var a=current()
	var i=p.current
	match p.step:
		"intro": say("summon",a.people[p.host].call,p.host)
		"summon": roam(false)
		"talk","inspect_done","notice": roam(false)
		"setup": show_step("bench")
		"crossing": show_step("resolve")
		"resolve_done":
			if p.missing in p.extras:
				s.walks[p.src].echo=true
				say("echo",a.people[p.missing].echo,p.missing)
			else: end_walk()
		"echo": end_walk()
		"exit":
			if p.src=="001": g.files.earn("lantern")
			if s.walks[p.src].echo: g.files.earn("noticed")
			if s.walks.size()==8: g.files.earn("allstreets")
			resume()

func end_walk():
	var p=g.s.walk
	var a=current()
	p.x=(p.missing+float(a.map.stations[p.missing][0]))/3.-.046
	roam(true)
	g.notify(a.title+"    /    "+g.s.walks[p.src].title)

func record_decision(id,pick,ask,labels,kind,meta={}):
	var s=g.s
	s.flags[s.chapter+"."+id]=pick
	meta["walk"]=s.chapter
	meta["leg"]=kind
	g.flow.record_decision({"type":"street","id":id},pick,ask,labels[pick],0,labels,meta)
	s.log.append(["街灯",labels[pick],s.loc])
	g.sound.fx("link",.62)

func select_host(i,mode):
	var p=g.s.walk
	if p.step!="invite" or i not in range(3): return
	p.proposal=i
	p.method=mode
	g.sound.fx("tick",.5)

func start():
	var s=g.s
	var a=current()
	var p=s.walk
	if p.step!="invite" or p.proposal not in range(3): return
	g.branches.store_point()
	p.host=p.proposal
	var labels=[]
	for b in a.people: labels.append(b.name+"    /    "+b.landmark)
	g.routes.invitations.accept(s,a.people,p.host,p.method,p.chart)
	record_decision("street_host",p.host,a.title+"    ·    谁先叫住白序？",labels,"host",{"automatic":p.method!="manual","method":p.method})
	p.x=clampf((float(p.host)+a.map.stations[p.host][0])/3.-.047,.05,.94)
	s.music=a.map.track
	g.sound.music(s.music)
	say("intro",a.open,1)

func make_spot(i,role,title,xy,optional,plain):
	return {"id":role+str(i),"at":[(i+xy[0])/3.,xy[1]],"name":title,"area":i,"role":role,"optional":optional,"plain":plain}

func field_data():
	var s=g.s
	var p=s.walk
	var stamp=p.src+"/"+p.step+str(p.people.size())+str(p.objects.size())
	if stamp==cached: return field
	cached=stamp
	var a=current()
	var b={"type":"field","goal":"沿街交谈，亲手试三样物件","spots":[]}
	if p.step=="return":
		b.goal="沿街看一看，走到出口"
		if a.vol==8:
			b.spots.append(make_spot(1,"tune","回听试奏",a.map.device,true,true))
		b.spots.append(make_spot(2,"door","离开长廊",[.91,.51],false,true))
	else:
		for i in range(3):
			var h=a.people[i]
			var pt=a.map.stations[i]
			b.spots.append(make_spot(i,"talk",h.name,[pt[0],pt[1]-a.map.scale[i]*.978],false,true))
			b.spots.append(make_spot(i,"item",h.item,[pt[2],pt[3]],false,false))
			b.spots.append(make_spot(i,"extra",h.extra,[pt[4],pt[5]],true,false))
		var pad=a.map.get("bay",1)
		var device=make_spot(pad,"bench",a.device,a.map.device,true,true)
		device.id="bench1"
		b.spots.append(device)
		if ready(p): b.goal=("回到凹窗旁，试用" if pad==0 else "回到中段，试摆")+a.device+"    /    也可以继续看看"
	field=b
	return field

func roam(done):
	var s=g.s
	var p=s.walk
	var a=current()
	p.step="return" if done else "seek"
	s.mode="field"
	s.temp={"seen":[],"pending":"","goal":a.title}
	for i in p.people: s.temp.seen.append("talk"+str(i))
	for i in p.objects: s.temp.seen.append("item"+str(i))
	for i in p.extras: s.temp.seen.append("extra"+str(i))
	s.bg=art_id(1)
	s.loc=a.place
	s.stage_x=p.x
	s.key=""
	s.after="next"
	s.quote=""
	s.shot=""
	s.dialogue=[]
	s.line=0
	g.auto=false
	g.fast=false
	clock=.0
	g.stage.begin_field()
	g.sound.set_scene(s.bg)
	g.reset_focus()
	g.checkpoint()

func inspect(e):
	var s=g.s
	var p=s.walk
	var a=current()
	var i=e.area
	p.current=i
	p.x=s.stage_x
	p.place=i
	var h=a.people[i]
	match e.role:
		"talk":
			if i not in p.people: p.people.append(i)
			say("talk",h.talk,i)
		"item":
			p.practice=0
			p.tried=0
			p.tested=false
			s.bg=art_id(i)
			s.loc=loc(i)
			show_step("inspect")
		"extra":
			if i not in p.extras: p.extras.append(i)
			g.sound.fx("paper",.71)
			say("notice",h.aside,i)
		"bench":
			if ready(p):
				if p.board.intro: show_step("bench")
				else:
					p.board.intro=true
					say("setup",a.task,a.map.get("bay",1))
			else: g.notify("还差   "+str(3-p.people.size())+" 位街坊  /  "+str(3-p.objects.size())+" 件实物。")
		"tune":
			if p.step=="return" and a.vol==8:
				if craft.playback<0.: craft.listen(p.board)
				else: craft.reset()
		"door":
			craft.reset()
			say("exit",a.exit,2)

func inspected():
	var p=g.s.walk
	if p.step!="inspect" or not p.tested: return
	if p.current not in p.objects: p.objects.append(p.current)
	g.sound.fx("clue",.62)
	say("inspect_done",current().people[p.current].observe,p.current)

func pair():
	var p=g.s.walk
	if p.step!="bench" or not ready(p) or not craft.solved(p.board): return
	g.branches.store_point()
	var a=current()
	p.missing=3-int(p.board.slots[0])-int(p.board.slots[1])
	var labels=[]
	for i in range(3):
		var picked=[]
		for j in range(3):
			if i!=j: picked.append(a.people[j].icon)
		labels.append("、".join(picked)+"    /    未入选 · "+a.people[i].icon)
	var c=a.crossings[str(p.host)+str(p.missing)]
	record_decision("street_pair",p.missing,a.device+"    ·    今晚取哪两样？",labels,"pair",{"cross":c.title})
	g.sound.fx("stamp",.62)
	say("crossing",c.lines,a.map.get("bay",1))

func action(i):
	var s=g.s
	var p=s.walk
	if i not in [0,1] or p.step!="resolve": return
	var a=current()
	var h=a.people[p.missing]
	var c=h.actions[i]
	g.branches.store_point()
	g.routes.invitations.learn(s,h.actions,i)
	g.routes.director.mark(s,"",i,int(c.policy))
	record_decision("street_reply",i,h.ask,[h.actions[0].label,h.actions[1].label],"reply")
	s.walks[p.src]={"title":c.title,"host":p.host,"method":p.method,"missing":p.missing,"action":i,"extras":p.extras.duplicate(),"echo":false,"cross":a.crossings[str(p.host)+str(p.missing)].title,"slots":p.board.slots.duplicate()}
	say("resolve_done",c.lines,p.missing)

func click(id,pos):
	var s=g.s
	var p=s.walk
	var i=int(id.get_slice(":",1))
	if roaming():
		if id.begins_with("walk_go:") and i in range(3):
			g.stage.begin_walk((i+float(current().map.stations[i][0]))/3.-.046)
		elif id=="walk_back":
			if p.step=="seek":
				p.x=s.stage_x
				show_step("withdraw")
		else: g.stage.input(id,pos)
		return
	match p.step:
		"invite":
			if id=="walk_decline": resume()
			elif id=="walk_explain": p.explain=not p.explain
			elif id=="walk_prefer": select_host(p.chart.suggested,"prefer")
			elif id=="walk_explore": select_host(p.chart.novel,"explore")
			elif id.begins_with("walk_host:"): select_host(i,"manual")
			elif id=="walk_start": start()
		"withdraw":
			if id=="walk_continue": roam(false)
			elif id=="walk_abandon": resume()
		"resolve":
			if id.begins_with("walk_reply:"): action(i)
		"inspect","bench":
			if id=="walk_roam": roam(false)
			else: craft.click(id,pos)

func step(dt):
	clock+=dt
	if g.s.mode=="street" or (roaming() and g.s.walk.step=="return" and g.s.walk.board.v==8): craft.update(dt)

func draw():
	lane.draw()

func draw_offer():
	if not available(): return
	var a=rows[g.s.chapter]
	gradient(943,411,543,191,fade(DEEP,.85),fade(DEEP,.98),true)
	fit("街灯     /     "+a.place+"     "+a.when,970,451,498,18,SUN,"bold")
	fit(a.title,969,499,472,26,PAPER,"heading")
	pill("street","沿街走走     ›",975,529,482,52,true)

func hint(deep):
	var p=g.s.walk
	match p.step:
		"inspect","bench": return craft.hint(deep)
		"invite": return "自选先遇见的街坊，或点「顺着习惯」「换个方向」后确认。两种推荐都可以改。之后能自由选择帮助谁。"
		"return": return "走向最右侧的出口，或点下方的「离开长廊」。本次去向已记录。"
		"seek":
			if not deep: return "点下方小地图里的名字或物件直接走近。每位居民旁边还藏有一处可选观察，按 Q 扫视。"
			for e in field_data().spots:
				if not e.optional and e.id not in g.s.temp.seen:
					return "去"+current().people[e.area].landmark+"看看「"+e.name+"」。人和物件分别要查。"
			return ("已齐。去凹窗旁看" if current().map.get("bay",1)==0 else "已齐。去中段看")+current().device+"。若还想收集角落里的生活细节，现在仍可以。"
	return "两种回应都能继续。承担的代价和对方今夜要做的事会有区别。"


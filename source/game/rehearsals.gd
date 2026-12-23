extends "res://ui/ink.gd"
# Optional reconstructions. The channel determines observations and subsequent actions,
# but cannot change any event that has already happened.
const PRE=["opening","offer"]
const STEPS=["offer","floor","claim","action"]
const LINES=["opening","witness","meeting","wrong","right","closing"]
var rows={}
var table
var fates
var roles={}
var clock=.0

func setup():
	rows=g.files.read_json("res://data/rehearsals.json")
	roles=g.files.read_json("res://data/stands.json")
	rows=g.files.normalized(rows)
	table=preload("res://world/diorama.gd").new(g)
	fates=preload("res://game/fates.gd").new(g)
	fates.setup()

func active():
	return not g.s.get("rehearsal",{}).is_empty()

func current():
	return rows[g.s.rehearsal.src]

func route():
	return current().paths[g.s.rehearsal.path]

func facts():
	return current().layout.facts+route().facts

func valid(s):
	var p=s.get("rehearsal",{})
	if not p is Dictionary: return false
	if p.is_empty(): return s.mode!="rehearse" and not (s.mode=="talk" and s.get("after","")=="rehearse")
	if not p is Dictionary or not rows.has(p.get("src","")) or p.src!=s.chapter: return false
	var a=rows[p.src]
	if s.flags.get(a.cause,-1) not in [0,1]: return false
	if p.get("step","") in STEPS:
		if s.mode!="rehearse": return false
	elif p.get("step","") in LINES:
		if s.mode!="talk" or s.get("after","")!="rehearse": return false
	else: return false
	if p.get("frame",-1) not in range(4) or p.get("who",-1) not in range(3): return false
	if not table.rules.board_valid(p.get("slots",[])): return false
	if not p.has("origin") or not p.has("chart"): return false
	if p.step in PRE: return p.path==-1 and not s.get("fates",{}).has(p.src)
	if p.get("path",-1) not in range(3) or s.flags.get(s.chapter+".scene_witness",-1)!=p.path: return false
	if p.step in ["action","closing","right","claim","meeting","wrong"]:
		if not table.rules.assess(p.slots,a.layout,a.layout.facts+a.paths[p.path].facts).good: return false
	if p.step=="closing" and not s.get("fates",{}).has(p.src): return false
	return true

func available():
	var s=g.s
	if s.mode!="finish" or not rows.has(s.chapter): return false
	return s.flags.get(rows[s.chapter].cause,-1) in [0,1] and not s.get("fates",{}).has(s.chapter)

func backdrop(a):
	var art="rebuild"+str(int(a.vol))
	return art if g.has_tex(art) else a.bg

func location_art(a):
	var art="theatre"+str(int(a.vol))
	return art if g.has_tex(art) else backdrop(a)

func begin():
	if not available(): return
	var s=g.s
	var a=rows[s.chapter]
	s["fates"]=s.get("fates",{})
	var origin={}
	for k in ["bg","loc","date","clock","music","face","other","stage_x","facing","key","who"]:
		origin[k]=s[k]
	var chart=g.routes.director.assign(s,a.paths,-1)
	chart["scope"]="rehearsal"
	s.rehearsal={"src":s.chapter,"origin":origin,"chart":chart,"proposal":-1,"delegate":false,
		"path":-1,"frame":0,"who":0,"slots":table.rules.EMPTY.duplicate(true),"undo":[],"wrong":[],"proof":-1,"verified":false,"reading":false,"explained":false}
	table.reset()
	g.partners.place(location_art(a),a.place)
	s.clock=""
	s.temp={}
	s.music=a.music
	g.sound.music(s.music)
	g.sound.fx("traylid",.47)
	g.auto=false
	g.fast=false
	narrate("opening",a.open+a.causes[int(s.flags[a.cause])])

func narrate(phase,lines):
	g.s.rehearsal.step=phase
	g.s.key="scene_"+phase
	g.flow.talk(lines,"rehearse")
	g.checkpoint()

func resume_chapter():
	var s=g.s
	for k in s.rehearsal.origin: s[k]=s.rehearsal.origin[k]
	s.erase("rehearsal")
	s.mode="finish"
	s.line=0
	s.temp={}
	s.shot=""
	s.after="next"
	s.quote=""
	s.dialogue=[]
	g.stage.reset_scene()
	g.sound.music(s.music)
	g.sound.set_scene(s.bg)
	g.auto=false
	g.fast=false
	g.fade_cut(.22)
	g.reset_focus()
	g.checkpoint()

func show_step(phase):
	var s=g.s
	s.mode="rehearse"
	s.rehearsal.step=phase
	s.key=""
	s.quote=""
	s.shot=""
	g.auto=false
	g.fast=false
	clock=.0
	table.reset()
	g.fade_cut(.23)
	g.reset_focus()
	g.checkpoint()

func after_talk():
	var s=g.s
	var p=s.rehearsal
	match p.step:
		"opening": show_step("offer")
		"witness":
			var r=route()
			var reply=PackedStringArray()
			for x in r.facts: reply.append(x.label)
			g.flow.obtain({"id":"scene_"+s.chapter+"_extra","name":r.title,"kind":"独家观察","person":r["from"],"source":r["from"]+"   /   "+current().title,"note":"\n".join(reply),"certainty":"限本次定格","carrier":13})
			show_step("floor")
		"meeting","wrong": show_step("claim")
		"right": show_step("action")
		"closing":
			g.notify(current().title+"    /    "+s.fates[p.src].title)
			g.files.earn("kept")
			resume_chapter()

func commit(key,i,q,names,delta,meta):
	var s=g.s
	s.flags[s.chapter+"."+key]=i
	meta.scene_ch=s.chapter
	g.flow.record_decision({"id":key,"type":"rehearse"},i,q,names[i],delta,names,meta)
	s.log.append(["选择",names[i],s.loc])

func choose(i,automatic):
	var p=g.s.rehearsal
	if i not in range(3) or p.step!="offer": return
	p.proposal=i
	p.delegate=automatic
	g.checkpoint()

func visit():
	var s=g.s
	var p=s.rehearsal
	var a=current()
	if p.proposal not in range(3): return
	var label=[]
	for e in a.paths: label.append(e.title)
	var automatic=p.delegate
	var k=p.proposal
	p.delegate=false
	p.proposal=-1
	p.explained=false
	g.branches.store_point()
	commit("scene_witness",k,"只够核对一次。要听谁的观察？",label,0,{"automatic":automatic,"suggested":int(p.chart.order[0]),"tag":a.title})
	p.path=k
	p.delegate=automatic
	var chart=p.chart.duplicate(true)
	chart["choice"]=k
	chart["auto"]=automatic
	chart["label"]=label[k]
	chart["event"]="scene_"+s.chapter
	s.director.record.append(chart)
	g.routes.invitations.learn(s,a.paths,k,automatic,chart.mass)
	if not automatic: g.routes.director.mark(s,"",k,int(a.paths[k].policy))
	g.sound.fx("paper",.62)
	narrate("witness",route().lines)

func verify():
	var s=g.s
	var p=s.rehearsal
	var a=current()
	if not table.status().good: return
	if p.reading:
		show_step("claim")
		p.reading=false
		return
	p.verified=true
	var note=[]
	for t in range(4):
		var line=[]
		for i in range(3): line.append(a.layout.actors[i]+"在"+a.layout.locations[p.slots[t][i]])
		note.append(a.layout.times[t]+"　"+"，".join(line))
	g.flow.obtain({"id":"scene_"+p.src+"_timeline","name":a.title+" · 四刻","source":a.place,"note":"\n".join(note),"kind":"重建现场","person":"、".join(a.layout.actors),"certainty":"逐帧可复核","carrier":14})
	g.sound.fx("link",.83)
	g.files.earn("reconstruct")
	narrate("meeting",a.meet)

func argue(i):
	var p=g.s.rehearsal
	if i not in range(3) or i in p.wrong: return
	var a=current()
	var correct=i==a.answer
	if correct:
		g.s.director.checks+=1
		g.sound.fx("link")
	else:
		p.wrong.append(i)
		g.s.director.errors+=1
		g.s.bad+=1
		g.sound.fx("fault",.62)
	g.s.log.append(["已核对" if correct else "已排除",a.claims[i],g.s.loc])
	narrate("right" if correct else "wrong",a.responses[i])

func decide(i):
	if i not in range(2): return
	var s=g.s
	var p=s.rehearsal
	var r=route()
	var o=r.options[i]
	g.branches.store_point()
	commit("scene_choice",i,r.decide,[r.options[0].label,r.options[1].label],int(o.delta),{"story":o.title,"path":p.path})
	s.fates[p.src]={"path":p.path,"decision":i,"title":o.title,"automatic":p.delegate,"wrong":p.wrong.duplicate(),"observed":s.date}
	g.routes.invitations.learn(s,r.options,i)
	g.routes.director.mark(s,"",i,int(o.policy))
	s.trust+=int(o.delta)
	if o.delta!=0: g.notify("纪行舟   /   "+("配合更默契" if o.delta>0 else "保留分歧"))
	g.sound.fx("stamp",.63)
	narrate("closing",o.lines)

func click(id,where):
	if not active() or g.s.mode!="rehearse": return
	var p=g.s.rehearsal
	var i=int(id.get_slice(":",1))
	match p.step:
		"offer":
			if id=="scene_auto": choose(p.chart.order[0],true)
			if id=="scene_detail": p.explained=not p.explained
			if id=="scene_go": visit()
			if id=="scene_exit": resume_chapter()
			if id.begins_with("scene_path:"): choose(i,false)
		"floor": table.click(id,where)
		"claim":
			if id=="scene_review" or id.begins_with("scene_review:"):
				if id.contains(":"): p.frame=i
				p.reading=true
				show_step("floor")
			elif id.begins_with("scene_answer:"): argue(i)
		"action":
			if id.begins_with("scene_answer:"): decide(i)
	g.checkpoint()

func step(dt):
	clock+=dt
	if g.s.rehearsal.step=="floor": table.step(dt)

func hint(deep):
	var p=g.s.rehearsal
	match p.step:
		"offer": return "只听一方，其余人会按原安排离开。先读每条路的代价，所有渠道都能核清事实。选定人选后还要按「前去核对」。"
		"floor": return table.hint(deep)
		"claim": return ("已排好的四刻最能支持「"+current().claims[current().answer]+"」。对照另外两句多作了什么假设。") if deep else "按「重看四刻」调出沙盘。只能证明画面中的先后和位置，动机还需要当事人说明。"
		"action": return "接下来是个人选择。它会改变本地人的去向，通关后可看「后来」。决策树能带你回到当前的选择之前。"
	return ""

func draw_offer():
	var s=g.s
	if s.chapter=="100" and not s.get("fates",{}).is_empty():
		var hot=hit("fates",968,454,516,180)
		rect(968,454,516,180,fade(DEEP,.9 if hot else .77))
		rect(968,454,4,180,SUN)
		fit("后 来",996,520,391,36,PAPER,"heading")
		txt("回看本局改变的 "+str(s.fates.size())+" 处人物去向",997,569,20,LIT)
		txt("仅含本次解开的重建现场",997,609,16,PALE)
		arrow(1446,526,SUN if hot else MINT,1.2)
		return
	if available():
		var a=rows[s.chapter]
		var hot=hit("reconstruct",968,453,517,183)
		rect(968,453,517,183,fade(DEEP,.92 if hot else .81))
		rect(968,453,4,183,SUN)
		txt("自由调查     /     重建现场",995,488,17,SUN,"bold")
		fit(a.title,994,534,415,30,PAPER,"heading")
		para(a.lead,995,572,453,17,23,PALE,"ui",3)
		arrow(1444,523,SUN if hot else MINT,1.21)
		if hot: corner(968,453,517,183,SUN)
	elif s.get("fates",{}).has(s.chapter):
		var mark=s.fates[s.chapter]
		rect(968,453,517,183,fade(DEEP,.81))
		rect(968,453,3,183,MINT)
		txt("重建现场   /   "+rows[s.chapter].title,997,511,18,MINT,"bold")
		fit(mark.title,996,566,504,30,PAPER,"heading")
		txt("本案已留档，终章后可看人物的「后来」。",997,608,19,PALE)


func key(code):
	var p=g.s.rehearsal
	if p.step=="floor":
		if code in [KEY_LEFT,KEY_RIGHT]:
			table.turn(-1 if code==KEY_LEFT else 1)
			return true
		if code in [KEY_1,KEY_2,KEY_3,KEY_4]:
			table.jump(code-KEY_1)
			return true
		if code in [KEY_Z,KEY_BACKSPACE] and not p.reading:
			table.click("model_undo",Vector2.ZERO)
			return true
	else:
		var count=2 if p.step=="action" else 3
		if code>=KEY_1 and code<KEY_1+count:
			g.activate(("scene_path:" if p.step=="offer" else "scene_answer:")+str(code-KEY_1))
			return true
	return false

func draw():
	var p=g.s.rehearsal
	var a=current()
	rect(0,0,W,H,DEEP)
	if p.step=="floor":
		table.draw()
		return
	var backdrop_id=backdrop(a)
	photo(location_art(a),Rect2(0,0,W,H),Color("728394"))
	gradient(0,0,810,H,fade(DEEP,.89),fade(DEEP,.38),true)
	gradient(0,245,W,655,fade(DEEP,0.),fade(DEEP,.94))
	rect(750,0,850,H,fade(DEEP,.92))
	rect(749,94,1,753,fade(LIT,.24))
	var d=g.routes.director
	var offer=p.step=="offer"
	var claim=p.step=="claim"
	var clue=route() if not offer else {}
	var primary="01    /    独家观察" if offer else "03    /    事实判断" if claim else "04    /    人物去向"
	txt("重建现场     "+primary,78,148,18,SUN,"bold")
	fit(a.title,73,222,638,48,PAPER,"title")
	para(a.lead,78,274,609,21,32,PALE,"ui",3)
	if offer:
		if p.explained:
			model_graph(p.chart,a)
		else:
			var rise=clampf(clock/.32,.0,1.) if g.cfg.motion else 1.
			var y=361+13*(1-rise)
			photo(backdrop_id,Rect2(78,y,610,316))
			corner(78,y,610,316,LIT,14)
			gradient(78,y+127,610,189,fade(DEEP,0),fade(DEEP,.74))
			for i in range(3):
				var x=196+i*183
				table.draw_stand(i,Vector2(x,y+258),123.,144.)
				center(a.layout.actors[i],x-85,y+294,170,20,PAPER,"bold")
			fit(a.place,80,721,605,19,LIT)
		pill("scene_exit","暂时离开",77,781,161,60)
		pill("scene_detail","回到现场" if p.explained else "代选依据",251,781,160,60)
		pill("scene_auto","让纪行舟选一条",424,781,265,60,false,true,20)
		txt("只够核实一处",815,172,33,PAPER,"heading")
		right("出发前可以改选",1182,170,326,18,DIM)
		for i in range(3):
			var e=a.paths[i]
			var y=212+171*i
			var hot=hit("scene_path:"+str(i),812,y,700,157)
			var chosen=p.proposal==i
			var col=SUN if p.delegate and chosen else MINT
			rect(812,y,700,157,fade(col,.16 if chosen else .10 if hot else .042))
			if chosen or hot: corner(812,y,700,157,col,13)
			rect(812,y,4,157,col if chosen or hot else LINE)
			txt("0"+str(i+1),835,y+48,18,col if chosen else DIM,"mono")
			fit(e.title,891,y+49,405,26,PAPER,"heading")
			right("已代选" if chosen and p.delegate else "已选择" if chosen else d.NAMES[e.policy],1335,y+47,148,17,col if chosen else DIM)
			para(e.lead,891,y+91,583,20,29,PALE,"ui",2)
		fit("由纪行舟代选，确认后会留下记录。" if p.delegate else "每条路都可以复原现场。",815,816,382,18,SUN if p.delegate else DIM)
		pill("scene_go","前去核对    ›",1210,770,304,71,true,p.proposal>=0,23)
		return
	# On a deduction the timeline is an interactive piece of evidence. No
	# statement is pre-selected, even if only one has not been refuted.
	if claim:
		txt("已核准的四刻",79,391,23,LIT,"bold")
		for t in range(4):
			var y=415+78*t
			var hot=hit("scene_review:"+str(t),78,y,607,69)
			rect(78,y,607,69,fade(MINT,.15 if hot else .067))
			fit(a.layout.times[t],94,y+41,138,19,SUN,"bold")
			for who in range(3):
				var x=232+who*145
				center(a.layout.actors[who],x,y+26,145,16,DIM)
				center(a.layout.locations[p.slots[t][who]],x,y+54,145,20,PAPER,"bold")
		pill("scene_review","重看四刻",78,777,209,60)
		fit("独家观察    /    "+clue["from"],311,813,366,18,LIT)
	else:
		var x=78
		var y=384
		photo(location_art(a),Rect2(x,y,611,333),PALE)
		gradient(x,y+129,611,204,fade(DEEP,.0),fade(DEEP,.96))
		fit(clue.title,x+28,y+224,536,25,LIT,"heading")
		para(clue.facts[0].label,x+28,y+267,524,20,29,PAPER,"ui",2)
		corner(x,y,611,333,MINT,15)
		fit("保留本次选择通关，可在「后来」回访。",78,810,611,19,DIM)
	var question=a.ask if claim else clue.decide
	para(question,811,215,674,30,44,PAPER,"heading",3)
	ln(815,344,1510,344,LINE)
	for i in range(3 if claim else 2):
		var y=375+i*132
		var excluded=claim and i in p.wrong
		var label=a.claims[i] if claim else clue.options[i].label
		var hot=hit("scene_answer:"+str(i),814,y,697,118,not excluded)
		rect(814,y,697,118,fade(RED,.045) if excluded else fade(MINT,.18 if hot else .062))
		rect(814,y,4,118,RED if excluded else MINT if hot else LINE)
		txt("排除" if excluded else "0"+str(i+1),836,y+67,18,RED if excluded else MINT,"bold" if excluded else "mono")
		var h=text_lines(label,541,22,"bold").size()
		para(label,902,y+67-(h-1)*16,541,22,32,DIM if excluded else PAPER,"bold",3)
		if hot: arrow(1473,y+60,SUN)
	para("只坚持证据可以支持的那一句。说错了可以复核。" if claim else "处置影响当地人的生活和两人的配合。按 T 可回到这一刻。",817,813,685,19,26,DIM,"ui",2)

func model_graph(z,a):
	var d=g.routes.director
	rect(78,366,610,380,fade(DEEP,.83))
	txt("本机模型    /    可选渠道",103,410,20,LIT,"bold")
	right("偏好权重",494,410,163,16,DIM)
	for i in range(3):
		var idx=int(z.order[i])
		var y=455+i*46
		var col=SUN if i==0 else PALE
		fit(a.paths[idx].title,104,y,244,19,col)
		ln(358,y-6,577,y-6,LINE,6.)
		ln(358,y-6,358+219*z.stars[idx],y-6,col,6.)
		right("%d%%"%roundi(z.stars[idx]*100.),576,y+1,81,17,col,"mono")
	var top=d.SIGNALS[z.feature]
	var change=roundi(z.effect[z.feature]*100.)
	var tag="记录还少，建议自己选。" if z.cold else ("两项相近，先看各自代价。" if z.gap<.08 else "更偏向「"+d.NAMES[z.winner]+"」。")
	var sentence="把「"+top+"」调成中性，首选倾向的权重约"+("降低" if change>=0 else "升高")+str(absi(change))+" 个百分点。" if change!=0 else "当前各项做法给出的差距很小。"
	para(tag+sentence,103,602,555,18,27,PALE,"ui",3)
	ln(104,691,658,691,LINE)
	fit("分值只用于代选，不表示证词可信度。",103,724,549,17,DIM)


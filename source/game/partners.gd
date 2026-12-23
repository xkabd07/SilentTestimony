extends "res://ui/ink.gd"
# Split shifts are optional post-chapter investigations. Only simultaneous public
# findings are used in the proof. The other two sites are never read into the case.
var rows={}
var workshop
var reveal=.0
var clock=.0
const TEAM={"b":"白序","j":"纪行舟"}
const SHADE={"b":MINT,"j":SUN}
const STEPS=["assign","explore","measure","note","argue","act"]
func setup():
	rows=g.files.normalized(g.files.read_json("res://data/partners.json"))
	workshop=preload("res://world/workshop.gd").new(g)

func active():
	return not g.s.get("partner",{}).is_empty()

func probability(v,negative=false):
	return (v is int or v is float) and is_finite(float(v)) and v>=( -1. if negative else .0) and v<=1.

func valid_chart(r,sites,blocked):
	# Do not re-rank old investigations with a newer network. Check the
	# stored permutation, masked station, explanation and its units instead.
	if r.get("scope")!="partners" or r.get("blocked")!=blocked:return false
	if not r.get("order") is Array or r.order.size()!=3 or not r.get("stars") is Array or r.stars.size()!=4:return false
	if not r.get("effect") is Array or r.effect.size()!=g.routes.director.SIGNALS.size():return false
	if not r.get("feature") is int or not r.feature in range(r.effect.size()):return false
	if not r.get("winner") is int or not r.winner in range(4) or typeof(r.get("cold"))!=TYPE_BOOL:return false
	for v in r.effect:
		if not probability(v,true):return false
	if not probability(r.get("gap")):return false
	var total=.0
	for i in r.stars:
		if not probability(i):return false
		total+=i
	if absf(total-1.)>.00001 or r.stars[blocked]!=0.:return false
	var last=1.
	for n in r.order.size():
		var station=r.order[n]
		if not station is int or not station in range(4) or station==blocked or r.order.find(station)!=n:return false
		if r.stars[station]>last+.000001:return false
		last=r.stars[station]
	if absf(r.gap-(r.stars[r.order[0]]-r.stars[r.order[1]]))>.00001:return false
	return sites[r.order[0]].policy==r.winner

func valid(s):
	var p=s.get("partner",{})
	if not p is Dictionary:return false
	if p.is_empty(): return s.mode!="partners" and (s.mode!="talk" or s.get("after","")!="partners")
	if not rows.has(p.get("src","")) or not p.has("step") or not p.get("save") is Dictionary:return false
	var a=rows[p.src]
	if s.chapter!=a.at and not (s.chapter==a.after and p.step=="later"): return false
	if not p.get("scores") is Dictionary or not p.get("wrong") is Array:return false
	if typeof(p.get("auto"))!=TYPE_BOOL or typeof(p.get("detail"))!=TYPE_BOOL:return false
	for who in TEAM:
		if typeof(p.get(who))!=TYPE_INT or p[who] not in range(-1,4):return false
	if p.step in ["opening","later"]:return p.b==-1 and p.j==-1 and p.get("actor")==""
	if p.step=="assign":
		if p.get("actor")!="" or p.j>=0 and (p.b<0 or p.j==p.b):return false
		if s.mode!="partners" or not p.wrong.is_empty():return false
		if p.b<0:return not p.detail and not p.auto and p.scores.is_empty()
		if not valid_chart(p.scores,a.sites,p.b):return false
		return not p.auto or p.j==p.scores.order[0]
	if p.b<0 or p.j<0 or p.b==p.j:return false
	if not a.pairs.has(p.get("key","")) or p.key!=str(mini(p.b,p.j))+str(maxi(p.b,p.j)):return false
	for idx in p.wrong.size():
		var v=p.wrong[idx]
		if not v is int or not v in range(3) or p.wrong.find(v)!=idx or v==a.pairs[p.key].answer:return false
	if p.step in ["explore","measure","report","note"]:
		if p.get("actor") not in TEAM or s.get("solo")!=p.actor:return false
		if p.step=="explore":return s.mode=="field"
		return workshop.valid(s,p)
	return p.get("actor")=="" and p.step in ["meet","argue","right","wrong","act","close"]

func available():
	var s=g.s
	return s.mode=="finish" and rows.has(s.chapter) and not s.get("outings",{}).has(s.chapter) and s.flags.has(rows[s.chapter].cause)

func entry():
	return rows[g.s.partner.src]

func pair():
	return entry().pairs[g.s.partner.key]

func site():
	var p=g.s.partner
	return entry().sites[p[p.actor]]

func place(bg,loc):
	var s=g.s
	s.bg=bg
	s.loc=loc
	s.stage_x=.45
	s.face={}
	s.other=""
	s.shot=""
	s.mark=""
	s.facing=1
	g.sound.set_scene(bg)
	g.stage.reset_scene()
	g.fade_cut(.30)

func memory(a,step):
	var s=g.s
	s.partner={"src":a.at,"step":step,"actor":"","b":-1,"j":-1,"key":"","wrong":[],"auto":false,"scores":{},"detail":false,"save":{"bg":s.bg,"loc":s.loc,"clock":s.clock,"date":s.date,"music":s.music,"other":s.other,"face":s.face,"stage_x":s.stage_x,"facing":s.facing}}
	place(a.get("room",a.bg),a.place)
	s.temp={}
	s.music=a.music
	g.sound.music(s.music)
	g.sound.fx("paper",.67)
	g.auto=false
	g.fast=false

func chat(lines,step):
	g.s.partner.step=step
	g.s.key="split_"+step
	g.flow.talk(lines,"partners")
	g.checkpoint()

func show_step(step):
	var s=g.s
	s.partner.step=step
	s.mode="partners"
	s.key=""
	s.shot=""
	s.quote=""
	g.auto=false
	g.fast=false
	g.reset_focus()
	g.checkpoint()
	reveal=0.
	g.fade_cut(.16)

func begin():
	if not available(): return
	var a=rows[g.s.chapter]
	memory(a,"opening")
	if a.at=="001": g.s.clock="10:26"
	var prior=int(g.s.flags[a.cause])
	chat(a.open+a.causes[prior],"opening")

func later_due():
	var s=g.s
	for src in s.get("outings",{}):
		if not rows.has(src): continue
		var a=rows[src]
		var mark=s.outings[src]
		if mark.get("viewed",false) or (a.after!=s.chapter and not g.demo): continue
		if not a.pairs.has(mark.pair): continue
		var o=a.pairs[mark.pair].options[mark.which]
		memory(a,"later")
		s.date=mark.date
		s.clock="回看" if a.after!=a.at else ""
		s.loc="后话  /  "+a.title+"  ·  "+o.title
		s.log.append(["后话",o.title,s.loc])
		chat(o.later,"later")
		return true
	return false

func restore_chapter():
	var s=g.s
	for k in s.partner.save: s[k]=s.partner.save[k]
	s.erase("partner")
	s.erase("solo")
	s.mode="finish"
	s.temp={}
	s.key=""
	s.after="next"
	s.shot=""
	s.dialogue=[]
	s.line=0
	s.quote=""
	s.who="n"
	g.stage.reset_scene()
	g.sound.music(s.music)
	g.sound.set_scene(s.bg)
	g.auto=false
	g.fast=false
	g.fade_cut(.32)
	g.reset_focus()
	g.checkpoint()

func after_talk():
	var s=g.s
	var p=s.partner
	var a=entry()
	match p.step:
		"opening": show_step("assign")
		"report":
			var e=site()
			var actor=TEAM[p.actor]
			g.flow.obtain({"id":"split_"+a.at+"_"+p.actor,"source":e.source,"name":e.item,"kind":"分头走","person":actor,"note":e.note+"\n"+actor+"另记 · "+e[p.actor].extra,"certainty":"现场对照","carrier":22})
			show_step("note")
		"meet","wrong": show_step("argue")
		"right": show_step("act")
		"close":
			g.sound.fx("stamp",.84)
			var mark=s.outings[p.src]
			# Only the selected ending is archived. A later callback runs once.
			g.notify(a.title+"    /    "+mark.title)
			restore_chapter()
			later_due()
		"later":
			s.outings[p.src].viewed=true
			restore_chapter()

func active_field():
	var p=g.s.partner
	var e=site()
	var id="inspect_"+entry().at+"_"+p.actor
	return {"type":"field","goal":TEAM[p.actor]+"    /    "+e.lead,"spots":[{"id":id,"at":e.at,"name":e.item,"label":e.title,"mount":"n"}]}

func change_actor(id):
	var p=g.s.partner
	p.actor=id
	var e=site()
	var s=g.s
	place(entry().get("room",e.bg),e.place)
	s.solo=id
	s.stage_x=.67 if e.at[0]<.43 else .24
	s.facing=-1 if e.at[0]<s.stage_x else 1
	s.temp={"seen":[],"pending":"","goal":e.lead}
	s.mode="field"
	p.step="explore"
	s.log.append([TEAM[id]+" · 独行",e.title,e.place])
	g.stage.begin_field()
	g.reset_focus()
	g.checkpoint()

func after_note():
	var s=g.s
	if s.partner.actor=="b":
		change_actor("j")
		return
	s.partner.actor=""
	s.erase("solo")
	var a=entry()
	place(a.get("room",a.bg),a.place)
	s.temp={}
	chat(pair().meet,"meet")

func inspect():
	g.sound.fx("paper",.58)
	workshop.begin()
	show_step("measure")

func choose_station(i,auto=false):
	var p=g.s.partner
	if i not in range(4): return
	if p.b<0:
		p.b=i
		p.scores=g.routes.director.assign(g.s,entry().sites,i)
	elif i!=p.b:
		p.j=i
		p.auto=auto
	p.detail=false
	g.checkpoint()

func record(who,i,label,labels,delta,extra):
	var s=g.s
	var ask={"b":"白序先看哪一处？","j":"同一时间，纪行舟去哪一处？","act":""}[who]
	if who=="act": ask=pair().decide
	var d={"id":"split_"+who,"type":"partners"}
	s.flags[s.chapter+"."+d.id]=i
	extra["split"]=s.chapter
	g.flow.record_decision(d,i,ask,label,delta,labels,extra)
	s.log.append(["选择",label,s.loc])

func depart():
	var s=g.s
	var p=s.partner
	var a=entry()
	if p.b<0 or p.j<0 or p.b==p.j: return
	var bi=p.b
	var ji=p.j
	var automatic=p.auto
	var labels=[]
	for e in a.sites: labels.append(e.title)
	p.j=-1
	p.auto=false
	p.detail=false
	var chart=p.scores
	if not s.flags.has(s.chapter+".split_b"):
		p.b=-1
		p.scores={}
		g.branches.store_point()
		record("b",bi,"白序   /   "+labels[bi],labels,0,{})
		p.b=bi
		p.scores=chart
	g.branches.store_point()
	var ji_labels=labels.duplicate()
	ji_labels[bi]+="   ·   白序已去"
	record("j",ji,"纪行舟   /   "+labels[ji],ji_labels,0,{"suggested":chart.order[0],"automatic":automatic,"blocked":bi})
	p.j=ji
	p.auto=automatic
	p.key=str(mini(bi,ji))+str(maxi(bi,ji))
	chart["choice"]=ji
	chart["auto"]=automatic
	s.director.record.append(chart)
	g.routes.invitations.learn(s,a.sites,bi,false,chart.mass)
	if not automatic:
		var remaining=a.sites.duplicate()
		remaining.remove_at(bi)
		g.routes.invitations.learn(s,remaining,ji-1 if ji>bi else ji,false,chart.mass)
	g.routes.director.mark(s,"",bi,a.sites[bi].policy)
	if not automatic: g.routes.director.mark(s,"",ji,a.sites[ji].policy)
	change_actor("b")

func decide(i):
	var s=g.s
	var p=s.partner
	if i not in [0,1]: return
	var z=pair()
	var o=z.options[i]
	g.branches.store_point()
	record("act",i,o.label,[z.options[0].label,z.options[1].label],int(o.delta),{"story":o.title,"pair":p.key})
	s.outings[p.src]={"pair":p.key,"b":p.b,"j":p.j,"which":i,"title":o.title,"date":s.date,"viewed":false,"wrong":p.wrong.duplicate()}
	g.routes.invitations.learn(s,z.options,i)
	g.routes.director.mark(s,"",i,int(o.policy))
	s.trust+=int(o.delta)
	if o.delta!=0: g.notify("纪行舟    /    "+("协作更默契" if o.delta>0 else "保留分歧"))
	g.sound.fx("link")
	chat(o.lines,"close")

func click(id,point):
	if id=="split": begin();return
	if not active() or g.s.mode!="partners": return
	var p=g.s.partner
	var i=int(id.get_slice(":",1))
	match p.step:
		"assign":
			if id.begins_with("station:") or id.begins_with("mapsite:"): choose_station(i)
			if id=="assign_auto" and p.b>=0: choose_station(int(p.scores.order[0]),true)
			if id=="assign_reset" and not g.s.flags.has(g.s.chapter+".split_b"):
				p.b=-1;p.j=-1;p.auto=false;p.detail=false;p.scores={}
			if id=="assign_info" and p.b>=0: p.detail=not p.detail
			if id=="assign_go": depart()
			if id=="assign_leave" and p.b<0 and not g.s.flags.has(g.s.chapter+".split_b"): restore_chapter()
		"measure":
			if id=="accept_record" and workshop.ready():
				if g.s.ev.has("split_"+p.src+"_"+p.actor):
					show_step("note")
				else: chat(site()[p.actor].lines,"report")
			else: workshop.click(id,point)
		"note":
			if id=="outgoing": after_note()
			if id=="review_meter": show_step("measure")
		"argue":
			if not id.begins_with("joint:") or i not in range(3) or i in p.wrong: return
			var z=pair()
			var yes=i==z.answer
			if yes:
				g.sound.fx("link")
				g.s.director.checks+=1
			else:
				p.wrong.append(i)
				g.s.director.errors+=1
				g.s.bad+=1
				g.sound.fx("fault",.55)
			g.s.log.append(["已核对" if yes else "已排除",z.claims[i],g.s.loc])
			chat(z.responses[i],"right" if yes else "wrong")
		"act":
			if id.begins_with("joint:"): decide(i)
	g.checkpoint()

func hint(deep):
	var p=g.s.partner
	match p.step:
		"assign":
			return "白序选一处，再亲选纪行舟的去处，或让他参考本轮偏好选择。出发前可以重排。所有分工都有各自可查的事情。"
		"measure": return workshop.hint(deep)
		"argue":
			if deep: return "再看两份记录中能同时印证「"+pair().claims[pair().answer]+"」的部分。不要推断没看过的事。"
			return "将两页的单位、位置和条件对在一起。只靠其中一张能猜到的说法，不一定站得住。"
		"note": return "记录已经收好。可以再看一次操作台，也可以交给下一位，两个地点是同时走访的。"
		"act": return "交给你决定。每个做法都有后续回音，按 T 可以重新选择。"
	return "点亮琥珀色标记，走到对应的物件旁。"

func badge():
	var s=g.s
	if not active() or s.mode!="field": return
	var p=s.partner
	var col=SHADE[p.actor]
	rect(56,107,344,60,fade(DEEP,.86))
	rect(56,107,3,60,col)
	txt(TEAM[p.actor],80,146,22,col,"bold")
	txt("同时刻    /    "+("01    白序视角" if p.actor=="b" else "02    纪行舟视角"),171,145,17,PALE)


func draw_offer():
	var s=g.s
	if available():
		var a=rows[s.chapter]
		var hot=hit("split",968,453,517,183)
		rect(968,453,517,183,fade(DEEP,.84 if hot else .75))
		rect(968,453,4,183,SUN)
		ln(972,453,1485,453,fade(SUN,.5))
		txt("自由调查     /     分头走   ·   "+str(int(a.minutes))+" 分钟的空档",995,488,17,SUN,"bold")
		fit(a.title,994,537,380,30,PAPER,"heading")
		para(a.lead,995,578,458,17,23,PALE,"ui",3)
		arrow(1444,525,SUN if hot else MINT,1.25)
		if hot: corner(968,453,517,183,SUN)
	elif s.get("outings",{}).has(s.chapter):
		var m=s.outings[s.chapter]
		var note="已收后话" if m.viewed else "等候后话"
		txt("分头走    /    "+note,997,512,18,MINT,"bold")
		fit(m.title,995,569,482,31,PAPER,"heading")
		txt("两个视角的记录已放进证物手册。",996,608,19,PALE)

func draw():
	var p=g.s.partner
	var a=entry()
	g.stage.ambient_frame(g.s.bg,true)
	gradient(0,0,W,H,fade(DEEP,.74),fade(DEEP,.93))
	if p.step=="assign": allocation(a,p)
	elif p.step=="measure": workshop.draw()
	elif p.step=="note": notebook(a,p)
	elif p.step in ["argue","act"]: resolve(a,p)

func lens(row,idx,area,lit=Color.WHITE,zoom=3.8):
	var e=row.sites[idx]
	var room=row.get("room",e.bg)
	if room=="rationbay25" and g.s.partner.step!="assign":
		var src=workshop.port.cell(idx)
		var size=area.size*minf(src.size.x/area.size.x,src.size.y/area.size.y)
		image_part(workshop.port.PLATE,Rect2(src.get_center()-size*.5,size),area,lit)
		return
	var tex=g.tex(room)
	if not tex: return
	var k=maxf(area.size.x/tex.get_width(),area.size.y/tex.get_height())*zoom
	var sz=area.size/k
	var origin=Vector2(e.at[0],e.at[1])*tex.get_size()-sz*.5
	var subarea=Rect2(origin.clamp(Vector2.ZERO,tex.get_size()-sz),sz)
	image_part(room,subarea,area,lit)
	if room=="duo1":workshop.lunch.clipped(subarea,area,lit)

func mini_face(actor,area,flip=false):
	var info=g.stage.portrait_info(actor,"calm")
	var src=info[1]
	var scale2=minf(src.size.x/area.size.x,src.size.y/area.size.y)
	var size=area.size*scale2
	var bias=Vector2(.5,.19 if actor=="b" else .21)
	image_part(info[0],Rect2(src.position+(src.size-size)*bias,size),area,Color.WHITE,flip)

func allocation(a,p):
	var d=g.routes.director
	var any_b=p.b>=0
	var any_j=p.j>=0
	txt("SPLIT SHIFT      /      %02d"%int(a.vol),76,133,18,MINT,"mono")
	fit(a.title,72,195,632,44,PAPER,"title")
	fit("各走一处，时间同时计算。",77,237,670,20,PALE)
	right("%02d  MIN"%int(a.minutes),538,194,209,26,SUN,"mono")
	var scene=a.get("room",a.bg)
	var area=Rect2(78,266,680,302)
	photo(scene,area)
	if scene=="duo1":
		var dims=workshop.lunch.STATION
		var cut_area=area.size/maxf(area.size.x/dims.x,area.size.y/dims.y)
		workshop.lunch.clipped(Rect2((dims-cut_area)*.5,cut_area),area,Color.WHITE)
	frame(78,266,680,302,LINE)
	if p.detail and any_b:
		var score=p.scores
		var score_type=score.feature
		var shift=score.effect[score_type]
		rect(78,266,680,302,fade(DEEP,.956))
		txt("本轮依据     /     "+("选择还少" if score.cold else ("倾向接近" if score.gap<.085 else "倾向较明显")),108,308,22,SUN,"heading")
		var k=0
		for i in score.order:
			fit(a.sites[i].title,108,353+38*k,212,18,PALE)
			ln(337,348+38*k,634,348+38*k,LINE,4)
			ln(337,348+38*k,337+297*score.stars[i],348+38*k,SUN if k==0 else MINT,5)
			right("%02d%%"%roundi(score.stars[i]*100),645,354+38*k,76,17,PAPER,"mono")
			k+=1
		var why="把「"+d.SIGNALS[score_type]+"」调回中性，"+d.NAMES[score.winner]+"的原始分数会"+("减少" if shift>=0. else "增加")+" %.1f 个百分点。"%absf(100*shift)
		para(why,108,477,612,17,25,PALE,"ui",2)
		fit("已排除白序的去处。比例只表示分工偏好，和正确率无关。",109,542,612,16,MINT)
	else:
		var k=-1
		for i in range(4):
			if over("station:"+str(i)): k=i
		if g.mouse.x<798 or g.keyboard: k=-1
		if k!=-1: lens(a,k,area,Color.WHITE,2.54)
		if k==-1 and a.has("room"):
			for i in range(4):
				var pt=a.sites[i].at
				var x=clampf(area.position.x+area.size.x*pt[0],108,728)
				var y=area.position.y+area.size.y*pt[1]
				var c=MINT if i==p.b else SUN if i==p.j else PAPER
				disc(x,y,17,fade(DEEP,.90))
				circle(x,y,17,c,1.4)
				center(String.chr(65+i),x-17,y+6,34,17,c,"mono")
				if i!=p.b: hit("mapsite:"+str(i),x-21,y-21,42,42)
		corner(78,266,680,302,PALE)
	for n in range(2):
		var actor=["b","j"][n]
		var idx=p[actor]
		var left=78+n*349
		var ink=SHADE[actor]
		rect(left,590,331,131,fade(DARK,.94))
		rect(left,590,331,2,ink)
		mini_face(actor,Rect2(left+1,592,106,128))
		fit(TEAM[actor]+("  ·  自选" if n==1 and p.auto else ""),left+121,634,207,20,ink,"bold")
		fit(a.sites[idx].title if idx>=0 else "待定",left+121,688,199,21,PAPER if idx>=0 else DIM,"heading")
	var frozen=g.s.flags.has(g.s.chapter+".split_b")
	pill("assign_reset" if any_b else "assign_leave","重新分工" if any_b else "暂时离开",78,779,162,59,false,not frozen,19)
	pill("assign_info","看现场" if p.detail else "分工依据",253,779,157,59,false,any_b,19)
	pill("assign_auto","让纪行舟选一处",427,779,331,59,false,any_b,20)
	txt("01    白序" if not any_b else "02    纪行舟",833,146,24,MINT if not any_b else SUN,"bold")
	txt("先定一处" if not any_b else "选择另一处，或交给他",1069,146,21,PALE)
	ln(834,175,1520,175,LINE)
	for i in range(4):
		var y=200+i*130
		var e=a.sites[i]
		var hot=hit("station:"+str(i),834,y,689,114,p.b!=i)
		var lit=i==p.b or i==p.j
		var c=MINT if i==p.b else SUN if i==p.j else PAPER if hot else DIM
		rect(834,y,689,114,fade(c,.17 if lit else .12 if hot else .045))
		rect(834,y,3,114,fade(c,1. if lit else .4))
		txt(String.chr(65+i),858,y+65,23,c,"mono")
		fit(e.title,907,y+44,370,24,c if lit else PAPER,"heading")
		fit(e.lead,908,y+86,575,18,PALE)
		if lit:
			right("白序" if i==p.b else "纪行舟",1355,y+44,136,18,c,"bold")
		else: right(d.NAMES[e.policy],1336,y+44,156,16,c)
	if any_b and p.auto:
		fit("已代选。出发前仍可更换。",836,820,342,19,SUN)
	else:
		fit("留存分工后可在决策树中改选。",836,820,342,18,DIM)
	pill("assign_go","分头出发       ›",1206,770,317,70,true,any_b and any_j,23)

func notebook(a,p):
	var e=site()
	var i=p[p.actor]
	var c=SHADE[p.actor]
	txt("FIELD NOTES     /     "+String.chr(65+i),94,171,18,c,"mono")
	fit(e.item,91,243,690,46,PAPER,"title")
	lens(a,i,Rect2(96,289,660,379))
	corner(96,289,660,379,c,22)
	fit(e.source+"     /     "+e.place,98,712,690,20,PALE)
	ln(834,155,834,738,LINE)
	txt("共同可核",902,197,21,c,"bold")
	para(e.note,901,264,600,25,41,PAPER,"ui",6)
	ln(904,491,1505,491,LINE)
	fit(TEAM[p.actor]+"的另记",902,546,525,21,c,"bold")
	para(e[p.actor].extra,901,599,601,22,37,PALE,"heading",4)
	pill("review_meter","重看物件",96,772,167,62)
	pill("outgoing","同时刻   /   纪行舟   ›" if p.actor=="b" else "带着记录汇合      ›",1131,767,370,70,true,true,22)

func resolve(a,p):
	var z=pair()
	var action=p.step=="act"
	txt("TWO ACCOUNTS     /     "+a.title,79,141,18,MINT,"bold")
	fit(z.decide if action else z.ask,75,209,1444,38,PAPER,"title")
	for k in range(2):
		var who=["b","j"][k]
		var e=a.sites[p[who]]
		var c=SHADE[who]
		var x=78+k*739
		rect(x,251,702,254,fade(DARK,.94))
		rect(x,251,702,3,c)
		lens(a,p[who],Rect2(x+22,278,147,103))
		fit(TEAM[who],x+22,422,153,20,c,"bold")
		fit(e.item,x+192,307,482,24,PAPER,"heading")
		para(e.note,x+193,350,479,20,30,PALE,"ui",5)
		fit(e.source,x+22,463,158,15,DIM)
	dia(799,372,11,PAPER,false)
	ln(784,372,815,372,LINE)
	if action:
		txt("两页可以共同支持",80,566,18,MINT,"bold")
		fit(z.claims[z.answer],79,630,1440,31,PAPER,"heading")
		for i in range(2):
			var x=79+i*739
			pill("joint:"+str(i),z.options[i].label+"    ›",x,699,698,91,false,true,25)
		txt("各自看过的东西，已经写在手册里。",78,853,18,DIM)
	else:
		for i in range(3):
			var y=539+i*97
			var disabled=i in p.wrong
			var hot=hit("joint:"+str(i),80,y,1440,79,not disabled)
			var c=SUN if hot else LINE if disabled else PALE
			rect(80,y,1440,79,fade(c,.17 if hot else .047))
			rect(80,y,3,79,c)
			txt(String.chr(65+i),112,y+50,22,c,"mono")
			fit(z.claims[i],177,y+49,1140,24,c,"ui")
			if disabled: right("已排除",1327,y+50,148,19,DIM,"bold")
			else: arrow(1467,y+41,c,1.04)
		txt("只判断两份记录同时支持的说法。",82,866,17,DIM)


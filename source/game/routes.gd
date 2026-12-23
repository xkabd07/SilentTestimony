extends "res://ui/ink.gd"
# Composition is immutable per route stamp. A slot never changes the source book or another slot.
const Director=preload("res://game/director.gd")
const Appeal=preload("res://game/appeal.gd")
var director
var invitations
var sets={}
var rare={}
var endings={}
var cache={}
var threads={}
var forks
var episode_at={}
var card_names=["公共记录","共同校验","街区生活"]
var motifs=["PUBLIC","WITNESS","DISTRICT"]
var route_colors=[Color("f3ca8b"),Color("8cddd7"),Color("f5b8ab")]

func setup():
	forks=preload("res://game/intersections.gd").new(g)
	forks.setup()
	sets=g.files.read_json("res://data/routes.json")
	threads=g.files.read_json("res://data/threads.json")
	for no in threads:
		var arc=threads[no]
		for i in range(arc.at.size()): episode_at[arc.at[i]]=[no,i]
	rare=g.files.read_json("res://data/rare.json")
	endings=g.files.read_json("res://data/endings.json")
	director=Director.new(g.files.read_json("res://data/policy.json"))
	invitations=preload("res://game/invitations.gd").new(g.files.read_json("res://data/invitation.json"),director)

func prior(ch):
	return "%03d"%(int(ch.left(3))-2)

func variant(s):
	if s.get("director",{}).get("gate",false) and rare.has(s.chapter): return rare[s.chapter]
	return g.files.books[s.chapter]

func compile(s):
	var ch=s.chapter
	var src=variant(s)
	var now=int(s.flags.get(ch+".rr",-1))
	var prev=prior(ch)
	var then=int(s.flags.get(prev+".rr",-1))
	var alt=int(s.flags.get("050.appeal_event",-2))
	var end=s.get("director",{}).get("end","")
	var branch=s.get("arches",{}).get(str(int(src.vol)),"")
	var stamp=ch+"|"+str(s.get("director",{}).get("gate",false))+"|"+str(now)+"|"+str(then)+"|"+str(alt)+"|"+end+"|"+branch
	stamp+=forks.stamp(s)+g.letters.stamp(s)
	var before_bridge=ch=="028" and s.get("mail_before_bridge",false)==true
	if before_bridge:stamp+="|daylight25"
	var mail_break=ch=="033" and s.get("mail_during_wait25",false)==true
	if mail_break:stamp+="|hall25"
	var late_trip=ch in ["044","047","048"] and s.get("after_hearing25",false)==true
	if late_trip:stamp+="|late_trip"
	var delayed=-1
	if ch in ["029","030"] and s.get("quiet_receipt25",false)==true:
		delayed=int(s.flags.get("027.rr",-1))
		if delayed in [0,1,2]:stamp+="|ward25:"+str(delayed)
	if cache.has(stamp): return cache[stamp]
	var beats=src.beats.duplicate()
	if ch in ["075","080"]:
		var anchors={"base":[.243,.645],"rope":[.59,.663],"annual":[.762,.51],"box":[.064,.56]} if ch=="075" else {"weld":[.135,.532],"meter":[.392,.523],"plate":[.664,.569],"claim":[.872,.589]}
		for i in beats.size():
			if i>0 and beats[i].get("loc","") not in ["津渡七号 · 事故甲板","北船坞 · 临时理赔台"]:continue
			beats[i]=beats[i].duplicate(true)
			beats[i].bg="tugstern" if ch=="075" else "claimport"
			for o in beats[i].get("spots",[]):
				if o.id in anchors:
					o.at=anchors[o.id]
					if o.id in ["base","annual","rope","box","meter","weld","claim","plate"]:
						o.tool="assay"
						o.mount="n"
						o.chapter=ch
	if ch=="006":
		var teachers={"original":[.191,.635],"model":[.523,.572],"surrogate":[.821,.656]}
		for i in beats.size():
			if i>0 and beats[i].get("bg","")!="lab":continue
			beats[i]=beats[i].duplicate(true)
			beats[i].bg="mintdeck"
			for obj in beats[i].get("spots",[]):
				if obj.id in teachers:
					obj.tool="assay"
					obj.at=teachers[obj.id]
					obj.mount="n"
					obj.chapter=ch
	if ch=="012":
		var seats={"signed":[.180,.518],"init":[.485,.522],"actual":[.813,.525]}
		for i in beats.size():
			if beats[i].get("bg","")!="court" or not beats[i].get("loc","") in ["身份法庭 · 归并庭","归并庭 · 原件质证桌"]:continue
			beats[i]=beats[i].duplicate(true)
			beats[i].bg="mandateroom"
			for obj in beats[i].get("spots",[]):
				if obj.id in seats:
					obj.tool="assay"
					obj.at=seats[obj.id]
					obj.mount="n"
					obj.chapter=ch
	if ch=="008":
		var docks={"clock":[.165,.510],"med":[.402,.447],"cut":[.745,.52]}
		for i in beats.size():
			if beats[i].get("bg","")!="lab" or beats[i].get("loc","")!="锚检站 · 证据复核室":continue
			beats[i]=beats[i].duplicate(true)
			beats[i].bg="assayhall"
			for obj in beats[i].get("spots",[]):
				if obj.id in docks:
					obj.tool="assay"
					obj.at=docks[obj.id]
					obj.mount="n"
					obj.chapter=ch
	var place=beats.size()-1
	while place>0 and beats[place].type!="talk": place-=1
	# Let the hearing actually adjourn. These departures lead to an evening
	# performance, the inn or a swimming lesson; nobody comes back to court.
	if late_trip:place=beats.size()
	if ch=="001":
		for j in range(beats.size()):
			if beats[j].get("key","")=="desk": place=j
	var insert=[]
	if episode_at.has(ch):
		var info=episode_at[ch]
		var episode=threads[info[0]]
		var stage=int(info[1])
		if stage==0:
			insert.append({"type":"route","id":"episode","ask":episode.lead,"options":[],"title":episode.title,"arc":info[0]})
		if branch.begins_with("a") and branch.length()>stage:
			var node_id=branch.left(stage+1)
			var node=episode.nodes[node_id]
			var room=src.bg
			var place_name=src.loc
			var track="noir"
			for i in range(place):
				var prior_scene=beats[i]
				room=prior_scene.get("switch_bg",prior_scene.get("bg",room))
				place_name=prior_scene.get("switch_loc",prior_scene.get("loc",place_name))
				track=prior_scene.get("music",track)
			for source in node.beats:
				var part=source.duplicate(true)
				part["arc"]=info[0]
				part["node_id"]=node_id
				part["arc_title"]=episode.title
				if part.has("canal25"):
					var hour="傍晚" if ch=="052" else "午后" if ch=="056" else "上午" if s.director.gate else "下午"
					part.merge({"time":hour,"recover_room25":[part.bg,part.loc,src.date,hour]})
				insert.append(part)
			insert.append({"type":"return","bg":room,"loc":place_name,"music":track,"id":"episode_return","name":episode.title,"arc":info[0],"result":node.get("result","")})
	if then>=0 and then<3 and sets.has(prev) and ch.length()==3 and not (ch=="029" and delayed==then):
		var old=sets[prev].options[then]
		insert.append({"type":"talk","key":"callback","cue":"signal","lines":old.later,"callback":prev,"headline":old.title})
	if sets.has(ch):
		insert.append({"type":"route","id":"rr","ask":sets[ch].ask,"options":sets[ch].options})
		if ch=="060":
			var spot=beats[place-1]
			insert.back().merge({"time":"下午","recover_room25":[spot.bg,spot.loc,src.date,"下午"]})
		if now>=0 and now<3:
			var selected=sets[ch].options[now]
			var bg=src.bg
			var loc=src.loc
			var music="noir"
			for i in range(place):
				var e=beats[i]
				bg=e.get("switch_bg",e.get("bg",bg))
				loc=e.get("switch_loc",e.get("loc",loc))
				music=e.get("music",music)
			for part_step in selected.beats:
				var node=part_step.duplicate(true)
				if node.has("service25"):
					node["recover_room25"]=[node.bg,node.loc,src.date,node.time]
				if ch=="001" and node.has("bg"):
					node["bg"]=["feeport","cargo","mealport"][now]
					if node.type=="field":
						var places={"rkmanifest":[.117,.558],"rktray":[.374,.748],"rklocal":[.926,.596],"rpreceipt":[.241,.634],"rpcounter":[.529,.55],"rpadd":[.799,.466],"rlplate":[.116,.646],"rlstub":[.485,.644],"rlcab":[.85,.46]}
						for e in node.spots:
							if places.has(e.id): e.at=places[e.id]
							if e.id=="rktray": e.tool="weigh"
							elif e.id in g.slip.RIBBONS or g.slip.local_jobs.known(e.id): e.tool="slip"
				node["route_title"]=selected.title
				node["route_policy"]=selected.policy
				insert.append(node)
			insert.append({"type":"return","bg":bg,"loc":loc,"music":music,"id":"return"})
	if ch in ["044","047","048"] and insert.size()>0:
		var venue=beats[place-1].get("loc",src.loc)
		var hall=beats[place-1].get("bg",src.bg)
		var away=false
		for page in insert:
			if page.type=="return":
				if late_trip:
					page.bg=hall
					page.loc=venue
					page.erase("music")
				continue
			hall=page.get("bg",hall)
			venue=page.get("loc",venue)
			away=away or page.has("arc_title") or page.has("route_title")
			var when="夜间" if venue.ends_with("夜间客房") else ("入夜" if away else "傍晚")
			page.merge({"time":when,"recover_room25":[hall,venue,src.date,when]})
		if not late_trip and away:
			var recall=beats[place].duplicate(true)
			recall.time="稍早 · "+recall.time
			recall.recover_room25[3]=recall.time
			beats[place]=recall
	for i in range(insert.size()): beats.insert(place+i,insert[i])
	forks.splice(s,src,beats,place,insert.size())
	if ch=="050":
		for page in beats:
			if page.get("reunion","")=="i43":
				var stop="槐安 · 第七墓园新账实地复核"
				page.merge({"bg":"garden","loc":stop,"time":"傍晚","recover_room25":["garden",stop,src.date,"傍晚"]})
	if ch=="030" and delayed in [0,1,2]:
		# Locate the hand-off by source cue, after any other splice. The
		# consequent message is still credited to the original commission.
		var job=sets["027"].options[delayed]
		for i in beats.size():
			if beats[i].get("wardrobe","")=="receipt":
				beats.insert(i+1,{"type":"talk","key":"callback","cue":"signal","lines":job.later,
					"callback":"027","headline":job.title,"queued25":true,
					"recover_room25":["ward","深井 · 生活区医疗室","11842.12.26","清晨"]})
				break
	var seam=beats.size()
	g.letters.splice(s,beats)
	if ch in ["033","037"] and beats.size()>seam:
		var at_mail=beats[seam]
		var when="晚间" if ch=="037" else ("午间" if mail_break else "稍早 · 午间")
		for idx in range(seam,beats.size()):
			var page=beats[idx]
			page.merge({"bg":at_mail.bg,"loc":at_mail.loc,"time":when,"date":src.date,
				"recover_room25":[at_mail.bg,at_mail.loc,src.date,when],"daylight25":true})
			if ch=="037":page["at_cot25"]=true
		if mail_break:
			# Make use of the interval before the return arrives. Preserve
			# pre-0.25 offsets if the chapter was started on an earlier build.
			var wait_begin=0
			for idx in seam:
				if beats[idx].get("dispatch_hold25",false):wait_begin=idx+1
			assert(wait_begin>0 and wait_begin<seam)
			beats=beats.slice(0,wait_begin)+beats.slice(seam)+beats.slice(wait_begin,seam)
	if ch=="028":
		var bridge=-1
		for idx in seam:
			if beats[idx].get("shaft25","")=="tape":bridge=idx
		assert(bridge>=0)
		for idx in range(seam,beats.size()):
			var page=beats[idx]
			if page.get("id","")=="mail3":continue
			var time_of_day="傍晚" if before_bridge else "稍早 · 傍晚"
			var site="深井 · 生活区日照厅"
			var backdrop=page.get("bg","deep")
			page.merge({"bg":backdrop,"loc":site,"date":src.date,"time":time_of_day,
				"recover_room25":[backdrop,site,src.date,time_of_day],"daylight25":true})
		if before_bridge:
			# Recompile after accept / decline without disturbing the active
			# prefix. A cold load with the old layout is keyed separately.
			beats=beats.slice(0,bridge)+beats.slice(seam)+beats.slice(bridge,seam)
	if ch=="050" and alt>=-1:
		beats.append({"type":"route","id":"appeal_event","ask":"退修库找到了迟到的封箱。要改签返程船，回站里核验吗？","options":[],"time":"入夜","recover_room25":["orbit","槐安 · 返程船舷窗",src.date,"入夜"]})
		if alt==0: beats.append_array(rare["050post"].beats)
	if ch=="100" and endings.has(end):
		var post=endings[end]
		beats.append({"type":"talk","key":"ending","bg":post.bg,"loc":"尾声   /   "+post.title,"music":"after","cue":"bell","lines":post.lines,"headline":post.title})
	cache[stamp]=beats
	return beats

func extend(s):
	if s.chapter=="050" and not s.flags.has("050.appeal_event") and director.eligible(s):
		s.flags["050.appeal_event"]=-1
		return true
	if s.chapter=="100" and s.director.end=="":
		var score=director.score(s)
		s.director.end="rare" if s.director.gate else Director.KEYS[int(score.rank[0])]
		score["decision"]=s.director.end
		s.director.record.append(score)
		return true
	return false

func launch(b):
	var s=g.s
	s.mode="route"
	if b.get("group","")=="fork":
		forks.offer(b)
		return
	if b.id in ["appeal_event","episode"] or b.get("group","")=="mail":
		s.temp.rank=[0,1]
	else:
		s.temp.pred=director.score(s)
		s.temp.rank=s.temp.pred.rank.duplicate()
		s.temp.rank.erase(3)
	g.sound.fx("prompt")

func choose(index):
	var s=g.s
	var b=g.flow.active()
	if s.mode!="route" or index<0 or index>(3 if b.id=="rr" else 1): return
	g.branches.store_point()
	if b.get("group","")=="mail":
		g.letters.respond(b,index)
		return
	if b.get("group","")=="fork":
		forks.accept(b,index)
		return
	var is_gate=b.id=="appeal_event"
	if index<0 or index>(1 if is_gate or b.id=="episode" else 3): return
	var label=""
	if b.id=="episode":
		s.arches[b.arc]="a" if index==0 else "decline"
		label=("接下长案 · " if index==0 else "婉拒 · ")+b.title
	elif is_gate:
		Appeal.accept(s,index)
		label="核对迟到的封箱" if index==0 else "乘原班船离港"
	else:
		s.flags[s.chapter+".rr"]=index
		s.director.visits+=1
		var rec=s.temp.pred.duplicate(true)
		rec.decision=index
		s.director.record.append(rec)
		if index<3:
			invitations.learn(s,b.options,index,false,rec.mass)
			label=b.options[index].title
			s.director.route_count+=1
		else: label="保留时间，未接委托"
		director.mark(s,"",0,index)
	var tags=[]
	if b.id=="episode": tags=["接下委托","婉拒"]
	elif is_gate: tags=["下船复核","乘原班船离港"]
	else:
		for op in b.options: tags.append(op.title)
		tags.append("不接委托")
	g.flow.record_decision(b,index,b.get("title",b.ask),label,0,tags,{"arc":b.get("arc",""),"group":b.id})
	s.log.append(["改道" if is_gate else "委托",label,s.loc])
	g.sound.fx("link")
	g.flow.next()

func draw_route(b):
	if g.stage.response.inlet(b):return
	if b.get("group","")=="mail":
		g.letters.draw_offer(b)
		return
	if b.get("group","")=="fork":
		forks.draw(b)
		return
	var s=g.s
	var t=s.temp
	var is_gate=b.id=="appeal_event"
	if b.id=="episode":
		txt("LONG CASE    /    支路调查",114,182,19,MINT,"bold")
		fit(b.title,109,268,1386,48,PAPER,"title")
		para(b.ask,115,363,1228,26,41,PALE,"serif",3)
		ln(161,542,1307,542,LINE,1.5)
		for i in range(3):
			var x=162+i*571
			dia(x,542,15,DEEP)
			dia(x,542,10,MINT if i==0 else SUN,i==0)
			txt(["受理","回访","验收"][i],x-24,507,21,PAPER,"bold")
			txt("CH. "+threads[b.arc].at[i],x-40,597,16,MINT,"mono")
		txt("接案后会有两次后续调查。每次选择都将改变后面的现场。",118,715,22,DIM)
		pill("route:0","接下委托",873,684,291,69,true,true,23)
		pill("route:1","婉拒",1192,684,250,69,false,true,23)
		return
	if is_gate:
		g.stage.directing.homepass(-1,3.4)
		gradient(0,0,805,H,fade(DEEP,.96),fade(DEEP,.9),true)
		gradient(805,0,212,H,fade(DEEP,.9),fade(DEEP,0.),true)
		ln(111,218,177,218,SUN,3.)
		txt("二号舱    /    离港前最后一次改签",196,225,22,SUN,"bold")
		para(b.ask,109,307,655,32,47,PAPER,"heading",2)
		para("封箱的签收记录缺了一段。保全只延到今晚，赶去核验就得换一班船。乘原班船走，今晚就查不成了。",109,441,650,23,37,PAPER,"ui",3)
		para("改签后可以先看五份材料。校过站钟，问过经手人，再决定异议该怎么写。",109,573,650,22,35,MINT,"ui",2)
		pill("route:0","下船复核",109,681,301,74,true,true,24)
		pill("route:1","乘原班船离港",441,681,314,74,false,true,24)
		return
	txt("DISPATCH     /     港区联络",117,164,17,MINT,"bold")
	fit(b.ask,113,229,1364,31,PAPER,"heading")
	for rank in range(3):
		var n=int(t.rank[rank])
		var o=b.options[n]
		var x=115+461*rank
		var y=282.
		var hot=hit("route:"+str(n),x,y,444,352)
		if hot and g.cfg.motion: y-=4
		var col=route_colors[n]
		var hue=PAPER if hot else DARK
		rect(x,y,444,352,hue)
		rect(x,y,444,4,col if not hot else INK)
		var fg=INK if hot else PAPER
		var shade=LINE if hot else col
		var abbr=motifs[n]
		txt("0"+str(n+1)+"    /    "+abbr,x+32,y+50,16,shade,"mono")
		if rank==0:
			rect(x+303,y+22,112,38,col)
			center("推荐先查",x+303,y+48,112,17,INK,"bold")
		fit(o.title,x+30,y+121,382,29,fg,"heading")
		para(o.lead,x+31,y+173,373,20,32,LINE if hot else PALE,"ui",3)
		ln(x+32,y+272,x+408,y+272,fade(shade,.47))
		txt(card_names[n],x+32,y+316,18,shade,"bold")
		arrow(x+388,y+310,shade,1.13)
	para("这趟只能接一份。办完后回到原处，随后的联络会告诉你当事人的去向。",117,702,965,21,33,PALE)
	txt("本机根据取证和选择推荐。可自由改选，所有线索仍按事实核验。",117,750,18,DIM)
	pill("tree","查看决策树",115,788,209,54)
	pill("route:3","不接委托，继续调查",1168,695,309,65,false,true,20)

func recommend(b):
	var score=director.score(g.s)
	var chosen=0
	for i in range(b.style.size()):
		if score.mass[int(b.style[i])]>score.mass[int(b.style[chosen])]: chosen=i
	return {"choice":chosen,"estimate":score}

func arc_choice(b,i):
	var s=g.s
	var decision=s.temp.estimate
	decision["decision"]=int(b.style[i])
	decision["arc"]=b.arc
	decision["label"]=b.options[i].label
	s.director.record.append(decision)
	s.arches[b.arc]=b.node_id+str(i)
	director.mark(s,"",0,int(b.style[i]))


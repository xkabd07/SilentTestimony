extends RefCounted
# The same player can leave these passages untaken. Optional observations never enter
# the mandatory evidence pool and cannot decide a person's legal identity.
var g
var atlas={}
var lane
var desk
var stands={}
const OUT=["","loft","morgue","lab"]
const REPLIES={"valve":"1","after_lu":"2","closing":"3"}
const STEM=["","apartment","clinic","stacks"]
const COLORS=["","笔记里有一处双响","有一截迎光片没照全","空夹有两只同向的耳"]
const SOURCES=["","卧室与窗下","迎光架与门柱","空夹与回托"]

func _init(game):
	g=game
	atlas=g.files.normalized(g.files.read_json("res://data/interiors.json"))
	stands=g.files.read_json("res://data/stands.json")
	lane=preload("res://world/annex.gd").new(g)
	desk=preload("res://world/resonance.gd").new(g)

func active(): return not g.s.get("annex",{}).is_empty()
func roaming(): return active() and g.s.get("mode","")=="field"
func cur(): return atlas[str(int(g.s.annex.id))]
func number(): return int(g.s.annex.id) if active() else 0
func preview(id): return atlas.get(str(id),{})
func actor(): return cur().agents[int(g.s.annex.pilot)] if active() else ""
func who(idx): return g.flow.names.get(cur().agents[int(idx)],cur().agents[int(idx)])
func low(): return actor()=="s"
func in_room(): return active() and g.s.annex.inside
func regular(): return roaming() and not in_room()

func bounded(value,low_value,high_value):
	return typeof(value) in [TYPE_FLOAT,TYPE_INT] and is_finite(value) and value>=low_value and value<=high_value

func known_set(items,allowed):
	if not items is Array: return false
	var taken=[]
	for i in items:
		if typeof(i)!=TYPE_INT or i not in allowed or i in taken: return false
		taken.append(i)
	return true

func progress_ok(k,a):
	if not atlas.has(k) or not a is Dictionary: return false
	for key in ["egg","door"]:
		if typeof(a.get(key))!=TYPE_BOOL: return false
	if a.get("choice",-2) not in [-1,0,1] or typeof(a.choice)!=TYPE_INT: return false
	if not known_set(a.get("seen"),[0,1,2]) or not a.get("pairs") is Array: return false
	var accepted=false
	var used=[]
	for pair in a.pairs:
		if typeof(pair)!=TYPE_STRING or not atlas[k].links.has(pair) or pair in used: return false
		if int(pair[0]) not in a.seen or int(pair[1]) not in a.seen: return false
		used.append(pair)
		accepted=accepted or atlas[k].links[pair].good
	if a.door and not accepted: return false
	if a.choice!=-1 and not a.door: return false
	return not a.has("linked") or a.linked==accepted

func history_ok(s):
	var old=s.get("explored",{})
	if not old is Dictionary: return false
	for k in old:
		var a=old[k]
		if typeof(k)!=TYPE_STRING or not progress_ok(k,a): return false
		if typeof(a.get("replied"))!=TYPE_BOOL or (a.replied and a.choice<0): return false
	return true

func valid(s):
	var a=s.get("annex",{})
	if s.get("chapter","")!="001" or not a is Dictionary or a.get("id",0) not in [1,2,3]: return false
	if typeof(a.id)!=TYPE_INT or not progress_ok(str(a.id),a): return false
	if not s.get("temp") is Dictionary or not s.temp.get("seen") is Array or not s.temp.get("pending") is String: return false
	if not bounded(s.get("stage_x"),0.,1.) or typeof(s.get("beat"))!=TYPE_INT: return false
	for key in ["inside","linked","lit","brought","seat","east","alternate"]:
		if typeof(a.get(key))!=TYPE_BOOL: return false
	for key in ["key","next","note","entry","back","stage"]:
		if typeof(a.get(key))!=TYPE_STRING: return false
	for key in ["pilot","look","room","step","hand","pick","carry"]:
		if typeof(a.get(key))!=TYPE_INT: return false
	if not known_set(a.get("test"),[0,1]) or not a.get("extra") is Array: return false
	if not a.get("position") is Array or a.position.size()!=2: return false
	for x in a.position:
		if not bounded(x,0.,1.): return false
	if not bounded(a.get("angle"),-1.31,1.31) or not bounded(a.get("inset"),0.,1.) or not bounded(a.get("depth"),0.,1.): return false
	if a.pilot not in [0,1] or a.look not in [-1,0,1,2] or a.hand not in [-1,0,1] or a.pick not in [-1,0,1,2]: return false
	if a.room not in [0,1,2,3] or a.step not in [0,1,2,3] or a.inside!=(a.room==3): return false
	if (a.inside or a.seat) and not a.door: return false
	if a.choice!=-1 and not a.seat: return false
	if a.door and not a.brought: return false
	if a.stage=="door" and (not a.linked or not a.brought or a.inside or a.door): return false
	if a.stage=="inspect" and (a.look==-1 or a.inside): return false
	if a.stage=="decide" and (a.choice!=-1 or not a.inside or not a.seat): return false
	if a.stage=="join" and (a.inside or a.seen.is_empty()): return false
	if a.stage=="talk" and (s.get("mode")!="talk" or s.get("after")!="annex"): return false
	if (a.stage in ["inspect","join","door","decide"])!=(s.get("mode")=="annex"): return false
	if a.stage not in ["field","inspect","join","door","decide","talk"]: return false
	if a.next not in ["field","door","decide","return","join","back_to_view",""]: return false
	if s.get("mode") not in ["field","annex","talk","bench"]: return false
	var seq=g.routes.compile(s)
	if s.beat<0 or s.beat>=seq.size(): return false
	var b=seq[s.beat]
	if a.id==3 and b.get("id","")!="contract": return false
	if a.id<3 and (b.type!="field" or b.get("bg","")!=OUT[a.id]): return false
	return true

func empty_visit(n,start_name):
	return {"id":n,"inside":false,"pilot":0,"room":0,"depth":.48,"stage":"field","seen":[],"pairs":[],"choice":-1,"egg":false,"linked":false,"look":-1,"extra":[],"key":"","next":"","test":[],"step":0,"lit":false,"angle":.0,"hand":-1,"pick":-1,"note":"","door":false,"alternate":false,"brought":false,"seat":false,"position":[.155,.228],"inset":0.,"carry":0,"east":false,"back":"","entry":start_name}

# 0.18 could play the narrow map. Only the two *currently occupied* fields
# have an equivalent beat. A missed visit is not evidence of any decision.
func restore_018(s):
	if s.chapter!="001" or s.mode not in ["field","bench","talk"]:return false
	if not s.get("annex",{}).is_empty() or not s.get("partner",{}).is_empty() or not s.get("walk",{}).is_empty():return false
	var seq=g.routes.compile(s)
	if s.beat<0 or s.beat>=seq.size():return false
	var b=seq[s.beat]
	var n=OUT.find(b.get("bg",""))
	if n not in [1,2] or b.type!="field" or s.bg!=OUT[n] or str(n) in s.get("explored",{}):return false
	if not s.temp.get("seen") is Array or not s.temp.get("pending") is String:return false
	if not bounded(s.get("stage_x"),0.,1.) or not bounded(s.director.get("extra"),0,100000):return false
	var last=s.temp.pending
	# Gauge.enter already left the apartment. Its old talk/bench saves share
	# the field's beat, but its successor must advance outside the annex.
	if n==1 and (last=="leak" or s.bag.get("tool","") in ["gauge","valve"] or "三号接头" in s.loc):return false
	var room_ids=[]
	for spot in b.spots:
		if lane.MARKS.has(spot.id):room_ids.append(spot.id)
	if last!="" and last not in room_ids:return false
	var visited={}
	for claim in s.temp.seen:
		if claim not in room_ids or visited.has(claim):return false
		visited[claim]=true
	if last=="" and not s.temp.seen.is_empty():last=s.temp.seen.back()
	var a=empty_visit(n,b.get("loc",s.loc))
	var place=[.0,.117,.092][n]
	if last!="":
		place=lane.coord(lane.MARKS[last])[0]
		place=clampf(place+(.045 if place<.5 else -.045),.06,.94)
	a.position=[place,place+(.064 if place<.5 else -.064)]
	a.room=clampi(floori(3.*place),0,2)
	# Do all structural checks on a private candidate. Never erase a valid slot.
	var candidate=s.duplicate()
	candidate.annex=a
	candidate.stage_x=place
	if not valid(candidate):return false
	s.annex=a
	s.stage_x=place
	s.director.extra+=4
	if s.mode=="field":s.loc=atlas[str(n)].place+"   /   "+atlas[str(n)].rooms[a.room].name
	print("RESTORED MAP 0.18 ",n," · ",s.mode," · ",s.temp.seen.size()," observations")
	return true

# Some 0.19 snapshots of a 0.18 room were made after walking to the
# coupling, with the apartment still attached to the same beat. Validation
# must use the ORIGINAL signature before detaching that stale room. Keep
# any real visit, never grant an observation for an unvisited room.
func finish_old_coupling(s):
	var a=s.get("annex",{})
	if s.chapter!="001" or s.mode not in ["talk","bench"] or a.get("id",0)!=1 or a.get("inside",true):return false
	if a.stage!="field" or s.bag.get("tool","")!="gauge" or not "三号接头" in s.loc:return false
	if not s.has("explored"):s.explored={}
	if not s.explored.has("1") and (not a.seen.is_empty() or a.door or a.egg or a.choice>=0):
		s.explored["1"]={"choice":a.choice,"seen":a.seen.duplicate(),"pairs":a.pairs.duplicate(),"egg":a.egg,"door":a.door,"replied":false}
	s.erase("annex")
	s.stage_x=.47
	s.facing=1
	return true

func begin(n):
	var s=g.s
	var key=str(n)
	if not atlas.has(key):
		push_error("Cannot enter connected area %s. Missing interiors entry."%key)
		return false
	for suffix in ["a","b","c","d"]:
		if not g.has_tex("annex"+key+suffix):
			push_error("Missing connected area art annex"+key+suffix)
			return false
	if not stands.has("echoitem"+key) or not stands.has("echoextra"+key):
		push_error("Missing atlas regions for connected area "+key)
		return false
	if n==3:
		s.temp={"seen":[],"pending":"","goal":"到中央阅览台核验 · 两端可查封签"}
	if not s.has("explored"): s.explored={}
	s.annex=empty_visit(n,s.loc)
	s.stage_x=[0.,.117,.092,.136][n]
	s.annex.position=[s.stage_x,minf(.925,s.stage_x+.062)]
	s.facing=1
	s.other=""
	s.shot=""
	s.erase("remote")
	s.director.extra+=4
	lane.reset()
	desk.reset()
	lane.locate()
	speak("entry",cur().entry,"field")
	g.checkpoint()
	return true

func restored():
	if not g.s.has("explored"): g.s.explored={}
	lane.reset(true)
	desk.reset()

func field_data():
	var s=g.s
	var a=s.annex
	var c=cur()
	var targets=[]
	var goal=s.temp.get("goal","")
	var title=""
	if a.inside:
		goal=c.secret.name+"  /  "+("回到外间" if a.choice>=0 else "走近"+c.secret.keepsake+"，看看这里留给了谁")
		title="回到外间"
		targets.append({"id":"e_keepsake","name":c.secret.keepsake,"at":lane.KEEPSAKE[a.id],"side":true,"optional":true})
		targets.append({"id":"e_back","name":"返回"+c.rooms[c.secret.door].name,"at":lane.RETURN[a.id],"side":true,"optional":true,"plain":true})
	else:
		if a.id<3:
			var b=g.routes.compile(s)[int(s.beat)]
			title=b.get("exit","离开")
			for spot in b.spots:
				var e=spot.duplicate()
				e.at=lane.coord(lane.MARKS[spot.id])
				targets.append(e)
		else:
			title="上台核验"
			for id in ["ledger_ship","ledger_lu","read_dental"]:
				var index=["ledger_ship","ledger_lu","read_dental"].find(id)
				targets.append({"id":id,"at":lane.coord(lane.MARKS[id]),"name":["船医原件封签","乔氏批次保管匣","走到阅览台"][index],"optional":index<2,"desk":true})
		for i in range(3):
			var r=c.rooms[i]
			var point=lane.coord([i,lane.ITEM[a.id][i][0],lane.ITEM[a.id][i][1]])
			targets.append({"id":"e_obs"+str(i),"name":r.item if i in a.seen else r.action if r.agent==a.pilot else r.item,"optional":true,"at":point,"side":true,"index":i})
		if not a.egg:
			var eq=lane.EGG[a.id]
			targets.append({"id":"e_egg","name":c.egg.action,"at":lane.coord([c.egg.room,eq[0],eq[1]]),"side":true,"egg":true,"optional":true})
		if a.linked:
			var door=lane.DOOR[a.id]
			targets.append({"id":"e_door","name":("进入"+c.secret.name) if a.door else c.secret.device,"at":lane.coord([c.secret.door,door[0],door[1]]),"side":true,"optional":true,"plain":true})
	return {"type":"field","goal":goal,"exit":title,"spots":targets}

func speak(key,lines,follow):
	var s=g.s
	s.annex.stage="talk"
	s.annex.key=key
	s.annex.next=follow
	s.key="room_"+key
	s.shot=""
	s.other=""
	g.flow.talk(lines,"annex")
	g.checkpoint()

func shot():
	var s=g.s
	if not active() or s.after!="annex": return
	var f=cur().still
	if f.section!=s.annex.key: return
	if s.line==f.line: g.flow.set_shot("echocg"+str(s.annex.id))
	elif s.line==f.line+f.count:
		s.shot=""
		g.fade_cut(.25)

func finish_talk():
	var s=g.s
	var a=s.annex
	match a.next:
		"door": view("door")
		"decide": view("decide")
		"return": leave_nook()
		"join": view("join",true)
		"back_to_view": view("inspect",true)
		_: resume()

func resume():
	var s=g.s
	var a=s.annex
	a.stage="field"
	a.pick=-1
	a.note=""
	s.shot=""
	s.other=""
	s.temp.pending=""
	s.mode="field"
	s.bag={}
	s.key=""
	desk.reset()
	g.reset_focus()
	g.stage.puppet.stop()
	g.stage.approaching=""
	g.stage.target=-1
	g.stage.walking=false
	g.stage.field_age=0.
	g.fade_cut(.19)
	g.checkpoint()

func view(what,continued=false):
	var s=g.s
	var a=s.annex
	g.stage.target=-1
	g.stage.approaching=""
	g.stage.walking=false
	g.stage.puppet.stop()
	g.guide.show_tip=""
	s.mode="annex"
	a.stage=what
	if not continued:
		a.test=[]
		a.pick=-1
		a.step=0
		a.lit=false
		a.angle=0.
		a.carry=0
		a.hand=-1
		a.east=false
		a.note=""
		a.inset=0.
		if what=="door" and a.id==2: a.angle=-.8
	desk.reset()
	g.reset_focus()
	g.fade_cut(.19)
	g.checkpoint()

func take_over():
	if not roaming(): return
	var s=g.s
	var a=s.annex
	var c=cur()
	var id=actor()
	if a.inside and not a.seat: return
	a.position[a.pilot]=s.stage_x
	a.pilot=1-a.pilot
	var x=a.position[a.pilot]
	s.stage_x=clampf(x,.045,.955)
	s.facing=1 if s.stage_x<a.position[1-a.pilot] else -1
	g.stage.reset_scene()
	lane.switching()
	g.reset_focus()
	lane.locate()
	g.sound.fx("scan",.48,.87 if low() else 1.15)
	if not a.alternate:
		a.alternate=true
		speak("alternate",c.alternate,"field")
	else:
		g.notify(who(a.pilot)+"   /   "+c.eyes[a.pilot])
		g.fade_cut(.23)
	g.checkpoint()

func inspect(e):
	var s=g.s
	var a=s.annex
	var c=cur()
	var id=e.id
	if low() and not e.has("side"):
		g.notify("贴地脚座只能听振。按 R 交还白序，再查这处。")
		return true
	if not e.has("side") and a.pilot==1:
		# The investigator handling the original is still Bai, even when the
		# supporting specialist has found the item first.
		g.notify("原件由白序经手。按 R 交给他。")
		return true
	if id.begins_with("e_obs"):
		var i=e.index
		var r=c.rooms[i]
		a.look=i
		if i in a.seen: view("inspect")
		elif r.agent!=a.pilot:
			g.notify("切换视角   R    /    "+who(r.agent)+" · "+c.eyes[r.agent])
			speak("surface",r.surface,"field")
		else:
			view("inspect")
		return true
	if id=="e_egg":
		if not a.egg:
			a.egg=true
			g.files.earn("glint")
			keep("egg",c.egg.name,c.egg.note)
			s.director.discovered+=1
			speak("egg",c.egg.lines,"field")
		return true
	if id=="e_door":
		if not a.linked: return true
		if a.door: enter_room()
		elif a.brought: view("door")
		else:
			a.brought=true
			speak("threshold",c.secret.before,"door")
		return true
	if id=="e_keepsake":
		if a.choice>=0:
			g.notify(c.secret.note)
		elif a.seat: view("decide")
		else:
			a.seat=true
			speak("secret",c.secret.after,"decide")
		return true
	if id=="e_back":
		leave_nook()
		return true
	if id=="read_dental":
		exit_all()
		g.flow.next()
		return true
	if id in ["ledger_ship","ledger_lu"]:
		if id not in s.temp.seen:
			s.temp.seen.append(id)
			var left=id=="ledger_ship"
			g.flow.obtain({"id":id,"name":e.name,"kind":"保管","source":"附件库 · "+("左" if left else "右")+"架","note":"船医封匣在自己的承托架上。布脊封签完整，可把签章页送阅览台核验。" if left else "法医送验件与乔氏账页分匣保管。对照时保留各自来处，不能先混作一份。"})
		g.open_note(id)
		return true
	return false

func record_observation():
	var s=g.s
	var a=s.annex
	var i=a.look
	if i in a.seen: resume(); return
	if i<0 or i>2 or a.pilot!=cur().rooms[i].agent: return
	var r=cur().rooms[i]
	a.seen.append(i)
	s.temp.seen.append("e_obs"+str(i))
	s.director.discovered+=1
	g.flow.obtain({"id":"room%d_%d"%[a.id,i],"name":r.item,"kind":"走访","note":r.note,"source":r.name+" · "+who(a.pilot),"person":who(a.pilot),"certainty":"亲自观察"})
	keep("obs"+str(i),r.item,r.use,false)
	speak("discovery",r.lines,"field")

func link(i,j):
	var s=g.s
	var a=s.annex
	if i not in a.seen or j not in a.seen or i==j: return
	var key=str(mini(i,j))+str(maxi(i,j))
	var info=cur().links[key]
	a.pick=-1
	a.note=info.note
	if key not in a.pairs:
		a.pairs.append(key)
		s.log.append(["走访",info.name+"   /   "+info.note,s.loc])
		var pref="room%d_"%a.id
		g.cases.file_pair(pref+str(i),pref+str(j),info.name,info.note,true)
		if info.good:
			a.linked=true
			s.director.checks+=1
			g.files.earn("byway")
			g.sound.fx("link")
		else: g.sound.fx("paper")
		speak("pair"+key,info.lines,"field" if info.good else "join")
	else:
		g.notify(info.name)
	g.checkpoint()

func enter_room():
	var s=g.s
	var a=s.annex
	a.door=true
	a.inside=true
	a.pilot=0
	a.depth=.36
	a.room=3
	a.position=[.305,.787]
	s.stage_x=a.position[0]
	s.facing=1
	g.stage.reset_scene()
	lane.reset()
	s.loc=cur().place+"  /  "+cur().secret.name
	g.sound.fx("shift",.56)
	resume()
	lane.arrive=1.
	g.fade_cut(.54)

func leave_nook():
	var s=g.s
	var a=s.annex
	var door=lane.DOOR[a.id]
	a.inside=false
	a.room=cur().secret.door
	a.depth=.71
	a.pilot=0
	var x=(a.room+door[0])/3.
	a.position=[x-.021,x+.041]
	s.stage_x=a.position[0]
	s.facing=-1
	g.stage.reset_scene()
	lane.reset()
	lane.locate()
	resume()
	lane.arrive=.68
	g.fade_cut(.34)

func keep(part,title,description,alert=true):
	var s=g.s
	var code="A"+str(number())+part
	if not g.files.profile.has("cabinet"): g.files.profile.cabinet={}
	g.files.profile.cabinet[code]=true
	g.files.dirty=true
	if alert:
		s.log.append(["珍藏",title+" · "+description,s.loc])
		g.notify("珍藏  /  "+title)
		g.sound.fx("clue")

func decide(i):
	var s=g.s
	var a=s.annex
	if not a.inside or not a.seat or a.choice>=0 or i not in [0,1]: return
	var q=cur().secret
	var opt=q.options[i]
	g.branches.store_point()
	var tag="nook"+str(a.id)
	g.routes.invitations.learn(s,q.options,i)
	g.routes.director.mark(s,"001."+tag,i,int(opt.policy))
	g.flow.record_decision({"id":tag,"type":"annex"},i,q.ask,opt.label,0,[q.options[0].label,q.options[1].label],{"tag":q.name})
	s.flags["001."+tag]=i
	s.log.append(["选择",opt.label,s.loc])
	a.choice=i
	keep("special",q.keepsake,q.note)
	g.files.earn("door"+str(a.id))
	speak("decision",opt.lines,"return")

func exit_all():
	if not active(): return
	var s=g.s
	var a=s.annex
	s.explored[str(a.id)]={"choice":a.choice,"seen":a.seen.duplicate(),"pairs":a.pairs.duplicate(),"egg":a.egg,"door":a.door,"replied":false}
	s.loc=a.entry
	s.erase("annex")
	s.other=""
	s.stage_x=.47
	s.facing=1
	g.stage.reset_scene()
	desk.reset()
	g.checkpoint()

func reply(key):
	if not REPLIES.has(key) or g.s.chapter!="001": return false
	var code=REPLIES[key]
	var s=g.s
	var event=s.get("explored",{}).get(code,{})
	if event.get("choice",-1)<0 or event.get("replied",false): return false
	event.replied=true
	var dest=atlas[code].secret.options[int(event.choice)]
	s.key="visit_"+code
	s.other=""
	s.log.append(["回访",dest.title,s.loc])
	if code=="3": s.loc="锚检站  /  附件库外廊"
	g.flow.talk(dest.later)
	g.checkpoint()
	return true

func hint(deep):
	var a=g.s.annex
	var d=cur()
	if g.s.mode=="annex":
		if a.stage=="decide": return d.secret.ask
		if a.stage=="door": return d.secret.aim if not deep else ["","上口只有气流。试过两处后，向上拨动下口木舌。","让琥珀层朝外，转到两截半弧在白色缺口接成一笔，沿亮线拨帘。","先垫平左边的空夹，滑向右侧。不放开底托，叫对面的手接住，最后松开原手。"][a.id]
		if a.stage=="inspect": return d.rooms[a.look].note if deep else "直接操作物件，对比两处的反应。观察可以重复。"
		if a.stage=="join": return ("试着联系"+SOURCES[a.id]+"。") if deep else "把一件观察拖到另一件。也能依次点选。排除有用，缺证时可以回到原地。"
	if a.inside: return "上前看一看"+d.secret.keepsake+"。在里面的决定会改变稍后的回访。"
	if deep and not a.linked: return "沿房间看物件，观察者不同，能摸到的地方也不同。"+SOURCES[a.id]+"之间有什么联系？"
	if a.linked and not a.door: return "沿着"+d.rooms[d.secret.door].name+"的暗口进入深处，线索在自己的笔记里。"
	return ["","按 D 往右走，或点击下方的厨房。点滴水处，让住舱智核扫一遍管线。","白序可直接查看三处必查物。另有三处公用样件，谭峻能看到外廊的一面。","走到中央阅览台开始主案核验。两侧另有可供试手的空件，按 R 可以换纪行舟。"][a.id]

extends RefCounted
# Legacy slots are checked in memory. Never modify the source slot on load.
var g
var aliases
func _init(game):
	g=game
	aliases=g.files.read_json("res://data/compat23.json")
func goal_ok(s,beat,stored,current):
	if current in ["","invalid"] or stored=="":return false
	if stored==current:return true
	if beat.is_empty() or stored.get_slice_count("/")!=current.get_slice_count("/"):return false
	var split=current.rfind("/")+1
	if stored.left(split)!=current.left(split) or current.length()!=split+12:return false
	var head=str(s.beat)+str(beat.type)+str(beat.get("id",""))+str(beat.get("key",""))
	if current.substr(split)!=(head+str(beat.get("goal",""))).sha256_text().left(12):return false
	for old in aliases.goals.get(beat.get("goal",""),[]):
		if stored.substr(split)==(head+old).sha256_text().left(12):return true
	return false
func speak(s):
	if s.mode!="talk" or s.dialogue.is_empty():return
	var code="\n".join(s.dialogue).sha256_text()
	var rows=aliases.lines.get(s.chapter,{}).get(code,aliases.lines.get("common",{}).get(code,[]))
	if rows.is_empty():return
	var cursor=s.line if s.dialogue.size()==rows.size() else 0
	var parts=rows[cursor].split("|",true,2)
	if parts.size()!=3:return
	s.line=cursor
	s.dialogue=rows.duplicate()
	s.who=g.flow.names_back.get(parts[0],parts[0])
	s.mood=parts[1]
	s.quote=parts[2]
	if s.who!="n":s.face[s.who]=s.mood
func checked(s,meta):
	var seq=g.routes.compile(s)
	var b=seq[s.beat] if s.beat>=0 and s.beat<seq.size() else {}
	var stored=meta.get("signature","")
	if not stored is String or stored=="":return false
	var special=false
	if s.has("examine"):
		var q=s.examine
		if not q is Dictionary or not q.get("id") is String:return false
		if q.id in ["001","pair"]:
			var probe=s.duplicate(true)
			if q.id=="pair":
				if s.get("loc")!="锚检站   /   侧窗下":return false
				probe.loc=g.handling.PLACES.pair
			var handle=g.handling.signature(probe,seq.size(),aliases.holding)
			if handle in ["","invalid"] or not stored.begins_with(handle+"/"):return false
			stored=stored.substr(handle.length()+1)
			g.handling.put_back(s)
			special=true
	var tool=s.bag.get("tool","")
	var pending=s.temp.get("pending","")
	if s.mode=="bench" and tool=="kept":
		if not old_kept(s,b):return false
		s.bag.kept={"type":pending,"count":0,"hang":[],"level":0,"shelf":-1,"version":23}
		s.bag.step=0
		s.bag.note=""
		special=true
	# Early v22 automated captures stored date bits without an order.
	# Recheck only the dates. Never infer which exhibit was handled first.
	if tool=="dental" and s.chapter=="001" and s.mode=="bench" and s.bag.get("step")==2 and s.bag.get("track")==[]:
		var seals=s.bag.get("seals")
		if seals is Dictionary and seals.get("v")==2 and seals.get("dates") in [1,2,3]:
			if not seals.dates is int or not seals.get("paired") is bool or seals.paired and seals.dates!=3 or not s.bag.get("placed") is Dictionary:return false
			for side in 2:
				if (seals.dates&(1<<side)) and not g.bench.dentistry.seals.full(s.bag,side):return false
			seals.dates=0
			seals.paired=false
			special=true
	var current=g.flow.signature(s)
	if not goal_ok(s,b,stored,current):return false
	if s.chapter=="001" and s.beat==2 and s.mode in ["bench","talk"]:
		if tool in ["gauge","valve"]:
			if pending!="leak" or not s.temp.get("seen") is Array or "leak" in s.temp.seen:return false
			if tool=="valve" and not g.gauge.supply.valid(s):return false
			if tool=="gauge" and not g.gauge.underside.valid(s):return false
			s.bag={"tool":"valve","step":0,"wrong":0.,"note":"","net":{"open":[true,true,false,false,true,true],"attempt":0,"old":-1,"why":-1,"seen":false,"leak":false}}
			s.mode="bench"
			s.loc="望津旧港区 · 白序家   /   三号接头"
			s.dialogue=[]
			s.line=0
			s.key=""
			s.quote=""
			s.shot=""
			s.after="next"
			special=true
		elif (pending=="homebook" and tool=="optic") or (pending=="heater" and tool=="air"):
			if s.get("annex",{}).get("id")!=1 or s.mode!="bench":return false
			s.bag={}
			s.temp.pending=""
			s.mode="field"
			special=true
	if b.get("type")=="field" and s.temp.has("goal"):s.temp.goal=b.goal
	if not s.has("examine"):speak(s)
	var updated=g.flow.signature(s)
	if updated in ["","invalid"]:return false
	meta.signature=updated
	meta["reopen23"]=special
	return true
func old_kept(s,b):
	if b.get("type")!="field" or not s.temp.get("seen") is Array:return false
	var w=s.bag
	var q=w.get("kept")
	var id=s.temp.get("pending","")
	if not q is Dictionary or not q.get("hang") is Array or q.hang.size()>2 or not w.get("step") is int:return false
	if q.get("type")!=id or {"plate":"039","hand":"097","shared":"100"}.get(id,"")!=s.chapter or id in s.temp.seen:return false
	if w.step<0 or w.step>{"plate":3,"hand":4,"shared":5}[id]:return false
	for k in ["count","level","shelf"]:
		if not q.get(k) is int:return false
	if q.count<0 or q.count>15 or (id!="hand" and q.count!=0) or (id=="hand" and w.step==4 and q.count!=15):return false
	if id!="shared":return q.hang.is_empty() and q.level==94 and q.shelf==-1
	if w.step<2 and q.level!=94 or w.step>=3 and q.level!=0:return false
	if w.step==2 and (absi(q.level)<=6 or q.level< -44 or q.level>108):return false
	if q.shelf!=(1 if w.step>=4 else -1) or w.step<4 and not q.hang.is_empty():return false
	if (w.step==5)!=(q.hang.size()==2):return false
	for i in q.hang.size():
		if q.hang[i] not in ["pale","deep"] or q.hang.find(q.hang[i])!=i:return false
	return true

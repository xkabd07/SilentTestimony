extends RefCounted
# Independently enumerate the packed routes, including the address variants.
# Only the entry position is staged. The same approach, stride, camera and
# inspection handlers as a normal player are exercised for every world object.
var g
var tape
var addresses
var scenes=[]
var subset=[]
var required_spots=0
var required_fields={}
var required_plates=[]
var step=0
var ix=-1
var point=0
var timeout=0
var sampled=false
var ref
var walk=0.
var last=0.
var take=""
var touchlog={"mixed":{},"pads":{},"states":[],"reg":.0,"invalid":0,"max_offset":.0,"waivers":[]}
var audit={"tablelens25":0,"bedtray25":0,"linkup25":0,"visits":0,"fields":{},"photos":0,"spots":0,"contacts":0,"looks":0,"worst_gap":.0,"exceptions":[],"lane":.0}
func _init(owner,game):
	g=game
	tape=owner
	tape.qa_start=Time.get_ticks_msec()
	tape.tests.rooms=audit
	audit.hand=touchlog
	g.cfg.motion=true
	g.cfg.help=false
	g.cfg.instant=true
	for arg in tape.args:
		if arg.begins_with("--focus-rooms="):subset=Array(arg.get_slice("=",1).split(",",false))
		if arg.begins_with("--plates="):
			var tag=arg.get_slice("=",1)
			if tag.is_valid_identifier():
				take=tag+"/"
				DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(tape.root+take))
	addresses=g.files.read_json("res://data/districts.json")
	for c in g.files.order:
		collect(c,g.files.books[c].beats,false)
		if g.routes.rare.has(c):collect(c,g.routes.rare[c].beats,true)
		if c=="050" and g.routes.rare.has("050post"):collect(c,g.routes.rare["050post"].beats,true,-2)
		if g.routes.sets.has(c):
			var options=g.routes.sets[c].options
			for n in options.size():collect(c,options[n].beats,false,n)
	for k in g.routes.threads:
		var arc=g.routes.threads[k]
		for m in arc.nodes:collect(arc.at[m.length()-1],arc.nodes[m].beats,false,-1,k,m)
	print("ROOMS registered visits ",scenes.size()," sample=",subset)
	if not subset.is_empty():audit["sample"]=subset

func collect(c,beats,rare,opt=-1,arc="",node=""):
	for b in beats:
		if b.type!="field" or not b.get("bg","") in addresses:continue
		if not addresses[b.bg].has(b.get("loc","")):continue
		var art=addresses[b.bg][b.loc]
		# Same registered room, different time of day or viewpoint.
		if c=="041":art={"northticket":"nightticket25","rolltest20":"nightroll25","ballotdoor25":"nightbooth25"}.get(art,art)
		if c=="053" and b.loc=="宁川 · 静水公寓门房":art="stillexit25"
		if c=="042" and b.has("watch_room25") and art=="fleetdesk25":art="fleetout25"
		if not subset.is_empty() and art not in subset:continue
		required_spots+=b.spots.size()
		required_fields[b.loc]=true
		if not art in required_plates:required_plates.append(art)
		scenes.append([c,b,rare,opt,arc,node,art])

func stop(reason):tape.fail("rooms "+str(ix)+" / "+str(point)+" : "+reason)
func enter():
	ix+=1
	if ix==scenes.size():
		if audit.spots!=required_spots or audit.visits!=scenes.size() or audit.fields.size()!=required_fields.size():stop("unexercised rooms");return
		if subset.is_empty() and (audit.fields.size()!=205 or audit.spots!=739 or audit.visits!=215):
			stop("layout changed "+str([audit.fields.size(),audit.visits,audit.spots]));return
		var handless=audit.tablelens25+audit.bedtray25+audit.linkup25
		if audit.contacts+audit.looks+handless!=audit.spots:stop("missing action");return
		if subset.is_empty() and [audit.tablelens25,audit.bedtray25,audit.linkup25]!=[296,16,12]:stop("inspection interface count changed");return
		if not audit.exceptions.is_empty():stop("reach "+str(audit.exceptions));return
		if subset.is_empty() and audit.looks<1:stop("no observation pose");return
		for id in subset:
			if not id in required_plates:stop("unknown illustration "+id);return
		tape.write_results()
		print("ROOMS PASS ",audit.visits," visits, ",audit.fields.size()," fields, ",audit.spots," points, ",audit.contacts," contacts, ",audit.looks," looks, ",handless," indirect, ",audit.exceptions.size()," exceptions, gap ",audit.worst_gap)
		tape.active=false
		g.shutdown()
		return
	ref=scenes[ix]
	var c=ref[0]
	var b=ref[1]
	g.flow.fresh(c)
	var s=g.s
	s.director.gate=ref[2]
	if ref[3]==-2:s.flags["050.appeal_event"]=0
	elif ref[3]!=-1:s.flags[c+".rr"]=ref[3]
	if ref[4]!="":s.arches[ref[4]]=ref[5]
	var pages=g.routes.compile(s)
	var seek=-1
	for n in pages.size():
		if pages[n].type=="field" and pages[n].get("loc","")==b.loc:seek=n
	if seek<0:stop("cannot stage "+c+" "+b.loc);return
	s.beat=seek
	s.mode="field"
	s.bg=b.bg
	s.loc=b.loc
	s.temp={"seen":[],"pending":"","goal":b.goal}
	var id=g.stage.residence(s.bg)
	if id!=ref[6] or not g.has_tex(id):stop("unresolved art "+id+" "+b.loc);return
	g.stage.reset_scene()
	g.stage.begin_field()
	g.reset_focus()
	audit.visits+=1
	var info={"plate":id,"ids":[],"chapter":c,"low":.0,"high":1.}
	audit.fields[b.loc]=info
	for item in b.spots:
		info.ids.append(item.id)
		info.low=maxf(info.low,item.at[1])
		info.high=minf(info.high,item.at[1])
	point=0
	step=1
	timeout=0
	print("WALK ROOM ",ix," ",c," ",b.loc," ",id)
func process():
	if step==0:enter();return
	timeout+=1
	if timeout>540:stop("stalled "+str(step));return
	if g.shell.panel!="":g.shell.back();return
	var s=g.s
	var art=ref[6]
	var b=ref[1]
	var id=b.spots[point].id
	var p=g.stage.puppet
	if step==1:
		if s.mode!="field":stop("not in field");return
		if timeout<3:return
		if point==0 and take!="":
			tape.snap(take+"floor_%03d_"%ix+art)
			audit.photos+=1
		# The object or its distinct ruler mark must be a reachable target.
		var action="spot:"+id
		var at=Vector2.INF
		for box in g.hots:
			if box[0]==action and g.at(box[1].get_center())==action:at=box[1].get_center();break
		if at==Vector2.INF:stop("no click area "+id+" "+s.loc);return
		last=s.stage_x
		g.stage.input(action,at)
		step=2
		sampled=false
		timeout=0
	elif step==2:
		audit.lane+=absf(s.stage_x-last)
		last=s.stage_x
		var desk_kind="tablelens25" if b.get("tablelens25",false) else "linkup25" if b.get("linkup25",false) else "bedtray25" if b.has("bedtray25") else ""
		if desk_kind!="":
			if p.inspection or g.stage.walking:stop("body on a desk "+s.loc);return
			if s.mode=="field":return
			audit[desk_kind]+=1
			sampled=true
		if not sampled and p.inspection and p.action>=p.span*.79:
			if not p.target_valid:return
			if b.spots[point].get("view_only",false) and (p.gesture!="look" or not p.sample.is_empty()):
				stop("touched protected original "+id+" "+s.loc);return
			if p.gesture=="look":audit.looks+=1
			elif not p.sample.is_empty() and p.sample.id=="inspect_"+id:
				audit.contacts+=1
				var d=p.sample
				var tag=d.contact_kind
				var cel=str(d.contact_cel)
				touchlog.mixed[tag]=touchlog.mixed.get(tag,0)+1
				touchlog.pads[cel]=touchlog.pads.get(cel,0)+1
				touchlog.reg=maxf(touchlog.reg,d.pad_error)
				if d.pad_error>.015 or (d.who=="articulation" and d.contact_cel<0) or tag=="look":
					touchlog.invalid+=1
					audit.exceptions.append([s.loc,id,d.pad_error,d.who,tag])
				if not d.safe:touchlog.waivers.append([s.chapter,id,d.miss])
				touchlog.states.append([s.chapter,art,id,b.spots[point].get("name",""),d.who,tag,d.contact_cel,snappedf(d.flex,.01),snappedf(d.terminal_angle,.002),snappedf(d.miss,.002)])
				audit.worst_gap=maxf(audit.worst_gap,absf(d.miss))
				if d.behind or absf(d.miss)>4.:audit.exceptions.append([s.loc,id,d.miss,d.behind,d.who])
			else:return
			sampled=true
			if take!="" and (not subset.is_empty() or point==0 or id in ["after","fold","rlglass","rkwheel","rllamp","intercom","school","jam","queue"]):
				tape.snap(take+"use_%03d_"%ix+art+"_"+id)
				audit.photos+=1
		if s.mode=="field":return
		if not sampled or s.temp.get("pending")!=id:stop("inspection missing "+str([id,art,s.mode,sampled]));return
		audit.spots+=1
		point+=1
		if point>=b.spots.size():step=0;return
		s.mode="field"
		s.temp={"seen":[],"pending":"","goal":b.goal}
		s.dialogue=[]
		s.bag={}
		s.key=""
		s.shot=""
		s.bg=b.bg
		s.loc=b.loc
		g.stage.begin_field()
		timeout=0
		step=1


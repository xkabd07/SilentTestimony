extends RefCounted
# Windowed fixture test of every reading. The harness jumps to a field (does not
# play through a chapter), then requires a real rendered, unobstructed hit box
# for each action. No QA fixture is used as continuous gameplay footage.
var g
var owner
var desk
var keys=[]
var ix=-1
var phase=0
var id=""
var e={}
var v={}
var wrong=0
var hits=0
var fragments=0
var branch=""
var displayed={}
var views={}
var take=""
var probe_phase=0
var trace_count=0
var readouts=0
var sample_stage=0
var still_step=-1
var cabinet_phase=0
var cabinet_time=0
var reject=0
var held_marks=0
var reviewed=0
var before_review={}
var started=false

func _init(tape,game):
	owner=tape
	g=game
	desk=g.bench.reading
	keys=desk.entries.keys()
	owner.qa_start=Time.get_ticks_msec()
	for arg in tape.args:
		if arg.begins_with("--plates="):
			var tag=arg.get_slice("=",1)
			if tag.is_valid_identifier():
				take=tag+"/"
				DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(tape.root+take))

func stop(message):
	owner.fail("inspector "+str(ix)+" "+id+" / "+str(phase)+" / "+message)

func locate(part):
	var name_="rc:"+part
	if part=="confirm":name_=part
	for loc in g.hots:
		if loc[0]!=name_:continue
		var box=loc[1]
		var p=box.get_center()
		if box.size.x<29. or box.size.y<32. or box.position.x<.0 or box.end.x>1600. or box.position.y<72. or box.end.y>899.:
			stop("unusable "+name_+" "+str(box));return Vector2.INF
		if g.at(p)==name_:return p
	stop("unreachable "+name_+" "+str(g.hots).left(695))
	return Vector2.INF

func tap(part):
	var p=locate(part)
	if not owner.active:return
	g.activate("rc:"+part if part!="confirm" else part,p)
	hits+=1

func place_page():
	ix+=1
	if ix>=keys.size():
		if readouts!=2*desk.prism.SOURCES.size():stop("missing local readings");return
		print("LOCAL READING CHECKS ",readouts)
		owner.tests.readings={"handbook":reviewed,"reticles":held_marks,"surveys":trace_count,"rejected":reject,"entries":ix,"motions":hits,"spans":fragments,"failed_attempts":wrong,"methods":displayed,"carriers":views,"slots":owner.savechecks.size(),"size":str(DisplayServer.window_get_size())}
		if ix!=166 or displayed.size()!=11 or fragments!=590 or trace_count!=9 or held_marks!=18 or reject!=108 or reviewed!=9:
			stop("unexpected content layout "+str(owner.tests.readings));return
		print("READINGS PASS ",owner.tests.readings)
		owner.write_results()
		owner.active=false
		g.shutdown()
		return
	var text=keys[ix]
	var src=text.get_slice(".",0)
	id=text.get_slice(".",1)
	var version=src.trim_prefix("R").trim_suffix("post")
	var c=-1
	var no=""
	var node_id=""
	if src.begins_with("T"):
		no=src.substr(1)
		var arc=g.routes.threads[no]
		for node in arc.nodes:
			for event in arc.nodes[node].beats:
				if event.get("spots",[]).any(func(q):return q.id==id):
					version=arc.at[node.length()-1]
					node_id=node
	elif src.begins_with("R") and not src.ends_with("post"):
		var choices=g.routes.sets[version].options
		for i in choices.size():
			for event in choices[i].beats:
				if event.get("spots",[]).any(func(q):return q.id==id):c=i
	if not g.files.books.has(version):stop("no chapter "+version);return
	g.flow.fresh(version)
	var s=g.s
	if no!="":s.arches[no]=node_id
	if c!=-1:s.flags[version+".rr"]=c
	if src.ends_with("post"):s.flags["050.appeal_event"]=0
	var list=g.routes.compile(s)
	e={}
	for j in list.size():
		for object in list[j].get("spots",[]):
			if object.id==id:
				s.beat=j
				s.bg=list[j].get("bg",s.bg)
				s.loc=list[j].get("loc",s.loc)
				s.clock=list[j].get("time",s.clock)
				s.temp={"seen":[],"pending":id,"goal":list[j].goal}
				e=object
				break
		if not e.is_empty():break
	if e.is_empty():stop("not in "+text+" / "+version);return
	g.bench.begin(e.tool)
	if not desk.active() or s.bag.rdg.key!=text:stop("material dispatch");return
	if not desk.valid(s,g.flow.active()):stop("invalid page");return
	v=desk.entry()
	var m=g.exhibits.sprite(e)
	if m[0]!=v.model[0] or m[2]!=v.model[2]:stop("mismatched exhibit "+text);return
	if not g.has_tex(m[0]) or not Rect2(Vector2.ZERO,g.tex(m[0]).get_size()).encloses(m[1]):stop("out of sheet "+m[0]);return
	views[m[2]]=views.get(m[2],0)+1
	if not displayed.has(v.way):displayed[v.way]=0
	displayed[v.way]+=1
	# Reopening an old slider must neither skip the new reading nor discard
	# other evidence or fabricate something the player never selected.
	var initial=s.bag.duplicate(true)
	s.bag.erase("rdg")
	s.bag.tool=e.tool
	s.bag.goal=49
	s.bag.rub=[1,3]
	desk.recover()
	if not desk.active() or s.bag!=initial:stop("migration drift");return
	if ix%20==0:print("READINGS ",ix," ",text)
	phase=1
	probe_phase=0
	sample_stage=0

func probe(b):
	var r=b.rdg
	var instrument=desk.survey
	var row=instrument.CASES[r.key]
	var tag="pick_"+r.key.replace(".","_")
	var count=r.trace.size()
	var path_=row.path
	for i in row.sites.size():
		locate("locus"+str(i))
		if not owner.active:return
	if probe_phase==0:
		if not g.has_tex(row.plate):stop("missing evidence "+row.plate);return
		if r.key=="R090.rlslope":
			if instrument.first_hit(instrument.GUARD,instrument.TOP)!=instrument.TOP:stop("occluded marker");return
			var cut=instrument.first_hit(instrument.GUARD,instrument.FLOOR_PRINT)
			if cut==instrument.FLOOR_PRINT or absf(cut.x-804.)>.1:stop("no return "+str(cut));return
		if r.key=="090a.school":
			if instrument.second(row.sites[1][0])-instrument.second(row.sites[2][0])!=18:stop("lost offset");return
		for bad in [[42],[-1],[null],[path_[1]],[path_[0],path_[0]],[path_[0],path_[1],0],"0",false]:
			var broken=g.s.duplicate(true)
			broken.bag.rdg.trace=bad
			if desk.valid(broken,g.flow.active()):stop("invalid bearing");return
			reject+=1
		for key in ["readout","view","miss","quoted"]:
			var broken=g.s.duplicate(true)
			broken.bag.rdg[key]=true if key in ["readout","view"] else [0]
			if desk.valid(broken,g.flow.active()):stop("invalid timing "+key);return
			reject+=1
		var old=g.s.duplicate(true)
		old.bag.rdg.erase("trace")
		old.bag.rdg.erase("readout")
		if not desk.valid(old,g.flow.active()):stop("older desk");return
		g.activate("rc:item")
		g.activate("rc:q"+str(v.need[0]))
		g.activate("confirm")
		if b.step!=2 or not r.quoted.is_empty() or r.readout or g.s.mode!="bench":stop("skipped observation");return
		if take!="":owner.snap(take+tag+"_before")
		tap("locus"+str(path_[1]))
		if b.wrong<=.0 or not r.trace.is_empty():stop("accepted out-of-order");return
		probe_phase=1
		return
	if probe_phase in [1,3]:
		var p=locate("locus"+str(path_[count]))
		if not owner.active:return
		var start=instrument.panel(r).position+Vector2(24.,50.)
		var source=g.at(start)
		if not source.begins_with("rc:"):stop("cannot place");return
		g.pointer_down(source,start)
		g.mouse=p
		g.pointer_move(p)
		if not instrument.held:stop("no grab");return
		probe_phase+=1
		return
	if probe_phase in [2,4]:
		var p=locate("locus"+str(path_[count]))
		if not owner.active:return
		if take!="" and not started:
			owner.snap(take+tag+"_lens"+str(count))
			started=true
			return
		started=false
		g.pointer_up(g.at(p),p)
		g.mouse=Vector2(-200.,-200.)
		if instrument.held or r.trace.size()!=count+1 or r.trace.back()!=path_[count]:stop("selection error");return
		held_marks+=1
		owner.roundtrip(tag+str(count))
		probe_phase+=1
		return
	if count!=2:stop("incomplete");return
	if take!="" and probe_phase==5:
		owner.snap(take+tag+"_done")
		probe_phase=6
		return
	tap("item")
	if instrument.showing(b) or not r.readout:stop("remained on trace");return
	owner.roundtrip(tag+"_confirmed")
	trace_count+=1

func process():
	if phase==0:
		place_page()
		return
	if owner.tick>8400:stop("deadline");return
	if phase>=10:
		if phase==10:
			if g.shell.panel!="notes" or g.shell.note_id!=id or g.at(g.center_for("see_trace"))!="see_trace":stop("review entry");return
			g.activate("see_trace")
			phase=11
		elif phase==11:
			if g.shell.panel!="trace_photo" or g.at(g.center_for("rc:info"))!="rc:info":stop("review not interactive");return
			g.activate("rc:info")
			g.activate("rc:locus0")
			phase=12
		elif phase==12:
			if take!="":owner.snap(take+"review_"+keys[ix].replace(".","_"))
			phase=13
		elif phase==13:
			g.activate("rc:item")
			if not g.shell.site_review.bare:stop("could not unmark");return
			g.activate("back")
			if g.shell.panel!="notes" or g.shell.note_id!=id:stop("wrong page");return
			g.shell.back()
			if g.s.ev!=before_review:stop("review altered evidence");return
			reviewed+=1
			phase=0
		return
	if g.shell.panel!="":g.shell.back();return
	var b=g.s.bag
	if g.s.mode!="bench" or not desk.active():stop("left booth");return
	match phase:
		1,2:
			var part=desk.current()
			if part=="":stop("missing component");return
			if desk.prism.active(b):
				var plan=desk.prism.SOURCES[b.rdg.key]
				var prior=b.duplicate(true)
				if take!="" and b.rdg.key=="055.cast" and still_step!=phase:
					still_step=phase
					owner.snap(take+("plate_055" if phase==1 else "weigh_055"))
					return
				if phase==1 and sample_stage<4:
					tap(["example","example","info","info"][sample_stage])
					if not owner.active:return
					if sample_stage==0 and take!="" and b.rdg.key=="037.signal":owner.snap(take+"example")
					if sample_stage==0 and (desk.prism.demo<.0 or b!=prior):stop("example changed evidence");return
					if sample_stage==2 and not b.rdg.info:stop("no explanation");return
					sample_stage+=1
					return
				if b.rdg.key=="058.bolt" and phase==1 and cabinet_phase<6:
					if owner.tick<cabinet_time:return
					if cabinet_phase==0:
						for code in [[2,0,false],[0,2,true],[1,3,true],[-1,0,false],[0,0,1],{},[0,0],[0,"",false]]:
							var broken=g.s.duplicate(true)
							broken.bag.rdg.empty_cabinet=code
							if desk.valid(broken,g.flow.active()):stop("accepted faulty trial");return
						if take!="":
							owner.snap(take+"bench058")
							cabinet_phase=-1
							return
						tap("jam")
					elif cabinet_phase==-1:
						tap("jam")
						cabinet_phase=0
					elif cabinet_phase==1:
						tap(part)
						if b.step or b.rdg.empty_cabinet!=[1,2,true]:stop("stuck latch");return
						owner.roundtrip("trial_jam")
						cabinet_time=owner.tick+30
					elif cabinet_phase==2:
						if take!="":owner.snap(take+"lit058")
						tap(part)
						if b.step or b.rdg.empty_cabinet!=[1,2,true]:stop("double credit");return
					elif cabinet_phase==3:
						tap("good")
						if b.step or b.rdg.empty_cabinet!=[0,2,false]:stop("reset trial");return
					elif cabinet_phase==4:
						tap("readout2")
						if b.step or b.wrong<=.0:stop("lamp unguarded");return
					elif cabinet_phase==5:owner.roundtrip("trial_swap")
					cabinet_phase+=1
					return
				if b.rdg.key=="058.bolt" and phase==2:
					if b.rdg.empty_cabinet!=[0,3,true]:stop("missing result");return
					if cabinet_phase==6:
						cabinet_time=owner.tick+37
						cabinet_phase=7
						return
					if owner.tick<cabinet_time:return
					if take!="" and cabinet_phase==7:
						owner.snap(take+"open058")
						cabinet_phase=8
						return
					tap("readout1")
					if b.step!=1 or b.wrong<=.0:stop("spring credited");return
				if b.rdg.key=="061.oldpass" and phase==2 and b.rdg.shifts==1:
					for bad in [null,false,"1",0,2,4,6,7,13,-1]:
						var broken=g.s.duplicate(true)
						broken.bag.rdg.shifts=bad
						if desk.valid(broken,g.flow.active()):stop("accepted bad pass test");return
					if take!="":owner.snap(take+"first061")
					tap("otherpass")
					if b.step!=1 or b.rdg.shifts!=5:stop("key 3");return
					owner.roundtrip("nonsequential61")
					return
				if b.rdg.key=="061.oldpass" and phase==2:
					if b.rdg.shifts!=5:stop("restore pass tests");return
					if take!="":owner.snap(take+"third061")
				for k in 3:
					if not k in plan[5]:
						tap("readout"+str(k))
						if not owner.active:return
						if b.step!=prior.step or b.rdg!=prior.rdg or b.wrong<=.0:stop("wrong readout advanced");return
				readouts+=1
				if b.rdg.key=="055.cast":
					if phase==1:
						for a in ["A","B"]:
							for i in range(5):
								if not i and a=="A":continue
								tap("load"+a+str(i))
								if b.step!=prior.step or b.rdg!=prior.rdg:stop("straight pad accepted");return
						locate("loadB5")
				if take!="" and phase==1 and b.rdg.key!="055.cast":owner.snap(take+"local_"+b.rdg.key.replace(".","_"))
			if phase==1:
				var w=b.duplicate(true)
				g.activate("rc:q0")
				if b.rdg!=w.rdg or b.step!=w.step:stop("unopened");return
			tap(part)
			if not owner.active:return
			if phase==1:owner.roundtrip("opened_"+v.way)
			if phase==2 and b.step!=2:stop("step error");return
			phase+=1
		3:
			if take!="" and desk.prism.active(b) and b.rdg.key in ["035.dressing","R035.rpload","037.signal","055.cast","058.bolt","058.glove","R060.rktag","061.receipt","061.oldpass","T5.v5machine","062.contact","T5.v5sill","070.signal","T6.v6hole","R071.rlpot","072.book","T6.v6corner"]:
				owner.snap(take+"excerpt_"+b.rdg.key.replace(".","_"))
			if desk.survey.required(b):
				probe(b)
				return
			var old=b.duplicate(true)
			for i in v.anchors.size():
				locate("q"+str(i))
				if not owner.active:return
				fragments+=1
			locate("clip")
			if not owner.active:return
			var grid=desk.clipping.partition(e.note,v)
			var words=""
			for line in grid[0]:
				var pos=line[0]+Vector2(.0,grid[1])
				if pos.x<202. or pos.x+line[1]>925. or pos.y>572. or pos.y<322.:stop("overlong "+str(pos));return
				words+=line[2]
			if e.note!=words:stop("excerpt drift");return
			old.rdg.quoted.append(v.need[0])
			if desk.valid({"mode":"bench","bag":old,"chapter":g.s.chapter,"temp":g.s.temp},g.flow.active()):stop("accepted invented clip");return
			tap("q"+str((int(v.need[0])+1)%v.anchors.size()))
			if desk.ready() or not b.rdg.quoted.is_empty() or b.rdg.miss.size()!=1:stop("wrong fragment");return
			wrong+=1
			phase+=1
		4:tap("item");phase+=1
		5:
			if not b.rdg.view:stop("review did not open");return
			if b.rdg.key=="061.oldpass" and (b.step!=2 or b.rdg.shifts!=7):stop("test list missing");return
			if b.rdg.key=="058.bolt":
				if cabinet_phase<9:
					tap("jam")
					cabinet_phase=9
					return
				if cabinet_phase==9:
					tap("test")
					cabinet_phase=10
					return
				if b.step!=2 or not b.rdg.quoted.is_empty() or b.rdg.empty_cabinet!=[1,3,true]:stop("review of model");return
			tap("item")
			phase+=1
		6:
			tap("q"+str(v.need[0]))
			if not owner.active:return
			if b.note!="" or b.wrong>.0:stop("stale feedback");return
			owner.roundtrip("clip_"+v.way)
			phase+=1
		7:
			tap("backclip")
			if b.step!=2 or not b.rdg.quoted.is_empty():stop("stale clip");return
			phase+=1
		8:
			tap("q"+str(v.need[b.rdg.quoted.size()]))
			if not owner.active:return
			if desk.ready():phase+=1
		9:
			tap("confirm")
			if not owner.active:return
			if not g.s.ev.has(id):stop("evidence missing");return
			var record=g.s.ev[id]
			if g.exhibits.sprite(record)[0]!=v.model[0] or g.exhibits.sprite(record)[2]!=v.model[2]:stop("plate drift after collecting");return
			if keys[ix] in desk.survey.CASES and record.get("survey","")!=keys[ix]:stop("lost markers");return
			var clips=record.get("citations",[])
			if clips.size()!=v.need.size() or record.note!=e.note or record.source!=e.source:stop("record missing");return
			for i in v.need.size():
				if clips[i]!=v.anchors[v.need[i]]:stop("wrong clip");return
			if g.s.shot in ["clamp","bodycg"]:stop("stale first chapter CG");return
			phase=0
			if record.has("survey"):
				var wrong_key=record.duplicate(true)
				wrong_key.note+="?"
				if desk.survey.present(wrong_key,g.s.chapter):stop("unsourced review");return
				before_review=g.s.ev.duplicate(true)
				g.open_note(id)
				phase=10



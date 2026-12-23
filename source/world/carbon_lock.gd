extends "res://ui/ink.gd"
# A desk copy can be re-opened. No legal signature lives on this machine.
# The upper sheet and the witness leaf share a flexure. Only the right foot
# has lost pre-load. A left-hand support leaves the other person's pen free.
const SOURCES=[1,3,0]
const WHO=["白序","纪行舟"]
const ARCH=preload("res://world/carbon_leaf.gd")
var view
var holding=""
var start=Vector2.ZERO
var end=Vector2.ZERO
var lift=.0
var touch=[.0,.0]
var who=1
var spring=.0
var shudder=.0
var place_age=1.
var asserted=1.
var paper=.0
# The angle of the reread is local to this view. Closing the corner after
# inspection never undoes a verified impression.
var reread_flat=false
var tip=.0
var shift=-1
var quill=-1
var arm=.0
var slide=.0
var selected_report=-1
var archived={}
var ready_for_input=true

func _init(owner):
	super(owner)
	view=ARCH.new(g)

static func blank():
	return {"grip":-1,"tested":[],"support":1,"writers":[-1,-1,-1],"filed":[],"state":0,"slipped":false,"retained":false}

static func inside(x,a,b):
	return x is int and x>=a and x<=b

static func unique(a,last):
	if not a is Array or a.size()>last+1:return false
	for i in a:
		if not inside(i,0,last) or a.count(i)!=1:return false
	return true

static func authors(a):
	if not a is Array or a.size()!=3:return false
	for i in a:
		if not inside(i,-1,1):return false
	return true

static func valid(s,beat):
	var b=s.get("bag",{})
	if not b is Dictionary:return false
	if not (beat.get("type")=="bench" and beat.get("tool")=="verdict"):
		return b.get("tool")!="verdict" and not b.has("wing22")
	if b.get("tool")!="verdict" or (s.get("mode")!="bench" and not (s.get("mode")=="talk" and s.get("after")=="verdict")):return false
	if not authors(b.get("columns")):return false
	if b.get("brief_schema",0)!=1:return not b.has("wing22")
	if not b.get("turn") is bool or not b.get("pressed") is bool:return false
	if not inside(b.get("slot"),0,2) or not inside(b.get("stage"),0,2) or not inside(b.get("notice"),-1,2):return false
	if not unique(b.get("tapped"),2) or not b.get("labels") is Dictionary:return false
	if not b.get("note") is String or b.note.length()>512:return false
	if typeof(b.get("wrong")) not in [TYPE_FLOAT,TYPE_INT] or not is_finite(float(b.wrong)) or b.wrong<.0 or b.wrong>1.46:return false
	for k in b.labels:
		if k not in ["0","1","2"] or not inside(b.labels[k],0,3) or b.labels[k]!=SOURCES[int(k)]:return false
	if b.stage<2 and (b.turn or b.pressed):return false
	if b.stage==0 and b.labels.has(str(b.slot)):return false
	if b.stage==1 and not b.labels.has(str(b.slot)):return false
	if b.stage==2 and (-1 in b.columns or b.labels.size()!=3):return false
	if not b.has("wing22"):return true
	var q=b.wing22
	if not q is Dictionary or not inside(q.get("grip"),-1,1) or not unique(q.get("tested"),1):return false
	if not inside(q.get("state"),0,2) or not inside(q.get("support"),0,1):return false
	if not authors(q.get("writers")) or not unique(q.get("filed"),2):return false
	if not q.get("slipped") is bool or not q.get("retained") is bool:return false
	if q.grip!=-1 and q.grip not in q.tested:return false
	if q.retained and (q.state!=2 or not b.turn):return false
	if q.state>0 and (b.stage!=2 or q.grip!=1 or b.pressed):return false
	if b.turn!=(q.state==2):return false
	if b.labels.size()!=q.filed.size():return false
	for i in 3:
		if (i in q.filed)!=b.labels.has(str(i)):return false
		# A previously written line is retained when its attachment is replaced.
		if b.columns[i]==-1 and q.writers[i]!=-1:return false
	if b.notice>=0 and b.notice not in b.tapped:return false
	return true

func reset():
	cancel()
	lift=.0
	paper=.0
	reread_flat=false
	tip=.0
	touch=[.0,.0]
	shudder=.0
	spring=.0
	arm=.0
	place_age=1.
	asserted=1.
	shift=-1
	quill=-1
	slide=.0
	ready_for_input=false

func prepare(b):
	if not b.has("wing22"):
		var q=blank()
		for i in 3:
			if b.labels.has(str(i)):q.filed.append(i)
		# Older drafts never saved the order or who was writing. Unknown
		# hands stay anonymous. A completed check is not silently invalidated.
		if b.turn and b.stage==2:
			q.grip=1
			q.tested=[1]
			q.state=2
			q.retained=true
			b.pressed=false
		b.wing22=q
	if not ready_for_input:
		who=b.wing22.support
		var i=int(b.wing22.grip)
		if i>=0:touch[i]=1.
		paper=1. if b.wing22.state==2 else .0
		ready_for_input=true

func cancel():
	holding=""
	start=Vector2.ZERO
	end=Vector2.ZERO
	lift=.0
	
func signers(b):
	return WHO[b.wing22.support]+"扶页    /    "+WHO[1-b.wing22.support]+"执笔"

func hint(b):
	var q=b.wing22
	if q.state==2:return "两联的压纹都能辨认。现在检查三行意见，送交后再决定署名方式。"
	if q.state==1:return "捏住右下页角往左上揭，或点一下页角。翻看下面那张，看看三道压痕齐不齐。"
	if q.grip!=1:return "看两只瓷脚下面的纸边。右边的浅蓝缺口露了出来。点右脚让同伴按稳，再移螺印。"
	return "两联已贴齐。把螺印拖到右下的压口，也能先点螺印再点压口。两行签名仍留空。"

func reset_proof(b):
	var q=b.wing22
	q.retained=false
	q.state=0
	reread_flat=false
	b.turn=false
	b.pressed=false
	paper=.0
	asserted=1.
	cancel()
	
func file(b,i):
	if i not in b.wing22.filed:b.wing22.filed.append(i)
	shift=i
	place_age=0. if g.cfg.motion else 1.
	g.sound.fx("courtpair22",.82,.94+.05*i)

func write(b,i):
	var q=b.wing22
	q.writers[i]=1-q.support
	quill=i
	arm=1. if g.cfg.motion else 0.
	g.sound.fx("nibmark"+str(q.writers[i]*2),.67,.95+.046*i)

func press(b):
	var q=b.wing22
	if b.stage!=2 or q.state>0:return
	b.pressed=false
	if q.grip!=1:
		q.slipped=true
		b.note="下联从右边滑出来了。两只压脚中，哪一只还悬着？"
		g.sound.fx("courtskip22",.93,.78)
		shudder=1.
		return
	q.state=1
	asserted=.0 if g.cfg.motion else 1.
	g.sound.fx("courtcone22",.91)
	g.reset_focus()

func fold(b):
	var q=b.wing22
	if b.stage!=2 or q.state!=1:return
	q.state=2
	reread_flat=false
	b.turn=true
	b.note=""
	paper=maxf(paper,lift)
	g.sound.fx("courtread22",.86)
	g.reset_focus()

func action(id,b):
	if not id.begins_with("wing:"):return false
	var q=b.wing22
	var key=id.get_slice(":",1)
	var i=int(id.get_slice(":",2))
	match key:
		"grip":
			if i not in [0,1] or q.state!=0:return true
			if q.grip==i:
				q.grip=-1
				spring=1.
				g.sound.fx("courtskip22" if i==1 else "courtsteady22",.67,1.25)
			else:
				if not i in q.tested:q.tested.append(i)
				q.grip=i
				spring=1.
				g.sound.fx("courtsteady22" if i==1 else "courtskip22",.82)
			b.pressed=false
		"pass":
			if q.state>0:return true
			q.support=1-q.support
			g.sound.fx("paper",.7,1.1)
			arm=.0
			b.pressed=false
		"lift":fold(b)
		"peek","fold":
			if q.state!=2:return true
			reread_flat=not reread_flat
			g.sound.fx("courtread22",.67,.83 if reread_flat else 1.09)
		"again":reset_proof(b);g.sound.fx("courtread22",.64,.86)
		"recall":
			if i in [0,1,2]:g.open_note(["p7","dental","twins"][i])
	g.checkpoint()
	return true

func begin(id,p):
	if not (id=="wing:lift" or id.begins_with("rule:") or id.begins_with("wing:grip:")):return
	holding=id
	start=p
	end=p
	lift=.0

func move(id,p):
	if holding!=id or holding=="":return
	end=p
	if id=="wing:lift":
		lift=clampf((start-end).dot(Vector2(.707,.707))/243.,0.,1.)
		if lift>.04:paper=lift

func release(id,dest,p,b):
	if not (id=="wing:lift" or id.begins_with("rule:") or id.begins_with("wing:grip:")):return false
	if holding!=id:return true
	var dist=p-start
	var travel=lift
	cancel()
	if id=="wing:lift":
		if (id==dest and dist.length()<18.) or travel>=.51:fold(b)
		else:b.note="只掀了一角。沿下联的蓝边向左上揭，或轻点右下页角。"
	elif id.begins_with("rule:"):
		var i=int(id.get_slice(":",1))
		if id==dest or dest=="clause:"+str(int(i/2.)):g.activate(id,p)
		else:b.note="这支笔正写这一行。轻点句子，或把它拖到对应的纸行。"
	elif id==dest or (dist.y>=10 and absf(dist.x)<86.):g.activate(id,p)
	g.checkpoint()
	return true

func key(code,b):
	if code==KEY_C and b.wing22.state==0:g.activate("wing:pass");return true
	if b.stage!=2:return false
	if b.wing22.state==0 and code in [KEY_LEFT,KEY_RIGHT]:
		g.activate("wing:grip:"+str(0 if code==KEY_LEFT else 1));return true
	if code==KEY_F and b.wing22.state==2:g.activate("wing:peek");return true
	if code in [KEY_F,KEY_E] and b.wing22.state!=2:
		if b.wing22.state==1:g.activate("wing:lift")
		else:g.activate("impress" if b.pressed else "stamp")
		return true
	return false
	
func update(b,dt):
	var t=dt if g.cfg.motion else 5.
	var q=b.wing22
	if g.down=="":cancel()
	if who!=q.support and (maxf(touch[0],touch[1])<=.001 or not g.cfg.motion):who=q.support
	for i in 2:
		var push=i==q.grip and who==q.support
		touch[i]=move_toward(touch[i],1. if push else .0,t*3.69)
	spring=move_toward(spring,.0,t*1.51)
	shudder=move_toward(shudder,.0,t*1.91)
	place_age=move_toward(place_age,1.,t*2.12)
	asserted=move_toward(asserted,1.,t*1.35)
	arm=move_toward(arm,.0,t*1.11)
	if holding!="wing:lift":
		paper=move_toward(paper,1. if q.state==2 and not reread_flat else .0,t*1.63)
	tip+=dt if g.cfg.motion else .0

func stable(b):
	return who==b.wing22.support and touch[1]>=.999 and asserted>=.999 and (paper<=.001 if reread_flat else paper>=.999)

func capture(b):
	var q=b.wing22
	if q.retained or not g.s.ev.has("contract"):return
	var rec={"filed":q.filed.duplicate(),"writers":q.writers.duplicate(),"support":q.support,"returned":b.tapped.duplicate(),"checked":q.tested.duplicate(),"slip":q.slipped}
	g.s.ev.contract.draft22=rec
	if 0 in rec.writers and 1 in rec.writers and rec.checked.size()==2:g.files.earn("secondleaf")
	
static func valid_entry(e):
	var v=e.get("draft22")
	return v is Dictionary and unique(v.get("filed"),2) and v.filed.size()==3 and authors(v.get("writers")) and inside(v.get("support"),0,1) and unique(v.get("returned"),2) and unique(v.get("checked"),1) and 1 in v.checked and v.get("slip") is bool

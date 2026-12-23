extends "res://world/binder.gd"
# Two independent imprints travel in a portable viewer on the passenger rail.
# No radio link, no original, and no extra precision beyond the two extracts.
const Face=preload("res://world/tide_reader.gd")
const GAP=209.
const MID=800.
const A=0
const B=1
var view
var wheels=[2.,1.]
var hand=""
var start=Vector2.ZERO
var tip=Vector2.ZERO
var axis=0
var last=0
var slide=.0
var gate=.0
var fail=.0
var pulse=.0
var flap=.0
var spring=.0
var dock=1.
var snap_tick=false
var copy={}
var copy_lens=-1
var contact_point=Vector2.ZERO
var pose=""
var elbow=.0
var settle=.0
var grip_angle=.0
var palm_age=.0

func _init(owner):
	super(owner)
	view=Face.new(g)

static func slot(i,lo,hi):
	return i is int and i>=lo and i<=hi

static func ordered(v,lo,hi):
	if not v is Array or v.size()>(hi-lo+1):return false
	for i in v:
		if not slot(i,lo,hi) or v.count(i)!=1:return false
	return true

static func stamps(b):
	if not b.get("placed") is Dictionary or b.placed.size()>3 or not ordered(b.get("track"),3,4):return false
	for k in b.placed:
		if k not in ["0","1","2"] or b.placed[k]!=k:return false
	if not b.track.is_empty() and b.placed.size()!=3:return false
	return true

static func valid(s,beat):
	var b=s.get("bag",{})
	if not b is Dictionary:return false
	if beat.get("type")!="bench" or beat.get("tool")!="writes":return b.get("tool")!="writes" and not b.has("roll22")
	if b.get("tool")!="writes" or s.get("mode")!="bench" or not stamps(b):return false
	if not slot(b.get("selected"),-1,4) or not b.get("note") is String:return false
	if typeof(b.get("wrong")) not in [TYPE_INT,TYPE_FLOAT] or not is_finite(float(b.wrong)) or b.wrong<.0 or b.wrong>1.46:return false
	if not b.has("roll22"):return true
	var z=b.roll22
	if not z is Dictionary or not z.get("at") is Array or z.at.size()!=2:return false
	if not slot(z.at[0],0,4) or not slot(z.at[1],0,3):return false
	if not slot(z.get("lens"),-1,4) or not z.get("opened") is bool or not z.get("past") is bool:return false
	if z.lens!=-1 and z.lens!=z.at[0]:return false
	if not ordered(z.get("look"),0,4):return false
	if z.lens!=-1 and z.lens not in z.look:return false
	if not b.track.is_empty() and not z.opened:return false
	if not ordered(z.get("links"),0,2):return false
	if z.links.size()!=b.placed.size():return false
	for i in z.links:
		if not b.placed.has(str(i)):return false
	return true

static func valid_entry(e):
	if not e is Dictionary or e.get("id")!="writes" or e.get("chapter")!="001":return false
	var v=e.get("roll22")
	if v==null:return not e.has("roll22")
	return v is Dictionary and ordered(v.get("look"),0,4) and ordered(v.get("links"),0,2) and v.links.size()==3 and ordered(v.get("notes"),3,4) and v.notes.size()==2 and v.get("past") is bool

func reset(b,start_dock=false):
	cancel()
	axis=0
	slide=.0
	gate=.0
	fail=.0
	pulse=.0
	spring=.0
	snap_tick=false
	elbow=.0
	pose=""
	settle=.0
	palm_age=.0
	if b.get("tool")!="writes":return
	if not b.has("roll22"):
		var links=[]
		for k in b.placed:links.append(int(k))
		# Previous builds knew the selected write and exact signed months
		# but not the order in which the signatures were compared.
		var old=not links.is_empty() or b.selected>=0 or not b.track.is_empty()
		var n=int(b.selected) if b.selected>=0 else int(b.track.back()) if not b.track.is_empty() else 2
		b.roll22={"at":[n,3 if links.size()==3 else 1],"opened":not b.track.is_empty(),"lens":-1,"look":[],"past":old,"links":links}
	wheels=[float(b.roll22.at[0]),float(b.roll22.at[1])]
	flap=float(b.roll22.opened)
	dock=0. if start_dock and g.cfg.motion else 1.
	if start_dock and not g.cfg.motion:g.sound.fx("wakehook22",.67)

func ready(b):
	return b.placed.size()==3 and b.track.size()==2 and 3 in b.track and 4 in b.track and b.roll22.opened

func hint(b):
	var z=b.roll22
	if ready(b):return "可以封存两条待查记录。蓝片能把一月的收据、十月的回执分别放到写入旁，供你再看一眼。"
	if b.placed.size()<3:
		return "上卷是写入摘要，下卷是签收副本。横拨或轻点各卷，把同年同月送进中间两枚尖齿之间，按右边的铜舌。三份签收都要核对。"
	if not z.opened:return "把下卷的第三轮送进中间，压一下右边的铜舌，看申请折层下面有没有签收。"
	return "下卷停在未签收的末端，把上卷没有铜扣的两笔逐一拨进中间，各按一次铜舌。它们没有相配的签收。"

func cancel():
	hand=""
	start=Vector2.ZERO
	tip=Vector2.ZERO
	slide=.0

func line(tag):
	return A if tag=="top" else B if tag=="base" else -1

func shift_to(b,i,n):
	if n<0 or n>4-i:return
	var z=b.roll22
	axis=i
	if z.at[i]!=n:
		z.at[i]=n
		g.sound.fx("waketop22" if i==0 else "wakebase22",.67,.93+.028*n)
		z.lens=-1
		b.note=""
	spring=0.
	fail=.0
	if i==A:b.selected=n

func filter(b):
	var z=b.roll22
	if palm_age>.5 and elbow<.01:gesture("filter",Vector2(134.,351.))
	var n=z.at[0]
	z.lens=-1 if z.lens==n else n
	if n not in z.look:z.look.append(n)
	g.sound.fx("wakelens22",.79,1.1 if z.lens<0 else 1.)
	gate=.0
	fail=.0

func push(b):
	var z=b.roll22
	var u=int(z.at[0])
	var l=int(z.at[1])
	if palm_age>.5 and elbow<.01:gesture("lock",Vector2(1451.,350.))
	z.lens=-1
	gate=1.
	pulse=.0
	fail=.0
	if l==3 and not z.opened:
		z.opened=true
		g.sound.fx("wakeleaf22",.9)
		b.note="折层里只有申请，签收位还是空的。"
		return
	if l==3:
		if u<3:
			b.note="末端没有签章，不能拿来给前面的写入作证。到左边看已有的签收。"
		elif b.placed.size()!=3:
			b.note="先对清三份有效签收，才知道还剩哪两笔。"
		else:
			if u in b.track:
				b.track.erase(u)
				b.note="取下待查扣。仍可再按一次。"
			else:
				b.track.append(u)
				b.note="只在上卷扣住这笔。法定签收仍然空缺。"
				pulse=1.
			g.sound.fx("wakepin22",.73,.82 if u==4 else .94)
			return
	elif u==l:
		if str(u) not in b.placed:
			b.placed[str(u)]=str(u)
			z.links.append(u)
			pulse=1.
			b.note="这两笔的月份相合。三枚铜扣齐了，再查末端的折层。" if b.placed.size()==3 else "同年同月。这一对已扣好。"
			g.sound.fx("wakepin22",.74,.93+.044*u)
		else:
			b.note="这一对已经核过。拨到没有扣痕的下一笔。"
			g.sound.fx("waketop22",.47,.72)
		return
	else:
		b.note="上下两道月齿错开了。把年月拨齐再扣。"
	# Trying two layers is an observation, not a false formal accusation.
	fail=1.
	g.sound.fx("wakebase22",.72,.66)

func click(id):
	if not id.begins_with("wr:"):return
	var b=g.s.bag
	var tag=id.get_slice(":",1)
	var n=int(id.get_slice(":",2))
	var i=line(tag)
	if i>=0:shift_to(b,i,n)
	elif tag=="lock":push(b)
	elif tag=="filter":filter(b)
	elif tag=="next" and n in [0,1,2,3]:
		var k=floori(n*.5)
		shift_to(b,k,clampi(b.roll22.at[k]+(1 if n%2 else -1),0,4-k))
	g.checkpoint()

func gesture(what,where):
	if not g.cfg.motion:return
	var next="hook" if what=="lock" else "stroke"
	if contact_point.distance_to(where)>263. or next!=pose:elbow=.0
	pose=next
	palm_age=.0
	settle=.235
	contact_point=where
	grip_angle=clampf((where.x-1070.)/2350.,-.437,.198)

func down(id,p,b):
	if not id.begins_with("wr:"):return
	var tag=id.get_slice(":",1)
	if tag=="next":return
	hand=id
	start=p
	tip=p
	gesture(tag,p)
	var i=line(tag)
	if i>=0:
		axis=i
		last=b.roll22.at[i]
		wheels[i]=float(last)
		spring=.0

func move(id,p):
	if hand=="" or hand!=id:return
	tip=p
	var d=tip-start
	var tag=id.get_slice(":",1)
	var i=line(tag)
	if i>=0:
		var want=float(last)-d.x/GAP
		var limit=clampf(want,.0,4.-i)
		wheels[i]=limit+clampf((want-limit)*.153,-.175,.175)
	elif tag=="lock":slide=clampf(d.y/69.,0.,1.)
	elif tag=="filter":slide=clampf(d.x/97.,0.,1.)
	if not g.cfg.motion:return
	if i>=0:
		contact_point=Vector2(clampf(start.x+(last-wheels[i])*GAP,265.,1331.),clampf(p.y,view.Y[i]-27.,view.Y[i]+31.))
	elif tag=="lock":contact_point=Vector2(1451.-slide*7.,337.+slide*23.)
	elif tag=="filter":contact_point=Vector2(115.+slide*54.,337.-12.*slide)

func up(id,dest,p,b):
	if hand!=id or hand=="":return false
	var tag=id.get_slice(":",1)
	var i=line(tag)
	move(id,p)
	var d=p-start
	var attempt=slide
	cancel()
	if d.length()<15.:
		g.activate(id,p)
	elif i>=0 and absf(d.x)>absf(d.y)*.5:
		var n=clampi(roundi(wheels[i]),0,4-i)
		if last==n and absf(d.x)>48.:n=clampi(last+(1 if d.x<0. else -1),0,4-i)
		b.note=""
		shift_to(b,i,n)
	elif i>=0:
		b.note="卷带沿横槽走，左右轻拨。点按一笔也可移到中央。"
	elif attempt>=.43:g.activate(id,p)
	else:b.note="铜舌向下，蓝片向右。也可以轻点。"
	g.checkpoint()
	return true

func key(code,b):
	if code in [KEY_UP,KEY_DOWN,KEY_LEFT,KEY_RIGHT,KEY_A,KEY_D,KEY_F,KEY_E,KEY_R,KEY_PAGEDOWN]:
		g.keyboard=false
		g.focus_id=""
	match code:
		KEY_UP:axis=0
		KEY_DOWN:axis=1
		KEY_LEFT,KEY_A:g.activate("wr:next:"+str(axis*2))
		KEY_RIGHT,KEY_D:g.activate("wr:next:"+str(axis*2+1))
		KEY_F,KEY_E:g.activate("wr:lock")
		KEY_R,KEY_PAGEDOWN:g.activate("wr:filter")
		_:return false
	return true

func update(b,dt):
	if g.down=="" and not hand.is_empty():cancel()
	var motion=g.cfg.motion
	var rate=dt if motion else 12.
	var z=b.roll22
	settle=move_toward(settle,.0,rate)
	var extended=hand!="" or settle>.0
	elbow=move_toward(elbow,1. if extended and motion and pose!="" else .0,rate*(6.48 if extended else 4.36))
	var theta=clampf((contact_point.x-1070.)/2350.,-.437,.198)
	grip_angle=lerp_angle(grip_angle,theta,1.-exp(-rate*14.))
	palm_age+=dt
	for i in 2:
		if not hand.is_empty() and line(hand.get_slice(":",1))==i:continue
		var diff=float(z.at[i])-wheels[i]
		wheels[i]+=diff*(1.-exp(-rate*16.))
		if absf(diff)<.001:wheels[i]=float(z.at[i])
	gate=move_toward(gate,.0,rate*2.41)
	pulse=move_toward(pulse,.0,rate*1.74)
	fail=move_toward(fail,.0,rate*1.64)
	flap=move_toward(flap,float(z.opened),rate*2.52)
	spring=move_toward(spring,1.,rate*3.3)
	if dock<1.:
		dock=move_toward(dock,1.,rate*1.37)
		if dock>.7 and not snap_tick:
			g.sound.fx("wakehook22",.83)
			snap_tick=true

func stable(b):
	for i in 2:
		if absf(wheels[i]-float(b.roll22.at[i]))>.016:return false
	return absf(float(b.roll22.opened)-flap)<.005 and gate<.08 and dock>=.99

func capture(b):
	var z=b.roll22
	g.s.wake_copy22={"look":z.look.duplicate(),"links":z.links.duplicate(),"notes":b.track.duplicate(),"past":z.past}
	if 3 in z.look and 4 in z.look:g.files.earn("wakepair")

func attach(e):
	if not g.s.has("wake_copy22"):return
	e.roll22=g.s.wake_copy22
	g.s.erase("wake_copy22")
	e.certainty="两笔无对应签收，时刻和日期不能指认发起人"

func writes(b):
	view.show(self,b)

func open_copy(e):
	if not valid_entry(e):return false
	copy=e.get("roll22",{"links":[0,1,2],"notes":[3,4],"past":true,"look":[]}).duplicate(true)
	copy_lens=4
	return true

func read_click(id):
	if not id.begins_with("wr:read:"):return
	var n=int(id.get_slice(":",2))
	if n in range(5):
		copy_lens=n
		g.sound.fx("waketop22",.62,.93+.032*n)
func review():
	view.read(self,copy_lens,copy)


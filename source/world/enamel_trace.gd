extends "res://world/binder.gd"
# Trace an optical COPY. The stylus never touches the sealed specimen.
# The two polylines are registered to the actual 1672 x 941 plate.
# Landmarks, never the cursor, are persisted. No synthetic ship tooth.
const CUT=Rect2(585.,276.,460.,258.75)
const WHOLE=Rect2(36.,20.5,1600.,900.)
const FORK=Vector2(86.,667.5)
const TIPS=[Vector2(87.,651.5),Vector2(87.,683.5)]
const NIB_TONE=Color("173c56")
const STAIN=Color("973541")
const CHALK=Color("fff5da")
const STROKES=[
	[Vector2(922,377),Vector2(913,381),Vector2(905,384),Vector2(897,387),Vector2(889,391),Vector2(881,394),Vector2(873,397)],
	[Vector2(925,478),Vector2(910,480),Vector2(894,480),Vector2(878,477),Vector2(863,471),Vector2(845,466),Vector2(828,464),Vector2(812,464),Vector2(797,466),Vector2(779,472),Vector2(764,479),Vector2(749,482),Vector2(731,480)]]
const SPLIT=[2,3]
const NAMES=["磨耗的方向","充填的边缘"]
const LIMITS=["咬合和用料都会改变擦纹的深浅。只看这一处，读不出诊疗日。","合金和牙釉质相接的弧线，能按记录成形。形状相似，仍要追查来源。"]
const PADS=[Vector2(244.,267.),Vector2(244.,472.)]
const QUOTE=Vector2(237.,625.)
const REACH=Rect2(402.,111.,930.,625.)
var grabbed=""
var down_pos=Vector2.ZERO
var cursor=Vector2.ZERO
var delta=Vector2.ZERO
var elapsed=.0
var leave=.0
var held=false
var moved=false
var bad=.0
var flash=.0
var flick=.0
var live=-1
var grip=.0
var prev_progress=.0
var at_tip=false
var tilt=.0
var fail_count=0
var tip_samples=0
var max_error=.0
var gap_min=INF
var split_samples=0
var fold=.0
var shelf=-1
var closed_gate=false

static func fresh(b):
	b["etched"]={"v":1,"open":-1,"paths":[0,0],"linked":false}
	b.seals.v=2

static func valid(s):
	var b=s.get("bag",{})
	if not b is Dictionary:return false
	if not b.has("etched"):
		var prior=b.get("seals",{})
		return prior is Dictionary and prior.get("v",1)!=2
	if s.get("mode","")!="bench" or b.get("tool")!="dental" or s.get("chapter")!="001":return false
	if not b.get("seals") is Dictionary or b.seals.get("v")!=2:return false
	var q=b.etched
	if not q is Dictionary or q.size()!=4 or typeof(q.get("v"))!=TYPE_INT or q.v!=1:return false
	if typeof(q.get("open"))!=TYPE_INT or q.open not in [-1,0,1]:return false
	if typeof(q.get("linked"))!=TYPE_BOOL or not q.get("paths") is Array or q.paths.size()!=2:return false
	if b.step!=1 and q.open!=-1:return false
	for i in 2:
		var n=q.paths[i]
		if typeof(n)!=TYPE_INT or n<0 or n>last(i):return false
		if (i in b.tapped)!=(n==last(i)):return false
	if q.linked and b.tapped.size()!=2:return false
	if b.step==0 and q.paths!=[0,0]:return false
	if b.step==2 and not q.linked:return false
	if (not b.placed.is_empty() or b.seals.dates!=0) and not q.linked:return false
	return true

static func last(i):
	return STROKES[i].size()-1

static func image(i,t):
	var j=clampi(int(floor(t)),0,last(i)-1)
	return STROKES[i][j].lerp(STROKES[i][j+1],clampf(t-j,0.,1.))

static func point(i,t):
	return (image(i,t)-CUT.position)*W/CUT.size.x

static func locator(i):
	return image(i,3. if i==0 else 10.)-WHOLE.position

static func pending(q):
	var i=q.open
	return mini(last(i),q.paths[i]+SPLIT[i])

static func episode(b):
	return b.get("tool","")=="dental" and b.has("etched") and b.step==1

func reset():
	grabbed=""
	held=false
	moved=false
	flash=.0
	flick=.0
	bad=.0
	live=-1
	fold=.0
	shelf=-1
	leave=.0
	elapsed=.0
	grip=.0
	tilt=.0
	at_tip=false
	closed_gate=false
	cursor=Vector2.ZERO

func update(b,dt):
	elapsed+=dt
	flick=maxf(.0,flick-dt)
	bad=maxf(.0,bad-dt)
	flash=maxf(.0,flash-dt)
	leave=maxf(.0,leave-dt)
	fold=maxf(.0,fold-dt)
	var q=b.etched
	# A menu or focus loss may consume mouse-up. Leave the last sampled
	# segment intact and lift the index in that case.
	if held and g.down=="":
		held=false
		grabbed=""
	var next=1. if held and grabbed=="scribe" or flash>.0 else .0
	if not g.cfg.motion:grip=next
	else:grip=move_toward(grip,next,dt*5.4)
	if q.open>=0 and q.open!=live:
		live=q.open
		prev_progress=float(q.paths[live])
		cursor=point(live,prev_progress)
		delta=Vector2.ZERO

func title(b):
	var q=b.etched
	if q.open==0:return "循着银面的浅纹移动指套"
	if q.open==1:return "让两枚叉尖分跨交界"
	if q.linked:return "核对原始出处"
	if b.tapped.size()==2:return "收据背面要求照做的是哪一处？"
	return "在封存影像里找出两处细节"

func hint(b):
	var q=b.etched
	if q.open>=0:
		if q.open in b.tapped:return "描线已留在观察片上，收回指套。"
		return "从亮起的指套印向左描。手指不便拖动时，可以依次点前方的空心圈。中途离开，已描好的线会保留。"
	if q.linked:return "转到两份交接记录，分开查船医的年序和诊所的账。"
	if b.tapped.size()==2:return "看收据上的「边缘角度」。把它牵到下方的弧线拓片。"
	return "找银色填料右半部的一束细纹，再看填料左下方和牙釉质交界的弧线。点其中一处放大。"

func open(b,i):
	if i not in [0,1]:return
	reset()
	var q=b.etched
	q.open=i
	live=i
	prev_progress=float(q.paths[i])
	cursor=point(i,prev_progress)
	b.note=""
	b.wrong=.0
	flick=.36 if g.cfg.motion else 0.
	g.sound.fx("opticseat22",.67,.94+.11*i)
	g.reset_focus()

func back(b):
	if not episode(b) or b.etched.open<0:return false
	var section=b.etched.open
	reset()
	if section in b.tapped and g.cfg.motion:
		shelf=section
		fold=.46
	b.etched.open=-1
	b.note=""
	g.reset_focus()
	g.sound.fx("opticseat22",.4,.82)
	g.checkpoint()
	return true

func stamp(b,n):
	var q=b.etched
	var i=q.open
	var before=q.paths[i]
	if n<=before or n>last(i):return
	q.paths[i]=n
	b.note=""
	b.wrong=.0
	bad=.0
	if n==last(i):
		if i not in b.tapped:b.tapped.append(i)
		b.slot=i
		if not held:g.reset_focus()
		g.sound.fx("opticsnap22",.62,.92+.12*i)
		flash=.19 if g.cfg.motion else 0.
	elif n%SPLIT[i]==0:
		g.sound.fx("opticgrain22",.37,.9+.32*n/last(i))
	g.checkpoint()

func joined(b,n):
	var q=b.etched
	if q.open!=-1 or b.tapped.size()!=2 or q.linked or n not in [0,1]:return
	if n==0:
		g.bench.wrong("浅纹来自使用。再看折痕下方，写字的人指定的是哪一道角度？")
		return
	q.linked=true
	b.note=""
	b.wrong=.0
	flash=.44 if g.cfg.motion else .0
	g.reset_focus()
	g.sound.fx("link")
	g.checkpoint()

func click(b,id):
	var q=b.etched
	if q.open==-1:
		match id:
			"wear:0","wear:1":open(b,int(id.right(1)))
			"med_trace:0","med_trace:1":joined(b,int(id.right(1)))
			"med_trace:ticket":b.note="把「边缘角度照原样」牵到上方对应的拓片，或直接点那张拓片。"
			"enamel":b.note="亮面上有一束细纹，下面那条弧线勾着银色的边。"
			"set_dental":
				if not q.linked:return
				b.step=2
				b.selected=-1
				b.note=""
				g.sound.fx("paper")
				g.reset_focus()
		return
	var i=q.open
	if id=="med_trace:back":back(b)
	elif id=="med_trace:next" and i not in b.tapped:
		var t=pending(q)
		cursor=point(i,t)
		prev_progress=t
		delta=Vector2.ZERO
		tilt=.0
		stamp(b,t)
		flash=.22 if g.cfg.motion else .0
		g.reset_focus()
	elif id=="med_trace:pen" or id=="med_trace:plate":
		b.note="从实心的叉印出发向左拖。也可逐个点前面的空心圈。"

func press(b,id,p):
	held=false
	moved=false
	grabbed=""
	var q=b.etched
	down_pos=p
	if id=="med_trace:ticket" and q.open==-1 and b.tapped.size()==2 and not q.linked:
		grabbed="receipt"
		held=true
		cursor=p
		return
	if q.open<0 or q.open in b.tapped:return
	if id not in ["med_trace:pen","med_trace:plate"]:return
	var i=q.open
	var origin=point(i,q.paths[i])
	if origin.distance_to(p)>46.:return
	grabbed="scribe"
	held=true
	delta=origin-p
	cursor=origin
	prev_progress=float(q.paths[i])
	at_tip=true
	closed_gate=false
	b.note=""
	bad=.0
	tilt=.0
	g.sound.fx("opticgrain22",.52,.78)

func miss(b):
	if not closed_gate:
		g.sound.fx("glassmark22",.44,.52)
		fail_count+=1
	closed_gate=true
	bad=.68
	b.note="两尖都落在同一侧。回到刚刚留下的叉印，继续描。" if b.etched.open==1 else "偏出这束浅纹了。回到刚刚留下的叉印，继续描。"

# Project to a monotone stroke. Keep only segments covered continuously
# between real input samples. Cutting across a bend earns no skipped arc.
static func nearest(i,p):
	var best=.0
	var distance=INF
	for k in last(i):
		var a=point(i,k)
		var d=point(i,k+1)-a
		var u=clampf((p-a).dot(d)/d.length_squared(),.0,1.)
		var r=p.distance_squared_to(a+u*d)
		if r<distance:
			distance=r
			best=float(k)+u
	return best

static func follows(i,origin,end,p):
	if end<origin-.8:return false
	var prior=point(i,origin)
	if p.distance_to(point(i,end))>24.:return false
	for j in range(floori(origin)+1,ceili(end)):
		var check=point(i,j)
		if Geometry2D.get_closest_point_to_segment(check,prior,p).distance_to(check)>16.:return false
	return true

static func angle_at(i,t):
	return clampf((point(i,maxf(.0,t-.08))-point(i,minf(last(i),t+.08))).angle()*.42,-.115,.135)

# Signed clearance of each tooth of the real nib, in the glass plane.
# Either prong crossing the tangent invalidates the trace. A narrow groove
# catches a near miss and centres the instrument before accepting the mark.
static func clearance(i,t,p,a):
	var tangent=point(i,maxf(.0,t-.08))-point(i,minf(last(i),t+.08))
	var normal=Vector2(-tangent.y,tangent.x).normalized()
	var offset=p-point(i,t)
	var upper=offset+((TIPS[0]-FORK)*.712).rotated(a)
	var lower=offset+((TIPS[1]-FORK)*.712).rotated(a)
	return minf(-normal.dot(upper),normal.dot(lower))

func move(b,p):
	if not held:return
	if down_pos.distance_to(p)>5.:moved=true
	if not moved:return
	if grabbed=="receipt":
		cursor=p.clamp(Vector2(90.,130.),Vector2(1502.,757.))
		return
	if grabbed!="scribe":return
	var q=b.etched
	var i=q.open
	if i<0 or i in b.tapped:return
	var raw=(p+delta).clamp(Vector2(455.,200.),Vector2(1264.,746.))
	var t=nearest(i,raw)
	var tail=q.paths[i]
	if closed_gate:
		if raw.distance_to(point(i,tail))>34.:
			cursor=raw
			at_tip=false
			return
		closed_gate=false
		prev_progress=float(tail)
	if not follows(i,prev_progress,t,raw) or t<tail-.67:
		at_tip=false
		cursor=raw
		miss(b)
		return
	tilt=angle_at(i,t)
	var seating=point(i,t).lerp(raw,.26)
	var margin=clearance(i,t,seating,tilt)
	if margin<2.:
		cursor=raw
		at_tip=false
		miss(b)
		return
	if g.is_replay:
		gap_min=minf(gap_min,margin)
		split_samples+=1
	prev_progress=t
	at_tip=true
	b.note=""
	bad=.0
	cursor=seating
	var next=clampi(floori(t+.075),tail,last(i))
	if next==last(i):cursor=point(i,next)
	stamp(b,next)

func release(b,id,dest,p):
	if not held:return false
	move(b,p)
	held=false
	var what=grabbed
	grabbed=""
	if not moved:return false
	if what=="receipt":
		if dest=="med_trace:0" or dest=="med_trace:1":joined(b,int(dest.right(1)))
		else:b.note="手写的要求指向哪一张拓片？把线头落到那张片上。"
	elif b.etched.open>=0:
		if at_tip and b.etched.open not in b.tapped:
			b.note="描过的部分已留在片上。可以从叉印接着走。"
		leave=.2
	g.checkpoint()
	return true

func dot(p,c,r=14.,fill=false):
	disc(p.x,p.y,r+2.,fade(DEEP,.87))
	if fill:disc(p.x,p.y,r,c)
	else:
		circle(p.x,p.y,r,c,2.7)
		disc(p.x,p.y,3.,c)

func glintline(points,c):
	if points.size()<2:return
	path(points,fade(DEEP,.92),7.)
	path(points,c,3.7)

func photo_corner(i,pos,active,amount=1.):
	var dim=Vector2(314.,109.)
	var w=Vector2(135.,46.86) if i==0 else Vector2(235.,81.57)
	var centre=Vector2(895.,390.) if i==0 else Vector2(827.,470.)
	var a=-.03 if i==0 else .023
	if amount<1.:
		var u=smoothstep(.0,1.,amount)
		var start=(centre-CUT.position)*W/CUT.size.x
		pos=start.lerp(pos,u)-Vector2(0.,sin(PI*u)*128.)
		place(pos,a*u-.074*sin(u*PI),lerpf(w.x*W/CUT.size.x/dim.x,1.,u))
	else:place(pos,a)
	var window=Rect2(-dim*.5,dim)
	edge(-170,-65,340,131,12,Color("142d43"),SUN if active else BRONZE)
	var origin=centre-w*.5
	image_part("crown",Rect2(origin,w),window)
	var pts=PackedVector2Array()
	for sp in STROKES[i]:pts.append((sp-origin)*dim/w+window.position)
	glintline(pts,CHALK if i==0 else MINT)
	if active:
		if i==0:light_strip(-157.,-54.,314.,109.)
		else:frame(-157.,-54.,314.,109.,SUN,3.)
	for x in [-163.,163.]:peg(x,.0,4.4)
	restore()

func table(b):
	var q=b.etched
	var both=b.tapped.size()==2
	var pairing=both and not q.linked
	var success=both and q.linked
	# The optical trays lie on top of a copy of the archive plate. No ink
	# is ever added to a real specimen or its paper original.
	image_part("crown",WHOLE,Rect2(0.,0.,W,H))
	gradient(0.,0.,W,183.,Color("061128ff"),Color("06112800"))
	gradient(.0,665.,W,235.,Color("060f2700"),Color("071223ff"))
	gradient(.0,83.,619.,710.,Color("081631fc"),Color("07152d00"),true)
	gradient(1022.,83.,578.,710.,Color("08143100"),Color("0a1831f7"),true)
	var marks=[NAMES[0],NAMES[1]]
	txt("B-114    /    27     ·     封存像",85,144,22,PAPER,"bold")
	ln(59.,181.,59.,544.,BRONZE,2.6)
	for i in 2:
		var p=PADS[i]
		var id="med_trace:"+str(i)
		var known=i in b.tapped
		var active=hit(id,p.x-177.,p.y-92.,353.,173.,pairing)
		if known and (i!=shelf or fold<=.0):
			photo_corner(i,p,active)
			if q.linked and i==1:optic_mark(p+Vector2(158.,36.),17.,MINT,true)
		else:
			edge(p.x-163.,p.y-56.,327.,115.,19,Color("132940cf"),Color("607993"))
			for a in [-1.,1.]:
				ln(p.x+a*36.,p.y,p.x+a*115.,p.y,fade(PALE,.43),1.4)
			optic_mark(p,15.,SUN if q.paths[i]>0 else DIM)
			if q.paths[i]>0:txt(str(floori(q.paths[i]*100./last(i)))+" %",p.x-22.,p.y+41.,17,SUN,"mono")
		peg(59.,p.y,7.)
		center(marks[i],p.x-188.,p.y-74.,376.,22,SUN if active else PAPER,"bold")
	if not pairing:
		hit("enamel",484.,183.,630.,454.)
		for i in 2:
			var p=locator(i)
			var known=i in b.tapped
			var hot=hit("wear:"+str(i),p.x-54.,p.y-48.,108.,96.)
			if known:
				var pts=PackedVector2Array()
				for s in STROKES[i]:pts.append(s-WHOLE.position)
				glintline(pts,MINT)
			var show=hot or g.hint_depth>=1
			var r=46. if i==0 else 38.
			var ink=SUN if hot else MINT if known else CHALK
			for k in 4:
				var a=TAU*.25*k+.08
				var end=a+(.93 if show else .37)
				g.draw_arc(p,r,a,end,13,fade(DEEP,.87),5.,true)
				g.draw_arc(p,r,a,end,13,ink,2.3,true)
			if show:
				edge(p.x-107.,p.y-103.,214.,41.,10.,fade(DEEP,.91))
				center(marks[i],p.x-107.,p.y-75.,214.,20,CHALK,"bold")
	# Same creases and handwriting as the folded bill recovered earlier.
	var r=QUOTE+Vector2(.0,31.)
	var caught=hit("med_trace:ticket",48.,558.,401.,183.,pairing)
	place(r,-.065)
	preload("res://world/clinic_stock.gd").crop(self,Rect2(-202.,-90.,404.,179.),pairing or success)
	restore()
	var pin=r+Vector2(155.,30.)
	if pairing or success:
		var end=cursor if held and grabbed=="receipt" else pin+Vector2(38.,-31.) if not success else PADS[1]+Vector2(158.,36.)
		tie(pin,end,SUN if held or caught else Color("c35841"),13.)
		peg(end.x,end.y,7.)
	txt("乔氏收据   /   背面留影",89.,791.,18,PAPER,"bold")
	# Uncut material plate and a genuine source quote stay in the same shot.
	if success:
		edge(1033.,299.,514.,354.,26,Color("07172eea"),Color("83755b"))
		txt("能照样做的那条边",1078,378,34,SUN,"heading")
		para("收据提到了边缘角度。两处修复即使形状相似，也可能隔了许多年。",1078,441,418,23,38,PAPER)
		para("要查时间，得把两份交接记录各自追到原件。",1078,555,418,21,36,MINT)
		bottom("核过形状。先看船医卷或本地凭证，都可以。")
	elif pairing:
		edge(1054.,301.,471.,299.,25,Color("07172eea"),Color("83755b"))
		txt("哪一处能照样做？",1092,373,31,SUN,"heading")
		para("来访者说，早年的摘要发往了望津。翻看收据的手写批注，找它指的那处细节。",1094,437,381,23,38,PAPER)
		bottom("把收据右下的线头牵到对应的拓片，或直接点选拓片。")
	else:
		edge(1081.,288.,449.,351.,24,Color("07172eea"),Color("83755b"))
		txt("指套   /   两尖之间",1122,358,29,MINT,"heading")
		para("指套贴在留影片上。蓝叉间的细缝沿着纹路走，拓片就留在左边的架上。",1123,418,361,22,36,PAPER)
		para("找找银面上的擦纹，再看看它和牙釉质相接的地方。",1123,552,355,21,33,SUN)
		bottom("点影像里的细节放大。已描过的位置可以再看。")
	if fold>.0 and shelf>=0:
		photo_corner(shelf,PADS[shelf],false,1.-fold/.46)

func hand(p,scale_,a,weight):
	# The tips of the fork are the stylus references. Tool, hand and
	# sleeve have one rigid transform. A lift separates them from the cast.
	var t=g.tex("seampick22")
	var k=scale_*(1.+.05*(1.-weight))
	var loc=p+Vector2(221.,-69.)*(1.-weight)
	var pivot=loc-(FORK*k).rotated(a)
	if g.is_replay and weight>.999 and at_tip:
		var mid=pivot+(FORK*k).rotated(a)
		max_error=maxf(max_error,mid.distance_to(cursor))
		tip_samples+=1
	place(pivot+Vector2(6.,11.)+(1.-weight)*Vector2(11.,26.),a,k)
	g.draw_texture(t,Vector2.ZERO,Color(.027,.032,.14,.36*weight))
	place(pivot,a,k)
	g.draw_texture(t,Vector2.ZERO,Color(1.,1.,1.,smoothstep(0.,.73,weight)))
	restore()

func detail(b):
	var q=b.etched
	var i=q.open
	var n=q.paths[i]
	var done=n==last(i)
	var u=1.-smoothstep(.0,.36,flick)
	var crop=Rect2(WHOLE.position.lerp(CUT.position,u),WHOLE.size.lerp(CUT.size,u))
	image_part("crown",crop,Rect2(.0,.0,W,H))
	gradient(0.,0.,W,213.,Color("071025fc"),Color("14183200"))
	gradient(.0,707.,W,193.,Color("08123700"),Color("06132aff"))
	if u<1.:return
	var p=point(i,n)
	var active=pending(q)
	var mark=point(i,active)
	hit("med_trace:plate",REACH.position.x,REACH.position.y,REACH.size.x,REACH.size.y,not done)
	if not done:
		var next=hit("med_trace:next",mark.x-28.,mark.y-30.,56.,60.)
		var start=hit("med_trace:pen",p.x-33.,p.y-33.,66.,66.)
		var tip=point(i,last(i))
		# Hint dots sit over the actual hairline, never over caption areas.
		if g.hint_depth>0 or bad>.0:
			for x in range(n,last(i)):
				var e=point(i,float(x)+.5)
				disc(e.x,e.y,4.7,fade(NIB_TONE,.8))
				disc(e.x,e.y,2.5,CHALK)
		if active!=last(i):dot(tip,MINT,12.)
		dot(mark,SUN if next else PAPER,15.)
		if not held:
			var d=1.6*sin(clock()*4.)
			circle(mark.x,mark.y,21.+d,fade(DEEP,.75),1.75)
			dot(p,SUN if start else MINT,14.,true)
			arrow(mark.x,mark.y-38.,NIB_TONE,1.05,true)
		if start or g.hint_depth>0:circle(p.x,p.y,25.,NIB_TONE,2.)
	var points=PackedVector2Array()
	for j in n+1:points.append(point(i,j))
	if held and at_tip and grabbed=="scribe" and not done and prev_progress>n:points.append(cursor)
	glintline(points,MINT)
	if done:
		dot(point(i,.0),MINT,10.,true)
		optic_mark(p,14.,MINT,true)
	if grip>.001:
		hand(cursor,.712,tilt,grip)
	elif not done:
		# Thin ghost footprint remains when the hand is raised.
		for k in [-1.,1.]:
			disc(p.x,p.y+15.*k,5.,DEEP)
			disc(p.x,p.y+15.*k,3.4,SUN)
	edge(60.,138.,365.,99.,19.,Color("0a1731ed"),Color("917656"))
	ink_title(i,n)
	if done and grip<=.03:
		edge(64.,292.,400.,221.,18.,Color("0a1731ec"))
		txt("拓片已取下",95.,355.,28,MINT,"heading")
		para(LIMITS[i],95,404,325,21,34,PAPER)
	if b.note=="":
		var msg="从实心叉印向左拖。沿浅纹的方向走，也可点前方的空心圈。" if i==0 else "从右向左，让双叉分跨深色边线。松开可接着描，也能点下一个空心圈。"
		fit("收好这一张，回到两张拓片旁。" if done else msg,72.,845.,1005.,22,MINT if done else PAPER,"bold")
	pill("med_trace:back","收回指套" if done else "暂时收起",1246.,804.,278.,61.,done,true,22)

func ink_title(i,n):
	txt(NAMES[i],91,184,24,PAPER,"bold")
	right("%02d / %02d"%[n,last(i)],271,181,122,19,MINT,"mono")
	for k in last(i):
		var dx=302./last(i)
		ln(92.+k*dx,209.,91.+(k+1)*dx-3.,209.,MINT if n>k else Color("657496"),4.)

func draw(b):
	if b.etched.open<0:table(b)
	else:detail(b)

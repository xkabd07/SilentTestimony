extends "res://ui/ink.gd"
# Physical branch i11/00. The shelf is legal evidence, the tagged pads form a
# reconstruction. The other seven edging strips were not witnessed in place.
# Persist deductions and the two loans. Never persist a pointer or a tween.
const PLACES=[0,6]
const LOAN=[0,3]
const HEIGHTS=[310.,467.,620.]
const MIDDLE=[693.,1011.,1328.]
const ROWS=["上层","中层","下层"]
const COLS=["窗边","中格","廊边"]
const LATCH=Rect2(68,385,360,184)
const SEAT=Rect2(53,523,375,211)
const LAMP=Color("ffc263")
const SLATE=Color("152743")
const BONE=Color("f6e2c6")
const WET=Color("7cdeff")
const DRY=Color("ffd089")
var parent
var tug=""
var grab_from=Vector2.ZERO
var now=Vector2.ZERO
var distance=0.
var travel=.0
var animate_from=Vector2.ZERO
var flight=-1
var flight_time=.0
var age=.0
var tactile=0.
var bump=-1
var tick=0.
var pulse=.0
var flight_width=278.
func _init(game,owner):
	super(game)
	parent=weakref(owner)
func active():
	return g.s.get("mode","")=="grid" and g.s.temp.has("reed")

func clear_hand():
	tug=""
	distance=0.
	travel=.0
	flight=-1
	flight_time=.0
	bump=-1
	tick=.0
	age=.0
	tactile=.0
	pulse=.0

func start(b,t):
	clear_hand()
	if b.type=="grid" and b.label=="蒲垫架" and g.s.chapter=="001":
		# A 0.11 save might already have been marked in the old paper ledger.
		var old=t.get("reed",{})
		if not old is Dictionary or not old.get("phase","") in ["find","tally","carry","send"]:
			t.reed={"phase":"find","opened":-1,"visible":false,"known":[],"loans":[],"feedback":"","fail":false}
			t.pencil=false
		var r=t.reed
		if not r.get("opened",-1) in [-1,0,6]: r.opened=-1
		if r.get("visible",false):tactile=1.
		if r.get("opened",-1)>=0:travel=1.
		if t.get("marks",[]).size()==9:
			t.marks[0]=-1
			t.marks[6]=1
		elif not t.has("marks") or t.marks.size()!=9:
			t.marks=[-1,0,0,0,0,0,1,0,0]
		t.given=PLACES.duplicate()

func update(dt):
	if not active():return
	age+=dt
	tick=maxf(.0,tick-dt)
	pulse=maxf(.0,pulse-dt)
	var r=g.s.temp.reed
	var ext=1. if r.visible else clampf((now.y-grab_from.y)/106.,0.,1.) if tug=="tongue" else 0.
	tactile=move_toward(tactile,ext,9.5*dt) if g.cfg.motion else ext
	if flight>=0:
		flight_time+=dt
		if flight_time>=.44 or not g.cfg.motion:
			flight=-1
			g.sound.fx("paper",.48,.78)
	if r.opened>=0 and travel<1.:travel=minf(1.,travel+dt*2.7) if g.cfg.motion else 1.
	if tug!="" and g.down=="":tug="";distance=.0

func spot(i):
	return Vector2(MIDDLE[i%3],HEIGHTS[floori(i/3.)])
func seat_at(i):
	return Vector2(158,654) if i==0 else Vector2(298,627)
func name_of(i):
	return ROWS[floori(i/3.)]+" · "+COLS[i%3]
func save():
	g.checkpoint()
func tell(message,n=-1,fault=false):
	var r=g.s.temp.reed
	r.feedback=message
	r.fail=fault
	if n>=0:bump=n;tick=.47
	if fault:g.sound.fx("fault",.62,1.12)
	else:g.sound.fx("tick",.5,1.14)
	save()
func wipe_message():
	var t=g.s.temp
	t.memo=""
	t.reed.feedback=""
	t.reed.fail=false
func up():
	if not active():return false
	var r=g.s.temp.reed
	if tug!="":
		tug="";g.down="";distance=.0
		return true
	if r.opened>=0:
		close_pad()
		return true
	return false
func close_pad():
	var r=g.s.temp.reed
	r.opened=-1
	r.visible=false
	travel=.0
	tactile=.0
	wipe_message()
	g.sound.fx("paper",.57,.86)
	save()

func down(id,p):
	tug=id
	grab_from=p
	now=p
	distance=.0
	if id.begins_with("reed:") and g.s.temp.reed.phase=="carry":g.sound.fx("paper",.36,.91)
func move(id,p):
	if tug=="" or tug!=id:return
	now=p
	distance=maxf(distance,p.distance_to(grab_from))
func drop(id,dest,p):
	var r=g.s.temp.reed
	var used=distance
	tug="";distance=.0
	if id=="tongue":
		if used<8. and dest==id or p.y-grab_from.y>=47.:click(id)
		else:tell("顺着白色拉片往下抽。也可以轻点一次。")
		return
	if id.begins_with("reed:") and used>=9.:
		var n=int(id.get_slice(":",1))
		var start=r.phase=="find" and (LATCH.grow(61.).has_point(p) or (p.x<grab_from.x-69. or p.y>grab_from.y+45.))
		if r.phase=="carry" and SEAT.has_point(p):
			lend(n,p)
		elif start or (r.phase=="carry" and dest==id): click(id)
		elif r.phase=="carry":tell("把干垫拖到窗边的长椅上。也可以点选要借的垫子。")
		elif r.phase=="tally" and dest==id: click(id)
		return
	if id==dest:click(id)

func lend(n,p=Vector2.ZERO):
	var t=g.s.temp
	var r=t.reed
	if not r.phase=="carry" or n<0 or n>8 or n in r.loans:return
	if t.marks[n]==1:
		tell("这是已标湿的垫子。把它留给晒房，别让等候的人坐湿垫。",n,true)
		return
	if not n in LOAN:
		tell("这块也干燥。先把窗边的两块借出去，其他的留给靠廊一侧。",n)
		return
	r.loans.append(n)
	r.phase="send" if r.loans.size()==2 else "carry"
	wipe_message()
	pulse=.38
	flight=n
	flight_time=.0
	animate_from=spot(n) if p==Vector2.ZERO else p
	flight_width=278. if p==Vector2.ZERO else drag_width(p)
	g.sound.fx("confirm",.72,1.1)
	save()

func click(id):
	var b=g.flow.active()
	var t=g.s.temp
	var r=t.reed
	var verb=id.get_slice(":",0)
	var i=int(id.get_slice(":",1))
	wipe_message()
	match verb:
		"reed":
			if i<0 or i>8 or r.opened>=0:return
			if r.phase=="find":
				if not i in PLACES:
					tell("这一格缺目击记录。老廖只记得靠窗最上面和最下面那两块的原位。",i)
					return
				r.opened=i
				r.visible=false
				travel=.0
				tactile=.0
				g.sound.fx("paper",.88,.82)
			elif r.phase=="tally":
				if i in PLACES:
					tell("这是刚才验过边条的位置，铜扣已固定。",i)
					return
				var n=-1 if t.pencil else 1
				t.marks[i]=0 if t.marks[i]==n else n
				bump=i;tick=.23
				g.sound.fx("tick",.76,1.02+.08*(i%3))
			elif r.phase=="carry":lend(i);return
		"tongue":
			if r.opened<0 or r.visible:return
			r.visible=true
			pulse=.57
			g.sound.fx("water" if r.opened==6 else "paper",.52,1.03)
		"classify":
			if r.opened<0 or not r.visible:return
			if int(t.marks[r.opened]==1)!=i:
				tell("再看吸水线。沾水的纤维颜色深，白芯仍干的地方不会洇开。",-1,true)
				return
			if not r.opened in r.known:r.known.append(r.opened)
			close_pad()
			if r.known.size()==2:
				r.phase="tally"
				g.sound.fx("link",.81,1.14)
			else:g.sound.fx("tick")
		"reed_back":
			if r.opened>=0:close_pad()
			return
		"symbol":
			t.pencil=i==1
			g.sound.fx("pencil",.81,1.02 if i==1 else 1.18)
		"wipe":
			if r.phase!="tally":return
			for k in range(9):
				if not k in PLACES:t.marks[k]=0
			g.sound.fx("paper")
		"submit":
			if r.phase=="tally":
				for side in [true,false]:
					for k in range(3):
						var pair=parent.get_ref().sum_line(b,t,side,k)
						if pair[0]!=pair[1]:
							t.tries+=1;g.s.bad+=1;g.s.director.errors+=1
							var loc=ROWS[k] if side else COLS[k]+"一列"
							tell("%s的边条留下 %d 滴，你标了 %d 块湿垫。再对一次。"%[loc,pair[1],pair[0]],-1,true)
							return
				r.phase="carry"
				pulse=.51
				g.sound.fx("link")
			elif r.phase=="send" and r.loans.size()==2:
				if not 0 in r.loans or not 3 in r.loans or parent.get_ref().remainder(b,t)!=0:return
				g.s.ledger["i11_sun"]={"borrowed":r.loans.duplicate(),"wet":[1,2,5,6]}
				g.cases.say_after(b.done)
				return
		_:return
	save()

func hint(deep):
	var t=g.s.temp
	var r=t.reed
	match r.phase:
		"find":
			if r.opened>=0:return "浅色干芯没有进水。墨蓝水线留下湿痕。" if r.visible else "拖动垫子正面的白陶拉片。"
			return "点靠窗那列的上层和下层。老廖记得它们的位置。"
		"tally":
			if deep:
				for n in [3,7,8,2,1,5,4]:
					var expected=n in [1,2,5]
					if (t.marks[n]==1)!=expected:return name_of(n)+("应该标湿。" if expected else "应当撤去湿签。")
				return "横竖都相符。复核后把窗边的两块干垫移到等候椅。"
			return "窗边一列总共一滴，下层已湿。上层要有两滴，另外两格是什么情况？"
		"carry":return "把窗边上层和中层的干垫拖到左侧长椅。"
	return "给等候者留座后，把四块湿垫交给晒房复看。"

func glyph(p,w,hue,wet=true):
	if not wet:
		for i in range(7):
			var a=Vector2.RIGHT.rotated(i*TAU/7.)
			g.draw_line(p+a*w*.72,p+a*w,hue,2.)
		circle(p.x,p.y,w*.44,hue,2.)
	else:
		disc(p.x,p.y+w*.275,.541*w,hue)
		poly([p+Vector2(0,-w),p+Vector2(-w*.481,w*.012),p+Vector2(.481*w,w*.012)],hue)
		disc(p.x-w*.17,p.y+w*.24,w*.13,Color("d3faff") if hue!=SLATE else PAPER)

func drag_width(pt):
	return lerpf(182.,278.,smoothstep(307.,638.,pt.x))

func pad(c,span,mod=Color.WHITE,i=-1):
	# Draw the transparent sprite in its own aspect. The sprite includes air.
	var size=Vector2(span,span*.5)
	image_part("rushpad",Rect2(Vector2.ZERO,g.tex("rushpad").get_size()),Rect2(c-size*Vector2(.493,.525),size),mod)
	if i<0:return
	# Repair stitches on each tape follow the ellipse and persist after lending.
	var arc=[-.335,-.213,.288,-.288,.186,.241,-.248,.362,.126][i]
	for n in range(2+(i%3)):
		var xx=arc+.012*(n-1.5)
		var yy=.134*sqrt(maxf(.01,1.-pow(xx/.425,2.)))
		var xy=c+Vector2(xx,yy)*span
		var ink=[Color("b7e6d4"),Color("ffcd88"),Color("e89e88"),Color("a7c5ff")][(i*5+int(i/3.))%4]*mod
		var stroke=Vector2(-.004 if xx<0 else .004,.019)*span
		g.draw_line(xy-stroke*.37,xy+stroke*.77,Color("28253c")*mod,maxf(1.8,span*.01),true)
		g.draw_line(xy-stroke*.32,xy+stroke*.68,ink,maxf(1.1,span*.005),true)
func under(c,half,opacity=.38):
	g.draw_set_transform(c,0.,Vector2(1.,.168))
	disc(0,0,half,fade(DEEP,opacity))
	g.draw_set_transform(Vector2.ZERO)
func stamp_pad(p,wet,fixed=false):
	var col=WET if wet else DRY
	var q=p+Vector2(0,11)
	ln(q.x,p.y-10,q.x,q.y+1,fade(DEEP,.55),6.)
	ln(q.x-1,p.y-10,q.x-1,q.y+1,LAMP,2.)
	disc(q.x+2,q.y+2,19.4,fade(DEEP,.65))
	disc(q.x,q.y,18.6,SLATE)
	disc(q.x,q.y,16.,col)
	glyph(q,12.,SLATE,wet)
	if fixed:
		disc(q.x,q.y-22,6.9,SLATE)
		disc(q.x,q.y-22,4.3,LAMP)
		disc(q.x-1,q.y-24,1.7,PAPER)
func tally(mid,recorded):
	var ok=recorded[0]==recorded[1]
	var col=MINT if ok else SUN if recorded[0]<recorded[1] else RED
	var x=mid.x;var y=mid.y
	poly([Vector2(x-56,y-17),Vector2(x+48,y-17),Vector2(x+56,y-9),Vector2(x+56,y+17),Vector2(x-49,y+17),Vector2(x-56,y+10)],Color("132942"))
	for k in range(recorded[1]):glyph(Vector2(x-41.+k*13.,y),7.6,WET)
	right("%d/%d"%recorded,x-3,y+6.5,48.,18,col,"mono")
	if ok:ln(x-47,y+16,x+45,y+16,MINT,1.4)

func background():
	draw_tex("reedrack",0,0,W,H)
	g.stage.drizzle(Rect2(4.,159.,236.,303.),72,.92,1.02)
	g.stage.layer.wavelets(Rect2(0,0,W,H),g.time if g.cfg.motion else .0,Vector2(.049,.483),Vector2(.048,.025),Color("aec9ee"),9)
	gradient(0,0,W,122,fade(DEEP,.95),fade(DEEP,.08))
	gradient(0,746,W,154,fade(DEEP,0.),fade(DEEP,.95))
func establish():
	background()
	for i in range(9):
		under(spot(i)+Vector2(0,48),125.)
		pad(spot(i),280.,Color("ece6e3"),i)
func returned():
	background()
	for i in [4,7,8]:
		pad(spot(i),280.,Color("c4d1f2"),i)
	for i in LOAN:pad(seat_at(i),181.,Color.WHITE,i)
func draw_rack(r,t,interactive=true):
	var b=g.flow.active()
	var held=int(tug.get_slice(":",1)) if tug.begins_with("reed:") and distance>9. else -1
	for i in range(9):
		var p=spot(i)
		var allowed=interactive and i!=r.opened and not i in r.loans and r.phase!="send"
		var id="reed:"+str(i)
		var hot=hit(id,p.x-141,p.y-62,282,122,allowed)
		if i in r.loans or i==r.opened or i==held and r.phase!="tally": continue
		var offset=Vector2(0.,-7. if hot and g.cfg.motion else 0.)
		if i==bump and tick>.0 and g.cfg.motion:offset.x+=sin(tick*48.)*tick*13.
		under(p+Vector2(0,48),126.)
		var tint1=Color("ced4ef") if r.phase=="find" and not i in PLACES else Color("ece6e3")
		if r.phase in ["carry","send"] and t.marks[i]==1:tint1=Color("93a9c9")
		pad(p+offset,280.+8.*float(hot),Color.WHITE if hot else tint1,i)
		var q=p+offset+Vector2(2,42)
		if i in PLACES and not i in r.known:
			var a=sin(g.time*3.) if g.cfg.motion else .0
			circle(q.x,q.y,17.+2.*a,SUN,1.72)
			dia(q.x,q.y,6.8,SLATE)
			dia(q.x,q.y,4.5,SUN)
		elif t.marks[i]!=0 and (r.phase!="find" or i in r.known):stamp_pad(q,t.marks[i]==1,i in PLACES)
		elif hot and r.phase=="tally":glyph(q,11.,SLATE,not t.pencil)
		if hot:corner(p.x-136,p.y-61,272,119,SUN,12,1.8)
	if r.phase!="find":
		for i in range(3):
			var col=parent.get_ref().sum_line(b,t,false,i)
			var row=parent.get_ref().sum_line(b,t,true,i)
			var x=MIDDLE[i];var y=HEIGHTS[i]
			center(COLS[i],x-88.,175,176.,22,Color("0c2557"),"bold")
			tally(Vector2(x,748),col)
			tally(Vector2(506.,y-8),row)
			center(ROWS[i],452.,y+33.,106.,17,PAPER,"bold")
	else:
		for i in range(3):
			center(COLS[i],MIDDLE[i]-88.,175.,176.,22,Color("0c2557"),"bold")
	for i in r.loans:
		if i!=flight:
			under(seat_at(i)+Vector2(0,32),75.)
			pad(seat_at(i),182.,Color.WHITE,i)
	if flight>=0:
		var d=smoothstep(.0,1.,flight_time/.44)
		pad(animate_from.lerp(seat_at(flight),d)-Vector2(0.,minf(58.,animate_from.distance_to(seat_at(flight))*.19)*sin(PI*d)),lerpf(flight_width,182.,d),Color.WHITE,flight)
	if held>=0 and r.phase!="tally":
		var pt=now
		var span=drag_width(pt)
		under(pt+Vector2(0.,span*.215),span*.393,.56)
		pad(pt,span,Color.WHITE,held)
		if r.phase=="carry" and t.marks[held]==1:stamp_pad(pt+Vector2(0.,span*.147),true)

func draw_inspection(r):
	var dry=r.opened==0
	var p=Vector2(813,354)
	var q=lerpf(278.,990.,smoothstep(.0,1.,travel))
	var center1=spot(r.opened).lerp(p,smoothstep(.0,1.,travel))
	under(center1+Vector2(0.,187.),q*.382,.64)
	pad(center1,q,Color.WHITE,r.opened)
	if travel<.98 and g.cfg.motion:return
	var top=Vector2(816.,481.)
	var len1=116.*tactile
	rect(780,496,72.,len1+24.,Color("111d38"))
	rect(785,502.,62.,len1+10.,Color("d9c9a5"))
	for i in range(8):
		var yy=506.+i*13.
		if yy>=502.+len1:break
		ln(792.,yy,839.,yy+2.,Color("bfb18e"),1.6)
	if not dry and len1>16.:
		var level=minf(94.,len1-10.)
		for i in range(15):
			var x=787.+4.*i
			var wave=5.4*sin(i*8.953)+2.1*cos(i*3.4)
			ln(x,497.,x,503+level+wave,Color("28669c") if i%3!=1 else Color("3679aa"),4.15)
		if len1>92.:glyph(Vector2(814,545),16.,WET)
	var at=top+Vector2(0.,len1)
	rect(at.x-42.,at.y-1.,84,55,Color("302a41"))
	rect(at.x-38.,at.y+3.,76,48,BONE)
	ln(at.x-32.,at.y+6.,at.x+31.,at.y+6.,PAPER,3.)
	for k in range(3):ln(at.x-16.,at.y+17.+6*k,at.x+16.,at.y+17.+6*k,Color("b99276"),1.85)
	hit("tongue",743,462,152,209,not r.visible)
	if not r.visible:
		ln(816,562,816,620,SUN,2.)
		ln(806,611,816,621,SUN,2.)
		ln(826,611,816,621,SUN,2.)
		center("往下抽出白陶拉片",497,673,637,23,PAPER,"bold")
	else:
		center("边线留着一道深蓝水痕。" if not dry else "芯线从头到底都是浅色。",505.,707.,620.,23,PAPER,"bold")
		pill("classify:0","干燥",601,737,199,57,true)
		pill("classify:1","受潮",831,737,199,57,true)
	pill("reed_back","收回垫子",70.,773,185.,54.)
func draw(t):
	var r=t.reed
	background()
	gradient(0,76,558.,433.,fade(DEEP,.89),fade(DEEP,0.),true)
	if r.opened<0:
		draw_rack(r,t)
	else:
		draw_rack(r,t,false)
		rect(0,87,W,H-87,fade(DEEP,.79))
		draw_inspection(r)
		txt("边条检视      /      "+name_of(r.opened),75.,158.,23,SUN,"bold")
		if r.feedback!="":center(r.feedback,292.,853.,1024.,20,RED if r.fail else PALE)
		return
	var k=["find","tally","carry","send"].find(r.phase)
	var titles=["老廖记得的两格","哪一格沾过水？","先给等候的人留座","两块已借，四块待晒"]
	var tips=["取出窗边上层和下层的蒲垫，查看边条。其余垫子挪过，摸上去干湿也不能确定原位。","横竖边条各记下了几滴水？一滴对应这排的一块湿垫。用蓝签标湿，标够了就停。铜扣锁着你验过的两格。","把窗边的两块干垫拖到长椅上，或轻点借出。湿垫留给晒房。","把四块带湿签的垫子送去晾晒。晾过再复看，才能决定是否需要替换。"]
	gradient(0,100,457.,407.,fade(DEEP,.39),fade(DEEP,.0))
	txt("第三殡仪馆   /   公共蒲垫架",66.,164.,18,MINT,"bold")
	fit(titles[k],64.,221.,365.,34,PAPER,"title")
	para(tips[k],66.,268.,351.,21,32,PALE,"ui",4)
	if r.phase=="find":
		txt("已验边条     %d  /  2"%r.known.size(),65,430,23,SUN,"bold")
	elif r.phase=="tally":
		tag("symbol:0","标湿",65,412,141,48,not t.pencil)
		tag("symbol:1","标干",225,412,141,48,t.pencil)
		txt("已标湿 / 记录数",67.,500.,17,PAPER)
		pill("wipe","撤下活动签",990.,801.,210.,59.)
		pill("submit","核对位置    ›",1218.,801.,288.,59.,true)
	elif r.phase=="carry":
		var lit=SEAT.has_point(now) and tug.begins_with("reed:")
		corner(69.,549.,337.,162.,LIT if lit else SUN,17.,3. if lit else 1.9)
		center("等候椅      %d / 2"%r.loans.size(),99.,753.,272.,20,SUN,"bold")
	elif r.phase=="send":
		pill("submit","送晒房复看    ›",1203.,801.,303.,59.,true)
	if r.feedback!="":
		gradient(38,773,889,104,fade(DEEP,.97),fade(DEEP,.71),true)
		para(r.feedback,63.,819.,839.,21,31,RED if r.fail else SUN,"bold",2)
	elif r.phase=="tally":txt("轻点垫子挂签，再点一次撤下。",70.,836.,20,PAPER)
	elif r.phase=="find":txt("轻点取出，或向外拖动。",70.,836.,20,PAPER)


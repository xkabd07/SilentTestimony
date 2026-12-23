extends "res://ui/ink.gd"
# Near-side cargo conveyors. This is a reconstruction with station-clock
# times, not a measurement of the passengers' path through interstellar space.
const DEPTH=Color("081930")
const SKY=Color("78d8ff")
const ROUTE=Color("ffd291")
const WATER=Color("72eff8")
const HUB=Vector2(492.,449.)
# turn relative to cart direction in screen coordinates (+ is clockwise);
# water on left (-) or right (+) after turn; calibrated time to school gate.
const DOCKS=[[-1,-1,12],[1,-1,15],[1,1,12],[-1,1,11],[1,-1,12],[1,1,9]]
const LOAD=402
const ACCEPT=414
const VERDICTS=["这批学生跟椅子一起在北辰下了船","按另星标准拨款，货物在北辰交付","船先去了外星系，返航时才停北辰"]
const TITLES=["复原卸货路线","查哪条货轨准时到校","限定这次调查的结论"]
const STEPS=["核对所选泊位","比对签收时间","记入调查簿"]
var test_started=-1.
var current=-1
var started=.0
func active():
	return g.s.get("mode","")=="match" and g.s.temp.has("berth25") and g.flow.active().has("berth25")

func reset(t):
	t.berth25={"phase":0,"mask":0,"choose":-1,"conclusion":-1}
	cancel()

func cancel():
	test_started=-1.
	current=-1
	started=.0

func matching(elapsed=false):
	var mask=0
	for k in 6:
		var d=DOCKS[k]
		if d[0]==1 and d[1]==-1 and (not elapsed or LOAD+d[2]==ACCEPT):
			mask|=1<<k
	return mask

func valid(s,b):
	var t=s.get("temp",{})
	if not t is Dictionary:return false
	if not t.has("berth25"):return true
	if s.get("mode","")!="match" or not b.has("berth25") or b.type!="match":return false
	if t.has("undo25") or t.has("original25") or t.has("reader25"):return false
	var v=t.berth25
	if not v is Dictionary or v.size()!=4:return false
	for k in ["phase","mask","choose","conclusion"]:
		if typeof(v.get(k))!=TYPE_INT:return false
	if v.phase not in range(3) or v.mask not in range(64) or v.choose not in range(-1,6) or v.conclusion not in range(-1,3):return false
	if v.phase==0:return v.choose==-1 and v.conclusion==-1
	if v.mask!=matching():return false
	if v.choose>=0 and not (v.mask & (1<<v.choose)):return false
	if v.phase==1:return v.conclusion==-1
	return v.choose>=0 and (1<<v.choose)==matching(true)

func hint(deep=false):
	var v=g.s.temp.berth25
	if v.phase==0:
		return "把自己想成推车的人。顺着箭头往前，先朝自己的右手转，再看青色水滴在转弯后的哪一边。符合的有两处。" if deep else "外圈是货舱，箭头指向下车的方向。点一下标出泊位，再点一次就能取消。找全所有符合口述的地方。"
	if v.phase==1:return "货车离舱和过校门相差十二分钟。轨道不停靠，提前到也对不上。" if deep else "两边用的是同一座站的钟。看物证里的时间，再点一次能按时到达的泊位。"
	return "船员在货单上签了字。他能替每一个孩子证明出生地吗？" if deep else "查看靠泊与交付记录，选一句能写进调查簿的话。"

func issue(v):
	if v.phase==0:
		if v.mask==0:return "点泊位或旁边的轨道，标出可能的卸货点。"
		for j in 6:
			if not (v.mask & (1<<j)):continue
			if DOCKS[j][0]!=1:return "%02d 号出舱后向左转了。请顺着箭头看。"%(j+1)
			if DOCKS[j][1]!=-1:return "%02d 号转弯后，补水口在右手边。"%(j+1)
		if v.mask!=matching():return "还有别的泊位也符合两条口述，别急着排除。"
	elif v.phase==1:
		if v.choose<0:return "再点一次符合运单时刻的泊位。"
		var diff=LOAD+DOCKS[v.choose][2]-ACCEPT
		if diff!=0:return "从这里走，会比签收时刻%s %d 分钟。"%["晚" if diff>0 else "早",absi(diff)]
	elif v.conclusion<0:return "选一条有原件支持的结论。"
	elif v.conclusion==0:return "签收单上只有货物和校舍，没有乘客名单。"
	elif v.conclusion==2:return "账上写的是拨款标准。请再看原船的往返时间。"
	return ""

func apply(id):
	var t=g.s.temp
	var v=t.berth25
	if id=="writ:demo":
		test_started=g.time
		g.reset_focus()
		return
	if test_started>=.0:
		if id=="writ:close":
			test_started=-1.
			g.reset_focus()
		return
	if id=="clear":
		if v.phase==0:v.mask=0
		else:
			v.phase-=1
			v.conclusion=-1
			if v.phase==0:v.choose=-1
		current=-1
		g.reset_focus()
	elif id.begins_with("wharf:") and v.phase<2:
		var j=int(id.get_slice(":",1))
		if j not in range(6) or (v.phase==1 and not (v.mask & (1<<j))):return
		if v.phase==0:v.mask^=1<<j
		else:v.choose=j
		current=j
		started=g.time
	elif id in ["ruling:0","ruling:1","ruling:2"] and v.phase==2:
		v.conclusion=int(id.right(1))
	elif id=="submit":
		t.memo=issue(v)
		if not t.memo.is_empty():
			g.sound.fx("tick",.61)
			g.checkpoint()
			return
		if v.phase==2:
			g.s.log.append(["北辰维修航段","05 号泊位与口述、离舱和签收时间相符。核实了椅子的去向，不能据此推断孩子们的原籍。",g.s.loc])
			g.cases.say_after(g.flow.active().done)
			return
		v.phase+=1
		current=-1
		g.reset_focus()
	else:return
	t.memo=""
	g.sound.fx("scan" if id=="submit" else "link",.64)
	g.checkpoint()

func segment(p,q,col,w):
	ln(p.x,p.y,q.x,q.y,col,w)
func drop(pos,r):
	var p=pos
	poly([p+Vector2(0,-1.84*r),p+Vector2(-.88*r,-.38*r),p+Vector2(.88*r,-.38*r)],WATER)
	disc(p.x,p.y,r,WATER)
	disc(p.x-2.,p.y-2.,r*.33,PAPER)

func path_line(m,forward,direction,water_side,tint,age,show):
	var turn=forward.rotated(PI*.5*direction)
	var a=m-forward*92.
	var b=m+turn*76.
	var fountain=m+turn*48.+turn.rotated(PI*.5*water_side)*30.
	for i in 2:
		var v=forward if i==0 else turn
		var p=a if i==0 else m
		var q=m if i==0 else b
		segment(p,q,Color("234265"),19.)
		segment(p,q,tint,2.2)
		var where=p.lerp(q,.55)
		var right=v.rotated(PI*.5)
		poly([where+v*9.,where-v*7.+right*7.,where-v*7.-right*7.],tint)
	# A short concrete wall ahead of the turn.
	var edge=m+forward*21.
	segment(edge-turn*22.,edge+turn*15.,PAPER,6.)
	drop(fountain,9.)
	if show:
		var travel=clampf(age*1.12,.0,2.)
		var p=a.lerp(m,travel) if travel<=1. else m.lerp(b,travel-1.)
		circle(p.x,p.y,12.,ROUTE,2.)
		disc(p.x,p.y,6.,ROUTE)

# A spoke's rectangular bounds are only a broad phase. Check the actual
# elbow, direction, fountain and number; no invisible sectors between piers.
func geometry(j):
	var out=Vector2.RIGHT.rotated(TAU*j/6.-PI*.5)
	var turn=(-out).rotated(PI*.5*DOCKS[j][0])
	var hub=HUB+out*166.
	var water=hub+turn*48.+turn.rotated(PI*.5*DOCKS[j][1])*30.
	return [HUB+out*294.,hub,hub+turn*76.,water]

func eligible(id,p):
	var j=int(id.get_slice(":",1))
	if j not in range(6):return false
	var pts=geometry(j)
	if p.distance_to(pts[0])<=32. or p.distance_to(pts[3])<=18.:return true
	for k in 2:
		if p.distance_to(Geometry2D.get_closest_point_to_segment(p,pts[k],pts[k+1]))<21.:return true
	return false

func map(v):
	var k=v.phase
	for r in [154,280,326]:circle(HUB.x,HUB.y,r,fade(SKY,.23),1.5)
	for j in range(96):
		var dir=Vector2.RIGHT.rotated(TAU*j/96.)
		segment(HUB+dir*316.,HUB+dir*(324. if j%4==0 else 319.),fade(SKY,.37),1.6)
	var count=0
	for j in 6:
		var out=Vector2.RIGHT.rotated(TAU*j/6.-PI*.5)
		var d=DOCKS[j]
		var chosen=(v.mask & (1<<j))!=0
		if chosen:count+=1
		var on=chosen if k==0 else v.choose==j
		var pos=HUB+out*294.
		var at=HUB+out*228.
		var usable=k==0 or (k==1 and chosen)
		var hovered=hit("wharf:"+str(j),at.x-131.,at.y-131.,262.,262.,usable)
		var shade_=LIT if hovered and not on else ROUTE if on else SKY if usable else Color("47627a")
		if k>0 and (not chosen or k==2 and not on):
			circle(pos.x,pos.y,17.,shade_,2.)
			segment(pos-Vector2(13,12),pos+Vector2(13,12),shade_,2.)
			continue
		if hovered:circle(pos.x,pos.y,33.,LIT,1.8)
		var replay=g.cfg.motion and j==current and g.time-started<2.5
		path_line(HUB+out*166.,-out,d[0],d[1],shade_,g.time-started,replay)
		disc(pos.x,pos.y,27.,shade_ if on else DEPTH)
		circle(pos.x,pos.y,27.,shade_,2.4)
		center("%02d"%(j+1),pos.x-30,pos.y+8.,60,23,INK if on else shade_,"mono")
		if k>0 and (k==1 or on):
			var edge=1 if out.x>=-.1 else -1
			var x=pos.x+edge*89.
			center("%d 分"%d[2],x-53,pos.y+7,106,22,shade_,"bold")
	disc(HUB.x,HUB.y,98.,Color("102a41"))
	circle(HUB.x,HUB.y,98.,fade(SKY,.55),1.6)
	center("北辰校舍",HUB.x-102,HUB.y-5,204,25,PAPER,"heading")
	center(("选中  %d  处"%count) if not k else "终点闸",HUB.x-104,HUB.y+33,208,20,ROUTE,"bold")
	drop(Vector2(96,723),8.)
	txt("补水口",115,731,19,WATER)
	if k<2:fit("点击泊位编号或轨道",697,733,214,18,PALE)
	else:fit("05 号   /   12 分钟",697,733,214,18,ROUTE)

func demo(dt):
	var age=fposmod(dt,6.6) if g.cfg.motion else 5.9
	rect(0,76,W,H-76,fade(DEPTH,.98))
	txt("练习     /     从推车人的方向看",183,213,34,PAPER,"heading")
	pill("writ:close","回到货港",1188,167,204,57,true)
	for j in 2:
		var p=Vector2(413.+j*537.,421.)
		var d=Vector2.RIGHT.rotated(PI*j)
		var ready=age>=j*2.4
		path_line(p,d,1,-1,MINT,age-j*2.4,ready)
		center("舱门",p.x-d.x*154-55,p.y+9,110,22,PALE)
		center("右转   ·   水在左边" if age>2.+2.4*j else "看车头的方向",p.x-200,588,400,23,SUN if ready else PALE,"bold")
	para("两条路朝向相反，推车的人却都向右拐。先找出转向相同的泊位，再按转弯后的方向认补水口。",197,701,1200,25,38,PAPER)

func draw():
	var t=g.s.temp
	var v=t.berth25
	var k=v.phase
	draw_tex("ringberth25b",0,0,W,H)
	rect(0,0,W,H,fade(DEPTH,.86))
	if test_started>=.0:
		demo(g.time-test_started)
		return
	map(v)
	rect(924,118,621,659,fade(DEPTH,.94))
	corner(924,118,621,659,fade(SKY,.68),27.,2.)
	txt("%02d  /  03"%(k+1),967,176,21,MINT,"mono")
	pill("writ:demo","操作演示",1331,139,174,51)
	txt(TITLES[k],966,245,31,PAPER,"heading")
	ln(969,271,1502,271,LINE)
	if k==0:
		txt("旧舟工   /   卸货口述",965,328,23,SUN,"bold")
		para("“从舱门出来，面前一道矮墙。我推着车右拐，拐过去，补水口就在我左手边。”",966,384,532,26,43,PAPER)
		txt("智核已调出六处泊位的旧图。",966,582,23,MINT)
		para("外圈是货舱。顺着箭头走，先认转弯方向，再认水滴在哪边。",966,632,517,22,35,PALE)
	elif k==1:
		txt("同一站时   /   自动货轨",966,331,23,SUN,"bold")
		for j in 2:
			var y=411+85*j
			txt(["底座感应    ·    离舱","校门感应    ·    签收"][j],969,y,23,PALE)
			right(["06:42","06:54"][j],1288,y,197,34,LIT,"mono")
		ln(969,534,1502,534,LINE)
		para("过闸自动签收，途中没有停车。左图列出各泊位到终点的固定用时。哪一个与记录吻合？",967,601,528,24,40,PAPER)
	else:
		para("财务凭据写着“另星安置”。货艇出航到返港的间隔，不够它往返另一恒星系。货单上只有 42 把椅子。",964,327,532,23,37,PALE)
		for j in 3:
			var y=457+90*j
			var hot=hit("ruling:"+str(j),952,y,557,71)
			var col=SUN if v.conclusion==j else MINT if hot else PAPER
			rect(952,y,557,71,fade(col,.121 if v.conclusion==j else .064))
			circle(986,y+36,10.,col,2.)
			if v.conclusion==j:disc(986,y+36,6.,col)
			fit(VERDICTS[j],1013,y+44,477,23,col,"bold")
	rect(0,792,W,108,DEPTH)
	var tip=["点亮所有符合口述的泊位，再核对。再点一次可以取消。","点一个泊位，比较这趟车的时间。","选出有原件支持的结论。"][k]
	para(t.memo if t.memo!="" else tip,65,842,864,22,31,SUN if t.memo!="" else PALE,"ui",2)
	pill("clear","重选" if not k else "上一步",969,814,143,62)
	pill("submit",STEPS[k],1130,814,391,62,true,true,23)


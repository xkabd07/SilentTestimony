extends "res://ui/ink.gd"
# Units on this optical vernier are integer hundredths of a millimetre.
# Fixed track interval .05, five moving intervals fit four fixed (.04).
# The numbers come from the physical read, never from the chosen tooth.
const REF=5
const MOVING=4
const CENTER=Vector2(800.,1904.)
const R=1469.
const PITCH=.125
const STRAW=Color("ffd390")
const NIGHT=Color("101833")
const MIST=Color("a3c5e0")
const SKY=Color("9ef5e9")
var held=false
var pulse=.0
var note=""
var elapsed=.0
var failure=.0
var needle=-1.
const Sight=preload("res://world/keel_sight.gd")
var sight

func _init(game):
	super(game)
	sight=Sight.new(game)

func oblique(b):
	return engaged(b) and sight.slot(b)!=0

func reset():
	sight.reset()
	held=false
	note=""
	elapsed=.0
	pulse=.0
	failure=.0
	needle=-1.

func engaged(b):
	return b.has("curve") and b.curve.ticks.size()<b.reads.size()

func specimen(b):
	return int(round(float(b.reads[b.curve.ticks.size()])*100.))

func phase(n):
	return n%REF

func fixed(n):
	return n-phase(n)

func residual(n,i):
	return (n+i*MOVING)-(fixed(n)+i*REF)

func position(i):
	return (float(i)-2.5)*PITCH

func at(a,h=.0):
	return CENTER+Vector2(0.,h-R).rotated(a)

func moving(n,i):
	return position((phase(n)+MOVING*i)/float(REF))

func nearest(n,p):
	var angle=atan2(p.x-CENTER.x,CENTER.y-p.y)
	var step=((angle/PITCH+2.5)*REF-phase(n))/float(MOVING)
	return clampi(roundi(step),0,4)

func choose(i):
	var b=g.s.bag
	if i==b.curve.pick:return
	b.curve.pick=i
	failure=.0
	note=""
	g.sound.fx("tick",.27,.91+.06*i)
	pulse=.62

func begin(id,p):
	var b=g.s.bag
	if not engaged(b):return
	if oblique(b):sight.start(id,b,p);return
	if id.begins_with("g_lane:") or id=="g_sweep":
		held=true
		choose(nearest(specimen(b),p))

func move(p):
	if sight.holding:sight.motion(p);return
	if not held:return
	var b=g.s.bag
	choose(nearest(specimen(b),p))

func release(p):
	if sight.holding:return sight.release(g.s.bag,p)
	if not held:return false
	move(p)
	held=false
	g.checkpoint()
	return true

func update(dt):
	elapsed+=dt
	sight.step(g.s.bag,dt)
	pulse=maxf(.0,pulse-dt)
	failure=maxf(.0,failure-dt)
	var desired=float(g.s.bag.curve.pick)
	if desired>=0.:
		needle=lerpf(needle,desired,1.-exp(-26.*dt)) if needle>=.0 and g.cfg.motion else desired

func click(id,_p):
	var b=g.s.bag
	if not engaged(b):return
	if oblique(b):sight.click(id,b);return
	var q=b.curve
	var n=specimen(b)
	if id in ["g_prev","g_next"]:
		choose(posmod(int(q.pick)+(-1 if id=="g_prev" and q.pick>=0 else 1),5))
	elif id.begins_with("g_lane:"):
		choose(clampi(id.get_slice(":",1).to_int(),0,4))
	elif id=="g_sweep":
		choose(nearest(n,_p))
	elif id=="g_read":
		var i=int(q.pick)
		if i<0:
			note="先点一条下排的线。要找上下刚好接通的那条。"
			return
		var err=residual(n,i)
		if err!=0:
			q.misses+=1
			failure=2.6
			g.sound.fx("fault",.42,.91)
			note="下排这条偏%s。再%s找 %d 格，试试两线能否接通。"%[("右" if err>0 else "左"),("往右" if err>0 else "往左"),absi(err)] if q.misses>1 else "这两线之间还有一小截横差。沿着下排换一条。"
		else:
			q.ticks.append(i)
			q.pick=-1
			g.sound.fx("clue",.6,.87+.09*i)
			g.gauge.after_fringe(b,n)
			return
	g.checkpoint()

func title(b):
	if oblique(b):return "把视线移到红菱正前方"
	return "读出第一道亮纹" if b.curve.ticks.is_empty() else "读出复测亮纹"

func hint(b):
	if oblique(b):return "按住下半枚红菱，往%s拖到上半枚正下方再松手。也能点一下下半枚。"%("右" if sight.slot(b)<0 else "左")
	var n=specimen(b)
	return "从下排 0 起看，点一下与上排接成一条的线。下排每格少 0.01 毫米。第 %d 线重合，补上 %0.2f 毫米。"%[phase(n),phase(n)*.01]

func ray(a,h1,h2,color,width):
	g.draw_line(at(a,h1),at(a,h2),color,width,true)

func bow(h,a,z,col,w):
	g.draw_arc(CENTER,R-h,-PI*.5+a,-PI*.5+z,86,col,w,true)

func render(b):
	var q=b.curve
	var aiming=oblique(b)
	var eye=sight.eye(b)
	var n=specimen(b)
	var pick=int(q.pick)
	var base=fixed(n)
	var ok=pick>=0 and residual(n,pick)==0
	var tint=SKY if ok else (RED if failure>.0 else STRAW)
	var reveal=smoothstep(0.,.43,elapsed) if g.cfg.motion else 1.
	var sweep=(sin(elapsed*2.56)*.5+.5) if g.cfg.motion else .5
	photo("grating20",Rect2(0,0,W,H),Color.WHITE,1.+.038*(1.-reveal))
	gradient(0,0,W,287,Color("091427ff"),Color("09142700"))
	gradient(0,640,W,260,Color("060e2500"),Color("070e20fa"))
	var which=q.ticks.size()
	gradient(0,93,490,73,fade(DEEP,.74),fade(DEEP,.0),true)
	gradient(1110,93,490,73,fade(DEEP,.0),fade(DEEP,.79),true)
	txt("03   /   三号接头     ·     "+("初测" if which==0 else "复测"),89,147,21,PAPER,"bold")
	right("同径校正   /   已扣除弧差",1000,147,509,18,LIT,"bold")
	# The 0.5 mm scale on the instrument is divided into ten .05 steps here.
	# Refraction is shown using angle. No interpolation of the actual numbers.
	var LO=-.36
	var HI=.36
	bow(0.,LO,HI,Color("657898"),1.5)
	bow(-45.,LO+.008,HI-.008,Color("505b89"),1.25)
	bow(65.,-.284,.284,Color("505b89"),1.25)
	for i in range(-45,46):
		var a=i*.008
		var peak=pow(maxf(.0,1.-absf(a-(sweep-.5)*.68)*10.),2.)
		ray(a,-21.-peak*14.,-6.,fade(MIST,.065+peak*.14),1.5)
	# Each two sight steps shift the rear image by one .01 division. A
	# plausible-looking join at an oblique angle is never recorded.
	var parallax=PITCH*.1*eye
	var origin=moving(n,0)+parallax
	for j in range(6):
		var a=position(j)
		var same=j==pick
		var ink=tint if same else PAPER
		ray(a,-40.,-.5,ink,4. if same else 2.6)
		var p=at(a,-60.)
		if not aiming:center("%0.2f"%((base+j*REF)*.01),p.x-50,p.y+6,100,21,ink,"mono")
		if j==0:
			var pin=at(a,-46.)
			dia(pin.x,pin.y,4.,STRAW)
	var off=parallax
	hit("g_sweep",279.,387.,1040.,177.,not aiming)
	for j in range(5):
		var a=moving(n,j)+off
		var p=at(a,46.)
		var hot=hit("g_lane:"+str(j),p.x-54.,p.y-49.,108.,104.,not aiming)
		var aimed=g.keyboard and g.focus_id=="g_lane:"+str(j)
		var ink=tint if j==pick else (PAPER if hot else SKY)
		if aimed:circle(p.x,p.y+3.,26.,SUN,2.6)
		ray(a,0.,32.,ink,4. if j==pick or hot else 2.75)
		if j==pick or hot:
			disc(p.x,p.y+3.,18.,Color("0d2447"))
			circle(p.x,p.y+3.,18.+2.*pulse,ink,1.7)
		if not aiming:center(str(j),p.x-25,p.y+11.,50,23,ink,"mono")
	var z=at(origin,0.)
	poly([z,z+Vector2(-8,13),z+Vector2(9,13)],PAPER)
	if aiming:
		g.draw_arc(Vector2(800.,1370.),1108.,-PI*.5-.20,-PI*.5+.2,70,fade(SKY,.17),1.27,true)
		var d=eye*.045
		for k2 in range(21):
			ray(d+(k2-10)*.003,76.,103.,fade(SKY,.038*(1.-absf(k2-10.)*.084)),5.)
		sight.paint(b,elapsed)
		return
	if pick>=0:
		# The moving glow is a locator, never an engraving. Even on the
		# first frame after a fast scrub there is exactly one measured ray.
		var a=moving(n,pick)
		var gleam=moving(n,needle if needle>=0 else pick)
		var p=at(a,0.)
		ray(gleam,-44.,32.,fade(tint,.08+.06*sweep),21.)
		if ok:
			ray(a,-40.,32.,SKY,4.)
			dia(p.x,p.y,8.,PAPER)
		else:
			g.draw_line(at(position(pick),0.),at(moving(n,pick),0.),tint,4.,true)
			disc(p.x,p.y,4.,tint)
	# Both rows are in the glass, anchored to the same drawing in all modes.
	if sight.snap_time>.0 and g.cfg.motion:
		sight.paint(b,elapsed)
		var progress=1.-sight.snap_time/.91
		for side in [-1,1]:ray(.312*progress*side,-93.,-81.,fade(SKY,.42*(1.-progress)),6.)
	if sight.snap_time<.1 or not g.cfg.motion:center("上排   ·   每格 0.05 mm",478,315,644,19,MIST,"bold")
	center("下排   ·   每格 0.04 mm",489,583,622,19,SKY,"bold")
	var reading="%.2f  +  %s  =  %s  mm"%[base*.01,("%.2f"%(pick*.01) if pick>=0 else "…"),("%.2f"%((base+pick)*.01) if pick>=0 else "…")]
	center(reading,385,644,830,28,tint if pick>=0 else PAPER,"mono")
	var guide="下排的 0 刚过 %.2f。选出上下接成直线的一对。"%(base*.01)
	if ok:guide="两线相合。下排第 %d 线补上 %.2f 毫米。"%[pick,pick*.01]
	if note!="":guide=note
	fit(guide,84,777,868,24,RED if failure>.0 else PAPER,"bold")
	fit("斜向也算直线。点下排数字，或沿着玻璃滑动。每差一格，补 0.01 毫米。",85,830,870,18,PALE)
	pill("g_prev","‹",1009,760,77,62,false,true,27)
	pill("g_next","›",1096,760,77,62,false,true,27)
	pill("g_read","记下亮纹" if which==0 else "核对两读",1191,760,324,62,ok,true,22)

extends "res://ui/ink.gd"
# The station records a displacement trace in local proper time. Both runs use the same
# proportional restoring force and a regulated damping ratio. The station's certified
# coefficient already includes damping. Never infer custody from this measurement.
const TARE=6.4
const BASE=8.
const K=10.
const BETA=.053
const DURATION=2.4
const START=132.
const SCALE=420.
const EQUIL=622.
const AMPLITUDE=210.
const WELL=Vector2(1429,491)
const ORIGIN=Vector2(622,489)
const CAPTION=["对照底面的两处银亮磨痕，连同用途和检定日一起留档。","按住铜色凹口向右拉至白线，再松开。先让空滑台走一趟。","从起点向右拖到第一次回到右端的位置。也可直接点选波峰。","把右侧的空轮架拖入滑台的两个轮槽。封盒留在车上。","同一条轨、同一个止点。这次带上空轮架再拉一次。","观察橙线。标出轮架随滑台走完一次往返的时刻。","比较两次检定的质量差。可以重放两条记录，核对同向波峰。"]
var run=-1.
var pull=0.
var mark=-1.
var grabbed=""
var start=Vector2.ZERO
var cursor=Vector2.ZERO
var repeat_view=false
var explain=false
var ringing=0.
var set_down=-1.
var cycle_no=0
var flicker=.0

func reset():
	run=-1.
	pull=.0
	mark=-1.
	grabbed=""
	repeat_view=false
	explain=false
	ringing=.0
	cycle_no=0
	set_down=-1.
	flicker=.0
	var b=g.s.get("bag",{})
	if g.s.get("mode","")!="bench" or b.get("tool","")!="weigh":return
	if not b.has("rail"):
		# Old saves may carry a partial combination from the former representation.
		b.step=0
		b.tapped=[]
		b.note=""
		b.rail={"version":1,"points":0,"record":false,"periods":[]}
	b.step=int(b.step)
	b.rail.points=int(b.rail.points)

func valid(s):
	if s.get("mode","")!="bench" or s.get("bag",{}).get("tool","")!="weigh":return true
	if s.chapter!="001" or s.temp.get("pending","")!="rktray":return false
	var b=s.bag
	if not b.has("rail"):return true
	var r=b.rail
	if not r is Dictionary or r.get("version")!=1 or not r.get("periods") is Array or not r.get("record") is bool:return false
	if not b.get("step") in [0,1,2,3,4,5,6] or not r.get("points") in [0,1,2,3]:return false
	if b.step>0 and (r.points!=3 or not r.record):return false
	if b.step==0 and r.record:return false
	var samples=[80,120].slice(0,2 if b.step==6 else 1 if b.step>=3 else 0)
	return samples==r.periods

func ready():
	return g.s.bag.step==6 and valid(g.s) and run<0 and not explain

func hint():
	match int(g.s.bag.step):
		0:return "看两轮之间的两处抛光凹面。分别点取，再收下右侧随附的检定页。"
		1,4:return "把滑台向右拉满一格再松手。轻点铜扣也能用固定行程复演。"
		2:return "曲线从右端出发。到谷底时才到左端，再往右找第一个峰顶，在 0.80 秒。"
		3:return "拖动侧槽里的白色轮架，让两只轮子都落进靛蓝色轮槽。也可轻点轮架。"
		5:return "带轮架的橙线走得慢些，1.20 秒时第一次回到右端。"
	return "同一滑台多出的质量属于空轮架。原封状态仍须看封号和交接记录。"

func period(loaded):
	return sqrt((TARE+(BASE if loaded else 0.))/K)

func wave(loaded,t):
	var phi=TAU*t/period(loaded)
	return exp(-BETA*phi)*(cos(phi)+BETA*sin(phi))

func total_cs(r):
	if r.periods.size()!=2:return 0.
	return K*(pow(r.periods[1]*.01,2.)-pow(r.periods[0]*.01,2.))

func to_stage(which,sound="ink"):
	var b=g.s.bag
	b.step=which
	b.note=""
	b.wrong=.0
	mark=-1.
	grabbed=""
	g.sound.fx(sound,.74)
	g.reset_focus()
	g.checkpoint()

func busy():
	return run>=0 or set_down>=0

func start_run(repeat=false):
	if busy():return
	var b=g.s.bag
	if (not repeat and b.step not in [1,4]) or (repeat and b.step not in [2,5,6]):return
	b.note=""
	b.wrong=.0
	repeat_view=repeat
	cycle_no=0
	pull=.0
	mark=-1.
	grabbed=""
	run=.0
	if g.cfg.motion:g.sound.fx("railfree" if b.step<4 else "railfull",.79)
	else:g.sound.fx("tick",.54)
	if not g.cfg.motion:step(3.)

func step(dt):
	flicker+=dt
	if grabbed!="" and g.down=="":
		grabbed=""
		mark=-1.
		pull=.0
	if set_down>=0:
		set_down+=dt
		if set_down>.54 or not g.cfg.motion:
			set_down=-1.
			to_stage(4,"link")
	if run<0:return
	var loaded=g.s.bag.step>=4
	run+=dt
	var n=floori(run*2./period(loaded))
	if n>cycle_no:
		cycle_no=n
		if not g.cfg.motion:g.sound.fx("tick",.32,1.3 if cycle_no%2==0 else .96)
	if run>=DURATION+.32:
		run=-1.
		if not repeat_view:to_stage(5 if loaded else 2,"focus")
		repeat_view=false

func flag(what):
	var b=g.s.bag
	b.note=""
	b.rail.points=int(b.rail.points)|(1<<what)
	g.sound.fx("tick",.78,1.04+what*.24)
	g.checkpoint()

func attach():
	g.s.bag.note=""
	set_down=0.
	grabbed=""
	g.sound.fx("rackfit",.69)
	if not g.cfg.motion:step(.65)

func read(t):
	var b=g.s.bag
	if b.step not in [2,5] or busy():return
	var target=period(b.step==5)
	var number=clampf(snappedf(t,.01),0.,DURATION)
	mark=number
	if absf(number-target)<.068:
		b.rail.periods.append(roundi(target*100.))
		to_stage(3 if b.step==2 else 6,"link")
		return
	var message="这时滑台还在移动。找触线后第一个向上的峰顶。"
	if number<.08:message="起点已记录。要等滑台先离开，再回到同一侧。"
	elif absf(number-target*.5)<.095:message="只到对面，走了半程。再找返回右侧的那个波峰。"
	elif number>target+.067:message="已经多算了一段。只取出发后第一次回到右侧的峰。"
	g.bench.wrong(message)

func begin(id,at):
	if busy() or explain or id not in ["rail:launch","rail:dock","rail:curve"]:return
	grabbed=id
	start=at
	cursor=at
	move(id,at)

func move(id,at):
	if id!=grabbed:return
	cursor=at
	if id=="rail:launch":
		var old=pull
		pull=clampf(at.x-start.x,.0,AMPLITUDE)
		if old<AMPLITUDE-.1 and pull>=AMPLITUDE-.1:g.sound.fx("tick",.78,1.26)
	if id=="rail:curve":
		mark=clampf((at.x-START)/SCALE,0.,DURATION)

func drop(id,at):
	if grabbed=="" or grabbed!=id:return
	move(id,at)
	grabbed=""
	if id=="rail:launch":
		if start.distance_to(at)<8 or pull>=AMPLITUDE-13:start_run()
		else:g.bench.wrong("还没拉到白色止点。两趟要从相同的位置出发。")
		pull=.0
	elif id=="rail:dock":
		if start.distance_to(at)<8 or Rect2(334,288,576,238).has_point(at):attach()
		else:g.bench.wrong("轮子没有入槽，不能让它在复演时滑动。把轮架放到台面中央。")
	elif id=="rail:curve":
		read(mark)

func click(id,where):
	if busy():return
	var b=g.s.bag
	if id=="rail:why":
		explain=not explain
		g.sound.fx("paper")
		g.reset_focus()
		return
	if explain:return
	match id:
		"rail:left","rail:right":
			if b.step==0:flag(0 if id=="rail:left" else 1)
		"rail:copy":
			if b.step==0:
				if b.rail.points!=3:
					g.bench.wrong("用途与检定日要跟实物一起留。再找找底部两处亮痕。")
				else:
					b.rail.record=true
					to_stage(1,"paper")
		"rail:launch":start_run()
		"rail:dock":
			if b.step==3:attach()
		"rail:replay":start_run(true)
		"rail:curve":read((where.x-START)/SCALE)
		"rail:restart":
			if b.step==6:
				b.rail.periods=[]
				to_stage(1,"wheel")
		_:
			if id.begins_with("rail:time:"):read(int(id.get_slice(":",2))*.01)

func step_load(a):
	var v=clampf(a,0.,1.)
	return (v*v)*(3.-2.*v)

func chassis(x,base_y,width,mod=Color.WHITE):
	var h=width*174./724.
	image_part("transferkit",Rect2(5,393,719,174),Rect2(x-width*.5,base_y-h,width,h),mod)

func draw():
	var b=g.s.bag
	var n=int(b.step)
	photo("railbed",Rect2(0,0,W,H))
	gradient(0.,0.,W,202.,fade(DEEP,.995),fade(DEEP,.12))
	rect(0,0,W,147,fade(DEEP,.64))
	gradient(0,545,W,235,fade(DEEP,.16),fade(DEEP,.89))
	gradient(0,780,W,120,fade(DEEP,.89),DEEP)
	g.bench.kicker("TRANSIT   /   %02d"%(n+1),CAPTION[n])
	if n==0:draw_detail(b)
	else:
		draw_rail(b)
		draw_trace(b)
	if b.note=="":
		var caption=["纸面检定和器物痕迹一同留存。","沿水平方向往返，经过重力不同的泊位也能比对质量。","起点在最右端。向上的峰是右端，向下的谷是左端。","轮架和座槽须相扣。轮子若在槽内滑动，结果就不可信。","轮架上是空的，封盒没有参加这次检定。","先读橙线，再与青线的时间作比较。","空轮架　%.1f kg　　可据此验算计重差。封号、经手人仍要另核。"%total_cs(b.rail)]
		fit(caption[n],246,843,970,20,MINT if n==6 else PALE)
	if explain:draw_explainer()
	else:pill("rail:why","怎么看这条轨？",1295,172,256,50,false,not busy(),19)

func draw_detail(b):
	gradient(0,147,W,430,fade(DEEP,.2),fade(DEEP,.78))
	var r=b.rail
	var count=int(r.points&1)+int((r.points&2)>0)
	txt("黄线内    /    翻看底面",85,224,25,PAPER,"heading")
	draw_tex("chassisdown",68,234,1024,423)
	var anim=.5+.5*sin(flicker*3.5) if g.cfg.motion else .55
	for i in [0,1]:
		var x=262.+642.*i
		var used=r.points&(1<<i)!=0
		var hot=hit("rail:left" if i==0 else "rail:right",x-85,394,170,103,not explain)
		var accent=MINT if used else SUN
		var y=446.
		corner(x-72,y-34,144,68,DEEP,16,4.)
		corner(x-72,y-34,144,68,accent,16,2.)
		if not used:
			var spark=x-55+110*anim
			ln(spark-6,y+13,spark+6,y-13,fade(PAPER,.9),4.)
			ln(spark+3,y+13,spark+11,y-5,fade(PAPER,.8),1.5)
		ln(x,486,x,666,fade(DEEP,.83),4.)
		ln(x,486,x,666,accent,1.7)
		dia(x,666,5,accent)
		center(("左侧" if i==0 else "右侧")+("磨痕    已取" if used else "    查看亮痕"),x-133,702,266,21,accent if used or hot else PAPER,"bold")
	gradient(1066,238,534,505,fade(DEEP,.0),fade(DEEP,.87),true)
	rect(1135,260,7,310,Color("ddbb88"))
	rect(1142,260,384,310,Color("f0eddf"))
	var blue=Color("35577c")
	txt("随  附  检  定  页",1181,314,25,INK,"heading")
	ln(1181,340,1484,340,fade(blue,.65),1.5)
	txt("用途",1181,387,19,blue,"bold")
	txt("封盒专用轮架",1275,387,21,INK,"bold")
	txt("检定日",1181,438,19,blue,"bold")
	txt("随日戳一并留存",1275,438,21,INK,"bold")
	ln(1181,468,1484,468,fade(blue,.3))
	txt("底面痕迹",1181,529,21,INK,"bold")
	right("%d   /   2"%count,1321,529,155,26,blue,"mono")
	pill("rail:copy","附上两处痕迹    ›",1136,628,389,63,count==2,not explain,22)
	fit("这份记录只跟随轮架。",1136,739,389,19,PALE)

func draw_rail(b):
	var n=int(b.step)
	var active=n in [1,4] and not busy()
	var loaded=n>=4
	var x=EQUIL+pull
	if run>=0.:
		var amp=1.-smoothstep(DURATION,DURATION+.32,run)
		x=EQUIL+wave(loaded,minf(run,DURATION))*AMPLITUDE*amp
	var title_="带空轮架" if loaded else "滑台自检"
	var accent=SUN if loaded else MINT
	gradient(0,147,1115,193,fade(DEEP,.72),fade(DEEP,.0))
	txt(title_,65,224,34,PAPER,"heading")
	ln(65,246,192,246,accent,4.)
	if active or run>=0:
		for i in [-1,0,1]:
			var tx=EQUIL+AMPLITUDE*i
			var lit=i==1 and active
			var c=PAPER if lit else fade(PALE,.69)
			ln(tx,345 if lit else 387,tx,528,fade(DEEP,.66),5)
			ln(tx,345 if lit else 387,tx,528,c,2.)
			dia(tx,535,6 if lit else 4,c)
		if active:
			var high=pull>=AMPLITUDE-13.
			var glow=SUN if high else PAPER
			rect(746,282,173,50,fade(DEEP,.87))
			center("松开" if high else "右止点",746,315,173,22,glow,"heading")
			dia(EQUIL+AMPLITUDE,340,5,glow)
			for i in range(3):
				var p=.53+.4*sin(flicker*4.-i) if g.cfg.motion else .85
				arrow(703+i*28,390,fade(DEEP,.85),1.12)
				arrow(703+i*28,388,fade(glow,p),1.12)
	gradient(x-251,517,502,11,fade(DEEP,.82),fade(DEEP,.0))
	image_part("magbed",Rect2(5,277,2161,196),Rect2(x-284,471,568,52))
	if active and hit("rail:launch",x-258,459,516,78,not explain):
		corner(x-55,486,110,33,PAPER,10,2.)
	if active:
		ln(x,513,x,542,SUN if pull>=197 else PAPER,2.)
		dia(x,546,6,SUN if pull>=197 else PAPER)
	if n==3:
		var near=grabbed=="rail:dock" and Rect2(334,288,576,238).has_point(cursor)
		for sx in [-1,1]:
			var q=EQUIL+182.*sx
			if not busy():corner(q-33,449,66,45,MINT if near else PAPER,12,2)
		if not busy() and not near:
			ln(550,402,695,402,fade(DEEP,.7),30)
			center("两轮落槽",547,409,151,19,PAPER,"bold")
	if n<4:
		var v=WELL
		var width=238.
		if grabbed=="rail:dock":
			v=cursor+Vector2(0.,30.)
			width=clampf(238.+(WELL.x-cursor.x)*.36,238.,520.)
		elif set_down>=0.:
			var a=step_load(set_down/.54)
			v=WELL.lerp(ORIGIN,a)-Vector2(0.,155.*sin(a*PI))
			width=lerpf(238.,520.,a)
		else:
			var hot=hit("rail:dock",1281,371,294,145,n==3 and not explain)
			if n==3:corner(1292,395,274,118,MINT if hot else SUN,18,2.)
			center("空轮架",1288,356,281,24,PAPER,"heading")
			center("拖入轮槽" if n==3 else "待装",1288,383,281,17,SUN if n==3 else PALE)
		chassis(v.x,v.y,width)
	else:
		chassis(x,489.,520.)
		center("轮架已锁定",1276,390,310,22,accent,"heading")
		center("无载荷",1276,433,310,19,PAPER)
	if n in [2,5,6]:
		pill("rail:replay","复演中" if run>=0. else "重放这一趟",1296,246,255,51,false,not busy() and not explain,19)

func graph_y(loaded,t):
	return 670.-wave(loaded,t)*62.

func trace(loaded,end,c,width):
	var points=PackedVector2Array()
	var steps=ceili(end*110.)
	if steps==0:return
	for j in range(steps+1):
		var t=minf(j/110.,end)
		points.append(Vector2(START+t*SCALE,graph_y(loaded,t)))
	g.draw_polyline(points,c,width,true)
	disc(points[-1].x,points[-1].y,4.,c)

func draw_trace(b):
	var n=int(b.step)
	var is_mark=n in [2,5] and not busy()
	var loaded=n>=4
	var r=b.rail
	var end=minf(DURATION,run) if run>=0 else DURATION
	var c=SUN if loaded else MINT
	ln(START,670,START+DURATION*SCALE,670,fade(PALE,.6),1.5)
	txt("右",68,618,19,PALE,"bold")
	txt("左",68,731,19,PALE,"bold")
	for i in range(25):
		var tx=START+i*SCALE*.1
		var major=i%2==0
		if major:
			ln(tx,592,tx,744,fade(PALE,.13))
			center("%.1f"%(i*.1),tx-32,772,64,17,PALE,"mono")
		ln(tx,744,tx,739 if not major else 731,fade(PALE,.76))
	txt("秒",1175,772,18,PALE,"bold")
	if n>=2 or (n==1 and run>=0):trace(false,DURATION if loaded else end,fade(MINT,.58 if loaded else 1.),2.1 if loaded else 3.4)
	if n>=5 or (n==4 and run>=0):trace(true,end,SUN,3.4)
	if run<0 and n in [1,4]:
		disc(START,608,6.,c)
		if n==1:center("拉动滑台，松手后在这里留下往返曲线。",248,647,749,20,PALE,"bold")
	if is_mark:
		dia(START,608,7,c)
		txt("起点",117,592,16,c,"bold")
		# Full plot accepts a freely dragged cursor. Same targets have non-overlapping
		# keyboard hotspots for the extrema and can be selected without a mouse.
		hit("rail:curve",START-16,588,DURATION*SCALE+35,189,not explain)
		for j in range(1,5 if loaded else 7):
			var t=period(loaded)*.5*j
			var x=START+t*SCALE
			var y=graph_y(loaded,t)
			var key="rail:time:"+str(roundi(t*100.))
			var over_=hit(key,x-33,y-29,66,58,not explain)
			if over_ or g.hint_depth>1 or g.keyboard:
				circle(x,y,12.,PAPER if over_ else c,1.7)
				disc(x,y,4.,PAPER)
		if mark>=0.:
			var x=START+mark*SCALE
			var col=PAPER if grabbed!="" else RED
			ln(x,592,x,744,col,2.)
			dia(x,graph_y(loaded,mark),7.,col)
			rect(x-51,563,102,32,fade(DEEP,.91))
			center("%.2f s"%mark,x-49,585,98,17,col,"mono")
	for j in range(r.periods.size()):
		var s=r.periods[j]*.01
		var col=MINT if j==0 else SUN
		var tx=START+s*SCALE
		var ty=graph_y(j==1,s)
		ln(tx,ty,tx,744,col,1.5)
		dia(tx,ty,7,col)
		if n==6:
			rect(tx-46,568,92,30,fade(DEEP,.85))
			center("%.2f s"%s,tx-45,590,90,17,col,"mono")
	for j in range(2):
		var x=1240.
		var y=610.+j*46.
		var done=r.periods.size()>j
		var col=MINT if j==0 else SUN
		rect(x,y-12,21,3,col)
		txt(["空台","带架"][j],x+34,y,19,PALE,"bold")
		right("%.2f s"%(r.periods[j]*.01) if done else "—",x+94,y+1,188,21,col,"mono")
	if n==6:
		txt("差量",1240,710,19,PALE,"bold")
		right("%.1f kg"%total_cs(r),1345,712,177,29,SUN,"mono")
		pill("rail:restart","卸架重测",1240,733,282,47,false,not busy() and not explain,18)
	elif is_mark:right("点波峰，或拖动光标",1195,725,327,20,c,"bold")
	elif run>=0:right("%.2f s"%minf(DURATION,run),1250,736,272,30,c,"mono")
	else:right("检定页    /    日戳随附",1204,722,318,18,PALE)

func draw_explainer():
	rect(0,147,W,636,fade(DEEP,.96))
	txt("为什么不用当地的重力读数？",128,262,37,PAPER,"heading")
	para("同一件货物，在不同重力的泊位压在台面上的力不同。这里让它沿轨道横向往返。用同一台滑台、同样的回弹，重的那一趟会更慢。",133,333,662,24,41,PALE,"ui",4)
	para("把右端当作起点。先去左端，再回右端，才算一次。阻尼使每次的摆幅变短，找同一侧的峰就够了。",133,523,649,23,40,PALE,"ui",4)
	ln(847,238,847,628,LINE)
	txt("检定页    /    本轨换算",924,274,25,MINT,"heading")
	txt("质量 ＝ 10 × 往返秒数²",922,356,30,SUN,"heading")
	para("本轨维持相同的阻尼比。检定系数为 10 千克／秒²，只适用于这条轨。两次质量相减，就得到空轮架的质量。",925,422,526,22,37,PALE,"ui",5)
	if g.s.bag.step==6:
		txt("14.4 − 6.4 ＝ 8.0 kg",922,623,29,MINT,"bold")
	pill("rail:why","返回检定",1171,681,286,61,true)


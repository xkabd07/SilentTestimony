extends "res://world/assay_shared.gd"
# The same three cartridges come out of the room and dock in the writing surface.
# The apparatus never decides truth, it only exposes the authenticated readings.
const CARRIERS=["cut","clock","med"]
const SLOTNAME=["设备内的先后","三处焦缩的形态","有效采样的末端"]
const JOBS=[1,0,2]
const STAGES=[
	["保护动作在前","第五次提交在前","三次出单同时触发"],
	["跟同型样本比对","按三起事件登记","由出单机复原形态"],
	["以打印钟点定时","凭焦痕确认死亡","回查法医采样"]]
const WHY=[
	["日志按追加顺序记录。再看第五次写入的提交标记。","","P-7 的三张出单引用同一来源，没有三个独立触发点。"],
	["","这是三处接触位。要数事件，先拿切面层数和设备记录来。","P-7 汇总记录，没有原垫切面的厚度和弧口。"],
	["出单页没有把采样停止和对时误差分开。","垫面只能给接触方式提供旁证。",""]]
const EDGES=[700,20,200]
const SLOTS=[Vector2(280.,368.),Vector2(589.,368.),Vector2(896.,368.)]
const RESTS=[Vector2(241.,617.),Vector2(888.,614.),Vector2(563.,610.)]
const CUT_TITLE=["垫片匣","设备原页","采样附件"]
const ENDS=["出厂参照","一月封存","十月回执"]
const MODES=["连成一段","只认两端","标出经手人"]
const RAIL=[Vector2(329.,394.),Vector2(845.,394.)]
const FIELD_NOTE=[
	"取回的是封在原夹匣内的切面。三道痕迹可以同时落在一层上。比宽度要看同型样本，排先后需另找记录。",
	"第五写入与保护动作引用同一事务号。向下追加的两个记项有先后，出单钟点未必分得开。",
	"本地记录有末段停采和保护干扰。对时误差保留，不换算出人的死亡秒值。"]
var held=""
var source=Vector2.ZERO
var cursor=Vector2.ZERO
var dist=.0
var age=.0
var last_id=""
var timer=.0
var prior_n=0
var moved=false

func active():
	var s=g.s
	return s.get("mode","")=="device" and s.get("chapter","")=="008" and g.flow.active().get("id","")=="merge"

func reset():
	held=""
	last_id=""
	timer=.0
	age=.0
	dist=.0
	moved=false

func start():
	reset()
	var t=g.s.temp
	t.reader={"v":1,"seats":[-1,-1,-1],"selected":-1,"review":-1,"used":[false,false],"hot":-1,"info":false,"read":-1}
	if int(t.stage)==1:t.reader.seats=JOBS.duplicate()

func valid(s,b):
	if s.mode!="device" or b.get("id","")!="merge":return true
	var t=s.temp
	if t.get("stage") not in [0,1] or not t.get("v") is Array or t.v.size()!=3:return false
	if int(t.stage)==0:
		for n in t.v:
			if n not in [-1,0,1,2]:return false
	elif t.v[0] not in EDGES or t.v[1] not in EDGES or t.v[2] not in [-1,0,1,2]:return false
	if not t.has("reader"):return true
	var a=t.reader
	if not a is Dictionary or a.get("v")!=1 or not a.get("seats") is Array or a.seats.size()!=3:return false
	if not a.get("used") is Array or a.used.size()!=2 or typeof(a.get("info"))!=TYPE_BOOL:return false
	if a.get("read",-99) not in [-1,0,1,2,3,4] or a.get("selected",-99) not in [-1,0,1,2] or a.get("hot",-99) not in [-1,0,1] or a.get("review",-99) not in [-1,0,1,2]:return false
	for k in a.used:
		if typeof(k)!=TYPE_BOOL:return false
	for k in 3:
		if a.seats[k]!=-1 and a.seats[k]!=JOBS[k]:return false
	if int(t.stage)==1 and (a.seats!=JOBS or a.review!=-1 or a.selected!=-1):return false
	if a.review!=-1 and a.seats[a.review]<0:return false
	return a.selected<0 or a.selected not in a.seats

func recover():
	reset()
	if not active():return
	var t=g.s.temp
	if not t.has("reader"):
		start()
		if int(t.stage)==0:
			for i in 3:
				if t.v[i]!=-1:t.reader.seats[i]=JOBS[i]
		# Legacy values survive, both originals must still be exposed.

func advance(dt):
	age+=dt
	timer=maxf(.0,timer-dt)
	if held!="" and g.down=="":held="";dist=.0;moved=false

func progress(id):
	if id==held:return dist
	if last_id==id and timer>0:return smoothstep(.0,1.,1.-timer/.39)
	return 1.

func press(id,p):
	if id.get_slice(":",0) not in ["src","pull","drum"]:return
	held=id
	source=p
	cursor=p
	moved=false
	dist=.0
	var i=int(id.get_slice(":",1))
	if id.begins_with("drum:"):prior_n=EDGES.find(g.s.temp.v[i])

func move(id,p):
	if held=="" or id!=held:return
	cursor=p
	if source.distance_to(p)>7.:moved=true
	if id.begins_with("pull:"):
		var old=dist
		dist=clampf((p.y-source.y)/91.,.0,1.)
		if floori(old*4.)!=floori(dist*4.):g.sound.fx("tick",.19,1.+dist*.2)
	elif id.begins_with("drum:"):
		var ix=int(id.get_slice(":",1))
		shift(ix,posmod(prior_n+roundi((source.y-p.y)/51.),3))

func release(id,dest,p):
	if id==held:move(id,p)
	var was=moved
	var n=int(id.get_slice(":",1))
	held=""
	moved=false
	if was and id.begins_with("src:"):
		var found=-1
		for j in 3:
			if p.distance_to(SLOTS[j])<112.:found=j
		if found>=0:seat(n,found)
		else:remarks("沿着上沿找空读座。原件放回底托，等你再拿。")
	elif was and id.begins_with("pull:"):
		if dist>.83 and absf(p.x-source.x)<91.:
			click(id)
			timer=.0
		else:remarks("折页没拉到止点。朝下拖动铜舌，直到签收栏露出。")
	elif was and id.begins_with("drum:"):
		g.s.temp.memo=""
		g.s.temp.reader.hot=n
	elif id==dest:click(id)
	dist=.0
	g.checkpoint()

func remarks(msg):
	g.s.temp.memo=msg
	g.s.temp.valid=false
	g.sound.fx("paper",.45)
	g.checkpoint()

func miss(msg):
	g.cases.miss(msg)
	g.device.pulse=.65

func choose(idx):
	var t=g.s.temp
	var a=t.reader
	a.review=idx
	a.selected=-1
	a.read=JOBS[idx]
	a.info=false
	g.reset_focus()
	g.sound.fx("focus",.56)
	g.checkpoint()

func seat(thing,dock):
	var t=g.s.temp
	var a=t.reader
	if int(t.stage)!=0 or thing<0 or thing>2 or dock<0 or dock>2:return
	t.memo=""
	a.info=false
	a.read=thing
	a.selected=-1
	if a.seats[dock]>=0:
		remarks("这里已经放了"+CUT_TITLE[a.seats[dock]]+"。点它可以复看当时的判断。")
		return
	if thing in a.seats:return
	if JOBS[dock]!=thing:
		miss(["看得见切面的形状。从这里读不出时序和动作先后。","这一页只记设备内部记项。不能代替现场取样和医学记录。","这是采样记录。设备内部发生过什么，要找它自己的封存日志。"][thing])
		return
	a.seats[dock]=thing
	g.sound.fx("feeclip",.7)
	choose(dock)

func shift(i,index):
	var t=g.s.temp
	if not t.reader.used[i]:return
	if t.v[i]!=EDGES[index]:
		t.v[i]=EDGES[index]
		t.reader.hot=i
		t.memo=""
		g.sound.fx("wheel",.62,.96+.063*index)
		g.checkpoint()

func ready():
	var t=g.s.temp
	var a=t.reader
	if t.stage==0:return a.seats==JOBS and -1 not in t.v and a.review<0
	return a.used==[true,true] and t.v[2]>=0

func click(id):
	var t=g.s.temp
	var a=t.reader
	var key=id.get_slice(":",0)
	var i=int(id.get_slice(":",1))
	var n=int(id.get_slice(":",2))
	t.memo=""
	if id=="devnext":
		if not ready():
			remarks("还有一件原件没核。先查齐再签。")
			return
		g.device.commit()
		return
	if id=="devclear":
		t.v=g.device.INIT["merge"][t.stage].duplicate()
		start()
		g.reset_focus()
		g.sound.fx("paper",.5)
		g.checkpoint()
		return
	match key:
		"helpread":
			a.info=not a.info
			g.sound.fx("paper",.55)
		"ev":
			if i<0 or i>=5:return
			a.info=false
			a.read=i
			g.sound.fx("ink",.57)
		"src":
			if t.stage!=0 or i not in [0,1,2] or i in a.seats:return
			a.selected=i if a.selected!=i else -1
			a.read=i
			a.info=false
			g.sound.fx("paper",.58)
		"dock":
			if t.stage!=0 or i not in [0,1,2]:return
			if a.selected>=0:seat(a.selected,i)
			elif a.seats[i]>=0:choose(i)
			else:remarks("先在底托拿一份原件，再碰读座。")
		"leave":
			a.review=-1
			g.reset_focus()
		"param":
			if n not in [0,1,2]:return
			if t.stage==0:
				if i!=a.review or i not in [0,1,2] or a.seats[i]<0:return
				t.v[i]=n
				a.review=-1
				a.read=-1
				g.sound.fx("ink",.7)
			elif i==2 and a.used==[true,true]:
				t.v[2]=n
				g.sound.fx("pencil",.6)
			g.reset_focus()
		"pull":
			if t.stage!=1 or i not in [0,1] or a.used[i]:return
			a.used[i]=true
			a.hot=i
			a.info=false
			a.read=3+i
			last_id=id
			timer=.39 if g.cfg.motion else .0
			g.sound.fx("leafup",.7)
			g.reset_focus()
		"drum":
			if t.stage!=1 or i not in [0,1] or not a.used[i]:return
			a.read=3+i
			a.info=false
			shift(i,(EDGES.find(t.v[i])+1)%3)
	g.checkpoint()

func note_wrong(t,i):
	if t.stage==0:
		if t.v[i]<0:return "还有一份没有留下意见。点已入座的原件，重读结论。"
		t.reader.review=i
		t.reader.read=JOBS[i]
		t.reader.info=false
		g.reset_focus()
		return WHY[i][t.v[i]]
	if i==2:return "这两页没有连续的更改记录，也没有实际经手人的签名。看两个日期中间。"
	t.reader.hot=i
	t.reader.read=3+i
	t.reader.info=false
	return ("一月读数和出厂值不同。再对照封存片被折页遮过的那一行。" if i==0 else "十月需按第五次真正引用的配置回执填值。出厂值不能代替它。")

func draw(b):
	var t=g.s.temp
	var a=t.reader
	env("seaframe")
	gradient(1106,109,93,688,fade(DEEP,.0),fade(DEEP,.87),true)
	rect(1199,109,401,688,fade(DEEP,.87))
	gradient(1106,76,494,33,fade(DEEP,.0),fade(DEEP,.82))
	gradient(1106,797,494,62,fade(DEEP,.82),fade(DEEP,.0))
	gradient(0,766,1140,118,fade(DEEP,.34),fade(DEEP,.91))
	edge(91,94,576,63,20,fade(BACK,.91),fade(OPAL,.44))
	txt("同次核验",115,134,24,LIT,"heading")
	txt(["给三份原件各找一个读座","核实两份留档的实际容差"][t.stage],258,132,20,PAPER,"bold")
	right("0%d / 02"%(t.stage+1),548,131,96,16,SUN,"mono")
	if int(t.stage)==0:
		if a.review>=0:readout(t,a.review)
		else:sockets(t,a)
	else:duplex(t,a)
	margin(b,t,a)
	var note=""
	if int(t.stage)==0:
		note="拖原件到读座，或点选后再点读座。点已入座的原件可复查。"
		if a.review>=0:note="读原件，在附页签下判断。合上后仍可再打开。"
		elif a.selected>=0:note="拿着"+CUT_TITLE[a.selected]+"。它能回答上沿哪一个问题？"
		elif ready():note="三份意见已填好。复核之前仍可重读或修订。"
	elif not (false in a.used):note="上下滑动或点按转筒抄入容差，选两份记录共同支持的意见。"
	else:note="下拉两片铜舌，展开两份档案，读清各自的取值。"
	if t.memo!="":note=t.memo
	para(note,89,824,836,20,31,RED if t.memo!="" else PAPER,"bold",2)
	pill("devclear","重置本页",975,802,193,60)
	pill("devnext","送交复核    ›" if t.stage==0 else "封存附页    ›",1194,802,321,60,true,ready(),22)

func margin(b,t,a):
	var x=1174.
	var w=349.
	txt("查阅原件",x,166,24,LIT,"heading")
	right("检验室    /    留底",x+151,165,w-151,16,SUN,"bold")
	for n in 5:
		var y=190.+n*51.
		var e=g.s.ev[b.keys[n]]
		var h=hit("ev:"+str(n),x-6,y,w+12,49)
		var active_=a.read==n and not a.info
		var hue=MINT if h or active_ else PALE
		if h or active_:gradient(x-7,y,352,48,fade(MINT,.176),fade(MINT,.0),true)
		if n<3:token(PORTS[CARRIERS[n]],Vector2(x+23.,y+24.),43.)
		else:
			edge(x+6.,y+7.,34.,32.,6.,VELLUM,BRONZE)
			center("Ⅳ" if n==3 else "Ⅴ",x+6,y+30,34.,14,SEA,"bold")
		fit(e.name,x+62.,y+32.,w-73.,19,hue,"bold")
		if active_:dia(x+w-5.,y+24.,5.,MINT)
	ln(x,461,x+w,461,fade(SHIFT,.61))
	var title_="异源互证"
	var desc="先分清你要查的事。机内发生了什么，接触面留下什么，采样又能看到哪里？再分别签上意见。"
	if a.info:
		if t.stage==0:
			title_="时钟相同，是否同一件事？"
			desc="印在三张纸上的钟点可能来自同一台出单机。同一事务指设备把几次相连的操作记在同一笔记录里。先查标号，再查追加的顺序。"
		else:
			title_="什么是容差？"
			desc="容差划定核验时允许的偏差。值越小，能通过的范围越窄。出厂值只是初始设定。快照记录取样一刻的设置，不能替代全程日志。"
	elif a.read>=0:
		var e=g.s.ev[b.keys[a.read]]
		title_=e.source
		desc=e.note
		if a.read>=3 and a.used[a.read-3]:desc="展开联的容差栏写着 0.020。"+desc
	elif int(t.stage)==1:
		title_="出厂时      0.700"
		desc="同版本的出厂判据用作参照。左边是保管人收到的历史版本，右边是终端实际调用后签发的回执。留心两份文件各自的日期。"
	fit(title_,x,509,w,20,SUN,"bold")
	para(desc,x,555,w,19,30,OPAL,"ui",6)
	if hit("helpread",x,717,w,56) or a.info:ln(x,769,x+w,769,MINT,2.)
	dia(x+12.,743.,6.,SUN,a.info)
	txt("收起注解" if a.info else ("事务号与时间" if t.stage==0 else "容差与快照"),x+34.,751.,20,MINT,"bold")

func carrier_at(i,p,span,rot=.0):
	token(PORTS[CARRIERS[i]],p,span,rot)
	if i==0:three_marks(p,span/845.)

func sockets(t,a):
	for i in 3:
		var p=SLOTS[i]
		var docked=a.seats[i]!=-1
		var h=hit("dock:"+str(i),p.x-125.,p.y-108.,250.,220.)
		if held.begins_with("src:"):h=cursor.distance_to(p)<112.
		var hue=MINT if h or docked else SUN if a.selected>=0 else OPAL
		center(SLOTNAME[i],p.x-126.,p.y-94.,252.,21,hue,"bold")
		disc(p.x,p.y,79.,fade(SHIFT,.17 if h else .054))
		for j in 3:
			var angle=j*TAU/3.-PI*.5
			g.draw_arc(p,78.,angle+.116,angle+1.97,35,fade(hue,.91),2.4,true)
			var q=p+Vector2.from_angle(angle)*78.
			peg(q.x,q.y,4.7)
			g.draw_arc(p,69.,angle+.46,angle+1.64,22,fade(hue,.36),1.6,true)
		if docked:
			carrier_at(a.seats[i],p,174. if i==1 else 143.)
		else:
			center(["Ⅰ","Ⅱ","Ⅲ"][i],p.x-36.,p.y+11.,72.,28,fade(hue,.77),"heading")
		var line=STAGES[i][t.v[i]] if t.v[i]!=-1 else ("未签" if docked else "")
		center(line,p.x-125.,p.y+114.,250.,18,hue,"bold")
	ln(154.,516.,1019.,516.,fade(OPAL,.38),1.3)
	for i in 3:
		var p=RESTS[i]
		var span=[271.,166.,154.][i]
		var within=i in a.seats
		var id="src:"+str(i)
		var selected=a.selected==i
		var w=278. if not i else 205.
		var h=hit(id,p.x-.5*w,p.y-81.,w,190.,not within)
		var c=MINT if h or selected else CHALK
		if within or (held==id and moved):
			ln(p.x-63.,p.y,p.x+63.,p.y,fade(OPAL,.36),1.8)
			dia(p.x,p.y,6.,LIT)
			continue
		var lift=11. if selected else 5. if h and g.cfg.motion else .0
		if selected or h:corner(p.x-w*.5,p.y-81.,w,166.,MINT,16.)
		carrier_at(i,p-Vector2(.0,lift),span)
		center(CUT_TITLE[i],p.x-113.,728.,226.,18,c,"bold")
	if held.begins_with("src:") and moved:
		var n=int(held.get_slice(":",1))
		if g.cfg.help:g.draw_dashed_line(RESTS[n],cursor,fade(MINT,.76),1.5,9.)
		carrier_at(n,cursor,202. if not n else 151.)

func readout(t,i):
	var p=Vector2(287.,393.)
	var q=JOBS[i]
	center(CUT_TITLE[q],162,284,254,25,LIT,"heading")
	carrier_at(q,p,281. if i==1 else 183.)
	match i:
		0:
			for k in 2:
				var y=310.+k*88.
				shim(446.,y,548.,73.,VELLUM if not k else Color("cae5e0"))
				for j in [23.,39.,74.,96.]:
					edge(448.+j,y+64. if not k else y-12.,10.,24.,3.,COPPER if not k else DARK_BLUE,NIB)
				center("同一笔",451.,y+46.,129.,19,SEA,"bold")
				txt(["第五次写入   /   已提交","设备保护      /   已进入"][k],600.,y+47.,22,NIB,"bold")
				txt(["先","后"][k],938.,y+46.,21,VERMILION,"bold")
			txt("设备日志     ·     追加顺序",448.,280.,20,CHALK,"bold")
		1:
			txt("现场宽度    /    同型对照      ·      毫米",451.,282.,20,CHALK,"bold")
			shim(440.,304.,562.,179.,VELLUM)
			for k in 3:
				var x=542.+172.*k
				var r=SITE[k]*10.
				g.draw_arc(Vector2(x,346.),r,.29,2.87,32,Color("4d283a"),7.,true)
				g.draw_arc(Vector2(x,347.),r+6.,.29,2.87,32,COPPER,2.4,true)
				center("%.1f / %.1f"%[SITE[k],REF[k]],x-91.,438.,182.,21,NIB,"mono")
			center("切面检出一层相连碳化",463.,513.,501.,17,LIT,"bold")
		2:
			txt("采样记录    /    对时误差",447.,281.,20,CHALK,"bold")
			ln(458.,353.,1002.,353.,OPAL,1.4)
			ln(458.,441.,1002.,441.,OPAL,1.4)
			rect(749.,321.,191.,141.,fade(SUN,.18))
			for n in 17:
				var x=467.+32.*n
				if n<12:disc(x,353.+9.*sin(n*1.21),6.,MINT)
				else:circle(x,353.,6.,OPAL,1.8)
			for sign_ in [-1.,1.]:
				ln(843.+94.*sign_,424.,843.+94.*sign_,456.,MINT,2.7)
			center("末段停采",465.,404.,191.,18,MINT,"bold")
			center("误差带",740.,497.,199.,18,SUN,"bold")
	ln(165.,536.,1021.,536.,fade(SHIFT,.6))
	txt(["哪一项先发生？","用什么查证垫片形态？","怎样判断采样何时停止？"][i],168.,585.,23,PAPER,"heading")
	if hit("leave",826.,545.,194.,55.):ln(826.,599.,1020.,599.,MINT,1.8)
	right("合上原件    ↙",817.,582.,187.,18,MINT,"bold")
	for n in 3:endorse(i,n,STAGES[i][n],265.+310.*n,666.,t.v[i]==n)

func endorse(i,n,label,x,y,on):
	var h=hit("param:%d:%d"%[i,n],x-139.,y-44.,278.,91.)
	var c=MINT if on or h else PALE
	ln(x-98.,y+26.,x+102.,y+26.,c,2.3 if h or on else 1.1)
	if h or on:
		var k=Vector2(x-115.,y+3.)
		optic_mark(k,13.,c,on)
	else:circle(x-115.,y+3.,8.,c,1.5)
	center(label,x-98.,y+9.,206.,20,c,"bold")


func duplex(t,a):
	var opened=a.used==[true,true]
	# The aperture leaves a physical gap between records. A player may pencil
	# in one of three hypotheses across it, but cannot write into the originals.
	for i in 2:
		var p=RAIL[i]
		var id="pull:"+str(i)
		var amount=progress(id) if a.used[i] or held==id else .0
		var x=p.x-175.
		var y=371.+91.*amount
		var hot=a.hot==i
		center("第四次    ·    时间封存" if i==0 else "第五次    ·    终端回执",x-2.,264.,355.,21,MINT if hot else CHALK,"bold")
		# Separate coating on the moving carbon, and polarising blind on top.
		shim(x+13.,y-61.,325.,83.,Color("ebdabc"))
		if amount>.36:
			txt("实际容差",x+38.,y-11.,20,INK2,"bold")
			txt("0.020",x+190.,y-8.,28,SEA,"mono")
		edge(x+81.,y+6.,188.,35.,10,COPPER,EDGE)
		ln(x+93.,y+13.,x+250.,y+13.,CHALK,1.9)
		for j in 7:ln(x+137.+12.*j,y+23.,x+138.+12.*j,y+32.,UMBER,2.)
		shim(x,285.,350.,103.,VELLUM)
		txt(["11842.01.09","11842.10.06"][i],x+27.,332.,23,NIB,"mono")
		txt(["接收证明在档","引用事务在档"][i],x+29.,369.,18,INK2,"bold")
		stamp_oval(Vector2(x+287.,337.),"存" if i==0 else "收")
		if not a.used[i]:
			if hit(id,x+68.,366.,212.,69.) or g.cfg.help:
				corner(x+74.,y+8.,202.,42.,MINT,10.)
				if amount<.45:sweep_arrow(Vector2(x+178.,415.),Vector2(x+178.,496.))
		if a.used[i] and amount>.995:
			revolve(t,i,p.x,549.)
		elif not a.used[i]:
			center("下拉铜舌",x+4.,548.,343.,19,OPAL)
	var left=Vector2(525.,336.)
	var right_=Vector2(651.,336.)
	for i in 2:
		var p=[left,right_][i]
		var c=MINT if a.used[i] else PALE
		circle(p.x,p.y,9.,c,2.)
		if a.used[i]:disc(p.x,p.y,5.,c)
	if opened and t.v[2]==0:ln(536.,336.,640.,336.,SUN,3.)
	else:
		g.draw_dashed_line(left+Vector2(13.,.0),right_-Vector2(13.,.0),fade(PALE,.86),1.6,8.)
		center("？" if not opened or t.v[2]!=2 else "经手？",539.,382.,97.,19,SUN,"bold")
	center("近九个月",519.,308.,139.,18,OPAL,"bold")
	if not opened:
		center("同版出厂参照      0.700      /      只读",191.,684.,806.,20,OPAL,"bold")
		return
	ln(162.,602.,1021.,602.,fade(SHIFT,.69),1.6)
	center("如何在卷内标记这一段？",184.,643.,807.,20,PAPER,"bold")
	for n in 3:endorse(2,n,MODES[n],265.+310.*n,697.,t.v[2]==n)

func revolve(t,i,x,y):
	var id="drum:"+str(i)
	var h=hit(id,x-178.,y-42.,356.,87.)
	var v=EDGES.find(t.v[i])
	var active_=h or held==id
	var rim=MINT if active_ else OPAL
	edge(x-173.,y-33.,346.,66.,23,END_BLUE,rim)
	edge(x-103.,y-32.,206.,63.,17,DARK_BLUE,rim)
	var remain=.0
	if held==id and moved and g.cfg.motion:
		var shift_=(source.y-cursor.y)/51.
		remain=-(shift_-roundf(shift_))*23.
	for n in [-1,1]:
		var cx=x+n*136.
		for j in range(-2,3):
			var dy=clampf(j*10.+fposmod(remain,10.)-4.,-26.,26.)
			var length=18.4*(1.-dy*dy*.0006)
			ln(cx-length,y+dy,cx+length,y+dy,fade(SHIFT,.9),2.1)
	center("0.%03d"%EDGES[v],x-98.,y+9.+remain,196.,26,LIT if active_ else PAPER,"mono")
	for n in [-1.,1.]:
		var dy=y+n*23.
		path([Vector2(x-8.,dy-n*4.),Vector2(x,dy),Vector2(x+8.,dy-n*4.)],SUN,1.9)


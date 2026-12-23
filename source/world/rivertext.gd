extends "res://world/worktop.gd"
# These are editorial encodings for the comparison rig, not sound samples
# or a claim that two inhabitants share timing, voices or memories.
const REEDS=[558.,631.,714.,798.,883.,968.,1039.]
const WORDS=[1,3,2,5,4,2,7]
const ROUTE=[4,2,1,3,2,6,5]
const CELL=["cell0","cell1","cell2","cell3","cell4","cell5","cell6"]
const ANCHORS=["before","under","after"]
const TARGET=["travel","preface"]
const HELP=["个人行程","建国段"]
const COOL=Color("9dfbd9")
const SHADE=Color("243353")
const REDDISH=Color("a33a43")
const NAMEPLATE=Color("ffe0b7")
const PINE=Color("246861")
const PANELS=["outer","huai","hold"]
const RATE=.192
var playhead=-1.
var play_row=0
var key_index=-1
var bars=[]
var lit=-1
var decay=.0

func begin():
	return init_state({"side":0,"anchor":2,"checked":false,"stage":0,"stamp":0,"hit":-1,"bound":false})
func done(v):return v.bound
func stamp(v):return str(int(v.stage))+"_"+v.last
func receipt(_v):return "教材序与建国段的词序对上。转写栏指回教材。两地条约共引附录四-31，货槽的皋兰签也指向该索引，另核物理靠泊。"
func hint(v,deep):
	if v.bound:return "保留实物记录。"
	if v.stage==0:
		if not v.side:return "下方是旅程。拖动铜杆换到「建国段」，再把纸的首孔对齐。" if deep else "先看两排词序。用右侧拨杆切换口述段落。词序能触读，也能点听。"
		if v.anchor!=1:return "沿横槽移动下条纸带，让两枚红色起读孔对齐。可点中间的刻槽。"
		return "扳下对读扣。七根管的高低表示词序，不代表原声。"
	if v.stage==1:return "两排相合还不能判断谁抄谁。掀开右端的转写签。"
	if v.stage==2:return "保留个人行程上的差异，只判断读册序和建国段的关系。"
	if v.stamp!=7:return "按下折页的圆钮，分别露出两地母本号和航班标签索引。"
	return "三处都指向哪种材料？"
func offset(a):return 76.*(a-1.)
func bank(u):return WORDS if u else ROUTE
func phase_x(i):return 352.+88.*i
func trigger(i):
	lit=i
	decay=.33
	g.sound.fx("ivorychime",.33,pow(2.,([.0,3.,5.,8.,10.,12.,15.][i-1]-6.)/12.))
func pulse(dt):
	decay=maxf(.0,decay-dt)
	if playhead<.0:return
	playhead+=dt
	var index=floori(playhead/RATE)
	if index>=bars.size():
		playhead=-1.
		key_index=-1
	elif index!=key_index:
		key_index=index
		trigger(bars[index])
func sound_action(op,v):
	playhead=-1.
	key_index=-1
	decay=.0
	if op in CELL:
		key_index=CELL.find(op)
		var c=bank(v.side)[key_index]
		trigger(c)
	elif op in ["topRead","bassRead","bindreed"]:
		play_row=0 if op=="topRead" else 1
		bars=WORDS if op=="topRead" else bank(v.side)
		playhead=.0
	else:g.sound.fx(v.sound,.71)
func gesture(v,id,to,d,p):
	if id=="lower" or id in ANCHORS or id in CELL:
		var raw=d.x if id=="lower" or id in CELL else p.x-590.
		return ANCHORS[clampi((v.anchor if id=="lower" or id in CELL else 1)+roundi(raw/76.),0,2)]
	if id=="flap":return PANELS[clampi(roundi((p.x-253.)/299.),0,2)]
	if id=="lever" or id in TARGET:return "preface" if p.y>523. else "travel"
	if id=="peel":return id if d.x>22. or absf(d.y)>22. else ""
	if id in PANELS:return id
	return super.gesture(v,id,to,d,p)
func filter_click(v,id,p):
	if id=="lower":return ANCHORS[(v.anchor+1)%3]
	if id=="lever":return TARGET[1-v.side]
	if id=="flap":return PANELS[0 if v.stamp==0 else (v.hit+1)%3]
	return id
func react(v,op):
	if v.bound:return false
	if v.stage==0:
		if op in ["topRead","bassRead"]:
			v.hit=-1
			return set_msg(v,op,"把词组按序转成七个触感位置。音高帮助区分位置，只演示词序。","reed")
		if op in CELL:
			v.hit=CELL.find(op)
			return set_msg(v,op,"第 %d 处。读册在 %d 阶，口述在 %d 阶。"%[v.hit+1,WORDS[v.hit],bank(v.side)[v.hit]],"reed")
		if op in ANCHORS:
			v.anchor=ANCHORS.find(op)
			v.hit=-1
			return set_msg(v,op,"两条起读孔已重合，看看凸纹是否也对得上。" if v.anchor==1 else "纸带可以横移，红点标记起读位置。","tick")
		if op in TARGET:
			v.side=TARGET.find(op)
			v.hit=-1
			return set_msg(v,op,"移到建国段。读册里也有建国叙述。" if v.side==1 else "旅程是讲述者自己的经历，这一段的次序和序言不一样。","leafup")
		if op=="bindreed":
			if v.anchor!=1:return set_msg(v,op,"两个起读孔错开了一格。先对齐左端的红孔。","fault")
			if v.side==0:return set_msg(v,op,"旅程与序言对不上。留下这处差别，再去查建国段。","fault")
			v.stage=1
			return set_msg(v,op,"词序相同。要判断出处，还需要找转写人在纸带末尾留下的说明。","reedlock")
	if v.stage==1 and op=="peel":
		v.stage=2
		return set_msg(v,op,"操作者在转写栏注了来源。这里只有这一份明确标着读册序言，别替另外十九家填上。","paper")
	if v.stage==2 and op in ["travelcopy","intro","allcopy"]:
		if op=="travelcopy":return set_msg(v,op,"建国段的标注没有覆盖每一家的行程。","fault")
		if op=="allcopy":return set_msg(v,op,"只有一处见到来源标注。二十次转述不能直接算二十份独立证言。","fault")
		v.stage=3
		return set_msg(v,op,"保留各家行程，单列读册的影响。下一步，对两份条约和一处货签查出处。","stamp")
	if v.stage==3:
		if op in PANELS:
			var i=PANELS.find(op)
			v.stamp|=1<<i
			v.hit=i
			return set_msg(v,op,["外环条约。附录四-31。按本地接收生效。","槐安条约。母本编号相同，生效年月不同。","皋兰标签是附表索引。原档另留北辰旧航段的工务与公开货存。"][i],"paper")
		if v.stamp==7 and op in ["port","annex","void"]:
			if op=="port":return set_msg(v,op,"收到一份条约可以独立记时。那是文件抵达时间，航船在哪里停靠还缺一张实收。","fault")
			if op=="void":return set_msg(v,op,"航班档里另有北辰旧航段记录。当前没找到皋兰靠泊，不能一并抹去货运事实。","fault")
			v.bound=true
			return set_msg(v,op,"条约和标签都用附表索引。把不同机关的接收和一艘船的实际停靠分开。","stamp")
	return false
func lights():
	var h=0. if not g.cfg.motion else elapsed
	for j in 7:
		var x=REEDS[j]
		var z=decay/.33 if lit==j+1 else .0
		var y=[194.,156.,124.,80.,126.,157.,196.][j]
		var r=15.+12.*z
		disc(x,y,r,fade(COOL,.082+.23*z))
		if z>.0:
			dia(x,y,13.+8.*z,SNOW,false)
			ln(x-14.,249.,x+16.,249.,SNOW,3.2)
		var u=fposmod(h*.58+.3*j,1.)
		ln(x-16.,y+44.-u*64.,x-9.,y+39.-u*64.,fade(SNOW,.67*sin(u*PI)),1.6)
	for j in range(19):
		var q=fposmod(.147*h+.62*j,1.)
		var x=1166.+q*198.
		var y=163.+j%8*4.18
		ln(x,y,x+4.+j%3*4.,y,fade(SNOW,.58*sin(q*PI)),1.7)
func reel(v,row,xoff):
	var y=489.+row*111.
	var c=Color("e2eeec") if row else PULP
	var setlist=WORDS if not row else bank(v.side)
	var g0=Vector2(xoff,y)
	place(g0)
	shim(248.,-34.,704.,76.,c,true)
	var j0=Vector2(280.,.0)
	disc(j0.x,j0.y,11.,TINT)
	circle(j0.x,j0.y,10.,REDDISH,4.)
	dia(j0.x,j0.y,4.,PAPER)
	for j in 7:
		var x=phase_x(j)
		for i in 7:
			var a=Vector2(x-23.+i*7.,21.-i*6.)
			var hit1=i+1==setlist[j]
			if hit1:
				disc(a.x+1.,a.y+2.,7.,fade(BACK,.32))
				disc(a.x,a.y,6.7,PINE if row else TINT)
				disc(a.x-1.,a.y-2.,2.8,MINT if row else NAMEPLATE)
				if (playhead>=.0 and key_index==j and row==play_row) or (v.stage==0 and v.hit==j) or (row and clicked(CELL[j])):circle(a.x,a.y,12.,REDDISH,2.7)
			else:disc(a.x,a.y,1.34,fade(NAVY_S,.46))
		ln(x+44.,-23.,x+44.,31.,fade(TINT,.175),1.1)
		txt(str(j+1),x-33.,-10.,15,fade(TINT,.6),"mono")
		if v.stage==0 and row:area(CELL[j],Vector2(x+xoff,y),63.,53.)
	restore()
	center("读册序" if not row else HELP[v.side],68.,y+10.,105.,21,NAMEPLATE,"heading")
const NAVY_S=Color("1c203e")
func pulls(v):
	var xoff=offset(tween_to("anchor",v.anchor))
	if pressed=="lower":xoff=clampf(offset(v.anchor)+dragged.x,-76.,76.)
	if v.stage==0:area("lower",Vector2(599.+xoff,602.),704.,89.)
	reel(v,0,0.)
	reel(v,1,xoff)
	if v.stage==0:
		# A long brass grip at the foot of the strip is clear of the sound pins.
		var xx=590.+xoff
		edge(486,666,211,12,5,INK2,BRONZE)
		for j in 3:
			var x=514.+j*76.
			var q=area(ANCHORS[j],Vector2(x,670.),65.,56.)
			dia(x,671.,7.,LIT if q else SUN,false)
		edge(xx-24.,644.,48.,35.,5.,BRONZE,PARCH_C)
		for j in 4:ln(xx-12.+8.*j,650,xx-12.+8.*j,673.,EDGE,2.)
		route_tag("topRead","听读册",Vector2(294,678),146.)
		route_tag("bassRead","听口述",Vector2(853,678),146.)
		var f=tween_to("side",v.side)
		if pressed=="lever":f=clampf((from.y+dragged.y-479.)/102.,.0,1.)
		var y=479.+f*102.
		area("lever",Vector2(1227.,530.),81.,157.)
		edge(1215.,448.,22.,168.,10.,NAVY_S,BRONZE)
		peg(1226.,y,20.,BRONZE)
		for j in 2:
			over_text(TARGET[j],HELP[j],1278.,491.+j*102.,191.,v.side==j)
		route_tag("bindreed","压下对读扣",Vector2(1345,660),232.)
	elif v.stage==1:
		edge(912.,560.,113.,75.,11.,REDDISH,BRONZE)
		center("来源",908.,606.,116.,22,SNOW,"bold")
		var p=Vector2(1006.,602.)
		mark("peel",p,43.)
		center("词序重合",1174,490,327,24,NAMEPLATE,"heading")
		para("沿着下排右端的签头，把反折的部分掀开。",1197,552,278,21,33,SNOW,"ui",4)
	else:
		var k=progress() if v.last=="peel" else 1.
		place(Vector2(955.,600.),-.01)
		edge(-351.*k,-41.,353.*k+9.,84.,8.,PARCH_C,BRONZE)
		if k>.9:
			txt("转写来源  /  《河谱》序言",-316.,8.,22,REDDISH,"bold")
		restore()
		center("这一处能证明什么？",1180,465,338,22,NAMEPLATE,"heading")
		over_text("allcopy","二十份独立建国证言",1159,527,342)
		over_text("intro","这份建国段引自读册",1159,593,342)
		over_text("travelcopy","各家旅程全是转抄",1159,660,342)
const PARCH_C=Color("ffebc1")
func sheets(v):
	# Pulling a bound folio moves the three plates through a common slit.
	# Only the item under the tracing pin can be viewed in full.
	var selector=0 if v.stamp==0 else v.hit
	var axis=253.+299.*selector
	var pos=axis
	if v.last in PANELS and old.get("stage",0)==3:
		var previous=0 if old.get("stamp",0)==0 else old.get("hit",0)
		pos=lerpf(253.+299.*previous,axis,progress())
	if pressed=="flap":pos=clampf(from.x+dragged.x,234.,884.)
	var b=Vector2(0.,0.)
	if v.last in PANELS:b.x=102.*(1.-progress())
	var z=clampi(roundi((pos-253.)/299.),0,2)
	place(b)
	var tint1=[Color("bce4d6"),Color("fce2aa"),Color("d9c6e6")][z]
	if z!=2:
		# Each leaf really is a transparent panel cut from the same wall.
		edge(151.,460.,833.,164.,12.,fade(tint1,.94),BRONZE)
		edge(146.,453.,831.,162.,13.,fade(tint1,.91),PARCH_C)
		image_part("riveratlas20",Rect2(969.+108.*z,459.,170.,150.),Rect2(151.,461.,170.,146.))
		for i in range(3):
			var x=180.+i*41.
			peg(x,472.,6.)
		ln(351.,516.,934.,516.,fade(SHADE,.38),1.9)
		txt(["外环","槐安"][z]+"    /    条约附页",360.,495.,25,TINT,"heading")
		txt("以接收为生效起点",359.,553.,19,TINT,"bold")
		txt("生效年月    ·    各按本站",359.,589.,17,NAVY_S)
		light_strip(746.,461.,212.,140.)
	else:
		# The freight tag is lashed to the copied route, not the treaty.
		image_part("riveratlas20",Rect2(1422.,266.,413.,364.),Rect2(99.,443.,226.,195.))
		tie(Vector2(284.,513.),Vector2(388.,543.),BRONZE,-64.)
		shim(349.,457.,626.,159.,PARCH_C)
		peg(380.,539.,10.,BRONZE)
		txt("皋兰    /    货槽签",414.,503.,25,REDDISH,"heading")
		txt("编组记录另存北辰航段",414.,551.,19,NAVY_S)
		txt("未附本站对应靠泊单",414.,584.,18,NAVY_S)
	var read=v.stamp&(1<<z)
	edge(676.,486.,266.,97.,9.,NAVY_S,BRONZE)
	if read:
		center("母本号" if z!=2 else "标签指向",681.,518.,256.,18,MINT,"bold")
		center("附录四-31" if z!=2 else "行政附表索引",681.,559.,256.,24,PARCH_C,"serif")
	else:center("拉动铜扣调卷",681.,545.,256.,22,NAMEPLATE,"heading")
	restore()
	edge(148.,653.,810.,22.,8.,INK2,BRONZE)
	ln(161.,665.,942.,665.,NAVY_S,3.)
	area("flap",Vector2(pos,630.),110.,40.,not v.bound)
	edge(pos-50.,613.,100.,51.,7.,BRONZE,NAVY_S)
	for j in 5:ln(pos-30.+15.*j,622.,pos-30.+15.*j,645.,EDGE,2.)
	for i in 3:
		var x=253.+299.*i
		var seen=(v.stamp&(1<<i))!=0
		var hot=area(PANELS[i],Vector2(x,681.),210.,56.,not v.bound)
		edge(x-97.,654.,195.,47.,14.,PINE if seen else TINT,COOL if hot else BRONZE)
		optic_mark(Vector2(x-70.,677.),10.,COOL if seen else NAMEPLATE,seen)
		center(["外环附页","槐安附页","货槽标签"][i],x-51.,685.,133.,20,PAPER,"bold")
	if v.stamp!=7:
		center("核对三处出处",1179,473,308,22,NAMEPLATE,"heading")
		para("拉起两处条约附页和货签，看看它们把你引到哪里。",1187,535,303,21,33,SNOW,"ui",4)
	else:
		center("这些能合起来证明什么？",1171,469,324,21,NAMEPLATE,"heading")
		over_text("port","皋兰有实际靠泊",1155,525,343,false,not v.bound)
		over_text("annex","都用行政附表",1155,584,343,v.bound,not v.bound)
		over_text("void","没有真实货运",1155,647,343,false,not v.bound)
func draw_state(v):
	env("reednest20",.13)
	lights()
	gradient(61,163,433,148,fade(BACK,.94),fade(BACK,.64),true)
	txt("三合口  /  迁移口述",92,210,22,PAPER,"heading")
	txt("第 2 步   ·   核对附表" if v.stage==3 else "第 1 步   ·   凸纹转读",92,255,22,NAMEPLATE,"bold")
	txt("词序示意，与音色无关" if v.stage!=3 else "接收时间各按本站登记",92,293,18,PALE)
	if v.stage==3:sheets(v)
	else:pulls(v)

extends "res://ui/ink.gd"
# Reuse the two-stage device contract. An old three-choice file has
# implicit groups; a new file also persists each selected lightbox frame.
const LABEL=["初查","复查一","增强","复查二"]
const EXAM=["平扫","平扫","增强","平扫"]
const ORDERS=[11,7,13,14]
const ORIGINAL=11
const MAIN=Color("0d343f")
const SIM=Color("372944")
const AMBER=Color("ffb96e")
const JADE=Color("93ebcd")
const ASH=Color("92abc1")
const METHODS=["只换处置栏","同时换校准表","补入次日记录"]
const STATUS=["沿用已清除","试填尚未处置","改为未知"]
const REPORT=["只是分数降低","另有会诊提醒"]
const EFFECT=["足以证明能救活","足以排除生还","无法判定疗效"]
var drag=-1
var start_at=Vector2.ZERO
var pointer=Vector2.ZERO
var moving=false
var age=.0
var pulse=.0
func active():
	return g.s.get("mode","")=="device" and g.s.get("chapter","")=="015" and g.flow.active().get("id","")=="predict"

func reset():
	drag=-1
	moving=false
	pulse=.0
	age=.0

func recover():
	reset()
	if not active():return
	var t=g.s.temp
	if not t.has("films"):
		t.films=ORIGINAL if t.stage==1 or t.v[2]==1 else 7 if t.v[2]==0 else 0

func valid(s,b):
	if s.mode!="device" or b.get("id","")!="predict":return true
	var t=s.temp
	if t.get("stage") not in [0,1] or not t.get("v") is Array or not t.get("log") is Array or t.get("read") not in [0,1,2,3,4]:return false
	if t.stage==1:
		if t.v.size()!=2 or t.v[0] not in [-1,0,1] or t.v[1] not in [-1,0,1,2]:return false
		return t.log==[[1,0,1]] and t.get("films",ORIGINAL)==ORIGINAL
	if t.v.size()!=3 or t.v[0] not in [1,2,3] or t.v[1] not in [-1,0,1,2] or t.v[2] not in [-1,0,1] or not t.log.is_empty():return false
	if not t.has("films"):return true
	if typeof(t.films) not in [TYPE_INT,TYPE_FLOAT] or t.films!=int(t.films) or int(t.films)<0 or int(t.films)>14:return false
	return t.v[2]==comparison(int(t.films))

func comparison(mask):
	if mask==ORIGINAL:return 1
	return 0 if mask in ORDERS else -1

func toggle_film(i,add_only=false):
	if i<0 or i>=4:return
	var t=g.s.temp
	if t.stage!=0:return
	var flag=1<<i
	var current=int(t.films)
	if add_only and current&flag:return
	if current in ORDERS and not (current&flag):
		t.memo="比对槽只能容纳三组。点掉其中一组，再换一张。"
		g.sound.fx("tick")
		return
	t.films=current^flag
	t.v[2]=comparison(int(t.films))
	t.read=2
	g.sound.fx("scan" if t.v[2]>=0 else "link",.53)

func advance(dt):
	age+=dt
	pulse=maxf(0.,pulse-dt)

func ready(t):
	return (-1 not in t.v) and (t.stage==1 or t.films in ORDERS)

func warning(t):
	if t.stage==1:
		if t.v[0]!=1:return "对照两份回执，留意 R-07 一栏。试验中多出了什么？"
		return "这次试验只改了病历输入。病人没有重新接受治疗，疗效无法重演。"
	if t.v[2]<0:return "要选满三组片子。拍法相同，才好比较同一处的变化。"
	if t.v[2]==0:return "增强片上的亮边受拍法影响。把它和两张平扫片叠在一起，比不出占位的变化。"
	if t.v[0]==3:return "原来的 3 是模板带进来的。三次片子和外科登记支持「已清除」吗？"
	if t.v[0]==2:return "原片能看出占位仍在。看看外科有没有相应的手术登记，再决定试哪一种状态。"
	if t.v[1]==1:return "两次用了不同的校准表。即使分数变了，你能说清是哪个改动引起的吗？"
	if t.v[1]==2:return "第二天的记录在当晚还不存在。请把试验条件留在十一月三日。"
	return "选定要试的处置状态，保留一份可以比对的原始结果。"

func click(id):
	var t=g.s.temp
	var kind=id.get_slice(":",0)
	var i=int(id.get_slice(":",1))
	t.memo=""
	match kind:
		"film":toggle_film(i)
		"ev":
			if i not in range(5):return
			t.read=i
			g.sound.fx("tick",.53)
		"param":
			var arg=int(id.get_slice(":",2))
			if i not in [0,1] or arg not in ([1,2,3] if i==0 else [0,1,2]) and t.stage==0:return
			if t.stage==1 and arg not in ([0,1] if i==0 else [0,1,2]):return
			t.v[i]=arg
			g.sound.fx("wheel",.53)
		"devclear":
			t.v=g.device.INIT.predict[int(t.stage)].duplicate()
			if t.stage==0:t.films=0
			reset()
		"devnext":
			if ready(t) and t.v==g.device.KEYS.predict[t.stage]:
				reset()
				g.device.commit()
				return
			t.memo=warning(t)
			if ready(t):g.cases.miss(t.memo)
			pulse=.85
		_:return
	g.checkpoint()

func down(id,point):
	drag=int(id.get_slice(":",1)) if id.begins_with("film:") else -1
	start_at=point
	pointer=point
	moving=false

func move(point):
	if drag<0:return
	pointer=point
	if pointer.distance_to(start_at)>7.:moving=true

func release(id,dest,point):
	move(point)
	if moving and drag>=0 and Rect2(87,425,932,110).has_point(point):
		g.s.temp.memo=""
		toggle_film(drag,true)
		g.checkpoint()
	elif id==dest:click(id)
	drag=-1
	moving=false

# Stylised indexed contours. The four frames are evidence illustrations,
# not raw diagnostic imagery. The enhanced rim is deliberately a confound.
func outline(p,r,c,filled):
	var pts=PackedVector2Array()
	for j in 65:
		var a=TAU*j/64.
		var f=1.-.044*sin(3.*a)+.038*cos(a*5.)
		pts.append(p+Vector2(cos(a)*r.x,sin(a)*r.y)*f)
	if filled:g.draw_colored_polygon(pts,c)
	else:g.draw_polyline(pts,c,1.5,true)

func slice(p,i,r,on):
	var col=JADE if on else ASH
	outline(p,Vector2(.866,1.)*r,Color("112f44"),true)
	outline(p,Vector2(.866,1.)*r,col,false)
	outline(p,Vector2(.795,.926)*r,fade(col,.47),false)
	for side in [-1,1]:
		var a=p+Vector2(side*.32,.018)*r
		outline(a,Vector2(.285,.645)*r,fade(col,.175),true)
		for k in 4:
			var v=Vector2(-side*.145,.13)*r
			var o=a+Vector2(.25*side,-.481+.291*k)*r
			g.draw_line(o,o+v,fade(col,.44),1.7,true)
		g.draw_line(p+Vector2(side*.15,-.26)*r,p+Vector2(side*.042,.014)*r,DEEP,3.,true)
		g.draw_line(p+Vector2(side*.042,.014)*r,p+Vector2(side*.14,.221)*r,DEEP,3.,true)
	var q=p+Vector2(.407,-.156)*r
	var area=Vector2(.59,1.)*r*[.172,.263,.424,.343][i]
	outline(q,area,AMBER if i!=2 else Color("efa5b1"),i!=2)
	if i==2:outline(q,area*.719,Color("ffb5c1"),true)
	if on:
		for u in [-1,1]:ln(p.x-3.,p.y+u*r,p.x+3.,p.y+u*r,MINT,1.3)

func input_row(k,y,title,labels,values):
	var t=g.s.temp
	fit(title,108,y+36,137,19,PALE,"bold")
	var span=741./labels.size()
	for i in labels.size():
		var x=256.+i*span
		var id="param:%d:%d"%[k,values[i]]
		var hot=hit(id,x,y,span-6,58)
		var chosen=values[i]==t.v[k]
		poly([Vector2(x+9,y),Vector2(x+span-7,y),Vector2(x+span-7,y+49),Vector2(x+span-16,y+58),Vector2(x,y+58),Vector2(x,y+9)],SIM if chosen else Color("143543") if hot else Color("102734"))
		ln(x+11.,y+56.,x+span-18.,y+56.,AMBER if chosen else LINE,2. if chosen else 1.)
		dia(x+20,y+29,5.3,AMBER if chosen else DIM,chosen)
		fit(labels[i],x+39,y+36,span-53,19,AMBER if chosen else PALE,"bold" if chosen else "ui")

func screen_back():
	poly([Vector2(79,226),Vector2(108,197),Vector2(988,197),Vector2(1028,237),Vector2(1028,723),Vector2(1006,745),Vector2(101,745),Vector2(79,723)],fade(Color("081827"),.971))
	corner(87,206,932,530,fade(MINT,.35),25,1.5)
	if pulse>0.:corner(85,204,936,534,fade(RED,pulse),28,3.)

func plates(t):
	var mask=int(t.films)
	txt("01   选三组可比影像",116,246,23,LIT,"bold")
	right("智核勾边   /   示意图     ·     点选或拖入下方片槽",456,245,528,18,DIM)
	var count=0
	for i in 4:
		var p=Vector2(218.+222.*i,335.)
		var on=(mask&(1<<i))!=0
		var hot=hit("film:"+str(i),p.x-103,p.y-73,206,157)
		if on:count+=1
		if on or hot:
			gradient(p.x-100,p.y-69,200,150,fade(JADE,.01),fade(JADE,.15 if on else .056))
		if on:
			ln(p.x,409,p.x,435,JADE,1.3)
			dia(p.x-70,p.y-37,6,JADE)
		corner(p.x-98,p.y-68,196,141,JADE if on else DIM if hot else LINE,10)
		slice(p-Vector2(0,15),i,45.,on)
		center(LABEL[i]+("  ·  "+EXAM[i] if i!=2 else "  ·  加对比剂"),p.x-102,p.y+59,204,18,JADE if on else PALE)
	ln(145,435,946,435,JADE if moving else LINE,2.)
	disc(144,435,3.,JADE)
	disc(945,435,3.,JADE)
	txt("已选 %d / 3"%count,113,474,20,JADE,"bold")
	var trail=[]
	for i in 4:
		if mask&(1<<i):trail.append(LABEL[i])
	fit("  →  ".join(trail) if count else "将同一拍法的三组片子放在一起",261,474,613,21,PAPER,"bold")
	if count and not moving:
		for i in 4:
			if mask&(1<<i):
				var p=Vector2(923,483)
				outline(p,Vector2(.55,1.)*[16.,24.,39.,31.][i],AMBER if i!=2 else RED,false)
	fit("占位的边缘由智核标出。选中的轮廓会在右边叠合。",112,513,711,18,DIM)
	ln(113,532,990,532,LINE)
	txt("02   只在副本上试算",116,565,22,AMBER,"bold")
	right("原档锁定    /    3 已清除    ·    0.91",455,565,525,19,JADE)
	input_row(0,582.,"处置状态",STATUS,[3,1,2])
	input_row(1,654.,"试验条件",METHODS,[0,1,2])
	if moving and drag>=0:
		disc(pointer.x,pointer.y,51,fade(DEEP,.95))
		slice(pointer,drag,39.,true)

func result(t):
	txt("复算回执",115,251,24,LIT,"bold")
	right("42 岁    ·    起病不足七日    ·    校准表与发病时段不变",335,248,642,18,DIM)
	for i in 2:
		var x=114.+447.*i
		var col=JADE if i==0 else AMBER
		var score=[.91,.38][i]
		var h=clampf(age*1.66,0.,1.) if g.cfg.motion else 1.
		gradient(x,270,431,228,MAIN if i==0 else SIM,fade(MAIN if i==0 else SIM,.18))
		ln(x,270,x+431,270,col,2.2)
		txt(["当晚原档  /  只读","隔离副本  /  试验"][i],x+25,308,20,col,"bold")
		txt(["3    模板默认已清除","1    假定尚未处置"][i],x+25,345,20,PALE)
		txt("%.2f"%score,x+21,412,56,PAPER,"mono")
		for j in 25:
			var lit=(j+.5)<score*h*25.
			rect(x+181+8.*j,378,5.,34.,col if lit else fade(col,.157))
		fit(["R-07    未显示提醒","R-07    建议神经外科会诊"][i],x+25,463,387,20,col,"bold")
	txt("能把哪些判断写进报告？",115,551,22,PAPER,"bold")
	input_row(0,578.,"回执变化",REPORT,[0,1])
	input_row(1,650.,"假如曾会诊",EFFECT,[0,1,2])

func draw(b):
	var t=g.s.temp
	fit("临床信息科     /     RPT-NEU-07     ·     隔离复算",87,133,802,18,MINT,"bold")
	fit("舒芸的报告写着「已清除」。换成原片支持的状态，曦会怎样判断？" if t.stage==0 else "同一版曦，为什么给出了不同的会诊建议？",87,175,934,24,PAPER,"heading")
	screen_back()
	g.device.draw_evidence(b,t)
	if t.stage==0:plates(t)
	else:result(t)
	var note="右侧可查阅原始证物。再次点选即可取下影像。" if t.stage==0 else "两份结果会分别封存。请区分实际发生的事和这次试算。"
	para(note if t.memo=="" else t.memo,94,800,838,19,30,DIM if t.memo=="" else RED,"ui",2)
	pill("devclear","本页重置",978,774,202,62)
	pill("devnext","在副本上试算   ›" if t.stage==0 else "封存两份回执   ›",1200,774,309,62,true,ready(t),21)

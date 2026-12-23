extends "res://ui/ink.gd"
# Re-render sealed results on a disconnected civic display, never re-score
# the deceased. Values in ten-thousandths keep decimal rounding exact.
const RAW=[37,null,2400,null]
const LABELS=["A","B","C","甘勤"]
const PROOFS=[0,2,3,1]
const MAIN=Color("102942")
const GLASS=Color("103947")
const EDGE=Color("68939c")
const BRASS=Color("dc9b68")
const WHITE=Color("fff5de")
var origin=Vector2.ZERO
var here=Vector2.ZERO
var held=-1
var drag=false
var changed=-2.

func active():
	return g.s.get("mode","")=="device" and g.flow.active().get("id","")=="zero"

func display(i,places,empty):
	if RAW[i]==null and empty:return "—"
	var x=0 if RAW[i]==null else RAW[i]
	var step=100 if places==2 else 10 if places==3 else 1
	var digits=floori((x+step*.5)/step)
	return "0."+str(digits).pad_zeros(places)

func valid(s,b):
	if s.get("mode","")!="device" or b.get("id","")!="zero":return true
	var t=s.get("temp")
	if not t is Dictionary or not t.get("stage") is int or t.stage not in [0,1] or not t.get("memo") is String:return false
	if not t.get("v") is Array or not t.get("log") is Array or not s.get("ev") is Dictionary:return false
	for id in b.keys:
		var page=s.ev.get(id)
		if not page is Dictionary or not page.get("name") is String or not page.get("note") is String:return false
	if not t.get("slot") is int or t.slot< -1 or t.slot>3 or not t.get("read") is int or t.read<0 or t.read>3:return false
	if not t.get("pane") is int or t.pane not in [0,1]:return false
	if t.v.size()!=(2 if t.stage else 4):return false
	if t.log!=([[1,0,1,0]] if t.stage else []):return false
	for i in t.v.size():
		var n=t.v[i]
		if not n is int or n< -1 or n>(2 if t.stage and (i==0 or not t.has("audit25")) else 3 if t.stage else 1):return false
	# 0.24 had no console. Its solved first page remains a solved page.
	if not t.has("audit25"):return t.slot==-1 and t.pane==0
	var z=t.audit25
	if not z is Dictionary or z.size()!=3 or not z.get("places") is int or z.places not in [2,3,4]:return false
	if not z.get("empty") is bool or not z.get("seen") is int or z.seen<0 or z.seen>3:return false
	if z.places==4 and not (z.seen&1) or z.empty and not (z.seen&2):return false
	return not t.stage or z.seen==3 and t.slot==-1

func reset():
	held=-1
	drag=false
	changed=-2.

func recover():
	reset()
	if active() and not g.s.temp.has("audit25"):init(g.s.temp)

func init(t):
	reset()
	t.audit25={"places":4 if t.stage else 2,"empty":bool(t.stage),"seen":3 if t.stage else 0}

func objection(t):
	if t.stage:
		if t.v[0]<0:return "找一张匿名底单。它在调精度和保留空栏时，都得跟甘勤那张一样。"
		if t.v[0]==0:return "两张都曾显示 0.00。调到四位后，A 多出两个数字，甘勤那张呢？"
		if t.v[0]==2:return "C 在旧屏上就有小数。看看甘勤的配对记录，和它对得上吗？"
		if t.v[1]<0:return "调查员还得核实甘勤的伤。把能直接说明伤情的那份材料附上。"
		if t.v[1]==0:return "社区屏转发的也是「衡」的结果。它没有检查过甘勤的身体。"
		if t.v[1]==1:return "配对记录只记了系统选中过谁。要查身上留下的伤，还得看现场送检的材料。"
		if t.v[1]==3:return "匿名样本能查出屏幕是怎么报数的。哪份材料真的检查过甘勤的伤？"
		return ""
	var z=t.audit25
	if not (z.seen&1):return "旧屏把数字舍入到两位。先在副屏调到四位，留意 A 的读数。"
	if not (z.seen&2):return "还有一种可能。把「空栏」从补零改成留空，再看 B 和甘勤。"
	for i in 4:
		if t.v[i]<0:return "还没标完。选中一份底单，按下它对应的「有评分」或「未评分」。"
		if t.v[i]!=int(RAW[i]!=null):
			if z.places==4 and z.empty:
				return LABELS[i]+" 的配对簿里有计算回执吗？看看副屏上留下的是数字，还是一条横线。"
			return LABELS[i]+" 的底单上有配对吗？把副屏调到四位，再让它保留空栏。"
	return ""

func choose(t,i):
	t.memo=""
	t.slot=i
	t.read=2 if i==3 else 1
	t.pane=0

func mark(t,i):
	if t.slot<0:
		t.memo="点左边一枚芯片，再给它标上判断。"
		return
	t.v[t.slot]=i
	t.memo=""
	g.sound.fx("link",.52)
	# Follow the next unsigned record, wrapping at most once.
	for k in range(1,5):
		var j=(t.slot+k)%4
		if t.v[j]==-1:
			choose(t,j)
			return

func click(id):
	var t=g.s.temp
	var i=int(id.get_slice(":",1))
	var op=id.get_slice(":",0)
	var z=t.audit25
	if op in ["zread","zdigit","zgap","zput"] and t.stage:return
	if op in ["ztwin","zproof"] and not t.stage:return
	match op:
		"zread":
			if i<0 or i>=4:return
			choose(t,i)
			g.sound.fx("paper",.49)
		"zdigit","zgap":
			if op=="zdigit":
				if i not in [2,3,4]:return
				z.places=i
				if i==4:z.seen|=1
			else:
				if i not in [0,1]:return
				z.empty=bool(i)
				if i:z.seen|=2
			t.memo=""
			changed=g.time
			t.pane=0
			g.sound.fx("wheel",.53)
		"zput":
			if i not in [0,1]:return
			mark(t,i)
		"ztwin","zproof":
			var slot=0 if op=="ztwin" else 1
			if i<0 or i>2+slot:return
			t.v[slot]=i if t.v[slot]!=i else -1
			t.read=1 if not slot else PROOFS[i]
			t.pane=1
			t.memo=""
			g.sound.fx("link",.52)
		"ev":
			if i<0 or i>3:return
			t.read=i
			t.pane=1
			t.memo=""
			g.sound.fx("focus",.49)
		"devclear":
			t.v=g.device.INIT.zero[t.stage].duplicate()
			t.slot=-1
			t.memo=""
			t.pane=0
			init(t)
		"devnext":
			t.memo=objection(t)
			if t.memo=="":
				reset()
				g.device.commit()
				return
			g.sound.fx("fault",.51)
		_:return
	g.checkpoint()

func key(code):
	if g.s.temp.stage:
		if code>=KEY_1 and code<=KEY_3:g.activate("ztwin:"+str(code-KEY_1))
		elif code>=KEY_4 and code<=KEY_7:g.activate("zproof:"+str(code-KEY_4))
		else:return false
	elif code>=KEY_1 and code<=KEY_4:g.activate("zread:"+str(code-KEY_1))
	elif code==KEY_Q:g.activate("zdigit:"+str(2+(g.s.temp.audit25.places-1)%3))
	elif code==KEY_E:g.activate("zgap:"+str(1-int(g.s.temp.audit25.empty)))
	elif code==KEY_A:g.activate("zput:0")
	elif code==KEY_D:g.activate("zput:1")
	else:return false
	return true

func press(id,pos):
	held=int(id.get_slice(":",1)) if id.begins_with("zread:") else -1
	origin=pos
	here=pos
	drag=false

func move(pos):
	if held<0:return
	here=pos
	if not drag and pos.distance_to(origin)>6.:
		drag=true
		choose(g.s.temp,held)

func release(id,dest,pos):
	var k=held
	held=-1
	var carry=drag
	drag=false
	if k>=0 and dest.begins_with("zput:"):
		choose(g.s.temp,k)
		click(dest)
	elif carry:
		g.s.temp.memo="已取出底单。可以直接点右边的判断，或把左边的芯片拖进去。"
		g.checkpoint()
	elif id==dest:click(id)

func chip(x,y,i,on):
	var col=SUN if on else MINT
	disc(x+3,y+6,37,DEEP)
	disc(x,y,36,MAIN)
	circle(x,y,35,BRASS,2.)
	circle(x,y,31,col,1.24)
	for j in 6:
		var v=Vector2.from_angle(.22+j*PI/3.)
		ln(x+v.x*31,y+v.y*31,x+v.x*39,y+v.y*39,col,2.)
	center(LABELS[i],x-30,y+8,60,21 if i==3 else 26,col,"bold")

func channel(t,i):
	var y=265+i*104
	var z=t.audit25
	var picked=t.slot==i
	var hot=hit("zread:"+str(i),87,y-45,888,92)
	var glow=SUN if picked else MINT if hot else EDGE
	var rim=Vector2(158,y)
	disc(158,y,45,DEEP)
	g.draw_arc(rim,44,PI*.5,PI*1.5,34,glow,2.,true)
	ln(158,y-44,953,y-44,glow,2.)
	ln(158,y+44,953,y+44,glow,2.)
	rect(158,y-43,796,86,Color("204358") if picked else MAIN)
	for k in 2:
		ln(217,y-34+68*k,947,y-34+68*k,fade(EDGE,.34))
		if g.cfg.motion and .0<=g.time-changed and g.time-changed<.48:
			var x=235+(g.time-changed)*1021.
			ln(x,y-22+42*k,x+62,y-22+42*k,LIT,1.55)
	txt(str(i+1),86,y+8,20,glow,"mono")
	if not drag or held!=i:chip(158,y,i,picked)
	center(display(i,2,false),213,y+12,167,34,WHITE,"mono")
	arrow(401,y,EDGE,.89)
	center(display(i,z.places,z.empty),416,y+12,196,34,LIT,"mono")
	var raw=RAW[i]
	if picked:
		center("无人配对" if raw==null else "有配对",613,y+7,139,20,PALE)
	else:
		for j in 3:dia(666+19*j,y,4,EDGE,false)
	var n=t.v[i]
	center(["未评分","有评分","待标记"][2 if n<0 else n],755,y+8,188,22,DIM if n<0 else MINT if n else SUN,"bold")

func proof(b,t):
	var e=g.s.ev[b.keys[t.read]]
	fit(e.name,1058,269,418,24,SUN,"heading")
	para(e.note,1059,321,408,21,34,PAPER,"ui",5)
	for i in 4:
		tag("ev:"+str(i),["社区屏","匿名底单","配对记录","尸检"][i],1045+221*(i%2),491+floori(i*.5)*60,208,54,t.read==i,20)

func console(b,t):
	var z=t.audit25
	txt("01     /     甘勤的 0.00 是怎么算出来的？",85,151,31,WHITE,"heading")
	for f in [["原屏",213,166],["副屏",422,188],["配对簿",612,143],["你的判断",755,186]]:
		center(f[0],f[1],203,f[2],19,PALE,"bold")
	for i in 4:channel(t,i)
	txt("Q    小数位",101,703,21,SUN,"bold")
	txt("E    空栏",592,703,21,SUN,"bold")
	for j in 3:
		var x=281+j*94
		var on=z.places==j+2
		var hot=hit("zdigit:"+str(j+2),x-43,646,86,98)
		disc(x,694,36,Color("0a1825"))
		circle(x,694,35,SUN if on else EDGE,2.5)
		disc(x,694,30,WHITE if on or hot else GLASS)
		center(str(j+2),x-30,704,60,28,INK if on or hot else PAPER,"mono")
	for j in 2:
		tag("zgap:"+str(j),["补零","留空"][j],715+j*127,664,119,61,int(z.empty)==j,22)
	if t.pane or t.slot<0:proof(b,t)
	else:
		var i=t.slot
		fit(LABELS[i]+"    /    九十天配对簿",1055,262,404,25,SUN,"heading")
		ln(1055,286,1465,286,EDGE)
		var linked=RAW[i]!=null
		for j in 2:
			var p=Vector2(1147+220*j,368)
			disc(p.x,p.y,41,GLASS)
			circle(p.x,p.y,42,MINT if j==0 or linked else EDGE,1.9)
			center(LABELS[i] if not j else "对象" if linked else "空",p.x-40,p.y+8,80,22,PAPER if not j or linked else DIM,"bold")
		if linked:ln(1192,368,1322,368,SUN,3.)
		else:
			ln(1192,368,1222,368,EDGE,2.)
			ln(1292,368,1322,368,EDGE,2.)
		center("有计算回执" if linked else "计算回执栏为空",1049,467,413,22,LIT)
		para("「衡」先找出一对需要评估的人，才会计算这两人之间的风险。",1057,526,412,20,32,PALE,"ui",3)
		tag("ev:"+str(t.read),"查看封存原件",1060,603,399,47,false,19)
	for j in 2:
		var x=1046+j*221
		var on=hit("zput:"+str(j),x,664,206,64)
		ln(x,661,x+202,661,SUN if not j else MINT,3.)
		rect(x,665,203,59,GLASS if not on else WHITE)
		center("D   有评分" if j else "A   未评分",x,703,203,22,INK if on else PAPER,"bold")
	for j in 2:
		var on=z.seen&(1<<j)
		dia(1079+j*218,186,6,MINT if on else SUN,bool(on))
		txt(["试到四位","试过留空"][j],1098+j*218,192,19,MINT if on else SUN)
	if drag and held>=0:chip(here.x,here.y,held,true)

func final_record(b,t):
	txt("02     /     更正广播之前，先核对两件事",85,151,31,WHITE,"heading")
	txt("哪份底单和甘勤的情形相同？",112,236,26,LIT,"bold")
	for j in 4:
		var x=208+211*j
		var picked=t.v[0]==j or j==3
		var hot=j<3 and hit("ztwin:"+str(j),x-96,275,192,213)
		if picked or hot:corner(x-96,275,192,213,MINT if j==3 else SUN,14,2.1)
		chip(x,332,j,picked)
		center(("原屏    "+display(j,2,false)),x-95,411,190,20,PALE)
		center(display(j,4,true),x-95,457,190,29,LIT,"mono")
		if j!=3:txt(str(j+1),x-85,306,17,DIM,"mono")
	txt("要核实甘勤受的伤，另附哪一份？",112,558,26,LIT,"bold")
	for j in 4:
		var e=g.s.ev[b.keys[PROOFS[j]]]
		tag("zproof:"+str(j),str(j+4)+"    "+e.name,106+432*(j%2),589+75*floori(j*.5),413,66,t.v[1]==j,20)
	txt("封存原件    /    只读",1046,194,20,LIT,"bold")
	proof(b,t)
	para("左边每份底单下方是副屏的复核结果。数字保留四位小数，空栏显示横线。",1057,666,412,20,33,DIM,"ui",3)

func draw(b):
	var t=g.s.temp
	gradient(0,73,W,827,Color("112739"),DEEP)
	poly([Vector2(52,231),Vector2(118,172),Vector2(959,172),Vector2(995,208),Vector2(995,735),Vector2(972,758),Vector2(87,758),Vector2(52,725)],GLASS)
	for x in [65,988]:ln(x,236,x,698,BRASS,2.3)
	rect(1018,138,498,615,Color("091b28"))
	ln(1018,139,1516,139,BRASS,3.)
	if not t.stage:console(b,t)
	else:final_record(b,t)
	rect(0,768,W,132,fade(DEEP,.98))
	var note="先把小数调到四位，再把空栏改成留空。点左边的芯片，给四条记录标上判断。"
	if t.stage:note="点选一份对照和一份伤情依据。也可按 1–3 和 4–7。点第二次可撤回。"
	elif t.slot>=0:note="按 1–4 选底单，用 A 或 D 标记。也可以直接把底单拖到右下方。两种显示都试过再核对。"
	para(t.memo if t.memo!="" else note,88,809,886,21,33,RED if t.memo!="" else PALE,"ui",2)
	pill("devclear","本步重置",993,786,190,61)
	pill("devnext","核对四份底单" if not t.stage else "送交更正",1205,786,310,61,true,true,22)

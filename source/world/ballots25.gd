extends "res://ui/ink.gd"
# The reader holds facsimiles. The originals never leave the witnesses.
const ISSUES=[[121,61],[217,145]]
const DOCKETS=["长明厅","名册厅"]
const NAMES=["本人白卡","代理绿卡","托管合同","代办卡","乔蓁的绿卡"]
const MARK=["100","44","收款","旧","新"]
const KIND=["逐席核身","逐席备案","清算处","秦绍川席","秦绍川席"]
const SOURCE=[2,1,0,3,3]
const VALUE=[100,44,1,1,1]
const GOLD=Color("e8b66d")
const NAVY=Color("0b303c")
const DARK_INK=Color("12314b")
const EDGE=Color("986343")
const WHITE_CARD=Color("fff7e9")
const GREEN_CARD=Color("b6e9cc")
var held=-1
var dragging=false
var origin=Vector2.ZERO
var pointer=Vector2.ZERO
var when=-1.
var last=-1
var intent=-1
var start_pos=Vector2.ZERO

func active():
	return g.s.get("mode","")=="device" and g.flow.active().get("id","")=="vote"

func valid(s,b):
	if s.get("mode","")!="device" or b.get("id","")!="vote":return true
	var t=s.get("temp",{})
	if not t is Dictionary or not t.get("stage") is int or t.stage not in [0,1] or not t.get("memo") is String:return false
	if not t.get("v") is Array or not t.get("log") is Array or not t.get("read") is int or t.read<0 or t.read>=4:return false
	if not t.get("slot") is int or t.slot< -1 or t.slot>=(2 if t.stage==0 else 5):return false
	if not t.get("pane") is int or t.pane not in [0,1] or not s.get("ev") is Dictionary:return false
	for id in b.keys:
		if not s.ev.get(id) is Dictionary:return false
	for n in t.v:
		if not n is int:return false
	if t.stage==0:
		if t.v.size()!=2 or not t.log.is_empty():return false
		# The former two sliders in 0.24 allowed unsolved intermediate values.
		return t.v in ISSUES or (t.v[0]>=140 and t.v[0]<=240 and t.v[1]>=90 and t.v[1]<=170)
	if t.log!=[ISSUES[1]] or t.v.size()!=5:return false
	for n in t.v:
		if n not in [-1,0,1]:return false
	return true

func reset():
	held=-1
	dragging=false
	last=-1
	when=-1.

func total(v):
	var result=0
	for i in 5:
		if v[i]==1:result+=VALUE[i]
	return result

func objection(t):
	if t.stage==0:
		if t.v==ISSUES[1]:return ""
		if t.v==ISSUES[0]:return "一月的长明厅表决的是条例。今天要收回裴钧办公室的签章权，看看开会的是哪个厅。"
		return "先把本次表决的原册放在读槽上。"
	if -1 in t.v:return "还有 %d 份没分。没有表决权的凭证也要另存，供当事人查验。"%t.v.count(-1)
	if t.v[3] and t.v[4]:return "同一席用了两张卡。比一比秦绍川席的新旧登记，撤回联上注销了哪一张？"
	if t.v[2]:return "经理有权归集托管费。请在合同上找找，谁把哪一席的表决权交给了他？"
	if t.v[3]:return "代办卡从没投进票箱，撤回联上还有注销记录。再看看哪张卡能代表秦绍川席。"
	if not t.v[0] or not t.v[1]:return "首轮已经唱过票。对照书记员留底，检查有没有漏掉一整批赞成票。"
	if not t.v[4]:return "乔蓁撤回了请人代办的委托。她自己仍有代理资格吗？看看撤回联末行。"
	return ""

func choose(t,i):
	t.slot=i
	t.pane=0
	t.read=2 if t.stage==0 else SOURCE[i]
	t.memo=""

func place(t,n,pos):
	if t.slot<0:
		t.memo="先取一份材料，查看背面的登记，再决定送到哪里。"
		return
	if not t.stage and n!=1:return
	last=t.slot
	intent=n
	start_pos=pos
	when=g.time
	if t.stage:t.v[t.slot]=n
	else:t.v=ISSUES[t.slot].duplicate()
	t.memo=""
	t.pane=0
	g.sound.fx("link",.63)
	t.slot=-1

func click(id):
	var t=g.s.temp
	var i=int(id.get_slice(":",1))
	var size=5 if t.stage else 2
	match id.get_slice(":",0):
		"leaf25":
			if i<0 or i>=size:return
			if t.slot==i:t.pane=1-t.pane
			else:choose(t,i)
			g.sound.fx("paper",.52)
		"put25":
			if i not in [0,1]:return
			place(t,i,position_of(t,t.slot))
		"back25":
			if t.slot<0:return
			t.pane=1-t.pane
			g.sound.fx("paper",.5)
		"ev":
			if i<0 or i>3:return
			t.read=i
			t.pane=1
			g.sound.fx("focus",.49)
		"lift25":
			if t.slot<0:return
			if t.stage:t.v[t.slot]=-1
			else:t.v=g.device.INIT.vote[0].duplicate()
			t.memo=""
			last=-1
			g.sound.fx("paper",.51)
		"devclear":
			t.v=g.device.INIT.vote[int(t.stage)].duplicate()
			t.slot=-1
			t.pane=0
			t.memo=""
			reset()
		"devnext":
			t.memo=objection(t)
			if t.memo=="":
				reset()
				g.device.commit()
				return
			g.sound.fx("fault",.53)
		_:return
	g.checkpoint()

func key(code):
	if code>=KEY_1 and code<KEY_1+(5 if g.s.temp.stage else 2):g.activate("leaf25:"+str(code-KEY_1))
	elif code==KEY_A and g.s.temp.stage:g.activate("put25:0")
	elif code==KEY_D:g.activate("put25:1")
	elif code==KEY_R:g.activate("back25")
	elif code==KEY_BACKSPACE:g.activate("lift25")
	else:return false
	return true

func press(id,pos):
	held=int(id.get_slice(":",1)) if id.begins_with("leaf25:") else -1
	dragging=false
	origin=pos
	pointer=pos

func move(pos):
	if held<0:return
	pointer=pos
	if not dragging and origin.distance_to(pos)>6.:
		dragging=true
		choose(g.s.temp,held)
		g.sound.fx("paper",.55)

func release(id,dest,pos):
	var i=held
	held=-1
	var carry=dragging
	dragging=false
	if i>=0 and dest.begins_with("put25:"):
		choose(g.s.temp,i)
		place(g.s.temp,int(dest.get_slice(":",1)),pos)
		g.checkpoint()
	elif carry:
		g.s.temp.memo="已取出查看。松手时对准槽口，也可以直接点槽口。"
		g.checkpoint()
	elif id==dest:click(id)

func position_of(t,i):
	if not t.stage:return Vector2(330+i*437,595)
	return Vector2(187+i*188,609)

func slip(p,i,book,scale2=1.,high=false):
	var w=304 if book else 159
	var h=192 if book else 182
	var proxy=not book and i in [1,3,4]
	var body=GREEN_CARD if proxy else WHITE_CARD
	if book:body=Color("f4ddb8") if not i else Color("e2f1ee")
	elif i==2:body=Color("efc79f")
	g.draw_set_transform(p-Vector2(w,h)*scale2*.5,0.,Vector2.ONE*scale2)
	rect(5,9,w,h,fade(DEEP,.47))
	if book or i<2:
		for j in [2,1]:
			rect(j*3,-j*3,w,h,body.darkened(.23))
			frame(j*3,-j*3,w,h,DARK_INK,1.6)
	rect(0,0,w,h,body)
	if high:corner(-4,-4,w+8,h+8,SUN,18,3.)
	if proxy:poly([Vector2(7,-1),Vector2(30,-1),Vector2(19,15)],NAVY)
	if book:
		rect(0,0,19,h,Color("684050") if not i else NAVY)
		for j in 5:rect(1,19+j*34,17,4,GOLD)
		center(DOCKETS[i],24,56,275,31,DARK_INK,"heading")
		center(["一月二十一日    /    条例","二月十五日    /    撤回委任"][i],24,100,275,20,DARK_INK,"bold")
		ln(41,118,281,118,EDGE,2.)
		center(["121 席    赞成 61 票","217 席    须 145 票赞成"][i],24,161,275,21,EDGE,"bold")
	else:
		center(NAMES[i],0,42,w,21,DARK_INK,"bold")
		if i==2:
			circle(w*.5,90,35,EDGE,2.3)
			circle(w*.5,90,31,EDGE,1.)
		center(MARK[i],0,103,w,27 if i==2 else 40,EDGE if i==2 else DARK_INK,"heading")
		for j in 2:ln(0,127+6*j,w,127+6*j,DARK_INK,2.)
		center(KIND[i],0,166,w,18,DARK_INK,"bold")
	g.draw_set_transform(Vector2.ZERO)

func aperture(t,n):
	var p=Vector2(559 if not t.stage else 313+n*473,319)
	var color=MINT if n else SUN
	var hot=hit("put25:"+str(n),p.x-199,p.y-65,398,139)
	var x=p.x-196
	var y=p.y-35
	var light=hot or (intent==n and last>=0 and g.cfg.motion and g.time-when<.39)
	poly([Vector2(x-9,y+36),Vector2(x+14,y-13),Vector2(x+378,y-13),Vector2(x+401,y+36)],GOLD)
	rect(x-9,y+35,410,12,EDGE)
	rect(x+12,y+10,368,16,DEEP)
	ln(x+14,y+15,x+378,y+15,color,3.6 if light else 1.4)
	if light:rect(x+18,y+9,356,15,fade(color,.3))
	var word=(["A   另存备查","D   计入赞成"][n] if t.stage else "D   放入本次原册")
	center(word,x,y-27,392,24,color,"bold")
	if t.stage:
		for j in 5:
			if t.v[j]!=n:continue
			var a=x+33+69*j
			rect(a,y+54,51,30,WHITE_CARD if j==0 else GOLD if j==2 else GREEN_CARD)
			center(MARK[j],a,y+77,51,18,DARK_INK,"bold")
	else:
		var k=ISSUES.find(t.v)
		center("等待原册" if k<0 else DOCKETS[k]+"   /   "+str(t.v[0])+" 席",x,y+83,392,23,PAPER,"bold")
	return p

func desk(b,t):
	var x=1090
	rect(x,170,437,586,fade(DEEP,.96))
	ln(x,170,x+437,170,GOLD,2)
	var selected=t.slot>=0
	if t.stage:
		txt("试计赞成票",x+26,220,21,PALE)
		right("%d  /  145"%total(t.v),x+186,225,226,33,SUN,"mono")
		fit("待分    %d    /    同一席只可投一次"%t.v.count(-1),x+27,269,390,19,MINT)
	else:
		txt("核对议题",x+26,224,24,SUN,"bold")
		txt("收回裴钧办公室的签章权",x+26,272,21,MINT)
	ln(x+25,291,x+412,291,LINE)
	var src=g.s.ev[b.keys[t.read]]
	if selected and not t.pane:
		var line1=["一月二十一日的表决","今天的表决"][t.slot] if not t.stage else NAMES[t.slot]
		var note=["第七墓园席参与表决。条例获六十一票赞成，六十票反对，原件正由法院复核。","议题是撤回委任。宪章要求全体席位的三分之二赞成。"][t.slot] if not t.stage else [
			"首轮唱票，白卡一百张。核身与票数相符，均已投赞成。",
			"首轮唱票，绿卡四十四张。均已核验代理资格，里面没有秦绍川席。",
			"托管经理申请补领一张绿卡。所附合同盖有收款印，席位一栏空白。",
			"秦绍川席。封袋内有代办人领过的卡。袋口贴有乔蓁和选务员双签的撤回联。",
			"秦绍川席。乔蓁在现场报了姓名，表示赞成撤回委任。卡背标明由登记代理人投票。"][t.slot]
		fit(line1,x+25,339,386,23,SUN,"bold")
		para(note,x+25,387,386,21,33,PAPER,"ui",5)
	else:
		fit(src.name,x+25,339,386,23,SUN,"bold")
		para(src.note,x+25,387,386,21,33,PAPER,"ui",5)
	pill("back25","R    看卡背" if t.pane else "R    对原件",x+25,562,181,52,false,selected,18)
	pill("lift25","撤回所选",x+221,562,191,52,false,selected and (t.v[t.slot]>=0 if t.stage else t.v==ISSUES[t.slot]),18)
	for j in 4:
		tag("ev:"+str(j),["托管费","资格底册","首轮留底","撤回联"][j],x+25+196*(j%2),631+55*floori(j*.5),190,48,t.read==j and (t.pane or not selected),19)

func draw(b):
	var t=g.s.temp
	var book=t.stage==0
	photo("mandateseats",Rect2(0,0,W,H),Color("a1a6bf"),1.04,Vector2(.41,.3))
	gradient(0,0,W,320,fade(DEEP,.98),fade(DEEP,.03))
	poly([Vector2(0,411),Vector2(113,196),Vector2(1487,196),Vector2(W,411),Vector2(W,H),Vector2(0,H)],NAVY)
	ln(114,196,1487,196,GOLD,3.)
	gradient(0,410,W,490,Color("164852"),DEEP)
	for i in 3:ln(0,414+i*5,W,414+i*5,GOLD if not i else EDGE,2.)
	txt("01    /    取出今天表决用的原册" if book else "02    /    哪些材料能算赞成票？",90,145,29,PAPER,"heading")
	var destinations=[Vector2.ZERO,Vector2.ZERO]
	if not book:destinations[0]=aperture(t,0)
	destinations[1]=aperture(t,1)
	var delta=g.time-when
	var flying=last>=0 and delta>=0. and delta<.29 and g.cfg.motion
	for j in (2 if book else 5):
		var p=position_of(t,j)
		var w=310 if book else 166
		var hot=hit("leaf25:"+str(j),p.x-w*.5,p.y-127,w,266)
		var raised=t.slot==j or hot
		if raised:p.y-=11
		var state=1 if book and t.v==ISSUES[j] else -1 if book else int(t.v[j])
		var status=("待核" if state<0 else ("已放入" if book else "计入") if state==1 else "另存")
		center(str(j+1)+"    /    "+status,p.x-w*.5,743,w,20,MINT if state==1 else SUN if state==0 else PAPER,"bold")
		if not (j==held and dragging or flying and last==j):slip(p,j,book,1.,raised)
	desk(b,t)
	rect(0,767,W,133,fade(DEEP,.97))
	var tip="取一本原册放进读槽。可拖动，也可按编号再按 D。" if book else "点卡再点槽口，或拖入槽内。按编号选卡，A 另存，D 计入。"
	para(t.memo if t.memo!="" else tip,91,806,899,20,32,RED if t.memo!="" else PALE,"ui",2)
	pill("devclear","本步重置",1000,782,192,61)
	pill("devnext","核对原册" if book else "提交唱票结果",1212,782,310,61,true,true,22)
	if dragging and held>=0:slip(pointer,held,book,.61,true)
	elif flying:
		var u=smoothstep(.0,.29,delta)
		slip(start_pos.lerp(destinations[intent],u),last,book,lerpf(.65,.05,u))

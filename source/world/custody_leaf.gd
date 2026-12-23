extends "res://world/worktop.gd"
# Signed authority and post-execution receipt are different sets. The
# inspector is not a fourth destination. Never reopen the retired module.
const CENTERS=[Vector2(353,381),Vector2(800,381),Vector2(1247,381)]
const SIGN=["承办庭","监察院","托管中心"]
const TO=["托管中心","归并庭","档案馆"]
const INDEX=[1,2,0]
const STORE=["原始保全","随案收存","限权调阅"]
const OUTER=["三叉锁","双臂扣","合扇扣"]
const CORRECT=[Color("ffbb92"),Color("b7e3ef"),Color("92dbc0")]
func begin():return init_state({"read":0,"leaf":-1,"posted":0,"source":false})
func done(v):return v.source
func receipt(_v):return "承办庭、监察院、托管中心会签。执行材料分处收存，三份从同一执行记录来，不能计成三次现场目击。"
func react(v,op):
	match op:
		"lock0","lock1","lock2":
			var i=int(op.right(1))
			if v.posted&(1<<i):return false
			v.leaf=i
			v.read|=1<<i
			return set_msg(v,op,OUTER[i]+"的外签写着「"+STORE[INDEX[i]]+"」。三道授权印都在，接收处要读外签。","tick")
		"mouth0","mouth1","mouth2","mouth3":
			if v.leaf<0:return false
			var i=int(op.right(1))
			if i!=INDEX[v.leaf]:
				var memo="这份外签写的是「"+STORE[INDEX[v.leaf]]+"」。"+["托管中心保全原始留存。","归并庭收随案的一份。","档案馆留限权调阅的一份。","监察院在停机前会签，不在执行留存的三个去向里。"][i]
				return set_msg(v,op,memo,"fault")
			v.posted|=1<<v.leaf
			v.leaf=-1
			return set_msg(v,op,TO[i]+"的交接联已核。"+("对一对三联上游的折纹。" if v.posted==7 else "还可拨开其余外签，原模块仍封存。"),"stamp")
		"three","single":
			if v.posted!=7 or v.source:return false
			if op=="three":return set_msg(v,op,"三处确实各有签收。签的是同一执行结果的交接，不能替代三份独立的现场观察。","fault")
			v.source=true
			return set_msg(v,op,receipt(v),"pencil")
	return false
func hint(v,deep):
	if v.posted==7:return "三个外签上都有同一道折纹。"+("记录共同源头，分别保留去向。" if deep else "交接次数等于观察次数吗？")
	if v.leaf<0:return "转、提或向外拉开三种外扣，只核外签。不要拆封原模块。"
	return ("这份应送到"+TO[INDEX[v.leaf]]+"。") if deep else "拖着外签找到收存处，或点对应的下方槽口。签令与收件是两件事。"
func gesture(v,id,to,d,p):
	if id=="ticket" and to.begins_with("mouth"):return to
	if id.begins_with("lock"):return id
	if id=="ticket":return ""
	return super.gesture(v,id,to,d,p)
func filter_click(v,id,_p):
	return "lock"+str(v.leaf) if id=="ticket" else id
func crease(p):
	place(p)
	var points=[Vector2(-88,7),Vector2(-64,7),Vector2(-56,-8),Vector2(-39,3),Vector2(-17,3),Vector2(-14,-7),Vector2(-6,-7),Vector2(0,8),Vector2(37,8),Vector2(42,-7),Vector2(61,7),Vector2(88,7)]
	path(points,JADE,2.4)
	restore()
func box(i,v):
	var id="lock"+str(i)
	var c=CENTERS[i]
	var used=bool(v.posted&(1<<i))
	var active=v.leaf==i
	var grip=delta(id)
	var shown=1. if active or used else .0
	var prev=(1. if old.get("leaf",-1)==i or old.get("posted",0)&(1<<i) else .0)
	var u=maxf(lerpf(prev,shown,progress()),minf(1.,grip.length()/86.))
	var h=area(id,c,382,187,not used)
	var cp=c+Vector2(0,52.*u)
	var label=OUTER[i]
	# Hinges remain outside the evidence. A paper rises under the curved cover.
	var pp=c+Vector2(0,-105.-21.*u)
	var a=CORRECT[i]
	var d=121.
	for sign_side in [-1,1]:
		var x=c.x+d*sign_side
		ln(x,c.y-53,x,c.y+76,fade(BACK,.65),14.)
		ln(x,c.y-53,x,c.y+76,BRONZE,2.)
		peg(x,c.y-48,6)
		peg(x,c.y+67,6)
	edge(c.x-167,c.y-25,334,96,28,fade(BACK,.9),fade(BRONZE,.72))
	if u>.03:
		var f=Vector2.ZERO
		if active:f=delta("ticket")
		var at0=pp+f+Vector2(0.,95.*(1.-u))
		place(at0)
		shim(-121,-47,242,128,PULP)
		center(STORE[INDEX[i]],-105,-9,210,21,TINT,"bold")
		ln(-101,32,101,32,EMBOSS)
		if used:center(TO[INDEX[i]]+"  已收",-113,61,226,19,SEA,"bold")
		else:center("牵引外签",-105,61,210,16,UMBER)
		restore()
		crease(at0+Vector2(0.,13.))
		if active:
			if area("ticket",pp,242,117):corner(at0.x-122,at0.y-49,244,128,MINT,19.,2.8)
			tie(cp+Vector2(0.,-18.),at0+Vector2(0.,79.),a,17.)
	else:
		center(["顺转","上提","外拉"][i],c.x-70,268,140,20,SUN,"bold")
		ln(c.x,282,c.x,312,BRONZE,2.3)
	var rot=.34*u if i==0 else -.088*u if i==2 else .0
	piece("docket20",i,cp+Vector2(4,8),360.,rot,fade(BACK,.56))
	piece("docket20",i,cp,360.,rot,Color("c5dacf") if used else Color.WHITE)
	optic_mark(cp+Vector2(-148.,0.),14,LIT if used else SUN,used)
	if h:orbit(cp,119,LIT)
	if not used:center(label,c.x-129,547,258,19,LIT if active else PALE,"bold")
func draw_state(v):
	env("docketlane20",.11)
	txt("会签留底",190,163,18,SUN,"bold")
	for i in 3:
		var p=Vector2(459.+346.*i,156.)
		circle(p.x-84,p.y,15.,MINT)
		optic_mark(p+Vector2(-84.,0.),11,MINT,true)
		txt(SIGN[i],p.x-53,p.y+7,20,LIT,"bold")
	ln(198,186,1402,186,fade(LIT,.38),1.4)
	for i in 3:
		if i!=v.leaf:box(i,v)
	if v.posted==7:
		center("三处的签收联，可以算几份独立的执行记录？",300,591,1000,24,PAPER,"heading")
		over_text("three","三份，各处都签了",309,680,428,false,not v.source)
		over_text("single","源头一份，签收分三处",826,680,486,v.source,not v.source)
	else:
		for i in 4:
			var p=Vector2(311.+326.*i,670.)
			var used=i<3 and v.posted&(1<<INDEX.find(i))
			var h=area("mouth"+str(i),p,285,127,v.leaf>=0 and not used)
			edge(p.x-141,p.y-55,282,110,28,fade(BACK,.92),LIT if h else BRONZE)
			edge(p.x-119,p.y+12,238,20,7,Color("030918"),LIT if h else LINE)
			if used:
				edge(p.x-91,p.y+14,182,13,4,MINT)
			center(TO[i] if i<3 else "监察院",p.x-125,p.y-10,250,22,LIT if h or used else PAPER,"bold")
			if h:arrow(p.x-101,p.y-18,MINT,.77)
	if v.leaf>=0:box(v.leaf,v)


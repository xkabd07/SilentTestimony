extends "res://ui/ink.gd"
# Five local printouts of the lost-link queue. The right answer is a
# disposition for every document, including the one not yet paid.
const EMPTY={"pick":0,"marks":[-1,-1,-1,-1,-1]}
const TYPES=["原联入账","附在原联后","暂未支付"]
const HUES=[Color("8fefe0"),Color("ebb378"),Color("adc4ff")]
const BLUE=Color("183350")
const SEAL=Color("a04230")
const CREAM=Color("fff4db")
var changed=-99.
var holding=false
var origin=Vector2.ZERO
var start_id=""

func active():
	return g.s.get("mode","")=="dial" and g.s.get("chapter","")=="083" and g.flow.active().has("cash25")

func total(cards,marks):
	var amount=0
	for i in cards.size():
		if marks[i]==0:amount+=int(cards[i][3])
	return amount

func valid(s,b):
	if s.get("mode","")!="dial":return true
	var t=s.temp
	if not b.has("cash25"):return not t.has("cash25")
	if not t.has("cash25"):return true # v0.24 has only the cursor on the ruler
	var x=t.cash25
	if not x is Dictionary or not x.get("marks") is Array or x.marks.size()!=5 or x.get("pick") not in [0,1,2,3,4]:return false
	for m in x.marks:
		if m not in [-1,0,1,2]:return false
	return t.get("n",-1)==total(b.cash25,x.marks)

func init(t):
	t.cash25=EMPTY.duplicate(true)
	t.n=0
	holding=false
	start_id=""
	changed=-99.

func disposition(cards,i):
	var row=cards[i]
	if row[0]=="":return 2
	for card in cards:
		if card[0]==row[0] and card[2]<row[2]:return 1
	return 0

func reject(cards,marks):
	if -1 in marks:return "还有没处理的票。选中露在夹外的票角，就能把那一张翻到上面。"
	for i in cards.size():
		var m=disposition(cards,i)
		if m==marks[i]:continue
		var lead="第 %d 联，"%[i+1]
		if m==2:return lead+"看看收款号那一栏。出纳把钱留出来，伤工就拿到了吗？"
		if marks[i]==2:return lead+"纸上有本人签收的时刻。核一下收款号，再决定该归到哪一摞。"
		if m==1:return lead+"还有一张收款号完全相同的票。两张票的签收时间一样，哪张先打出来？"
		return lead+"收款号得连着站名一起看。要把它当附件，得先有一张更早的同号收据。"
	return ""

func hint(deep=false):
	return "北站和南站各有一个 17 号。北站两联收款号相同，先打印的进账，后打印的附在它后面。" if deep else "把五张票逐一翻出来。先找有签收时间的，再看收款号和打印先后。金额相同也可能是两笔钱。"

func key(k):
	if k>=KEY_1 and k<=KEY_5:g.activate("paypick:"+str(k-KEY_1))
	elif k in [KEY_A,KEY_D,KEY_F]:g.activate("payfile:"+str([KEY_A,KEY_D,KEY_F].find(k)))
	elif k==KEY_R:g.activate("payreset")
	else:return false
	return true

func hand(id,p):
	start_id=id
	holding=id.begins_with("paypick:")
	origin=p

func up(id,dest):
	if holding and start_id==id and dest.begins_with("payfile:"):
		holding=false
		choose(id)
		choose(dest)
	else:
		holding=false
		if id==dest:choose(id)
	start_id=""

func choose(id):
	var t=g.s.temp
	var b=g.flow.active()
	if not t.has("cash25"):init(t)
	var a=t.cash25
	var part=id.get_slice(":",0)
	var i=int(id.get_slice(":",1))
	t.memo=""
	match part:
		"paypick","dec","inc":
			if part!="paypick":i=posmod(int(a.pick)+(1 if part=="inc" else -1),5)
			if i<0 or i>=5:return
			a.pick=i
			changed=g.time
			g.sound.fx("paper")
		"payfile":
			if i<0 or i>2:return
			var p=int(a.pick)
			a.marks[p]=i if a.marks[p]!=i else -1
			t.n=total(b.cash25,a.marks)
			g.sound.fx("stamp" if a.marks[p]>=0 else "paper")
		"payreset":
			init(t)
			g.sound.fx("paper")
		"submit":
			var err=reject(b.cash25,a.marks)
			if -1 in a.marks:t.memo=err
			elif err!="":g.cases.miss(err);return
			elif total(b.cash25,a.marks)==int(b.answer):
				g.s.log.append(["工伤互助台","三笔实付。北站 17 号的补打联随原件保存，九元预记留待支付。",g.s.loc])
				g.cases.say_after(b.done)
				return
		_:return
	g.checkpoint()

func draw(b,t):
	var a=t.get("cash25",EMPTY)
	var current=int(a.pick)
	var row=b.cash25[current]
	var m=int(a.marks[current])
	var tm=clampf((g.time-changed)/.29,0.,1.) if g.cfg.motion else 1.
	image_part("aidclaims25",Rect2(839,474,829,463),Rect2(0,0,1600,900))
	gradient(0,0,W,H,fade(DEEP,.94),fade(DEEP,.58))
	rect(0,700,W,200,fade(DEEP,.84))
	txt("旧港互助会    /    断网期间的收条",89,152,20,MINT,"bold")
	txt("哪几张能入账？",86,210,37,PAPER,"heading")
	right("已核    %d / 5"%[5-a.marks.count(-1)],1186,189,335,24,PALE,"bold")
	# Fanned tabs carry the classifications; bring a receipt up or drag
	# its corner directly into a pocket. There is no amount input.
	for i in 5:
		var x=133.+143.*i
		var j=int(a.marks[i])
		var y=242. if current==i else 263.
		var hot=hit("paypick:"+str(i),x,y,137,311.-y)
		var c=CREAM if current==i else HUES[j] if j>=0 else Color("b4c7d8")
		poly([Vector2(x,y+8),Vector2(x+9,y),Vector2(x+127,y),Vector2(x+137,y+10),Vector2(x+137,325),Vector2(x,325)],c)
		center("%02d   "%[i+1]+(["已计","附后","未付"][j] if j>=0 else "待核"),x,y+31,137,20,BLUE,"bold")
		if hot:ln(x+12,y+3,x+125,y+3,SEAL,4.)
	var fly=sin(tm*PI)
	var o=Vector2(465.-23.*fly,485.-7.*fly)
	g.draw_set_transform(o,-.023+.029*fly)
	rect(-352,-155,727,346,fade(DEEP,.7))
	rect(-362,-173,722,346,CREAM)
	for i in 17:
		var y=-150.+18.8*i
		disc(-337,y,4.2,Color("524841"))
		ln(-319,y,-319,y+8,Color("cfb697"),1.6)
	txt("工 伤 周 转 金",-289,-111,28,BLUE,"serif")
	right("第  %02d  联"%[current+1],132,-111,174,21,BLUE,"bold")
	ln(-287,-88,303,-88,BLUE,1.6)
	var signed=row[0]!=""
	for h in 3:
		var y=-41.+53.*h
		txt(["收款号","本人签收","本联打印"][h],-287,y,21,BLUE)
		txt(row[h] if row[h]!="" else "—",-158,y,24,BLUE if signed else SEAL,"bold")
	txt(str(int(row[3]))+" 元",155,-14,43,BLUE,"bold")
	var stamp=Color("22645d") if signed else SEAL
	frame(143,22,161,55,stamp,3.)
	center("已签收" if signed else "预记",143,59,161,23,stamp,"bold")
	ln(-286,96,304,96,Color("b4a387"),1.5)
	txt("领款人姓名已遮盖",-287,140,18,BLUE)
	right("待核" if m<0 else TYPES[m],53,140,246,22,SEAL if m<0 else BLUE,"bold")
	g.draw_set_transform(Vector2.ZERO)
	var dragging=holding and g.down==start_id and origin.distance_to(g.mouse)>11.
	for i in 3:
		var y=243.+138.*i
		var c=HUES[i]
		var hot=hit("payfile:"+str(i),919,y,601,118)
		rect(919,y,601,118,fade(DEEP,.87))
		if hot or i==m:rect(919,y,601,118,fade(c,.19))
		rect(919,y,4,118,c)
		txt(["A","D","F"][i],949,y+46,20,c,"mono")
		txt(TYPES[i],997,y+47,25,c,"bold")
		var ids=PackedStringArray()
		for j in 5:
			if a.marks[j]==i:ids.append("%02d"%(j+1))
		right("   ".join(ids),1208,y+45,281,21,PAPER,"mono")
		txt(["有签收，取同号里最早打印的一联","同一收款号补打的票，留作附件","只有预记，还没签收"][i],997,y+87,20,PALE)
	var amt=total(b.cash25,a.marks)
	txt("已计入    %d 元"%amt,953,695,27,SUN,"bold")
	txt("1 至 5 或左右键翻票。点右侧归档，再点一次撤回。",98,697,21,PAPER)
	pill("payreset","全部取回",1042,777,151,65)
	pill("submit","核对账目    ›",1217,777,285,65,true,true,23)
	if t.memo=="":fit("每次签收只有一个收款号。请核对站名、号数和打印时间。",97,816,888,22,PALE)
	else:para(t.memo,97,802,899,21,32,SUN,"ui",2)
	if dragging:
		var p=g.mouse
		rect(p.x-77,p.y-32,154,64,CREAM)
		center("第 %02d 联"%(int(start_id.get_slice(":",1))+1),p.x-77,p.y+7,154,21,BLUE,"bold")

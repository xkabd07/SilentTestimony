extends "res://world/worktop.gd"
# The dry side, the wet side, and a sealed handover. None identifies the
# origin of prior first aid. The evidence is the annotation, not the cloth.
const ORIGIN=Vector2(539,425)
const CAPTION=["隔潮双联","外衣与本人说明","螺瓣接诊夹"]
const POINTS=[
	[Vector2(470,385),Vector2(617,488)],
	[Vector2(661,588),Vector2(477,342)],
	[Vector2(536,412),Vector2(617,327)]]
const TRACE=[
	["朱角联    /    医疗值守处有本地收件记录。","青角联    /    另一处也留有收件记录。站外能否收到仍待核验。"],
	["袖口扣线松脱，布面有水。右侧干格里另存防务说明，签字在折面里。","防务席要求等待。纪行舟具名说明自己决定进入，外衣只作随身件留存。"],
	["夹背先翻出袁医官的见证副联。原诊疗页仍封着。","袁医官见纪行舟带回白序。接诊时已有敷护，前一手没有署名。"]]
const LABELS=[["朱角","青角"],["脱线","翻签"],["解扣","副联"]]
const ASK=["谁实际带回伤者？","站内哪处收到了求救？","谁作出进入的决定？"]
const ANSWER=[2,0,1]
const KEPT=["袁医官接救见证","两处本地收件回执","防务说明及本人签认"]
func begin():
	return init_state({"slot":1,"tour":0,"read":[0,0,0],"q":0,"unclaimed":false})
func done(v):return v.q==3
func receipt(v):
	return "站内回执、袁医官接救见证、本人签认分别留存。"+("敷护人一栏空着。" if v.unclaimed else "外发未确认。")
func react(v,op):
	var n=v.slot
	match op:
		"prev","next":
			var d=1 if op=="next" else -1
			v.tour+=d
			v.slot=posmod(n+d,3)
			return set_msg(v,op,CAPTION[v.slot]+"    /    "+["两处各留一角。","先查扣线，再看柜内折签。","只许取见证副联。"][v.slot],"tick")
		"detailA","detailB":
			var j=int(op=="detailB")
			if n!=0 and j==1 and not (v.read[n]&1):return false
			v.read[n]|=1<<j
			return set_msg(v,op,TRACE[n][j],"sleevefall" if n==1 and j==0 else "paper")
		"blank":
			if n!=2 or v.read[2]!=3:return false
			v.unclaimed=true
			return set_msg(v,op,"保留空栏。能看见在先的敷护，不能把名字从后来接手的人身上借来。","pencil")
		"cite":
			if done(v) or v.read[n]!=3:return false
			if ANSWER[v.q]!=n:
				var why=["回执只证明本地收件。没有人能在收件联上替医官确认接诊。","湿袖不能证明接救。本人说明中的决定，也不能代替收件回执。","副联能证明到院情形。进门之前的决定和发件权限都不在这张纸上。"]
				return set_msg(v,op,why[n],"fault")
			v.q+=1
			return set_msg(v,op,KEPT[v.q-1]+"已留存。"+("三项分开归档，站外收件仍待核验。" if done(v) else "下一项要查「"+ASK[v.q]+"」"),"link")
	return false
func hint(v,deep):
	if done(v):return "这三份记录各有用处。收进案卷后由当事人核对原签。"
	if deep:return "转到「"+CAPTION[ANSWER[v.q]]+"」，看过两处，再用这一联回答。"
	if v.read[v.slot]!=3:return "按左右贝柄换件。点物件上的小环，读出两处留痕。"
	return "对照右边的问题。可以用眼前的一联作答，也可以再转一格。"
func gesture(v,id,to,d,p):
	if id=="turn" or (id in ["prev","next"] and absf(d.x)>18.):return "next" if d.x<0 else "prev"
	if id=="detailA" or id=="detailB":return id
	if id=="cite" and p.x>1020.:return "cite"
	return super.gesture(v,id,to,d,p)
func filter_click(_v,id,_p):
	return "next" if id=="turn" else id
func spin(v):
	var amount=clampf(-delta("turn").x/255.,-.93,.93)
	var turn=tween_to("tour",v.tour)+amount
	orbit(ORIGIN,327,BRONZE,.62)
	for i in 3:
		var a=(i-1-turn)*TAU/3.-PI*.5
		var p=ORIGIN+Vector2.from_angle(a)*309.
		var c=MINT if v.read[i]==3 else SUN if i==v.slot else DIM
		g.draw_arc(ORIGIN,333,a-.34,a+.34,42,fade(c,.78),3.,true)
		for j in 2:
			var pt=ORIGIN+Vector2.from_angle(a+(j*2-1)*.154)*331.
			disc(pt.x,pt.y,5.5,DEEP)
			disc(pt.x,pt.y,3.7,MINT if v.read[i]&(1<<j) else LINE)
		var w=1. if i==v.slot else .77
		disc(p.x,p.y,20.*w,INK)
		circle(p.x,p.y,20.*w,c,1.6)
		center(str(i+1),p.x-21,p.y+6,42,17,c,"mono")
	var k=progress()
	var a1=1. if old.is_empty() or old.slot==v.slot else k
	var offset=Vector2(dragged.x,dragged.y*.25).limit_length(88.) if pressed=="turn" else Vector2.ZERO
	if a1<1.:
		var u=ORIGIN+Vector2(-112.*a1*signf(v.tour-old.tour),34.*a1)
		piece("shelter30",old.slot,u,553-86*a1,.06*a1,fade(Color.WHITE,1.-a1))
	var shift=offset+Vector2(134.*(1.-a1)*signf(v.tour-old.get("tour",v.tour)),34.*(1.-a1))
	var center_pt=ORIGIN+shift
	var w=547.-86.*(1.-a1)
	disc(center_pt.x,center_pt.y+17.,214.,fade(BACK,.27))
	piece("shelter30",v.slot,center_pt,w,.09*(1.-a1)+offset.x*.001,fade(Color.WHITE,.13+.87*a1))
	if v.slot==1 and v.read[1]&1:
		var u=progress() if old.has("read") and not old.read[1]&1 else 1.
		place(Vector2(472,334)+shift+Vector2(-80.,60.)*(1.-u),-.184,.92)
		shim(-119,-57,238,114,PULP)
		txt("限行     /    待命", -88,-16,20,TINT,"bold")
		ln(-97,-5,94,-5,EMBOSS)
		if v.read[1]&2:txt("纪行舟    具名", -74,30,22,SEA,"serif")
		else:poly([Vector2(-112,1),Vector2(115,1),Vector2(112,39),Vector2(-110,49)],Color("cecac1"))
		restore()
	if v.slot==2 and v.read[2]&1:
		var f=progress() if old.has("read") and not old.read[2]&1 else 1.
		place(Vector2(616,326)+shift+Vector2(0.,75.)*(1.-f),.142)
		shim(-119,-80,238,160,PULP)
		center("接救见证副联",-106,-39,212,21,TINT,"bold")
		ln(-97,-25,97,-25,EMBOSS,1.4)
		center("袁医官",-96,49,192,21,SEA,"serif")
		restore()
	if v.slot==0:
		place(center_pt+Vector2(-17,-54),-.35)
		center("本地收件",-74,6,148,19,TINT,"bold")
		restore()
		place(center_pt+Vector2(12,46),-.35)
		center("本地收件",-74,6,148,19,JADE,"bold")
		restore()
func draw_state(v):
	env("dryspool30",.035)
	gradient(1035,0,565,900,fade(DEEP,.17),fade(BACK,.73),true)
	area("turn",ORIGIN,547,535)
	spin(v)
	for j in 2:
		var n=int(v.slot)
		if n!=0 and j==1 and not v.read[n]&1:continue
		var p=POINTS[n][j]
		var q=Vector2(300,295) if j==0 else Vector2(753,548)
		if n==1:q=Vector2(733,547) if j==0 else Vector2(317,303)
		if n==2:q=Vector2(310,482) if j==0 else Vector2(723,239)
		var lit=bool(v.read[n]&(1<<j))
		var c=LIT if lit else SUN
		tie(p,q,c,6.)
		var id="detailA" if j==0 else "detailB"
		if mark(id,p,42,lit):c=PAPER
		note_on(q,LABELS[n][j],83,c)
		area(id,q,88,47)
	for j in 2:
		var p=Vector2(119+842*j,425)
		var h=area(["prev","next"][j],p,108,75)
		arrow(p.x,p.y,INK,1.56,j==0)
		if h:circle(p.x,p.y,38,LIT,2.5)
	txt("干柜     /     %02d"%int(v.slot+1),1107,145,18,MINT,"bold")
	txt(CAPTION[v.slot],1105,193,33,PAPER,"heading")
	ln(1108,217,1521,217,fade(PALE,.6),1.2)
	var n=v.slot
	for j in 2:
		var have=bool(v.read[n]&(1<<j))
		var y=258.+95.*j
		dia(1112,y-7,5.5,LIT if have else SUN,have)
		if have:para(TRACE[n][j],1130,y,389,19,28,PAPER,"ui",3)
		else:txt(["第一处待看","第二处待看"][j],1130,y,18,PALE)
	if n==2 and v.read[2]==3:
		over_text("blank","敷护人    /    "+("空栏已保留" if v.unclaimed else "_________"),1100,453,421,v.unclaimed)
	for j in range(3):
		var color=MINT if j<v.q else SUN if j==v.q else DIM
		var p=Vector2(1127.+j*182.,510.)
		if j>0:ln(p.x-159,p.y,p.x-23,p.y,fade(color,.57),1.5)
		optic_mark(p,14,color,j<v.q)
	if not done(v):
		fit(ASK[v.q],1103,573,430,27,SUN,"heading")
		if v.read[n]==3:
			route_tag("cite","用这份记录回答",Vector2(1310,654),365)
		else:txt("读齐两处再引用",1106,649,21,DIM)
	else:
		for j in 3:txt("◇   "+KEPT[j],1102,566+j*44,22,LIT,"bold")
	footer_placard(v)
func footer_placard(v):
	var q=Vector2(538,709)
	note_on(q,"轻拨转盘    /    "+CAPTION[v.slot],303,LIT)


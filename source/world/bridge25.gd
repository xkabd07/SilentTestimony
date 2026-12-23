extends "res://ui/ink.gd"
# The two cases share a desk and diverge after the application.
# A local receipt, a completed review and a valid signal are three facts.
const NAVY=Color("0c1832")

func devices(id,r,shade):
	g.draw_set_transform(r.position,0.,r.size/Vector2(1860.,846.))
	var s=g.s
	var b=g.flow.active()
	var at=int(b.get("shore25",-1))
	var t=g.flow.char_time if g.cfg.motion else 4.
	var open=s.get("ev",{}).keys()
	open.append(s.get("temp",{}).get("pending",""))
	if id in ["hengroom25","checkin25"] and s.get("clock","")=="夜间":
		rect(0,0,1860,846,fade(Color("0a1d50"),.35))
		gradient(0,0,1860,455,fade(Color("051c43"),.46),fade(NAVY,0.))
	if id=="spares25":
		var branch=b.get("spares25","")
		var past=at>=23 and s.mode=="talk" and (b.type!="cross" or b.get("hit",[])==s.dialogue)
		var label={"00":"库钥   /   领用记录","01":"回收柜   /   交接","10":"晚班   /   人工复核","11":"工具盒   /   归还"}.get(branch,"北岸备件库")
		center(label,742,362,394,21,shade*LIT,"bold")
		ln(765,377,1113,377,shade*LINE)
		var value="当班工位"
		if branch=="11":value="入账    18:09" if not past else "归还    17:51"
		if branch=="10":value="窗口收件    16:50" if past else "晚班入口"
		if branch=="00":value="出槽记录已核" if past else "核对班次"
		if branch=="01":value="待核原件" if past else "回收柜存联"
		center(value,740,433,395,28,shade*SUN,"heading")
		if branch=="00" and at>=24:
			var tx=g.tex(id)
			for k in 2:
				var p=Vector2(245.+88*k,399.-58*k)
				if t<.33+.19*k:continue
				g.draw_texture_rect_region(tx,Rect2(p-Vector2(20,25),Vector2(40,50)),Rect2(138,374,40,50),shade)
				disc(p.x,p.y+23,4.,MINT)
	elif id=="checkin25":
		var worn="watch" in open
		var done=at>=3 or "watch" in s.get("ev",{})
		var taking=s.mode=="talk" and s.temp.get("pending","")=="watch"
		for j in 2:
			var x=647.+j*394.
			var y=396.+j*14.
			var label=["异议复核","现勘许可"][j]
			var value=["已收件" if "appeal" in open or at>=3 else "查回执","冻结" if "permit" in open or at>=1 or (at==0 and s.line>=7) else "查状态"][j]
			center(label,x,y,155,16,shade*LIT,"bold")
			ln(x+12,y+13,x+143,y+13,shade*LINE)
			center(value,x,y+48,155,23,shade*(MINT if not j else SUN),"bold")
		if "before" in open:txt("38",277,454,34,shade*PAPER,"mono")
		if at<=3:
			var n=1. if done else .12
			if taking:n=.90*smoothstep(.0,.93,t)+.10*smoothstep(1.36,1.79,t)
			var center_=Vector2(1512,445)
			g.draw_arc(center_,119.,-PI*.5,-PI*.5+TAU*n,72,shade*Color("74dcff") if done or worn else shade*SUN,5.,true)
			if taking or done:
				rect(1410,555,203,43,fade(NAVY,.94))
				center("已签到" if n>=.998 else "正在校准",1410,584,203,21,shade*PAPER,"bold")
		if at==0 and int(s.line)==1:
			rect(1313,287,392,68,fade(NAVY,.95))
			center("风险分   62    /    09:00 前签到",1313,330,392,23,shade*SUN,"bold")
	elif id=="riverfish25":
		var valid=s.mode=="talk" and at==6
		var sign=valid or "gate" in open
		ln(731,453,980,453,shade*LINE,1.35)
		center("市集   /   通行",723,440,268,20,shade*LIT,"bold")
		if valid:
			arrow(970,479,shade*SUN,1.16)
			center("货车去南匝道",723,488,236,23,shade*SUN,"bold")
		else:center("上层车道封闭" if sign else "临时改道",723,488,268,23,shade*SUN,"bold")
		if "right" in open:
			for j in 8:disc(229+18*j,405.,3.44,shade*Color("277478"))
		if "warn" in open:
			for j in 2:
				ln(1678+34*j,454,1689+34*j,454,shade*Color("354c64"),1.4)
				ln(1681+34*j,465,1692+34*j,465,shade*Color("354c64"),1.4)
	elif id=="hengroom25":
		for j in 2:
			var x=558.+j*447.
			center(["运送登记","设备维护"][j],x,302,295,22,shade*PAPER,"bold")
			var detail="W-71   /   预填" if "fast" in open else "转运副联"
			if j:detail="三号   /   待查" if "power" in open else "夜班报修"
			center(detail,x,353,295,25,shade*(SUN if j else MINT),"heading")
	g.draw_set_transform(Vector2.ZERO)

func speak(s,x=1124,z=1.086):
	if s.who in ["n","s"]:return
	g.stage.portrait(s.who,s.mood,x,true,z,957)

func view(key,x,y,z,cy=.427):
	g.stage.shore().drawing(key,x,y,z,cy)

func room(k,z=1.,x=.5,y=.5):
	exhibit25("roomservice25",k,Rect2(0,0,W,H),z,Vector2(x,y))

func door(i,t,u):
	var c=g.stage.directing
	if i in [1,2]:
		room(1,1.163+.067*u if i==1 else 1.443+.078*u,.517,.491)
		return
	if i==3:
		var q=smoothstep(.06,.92,t)
		draw_tex("staystep25",0,-112,1600,900)
		rect(0,788,1600,112,NAVY)
		if q<1.:
			var dx=q*807.
			image_part("roomservice25",Rect2(851,10,401,451),Rect2(-dx,0,801,900))
			image_part("roomservice25",Rect2(1252,10,401,451),Rect2(800+dx,0,800,900))
		if q<.9:return
		c.loc=Rect2(0,-112,1600,900)
	elif i==4:
		draw_tex("staystep25",-727.-52.*u,-1108.-34.*u,3061.+78.*u,1722.+44.*u)
		rect(0,614.+10.*u,W,296,NAVY)
		ln(457,454,1002,435,fade(MINT,.86),2.3)
		rect(423,630,765,67,fade(NAVY,.94))
		center("岗位调令     /     凭工作证核对签发站",427,671,743,24,LIT,"bold")
		return
	elif i==5:c.draw_cel("staystep25",.637,.294,1.879+.026*u,.403)
	else:c.draw_cel("staystep25",.568,.331,1.43-.113*u,.437)
	if not g.cfg.motion or g.shell.panel!="":return
	if g.stage.acting.blink_at("x"):
		for region in [Rect2(966,248,91,48),Rect2(1090,234,85,52)]:
			c.pose_layer("staystep25speech",region)
	if g.stage.acting.utter("x"):c.pose_layer("staystep25speech",Rect2(1051,338,76,42))

func lodging(s,i,t,u):
	if i==0:room(0,1.049+.045*u,.509,.461)
	elif i in [1,2,3,4,5,6]:door(i,t,u)
	elif i==9:room(2,1.21+.071*u,.456+.143*u,.441)
	elif i==13:
		room(3,1.284+.081*u,.622-.109*u,.518)
	elif i in [10,11,12]:
		room(3,1.083+.025*u,.591,.519)
		speak(s,411 if i==11 else 1180,1.09)
	else:
		room(0,1.054+.042*u,.591,.442)
		speak(s,428 if i==7 else 1164,1.037)

func handset(s,label,t):
	gradient(0,335,W,262,fade(NAVY,.0),fade(NAVY,.94))
	rect(0,597,W,303,fade(NAVY,.94))
	center(label,365,463,870,24,PAPER,"heading")
	var lively=g.cfg.motion and g.stage.acting.utter(s.who)
	for k in 57:
		var q=sin(PI*k/57.)
		var m=3.+q*(23.+17.*cos(2.52*k+t*5.))* (1. if lively else .25)
		var x=297.+18*k
		ln(x,551.-m,x,551.+m,LIT,3.)

func scene(s,b,i,t,u,part):
	var left=s.who=="b"
	if b.has("spares25"):
		var branch=b.spares25
		if b.type=="cross":return false
		if part==21 and i==0:
			var k={"00":.158,"01":.815,"10":.853,"11":.509}[branch]
			view("spares25",k,.536,2.05+.139*u)
		elif part>=24 or part==23 and b.type=="talk":
			view("spares25",.188 if branch=="00" else .846 if branch in ["10","01"] else .5,.56,1.534+.081*u)
		else:
			view("spares25",.598 if left else .387,.411,1.385+.026*u)
			speak(s,443 if left else 1186,1.062)
		return true
	if part in [2,5,11]:
		for entry in b.spots:
			if s.dialogue!=entry.lines:continue
			var id="checkin25" if part==2 else "riverfish25" if part==5 else "hengroom25"
			var x=entry.at[0]
			view(id,x,entry.at[1],(2.143 if entry.id not in ["watch","warn"] else 2.433)+.087*u)
			speak(s,336 if x>=.5 else 1252,1.068)
			return true
		return false
	match part:
		0,1,3,10:
			if part==0 and i in [0,1]:
				view("checkin25",.811,.473,2.029+.093*u)
			elif part==0 and i==5:
				view("checkin25",.392,.574,2.273+.079*u)
			elif part==10 and i==0:
				view("checkin25",.479,.553,1.414+.062*u)
			elif part==10 and i==4:
				view("hengroom25",.155,.569,2.326+.131*u)
			else:
				view("checkin25",.567 if left else .364,.383,1.438+.05*u)
				speak(s,441 if left else 1154,1.169 if part==0 and i in [4,6,7] else 1.043)
		4,6:
			if part==4 and not i:view("riverfish25",.58-.111*u,.386,1.091+.141*u)
			elif part==4 and i==4:view("riverfish25",.327,.559,2.28+.157*u)
			elif part==6 and i==2:view("riverfish25",.464,.535,2.325+.128*u)
			else:
				var vendor=s.who=="小贩"
				view("riverfish25",.692 if vendor or left else .389,.491,1.453+.075*u)
				speak(s,426 if left or vendor else 1138,1.108 if vendor else 1.036)
		7:lodging(s,i,t,u)
		8:
			var entrust=s.flags.get("057.soup",0)==1
			room(3 if entrust else 2,1.108+.018*u,.601,.503)
			speak(s,436 if left else 1197,1.102)
		9:
			if not i:room(1,1.285+.035*u,.769,.664)
			else:
				room(3,1.164+.054*u,.54-.044*u,.484)
				if i in [2,4]:handset(s,"纪行舟   /   通讯中",t)
				elif left:speak(s,401)
		12,13:
			view("hengroom25",.477 if left else .553,.449,1.289+.032*u)
			if part==13 and i in [0,1,3]:handset(s,"江北站   /   站务转接" if not i else "许禾   /   候车厅",t)
			elif part==13 and i==4:
				var card=Rect2(346,144,908,511)
				rect(0,0,W,H,fade(NAVY,.60))
				exhibit25("roomservice25",3,card,1.67+.112*u,Vector2(.714,.469))
				g.draw_rect(card,fade(MINT,.74),false,1.5)
				rect(346,144,908,52,fade(NAVY,.92))
				txt("随身智核    /    本地留存    ·    南岸送货坡",372,178,21,PAPER,"bold")
			else:speak(s,437 if left else 1131)
		_:return false
	return true

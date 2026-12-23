extends "res://ui/ink.gd"
# A receipt, a physical reading and a ruling carry different dates.
# The last cel is reachable only on the intercepted route, never in the
# conventional route's gallery or evidence tray.
const NIGHT=Color("0c1f36")
const AQUA=Color("81ede3")
const PEACH=Color("ffcf8c")

func album(age):
	var v=age if g.cfg.motion else 6.
	var k=0 if v<2.4 else 2 if v<4.9 else 1
	var u=smoothstep(.0,2.4,v-[.0,4.9,2.4][k])
	exhibit25("foursleeves25",k,Rect2(0,0,W,H),1.012+.024*u,Vector2(.51,.52))

func memory(n,t,u):
	if n==2:
		# Stay on the notch while the text is on screen. The full drawing
		# is available in the album without the bottom subtitle.
		rect(0,0,W,H,NIGHT)
		var frame=Rect2(143,0,1314,740)
		gradient(0,0,146,740,NIGHT,Color("4d535e"),true)
		gradient(1454,0,146,740,Color("4d535e"),NIGHT,true)
		exhibit25("foursleeves25",2,frame,1.+.012*u,Vector2(.453,.722))
		return
	var z=1.025+.043*u if n==0 else 1.008+.02*u
	exhibit25("foursleeves25",n,Rect2(0,0,W,H),z,Vector2(.58,.42) if n==1 else Vector2(.473,.491))
	if n==3 and g.cfg.motion:
		var x=229.+90.*smoothstep(.0,2.7,t)
		gradient(x,80.,94.,545.,fade(PAPER,.065),fade(PAPER,.0),true)

func room(pic,x=.5,y=.47,z=1.14):
	g.stage.shore().drawing(pic,x,y,z,.428)

func receipt(t,incoming,local):
	var y=191.+14.*(1.-smoothstep(.0,.25,t))
	var x=338.
	rect(x,y,924,396,fade(NIGHT,.969))
	txt("宁川     /    跨站查收",x+49,y+63,23,LIT,"bold")
	for i in 2:
		var a=y+152.+128.*i
		var col=AQUA if not i else PEACH
		ln(x+48,a-51,x+878,a-51,LINE,1.4)
		txt("死亡通告" if not i else "姓名更正",x+49,a,28,PAPER,"heading")
		txt("宁川发出" if not i or local else "等待发出",x+261,a,22,col)
		txt("外站已收" if not i else "回执未到",x+503,a,22,col)
		var v=1. if not i else .18 if local else 0.
		var fraction=v*smoothstep(.0,1.0,t)
		ln(x+272,a+26,x+577,a+26,PALE,1.5)
		if fraction>.0:ln(x+272,a+26,x+272+305*fraction,a+26,col,3.)
		disc(x+272,a+26,5.,col)
		circle(x+577,a+26,5.,col,1.4)
		center("委任已停用" if not i else "待裁定",x+660,a+12,204,24,col,"bold")
	if incoming:txt("外站回传的是上一次的签收时间。",x+48,y+362,21,LIT)

func transfer(t):
	rect(194,174,1212,431,fade(NIGHT,.966))
	txt("袁长顺    /    就医经过",248,241,29,PAPER,"heading")
	var z=clampf(t/.92,.0,1.)
	for j in 4:
		var x=370.+j*277.
		var cl=PEACH if j==0 else AQUA if j!=3 else LIT
		center(["03.21","03.22","03.22","03.24"][j],x-116,313,232,20,cl,"mono")
		center(["22:40","08:10","08:26","03:17"][j],x-116,368,232,37,PAPER,"mono")
		if j<3:ln(x+14,406,x+263,406,LINE,2.0)
		circle(x,406,7.,cl,2.2)
		if z*3.5>=j:disc(x,406,4.,cl)
		center(["医师申请转院","东门开锁","急诊接车","签发死亡证明"][j],x-124,459,248,25,PAPER,"bold")
	ln(248,498,1351,498,LINE)
	txt("医护在监区就开始施救。接车联只记病人到医院的时间。",251,558,24,LIT)

func clothes(n,i,s,t,u):
	if n==13 and i==0:
		memory(1,t,u)
		return
	if n==11 and i==3:
		memory(0,t,u)
		return
	var closeup=s.who=="证人许禾" or n==11 and not i
	room("returnward",.738 if closeup else .473,.463,1.54+.041*u if closeup else 1.18+.036*u)
	if s.who=="证人许禾":g.stage.portrait(s.who,s.mood,668,true,1.126,937)
	elif s.who!="n":g.stage.shore().south().show(s,1039)
	elif n==11 and i==0:
		rect(218,442,517,121,fade(NIGHT,.94))
		center("遗物窗口   /   封号待复核",220,515,513,27,PEACH,"bold")

func platform(s,i,t,u):
	if i==0:
		room("eastgate25",.369,.434,1.19+.064*u)
		rect(0,0,W,H,fade(Color("352450"),.28))
		return
	# The coach is still at the platform. Passengers see only the
	# stationary coast until the last utterance. Frame faces above
	# the handoff, then cut down to the sealed letter when it slips.
	if i in [2,3,5,6,7]:
		var c=g.stage.directing
		if i==7:
			var r=smoothstep(.0,1.94,t) if g.cfg.motion else 1.
			c.draw_cel("eastpair25",lerpf(.482,.5,r),lerpf(.56,.53,r),lerpf(1.148,1.058,r),.432)
			var edge=c.at(.420+.026*r,.746-.015*r)
			if r<.94:disc(edge.x,edge.y,3.4,fade(PAPER,.58*sin(PI*r)))
		else:
			var left=i==3 or i==5
			c.draw_cel("eastpair25",.299 if left else .748,.361,1.79+.031*u,.465)
		return
	g.stage.layer.through_glass(0.,Color.WHITE)
	if i==4:
		var x=394.-80.*smoothstep(.0,.53,t)
		rect(x,198,878,279,fade(NIGHT,.96))
		txt("三合口    /    五月预约",x+52,267,23,AQUA,"bold")
		txt("皋兰",x+54,349,48,PAPER,"heading")
		ln(x+245,288,x+245,422,LINE)
		for j in 3:
			txt("护照   0"+str(j+1),x+287,306+j*55,24,PAPER)
			right("待核收件时间",x+493,306+j*55,312,22,PEACH)

func docket(id,pos,t):
	var source={
		"transfer":["外发存根","闻庭川","姓名取自随身证件","验锚栏空白"],
		"verdict":["独立复核令","袁长顺","撤销指认  /  撤销候审","延误另案调查"],
		"dissent":["深井送达的异议","闻庭川","本人已到场  /  异议在案","未登记死亡"],
		"trap":["仓库预审","袁长顺","撤回指认","未批准羁押"],
		"custody":["双地保全","G7-11832-114","宁川封存  /  仅限调阅","内封未启"],
		"rules":["家属阅卷申请","袁长顺","就医延误已受理","赔偿尚未裁定"],
		"new":["更正存根","许荫","恢复姓名  /  已发更正","外站回执未到"]
	}.get(id,[])
	if source.is_empty():return
	var where=g.stage.directing.at(pos[0],pos[1])
	var panel_x=clampf(where.x-278.,123.,907.)
	var y=clampf(where.y-303.,169.,258.)+23.*(1.-smoothstep(.0,.37,t))
	rect(panel_x,y,564,263,fade(NIGHT,.96))
	corner(panel_x,y,564,263,LIT,12,1.7)
	txt(source[0],panel_x+35,y+56,21,AQUA,"bold")
	right(source[1],panel_x+270,y+56,254,22,PAPER,"bold")
	ln(panel_x+36,y+80,panel_x+528,y+80,LINE)
	txt(source[2],panel_x+37,y+145,28,PAPER,"heading")
	txt(source[3],panel_x+37,y+219,24,PEACH)
	if where.y>y+285:ln(panel_x+278,y+263,where.x,where.y,AQUA,1.7)

func scene(s,b,house,i,t,u,part):
	var safe=b.get("intercept25",false)
	var f=g.stage.shore().south()
	var speaker=s.who
	var outside=speaker in ["b","证人许禾","袁小汀","许荫"]
	if b.type=="field":
		for o in b.spots:
			if o.lines!=s.dialogue:continue
			if o.id=="clinic":
				room(house,.444,.54,1.48)
				transfer(t)
				return true
			if o.id in ["sendfix","oldrole","juris"]:
				room(house,o.at[0],o.at[1],1.87+.05*u)
				receipt(t,o.id=="oldrole",false)
				return true
			if o.id=="clothes":
				memory(0,t,u)
				return true
			var pos=o.at
			room(house,pos[0],pos[1],1.99+.048*u)
			if o.id=="contact" or o.id=="body":
				identity(t,safe)
			else:docket(o.id,pos,t)
			return true
		return false
	if safe:
		if part==3:
			if i==7:memory(3,t,u)
			else:noodles(s,i,u,true)
			return true
		if part==0 and i==3 or part==2 and i==1:
			room("signedpalm",.707,.518,1.894+.04*u)
			identity(t,true)
		else:
			room("signedpalm",.409 if outside else .61,.449,1.226+.04*u)
			f.show(s,468 if outside else 1091,1.116 if i==1 else 1.039)
		return true
	if part==0 and i==0:
		memory(0,t,u)
	elif part<=3:
		room("signedpalm",.712 if part==0 and i in [4,5] else .324 if outside else .524,.486,1.48+.038*u if part==0 else 1.153+.037*u)
		if part==0 and i==4:
			rect(374,292,903,237,fade(NIGHT,.96))
			txt("衣物辨认",437,382,24,AQUA)
			txt("许荫",438,463,39,PAPER,"heading")
			ln(786,337,786,480,LINE)
			txt("对外死亡通告",859,382,24,PEACH)
			txt("闻庭川",860,463,39,PAPER,"heading")
		elif part==1:
			rect(327,318,945,194,fade(NIGHT,.951))
			var sent=int(s.flags.get("060.steer",0))==1
			txt("放行令    /    正本下落",385,392,22,LIT)
			txt("第二趟车送抵医院" if sent else "东门留存，医院收到副本",385,460,32,PAPER,"heading")
		else:f.show(s,508 if outside else 1026,1.12 if speaker=="证人许禾" else 1.062)
	elif part in [4,5]:
		if part==5 and i==4:memory(2,t,u)
		else:noodles(s,i,u,false)
	elif part in [7,9,10]:
		room("crossdesk20",.41 if i==0 else .623,.441,1.21+.036*u)
		if part==7 and i in [0,1,5] or part==9 and i==0 or part==10 and i in [0,1]:
			receipt(t,part==7,part!=7)
		else:f.show(s,590 if speaker=="值班档案员" else 1094,1.109)
	elif part in [11,13,14]:clothes(part,i,s,t,u)
	elif part==15:platform(s,i,t,u)
	else:return false
	return true

func noodles(s,i,u,opened):
	var x=.734 if s.who=="袁小汀" else .376 if s.who=="b" else .527
	room("riverstove25",x,.47,(1.58 if s.who=="袁小汀" else 1.22)+.043*u)
	if not opened:rect(0,0,W,H,fade(NIGHT,.263))
	if s.who=="n":return
	g.stage.shore().south().show(s,911 if s.who in ["袁师傅","袁长顺","j"] else 595,1.13 if s.who=="袁小汀" else 1.073)

func identity(t,live):
	var h=288.
	var y=208.+11.*(1.-smoothstep(.0,.43,t))
	rect(401,y,801,h,fade(NIGHT,.962))
	txt("当面验锚    /    本人同意" if live else "法医验锚    /    双人见证",451,y+59,24,PAPER,"bold")
	for j in 2:
		var cy=y+123+j*67
		ln(451,cy-36,1149,cy-36,LINE,1.4)
		txt("许荫" if j==0 else "闻庭川",455,cy+7,24,LIT)
		txt("摘要和写入次数" if not live else "身份摘要",634,cy+7,22,LIT)
		if t>=.19+.223*j:right("相符" if j==0 else "不符",957,cy+7,184,25,AQUA if j==0 else PEACH,"bold")
	txt("只读     /     未新增写入",455,y+253,19,LIT)

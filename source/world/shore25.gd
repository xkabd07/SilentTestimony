extends "res://ui/ink.gd"
var fleet
var review_branch
var south_unit
var visit_unit
var escort_unit
var relay_unit
var canal_unit
var return_unit

func farewell():
	if not return_unit:return_unit=preload("res://world/farewell25.gd").new(g)
	return return_unit

func canal():
	if not canal_unit:canal_unit=preload("res://world/canal25.gd").new(g)
	return canal_unit

func relay_room():
	if not relay_unit:relay_unit=preload("res://world/rainrelay25.gd").new(g)
	return relay_unit

func escort():
	if not escort_unit:escort_unit=preload("res://world/escort25.gd").new(g)
	return escort_unit

func visit():
	if not visit_unit:visit_unit=preload("res://world/visit25.gd").new(g)
	return visit_unit

func south():
	if not south_unit:south_unit=preload("res://world/frost25.gd").new(g)
	return south_unit

func bridge():
	if not review_branch:review_branch=preload("res://world/bridge25.gd").new(g)
	return review_branch

func motor():
	if not fleet:fleet=preload("res://world/northline25.gd").new(g)
	return fleet

# Ningchuan. In historic observations, the live view is only a registration
# surface for the recorded path. It must not grow present-day scuff marks.
func drawing(art,x,y,z,ty=.444):
	var c=g.stage.directing
	c.draw_cel(art,x,y,z,ty)
	g.stage.room_fx(art,c.loc)

func equipment(id,r,shade):
	g.draw_set_transform(r.position,0.,r.size/Vector2(1860.,846.))
	if id in ["canalpressure25","canalrepair25","canaltest25","quayshuttle25"]:
		canal().equipment(id,shade)
		g.draw_set_transform(Vector2.ZERO)
		return
	if id in ["brakerack25","baycorrect25","trainingshell25","northdepot25"]:
		motor().equipment(id,shade)
		g.draw_set_transform(Vector2.ZERO)
		return
	var s=g.s
	var t=g.flow.char_time if g.cfg.motion else 3.6
	var sec=g.stage.scene_age if g.cfg.motion else 2.
	if id=="baycourt25":
		if s.get("chapter","")=="058":
			var signed=int(g.flow.active().get("shore25",-1))>=12 or int(s.get("line",0))>=7
			center("临时审理   /   南岸",226,450,206,16,shade*LIT)
			center("等候送达" if signed else "听证中",226,493,206,23,shade*SUN,"bold")
			g.draw_set_transform(Vector2.ZERO)
			return
		var released=s.get("chapter","")=="054" and (s.get("flags",{}).has("054.appeal") or int(g.flow.active().get("shore25",-1))==9)
		center("探视   /   分值变更" if not released else "临时许可",229,449,202,16,shade*LIT,"bold")
		ln(248,462,407,462,shade*LINE,1.2)
		center("限制通行" if not released else "准予探视",229,495,202,23,shade*(SUN if not released else MINT),"heading")
		for j in 7:
			ln(656,460+8*j,731-14*(j%3),460+8*j,shade*Color("ae9076"),1.)
		for j in 3:
			ln(1081+86*j,521,1124+86*j,521,shade*Color("9b6f57"),1.5)
		var k=fposmod(sec*.45,1.)
		ln(1525+50*k,472,1525+50*k,480,shade*(MINT if released else SUN),2.8)
		for j in 9:
			var x=460+90*j+sin(sec*.67+j*9)*17.
			ln(x,334.+j%3*6,x+32,334.+j%3*6,fade(shade*PAPER,.65),1.2)
	if id=="seaclerk25":
		if s.get("chapter","")=="059":
			var arrival=int(g.flow.active().get("shore25",-1))>5 or int(s.get("line",0))>=5
			center("异议窗口    /    本人陈述",701,409,320,19,shade*LIT)
			center("已送达" if arrival else "等候送件",703,465,320,30,shade*(MINT if arrival else SUN),"heading")
			g.draw_set_transform(Vector2.ZERO)
			return
		var pending=s.get("chapter","")=="054" and int(g.flow.active().get("shore25",-1)) in [0,1,4]
		var seen=s.get("ev",{}).has("recalc") or s.get("temp",{}).get("pending","")=="recalc"
		center("候审   /   正在叫号" if pending else "门岗    /    今日更新",701,409,320,19,shade*LIT)
		center("36      37" if pending else "旧址沿用" if seen else "原羁押地",703,465,320,30,shade*SUN,"heading")
		for j in 3:
			var glow=.5+.34*sin(sec*3.-j*1.34)
			disc(1375+j*24,478,5.3,fade(shade*PAPER,glow))
	if id=="wardturn25":
		var route=g.flow.active().get("door25","")
		var sent=route=="10" and int(g.flow.active().get("shore25",-1))>=22
		var visiting=route=="" and s.get("mode","")=="talk" and int(s.get("line",0))==6
		var admitted=visiting and t>.72
		center("夜护车" if route=="10" else "城建台" if route=="11" else "探视闸",495,298,109,17,shade*LIT,"bold")
		ln(508,315,590,315,shade*LINE,1.1)
		var status="已放行" if admitted else "验牌" if visiting else "东侧门"
		if route=="10":status="18:19" if sent else "回叫"
		if route=="11":status="47 乙"
		center(status,495,367,109,22,shade*(MINT if admitted else SUN),"bold")
		for j in 3:
			var rad=[15.,25.,12.][j]
			var p=[Vector2(685,337),Vector2(701,400),Vector2(720,460)][j]
			var flash=.22+.49*pow(maxf(.0,sin(sec*2.7-j*.71)),2.) if route=="00" else .23
			disc(p.x,p.y,rad,fade(Color("fff8c5"),flash))
			if route=="11" and j==1:
				var y=p.y+rad*(.89 if not g.cfg.motion else sin(t*2.85))
				ln(p.x-38,y,p.x+38,y,shade*MINT,2.)
			if not admitted or j>0:continue
			ln(844,309,876,309,MINT,6.)
			g.draw_arc(Vector2(550,490),29.,-.5,5.8,48,MINT,3.,true)
		if route=="00":
			# Trial fog covers the glass, never the interaction prompts.
			for j in 4:
				var y=301+j*63+12.*sin(sec*.68+j)
				gradient(739,y,625,100,fade(PAPER,0.),fade(PAPER,.24))
				gradient(739,y+100,625,39,fade(PAPER,.24),fade(PAPER,0.))
	if id=="drywell25":
		if s.get("chapter","")=="052":
			center("11",519,310,46,23,shade*MINT,"mono")
			ln(531,331,555,331,shade*LINE,1.2)
			center("04",519,367,46,22,shade*PAPER,"mono")
			for j in 3:
				var alpha=.5+.35*sin(sec*1.32-1.4*j)
				ln(534,390+j*7,552,390+j*7,fade(shade*MINT,alpha),2.1)
		else:
			for j in 8:
				ln(1468+j*3.6,378,1465+j*3.6,386,shade*Color("9d4335"),1. if j%3 else 2.)
		for j in 6:
			var x=623+46*j
			ln(x,609,x,655,fade(shade*LIT,.35+.18*sin(sec*2.2-j*.88)),1.5)
		if g.cfg.motion:
			for j in 12:
				var k=fposmod(sec*.68+j*.16,1.)
				var x=606.-k*293. if j<6 else 952.+k*630.
				var y=643.+j*5.+sin(k*8.+j)*5. if j<6 else 507.-float(j-5)*15.+sin(k*6.+j)*12.
				ln(x,y,x+24.+j,y-3,fade(shade*Color.WHITE,.61*sin(k*PI)),1.3)
	if id=="warmalley25":
		txt("今 日   /   漕善里",1162,442,21,shade*MINT,"bold")
		ln(1162,455,1526,455,shade*LINE,1.2)
		txt("无水害",1162,512,35,shade*PAPER,"heading")
		right("预计降雨",1348,489,174,20,shade*LIT)
		right("0 mm",1348,520,174,26,shade*SUN,"mono")
		for j in 3:
			var paper=[Vector2(1793,382),Vector2(1767,462),Vector2(1803,530)][j]
			for k in 4:ln(paper.x,paper.y+k*7,paper.x+28-(5 if k==3 else 0),paper.y+k*7,shade*Color("955740"),1.2)
		for j in 11:
			var x=541+29*j+sin(sec*.67+j*17)*13.
			var y=604+sin(sec*1.7+j*3)*9.
			ln(x,y,x+18+8*sin(sec+j),y,fade(LIT,.56),1.61)
		var measure=s.get("mode","")=="talk" and s.temp.get("pending","")=="v5warm"
		if measure:
			rect(494,537,335,51,fade(DEEP,.93))
			center("低槽 42℃    /    院里 12℃",496,572,331,23,SUN,"bold")
	if id=="stilllab25":
		for j in 2:
			var a=fposmod(sec*.43+.22*j,1.)
			var y=409+30*a
			ln(363+j*42,y,385+j*42,y,fade(LIT,.38+.37*sin(a*PI)),2.1)
		ln(924+fposmod(sec*32.,57.),385,924+fposmod(sec*32.,57.),435,fade(Color.WHITE,.63),1.4)
	if id=="stilldesk25":
		center("代收",422,393,44,13,shade*INK,"bold")
		for j in 11:
			var x=1164+14.*j
			disc(x,490,2.6 if j else 4,shade*SUN if j==10 else shade*MINT)
		if s.get("mode","")=="talk" and s.temp.get("pending","")=="lift":
			rect(1088,343,294,108,fade(DEEP,.96))
			center("03.02   /   停靠 11 楼",1094,388,282,22,LIT,"bold")
			center("乘员      —",1094,428,282,20,SUN)
			ln(1236,451,1236,477,SUN,1.54)
	if id=="stillexit25":
		for j in 17:
			var x=790+2.73*j
			ln(x,444,x,455-j%3,shade*INK,1. if j%4 else 2.)
	if id=="hengroom25":
		var shared=s.get("chapter","")=="052"
		var done=shared and s.get("mode","")=="talk" and g.flow.active().get("id","")=="zero"
		for j in 2:
			var x=539+440*j
			var tag="副屏   /   本地隔离" if j else "原屏   /   三月四日晚讯"
			var value="未评估" if j and done else "等待读取" if j else "0.00"
			if not shared:
				tag="北岸   /   具名调阅" if j else "工会   /   三月二日"
				value="授课记录" if j else "慰问品"
			center(tag,x,288,340,19,shade*LIT,"bold")
			center(value,x,343,340,39,shade*(SUN if not j else PAPER),"heading")
		if not shared:
			for j in 2:
				ln(1447,477+5*j,1504,477+5*j,shade*Color("3877b9"),1.7)
				ln(1546,479+5*j,1563,479+5*j,shade*Color("3877b9"),1.7)
			for j in 6:
				var x=1144.+j*3
				ln(x,474,x+1.5,479,shade*INK,1.12)
	if id=="palminn25" and s.get("chapter","")=="051" and s.get("mode","")=="talk" and int(s.line)<2:
		for j in 2:
			var x=651.+249.*j
			var height=smoothstep(.0,.56,t)
			if j:height-=.86*(smoothstep(.76,1.27,t)-smoothstep(1.39,1.99,t))
			if int(s.line)==1:height=1.
			var y=445.-100.*height
			var col=SUN if j and height<.98 else MINT
			for k in [-1,1]:ln(x+k*26,447,x+k*49,y,fade(shade*col,.66*height),1.83)
			if height<=.31:continue
			var a=smoothstep(.31,.84,height)
			disc(x,y,57,fade(shade*DEEP,.89*a))
			for r2 in [49.,57.]:g.draw_arc(Vector2(x,y),r2,.0,TAU,56,fade(shade*col,a),1.84,true)
			center("二楼",x-44,y-8,88,18,fade(shade*PAPER,a))
			center("白序" if not j else "纪行舟",x-50,y+23,100,23,fade(shade*col,a),"bold")
	if id=="eastgate25":
		if s.get("chapter","")=="062":
			center("宁川    /    东堤出城站",225,265,365,21,shade*LIT,"heading")
			ln(239,291,568,291,shade*LINE,1.55)
			center("提前解除令",203,351,399,21,shade*PAPER)
			center("已核验    /    准予出城",200,415,399,27,shade*MINT,"bold")
			ln(1501,193,1550,187,shade*PAPER,3.5)
			return
		var live=s.get("chapter","")=="051" and s.get("mode","")=="talk" and g.flow.active().get("shore25",-1)==0
		var k=int(s.get("line",0))
		var verified=live and k in [1,2,3]
		var moving=smoothstep(.0,1.06,t) if live and not k else 1.
		center("宁川    /    东堤入境处",225,265,365,21,shade*LIT,"heading")
		if verified:
			center("核验通过",198,385,172,26,shade*PAPER,"bold")
			center("4162",368,407,245,60,shade*MINT,"mono")
			center("今日入境",198,420,172,18,shade*PALE)
		else:
			var alpha=1.-.6*moving
			# Non-unique indicator ripples, not stored fingerprints.
			for j in 2:
				var x=255.+j*68.
				var y=390.-float(j)*19.
				for i in 5:
					g.draw_arc(Vector2(x,y),9.+i*3.7,-2.61,.97+3.*moving,32,fade(shade*MINT,alpha),1.43,true)
			var pos=334.+116.*moving
			ln(202,pos,363,pos,shade*SUN,1.84)
			center("请保持接触" if live and k==0 else "入境核验",386,400,229,24,shade*PAPER,"bold")
		var alpha=.6+.23*sin(g.time*3.1) if g.cfg.motion else .7
		ln(1501,193,1550,187,fade(Color("fafeff"),alpha),3.5)
	if id=="wutong25":
		var show_measure=s.get("mode","")=="talk" and s.temp.get("pending","")=="track"
		var seen=s.get("ev",{}).has("track")
		center("处置三组",1650,350,174,15,shade*LIT)
		center("0.79" if seen or show_measure or s.get("ev",{}).has("scores") else "出警记录",1650,377,174,21,shade*PAPER,"bold")
		for i in 5:
			ln(1248,327.+7*i,1269,327.+7*i,shade*Color("756862"),1.3)
			ln(1280,327.+7*i,1295,327.+7*i,shade*Color("756862"),1.3)
		center("检修",346,477,55,14,shade*INK,"bold")
		if show_measure or s.get("mode","")=="field" and seen:
			var amount=.18+.82*smoothstep(.0,1.36,t) if show_measure else 1.
			var a=Vector2(206,696)
			var z=Vector2(827,674)
			var trace=fade(shade*MINT,.98 if show_measure else .49)
			for j in 4:
				var h=Vector2(0,4.*j)
				var p=a+h
				var q=a.lerp(z,amount)+h
				if amount>.01:g.draw_dashed_line(p,q,trace,1.23,10.+j*3.)
			dia(a.x,a.y+6,7,SUN,false)
			dia(z.x,z.y+6,7,SUN,false)
			if show_measure:
				rect(413,607,271,48,fade(DEEP,.9))
				center("当晚测绘    /    约 4 m",414,640,269,21,LIT,"bold")
		# The damaged light strip only reflects daylight.
		ln(667,208,817,165,fade(DEEP,.45),2.2)
	g.draw_set_transform(Vector2.ZERO)

func rail(i,t):
	# The distant shore eases to a stop independently of contrast in the
	# much closer poles. No strobing flashes or reversal on a long pause.
	var secs=maxf(.0,g.stage.scene_age) if g.cfg.motion else 4.1
	var shift=1.-exp(-secs*.055)
	draw_tex("searail25",-366.*shift,-112,2017,860)
	var lx=1210.-fposmod(shift*4170.,1550.)
	if not g.cfg.motion:lx=1041.
	for j in 2:
		var x=lx+1550.*j
		poly([Vector2(x-19,638),Vector2(x-11,274),Vector2(x-83,249),Vector2(x+61,234),Vector2(x+89,238),Vector2(x+9,270),Vector2(x+17,638)],Color("52618d"))
		poly([Vector2(x-16,634),Vector2(x-8,270),Vector2(x-69,249),Vector2(x+67,235),Vector2(x+10,265),Vector2(x,632)],Color("ffedcc"))
		ln(x-42,254,x+34,246,Color("00bbe4"),12)
		ln(x-31,253,x+30,247,Color("d3ffff"),4)
		if i==5:gradient(x-92,276,130,277,fade(MINT,.12),fade(MINT,.0))
	draw_tex("skyseat22",0,0,W,H)
	if i in [9,10]:
		var pos=157.+(1.-smoothstep(0.,1.1,t))*430. if i==9 else 157.
		rect(pos,238,843,191,fade(Color("0b273c"),.91))
		ln(pos,238,pos+843,238,SUN,3.)
		txt("宁川    /    三月四日    ·    东堤线",pos+58,295,21,LIT,"bold")
		txt("连续",pos+62,386,37,PAPER,"heading")
		txt("341",pos+178,392,81,SUN,"mono")
		txt("天无罪",pos+356,386,37,PAPER,"heading")
		ln(pos+578,312,pos+578,402,LINE,1.5)
		center("下站",pos+608,343,206,19,PALE)
		center("梧桐里",pos+608,383,206,29,PAPER,"heading")
	elif i in [7,8]:
		rect(177,197,497,244,fade(DEEP,.87))
		txt("蒋家    /    处置局出警单",216,253,24,SUN,"heading")
		for j in 2:
			ln(217,277+j*68,641,277+j*68,LINE)
			txt("出警单  "+str(j+1),220,322+j*68,22,PAPER,"bold")
			right("调取采样号" if i==8 else "案号不同",402,322+j*68,220,20,MINT)
	gradient(0,0,W,140,fade(DEEP,.86),fade(DEEP,0.))

func ward(s,i,t):
	var c=g.stage.directing
	var u=smoothstep(.0,3.6,t)
	var wide=s.who in ["n","b","j"]
	if i==7:
		c.draw_cel("jiangward25",.913,.56,2.0+.023*u,.469)
	elif wide:
		c.draw_cel("jiangward25",.5,.492,1.+.038*u,.5)
	elif s.who=="蒋行露":
		c.draw_cel("jiangward25",.722,.31,1.77+.026*u,.435)
	else:
		c.draw_cel("jiangward25",.302,.342,(1.865 if i==6 else 1.713)+.031*u,.426)
	if not g.cfg.motion or g.shell.panel!="":return
	for name in ["蒋行牧","蒋行露"]:
		var patient=name=="蒋行牧"
		if g.stage.acting.blink_at(name):
			var eyes=[Rect2(437,272,73,43),Rect2(529,265,70,39)] if patient else [Rect2(1073,249,55,41),Rect2(1138,221,70,50)]
			for eye in eyes:c.pose_layer("jiangward25speech",eye)
		if g.stage.acting.utter(name):
			c.pose_layer("jiangward25speech",Rect2(489,350,78,42) if patient else Rect2(1121,312,66,45))

func exit_gate(i,t):
	# The three graduates are already beyond the barrier. Reveal the two
	# waiting officers before cutting back to Le's arrested movement.
	var c=g.stage.directing
	var u=smoothstep(.02,2.24,t)
	if i==0:
		c.draw_cel("auditgate25",.173+.046*u,.507,2.103+.082*u,.447)
	elif i==1:
		c.draw_cel("auditgate25",.504,.424,1.001+.025*u,.5)
	elif i==2:
		c.draw_cel("auditgate25",.758-.009*u,.221,1.76+.052*u,.453)
	elif i==3:
		c.draw_cel("auditgate25",.324,.64,1.602+.063*u,.433)
	else:
		c.draw_cel("auditgate25",.705,.795,2.026+.103*u,.437)
		if t>.657 or not g.cfg.motion:
			c.pose_layer("auditgate25speech",Rect2(739,524,680,404))
		elif t>.56:
			c.pose_layer("auditgate25mid",Rect2(739,524,680,404))
	if i in [1,2] and g.cfg.motion and g.shell.panel=="":
		if g.stage.acting.blink_at("乐元澄"):
			c.pose_layer("auditgate25speech",Rect2(1129,152,68,33))
			c.pose_layer("auditgate25speech",Rect2(1224,137,62,34))
		if i==2 and g.stage.acting.utter("乐元澄"):
			c.pose_layer("auditgate25speech",Rect2(1183,223,69,46))
	if i in [0,1,3]:
		var p=c.at(.063,.694)
		var q=c.at(.063,.794)
		var edge=c.loc.size.x/1672.
		var strength=.64+.29*sin(g.time*2.1) if g.cfg.motion else .86
		ln(p.x,p.y,q.x,q.y,fade(Color("ffeaba"),strength),edge*4.3)
		if i==3:
			var l=c.at(.192,.708)
			rect(l.x-161,l.y-28,322,56,fade(DEEP,.9))
			center("请走侧门",l.x-160,l.y+11,320,28,SUN,"heading")

func sixth(s,b,i,t,u,part):
	match part:
		0:
			drawing("stillexit25",.712,.39,1.84+.04*u)
			g.stage.portrait("甘勤姐姐","soft",929,true,1.077,942)
		1:
			var left=s.who=="乐元澄"
			var pos=.5 if i==0 else .697 if left else .303
			drawing("hengroom25",pos,.264,(1.761 if i==0 else 2.158)+.026*u,.445)
			if s.who!="n":g.stage.portrait(s.who,s.mood,1173 if left else 427,true,1.057 if i<5 else 1.126,951)
			elif i==6:
				# Close on the same right pocket seen later at the barrier.
				var c=g.stage.directing
				c.draw_cel("auditgate25",.711,.771,3.26+.069*u,.431)
				if t<.48:c.pose_layer("auditgate25speech",Rect2(739,524,680,404))
				elif t<.57:c.pose_layer("auditgate25mid",Rect2(739,524,680,404))
		2:
			for entry in b.spots:
				if s.dialogue!=entry.lines:continue
				drawing("hengroom25",entry.at[0],entry.at[1],2.693+.074*u if not i else 1.9+.055*u,.44)
				if i:g.stage.portrait(s.who,s.mood,416 if entry.at[0]>.5 else 1215,true,1.011,942)
				return true
			return false
		3,8,9,10:
			drawing("hengroom25",.484 if s.who=="b" else .577,.434,1.284+.028*u)
			if s.who!="n":g.stage.portrait(s.who,s.mood,537 if s.who in ["b","顾令"] else 1061,true,1.079,946)
		4:
			if i==4:
				drawing("stillexit25",.507,.559,2.733+.067*u,.429)
			else:
				drawing("stillexit25",.401 if s.who=="门房" else .513,.473,1.463+.06*u,.424)
				if s.who!="n":g.stage.portrait(s.who,s.mood,437 if s.who=="门房" else 1160,true,1.083,944)
		6:
			if i==4:
				drawing("drywell25",.79,.424,3.283+.18*u,.445)
			else:
				drawing("drywell25",.784,.421,1.885+.029*u,.483)
				var sister=s.who=="甘勤姐姐"
				if s.who!="n":g.stage.portrait(s.who,s.mood,493 if sister else 1158,true,1.083,951)
		11:exit_gate(i,t)
		_:return false
	return true

func insert(v,k,z=1.,x=.5,y=.5):
	exhibit25("life5"+str(v)+"photo25",k,Rect2(0,0,W,H),z,Vector2(x,y))

func supper(i,u):
	var c=g.stage.directing
	if i==2:
		c.draw_cel("supperfold25",.378-.032*u,.832,3.20+.051*u,.436)
		c.wrist_pass25(0,0.,true)
		return
	if i==3:c.draw_cel("supperfold25",.313,.301,1.62+.038*u,.432)
	elif i==4:c.draw_cel("supperfold25",.69,.307,1.664+.029*u,.439)
	else:c.draw_cel("supperfold25",.5,.434,1.033-.027*u,.5)
	c.wrist_pass25(0,0.,true)
	if not g.cfg.motion or g.shell.panel!="":return
	for who in ["b","j"]:
		if g.stage.acting.blink_at(who):
			var eyes=[Rect2(437,263,78,33),Rect2(536,248,35,31)] if who=="b" else [Rect2(1100,247,56,32),Rect2(1172,220,75,42)]
			for part in eyes:c.pose_layer("supperfold25speech",part)
		if g.stage.acting.utter(who):
			c.pose_layer("supperfold25speech",Rect2(498,323,60,34) if who=="b" else Rect2(1168,308,63,35))

func clerk(s,b,i,t,u,part):
	var named=s.who not in ["s","n"]
	var reader=s.who in ["候审人","蒋行露","书记员"]
	if b.has("door25"):
		var side=b.door25
		var cam=.19 if side=="10" else .393 if side=="11" else .495
		var z=1.382 if side=="10" else 2.216 if side=="11" else 1.47
		if part in [22,23] and side=="11":z=2.945
		drawing("wardturn25",cam,.451,z+.053*u,.446)
		if named:
			var pos=377 if side=="00" and s.who in ["梁婧","蒋行露"] else 1177
			g.stage.portrait(s.who,s.mood,pos,true,1.05,930)
		return true
	if part==0 or part==1:
		if part==0 and i<2:
			insert(2,2,1.+.07*u if not i else 1.417+.03*u,.65,.514)
		else:
			drawing("seaclerk25",.716,.39,1.413+.048*u,.447)
			var actor="蒋行露" if part==1 else s.who if named else "贺泉"
			g.stage.portrait(actor,s.mood,1037 if actor=="贺泉" else 612,true,1.184 if i in [7,8,9] else 1.053,945)
		return true
	if part==10:
		if i in [2,3,4,5]:
			supper(i,u)
			return true
		if i==0:drawing("wardturn25",.73+.08*u,.459,1.241+.124*u,.461)
		if i==1:insert(2,3,1.018+.027*u,.306,.52)
		if i==6:
			drawing("wardturn25",.354,.435,1.645+.061*u,.44)
			var external=s.flags.get("054.appeal",0)==0
			var q=smoothstep(.05,.83,t)
			var x=819.+(1.-q)*65.
			rect(x,190,674,268,fade(DEEP,.91))
			ln(x,190,x+674,190,MINT,3.)
			txt("市立医院    /    探视闸",x+39,253,23,MINT,"bold")
			txt("正在核验通行许可" if t<=.72 else "已放行",x+39,326,40,PAPER,"heading")
			txt("来访人关系    无关联",x+39,392,23,PALE)
			right("当面交件    ·    收据已出" if external else "沿用异议号    ·    限阅",x+289,393,345,22,SUN)
		elif named:g.stage.portrait(s.who,s.mood,1144,true,1.104,951)
		return true
	if part in [2,6] and i==0:
		for spot in b.spots:
			if s.dialogue!=spot.lines:continue
			drawing("baycourt25" if part==2 else "seaclerk25",spot.at[0],spot.at[1],2.034+.11*u,.426)
			return true
	if part in [2,3,4,5,6,7,8,9]:
		var desk=part in [5,6,7]
		if part==5 and i in [0,5]:
			drawing("seaclerk25",.285,.51,1.853+.041*u if not i else 2.781+.063*u)
			if not i:g.stage.portrait("候审人","calm",1102,true,1.041,923)
			return true
		if part==4 and i in [0,5]:
			drawing("seaclerk25",.751,.405,1.526+.05*u,.442)
			g.stage.portrait("蒋行露","soft",929,true,1.151,964)
			return true
		var left=s.who in ["b","书记员"]
		var pos=.571 if left else .413
		drawing("seaclerk25" if desk else "baycourt25",pos,.426,1.27+.015*u)
		if named:g.stage.portrait(s.who,s.mood,481 if left else 1075,true,1.114 if reader else 1.03,937)
		return true
	return false

func scene(s,b,house):
	if s.mode!="talk" or s.key in ["reunion","callback"] or s.shot!="":return false
	var i=int(s.line)
	var part=int(b.shore25)
	var t=g.flow.char_time if g.cfg.motion else 4.
	var u=smoothstep(.03,3.,t)
	if b.has("canal25"):return canal().scene(s,b,house,t,u)
	if s.chapter=="053":return sixth(s,b,i,t,u,part)
	if s.chapter=="054":return clerk(s,b,i,t,u,part)
	if s.chapter=="055":return motor().scene(s,b,house,i,t,u,part)
	if s.chapter=="057" or b.has("spares25"):return bridge().scene(s,b,i,t,u,part)
	if s.chapter=="056":return motor().dock(s,b,i,t,u,part)
	if s.chapter=="058":return south().scene(s,b,i,t,u,part)
	if s.chapter=="059":return visit().scene(s,b,i,t,u,part)
	if s.chapter=="060":return escort().scene(s,b,i,t,u,part)
	if s.chapter=="061":return relay_room().scene(s,b,i,t,u,part)
	if s.chapter=="062":return farewell().scene(s,b,house,i,t,u,part)
	if s.chapter=="052":
		if part==0:
			if i==0:
				drawing("drywell25",.183,.728,2.451+.094*u,.484)
			elif i==7:insert(2,0,1.035+.044*u,.59,.531)
			else:
				drawing("drywell25",.211 if s.who!="梁婧" else .311,.457,1.829+.024*u,.441)
				if s.who!="n":g.stage.portrait(s.who,s.mood,457 if s.who!="梁婧" else 1192,true,1.103,948)
			return true
		if part in [1,3,11] and not i:
			for entry in b.spots:
				if s.dialogue!=entry.lines:continue
				var z=2.392 if entry.id in ["shift","chem","after","lift","shoe","oldmail"] else 1.819
				drawing(house,entry.at[0],entry.at[1],z+.061*u,.54 if entry.id=="lift" else .408)
				return true
		if part in [6,9]:
			# The four physical exhibits on the lower ledge arrive tomorrow.
			# Today only the upper display well is in the field of view.
			var wide=i==0 or (part==9 and i==2)
			var pos=.5 if wide else .697 if s.who=="顾令" else .303
			drawing("hengroom25",pos,.263,(1.752 if wide else 2.158)+.026*u,.44)
			if not wide and s.who in ["顾令","b","j"]:
				g.stage.portrait(s.who,s.mood,1192 if pos>.5 else 408,true,1.04,937)
			return true
		if part==10 and i<6:
			drawing("stilldesk25",.637 if i==0 else .603,.481,2.078+.043*u)
			if s.who in ["梁婧","b","j"]:g.stage.portrait(s.who,s.mood,1067 if s.who!="b" else 469,true,1.047,954)
			return true
		if part==10 and i==6:
			drawing("stilldesk25",.266,.572,2.77+.19*u)
			return true
		if part==15 and i==3:
			drawing("stilldesk25",.532,.532,2.228+.43*u)
			return true
		if part==2 and i in [0,2,5,7]:
			drawing("stilllab25",.465 if i in [2,5] else .376,.482,1.711+.22*u if not i else 2.22+.086*u)
			if i in [2,5]:g.stage.portrait(s.who,s.mood,1061,true,1.074,951)
			return true
		if part in [2,4,12,13,15] and s.who in ["楼务主管","梁婧","清洁员颜雯","播报员","顾令"]:
			g.stage.ambient_frame(s.bg,true)
			var x=618 if s.who in ["清洁员颜雯","楼务主管"] else 999
			g.stage.portrait(s.who,s.mood,x,true,1.164 if i in [1,5] else 1.056,951)
			return true
	if s.chapter=="051":
		if part==0 and i==6:
			insert(1,0,1.044+.041*u,.433,.396)
			return true
		if part==13 and i==1:
			insert(1,2,1.01+.042*u)
			g.stage.portrait("店主",s.mood,1174,true,1.049,924)
			return true
		if part==0 and i<5:
			if i<2:
				drawing("eastgate25",.214,.449,(1.68+.15*u) if i==0 else 1.851,.441)
			else:
				drawing("eastgate25",.403,.468,1.036+.05*u,.443)
				g.stage.portrait(s.who,s.mood,1101 if i!=3 else 1038,true,1.043,919)
			return true
		if part in [0,1]:
			rail(i if part==0 else 11,t)
			if i in [6,7,8] and part==0:g.stage.portrait(s.who,s.mood,1027,true,1.091,955)
			return true
		if part==2 and i==0:
			drawing("wutong25",.252-.12*u,.468,1.23+.21*u)
			return true
		if part in [3,7] and i==0:
			for entry in b.spots:
				if s.dialogue!=entry.lines:continue
				var tight=entry.id=="track"
				drawing(house,.283 if tight else entry.at[0],.793 if tight else entry.at[1],1.53+.034*u if tight else 1.88+.043*u,.45)
				return true
		if part in [5,9]:
			ward(s,i,t)
			return true
		if part==13 and i==0:
			drawing("palminn25",.417,.472,1.739+.11*u)
			return true
		if part==13 and i in [2,3]:
			drawing("palminn25",.434,.31,1.179+.046*u)
			rect(274,239,1052,270,fade(DEEP,.937))
			ln(274,239,1326,239,MINT,3.)
			txt("宁川晚讯    /    03.04",328,310,25,MINT,"bold")
			txt("静水公寓    ·    甘勤",328,420,39,PAPER,"heading")
			if i==3:
				right("衡    /    近九十天关联风险",812,334,460,22,LIT)
				right("0.00",821,438,453,84,SUN,"mono")
			return true
		if part in [2,6,8,10,12,13] and s.who not in ["b","j","n","s"] and not g.stage.portrait_info(s.who,s.mood).is_empty():
			g.stage.ambient_frame(s.bg,true)
			var x=1184 if s.who=="店主" else 656 if s.who in ["保洁员","贺泉"] else 965
			g.stage.portrait(s.who,s.mood,x,true,1.051 if i<3 else 1.146,941)
			return true
	return false

extends "res://ui/ink.gd"
# A maintenance lock, a school shell and a working coach are separate vehicles.
func equipment(id,shade):
	var s=g.s
	var t=g.flow.char_time if g.cfg.motion else 4.
	var chapter=s.get("chapter","")
	var at_stop=id=="northdepot25"
	var task=s.get("temp",{}).get("pending","")
	var part=int(g.flow.active().get("shore25",-1))
	var i=int(s.get("line",0))
	var talk=s.get("mode","")=="talk"
	var facts=s.get("ev",{})
	if id=="brakerack25":
		center("北 线    /    收 货 台",190,402,299,18,shade*LIT,"bold")
		ln(213,417,460,417,shade*LINE,1.4)
		center("A-17",202,464,133,26,shade*PAPER,"mono")
		center("B-21",344,464,133,26,shade*PAPER,"mono")
		ln(337,430,337,484,shade*LINE)
		if task=="floor" or facts.has("floor"):
			for q in 6:
				disc(706+23*q,539,5,shade*(MINT if q<1+int(t*5.8) or not talk or facts.has("floor") else PALE))
		if task=="transfer" or facts.has("transfer"):
			rect(1364,427,306,98,fade(BASE_INK,.94))
			center("第一笔",1367,463,143,17,shade*LIT)
			center("第二笔",1521,463,143,17,shade*LIT)
			ln(1516,439,1516,513,shade*LINE,1.4)
			center("备件商",1367,501,143,21,shade*PAPER,"bold")
			center("班组代收",1521,501,143,21,shade*SUN,"bold")
		# The orange clamp belongs to vehicle seven. Its state cannot be
		# changed by either of tomorrow's service plans.
		center("07",855,193,63,27,shade*PAPER,"mono")
		for k in 2:
			var x=926+k*339
			disc(x,245,6.5,shade*SUN)
			ln(x,238,x,251,shade*PAPER,2.)
	elif id=="baycorrect25":
		var visited=facts.has("take") or task=="take"
		var reviewed=facts.has("ref") or task=="ref"
		var after=part>=7
		var desk=part>=5
		center("北线   /   随身智核" if desk else "北线   /   领料窗",274,427,253,17,shade*LIT,"bold")
		ln(303,441,503,441,shade*LINE,1.15)
		center("领料    六块" if visited else "签名核对" if desk else "领料登记",274,476,253,23,shade*(MINT if visited else PAPER),"bold")
		var split=reviewed
		for j in 2:
			var y=408+92*j
			var name_=["付款申请","更改账户"][j] if split else ["领料","付款"][j] if desk else ["领料人","经办人"][j]
			center(name_,1215,y+7,122,18,shade*LIT)
			ln(1344,y-21,1344,y+22,shade*LINE)
			var label="苏砺" if split else "…栗" if desk else "—"
			center(label,1347,y+7,112,20,shade*(SUN if j else PAPER),"bold")
		if desk and (task=="family" or facts.has("family")):
			for j in 2:disc(882.-j*108.,540.,3.,shade*MINT)
		if after:ln(306,565,475,565,shade*PALE,2.)
	elif id=="trainingshell25":
		var verified=task=="testbus" or facts.has("testbus")
		center("北线",391,386,74,15,shade*PAPER,"bold")
		center("07",391,428,74,24,shade*SUN,"mono")
		center("在库" if verified else "查号",391,465,74,15,shade*MINT)
		if task=="choicecard":
			var q=smoothstep(.08,1.17,t)
			var origin=Vector2(1600,495)
			for p in [Vector2(1600,450),Vector2(1503,488)]:
				g.draw_line(origin,origin.lerp(p,q),MINT,2.9,true)
				if q>.96:disc(p.x,p.y,5.8,SUN)
		elif task=="kidline":
			var col=fade(MINT,.88)
			corner(166,478,51,41,col,11.,3.)
			corner(552,320,110,113,col,17.,3.)
	elif at_stop:
		var reserve=int(s.get("flags",{}).get("055.bus",0))==0
		var leaving=chapter=="055" and part==14 and talk and i==5
		var departure=maxf(.0,t-.32) if leaving else .0
		var distance=minf(1490.,166.*departure*departure)
		var returning=chapter=="056"
		var x=30.-distance
		if returning and g.cfg.motion:x-=305.*pow(1.-smoothstep(.0,2.09,g.stage.scene_age),2.)
		if x>-1157.:
			draw_tex("northcoach25",x,4,1149,486,shade*(Color("bfc6d0") if returning and reserve else Color.WHITE))
			for j in 3:
				var a=x+245.+j*336.
				gradient(a-63.,382.,126.,11.,fade(MINT,.78),fade(MINT,.0))
		center("宁川   /   北线总站",1336,322,362,23,shade*PAPER,"heading")
		ln(1358,343,1677,343,shade*LINE,1.45)
		var planned=s.get("flags",{}).has("055.bus")
		center("今日早班" if returning or not planned else "明日早班",1336,376,362,19,shade*LIT)
		center("七号车   ·   检修" if not planned else "储备车   ·   原线" if reserve else "接驳车   ·   同站换乘",1336,424,362,28,shade*SUN,"bold")
		center("最低风险",1743,346,72,13,shade*Color("aa5b51"),"bold")
		center("0",1743,381,72,28,shade*Color("a35754"),"mono")
		for j in 6:
			var xx=165+136*j
			var d=sin(t*2.86+float(j)) if g.cfg.motion else 0.
			ln(xx,445+j%3*22,xx+34+d*9,445+j%3*22,fade(PAPER,.42+.18*d),1.72)

const BASE_INK=Color("091c38")

func view(id,x,y,z,cy=.442):
	g.stage.shore().drawing(id,x,y,z,cy)

func speak(s,x=1084,scale=1.07):
	if s.who not in ["s","n"]:g.stage.portrait(s.who,s.mood,x,true,scale,943)

func scene(s,b,house,i,t,u,part):
	var su=s.who=="苏砺"
	var right_=su or s.who in ["j","维修师","幼儿园周老师"]
	var spot=s.get("temp",{}).get("pending","")
	if part in [1,6,10]:
		for entry in b.spots:
			if entry.lines!=s.dialogue:continue
			if entry.id=="cast":
				draw_tex("sixbrake25",0,0,W,H)
				speak(s,347,1.041)
				return true
			if entry.id=="floor":
				g.stage.shore().insert(3,1,1.32+.135*u,.587,.527)
				speak(s,343,1.035)
				return true
			var at_=entry.at
			var pos=at_[0]
			var high=at_[1]
			if spot=="kidline":pos=.212
			var zoom=2.872 if entry.id in ["cast","ref","transfer","testbus","choicecard","take"] else 2.194
			view(house,pos,high,zoom+.066*u)
			speak(s,353 if pos>.5 else 1278,1.028)
			return true
		return false
	if part==0:
		if i==0:
			view("brakerack25",.524+.035*u,.221,1.487+.105*u)
		elif i in [1,2]:
			g.stage.shore().insert(3,0,1.22+.072*u,.512,.575)
			if i==2:speak(s,1191)
		elif i==6:
			view("northdepot25",.847,.445,2.11+.09*u)
		else:
			view("brakerack25",.57 if right_ else .433,.338,1.369+.025*u)
			speak(s,1124 if right_ else 501)
		return true
	if part==2:
		view("brakerack25",.875,.562,1.887+.049*u)
		speak(s,364)
		return true
	if part in [3,4]:
		if (part==3 and i in [0,7]) or (part==4 and not i):
			view("baycorrect25",.87,.593,2.416+.163*u)
		elif part==4 and i==3:
			view("baycorrect25",.258,.527,1.499+.193*u)
			g.stage.portrait("缺班司机","calm",1080,true,1.012,951)
		else:
			view("baycorrect25",.707 if su else .513,.429,1.583+.022*u)
			speak(s,1129 if su else 442,1.165 if i in [2,6] else 1.055)
		return true
	if part in [5,7,8]:
		if part==5 and i==0:
			view("baycorrect25",.225,.564,2.489+.112*u)
			g.stage.portrait("缺班司机","calm",1178,true,1.137,950)
		else:
			view("baycorrect25",.315 if right_ else .649,.511,1.458+.023*u)
			speak(s,1120 if right_ else 403)
		return true
	if part in [9,11,12,13]:
		if part==9 and i in [0,1]:
			view("trainingshell25",.49,.463,1.027+.041*u)
			speak(s,1092,1.15)
		elif part==9 and i in [3,4]:
			view("trainingshell25",.226,.539,1.863+.127*u)
			speak(s,1285)
		elif part==12 and i==0:
			view("trainingshell25",.366,.415,1.894+.061*u)
			g.stage.portrait("苏砺","calm",1171,true,1.109,947)
		elif (part==12 and i==4) or part==13:
			if part==12:view("trainingshell25",.493,.445,1.495+.026*u)
			else:view("northdepot25",.863,.436,1.849+.06*u)
			if part==12:
				rect(209,217,1166,342,fade(BASE_INK,.947))
				ln(209,217,1375,217,SUN,2.74)
				txt("北线    /    明早七号车继续停运",274,294,31,PAPER,"heading")
				for j in 2:
					var y=343+93*j
					ln(276,y,1311,y,LINE)
					txt(["城建储备车","总站接驳车"][j],286,y+54,24,MINT,"bold")
					txt(["验车后上原线，沿途各站照停。","同一站台换乘，须重排两班的接驳时间。"][j],598,y+54,23,LIT)
			else:speak(s,416)
		else:
			view("trainingshell25",.408 if right_ else .583,.428,1.385+.043*u)
			speak(s,1124 if right_ else 411,1.11)
		return true
	if part==14:
		if i==0:view("northdepot25",.823,.442,1.89+.122*u)
		elif i==2:g.stage.shore().insert(3,0,1.497+.107*u,.413,.509)
		elif i==5:view("northdepot25",.372-.109*u,.389,1.32+.057*u,.466)
		else:
			view("northdepot25",.547 if i==1 else .396,.407,1.24+.023*u)
			speak(s,503 if i in [1,4] else 1102)
		return true
	return false

# Ramp lights register two separate quantities. The net load comes from
# a second weighing of the same vehicle, not from the signature record.
func ramp(r,shade):
	g.draw_set_transform(r.position,0.,r.size/Vector2(1860.,846.))
	var s=g.s
	var at=int(g.flow.active().get("shore25",-1))
	var seen=s.get("ev",{})
	var pending=s.get("temp",{}).get("pending","")
	var weigh=seen.has("casebox") or pending=="casebox"
	var ship=seen.has("wet") or pending=="wet"
	var film=seen.has("pin") or pending=="pin"
	var when=g.stage.scene_age if g.cfg.motion else 2.
	var phase=g.flow.char_time if g.cfg.motion else 3.
	if at>=6:
		for j in 2:
			var v=Vector2(615+29*j,289)
			var q=Vector2(451+335*j,359+58*j)
			var k=smoothstep(.16,.99,fposmod(.48*when+.27*j,1.))
			var h=v.lerp(q,k)
			var light=MINT if not j else SUN
			var amp=sin(k*PI)
			g.draw_line(h,h+(q-v)*.18,fade(light,.77*amp),4.+k*7.,true)
			if at==6 and int(s.line)==5:
				var a=q+Vector2(0,-106)
				ln(a.x,a.y+10,q.x,q.y-6,shade*light,2.)
				disc(q.x,q.y-6,4.,shade*light)
				rect(a.x-67,a.y-38,134,48,fade(BASE_INK,.97))
				center("识别车辆" if not j else "称重",a.x-67,a.y-6,134,22,shade*light,"bold")
	center("北岸   /   出库复称" if at>=6 else "北岸   /   旧备件库",255,436,276,20,shade*LIT,"bold")
	ln(270,451,513,451,shade*LINE,1.62)
	if weigh:
		center("净载",260,493,92,22,shade*LIT)
		center("4.8 kg",362,495,142,31,shade*SUN,"mono")
	else:
		center("调取磅单" if at>=6 else "库门开启" if g.s.line>=6 or at>0 else "等待核验",251,496,281,25,shade*PAPER,"bold")
	if ship or (at==6 and s.line in [1,3]):
		for j in 2:
			ln(793+208*j,467,886+208*j,467,shade*Color("8e6d51"),1.86)
			center(["包装","设备"][j],781+208*j,492,111,18,shade*Color("452e43"),"bold")
		ln(872,491,877,495,shade*Color("204e67"),2.8)
		ln(877,495,892,477,shade*Color("204e67"),2.8)
	if film:
		for j in 2:
			var x=1336+j*150
			var y=389+smoothstep(.24+j*.32,1.52+j*.32,phase)*119.
			ln(x,y,x+124,y,shade*MINT,1.86)
			rect(x-4,528,132,30,fade(BASE_INK,.965))
			center("昨夜巡检" if not j else "今早保全",x-4,550,132,16,shade*PAPER,"bold")
	g.draw_set_transform(Vector2.ZERO)

func dock(s,b,i,t,u,part):
	var out="loadbank25"
	var rack="stores20"
	if part==11:
		coach(i,t,u)
		return true
	if part in [3,7]:
		for prop in b.spots:
			if prop.lines!=s.dialogue:continue
			var x=prop.at[0]
			view(rack if part==3 else out,x,prop.at[1],(2.483 if part==3 else 2.27)+.079*u,.413)
			if prop.id=="wet":
				view(out,.617,.563,2.12+.041*u,.412)
				speak(s,1323,.987)
			elif prop.id=="pin":
				view(out,.714,.521,1.982+.035*u,.401)
				speak(s,311,.986)
			else:speak(s,1231 if x<.64 else 344,1.012)
			return true
		return false
	var left=s.who in ["顾令","b"]
	match part:
		0:
			if i==0:view(out,.674-.037*u,.278,1.471+.163*u)
			elif i==6:
				view(out,.96,.563,2.094+.13*u)
				g.stage.portrait("邵礼来","calm",624,true,1.242,1037)
			else:
				view(out,.288 if left else .624,.338,1.324+.064*u)
				if i==1:g.stage.portrait("邵礼来","calm",1121,true,1.093,932)
				else:speak(s,459 if left else 1121,1.1)
		1:
			view("stilldesk25",.347,.472,1.86+.086*u)
			g.stage.portrait("静水门房","calm",1204,true,1.052,951)
			caption_strip("静水公寓   /   笔录回执")
		2:
			view("northdepot25",.743-.093*u,.451,1.37+.11*u)
			caption_strip("北线调度   /   早班回报")
		4,9,10:
			view(rack,.272 if part==10 or i==0 else .784,.535,1.357+.039*u)
			speak(s,1088 if s.who=="j" else 465,1.092)
		5:
			if i in [1,2]:
				view(rack,.487,.383,1.37+.05*u)
				gradient(0,0,W,H,fade(BASE_INK,.59),fade(BASE_INK,.91))
				caption_strip("预审回函   /   书记员录音")
				var level=1. if g.stage.acting.utter("书记员") else .34
				for j in 79:
					var x=290+j*13
					var high=4.+level*(22.+26.*sin(3.12*t+float(j)*2.61))*pow(sin(PI*j/79.),.9)
					ln(x,418-high,x,418+high,MINT,3.)
			elif i==5:view(out,.195,.225,2.17+.07*u)
			else:
				view(rack,.477,.552,1.53+.041*u)
				if i==0:caption_strip("智核   /   双人收听")
				else:speak(s,1116 if i==4 else 501)
		6:
			if not i:view(out,.502,.571,2.789+.174*u,.424)
			elif i==5:view(out,.334,.42,2.021+.143*u)
			else:
				view(out,.427,.44,1.235+.023*u)
				speak(s,1150 if s.who=="邵礼来" else 426,1.091 if i!=3 else 1.189)
		8:
			view(out,.961 if i==0 else .622,.536,2.344+.091*u if i==0 else 1.426+.027*u)
			if not i:g.stage.portrait("邵礼来","calm",611,true,1.178,963)
			else:speak(s,470 if left else 1146)
		_:return false
	return true

func caption_strip(label):
	rect(153,198,411,65,fade(BASE_INK,.91))
	ln(153,198,153,263,LIT,3.)
	txt(label,182,240,24,PAPER,"heading")

func coach(i,t,u):
	var c=g.stage.directing
	if i==0:
		g.stage.shore().insert(3,0,1.63+.113*u,.459,.536)
		return
	if i==5:
		bend(t)
		return
	# The first shot of Bai looking down follows Ji's answer.
	if i==1:c.draw_cel("beforebend25",.513,.47,1.187+.026*u,.492)
	if i==2:c.draw_cel("beforebend25",.689,.352,1.918+.042*u,.442)
	if i==3:c.draw_cel("beforebend25",.393,.222,3.256+.041*u,.49)
	if i==4:
		if t<.64:c.draw_cel("beforebend25",.69,.326,2.29+.073*u,.448)
		else:c.draw_cel("coachcall25",.494,.329,1.391+.039*u,.429)
	if not g.cfg.motion or g.shell.panel!="":return
	if g.stage.acting.blink_at("j"):
		for eye in [Rect2(1087,231,54,47),Rect2(1158,246,82,41)]:c.pose_layer("coachcall25speech",eye)
	if g.stage.acting.utter("j"):c.pose_layer("coachcall25speech",Rect2(1117,320,61,39))
	if i==4 and t>.87 and g.stage.acting.blink_at("b"):
		for eye in [Rect2(571,269,92,44),Rect2(686,282,55,38)]:c.pose_layer("coachcall25speech",eye)

func bend(t):
	# The ticket slides rigidly along the sill, strikes the finger and
	# stops. Hold on the contact cel. A hidden HUD still shows the film.
	var dt=clampf((t-.10)/.77,0.,1.)
	var x_shift=(1.-dt*dt)*344.
	var close=t>=.87
	var factor=1.812-.135*smoothstep(.21,1.74,t)
	var focus=Vector2(801.+.441*x_shift,807.)
	var at=Vector2(803,447)-focus*factor
	draw_tex("coachcall25" if close else "beforebend25",at.x,at.y,1672*factor,941*factor)
	if not close:
		# The camera sees only the cut-out up to the instant the finger
		# covers its corner. Texture coordinates stay on the printed slip.
		var uv=PackedVector2Array()
		var corners=PackedVector2Array()
		for p in [Vector2(765,842),Vector2(913,826),Vector2(951,894),Vector2(734,918)]:
			uv.append(p/Vector2(1672.,941.))
			corners.append(at+(p+Vector2(x_shift,-.085*x_shift))*factor)
		var shadow=PackedVector2Array()
		for p in corners:shadow.append(p+Vector2(-1.7,4.2))
		poly(shadow,fade(BASE_INK,.35))
		g.draw_primitive(corners,PackedColorArray([Color.WHITE]),uv,g.tex("coachcall25"))
	var mark=at+Vector2(314,809)*factor
	if t>=1.04:
		var k=smoothstep(1.04,1.38,t)
		ln(mark.x,mark.y,mark.x+27*k,mark.y-133*k,fade(MINT,.88*k),2.3)
		var x=maxf(108,mark.x+27)
		var y=mark.y-133
		rect(x-1,y-129,405,130,fade(BASE_INK,.95*k))
		ln(x,y-129,x+405*k,y-129,fade(SUN,k),2.)
		txt("江北分站   /   行为约束通知",x+21,y-84,23,fade(PAPER,k),"bold")
		txt("签收人",x+21,y-29,22,fade(LIT,k))
		txt("白序",x+127,y-27,32,fade(SUN,k),"heading")
		if mark.x<x-27:ln(mark.x+27*k,y,x,y,fade(MINT,.88*k),1.8)
	# Keep the white page and its bottom edge clear of subtitles.
	gradient(0,675,W,55,fade(BASE_INK,0.),BASE_INK)
	rect(0,730,W,170,BASE_INK)

extends "res://ui/ink.gd"
# Wangjin, July. Emergency power is local. Receipt, observation and
# transmission have different clocks even if they share a paper record.
const NAVY=Color("08152d")
const LAMPS=Color("ffca79")
const COOL=Color("89dfec")
const PEN=Color("293653")
const LEFT=["b","许芮","易泉"]
func shot(id,x,y,z):
	var d=g.stage.directing
	d.draw_cel(id,x,y,z,.434)
	g.stage.room_fx(id,d.loc)

func face(s,left,scale_=1.075):
	if s.who not in ["n","s"]:g.stage.portrait(s.who,s.mood,550. if left else 1066.,true,scale_,948.)

func water(start,end,top,base,sec,strength=.34):
	if not g.cfg.motion:return
	var d=g.stage.directing
	for k in 95:
		var x=lerpf(start,end,fposmod(.3131*k+.296,1.))
		var y=lerpf(top,base,fposmod(.0719*k+sec*(.94+.2*sin(k*2.)),1.))
		var a=d.at(x,y)
		if a.x<0 or a.x>1600:continue
		ln(a.x,a.y,a.x-1.,a.y+6.+8.*fposmod(.31*k,1.),fade(PALE,strength*(.41+.49*sin(k*2.67)*sin(k*2.67))),1.2)

func dispatch_notes(s,t):
	var d=g.stage.directing
	var sc=d.loc.size.y/941.
	for j in 3:
		var p=[Vector2(844.,650.),Vector2(768.,700.),Vector2(676.,751.)][j]
		g.draw_set_transform(d.at(p.x/1672.,p.y/941.),.153,Vector2.ONE*sc)
		var hue=Color("523a3a")
		if g.s.chapter=="078":
			txt(["港务","医点","档案馆"][j],-63,7,17,hue,"bold")
			txt(["调拨单","冷备用油","调拨单"][j],-2,7,16,hue,"bold")
			continue
		txt(["20:02","20:07","20:11"][j],-74,6,17,hue,"mono")
		txt(["身份核验","校勘回执","调卷请求"][j],-1,6,16,hue,"bold")
		g.draw_set_transform(Vector2.ZERO)

func meeting(s,k,i,t,u):
	var d=g.stage.directing
	var radio=k==16 and i<=3
	var key="blackdesk25"
	var face_j=s.who=="j"
	if radio:
		d.draw_cel(key,.268,.154,1.41+.037*u,.418)
		dispatch_notes(s,t)
		gradient(0.,0.,1380.,900.,fade(NAVY,.89),fade(NAVY,.13),true)
		if s.who=="林镜川":
			g.stage.portrait(s.who,s.mood,427,true,1.084,925)
			rect(645,247,422,63,fade(NAVY,.86))
			txt("市政厅    /    应急短波",674,289,23,LAMPS,"bold")
			for j in 27:
				var amp=(.3+.7*absf(sin(j*.68)))*(16.+26.*cos(j*.21-t*8.))
				if not g.cfg.motion or g.flow.visible>=s.quote.length():amp=5.
				ln(681+13*j,384.-absf(amp),681+13*j,384.+absf(amp),COOL,3.)
		elif s.who=="s":
			txt("市政厅   →   望津分院",225,252,26,LAMPS,"bold")
			ln(218,282,692,282,fade(LAMPS,.45))
			txt("应急短波   /   来话",222,353,36,LIT,"heading")
		else:
			d.draw_cel("blacklift25",.712,.267,1.664+.069*u,.371)
			key="blacklift25"
		if not face_j:return
	elif k==16 and i==8:
		# Match the triangular lamp in the cut to the apartment window.
		d.draw_cel(key,.393,.589,2.38+.547*u,.436)
		gradient(0.,0.,1600.,900.,fade(NAVY,.67*u),fade(NAVY,.78*u))
	elif k==13 and i==0 or k==15 and i==0:
		if t<1.21 and k==13:d.draw_cel(key,.477,.396,1.018+.021*u,.414)
		else:d.draw_cel(key,.471,.735,2.393+.073*u,.414)
	elif k==13 and i in [1,3]:
		d.draw_cel(key,.454,.745,2.664+.04*u,.43)
	elif k==13 and i in [5,6,7] or k==15 or k==16:
		var finger=(k==13 and (i==7 or i==5 and t<.8))
		key="blacklift25" if (k!=16 or i!=4) and (k!=13 or i!=5 or t>.33) else "blackdesk25"
		if finger:d.draw_cel(key,.74,.80,2.922+.079*u,.421)
		elif face_j:d.draw_cel(key,.71,.258,1.603+.046*u,.386)
		elif k==16 and i==4:d.draw_cel(key,.41,.634,1.812+.039*u,.584)
		else:d.draw_cel(key,.508,.401,1.052+.023*u,.446)
	else:d.draw_cel(key,.354,.397,1.454+.037*u,.483)
	dispatch_notes(s,t)
	water(.018,.548,.02,.286,g.time,.17)
	if key=="blacklift25" and g.cfg.motion and g.shell.panel=="":
		if g.stage.acting.utter("j"):d.pose_layer("blacklift25speech",Rect2(1129,269,50,29))
		if g.stage.acting.blink_at("j"):
			d.pose_layer("blacklift25speech",Rect2(1115,191,43,41))
			d.pose_layer("blacklift25speech",Rect2(1176,208,64,40))

func witness_copy(u):
	var ink=Color("293451")
	var sign=Color("924632")
	for j in 2:
		var k=.998+.047*u
		var start=Vector2(491.+601.*j,412.+(1.-u)*21.+29.*j)
		g.draw_set_transform(start,-.046 if not j else .036,Vector2.ONE*k)
		rect(-274,-188,574.,417.,fade(NAVY,.63))
		rect(-284,-206,568.,413.,Color("fff0cf") if not j else Color("c8e3ed"))
		txt("司索    /    收工联" if not j else "船主    /    工票",-236,-125,27,ink,"heading")
		ln(-237,-94,233,-94,ink,2.)
		txt("计划" if not j else "收工",-235,-21,23,ink,"bold")
		txt("收空钩",-55,-21,29,ink,"bold")
		ln(-236,11,232,11,fade(ink,.45))
		txt("实际起吊" if not j else "填写人",-235,66,22,ink,"bold")
		txt("网兜两只" if not j else "卢盛",-55,66,28,ink,"bold")
		ln(-236,98,233,98,fade(ink,.45))
		right("挂钩人已签" if not j else "司索未签",-222,166,442,22,sign,"bold")
		g.draw_set_transform(Vector2.ZERO)

func yard(s,b,k,i,t,u):
	var room="tugstern"
	var note=g.stage.dock().file_at(s,b)
	var left=s.who in LEFT
	if k==3 and i==8 or k==6 and s.dialogue==b.hit and i<2:
		shot(room,.428,.628,1.732)
		rect(0,0,1600,900,fade(NAVY,.52))
		witness_copy(u)
		return
	if not note.is_empty():
		var x=float(note.at[0])
		shot(room,x-.112 if left else x+.112,float(note.at[1]),1.727+.052*u)
		var pos=g.stage.directing.at(x,float(note.at[1]))
		var where=457. if pos.x>800 else 1152.
		if s.who not in ["n","s"]:
			if (where<800)!=left:
				shot(room,.358 if left else .554,.483,1.34+.052*u)
				where=568. if left else 1023.
			g.stage.portrait(s.who,s.mood,where,true,1.071,940)
		return
	if k==0 and i==0:shot(room,.35,.425,1.023+.136*u)
	elif s.who=="n":
		if k==0 and i==3 or k==2:
			shot(room,.164,.511,1.492+.052*u)
			if k==0 or s.ev.has("box"):g.stage.portrait("许芮","soft",573,true,1.079,946)
		elif k==0 and i==6:
			shot(room,.568,.392,1.518+.037*u)
			g.stage.portrait("卢盛","focus",981,true,1.021,944)
		else:shot(room,.752 if not i else .674,.364 if not i else .632,1.417+.102*u if not i else 1.629+.071*u)
	elif k==0 and i==1:
		shot(room,.238,.624,2.43+.072*u)
	else:
		shot(room,.285 if left else .433,.472,1.248+.039*u if k!=6 else 1.67+.038*u)
		face(s,left,1.113 if k in [2,6] else 1.028)
	if k>=3:gradient(0,0,W,H,Color(.08,.11,.33,.387),Color(.26,.09,.14,.091))

func watch(s,k,i,t,u):
	var d=g.stage.directing
	if i in [0,2,3]:
		shot("darktower25",.737 if not i else .853,.428 if not i else .578,1.046+.042*u if not i else 2.072+.094*u)
		var point=d.at(.865,.589)
		var amt=pow(maxf(.0,cos(5.*t-1.83)),8.) if g.cfg.motion else .55
		for h in 4:disc(point.x,point.y,2.+6.*h,fade(PAPER,amt*(.53-.14*h)))
		if i>0:face(s,true)
	elif i in [4,5,6]:
		shot("darktower25",.211,.647,2.76+.064*u if i==5 else 1.748+.039*u)
		if i==5:
			var a=d.at(.238,.659)
			ln(a.x-13,a.y-11,a.x+97,a.y+3,PEN,2.8)
			ln(a.x+34,a.y-5,a.x+53,a.y-1,PALE,1.5)
		elif s.who=="易泉":g.stage.portrait("易泉",s.mood,486,true,1.094,946)
		else:g.stage.portrait("b",s.mood,494,true,1.099,946)
	else:
		shot("darktower25",.38,.422,1.164+.024*u)
		face(s,true)
	water(.403,.709,.0,.665,g.time)
	if i==7:
		rect(377,455,835,141,fade(NAVY,.95))
		txt("本机录音    /    中继站外",415,506,22,COOL,"bold")
		for j in 88:
			var amp=3.+7.*absf(sin(j*2.11))+(21. if j%31 in [7,8,10] else .0)
			ln(425+j*8.38,555.-amp,425+j*8.38,555.+amp,COOL if j<t*67. else LINE,2.3)

func window(s,i,t,u):
	var d=g.stage.directing
	if i in [1,2]:
		shot("lowcell",.305,.52,2.122+.047*u)
		if i==2:
			var v=1.-smoothstep(.0,.66,t)
			g.draw_set_transform(Vector2(821.,405.+273.*v),-.079)
			rect(-375,-103,753,217,Color("f6deb3"))
			txt("汤在锅里，别等。",-259,17,49,PEN,"heading")
			g.draw_set_transform(Vector2.ZERO)
	elif i in [4,5,6]:
		shot("lowcell",.454,.338,2.94+.034*u)
		var step=clampf(float(i-4)+minf(1.,t/.81),0.,3.)
		var at_=.39+.042*step
		var r=d.loc
		var p=d.at(at_,.414)
		var v=r.size.x*.026
		# The near vessel has no steady lamp. The amber mooring lights
		# on the far shore remain fixed through the whole shot.
		poly([p+Vector2(-v,1),p+Vector2(v,-3),p+Vector2(v*.71,7.),p+Vector2(-v*.82,10.)],Color("050e21"))
		rect(p.x-v*.64,p.y-14,v*.76,15.,Color("060f24"))
		rect(p.x-4,p.y-24,6.,15.,Color("060f24"))
		for j in 3:ln(p.x-v-21.,p.y+12.+5.*j,p.x-v*.6,p.y+11.+5.*j,fade(COOL,.43-j*.079),1.3)
		var f=clampf(1.-absf(t-.47)*4.,.0,1.) if g.cfg.motion else 1.
		var q=d.at(.367,.216) if i==4 else p-Vector2(.84*v,6.)
		if i!=6:
			disc(q.x,q.y,4.,fade(PAPER,f*.93))
			for j in range(1,4):disc(q.x,q.y,4.+j*7.,fade(PAPER,f*.14/j))
	elif i==3:shot("lowcell",.912,.438,1.482+.029*u)
	else:
		shot("lowcell",.387,.463,1.071+.023*u)
		if i in [7,8]:g.stage.portrait("b","focus",582,false,1.024,926)

func scene(s,b,room):
	if s.mode!="talk" or s.key in ["callback","reunion"] or s.shot!="" or s.get("remote","")!="":return false
	var k=int(b.dark25)
	var i=int(s.line)
	var t=g.flow.char_time if g.cfg.motion else 5.
	var u=smoothstep(.0,2.83,t)
	if b.has("carrier25"):
		freight_room(s,b,k,i,t,u)
		return true
	if b.has("block25"):
		block_return(s,b,k,i,t,u)
		return true
	if b.has("liner25"):
		liner(s,b,k,i,t,u)
		return true
	if b.has("ramp25"):
		ramp(s,b,k,i,t,u)
		return true
	if b.has("blue25"):
		if b.blue25=="a":blue(s,k,i,t,u)
		else:sail(s,b,k,i,t,u)
		return true
	if b.has("relief25"):
		claim_close(s,b,k,i,t,u)
		return true
	if b.has("hall25"):
		signhall(s,b,int(b.hall25),i,t,u)
		return true
	if b.has("rescue25"):
		response86(s,b,k,i,t,u)
		return true
	if b.has("bag25"):
		liner_return(s,b,k,i,t,u)
		return true
	if b.has("pier25"):
		pier_case(s,b,int(b.pier25),i,t,u)
		return true
	if b.has("family25") or s.chapter=="084":
		family_case(s,b,k,i,t,u)
		return true
	if s.chapter=="083":
		grey_return(s,b,k,i,t,u)
		return true
	if s.chapter=="082":
		relay_shift(s,b,k,i,t,u)
		return true
	if s.chapter=="081":
		ink_hearing(s,b,k,i,t,u)
		return true
	if s.chapter=="080":
		tug_claim(s,b,k,i,t,u)
		return true
	if s.chapter=="079":
		reel_scene(s,b,k,i,t,u)
		return true
	if s.chapter=="078":
		dye_court(s,b,k,i,t,u)
		return true
	if s.chapter=="077":
		if k in [0,13,14] and (k!=0 or i<4):front_steps(s,k,i,t,u)
		elif k<2:desk_day(s,b,k,i,t,u)
		elif k<9:mortuary(s,b,k,i,t,u)
		elif k<=12:office(s,b,k,i,t,u)
		else:pigments(s,i,t,u)
		return true
	if s.chapter=="076":
		if k<=6:ward(s,b,k,i,t,u)
		elif k<=10:berth(s,k,i,t,u)
		elif k<=14:cold(s,b,k,i,t,u)
		else:signal_at_home(s,k,i,t,u)
		return true
	if s.chapter=="075":
		if k<=6:yard(s,b,k,i,t,u)
		elif k<=9:
			shot("blackout",.454 if i%2 else .321,.534,1.128+.036*u if s.who!="n" else 1.56+.067*u)
			water(.0,.93,.0,.884,g.time)
			face(s,s.who=="b")
		elif k==10:watch(s,k,i,t,u)
		elif k<=12:
			shot("darkstreet25",.222 if s.who!="b" else .39,.57,1.782+.055*u if s.who=="n" else 1.251+.038*u)
			water(.324,.757,.098,.691,g.time)
			face(s,s.who=="b")
		elif k<=16:meeting(s,k,i,t,u)
		else:window(s,i,t,u)
		return true
	return false

# Mounted displays use the same projection for the walkable room, object
# inspection and the close-up. No world-space labels drift with camera easing.
func instruments(id,r,shade):
	# Always leave the camera space before portraits, captions and hit tests.
	g.draw_set_transform(r.position,0.,r.size/Vector2(1860.,846.))
	paint_devices(id,r,shade)
	g.draw_set_transform(Vector2.ZERO)

func paint_devices(id,r,shade):
	var tm=g.time if g.cfg.motion else 1.1
	if id=="coverdesk25":
		hall_marks(shade)
	elif id in ["clearance25","silverbook"]:
		response_marks(id,tm,shade)
	elif id in ["mendingbay25","linerroom25","switchlid25"]:
		liner_marks(id,tm,shade)
	elif id=="eastpier25":
		pier_marks(tm,shade)
	elif id in ["emergentmail25","countersealed25","countervacant25"]:
		counter_marks(id,r,tm,shade)
	elif id in ["stairfive25","emulsionglass20","bookkeep20","quayframe20","weft20"]:
		family_marks(id,tm,shade)
	elif id=="greytable25":
		grey_devices(tm,shade)
	elif id=="relaydrawer25":
		shift_rack(tm,shade)
	elif id=="exhibithall25":
		var pulse=sin(2.73*tm)
		for h in 5:
			var pen=fade(PEN,.64)*shade
			ln(215.,514+h*10.,229.+fposmod(h*17.,37.),514+h*10.,pen,1.23)
			ln(345.,516+h*10.,372.+fposmod(h*27.,61.),516+h*10.,pen,1.23)
		ln(190,539.+22.*pulse,438,543.+22.*pulse,fade(COOL,.78)*shade,3.21)
		disc(324,372,7.+pulse,COOL*shade)
		var hidden=false
		if g.s.get("chapter","")=="081":
			var beat=g.flow.active().get("dark25",-1)
			hidden=(beat==3 and g.s.line>=8) or (beat==11 and g.s.mode=="talk" and g.s.line<4)
		if hidden:
			rect(757,426,65,88,Color("bcae93")*shade)
			ln(766,497,812,497,fade(PEN,.52)*shade,1.4)
		else:image_part("applicant25",Rect2(505,0,686,922),Rect2(757,426,65,88),shade)
		txt("第七号",633,436,13,PEN*shade,"bold")
		txt("09:40",628,474,14,PEN*shade,"mono")
		txt("白 序",612,503,16,PEN*shade,"serif")
		txt("02",1121,513,20,LAMPS*shade,"mono")
	elif id in ["freightramp25","windreceiver25"]:
		freight_screen(id,tm,shade)
	elif id=="courtyard25":
		for j in 3:
			var x=1381.+101.*j
			var bits=[["失联","七月十一日","港务"],["寻物","待核",""],["问询","东门",""]][j]
			if g.s.get("mode","")=="talk" and g.s.get("who","")=="n" and "挂上新牌" in g.s.get("quote","") and j==0:bits=["待复核","",""]
			for k in 3:
				center(bits[k],x,505.+k*24.,61.,12 if k==1 else 16,PEN*shade,"bold")
		center("重 印",1057.,470.,90.,17,PEN*shade,"bold")
		center("07.11",1057.,499.,90.,19,PEN*shade,"mono")
		center("港务",1057.,532.,90.,17,PEN*shade,"bold")
		for j in 3:
			ln(642.-j*7,472.+j*42.,785.-j*7,472.+j*42.,fade(PEN,.4)*shade,1.64)
			txt(["受理号","类别 03","递交日"][j],641.-j*7,465.+j*42.,16,PEN*shade,"bold")
			txt(["原号","亲领","发生日"][j],726.-j*7,465.+j*42.,16,PEN*shade,"bold")
	elif id=="emergency25":
		for j in 3:
			var x=577.+81.*j
			txt(["清创","备选","见证"][j],x+3.,428.,15,PEN*shade,"bold")
			txt(str(j+1)+" / 3",x+8.,492.,13,PEN*shade,"mono")
		var tip=fposmod(tm*.77,1.)
		var v=1053.+139.*tip
		var line_y=431.
		for count in [1086.,1125.,1163.]:
			line_y-=16.*exp(-pow((v-count)/1.6,2.))
			line_y+=8.*exp(-pow((v-count-2.8)/1.2,2.))
		disc(v,line_y,2.1,Color("dcffcc")*shade)
		frame(1160,404,29,9,MINT*shade,1.4)
		rect(1189,407,2,4,MINT*shade)
		rect(1162,406,17,5,MINT*shade)
		txt("本机",1053,415,13,MINT*shade,"bold")
		txt("07.10",1416,505,12,PEN*shade,"mono")
		txt("样票",1432,529,17,PEN*shade,"bold")
	elif id=="policebay25":
		for j in 11:
			for h in 3:
				var x=227.+h*34.-j*1.34
				ln(x,479+j*10.63,x+26.-11.*fposmod(j*.23+.73*h,1.),478+j*10.63,fade(PEN,.84)*shade,1.4)
		for row in 6:
			ln(831-7*row,555+6*row,954.-7.*row,555+6*row,fade(PEN,.58)*shade,1.13)
		disc(938,584,7.,Color("aa4b38")*shade)
		if g.s.get("chapter","")=="080":
			txt("受理窗口    /    旧港",1356,457,20,LAMPS*shade,"bold")
			ln(1358,475,1644,475,fade(COOL,.56)*shade)
			txt("工伤理赔",1357,510,22,PAPER*shade,"bold")
			txt("七月十四日    ·    异议  15",1357,553,20,COOL*shade,"bold")
			return
		var step=3
		if g.s.get("mode","")=="talk" and g.s.get("who","")=="b" and g.s.line==0 and g.cfg.motion:step=clampi(1+int(g.flow.char_time/.52),1,3)
		txt("离线演示    /   核验车",1356,455,18,LAMPS*shade,"bold")
		txt("人员",1359,486,16,PAPER*shade,"bold")
		txt("本人次数",1440,486,16,PAPER*shade,"bold")
		txt("设备流水",1556,486,16,PAPER*shade,"bold")
		ln(1358,494,1647,494,fade(COOL,.6)*shade)
		for j in step:
			var hue=(COOL if j==1 else PAPER)*shade
			txt("乙" if j==1 else "甲",1367,519+j*31,20,hue,"bold")
			txt(str(1 if j<2 else 2),1467,519+j*31,21,hue,"mono")
			txt("0"+str(41+j),1573,519+j*31,21,hue,"mono")
	elif id=="dockaid25":
		rect(266,445,65,21,fade(NAVY,.87)*shade)
		txt("登记照",273,461,15,LAMPS*shade,"bold")
		for j in 2:
			for z in 5:
				var x=372.+j*17.+z*5.
				var y=535.-z*6.+j*1.
				ln(x+4,y+2,x-1,y-2,PEN*shade,1.44)
		txt("器材",890,638,16,PAPER*shade,"bold")
		txt("空篮",890,656,16,PAPER*shade,"bold")
		txt("二号闸",1457,480,20,LAMPS*shade,"bold")
		txt("离泊记录",1576,479,17,COOL*shade,"bold")
		ln(1456,489,1661,489,fade(COOL,.46)*shade)
		txt("响铃后三分钟",1457,512,18,PAPER*shade,"bold")
		txt("货架 2     箱数未记",1457,539,19,PAPER*shade,"bold")
		disc(1649,505,3.7,fade(COOL,.65+.26*sin(3.*tm))*shade)
	elif id=="twinrise25":
		txt("北口     ‹",813,569,22,PAPER*shade,"bold")
		txt("›     南口",975,569,22,PAPER*shade,"bold")
		for j in 4:
			ln(820+16*j,580+7*j,842+16*j,580+7*j,COOL*shade,2.)
			ln(1042-16*j,580+7*j,1020-16*j,580+7*j,COOL*shade,2.)
		txt("公用灶",903,599,17,LAMPS*shade,"bold")
		txt("南口",1483,626,15,PEN*shade,"bold")
		txt("一袋",1483,649,15,PEN*shade,"bold")
		disc(1505.,599.,6.,Color("3150c8")*shade)
		for j in 12:
			var p=fposmod(tm*.27+j*.276,1.)
			var x=910.+32.*cos(p*5.+j*2.7)
			disc(x,337.-174.*p,9.+16.*p,fade(Color("fff5dd"),.09*sin(p*PI))*shade)
	elif id=="souparcade25":
		for j in 2:
			rect(953.+9.*j,211.-11.*j,130.,164.,Color("f6e3bb")*shade)
		var signed=int(g.s.flags.get("078.rpsign",-1))
		var archived=g.s.get("mode","")=="field" or g.s.get("ev",{}).has("rptab") or g.flow.active().get("dark25",0)>0
		var label=["已  领","六笼三号","两斤"]
		if archived:label=["原  榜","暂停使用","待核"]
		if signed==0:label=["更  正","六笼三号","晚班窗口"]
		if signed==1:label=["核  对","请带票号","当面查"]
		rect(962,200,130,47,Color("b43b42" if not archived else "24535b")*shade)
		center(label[0],965,233,125,23,PAPER*shade,"bold")
		center(label[1],966,286,120,20,PEN*shade,"bold")
		center(label[2],966,326,120,23,PEN*shade,"bold")
		if signed<0:
			for n in 2:
				g.draw_set_transform(r.position+Vector2(394+83*n,571+16*n)*r.size/Vector2(1860.,846.),-.11+.19*n,r.size/Vector2(1860.,846.))
				rect(3,9,85,99,fade(NAVY,.65)*shade)
				rect(0,0,84,99,Color("fff0d6")*shade)
				ln(9,28,76,28,fade(PEN,.4)*shade)
				for z in 4:ln(11,39+z*13,57+z*4,39+z*13,fade(PEN,.6)*shade)
				txt(["早班","晚班"][n],9,22,17,PEN*shade,"bold")
				circle(57,70,24,Color("a73e34")*shade,1.93)
				txt(["缺","换"][n],44,79,23,Color("a73e34")*shade,"bold")
				disc(42,4,7,LAMPS*shade)
			g.draw_set_transform(r.position,0.,r.size/Vector2(1860.,846.))
		rect(1200,439,105,37,NAVY*shade)
		txt("第六笼",1220,465,20,PAPER*shade,"bold")
	elif id=="nightdrug25" and g.s.get("chapter","")=="078":
		for j in 2:
			var x=597+j*364
			txt(["南屋    /    检封","北屋    /    交药"][j],x,178,23,COOL*shade,"bold")
			txt(["15:00","15:12"][j],x,247,40,PAPER*shade,"mono")
			txt(["准","+5 分"][j],x+165,241,23,LAMPS*shade,"bold")
			rect(330+704*j,371,175,81,NAVY*shade)
			center(["验封联","领药联"][j],330+704*j,403,175,19,PAPER*shade,"bold")
			center(["47 –","– 29"][j],330+704*j,435,175,26,COOL*shade,"mono")
	elif id=="nightdrug25":
		txt("冷藏   /   应急电芯",600,179,25,COOL*shade,"bold")
		txt("2 – 8 °C",606,249,36,PAPER*shade,"mono")
		txt("7 °C",1115,228,51,LAMPS*shade,"mono")
		var z=192.
		for n in 29:
			var next=202.+sin(n*.76)*13.+8.*cos(n*1.71)-24.*smoothstep(15.,29.,n)
			ln(855+8*n,z,863+8*n,next,MINT*shade,2.8)
			z=next
		disc(1087,z,4.2+.91*sin(tm*3.),LAMPS*shade)
		for j in 2:disc(928,421,38.+j*21.,fade(LAMPS,.11+.054*cos(tm*2.4))*shade)
	elif id=="civicstairs25":
		for n in 3:
			var p=fposmod(tm*.54+n/3.,1.)
			g.draw_arc(Vector2(582.,145.),60.+99.*p,-1.22,-.24,32,fade(COOL,.7*(1.-p))*shade,2.,true)
		for n in 37:
			var x=199.+n*18.66
			var y=505.+sin(3.47*n)*32.
			var a=.62*pow(maxf(0.,cos(n*1.191+tm*1.4)),5.)
			ln(x,y,x+12.+n%6,y-.8,fade(PAPER,a)*shade,1.82)
	elif id in ["coldgate20","wick20","floodreel25"] and g.s.get("chapter","")=="079":
		reel_meter(id,tm,shade)
	elif id=="coldgate20":
		# Lit only outside the sealed door, shared with the evidence view.
		rect(54,297,157,87,fade(NAVY,.96)*shade)
		txt("4 °C",73,331,22,COOL*shade,"mono")
		txt("100 L",73,370,30,LAMPS*shade,"mono")
		for j in 3:
			txt(["裁定","笔录","指令"][j],610+81*j,456,16,PEN*shade,"bold")

func blue(s,k,i,t,u):
	shot("homeport",.425 if s.who!="何阿姨" else .351,.448,1.13+.039*u if s.who!="n" or not i else 1.527+.04*u)
	water(.654,.997,.04,.75,g.time,.238)
	if k==0 and i in [4,11] or k==1 and i==2:
		gradient(0,0,W,H,fade(NAVY,.29),fade(NAVY,.74))
		g.draw_set_transform(Vector2(807,432.+105.*(1.-smoothstep(.0,.6,t))),-.081)
		rect(-332,-145,700,335,fade(NAVY,.5))
		rect(-356,-165,708,345,Color("e5d8ba"))
		for j in 2:
			var z=-123+j*139
			rect(-314,z,630,101,Color("aac6d6") if j else Color("c6dce2"))
			if j==0:
				poly([Vector2(-283,z+56),Vector2(-236,z+29),Vector2(-248,z+54),Vector2(-237,z+80)],PEN)
				g.draw_arc(Vector2(-276,z+32),27,.82,2.73,25,PEN,3.,true)
			else:
				frame(-288,z+27,33,48,PEN,3.)
				frame(-249,z+27,32,48,PEN,3.)
			txt("细蓝" if j==0 else "厚帆",-168,z+63,30,PEN,"heading")
			txt("暂存" if j==0 else "候船棚",8,z+62,24,PEN,"bold")
			txt("实领",181,z+39,17,PEN,"bold")
			ln(183,z+74,283,z+74,PEN,1.4)
		g.draw_set_transform(Vector2.ZERO)
	elif s.who=="n":
		if i==8:g.stage.portrait("许芮","soft",509,true,1.05,923)
	else:face(s,s.who in LEFT,1.056 if s.who!="何阿姨" else 1.017)

func tickets(t,show_back=false):
	for j in 2:
		var u=smoothstep(.0,.55,t-.14*j)
		var ang=(-.098 if j==0 else .063)+(1.-u)*.14
		g.draw_set_transform(Vector2(535+j*525,416.+219.*(1.-u)+18.*j),ang,Vector2.ONE*(.94+.06*u))
		var flat=Color("abccdf") if j==0 else Color("fff1cf")
		rect(-224,-159,483,370,fade(NAVY,.51))
		rect(-234,-175,472,366,flat)
		for row in 3:
			disc(-199.,-141.+32.*row,6.,fade(PEN,.66))
		txt(["07.09    回诊联","07.10    候诊号"][j],-154,-101,30,PEN,"bold")
		for x in 26:ln(-211+x*16,-59,-202+x*16,-59,PEN,1.57)
		if j and show_back:
			center("复评   /   转急救床",-221,42,442,35,Color("89372e"),"heading")
			center("姚仲明     寇琳",-221,132,442,28,PEN,"bold")
		else:
			center(["103","148"][j],-216,47,432,91,PEN,"mono")
			center("昨晚领过" if not j else "今早重排",-221,134,442,28,PEN,"bold")
		g.draw_set_transform(Vector2.ZERO)

func sunrise(s,i,t,u):
	var d=g.stage.directing
	if i==0:
		if t<1.:d.draw_cel("oldsun25",.87,.431,3.39+.067*u,.424)
		else:d.draw_cel("oldsun25",.415,.29,1.001+.038*u,.462)
	elif i==1:d.draw_cel("oldsun25",.212,.245,2.111+.053*u,.414)
	elif i==2:d.draw_cel("oldsun25",.313,.528,1.894+.068*u,.432)
	else:d.draw_cel("oldsun25",.637,.25,1.81+.037*u,.444)
	g.draw_set_transform(d.at(.357,.432),.212,d.loc.size/Vector2(1672.,941.))
	txt("148",-16,-2,13,PEN,"mono")
	txt("103",12,10,13,PEN,"mono")
	g.draw_set_transform(Vector2.ZERO)
	if g.cfg.motion and g.shell.panel=="":
		if not g.has_tex("oldsunspeech25"):return
		for p in ["孙伯","寇琳"]:
			var a=p=="孙伯"
			if g.stage.acting.blink_at(p):
				d.pose_layer("oldsunspeech25",Rect2(397,177,44,29) if a else Rect2(876,132,29,25))
				d.pose_layer("oldsunspeech25",Rect2(448,174,19,22) if a else Rect2(916,137,43,27))
				if g.is_replay:record_layer(p,false)
			if s.who==p and g.stage.acting.utter(p):
				d.pose_layer("oldsunspeech25",Rect2(438,222,39,24) if a else Rect2(896,180,32,19))
				if g.is_replay:record_layer(p,true)

func record_layer(p,lips):
	var artist=g.stage.acting
	if artist.last_stamp!=g.time:
		artist.evidence.clear()
		artist.last_stamp=g.time
	artist.evidence[("speech_" if lips else "blink_")+"oldsun25_"+p]=true

func ward(s,b,k,i,t,u):
	var left=s.who in ["b","孙伯","救护员孔澜"]
	if k==0 and i<=3:
		sunrise(s,i,t,u)
		return
	if k==0:
		shot("emergency25",.242 if i==4 else .45,.521,1.087+.05*u if i==4 else 1.37+.04*u)
		water(.365,.632,.13,.42,g.time,.17)
		if i==4:g.stage.portrait("寇琳","focus",1128,true,.979,928)
		else:face(s,left)
		return
	if k==1:
		var item=g.stage.dock().file_at(s,b).get("id","")
		match item:
			"med":shot("emergency25",.241 if not left else .148,.519,1.838+.056*u)
			"queue":
				if s.who=="孙伯":sunrise(s,1,t,u)
				elif s.who=="寇琳":sunrise(s,3,t,u)
				else:shot("emergency25",.764,.596,2.96+.066*u)
				rect(101,175,273,52,fade(NAVY,.90))
				txt("几分钟前   /   楼下",122,211,23,LAMPS,"bold")
				return
			"form":shot("emergency25",.475 if not left else .268,.529,1.883+.05*u)
			"monitor":shot("emergency25",.616 if s.who=="n" else .683 if not left else .503,.5,2.82+.089*u if s.who=="n" else 1.722+.053*u)
			_:shot("emergency25",.475,.502,1.318+.03*u)
		if item=="med" and left:
			shot("emergency25",.155,.517,2.913+.063*u)
		elif s.who!="n":g.stage.portrait(s.who,s.mood,413 if left else 1163,true,1.013,924)
		return
	if k==2:
		if s.who=="n":
			shot("emergency25",.395 if not i else .419,.546,2.66+.19*u)
			if i==4:
				var r=g.stage.directing.loc
				g.draw_set_transform(r.position,0.,r.size/Vector2(1860.,846.))
				rect(760,389,67,23,LAMPS)
				txt("待补号",767,407,14,PEN,"bold")
				for row in 2:ln(756,469+row*7,786,468+row*7,PEN,1.47)
				disc(794,484,7,fade(Color("a33825"),.81))
				g.draw_set_transform(Vector2.ZERO)
		else:
			shot("emergency25",.481 if not left else .251,.464,1.646+.051*u)
			g.stage.portrait(s.who,s.mood,456 if left else 1144,true,1.064,936)
		return
	var slip=k==3 and i in [4,5,6] or k==6 and i==0
	shot("wardline25",.58 if left else .29,.491,1.302+.06*u)
	if slip:
		rect(0,0,W,H,fade(NAVY,.55))
		tickets(t+.4 if i in [0,4] else 2.,k==6)
	elif k==3 and i==0:
		var v=smoothstep(.0,.46,t)
		g.stage.portrait("孙伯","shock",533,false,1.04,944.+v*121.)
	elif k==3 and i==8:g.stage.portrait("姚仲明","focus",997,true,1.172,1027)
	elif k==6 and i==3:
		rect(0,0,W,H,fade(NAVY,.44))
		g.draw_set_transform(Vector2(810,366.+180.*(1.-smoothstep(.0,.77,t))),.014)
		rect(-454,-125,922,244,Color("f4e3c2"))
		center("急 诊 复 评",-445,-12,890,60,PEN,"heading")
		center("有不适请举手，昨晚的旧票也可以用",-440,68,884,33,PEN,"bold")
		g.draw_set_transform(Vector2.ZERO)
	elif s.who=="孙伯":g.stage.portrait("孙伯","shock",544,true,1.205,1136.)
	else:face(s,left,1.153 if k==3 else 1.041)

func berth(s,k,i,t,u):
	var left=s.who in ["b","伍程","叶淑","救护员孔澜"]
	match k:
		7,8:
			if k==7 and s.who=="救护员孔澜":
				shot("nightdrug25",.789,.457,1.461+.039*u)
			elif k==8 and i==0:
				shot("nightdrug25",.505,.39,1.149+.175*u)
			elif k==8 and i==4:shot("nightdrug25",.82,.711,2.625+.18*u)
			elif s.who=="n":shot("nightdrug25",.865,.723,1.933+.10*u)
			else:shot("nightdrug25",.588 if not left else .341,.39,1.412+.031*u)
			face(s,left,1.046)
		9:
			if i==0:shot("quayframe20",.405,.437,1.01+.071*u)
			elif i in [4,5]:
				shot("quayframe20",.269,.562,2.25+.082*u)
				rect(0.,0.,W,H,fade(NAVY,.48))
				g.draw_set_transform(Vector2(790.,406.),-.046)
				rect(-476,-172,958,355,Color("fff3d2"))
				txt("原始工时卡    /    上船年份",-411,-112,24,PEN,"bold")
				for j in 2:
					var yy=-16+116*j
					ln(-413,yy-57,412,yy-57,fade(PEN,.6),1.4)
					txt(["上一行","伍程"][j],-410,yy+14,37,PEN,"heading")
					txt(["11835","11837"][j],-125,yy+14,41,PEN,"mono")
					txt("领薪",191,yy+11,22,PEN,"bold")
					for n in 8:g.draw_arc(Vector2(325.,yy-6.),8.+n*3.1,.34*n,5.12+.34*n,31,fade(Color("974334"),.67),1.66,true)
				g.draw_set_transform(Vector2.ZERO)
			else:
				shot("quayframe20",.347 if i<7 else .691,.45,1.334+.032*u if i<7 else 1.485+.048*u)
				face(s,left,1.104 if i>=7 else 1.004)
		10:
			if i in [0,2]:
				shot("civicstairs25",.521 if i==0 else .307,.416 if i==0 else .229,1.045+.04*u if i==0 else 1.98+.036*u)
				rect(953,222,465,292,fade(NAVY,.928))
				txt("行政零四    /    临时授权",993,282,26,LAMPS,"bold")
				for j in 3:
					disc(1006,346.+55.*j,5.,COOL)
					txt(["应急照明","饮水调度","治安广播"][j],1043,354+j*55,27,PAPER,"bold")
			elif i in [3,6]:
				shot("civicstairs25",.764 if i==3 else .523,.58,1.715+.057*u)
				if i==3:g.stage.portrait("叶淑","soft",515,false,1.067,923)
				else:g.stage.portrait("j","soft",1056,false,1.139,949)
			else:
				shot("civicstairs25",.661 if i<7 else .444,.433,1.398+.035*u)
				face(s,left,1.151 if i in [1,5] else 1.038)

func cold(s,b,k,i,t,u):
	var id=g.stage.dock().file_at(s,b).get("id","")
	var left=s.who=="b"
	if id=="seal":
		shot("coldgate20",.843,.459,1.88+.058*u)
		g.stage.portrait(s.who,s.mood,931,true,1.071,962.)
	elif id=="catalog":
		shot("coldgate20",.491 if not left else .324,.529,1.832+.046*u)
		g.stage.portrait(s.who,s.mood,417 if left else 1146,true,1.087,958.)
	elif id=="fuel" or k==12 and i in [1,2] or k==13 and i==1:
		shot("coldgate20",.23,.521,1.843+.056*u)
		if s.who=="b":return
		g.stage.portrait(s.who,s.mood,1040,true,1.115,947.)
	elif k==12 and i==0:
		shot("coldgate20",.367,.492,1.79+.053*u)
		g.draw_set_transform(Vector2(810.,406.),.054)
		rect(-385,-192,776,372,Color("fae1a5"))
		txt("冷备间    /    调档通知",-311,-102,29,PEN,"bold")
		ln(-313,-61,308,-61,PEN,2.)
		txt("今晚升一档",-312,21,42,PEN,"heading")
		txt("签发人",-312,123,27,PEN,"bold")
		ln(-184,126,54,126,PEN,2.)
		circle(232,73,66,Color("a25b45"),3.)
		center("收讫",179,86,106,31,Color("a25b45"),"heading")
		g.draw_set_transform(Vector2.ZERO)
	else:
		shot("coldgate20",.461 if s.who=="n" else .636 if left else .47,.442,1.906+.08*u if s.who=="n" else 1.225+.03*u)
		face(s,left)

func signal_at_home(s,k,i,t,u):
	if k==15:
		shot("homeport",.368 if i!=5 else .453,.404 if i!=5 else .568,1.13+.048*u if i!=5 else 1.793+.06*u)
		if i==0:g.stage.portrait("t","calm",1134,false,1.024,933)
		elif i==5:g.stage.portrait("t","focus",1142,true,1.18,977)
		else:face(s,s.who=="b")
		return
	shot("lowcell",.46 if i==7 else .503,.51,1.122+.058*u if i in [0,7] else 1.756+.048*u)
	if i==7:return
	if i in [3,6]:
		face(s,true,1.118)
		return
	var overlay=i>=4
	var first=i==0
	var scale_=smoothstep(.01,.34,t) if first else 1.
	g.draw_set_transform(Vector2(826.,377.),0.,Vector2(1.,maxf(.023,scale_)))
	rect(-455,-162,898,313,fade(NAVY,.88))
	txt("中继站外   ×   今晚的收音" if overlay else "应急短波    /    本机收音",-406,-102,26,LIT,"bold")
	right("尾音对照" if overlay else "约 40 秒" if i>=2 else "接收中",170,-102,208,22,LAMPS,"bold")
	for j in 5:ln(-404,-55+43*j,388,-55+43*j,fade(COOL,.153))
	for j in 73:
		var x=-403.+10.8*j
		if overlay:
			var dy=39.+7.*sin(j*1.33)+2.*cos(j*2.4)
			var ref=dy-72.*exp(-pow((j-55.)/8.,2.))
			var now=dy-66.*exp(-pow((j-58.)/8.6,2.))+17.
			disc(x,ref,3.55,COOL)
			if j<t*87. or i==5:disc(x,now,3.55,LAMPS)
		else:
			var amp=absf(sin(j*.26))*(11.+45.*absf(sin(j*.784-t*6.))) if i!=2 else 5.+7.*sin(j*.31-t*3.6)
			ln(x,21.-amp,x,21.+amp,LIT,3.7)
	g.draw_set_transform(Vector2.ZERO)

func ramp(s,b,k,i,t,u):
	var lane=b.ramp25
	var loading=lane[0]=="1"
	var left=s.who in LEFT
	var speaker=s.who not in ["n","s"]
	if k==0 and i==0:
		shot("medramp25",.36 if loading else .701,.501,1.024+.079*u)
	elif k==2 and not i or k==0 and i==3 or k==0 and i==2 and lane=="11":
		var focus=Vector2(.835,.481) if lane=="00" else Vector2(.712,.642)
		if lane=="11" and k==0 and i==2:focus=Vector2(.21,.613)
		shot("medramp25",focus.x,focus.y,1.858+.081*u)
		if lane=="10":
			rect(0,0,W,H,fade(NAVY,.65))
			g.draw_set_transform(Vector2(756.,375.),-.083)
			rect(-450,-228,966,463,fade(NAVY,.92))
			txt("七号泊位     /     车载巡检",-402,-159,25,PAPER,"bold")
			txt("城侧",-401,38,22,COOL,"bold")
			txt("水侧",284,38,22,COOL,"bold")
			for j in 9:
				var x=-218.+184.*(j%3)
				var y=-112.+124.*floori(j/3.)
				var hue=SUN if j==0 else COOL if j==1 else DIM
				frame(x-23,y-2,109,68,fade(hue,.52),1.)
				poly([Vector2(x,y+53),Vector2(x+13,y+8),Vector2(x+46,y+8),Vector2(x+59,y+53)],fade(hue,.81))
				if j in [0,1]:txt("裂" if not j else "完",x+20,y+45,19,NAVY,"bold")
			txt("入口   ←",247,179,25,LAMPS,"bold")
			g.draw_set_transform(Vector2.ZERO)
		elif lane=="00":
			var p=g.stage.directing.at(.885,.466)
			txt("三号楼",p.x-34,p.y+36,21,PAPER,"bold")
		elif not (k==0 and i==2):
			var v=b if k==2 else {}
			if not v.is_empty():
				rect(0,0,W,H,fade(NAVY,.5))
				g.draw_set_transform(Vector2(804.,383.),-.039)
				rect(-373,-175,748,369,Color("eae3d8"))
				for y in 5:
					for x in 5:
						if b.front[y][x]!="1":continue
						var fresh=(y==0 if lane=="11" else x==0)
						var pos=Vector2(-283.+x*74.,-121.+y*66.)
						disc(pos.x,pos.y,10.,PEN)
						if fresh:circle(pos.x,pos.y,22.,Color("c7663e"),4.)
				txt("维修栏" if lane=="11" else "装订边",119,-73,28,PEN,"heading")
				txt("多出两孔",119,-27,21,PEN,"bold")
				ln(114,12,324,12,PEN,1.)
				txt("家属签收",119,64,22,PEN,"bold")
				ln(119,132,324,132,PEN,1.5)
				g.draw_set_transform(Vector2.ZERO)
	elif k==3 and lane=="11":
		# The load has been removed. Keep the empty signature desk in shot.
		shot("medramp25",.725,.62,2.33+.043*u)
		if speaker:face(s,left)
	else:
		shot("medramp25",.328 if loading else .641,.475,1.201+.039*u if k==0 else 1.39+.041*u)
		if speaker:face(s,left,1.034)

func liner(s,b,k,i,t,u):
	var d=g.stage.directing
	var man=s.who=="骆麦冬"
	if k==0 and i in [0,1,3,4,6] or k==2 and i==0 and t<.97:
		if k==2 or i==6 or i==0 and t<1.:
			d.draw_cel("liners25",.419 if i==6 else .526,.847,2.63+.121*u,.464)
			return
		if i==0 or i==1 and t<.48:d.draw_cel("liners25",.495,.421,1.011+.023*u,.448)
		elif i==4:d.draw_cel("liners25",.714,.284,1.669+.041*u,.464)
		else:d.draw_cel("liners25",.321,.261,1.738+.067*u,.426)
		water(.445,.643,.007,.294,g.time,.189)
		if not g.cfg.motion or g.shell.panel!="":return
		for person in ["骆麦冬","柳舫"]:
			var actor=g.stage.acting
			var side=person=="骆麦冬"
			if actor.last_stamp!=g.time:
				actor.evidence.clear()
				actor.last_stamp=g.time
			if actor.utter(person):
				d.pose_layer("liners25speech",Rect2(543,302,55,29) if side else Rect2(1187,294,61,32))
				actor.evidence["speech_liners25_"+person]=true
			if actor.blink_at(person):
				for r in ([Rect2(521,211,78,41),Rect2(618,237,34,23)] if side else [Rect2(1156,207,46,32),Rect2(1231,218,76,37)]):
					d.pose_layer("liners25speech",r)
				actor.evidence["blink_liners25_"+person]=true
		return
	if k==1 or k==2 and i==0:
		var item=g.stage.dock().file_at(s,b).get("id","") if k==1 else "vbox"
		match item:
			"vbox":
				shot("dockaid25",.243,.598,2.6+.104*u)
				if k==2:
					var p=d.at(.211,.618)
					g.draw_arc(p,102.,-.28,6.*smoothstep(.97,1.61,t)-.25,50,COOL,3.25,true)
				else:g.stage.portrait(s.who,s.mood,1201.,true,1.042,933.)
			"vloose":
				shot("dockaid25",.412,.739,2.181+.074*u)
				g.stage.portrait(s.who,s.mood,422.,true,1.073,956.)
			"vclock":shot("dockaid25",.842,.591,2.952+.083*u)
		return
	if k==2 and i==4:
		shot("dockaid25",.672,.41,1.06+.08*u)
		water(.0,.583,.04,.612,g.time)
		return
	shot("dockaid25",.378 if k==0 else .575,.43,1.236+.031*u if k==0 else 1.47+.045*u)
	face(s,s.who=="b" or man,1.083 if man else 1.027)

# Both drawings were inked in reverse. Mirror the whole shot, including
# its facial animation, to preserve the mark under Bai's right eye.
func at_eye_level(s,x,y,z,cy):
	var d=g.stage.directing
	g.draw_set_transform(Vector2(W,0.),0.,Vector2(-1.,1.))
	d.draw_cel("stepboy25",x,y,z,cy)
	if g.stage.face_trace25!=null and y<.8:g.stage.face_trace25.append([s.who,"stepboy25",s.who in ["b","阿湛"]])
	if g.cfg.motion and g.shell.panel=="":
		var a=g.stage.acting
		if a.last_stamp!=g.time:
			a.last_stamp=g.time
			a.evidence.clear()
		for h in ["b","阿湛"]:
			if a.utter(h):
				d.pose_layer("stepboy25speech",Rect2(1039,386,37,23) if h=="b" else Rect2(464,492,35,27))
				a.evidence["speech_stepboy25_"+h]=true
			if a.blink_at(h):
				if h=="b":d.pose_layer("stepboy25speech",Rect2(1035,315,62,28))
				else:
					d.pose_layer("stepboy25speech",Rect2(395,432,59,52))
					d.pose_layer("stepboy25speech",Rect2(467,414,34,51))
				a.evidence["blink_stepboy25_"+h]=true
	g.draw_set_transform(Vector2.ZERO)

func front_steps(s,k,i,t,u):
	var boy=s.who=="阿湛"
	var entry=k==0
	if k==13 and i==9 or k==14 and boy:
		shot("policebay25",.469,.341,1.557+.035*u)
		g.stage.portrait("阿湛","soft" if s.who=="n" else s.mood,522,boy,.955,891)
		return
	if k==13 and i in [7,8] or k==14:
		shot("policebay25",.562 if s.who!="b" else .37,.321,1.385+.033*u)
		if s.who=="n":
			shot("policebay25",.804,.616,2.475+.075*u)
			var q=g.stage.directing.loc
			g.draw_set_transform(q.position,0.,q.size/Vector2(1860.,846.))
			rect(1341,430,318,164,NAVY)
			txt("联网核验",1368,470,24,DIM,"bold")
			disc(1597,462,7.,DIM)
			ln(1366,492,1637,492,fade(COOL,.5),1.5)
			txt("本机手写    /    可用",1368,545,24,COOL,"bold")
			g.draw_set_transform(Vector2.ZERO)
		else:face(s,s.who=="b")
		return
	if k==13 and i==2:
		# Tan is at the door, above the listening child.
		g.stage.directing.draw_cel("stepboy25",.113,.128,4.082+.086*u,.372)
		g.stage.portrait("t",s.mood,976,true,1.136,946)
		return
	if entry and i==0:
		if t<1.23:at_eye_level(s,.427,.862,3.319+.14*u,.528)
		else:at_eye_level(s,.497,.46,1.006+.025*u,.47)
	elif k==13 and i==0:
		at_eye_level(s,.449,.564,1.344+.094*u,.471)
	elif i==1 or k==13 and i==6:at_eye_level(s,.474,.439,1.182+.064*u,.472)
	elif boy:at_eye_level(s,.257,.475,1.918+.056*u,.422)
	else:at_eye_level(s,.642,.334,1.746+.054*u,.404)
	if not entry:gradient(0,0,W,H,Color(.54,.27,.16,.071),Color(.38,.18,.12,.189))

func desk_day(s,b,k,i,t,u):
	var item=g.stage.dock().file_at(s,b).get("id","") if k==1 else ""
	var left=s.who=="b"
	if item=="book" or k==0 and i==5:
		shot("policebay25",.217,.588,2.123+.083*u)
		if not left:g.stage.portrait("t",s.mood,1173,true,1.099,954)
	elif item=="cache" or k==0 and i in [7,8,9]:
		shot("policebay25",.484,.635,2.132+.087*u)
		if i==7:face(s,false)
		else:
			rect(0,0,W,H,fade(NAVY,.48))
			g.draw_set_transform(Vector2(762.,376.+143.*(1.-smoothstep(.0,.46,t))),-.044)
			for j in 3:rect(-388+10*j,-218-9*j,794,445,Color(["a8abbc","c7c5be","fff2cf"][j]))
			txt("应 急 重 印     /    行 程",-314,-161,25,PEN,"bold")
			right("02 / 06",152,-161,197,27,PEN,"mono")
			ln(-316,-127,348,-127,PEN,2.)
			txt("07.05    09:40",-313,-57,40,PEN,"mono")
			txt("白序   ·   本人到场",-311,5,32,PEN,"heading")
			txt("市政厅       领取重建许可",-311,67,29,PEN,"bold")
			ln(-315,106,348,106,fade(PEN,.41),1.51)
			txt("诊断机   03",-312,163,23,PEN,"bold")
			right("完整度   96%",48,163,299,25,Color("944d37"),"bold")
			g.draw_set_transform(Vector2.ZERO)
	elif item=="index":
		shot("policebay25",.807,.602,2.43+.066*u)
	elif i==4:shot("policebay25",.43,.367,1.0+.061*u)
	else:
		shot("policebay25",.423 if left else .624,.427,1.412+.059*u if i>=10 else 1.243+.061*u)
		face(s,left,1.099 if i in [6,10,12] else 1.032)

func mortuary(s,b,k,i,t,u):
	var left=s.who in ["b","许寒秋"]
	if k==2 and i==0 or k==7 and i==3:
		shot("memorial25",.843,.618,2.346+.069*u)
		if i==3:g.stage.portrait("范伯",s.mood,1088,true,1.071,935)
		return
	if k==2 and i>=3:
		shot("morilight",.491 if i==3 else .648 if i>=6 else .317,.46,1.05+.079*u if i==3 else 1.46+.053*u)
		if i==7:
			g.draw_set_transform(Vector2(790,414),-.053)
			rect(-423,-208,879,379,Color("dadee0"))
			rect(-399,-183,826,328,Color("ede4cf"))
			txt("遗物核封    /    馆方留存",-341,-111,28,PEN,"heading")
			ln(-339,-75,373,-75,PEN,1.45)
			txt("07.05    09:40",-340,-5,41,PEN,"mono")
			txt("重建师     白序",-338,82,29,PEN,"bold")
			right("馆员     范",91,82,257,29,PEN,"bold")
			poly([Vector2(104,-203),Vector2(257,-203),Vector2(-14,162),Vector2(-166,162)],fade(Color.WHITE,.259))
			g.draw_set_transform(Vector2.ZERO)
		elif i==3:
			txt("04 °C",271,296,36,LIT,"mono")
		else:face(s,left,1.146 if i==8 else 1.044)
		return
	shot("memorial25",.705 if k==2 else .447 if k==6 else .618,.467,1.032+.053*u if i==0 else 1.403+.06*u)
	if k==6 and i in [0,3] or k==7 and i==0:
		gradient(0,0,W,H,fade(NAVY,.32),fade(NAVY,.72))
		g.draw_set_transform(Vector2(765.+188.*(1.-smoothstep(.0,.64,t)),391.),-.041)
		if k==6:
			for j in 3:
				var points=[]
				for p in [Vector2(-317,-131),Vector2(-249,-192),Vector2(300,-192),Vector2(360,-125),Vector2(360,104),Vector2(303,153),Vector2(-263,153),Vector2(-317,104)]:
					points.append(p*(1.-j*.049))
				poly(points,Color(["88b3d4","203859","eaefef"][j]))
			rect(-268,-74,574,38,Color("5482bd"))
			if i==0:center("白先生",-265,63,550,47,PEN,"heading")
			else:
				center("开盖时间     /     本机", -261,23,555,29,PEN,"bold")
				center("11:43        12:09",-242,83,509,34,PEN,"mono")
		else:
			rect(-331,-154,701,314,Color("f8eacf"))
			txt("归并庭    /    自愿留印",-288,-85,23,PEN,"bold")
			txt("本人拇指",-285,-9,31,PEN,"heading")
			txt("11842 年",-283,74,26,PEN,"mono")
			for j in 27:
				var line=PackedVector2Array()
				var slip=.04*(j%8)
				for n in 94:
					var phi=lerpf(-2.18+slip,3.68+.18*sin(j),n/93.)
					var rad=3.+3.28*j+.48*phi
					var x=cos(phi)*rad
					var y=sin(phi)*(1.20*rad+3.*cos(phi))
					line.append(Vector2(183.+x+.35*y,5.+y-.12*x+.086*absf(x)))
				g.draw_polyline(line,fade(PEN,.63),1.73,true)
		g.draw_set_transform(Vector2.ZERO)
	elif s.who=="n":
		if k==2:g.stage.portrait("许寒秋","calm",541,false,1.03,934)
		elif k==6:g.stage.portrait("j","focus",1009,false,1.128,984)
	else:face(s,left,1.04 if k==6 else 1.124)

func office(s,b,k,i,t,u):
	var left=s.who=="b"
	var paper=k==9 and i in [2,5] or k==12 and s.dialogue==b.hit and i==0
	shot("deedhall25",.464 if left else .599,.511 if i!=0 else .384,1.378+.071*u if i>0 else 1.082+.073*u)
	if paper:
		var logbook=k==12 or i==5
		rect(0,0,W,H,fade(NAVY,.67))
		if logbook:
			g.draw_set_transform(Vector2(810.,366.),.037)
			rect(-454,-178,901,386,Color("dbeaec"))
			txt("分院登记总机    /    值班抄件",-390,-112,31,PEN,"heading")
			ln(-391,-76,372,-76,fade(PEN,.44),1.37)
			txt("07.01 – 07.09",-392,4,29,PEN,"mono")
			txt("来电    68 通",-393,97,32,PEN,"bold")
			if k==12:txt("白序号码    0 通",38,97,31,Color("944033"),"bold")
			else:
				circle(275,68,74.,Color("a84830"),3.)
				txt("冯弦",241,81,31,Color("a84830"),"heading")
			g.draw_set_transform(Vector2.ZERO)
		else:
			for j in 2:
				var phase=smoothstep(.0,.46,t-j*.19)
				g.draw_set_transform(Vector2(518.+j*566.,388.+127.*(1.-phase)+18.*j),-.076 if not j else .04)
				rect(-267,-194,549,392,Color("faf0cf") if not j else Color("c0dfef"))
				txt("重建许可    07",-222,-133,25,PEN,"bold")
				ln(-222,-103,238,-103,PEN,1.62)
				txt("领取联" if j else "申请联",-222,-36,32,PEN,"heading")
				txt("白  序",-217,80,48,PEN,"heading")
				# A magnified pen exit, not a verdict on authorship.
				circle(116,46,102,fade(PEN,.38),1.8)
				ln(47,32,126,28,Color("333c83"),6.)
				ln(124,28,184,28 if j else 67,Color("333c83"),6.)
				g.draw_set_transform(Vector2.ZERO)
	elif i==0 and k==9:
		rect(974,242,372,92,fade(NAVY,.81))
		txt("03    重建许可",1036,304,36,PAPER,"heading")
	else:face(s,left,1.155 if k==9 and i>=7 else 1.034)

func pigments(s,i,t,u):
	if i==0:shot("inkshop25",.472,.483,1.01+.121*u)
	elif i==3:
		shot("inkshop25",.507,.555,2.644+.074*u)
	elif i==4 or i==9:
		shot("inkshop25",.89,.432,2.132+.103*u)
		if i==4:g.stage.portrait("芙蕾·瑟恩","soft",1054,false,.989,918)
		else:
			rect(362,295,882,146,fade(NAVY,.87))
			txt("关女士    /    短波留言",401,349,24,LAMPS,"bold")
			txt("明早，南区九号院。",404,404,35,LIT,"heading")
	elif i==7:
		shot("inkshop25",.721,.45,1.732+.103*u)
		g.draw_set_transform(Vector2(778.,415.+154.*(1.-smoothstep(.0,.61,t))),-.067)
		rect(-405,-178,817,346,Color("f6e7c7"))
		txt("寻 人 登 记",-331,-106,28,PEN,"heading")
		txt("姓名",-331,-6,24,PEN,"bold")
		ln(-246,5,346,5,PEN,1.5)
		txt("住址",-331,92,24,PEN,"bold")
		ln(-246,99,346,99,PEN,1.5)
		g.draw_set_transform(Vector2.ZERO)
	else:
		shot("inkshop25",.409 if i<4 else .812,.46,1.446+.042*u if i<4 else 1.599+.063*u)
		face(s,s.who=="b",1.132 if i>=4 else 1.081)

func radio_return(s):
	var local=s.who=="司机荆卉" or "荆卉" in s.quote
	shot("courtyard25",.461 if local else .812,.328,1.49 if local else 1.714)
	if local:
		face(s,true)
		return
	radio_band(s,"医院互助台" if s.who!="药师潘洁" and "药房" not in s.quote else "医院药房")

func radio_band(s,hub):
	gradient(0,0,W,H,fade(NAVY,.62),fade(NAVY,.14),true)
	if s.who!="n":face(s,true)
	var x=817. if s.who!="n" else 541.
	edge_band(x,254.,hub+"    /    短波")
	var done=g.flow.visible>=s.quote.length()
	for j in 30:
		var amp=4. if done or not g.cfg.motion else 3.+41.*absf(sin(j*1.78+g.time*7.)*cos(j*.182))
		ln(x+32+j*14.,414.-amp,x+32+j*14.,414.+amp,COOL,3.)

func edge_band(x,y,what):
	rect(x,y,490.,70.,fade(NAVY,.89))
	rect(x,y,5.,70.,LAMPS)
	txt(what,x+32.,y+46.,26,LIT,"bold")

func dye_court(s,b,k,i,t,u):
	var left=s.who in ["关素蘅","b","阿湛","许寒秋"]
	var plain=s.who in ["n","s"]
	var close=1.433+.042*u
	var press=smoothstep(.0,.55,t)
	if k<=4:
		var focus=g.stage.dock().file_at(s,b).get("id","") if k==2 else ""
		if k==0 and i==0 or k==3 and i==3 or k==4 and i==4:
			shot("courtyard25",.756,.593,1.04+.45*u if k==0 else 2.713+.24*u)
			return
		if k==0 and i==6 or focus!="" and (i==0 or focus=="map"):
			var lens=preload("res://world/traceplate.gd").new(g)
			shot("courtyard25",{"tag":.171,"map":.376,"stamp":.784}.get(focus,.592),.51,1.756+.091*u)
			rect(0,0,W,H,fade(NAVY,.48))
			if focus=="":
				lens.photograph("tag",Vector2(596,371),551.,-.121)
				lens.photograph("civil",Vector2(958.+178.*(1.-press),401.),619.,.116)
			else:
				lens.photograph(focus,Vector2(808.,399.+148.*(1.-press)),618.,-.049)
			return
		if k==3 and i==0:
			shot("courtyard25",.724,.35,1.181+.062*u)
			g.stage.portrait("夏帆","calm",1056,false,1.045,950)
			return
		shot("courtyard25",.18 if left else .675,.392 if k!=1 else .227,close if k!=1 else 1.875+.022*u)
		if k==3 and i==6:g.stage.portrait("关素蘅","focus",514,false,1.123,996.)
		elif not plain:face(s,left,1.142 if i in [5,7,9] and k==0 or k==3 and i==7 else 1.055)
	elif k==12:
		if i<5:
			meeting(s,15,i,t,u)
			return
		shot("blacklift25",.735,.807,2.739+.133*u)
		rect(0,0,W,H,fade(NAVY,.46))
		for j in 3:
			var elapsed=smoothstep(.0,.694,t)
			var spread=1. if i==6 else elapsed
			g.draw_set_transform(Vector2(770.+(j-1)*420.*spread,389.+24.*j),-.149+.132*j*spread)
			rect(-236,-218,489,400,Color(["d1d7c9","c1d3e0","ffe9c2"][j]))
			txt("调拨联   /   "+["医点","港务","档案馆"][j],-98,-154,26,PEN,"heading")
			ln(-101,-122,202,-122,PEN,1.69)
			txt("✓    已领",29,-42,31,Color("8f3c26"),"bold")
			txt("收货人",-29,67,23,PEN,"bold")
			ln(-40,115,199,115,PEN,2.)
		g.draw_set_transform(Vector2.ZERO)
	elif k==11 and (s.who=="许芮" or "病历号" in s.quote):
		shot("councilrepair",.474,.354,1.26+.049*u)
		radio_band(s,"医院互助台")
	else:
		shot("medoffice" if k<11 else "councilrepair",.218 if left else .779,.502,1.12+.041*u if plain else close)
		if k>=9:gradient(0,0,W,H,fade(Color("ee8743"),.086),fade(NAVY,.23))
		if k==5 and i in [5,6] or k==6 and i==0:
			var stop=k==6 or i==6 and t>.5
			var x=204.
			rect(x,188,476,368,fade(NAVY,.939))
			txt("应急重印    /    "+("已停机" if stop else "出件匣"),x+44,251,26,LAMPS if stop else COOL,"bold")
			for j in 3:
				txt(["重印","发出","留存"][j],x+47,330+82*j,28,LIT,"bold")
				right(["742","104","638"][j],x+194,331+82*j,203,40,COOL if j==1 else PAPER,"mono")
		if not plain:face(s,left,1.119 if k==8 else 1.057)
		elif k==9 and i==0:g.stage.portrait("许寒秋","calm",471,false,1.053,948)
		elif k==6 and i==3:edge_band(537,325,"九号院    /    存根送达")

func block_return(s,b,k,i,t,u):
	var job=int(b.block25)
	var art=["souparcade25","nightdrug25","twinrise25"][job]
	var left=s.who in ["b","麦湾","杜棠","阿湛"]
	var plain=s.who=="n"
	var who=s.who
	var spot=g.stage.dock().file_at(s,b).get("id","") if k==1 else ""
	if k==0 and not i:
		shot(art,.53,.467,1.022+.05*u)
		return
	if job==0 and k==4 and not i:
		shot(art,.322,.587,2.035+.279*u)
		return
	if job==2 and (k==4 or k==2 and i==2):
		shot(art,.481,.547,1.378+.075*u)
		if not plain:face(s,true)
		return
	if job==1 and k==2 and i==0:
		shot(art,.435,.374,1.291+.077*u)
		var join=1.-smoothstep(.31,1.11,t)
		for j in 2:
			g.draw_set_transform(Vector2(798.+(2*j-1)*178.*join,392.))
			var tooth=PackedVector2Array([Vector2(-5,-132),Vector2(18,-86),Vector2(-14,-21),Vector2(4,31),Vector2(-24,79),Vector2(8,134)])
			var paper=tooth.duplicate()
			paper.append(Vector2(337. if j else -337.,134.))
			paper.append(Vector2(337. if j else -337.,-132.))
			poly(paper,Color("ffedc1" if j else "c2e2f5"))
			g.draw_polyline(tooth,PEN,2.,true)
			txt(["南屋    验封","北屋    交药"][j],41 if j else -294,-57,29,PEN,"bold")
			txt(["47 —","— 29"][j],5 if j else -174,54,55,PEN,"mono")
		g.draw_set_transform(Vector2.ZERO)
		return
	if job==0 and (k==0 and i==4 or spot=="rptab"):
		shot(art,.55,.331,2.393+.092*u)
		rect(0,0,W,H,fade(NAVY,.48))
		for j in 2:
			var move=smoothstep(.17,1.27,t) if k==0 else 1.
			var x=802.+(2*j-1)*264.*move
			g.draw_set_transform(Vector2(x,377.),.047*(2*j-1))
			rect(-236,-186,472,360,Color("ffedcb"))
			rect(-236,-186,472,98,Color("ae3446" if j else "2e6169"))
			center("已领" if j else "候领",-222,-122,444,35,PAPER,"heading")
			for n in 3:
				ln(-205,5+65*n,206,5+65*n,fade(PEN,.3))
				txt("六笼"+["二","三","四"][n]+"号",-196,-16+65*n,26,PEN,"bold")
				txt(["一斤","两斤","半斤"][n],101,-16+65*n,26,PEN,"bold")
		g.draw_set_transform(Vector2.ZERO)
		return
	if k==1:
		var x={"rpslip":.68,"rpmark":.254,"rkstamp":.21,"rkbag":.628,"rkclock":.433,"rlstep":.50,"rldoor":.195,"rlcart":.81}.get(spot,.465)
		shot(art,x,.319 if spot=="rkclock" else .53,1.891+.074*u)
		if spot in ["rpslip","rpmark","rldoor","rlcart"]:
			var cx=797. if left else 126.
			rect(cx,239,661,269,Color("f7eaca"))
			txt({"rpslip":"第六笼     /     三号","rpmark":"常仪     /     原票批注","rldoor":"北口     /     支芹","rlcart":"南口     /     三楼右"}[spot],cx+44,307,28,PEN,"bold")
			ln(cx+44,336,cx+602,336,PEN,1.73)
			txt({"rpslip":"发券     麦湾","rpmark":"早班    本笼已空","rldoor":"报缺    已受理两次","rlcart":"蓝点门    米一袋"}[spot],cx+44,393,31,PEN,"bold")
			txt({"rpslip":"交粮    ______      领粮    ______","rpmark":"晚班    本笼已空，换下一笼","rldoor":"领粮    ______","rlcart":"送达    已签      收货    已签"}[spot],cx+44,468,27,Color("873327"),"bold")
		elif spot=="rlstep":
			shot(art,.5,.57,1.028+.026*u)
			edge_band(707.,125.,"三楼    /    中间没有过道")
		if spot=="rkbag":
			shot(art,.462,.485,1.39+.064*u)
			g.stage.portrait("b",s.mood,404,true,1.037,961)
		elif spot=="rkstamp":
			shot(art,.386,.488,1.238+.079*u)
			g.stage.portrait(s.who,s.mood,1174,true,1.041,949,true)
		elif spot!="rkclock":face(s,left,.962 if s.who=="阿湛" else 1.047)
		return
	shot(art,.27 if left else .711,.489,1.371+.038*u)
	if not plain:face(s,left,.931 if s.who=="阿湛" else 1.112 if k==2 else 1.034)

func reel_meter(id,tm,shade):
	if id=="floodreel25":
		for n in 14:
			var x=373.+fposmod(174.33*n,714.)
			var y=524.+fposmod(43.65*n,173.)
			var x_1=x+5.3*sin(tm*1.67+2.16*n)
			ln(x_1,y,x_1+23.+12.*sin(n+tm),y,fade(LIT,.39+.29*sin(2.83*tm+n))*shade,1.2)
		for item in [[1452.,309.,369.],[1672.,363.,462.],[1723.,262.,605.],[702.,234.,507.]]:
			var p=fposmod(tm*1.19+item[0]*.031,1.)
			var fall=lerpf(item[1],item[2],minf(pow(p*1.35,2.),1.))
			if p<.74:ln(item[0],fall-1.-12.*p,item[0],fall,fade(PAPER,.68)*shade,2.4)
			else:
				var ring=(p-.74)*117.
				var arc=PackedVector2Array()
				for n in 31:arc.append(Vector2(item[0]+ring*cos(n*TAU/30.),item[2]+ring*.215*sin(n*TAU/30.)))
				g.draw_polyline(arc,fade(PAPER,.63*(1.-p)*3.84)*shade,1.65,true)
	elif id=="wick20":
		for j in 2:
			var x=287.+44.*j
			var y=423.+11.*j
			rect(x-19,y-33,43,65,fade(NAVY,.94)*shade)
			center(["干","低"][j],x-18,y-9,42,18,PAPER*shade,"bold")
			center(["5°","9°"][j],x-17,y+23,42,21,[COOL,LAMPS][j]*shade,"mono")
			var x1=659.+69.*j
			txt(["出罐","卸货"][j],x1,458,15,PEN*shade,"bold")
			ln(x1-6,509,x1+31,509,PEN*shade,1.28)
		for j in 3:
			rect(1141,344+68*j,87,31,fade(NAVY,.87)*shade)
			center(["目录","记录片","原片"][j],1141,366+68*j,87,17,PAPER*shade,"bold")
		txt("离线",1574,367,25,COOL*shade,"bold")
		txt("仅限查目",1550,416,21,PAPER*shade,"bold")
	else:
		rect(54,297,157,87,fade(NAVY,.96)*shade)
		txt("机组余量",73,330,20,COOL*shade,"bold")
		txt("20 L",73,370,30,LAMPS*shade,"mono")
		rect(265,321,67,155,Color("30334c")*shade)
		rect(266,473,65,27,Color("ffa826")*shade)
		ln(264,473,330,473,Color("ffefaf")*shade,3.4)
		for n in 8:ln(267,400+n*9.,278.+7.*(n%2),400+n*9.,PAPER*shade,1.8)
		for j in 3:txt(["申请","出罐","实收"][j],610+81*j,456,16,PEN*shade,"bold")

func reel_scene(s,b,k,i,t,u):
	var plain=s.who in ["n","s"]
	var left=s.who in ["b","霍向平","林镜川"]
	var close=1.327+.039*u
	if b.has("cart25"):
		var arm=b.cart25
		var pic={"10":"ringfolio25","11":"coldcradle20","00":"floodreel25","01":"emulsionglass20"}[arm]
		shot(pic,.301 if left else .615,.517,1.035+.065*u if plain else close)
		if not plain:face(s,left,1.062 if k==0 else 1.104)
		return
	if k<4:
		if k==0 and i==0:
			shot("coldgate20",.174,.478,1.769+.234*u)
			rect(739,184,628,369,fade(NAVY,.951))
			txt("馆内机组    /    八班用量",782,248,26,LIT,"bold")
			for n in 10:
				var used=n<8
				rect(789+51*n,299.,43.,84.,fade(COOL,.28) if used else LAMPS)
				txt(str(n+1),799+n*51,419,17,LIT,"mono")
			txt("十日    100 L",789,494,24,PAPER,"bold")
			txt("十四日    20 L",1073,494,27,LAMPS,"bold")
		elif k==0 and i==4:
			shot("coldgate20",.889,.444,2.394+.21*u)
			edge_band(265,311,"档封    1843071003    /    完整")
		elif k==1 and ("影像" in s.quote or s.who=="霍向平"):
			shot("coldgate20",.346,.511,1.166+.07*u)
			radio_band(s,"七号泊位")
		elif k==2 and i==4:
			shot("coldgate20",.356,.495,2.155+.134*u)
			rect(281,147,1016,425,fade(NAVY,.94))
			txt("港务    /    七号泊位",358,224,29,PAPER,"heading")
			for j in 2:
				var y=323+j*94
				txt(["上午入场","上午出场"][j],361,y,24,LIT,"bold")
				rect(532,y-24,513* smoothstep(.0,.59,t-.23*j),22,COOL)
				txt("空车",1111,y,24,COOL,"bold")
			txt("储罐    /    未检出本次调拨量",358,511,24,LAMPS,"bold")
		else:
			shot("coldgate20",.162 if left else .684,.49,close if not plain else 1.013+.074*u)
			if not plain:face(s,left,1.094 if k==0 else 1.041)
	elif k<=5:
		var obj=g.stage.dock().file_at(s,b).get("id","") if k==4 else ""
		shot("wick20",{"temps":.179,"fuel":.376,"shelf":.602,"fail":.871}.get(obj,.401 if left else .73),.558,close if obj=="" else 2.071+.111*u)
		if k==4 and i==0 and obj!="":
			match obj:
				"temps":edge_band(936,229,"18:40   干柜  5°     低架  9°")
				"fuel":edge_band(882,216,"站长  —      押车人  —")
				"shelf":edge_band(255,183,"原片    /    低架，怕潮")
				"fail":edge_band(136,266,"只读到标题    /    暂停出件")
		else:face(s,left,1.123 if k==5 else 1.041)
	elif k<=11:
		if k==6 and i==0:
			shot("floodreel25",.478,.487,1.047+.051*u)
			var open=smoothstep(.02,1.53,t)
			var reach=(1.-open)*801.
			if reach>0.:
				for side in 2:
					var src=Rect2(1116+side*208,254,208,234)
					var off=reach-800. if not side else 1600.-reach
					image_part("coldgate20",src,Rect2(off,0,800,900))
					rect(reach-16 if not side else 1600.-reach,0,16,900,NAVY)
			return
		if k==6 and i in [1,4] or k==7 and i==4:
			shot("floodreel25",.769,.652,1.973+.171*u)
			return
		if k==10 and i==0 or k==7 and i==0:
			shot("floodreel25",.202,.361,1.86+.138*u)
			return
		if k==11:
			shot("coldcradle20",.381 if left else .724,.445,close)
			if plain:
				edge_band(262.,253.,"乙箱    →    望津分院")
				edge_band(861.,253.,"甲箱    →    法院")
			else:face(s,left,1.092)
			return
		shot("floodreel25",.235 if left else .719,.451,close)
		if not plain:face(s,left,1.119 if k==6 or i in [5,7] else 1.052)
	elif k==12:
		shot("coldcradle20",.622 if left else .285,.455,1.022+.059*u if i==0 else close)
		if i==4:
			g.draw_set_transform(Vector2(792.,389.),-.081)
			rect(-305,-147,610,315,Color("f0e1c3"))
			txt("望津   /   口述史",-250,-79,29,PEN,"bold")
			ln(-249,-47,237,-47,PEN,1.61)
			txt("旧乡谣",-254,27,35,PEN,"heading")
			txt("06 - 278",-253,107,41,PEN,"mono")
			for n in 26:disc(-68+5.7*sin(6.71*n),91+15.*cos(5.12*n),7.+n%7,fade(Color("8b654e"),.67))
			g.draw_set_transform(Vector2.ZERO)
		elif i==6:g.stage.portrait("诊所护工邵伶","soft",1038,false,1.12,956)
		else:face(s,left,1.153 if i==5 else 1.049)
	else:
		shot("register20",.233 if left else .703,.471,close if not plain else 1.035+.053*u)
		if k==15:
			gradient(0,0,W,H,fade(LAMPS,.13),fade(COOL,.04))
			if i==1 or i==2:edge_band(569,277,"本地索引    /    校验未通过")
			if i==6:edge_band(571,304,"迁居登记    /    门牌已变更")
		if k==13 and i in [0,2]:
			if i==0:edge_band(532,249,"接收站    /    可查目  2   /   7")
			else:
				rect(809,191,647,253,fade(NAVY,.939))
				txt("远星站              望津港          今夜",839,258,24,COOL,"bold")
				ln(865,326,1381,326,COOL,1.93)
				for n in 3:
					var x=[887,1177,1371][n]
					disc(x,326,8,LAMPS)
					center(["七年前","去年","今夜"][n],x-67,396,134,23,PAPER,"bold")
		if not plain:face(s,left,1.115 if k==15 or i==1 else 1.033)

# The temporary booth has separate optical feeds for the desk and the lab.
func xray_case(t):
	var a=smoothstep(.0,.64,t)
	var scan=smoothstep(.46,2.13,t)
	var body=Vector2(807.,376.)
	g.draw_set_transform(body,-.037)
	for h in 4:
		rect(-416.-h*4,-215.-h*4,832.+h*8,430.+h*8,fade(NAVY,.22))
	rect(-409,-208,818,416,Color("152c4e"))
	for h in 23:
		var x=-370.+h*33.
		ln(x,-117,x,123,fade(COOL,.095))
	for h in 8:ln(-371.,-117.+h*33,370.,-117.+h*33,fade(COOL,.095))
	for side in [-1,1]:
		for j in 7:
			var tint=fade(COOL,.56-j*.067)
			var mid=Vector2(116.*side,0.)
			var start=-.91 if side==1 else PI-.91
			g.draw_arc(mid,177.-j*6.,start,start+1.82,62,tint,4.,true)
			if j==0:
				for ang in [start,start+1.82]:
					var p=mid+Vector2.from_angle(ang)*161.
					circle(p.x,p.y,10.,COOL,1.7)
	var pos=lerpf(-368.,369.,scan)
	for j in 32:ln(pos-j,-124,pos-j,129,fade(COOL,.294*(1.-j/32.)),1.4)
	ln(pos,-128.,pos,130.,COOL,2.1)
	txt("备用机    /    30", -363,-155,26,COOL,"bold")
	txt("曲边  01",-239,177,24,PAPER,"bold")
	txt("02",168,177,24,PAPER,"mono")
	rect(127+281*a,-201,259,61,Color("efc990"))
	txt("津渡七号",192+281*a,-161,26,PEN,"bold")
	g.draw_set_transform(Vector2.ZERO)

func tug_claim(s,b,k,i,t,u):
	var left=s.who in ["b","许芮","t","耿津","车工耿津","韩远","班长沈湄"]
	var plain=s.who in ["s","n"]
	var tight=1.321+.041*u
	var p=smoothstep(.0,.64,t)
	if k<=5:
		var key=g.stage.dock().file_at(s,b).get("id","") if k==1 else ""
		if k==0 and i==0:
			shot("claimport",.731-.28*u,.441,1.048+.088*u)
			return
		if k==0 and i==4 or k==2 and i==4 or key=="meter" and i==0:
			if k==2:
				shot("tugstern",.253,.515,1.238+.16*u)
			elif k==0:
				shot("claimport",.844,.612,2.663+.17*u)
				rect(0,0,W,H,fade(NAVY,.41))
				g.bench.assay.dock.icon(7,Vector2(594.,365.+131.*(1.-p)),504.,-.091)
				g.draw_set_transform(Vector2(1038.,376.),.074)
				rect(-237,-213,489,420,Color("ffedcc"))
				for j in 19:disc(-219,-189+j*21,5.,PEN)
				txt("拒付通知", -161,-138,34,PEN,"heading")
				ln(-165,-107,176,-107,PEN,1.4)
				txt("工伤补偿    /    共同领取", -162,-43,25,PEN,"bold")
				txt("七月十四日     13:06", -162,29,27,PEN,"bold")
				txt("已付清", -161,144,30,Color("9c4833"),"bold")
				g.draw_set_transform(Vector2.ZERO)
			else:
				shot("tugstern",.247,.562,1.987+.19*u)
				edge_band(219,155,"07.09      /      前右角    2.3 mm")
			return
		if k==3 and i in [0,5]:
			shot("claimport",.625,.597,1.985+.11*u)
			rect(0,0,W,H,fade(NAVY,.48))
			xray_case(t if i==0 else t+.69)
			return
		if k==5 and plain:
			shot("claimport",.18,.617,2.308+.167*u)
			edge_band(947,257,"送检    /    绞车外壳   1 件")
			return
		shot("claimport",{"weld":.195,"meter":.381,"plate":.718,"claim":.835}.get(key,.356 if left else .658),.471,tight if key=="" else 1.615+.052*u)
		face(s,left,1.133 if k==5 or k==0 and i in [3,6] else 1.052)
		return
	if k==6 and i==0 or k==12 and i==0:
		shot("policebay25",.707,.503,1.011+.16*u)
		if k==12:g.stage.portrait("仲聿","focus",1055,false,1.001,948.)
		return
	if k==13 and i==0:
		shot("portfilm20",.309,.635,1.87-.264*u)
		edge_band(786,272,"出件人    /    白序     待核")
		return
	if k==11 and i==5 or k==12 and i==6:
		shot("policebay25",.491,.647,2.151+.117*u)
		if k==11:
			rect(0,0,W,H,fade(NAVY,.4))
			for j in 2:
				g.draw_set_transform(Vector2(805.+(j*2.-1.)*264.*p,372.-j*27.),-.12+j*.217)
				rect(-223,-157,446,312,Color("f9eacb") if j==0 else Color("bbe6e2"))
				txt("医院    /    准入" if j==0 else "机修班    /    垫付", -178,-88,28,PEN,"bold")
				ln(-180,-50,182,-50,PEN,1.7)
				txt("病区通行凭条" if j==0 else "转账已完成", -179,18,32,PEN,"heading")
				txt("持有人     耿津" if j==0 else "流水号     731105", -178,105,25,PEN,"bold")
			g.draw_set_transform(Vector2.ZERO)
		else:edge_band(199,236,"申请垫付          查询进度")
		return
	if k==12 and i==8:
		shot("policebay25",.15,.367,1.231+.085*u)
		g.stage.portrait("许芮","soft",558,false,1.105,949.)
		return
	shot("portfilm20" if k==13 else "policebay25",.71 if left else .345,.424,1.85+.12*u if plain else tight)
	if k==13:gradient(0,0,W,H,fade(Color("ec8e3d"),.159),fade(NAVY,.238))
	if not plain:face(s,left,1.117 if k==12 and i in [2,7] or k==13 else 1.045)
	elif k==13:g.stage.portrait("j","soft",1017,false,1.103,964.)

func freight_screen(id,tm,shade):
	if id=="freightramp25":
		for col in 2:
			var pos=Vector2(370,469) if col==0 else Vector2(975,471)
			center("63",pos.x-16.,pos.y+9.,32.,16,PEN*shade,"bold")
			center("05:00" if col==0 else "05:11",pos.x-20.,pos.y+23.,40.,11,PEN*shade,"mono")
		var nodes=[Vector2(1416,506),Vector2(1484,452),Vector2(1466,528),Vector2(1554,452),Vector2(1534,528),Vector2(1606,497)]
		for e in [[0,1],[0,2],[1,3],[1,4],[2,4],[3,5],[4,5]]:
			var p=nodes[e[0]]
			var q=nodes[e[1]]
			var c=fade(COOL,.7)*shade
			g.draw_line(p,q,c,1.97,true)
			var marker=p.lerp(q,fposmod(tm*.43,1.))
			disc(marker.x,marker.y,2.4,LIT*shade)
		for p in nodes:disc(p.x,p.y,5.7,LAMPS*shade)
		for n in 46:
			var z=fposmod(n*.692,1.)
			var x=491.+fposmod(n*.151539+.015*tm,1.)*844.
			var y=374.+z*29.
			ln(x,y,x+19.*z,y,fade(LIT,.53*pow(maxf(.0,sin(3.*tm+1.177*n)),3.))*shade,1.93)
	elif id=="windreceiver25":
		var signal_data=[0,1,5,2,0,3,6,2,1,0,4,2,1,0]
		for k in 2:
			var x=440. if not k else 948.
			var sep=10. if not k else 12.4
			var ink=(COOL if k==0 else LAMPS)*shade
			txt("机务台" if not k else "风棚",x,447,16,ink,"bold")
			var prev=Vector2(x,518.)
			for j in 18:
				var idx=j-k*3
				var height=signal_data[idx]*9. if idx>=0 and idx<14 else .0
				var pt=Vector2(x+j*sep,518.-height)
				g.draw_line(prev,pt,ink,2.17,true)
				prev=pt
			var head=x+17.*sep*fposmod(tm*.068,1.)
			ln(head,451,head,525,fade(PAPER,.7)*shade,1.66)
		center("西口",1568,526,48.,18,PEN*shade,"bold")
		ln(1575,542,1607,542,PEN*shade,1.4)
		ln(1575,542,1588,535,PEN*shade,2.)

func freight_room(s,b,k,i,t,u):
	var road=b.carrier25=="a0"
	var art="freightramp25" if road else "windreceiver25"
	var left=s.who in ["b","韩田谷","骆麦冬"]
	var plain=s.who in ["n","s"]
	var spot=g.stage.dock().file_at(s,b).get("id","") if k==1 else ""
	if k==0 and i==0:
		shot(art,.527-.141*u,.452,1.063+.116*u)
		return
	if k==0 and i==4:
		shot(art,.817 if road else .859,.569,2.255+.254*u)
		return
	if k==1 and s.who in ["b","j"] and i==0:
		var x={"vdepart":.2,"vcold":.523,"vrough":.283,"vlisten":.565}.get(spot,.794)
		shot(art,x,.555,2.59+.29*u)
		if road:edge_band(914 if x<.3 else 216,216,"医点   63    /    05:00" if x<.3 else "冷槽   63    /    05:11")
		return
	if k==2 and i==3 or k==3 and s.who=="骆麦冬":
		shot(art,.339,.41,1.118+.072*u)
		radio_band(s,"失物台    /    骆麦冬")
		return
	shot(art,.721 if left else .302,.46,1.354+.053*u if not plain else 1.048+.057*u)
	if not plain:face(s,left,1.123 if k==2 else 1.065)

func queue_photo(t,margin=.0):
	# The notch has to remain in-frame. Never crop off the right side.
	var f=smoothstep(.0,1.18,t)
	var w=881.+121.*f
	var h=w*941./1672.
	g.draw_set_transform(Vector2(803.,389.+margin),-.039*(1.-f))
	rect(-w*.5-11.,-h*.5-10.,w+22.,h+26.,Color("f3e3c9"))
	draw_tex("applicant25",-w*.5,-h*.5,w,h)
	rect(-w*.5,-h*.5,w,49.,fade(NAVY,.81))
	txt("望津市政厅    /    三号窗      07.05",38.-w*.5,34.-h*.5,23,PAPER,"bold")
	right("09:42",w*.5-193.,34.-h*.5,163.,23,LAMPS,"mono")
	if f>.64:circle(w*.348,h*.404,32.+6.*(1.-f),fade(COOL,(f-.64)*2.74),2.85)
	g.draw_set_transform(Vector2.ZERO)

func ink_hearing(s,b,k,i,t,u):
	var left=s.who in ["b","t","桑达","关素蘅","范伯"]
	var plain=s.who in ["s","n"]
	var d=g.stage.directing
	var close=1.366+.07*u
	if k<=1:
		if k==0 and i==0 or k==1 and i==6:
			shot("inkshop25",.469,.569,2.314+.184*u if not k else 1.813+.119*u)
			return
		if k==0 and i==4:
			shot("inkshop25",.824,.452,1.387+.074*u)
			g.stage.portrait("郝临","focus",977.,false,.867+.114*u,942.)
			return
		if k==0 and i==8:
			shot("inkshop25",.415,.586,2.58+.224*u)
			rect(0,0,W,H,fade(NAVY,.33))
			var wet=smoothstep(.04,1.084,t)
			g.draw_set_transform(Vector2(785.,397.),-.15)
			rect(-375,-137,750,274,Color("f3e4be"))
			txt("修笔尖    /    记账", -322,-73,29,PEN,"heading")
			ln(-322,-43,323,-43,fade(PEN,.47),2.)
			txt("七月十六日",-322,58,27,PEN,"bold")
			txt("白    序",79,61,58,Color("272432").lerp(Color("2659c9"),wet),"serif")
			g.draw_set_transform(Vector2.ZERO)
			draw_tex("nibkit",1033.+159.*wet,412.-103.*wet,395.,104.)
			return
		if k==1 and i==0:
			# First beat is a low cut to the bottle, then show both sight lines.
			var opened=smoothstep(.48,1.68,t)
			photo("inkshop25",Rect2(0,0,W,H),Color(.20,.20,.27),1.14)
			rect(0,0,W,H,NAVY)
			var w=1972.-614.*opened
			draw_tex("inkcatch25",(1600.-w)*(.66-.16*opened),-346.*(1.-opened)+13.*opened,w,w*941./1672.)
			gradient(0,664,1600,205,fade(NAVY,.0),NAVY)
			return
		if k==1 and i==1 or k==0 and i==10:
			shot("inkshop25",.736,.385,1.988+.154*u)
			face(s,false,1.143)
			return
		if k==0 and i==9:
			d.draw_cel("inkcatch25",.411,.297,1.91+.08*u,.487)
			return
		shot("inkshop25",.34 if left else .674,.474,close)
		face(s,left,1.039 if k==0 and i<7 else 1.088)
		return
	var desk="exhibithall25"
	if k==2:
		var item=g.stage.dock().file_at(s,b).get("id","")
		if item=="form" and i==0:
			shot(desk,.392,.552,2.118+.19*u)
			rect(0,0,W,H,fade(NAVY,.51))
			queue_photo(t)
			return
		var pos={"ink":.805,"ticket":.625,"lens":.161,"form":.405}.get(item,.419)
		shot(desk,pos,.529,1.59+.096*u)
		face(s,pos>.47,1.035)
		return
	if k==3:
		if i==5 or i==8:
			shot(desk,.175 if i==5 else .416,.613,2.223+.205*u)
			if i==8:edge_band(169,175,"七月五日    /    家属留存联")
			return
		if i==0:
			shot(desk,.287+.247*u,.396,1.045+.089*u)
			return
		if i in [10,11]:
			desk="morilight"
			left=i==10
	if k==11 and i in [0,4] or k==13 and i==2:
		shot(desk,.525 if i==0 else .382,.529,1.724+.154*u)
		if k==11 and i==0:
			rect(0,0,W,H,fade(NAVY,.53))
			var aim=smoothstep(.0,.79,t)
			for n in 2:
				var x=506.+(0 if not n else 184.-92.*aim)
				var y=291.+143.*n
				txt("三号窗" if n==0 else "封签",217,y+22.,32,PAPER,"heading")
				rect(x,y-43,369.,88.,fade(COOL if n==0 else LAMPS,.8))
				center("09:39   —   09:41" if n==0 else "09:40   —   09:42",x,y+15.,369.,30,NAVY,"mono")
			edge_band(837,527,"两地最快    /    17 分钟")
		elif k==13:
			rect(0,0,W,H,fade(NAVY,.52))
			g.draw_set_transform(Vector2(805.,396.),.059)
			rect(-361,-185,722,339,Color("f4eaca"))
			txt("订药单", -277,-109,31,PEN,"heading")
			ln(-277,-72,289,-72,PEN,1.6)
			txt("送达地址", -277,31,26,PEN,"bold")
			rect(-135,2,407,40,Color("2a314e"))
			g.draw_set_transform(Vector2.ZERO)
		return
	if k==12 and plain:
		shot(desk,.398,.521,2.15)
		rect(0,0,W,H,fade(NAVY,.5))
		queue_photo(t+.32)
		return
	if k==14 and i in [0,6,10]:
		shot(desk,.206 if i else .845,.562,1.883+.172*u if i else 1.485+.101*u)
		if i==0:g.stage.portrait("冉佩","focus",496,false,1.015,957.)
		if i==10:edge_band(825,228,"询问笔录    /    郝临")
		return
	if k==16 and i in [0,3,7]:
		shot(desk,.592,.567,2.273+.107*u)
		if i!=0:
			var amount=smoothstep(.07,1.26,t)
			if i==7:amount=1.-amount
			rect(0,0,W,H,fade(NAVY,.48))
			g.draw_set_transform(Vector2(789,382),-.098)
			rect(-423,-211,846,411,Color("dfc496"))
			for j in 4:ln(-371,-149.+65.*j,375,-149.+65.*j,fade(PEN,.42),1.3)
			txt("转运中继   02", -359,-98,33,PEN,"bold")
			txt("窗口派工    /    副联", -359,-39,24,PEN,"heading")
			var beam=lerpf(-440.,391.,amount)
			for j in 3:
				ln(-370,62+j*43,370,62+j*43,fade(PEN,amount*.68),3.)
				ln(-370,65+j*43,370,65+j*43,fade(LIT,amount*.78),2.)
			for j in 5:ln(-370+j*185,62,-370+j*185,150,fade(PEN,amount*.68),2.6)
			txt("工位",-321,94,24,fade(PEN,.81*amount),"bold")
			for j in 16:ln(beam-3*j,-211,beam-3*j,194,fade(LIT,.46*(1.-j/16.)),3.)
			g.draw_set_transform(Vector2.ZERO)
		return
	shot(desk,.688 if left else .294,.462,close if k!=12 else 1.702+.103*u)
	if not plain:face(s,left,1.105 if k in [12,15] or k==14 and i==8 else 1.041)

# Four independent sources. The display overlay is drawn in the coordinates
# of the room so that the close-ups agree with the playable bench.
func shift_rack(tm,shade):
	var gold=LAMPS*shade
	var accent=COOL*shade
	var ink=PEN*shade
	txt("深井   /   发出",185.,460.,19,ink,"bold")
	txt("望津   +14 min",250.,501.,19,ink,"bold")
	center("M-13",676,439,85,25,ink,"mono")
	ln(682,449,753,449,ink,1.5)
	center("线路承包",676,471,85,14,ink,"bold")
	center("可交班",676,493,85,13,ink,"bold")
	center("中继   02",1495,457,129,22,ink,"bold")
	center("三号窗",1495,493,129,21,ink,"bold")
	var b=g.flow.active()
	var playing=b.get("dark25",-1)==2 and g.s.line==7 and g.s.mode=="talk"
	var tm0=g.flow.char_time if g.cfg.motion else 1.
	txt("港南    接收",1071,469,16,accent,"bold")
	right("07.10",1190,468,62,14,gold,"mono")
	ln(1071,500,1250,500,fade(COOL,.56)*shade,1.)
	for j in 3:
		var x=1071.+[.052,.248,.466][j]*178.
		var width=[21.,21.,68.][j]
		var y=500.+[0.,-6.,0.][j]
		var active=playing and tm0>=[.052,.248,.466][j] and tm0<[.205,.401,.894][j]
		rect(x,y-8.-(2. if active else 0.),width,16.+(4. if active else 0.),gold if active else accent)
	if playing and tm0<1. and g.cfg.motion:ln(1071.+tm0*178.,474.,1071.+tm0*178.,525.,gold,2.)
	var seen=g.s.get("ev",{})
	for j in 4:
		if seen.has(["old","receipt","raw","route"][j]):
			var dx=[277.,716.,1174.,1561.][j]
			ln(dx-21.,603.,dx+21.,603.,accent,4.)

func station_sheet(t,edited):
	g.draw_set_transform(Vector2(803,364.),-.046)
	rect(-480,-206,978,456,fade(NAVY,.42))
	rect(-493,-220,980,452,Color("f9ecd5"))
	var pen=Color("26365c")
	var blue=Color("19527a")
	txt("港区中继站    /    当事人核对",-414,-137,28,pen,"heading")
	right("07.17",169,-137,241,27,pen,"mono")
	ln(-414,-107,409,-107,pen,2.)
	txt("工位",-411,-29,26,pen,"bold")
	txt("M-13",-245,-26,34,pen,"mono")
	txt("我用过",-78,-28,30,pen,"serif")
	ln(-414,4,410,4,fade(PEN,.35))
	var typed="七月五日，望津站当班"
	if edited:
		var q=smoothstep(.0,.353,t)
		ln(-86.,-35.,-86.+107.*q,-35.-8.*q,blue,3.)
		txt(typed.left(floori(typed.length()*smoothstep(.368,1.486,t))),41,-29,31,blue,"serif")
		if t>1.486:txt("临时线路承包岗    /    接件、转交",-243,81,28,blue,"serif")
	ln(-414,113,410,113,fade(PEN,.35))
	txt("原话保留    ·    本人改签",-414,178,21,pen,"bold")
	g.draw_set_transform(Vector2.ZERO)

func relay_shift(s,b,k,i,t,u):
	var d=g.stage.directing
	var left=s.who in ["j","程钊"]
	var rack="relaydrawer25"
	var tower="signalspine"
	if k<9:
		var item=g.stage.dock().file_at(s,b).get("id","") if k==1 else ""
		if item!="":
			var xpos={"raw":.628,"old":.166,"receipt":.387,"route":.842}[item]
			shot(rack,xpos,.557,2.34+.115*u if i==0 else 1.783+.045*u)
			if i==1:face(s,xpos>.5,1.039)
			return
		if k==0 and i==0 or k==2 and i==0:
			shot(rack,.503-.122*u,.44 if k==0 else .537,1.016+.059*u if k==0 else 1.676+.139*u)
			return
		if k==0 and i==8 or k==2 and i==7:
			shot(rack,.628 if k else .484+.127*u,.568,2.857+.036*u if k else 1.522+.048*u)
			return
		if k==2 and i==4:
			shot(rack,.615,.53,1.476)
			rect(0,0,W,H,fade(NAVY,.61))
			for j in 3:
				var dx=(j-1)*(1.-smoothstep(.173,1.843,t))
				var p=803.+dx*411.
				var y=373.+66.*dx
				rect(p-184.,y-116.,366.,218.,Color("102341"))
				frame(p-184.,y-116.,366.,218.,fade(COOL,.78),2.)
				for h in 47:
					var amp=5.+14.*absf(sin(.52*h))*(1.+cos(.21*h))
					ln(p-157.+6.8*h,y-27.-amp,p-157.+6.8*h,y-27.+amp,COOL,2.4)
				right("转发机    /    02",p-136.,y+66.,282.,25,LAMPS,"bold")
			return
		if k==6 and i in [0,4] or k==5 and i==3:
			shot(rack,.385,.552,2.484+.14*u)
			return
		if k==7 or k==8:
			if i==0 and k==7:property_window(false,.0,u)
			else:
				locker_wall(left,u)
				if i==6 and k==7:
					face({"who":"鹿声","mood":"focus"},false,1.19)
				else:face(s,left,1.075)
			return
		shot(rack,.369 if left else .561,.457,1.259+.047*u if k<6 else 1.481+.045*u)
		face(s,left,1.064 if k!=7 else 1.135)
		return
	if k==9 and i==0:
		shot(tower,.459+.116*u,.397,1.042+.081*u)
		return
	if k==9 and i==10:
		d.draw_cel("xshaft25",.256,.751,2.139+.075*u,.456)
		return
	if k==10 and i in [0,1,3,5,7]:
		if i==3 and t>=.59 or i==7:
			shot(tower,.316,.633,1.77)
			rect(0,0,W,H,fade(NAVY,.48))
			station_sheet(t-.59 if i!=7 else 5.,true)
			return
		if i==0 or i==3:
			# Leave a strip of shadow for the dialogue. With a full-height
			# crop the tip is behind the subtitle even at 3.5x zoom.
			var w=2.168+.069*u
			var dest=Rect2(802.-.558*1672.*w,696.-941.*w,1672.*w,941.*w)
			rect(0,0,W,H,NAVY)
			draw_tex("redentry25",dest.position.x,dest.position.y,dest.size.x,dest.size.y)
			gradient(0,646,1600,57,fade(NAVY,.0),NAVY)
		else:
			d.draw_cel("redentry25",.694,.373,1.373+.053*u if i==5 else 1.045+.036*u,.411)
		return
	if k==10 and i==2:
		shot(tower,.376,.572,2.16)
		rect(0,0,W,H,fade(NAVY,.52))
		station_sheet(t,false)
		return
	if k==9 and i==3 or k==12 and i==4:
		var turn_on=k==12
		var f=smoothstep(.267,.505,t)
		var light=f if turn_on else 1.-f
		d.draw_cel("touch25",.579 if turn_on else .522,.571 if turn_on else .535,1.465-.157*u if turn_on else 1.127+.106*u,.442)
		var p=d.at(.6097,.7014)
		disc(p.x,p.y,10,Color("172334"))
		disc(p.x,p.y,6.8,Color("465869").lerp(Color("89f4b2"),light))
		if light>.01:
			for a in 4:disc(p.x,p.y,17.+6.*a,fade(Color("73efb3"),light*.106))
		return
	if k==12 and i==3:
		property_window(true,.0,u)
		return
	shot(tower,.454 if left else .555,.452,1.362+.033*u if i not in [5,9,12] else 1.597+.032*u)
	if k==12 and i==0:face({"who":"x","mood":"focus"},false)
	else:face(s,left,1.064 if i!=9 else 1.154)

func locker_wall(left,u):
	shot("belongings25",.412 if not left else .657,.43,1.243+.069*u)
	g.stage.directing.shine(.482,.563,COOL,.12)

func property_window(glove,offset,u):
	# Two optical inserts. Keep the entire object above the dialogue bar.
	var z=1.302+.066*u+absf(offset)*.451
	var y=629. if glove else 2.
	var x=800.-626.*z+offset*(626.*z-801.)
	rect(0,0,W,H,NAVY)
	image_part("lockers25",Rect2(2,y,1250,623),Rect2(x,712.-623.*z,1250.*z,623.*z))
	gradient(0,643,1600,69,fade(NAVY,.0),NAVY)

# Match the evidence camera to each return decision. The clamp photo is
# an archive at intake; both goods shown after unpicking have clean edges.
func cloth_parts(r,outline=false,angle=0.):
	g.draw_set_transform(r.position,angle,r.size/Vector2(1672.,941.))
	rect(0,0,1672,941,Color("202e4a"))
	rect(133,116,1390,701,Color("101e37"))
	image_part("fishcel25",Rect2(204,140,1260,361),Rect2(201,133,1260,361))
	image_part("fishcel25",Rect2(210,572,1253,212),Rect2(201,544,1253,212))
	for x in [214,1427]:
		for y in [397,678]:
			rect(x-26,y-18,72,28,Color("be7c39"))
			rect(x-26,y-20,72,18,Color("ffdb91"))
	for y in [131,542]:
		ln(163,y,1503,y,LAMPS,3.)
	if outline:
		frame(206,137,1254,354,Color("205289"),5.)
		for j in 12:ln(1387,148+27.*j,1387,163+27.*j,Color("a42f57"),4.)
		rect(1388,136,71,354,fade(LAMPS,.22))
		txt("裁线",1298,477,32,PEN,"bold")
	g.draw_set_transform(Vector2.ZERO)

func sail(s,b,k,i,t,u):
	var n=b.blue25
	var left=s.who in ["b","祁棹","何阿姨"]
	var plain=s.who=="n"
	var rack=n in ["a00","a10"] or n=="a0" and k>=2 and s.who!="b" and i>0
	var ending=b.get("sail_end25","")
	var when=ending in ["110","111","011"]
	var intake=n in ["a0","a1"]
	if ending in ["010","011"]:
		var near=when and i in [0,1,4] or not when and i==0
		var z=(1.508 if near else 1.298)+.092*u
		var px=(-.27 if when and near else .03 if near else .75 if i==3 and not when else -.84)
		var x=800.-625.*z-px*(625.*z-800.)
		rect(0,0,W,H,NAVY)
		image_part("ferryturn25",Rect2(2,629 if when else 2,1250,623),Rect2(x,742.-623.*z,1250.*z,623.*z))
		gradient(0,658,1600,84,fade(NAVY,.0),NAVY)
		if not plain:face(s,false,1.073)
		return
	if n=="a01":
		var south=k==0 and i in [5,6] or k==1 and i==2
		shot("sailbay25",.635 if south else .277 if plain else .347,.603 if south else .527,1.526+.096*u if plain and i>0 else 1.083+.034*u)
		if plain:
			if south:
				var d=g.stage.directing
				for q in 21:
					var z=fposmod(q/21.+g.time*.256,1.) if g.cfg.motion else q/21.
					var p=d.at(.548+.106*z,.529+.249*z)
					disc(p.x,p.y,3.+z*5.,COOL)
			else:water(.444,.949,.105,.491,g.time,.237)
		else:face(s,false,1.055)
		return
	if intake and k==0 and (i==0 or n=="a0" and i==8 or n=="a1" and i==6):
		shot(b.bg,.41 if i==0 else .592,.49,1.064+.053*u if not i else 1.474+.048*u)
		return
	if rack:
		var z=1.065+.052*u if plain else 1.158+.037*u
		var focus=.49 if plain else .38 if left else .62
		cloth_parts(Rect2(800.-1672.*z*focus,405.-941.*z*.443,1672.*z,941.*z),n=="a10")
	elif n=="a0" and k==0 and i in [4,7,10]:
		shot("stitchroom20",.449,.572,1.442+.06*u)
		if plain:
			rect(0,0,W,H,fade(NAVY,.52))
			edge_band(377,243,"三号闸    /    本地留音")
			for m in 4:
				for q in 41:
					var p=375.+215.*m+4.*q
					var h=46.*absf(sin(q*.54+m)*cos(q*.13+.54))
					ln(p,423.-h,p,423.+h,COOL,2.)
				txt(["00:03","00:11","00:16","00:22"][m],400+215*m,531,23,LAMPS,"mono")
			return
	else:
		var detail=plain and k==0 and (i in [3,5,8,10] if n!="a1" else i in [3,10])
		var tail=n=="a1" and i==10
		shot("fishcel25",.778 if tail else .627 if detail else .482 if left else .628,.265 if tail else .534 if detail else .391,2.54+.28*u if tail else 1.57+.063*u if detail else 1.141+.049*u)
	if when:rect(0,0,W,H,fade(NAVY,.31))
	if plain:return
	gradient(0,0,W,H,fade(NAVY,.49 if left else .03),fade(NAVY,.03 if left else .49),true)
	face(s,left,1.046 if s.who!="许芮" else 1.111)

func grey_devices(tm,shade):
	var light=sin(tm*1.341)
	var blue=Color("223c6b")*shade
	# Perspective of the scanning bed; tracks continue beneath the ink.
	for x in [262.,309.]:
		ln(x,454,x-44,552,fade(blue,.22),4.)
		ln(x+2.*light,454,x-44+2.*light,552,fade(PALE,.79),1.72)
	for j in range(5):
		ln(215.-6.*j,463+j*17,321.-4.*j,463+j*17,fade(blue,.75),1.6)
	var yy=505.+49.*light
	ln(162.,yy,371.,yy,fade(COOL,.78)*shade,2.)
	txt("补发    /    按姓名调卷",639,458,17,COOL*shade,"bold")
	ln(639,474,842,474,fade(PALE,.5),1.)
	txt("并入    旧注销栏",639,496,16,PALE*shade,"bold")
	txt("校对    留号",639,520,14,LAMPS*shade,"bold")
	txt("S-01",1104,405,19,blue,"mono")
	txt("七号点",1104,429,14,blue,"bold")
	for j in 4:ln(1105,445+4*j,1176.+fposmod(j*27.,38.),445+4*j,fade(blue,.49),.93)
	txt("锚反冲",1104,492,17,blue,"serif")
	txt("待执行",1142,519,17,Color("872f34")*shade,"bold")
	frame(1137,500,66,25,Color("994335")*shade,1.4)
	txt("回  收",1544,418,15,blue,"bold")
	txt("07.09",1544,449,16,blue,"mono")
	txt("20:02",1542,471,16,blue,"mono")
	ln(1537,498,1595,498,blue,1.23)
	txt("一席",1545,523,16,blue,"bold")
	for h in 14:
		var p=1532.+h*4.
		ln(p,538,p,545,blue,1.+fposmod(3*h,2))

func disputed_form(t,seal=false,accepted=false):
	var q=smoothstep(.1,.74,t)
	g.draw_set_transform(Vector2(801.-29.*(1.-q),370.),-.058+.031*q)
	rect(-476,-193,986,453,fade(NAVY,.59))
	rect(-494,-214,986,453,Color("fff2dc"))
	var red=Color("9f4044")
	var blue=Color("245084")
	txt("望津市档案馆      /      灰潮旧档",-435,-142,29,PEN,"heading")
	right("本人核对",246,-142,185,24,PEN,"bold")
	ln(-435,-113,432,-113,PEN,2.)
	for y in [-19.,74.]:
		ln(-435,y+26.,432,y+26.,fade(PEN,.34))
	txt("旧表",-432,-32,26,PEN,"bold")
	txt("姓名残缺",-232,-32,27,PEN,"serif")
	txt("已注销",234,-31,34,red,"serif")
	txt("今日到场",-432,61,26,blue,"bold")
	txt("白序",-232,64,37,blue,"serif")
	if seal:
		if g.cfg.instant or g.flow.visible>=g.s.quote.length():t=2.
		var n=smoothstep(.08,.46,t)
		txt("本人申请更正".left(floori(6.*n)),173,59,31,blue,"serif")
		if t>=.46 and not accepted:
			txt("申请人已签字    /    等候受理",-432,188,24,PEN,"bold")
		if t>=.46 and accepted:
			txt("原件封存    /    另立争议卷",-432,188,24,PEN,"bold")
			frame(156,137,266,62,red,3.)
			center("已  受  理",156,180,266,32,red,"bold")
	else:
		txt("待本人签字",205,59,29,blue,"serif")
		txt("空白处由本人填写",-432,183,23,PEN,"bold")
	g.draw_set_transform(Vector2.ZERO)

func grey_return(s,b,num,i,t,u):
	var k=int(b.get("desk83",num))
	var actor=s.who
	var plain=actor in ["n","s"]
	var left=actor in ["b","x","许檬"]
	var desk="greytable25"
	if k==11:
		if i==0:
			shot("signalspine",.391+.157*u,.461,1.084+.048*u)
			return
		if i in [1,4,8]:
			if i==8:
				shot("signalspine",.268,.358,1.825+.07*u)
				water(.208,.296,.0,.543,g.time,.73)
				return
			shot("signalspine",.453,.61,2.655+.22*u)
			rect(0,0,W,H,fade(NAVY,.57))
			g.draw_set_transform(Vector2(796.,412),-.092+.043*u)
			rect(-365,-234,730,438,Color("dab187"))
			rect(-359,-228,718,426,Color("ffe2bd"))
			txt("望津中继     /     本站核验",-301,-151,28,PEN,"bold")
			ln(-301,-119,300,-119,PEN,2.)
			txt("07.09   20:02",-298,-44,38,PEN,"mono")
			for off in [109,194]:ln(off,-57,off+49,-57,PEN,4.)
			ln(-301,3,300,3,fade(PEN,.53))
			if i==1:txt("已失效    一席",-299,87,34,Color("893942"),"serif")
			g.draw_set_transform(Vector2.ZERO)
			return
		shot("signalspine",.546 if left else .681,.473,1.363+.081*u)
		face(s,left,1.118)
		return
	if k==1:
		var item=g.stage.dock().file_at(s,b).get("id","")
		if item!="":
			var data={"grain":[.146,.597,3.28],"search":[.399,.567,2.62],"stamp":[.624,.541,3.21],"status":[.841,.556,3.03]}[item]
			shot(desk,data[0] if i==0 else data[0]+(-.071 if data[0]>.5 else .071),data[1],data[2]+.183*u if i==0 else 1.985+.073*u)
			if i>0 and not plain:face(s,data[0]>.5,1.021)
			return
	if k==0 and i==0:
		shot(desk,.283+.129*u,.354,1.134+.113*u)
		return
	if k==9 and i>=5:
		receipt_slip(s,i,u)
		return
	if plain and not (k==10 and b.get("filing83",false)):
		var insert=-1
		if k==2 and i==3 or k==7 and i==7 or k==8 or k==10:insert=3
		if k==4 or k==7 and i==0:insert=0
		if k==7 and i==4:insert=1
		if k==9:insert=2
		if insert>=0:
			archive_insert(insert,1.04+.089*u if i!=8 else 1.452+.22*u)
			return
	if k==0 and i in [4,8] or k==2 and i==3:
		shot(desk,.148 if i==4 else .616,.562,2.643+.28*u)
		return
	if k==3 and i in [4,7] or k==6 and i==0 and actor=="j":
		shot(desk,.416,.56,1.811)
		rect(0,0,W,H,fade(NAVY,.57))
		disputed_form(t,k==6 or i==7,k==6)
		return
	if k==10 and b.get("filing83",false) and i in [0,1,3,6]:
		shot(desk,.326,.46,1.764+.064*u)
		rect(0,0,W,H,fade(NAVY,.51))
		rect(353,232,894,391,fade(NAVY,.96))
		edge_band(401,275,"第七组    /    G7-11832-114")
		for j in 2:
			var y=424.+82.*j
			ln(403,y+23,1201,y+23,fade(COOL,.42))
			txt(["源端","远端"][j],415,y,28,PALE,"bold")
			if i>0:txt("预约签收",596,y,29,COOL,"bold")
			if i==3:txt("接触记录    缺",907,y,26,LAMPS,"bold")
		return
	if plain:
		shot(desk,.222 if k in [4,7] else .708,.443,1.767+.088*u)
		return
	shot(desk,.456 if left else .607,.361,1.523+.029*u if k<5 else 1.342+.074*u)
	face(s,left,1.137 if k in [0,9] and actor=="b" else 1.066)

func archive_insert(index,z):
	var src=Rect2(3+836*(index%2),4+470*floori(index/2.),829,462)
	var p=Vector2(800.-808.*z,427.-450.*z)
	var area=Rect2(p,Vector2(1616.,900.)*z)
	image_part("recordshelf25",src,area)
	if index==1:
		g.draw_set_transform(p,0.,area.size/src.size)
		txt("旧学号",485,124,19,PEN,"bold")
		ln(485,156,638,156,fade(PEN,.78),5.)
		for x in [666,677,683,698]:ln(x,155,x+6,155,PEN,3.)
		g.draw_set_transform(Vector2.ZERO)

func receipt_slip(s,i,u):
	var d=g.stage.directing
	var st=g.stage.acting
	var zoom=1.036+.054*u if i==5 else 1.372+.041*u if i==6 else 1.137-.078*u
	d.draw_cel("receiptseat25",.509 if i==5 else .627 if i==6 else .475,.427,zoom,.437)
	var moving=g.cfg.motion and g.shell.panel==""
	var celery="receiptseat25speech"
	if moving and st.blink_at("j"):
		d.pose_layer(celery,Rect2(1131,323,78,43))
		d.pose_layer(celery,Rect2(1230,288,96,57))
	if moving and st.blink_at("b"):d.pose_layer(celery,Rect2(477,299,38,45))
	if moving and st.utter("j"):d.pose_layer(celery,Rect2(1214,394,94,59))
	if not moving or not st.utter("b"):d.pose_layer(celery,Rect2(452,394,41,42))
	g.draw_set_transform(d.at(.521,.428),.122,Vector2.ONE*d.loc.size.x/1672.)
	txt("改 袖",-19,13,16,PEN,"serif")
	for j in range(4):ln(-22,35+13*j,12+5*(j%3),35+13*j,fade(PEN,.63),1.54)
	ln(-17,103,15,103,Color("993c37"),3.)
	g.draw_set_transform(Vector2.ZERO)

func claim_close(s,b,k,i,t,u):
	var n=int(b.relief25.substr(0,1))*2+int(b.relief25.substr(1,1))
	if s.who=="n" or k==0 and i==3:
		var src=Rect2(3+836*(n%2),4+470*floori(n/2.),829,462)
		var z=1.022+.061*u if k==0 and i==0 else 1.274+.079*u
		var y=709.-900.*z if n==0 or n==2 else 406.-450.*z
		var focus=.47 if n in [0,2] else .563
		var x=clampf(800.-1616.*z*focus,1600.-1616.*z,0.)
		var area=Rect2(x,y,1616.*z,900.*z)
		rect(0,0,W,H,NAVY)
		if n==2:
			image_part("aidclaims25",src,area)
			rect(0,0,W,H,fade(NAVY,.86))
			var h=696.+10.*u
			var w=h*src.size.x/src.size.y
			area=Rect2(800.-w*.5,720.-h,w,h)
		image_part("aidclaims25",src,area)
		if n==0 and i==3:
			var p=area.position+area.size*Vector2(.739,.719)
			var light=sin(.72+u*1.72)
			circle(p.x,p.y,63,fade(COOL,light),3.)
			ln(p.x-39,p.y-48,p.x-164,p.y-177,COOL,2.)
			rect(p.x-392,p.y-221,243,68,fade(NAVY,.91))
			center("04-16",p.x-390,p.y-176,239,36,COOL,"mono")
		if n==0:gradient(0,661,1600,51,fade(NAVY,.0),NAVY)
		return
	var left=s.who in ["b","许芮","车工耿津"]
	var room="claimport" if n in [0,2] else "signedpalm"
	shot(room,.32 if left else .693,.448,1.28+.043*u)
	face(s,left,1.103)

const ArchiveType25=preload("res://world/focus_sample.gd")
const SLOT_HOLES=[Vector2(1319,401),Vector2(1435,402),Vector2(1344,464),Vector2(1431,453)]
func family_marks(id,tm,shade,one=""):
	var ink=Color("5c4136")*shade
	var brick=Color("973e36")*shade
	var blue=PEN*shade
	if id=="stairfive25":
		if one in ["","stair"]:
			txt("5",191,586,38,blue,"bold")
			txt("梯",219,584,23,blue,"bold")
			ln(248,553,248,591,ink,1.)
			txt("施工",255,567,13,ink,"bold")
			txt("04.17",255,585,13,ink,"mono")
		if one=="":
			rect(945,221,121,33,Color("183465")*shade)
			frame(945,221,121,33,Color("ffd981")*shade,2.)
			center("5 梯　2–8 层",945,244,121,17,PALE*shade,"bold")
		if one in ["","arrival"]:
			txt("修鞋台",682,453,16,ink,"serif")
			frame(677,433,60,27,brick,1.2)
		if one in ["","actual"]:
			g.draw_arc(Vector2(1005,445),31.,tm*.398,tm*.398+1.28,28,Color("bdffdf")*shade,2.75,true)
		if one in ["","chat"]:
			txt("吉",1672,386,11,blue,"bold")
			ln(1675,386,1675,396,ink,.73)
		return
	if id=="emulsionglass20":
		if one in ["","film"]:
			txt("三号楼",296,457,16,blue,"serif")
			for j in range(4):
				var y=472+12*j
				ln(299,y,339+fposmod(13*j,25),y,fade(blue,.64),2.3)
			g.draw_texture_rect(ArchiveType25.glass(3),Rect2(359,433,63.,72.),false,shade)
			if one=="":
				var y=482.+55.*sin(tm*1.815)
				ln(283.,y,427.,y,fade(COOL,.71)*shade,1.85)
		if one in ["","reading"]:
			g.draw_texture_rect(ArchiveType25.glass(0),Rect2(657,582,76.,87.),false,shade)
		if one in ["","draw"]:
			txt("三",1023,462,18,ink,"serif")
			for j in range(7):ln(1063+j*4,459,1063+4*j,477,blue,1.4)
			ln(1020,493,1020,477,brick,2.)
			ln(1020,477,1077,477,brick,2.)
			ln(1077,477,1077,461,brick,2.)
			txt("5",1050,473,15,blue,"mono")
			ln(1151,477,1180,477,brick,4.6)
			for j in range(5):ln(1151+6*j,474,1152+6*j,467,brick,1.7)
		if one in ["","pair"]:
			center("5  梯",1489,486,85,29,ink,"serif")
			for j in 2:
				frame(1495+46*j,527,33,28,brick,1.6)
				txt(["32","70"][j],1501+46*j,548,16,brick,"mono")
			for pt in SLOT_HOLES:
				var q=(pt-Vector2(1319,401))*.65+Vector2(1494,453)
				circle(q.x,q.y,3.,ink,1.1)
		return
	if id=="bookkeep20":
		if one in ["","rpbk"]:
			center("海  岸",280,483,142,26,PALE*shade,"serif")
			for j in 7:ln(284,409+j*18,296,413+j*18,Color("db575c")*shade,2.)
		if one in ["","rphas"]:
			for j in range(10):
				var u=811.+160.*floori(j/5.)-3.25*(j%5)
				var v=462.+18.*(j%5)
				ln(u,v,u+62.,v,fade(blue,.67),1.72)
				if j<3:
					frame(u+71,v-12,16,14,brick,1.63)
					txt("收",u+74,v-1,11,brick,"serif")
		if one in ["","rpsale"]:
			center("入库",1461,312,165,26,ink,"serif")
			center("10",1461,368,165,32,blue,"mono")
			for j in 6:ln(1492,398+j*15,1587,398+j*15,fade(ink,.77),1.6)
		return
	if id=="quayframe20":
		if one in ["","rkplate"]:txt("11841",310,526,24,LAMPS*shade,"mono")
		if one in ["","rkmeas"]:
			txt("11842",811,510,20,blue,"mono")
			ln(1013,410,1027,449,brick,3.)
			ln(1024,406,1038,445,brick,3.)
			for j in range(5):ln(1014.+2.5*j,414+j*7.,1025.+2.5*j,411+j*7.,ink,1.83)
		if one in ["","rkglue"]:
			for j in range(3):
				var p=1441.+55*j
				txt(["原版","抄标","实测"][j],p,450,15,ink,"bold")
				txt(["11841","11842","11842"][j],p-10.,479.,12,ink if j!=1 else brick,"mono")
		return
	if id=="weft20":
		if one in ["","rlthread"]:
			for j in range(4):ln(452.,528.+5.*j,470.,511.+5.*j,blue,2.35)
			ln(450,509,469,554,blue,3.1)
		if one in ["","rlcloth"]:
			for j in range(2):circle(885+j*8,488,7.,LAMPS*shade,2.1)
		if one in ["","rllamp"]:
			txt("穆",1486,462,16,ink,"serif")
			txt("乐",1545,448,16,ink,"serif")

func family_case(s,b,k,i,t,u):
	var job=int(b.get("family25",-1))
	var outside=job<0 and k in [4,5,10,11,12]
	var film="emulsionglass20"
	var id=["bookkeep20","quayframe20","weft20"][job] if job>=0 else "stairfive25" if outside else film
	var item=g.stage.dock().file_at(s,b).get("id","")
	var vo=s.who
	var left=vo in ["罗琴","b","向虹","穆姨","临时出库员"]
	var plain=vo in ["n","s"]
	if item!="":
		var code="084."+item
		if g.exhibits.HARBOR25.has(code):
			var part=g.exhibits.HARBOR25[code][1]
			var p=part.get_center()/Vector2(1860.,846.)
			var z=clampf(446./part.size.y,1.832,3.69)
			if i==0:
				shot(id,p.x,p.y,z+.112*u)
				if item=="lines":
					var d=g.stage.directing
					g.draw_set_transform(d.loc.position,0.,d.loc.size/Vector2(1860.,846.))
					for point in SLOT_HOLES:
						var loc=point+Vector2(26.,-13.)*(1.-(smoothstep(.0,.92,t) if not g.cfg.instant and g.flow.visible<s.quote.length() else 1.))
						circle(loc.x,loc.y,10.,COOL,1.24)
						ln(loc.x-7,loc.y,loc.x+7,loc.y,COOL,1.07)
						ln(loc.x,loc.y-7,loc.x,loc.y+7,COOL,1.07)
					g.draw_set_transform(Vector2.ZERO)
				return
			shot(id,p.x+(.107 if p.x<.5 else -.107),p.y-.10,1.565+.052*u)
			if not plain:face(s,p.x>.5,1.075)
			return
	if job>=0:
		if plain:
			if k==0 and i==0:
				shot(id,.293+.163*u,.327,1.011+.125*u)
			elif job==1:
				shot(id,.214 if k in [0,2] else .743,.592,2.221+.165*u)
			elif job==2:shot(id,.31 if k==0 else .657,.632,1.66+.113*u)
			else:shot(id,.206 if k!=4 else .537,.547,1.98+.169*u)
		elif job==1 and k==2 and i==2:
			shot(id,.48,.494,1.621+.063*u)
			face(s,false,1.096)
		elif job==1 and k==3 and i==1:
			shot(id,.217,.602,2.65+.115*u)
		else:
			shot(id,.58 if left else .443,.365 if k==0 else .495,1.308+.055*u)
			face(s,left,1.127 if k==0 else 1.072)
		return
	if k==0 and i==0:
		shot(film,.44+.126*u,.327,1.06+.034*u)
		ln(0,640.,1616.,640,fade(LAMPS,.24+.72*u),4.2)
		return
	if k==0 and i in [7,8,10] or k==6 and i==0:
		shot(film,.197,.562,2.432+.072*u)
		rect(0,0,W,H,fade(NAVY,.39))
		rect(843,174,425,413,Color("ecdbbf"))
		frame(859,191,393,379,PEN,.98)
		var raw=k==6
		var easing=smoothstep(.0,.947,t) if not g.cfg.instant and g.flow.visible<s.quote.length() else 1.
		var focus=clampi(roundi(4.*(1.-easing)),0,4) if raw else 4
		g.draw_texture_rect(ArchiveType25.glass(focus,true),Rect2(944,254,224,258),false)
		center("透光复核" if raw else "旧读头取点",845,252,421,25,PEN,"bold")
		var label="自动读数   /   6"
		if raw:
			label="回钩缺口   /   5" if ArchiveType25.proof(focus).digit==5 else "逐点复核中"
		center(label,845,545,421,23,PEN,"bold")
		return
	if k==9 and i in [0,2,5,6,7]:
		shot(film,.706,.338,1.531+.14*u)
		if i==7:return
		rect(0,0,W,H,fade(NAVY,.57))
		for n in range(2 if i>=5 else 1):
			var c=Vector2(487.+n*632.,383.) if i>=5 else Vector2(800.,383.)
			if n:c.y+=117.*(1.-u)
			g.draw_set_transform(c,-.061 if n==0 else .031)
			rect(-255,-176,540,398,fade(NAVY,.38))
			rect(-271,-196,540,398,Color("fff0d6"))
			txt("当事人存根" if n else "转运车单",-209,-121,32,PEN,"bold")
			ln(-212,-82,210,-82,PEN,2.)
			txt("核对旧址" if n else "件数     1 箱",-209,-9,31,PEN,"serif")
			txt("现址     未授权" if n else "箱号",-209,96,31,Color("923841"),"bold")
			if not n:ln(-82,97,187,97,PEN,1.6)
			g.draw_set_transform(Vector2.ZERO)
		return
	if outside:
		if k==5 and i==3:
			var d=g.stage.directing
			d.draw_cel("doormend25",.507+.027*u,.408,1.008+.037*u,.43)
			var tip=d.at(.38,.517)
			if g.cfg.motion:
				var light=pow(clampf(1.-absf(t-.71)*2.34,.0,1.),2.)
				ln(tip.x-19,tip.y-4,tip.x+18,tip.y+3,fade(PALE,light),2.4)
			return
		if k==10 and i==1:
			g.stage.directing.draw_cel("doorfoot25",.512-.046*u,.715,1.278+.17*u,.539)
			return
		if k==10 and i==0:
			shot(id,.358+.121*u,.422,1.047+.083*u)
		elif k==12 and i in [0,3] or k==10 and i in [4,8]:
			shot(id,.54,.526,2.8+.177*u)
			if k==12 or i==8:
				var p=g.stage.directing.at(.54,.528)
				var phase=(1.-smoothstep(.08,.92,t) if not g.cfg.instant and g.flow.visible<s.quote.length() else 0.) if k==12 and i==3 else 1.
				if phase>.016:
					g.draw_set_transform(p,0.,Vector2(.72+.28*phase,.72+.28*phase))
					rect(133,-96,338,202,fade(NAVY,.89*phase))
					txt("访客预约",167,-34,28,fade(PALE,phase),"bold")
					ln(167,-11,433,-11,fade(COOL,phase),1.62)
					txt("等候回复",167,52,30,fade(COOL,phase),"serif")
					g.draw_set_transform(Vector2.ZERO)
				for v in 2:disc(p.x+133.+v*22.,p.y+118.,6.3,LAMPS)
		else:
			shot(id,.394 if left else .681,.444,1.523+.048*u)
			face(s,left,1.069 if k==5 else 1.137)
		return
	if plain:
		if k==1 and i==0:shot(film,.236,.284,2.132+.156*u)
		elif k==7 and i==0 or k==1 and i==8:shot(film,.599,.544,2.019+.09*u)
		elif k==13 and i==4:shot(film,.555,.543,1.359+.052*u)
		else:shot(film,.471+.115*u,.366,1.156+.052*u)
		return
	shot(film,.613 if left else .412,.417,1.324+.054*u)
	face(s,left,1.108 if k in [0,7] else 1.063)

# Pier device inks are local to a single object, so the same labels stay
# under the glass when the player changes magnification.
func pier_marks(tm,shade,only=""):
	if only=="" or only=="bank":
		rect(270,523,52,15,NAVY*shade)
		center("22:15–20",271,534,51,10,COOL*shade,"mono")
		disc(289,546,2.8,fade(LAMPS,.75+.24*sin(tm*2.))*shade)
	if only=="" or only=="dock":
		center("22:18",645,483,53,13,PEN*shade,"mono")
		for i in 3:ln(651,489+6*i,690-6*i,489+6*i,fade(PEN,.72)*shade,1.2)
		circle(685,514,5.,Color("ab4645")*shade,1.18)
	if only=="" or only=="plan":
		for k in 2:
			var x=1108+k*70
			center("停查" if k==0 else "销毁",x,521,52,12,PEN*shade,"bold")
			for p in 3:ln(x+6,527+6*p,x+44-5*p,527+6*p,fade(PEN,.71)*shade,1.2)
			ln(x+7,557,x+45,557,fade(PEN,.76)*shade,1.18)
			if k==0:circle(x+32,550,8.,Color("ad4944")*shade,2.15)
	if only=="" or only=="cargo":
		for ix in 3:
			var y=[494,546,597][ix]
			center(["02","05","09"][ix],1575,y+8,16,9,PEN*shade,"mono")
	if only!="":return
	for i in 15:
		var x=631+66*i+13*sin(i*3.51)
		var y=446+11*cos(tm*1.62+i*1.13)
		ln(x,y,x+17.+11*sin(i*1.32+tm),y,fade(COOL,.12)*shade,1.26)

func counter_marks(id,r,tm,shade):
	g.draw_set_transform(r.position,0.,r.size/Vector2(1672.,941.))
	var s=g.s
	var call=s.get("mode","")=="talk" and g.flow.active().get("pier25",-1)==12 and s.line==8
	if id=="emergentmail25":
		var delivered=s.get("line",1)>0 or g.flow.char_time>.56 or g.cfg.instant or not g.cfg.motion
		txt("深井    →    望津",1033,397,24,COOL*shade,"bold")
		ln(1035,415,1331,411,fade(COOL,.42)*shade,1.5)
		txt("已收到" if delivered else "接收中",1033,464,34,LAMPS*shade,"bold")
		txt("单程光时    ≥ 14 分钟",1034,501,18,PALE*shade,"bold")
		for j in 7:
			disc(1231+j*15,456,3.7,fade(COOL,1. if delivered else .37+.35*sin(tm*8.-j))*shade)
		return
	if id=="countervacant25":
		for j in 2:ln(403,601.+j*5,415,603.+j*5,fade(PEN,.64)*shade,1.1)
		return
	for h in 2:
		txt(["院","长"][h],264,284+h*24,18,PEN*shade,"bold")
		var x=690+280*h
		var y=604+27*h
		ln(x-11,y,x+81,y+9,fade(PEN,.46)*shade,1.8)
		ln(x-18,y+6,x+29,y+11,fade(PEN,.64)*shade,1.7)
		ln(x-22,y+12,x+15,y+16,fade(PEN,.57)*shade,1.54)
		ln(x+45,y+16,x+84,y+19,Color("a3463c")*shade,3.4)
	ln(1432,628,1504,636,COOL*shade,5.45)
	if call:
		var t=g.flow.char_time
		var lit=smoothstep(.064,.27,t)*(1.-smoothstep(.42,.794,t)) if g.cfg.motion and not g.cfg.instant and g.flow.visible<s.quote.length() else 0.
		if lit>.01:
			ln(1411,654,1491,662,fade(LAMPS,lit)*shade,6.14)
			ln(1408,653,1494,662,fade(LAMPS,.23*lit)*shade,14.)

func pier_case(s,b,k,i,t,u):
	var id="eastpier25"
	var who=s.who
	var plain=who in ["n","s"]
	var left=who in ["b","简晨","送达员娄敏","码头值守郝班"]
	var d=g.stage.directing
	if k==11:
		id="emergentmail25"
		if i==0:shot(id,.668+.035*u,.466,1.534+.322*u)
		elif i==3:shot(id,.412,.621,2.031+.098*u)
		elif i==6:shot(id,.758+.11*u,.465,1.45-.129*u)
		else:shot(id,.568 if left else .393,.459,1.18+.039*u)
		water(.0,.21,.0,.75,g.time)
		if not plain:face(s,who=="j" if i<3 else left,1.074)
		return
	if k==12:
		id="countersealed25"
		if i==0:shot(id,.229+.165*u,.526,1.049+.151*u)
		elif i in [2,5]:shot(id,.563 if i==2 else .232,.673,2.213+.13*u)
		elif i==8:
			shot(id,.875,.673,3.318+.23*u)
		elif i==6:
			shot(id,.347,.478,1.084+.024*u)
			rect(0,0,W,H,fade(NAVY,.44))
			g.draw_set_transform(Vector2(795.,381.+25.*(1.-u)),-.033,Vector2.ONE)
			rect(-356,-161,727,346,fade(NAVY,.6))
			rect(-363,-174,726,344,Color("fbebd3"))
			center("临 时 接 管 通 知",-281,-87,562,38,PEN,"heading")
			ln(-285,-56,285,-56,PEN,1.6)
			txt("接收端未收到双签文件。", -266,5,29,PEN,"serif")
			txt("即刻暂停移交。",-266,56,29,PEN,"serif")
			txt("签发",26,123,23,PEN,"bold")
			ln(95,128,278,128,PEN,1.53)
			g.draw_set_transform(Vector2.ZERO)
		else:
			shot(id,.452 if who=="林镜川" else .669,.457,1.218+.036*u)
			if not plain:face(s,who=="林镜川" or who=="b",1.082)
		return
	var item=g.stage.dock().file_at(s,b).get("id","")
	if k==3 and item in ["bank","dock","plan","cargo"]:
		var part=g.exhibits.HARBOR25["085."+item][1]
		var p=part.get_center()/Vector2(1860.,846.)
		if i==0:
			shot(id,p.x,p.y,clampf(413./part.size.y,2.,3.44)+.119*u)
			return
		shot(id,p.x+(.091 if p.x<.5 else -.091),p.y-.074,1.562+.056*u)
		face(s,p.x>.5)
		return
	if k==0 and i==0:
		shot(id,.258+.129*u,.415,1.196-.105*u)
	elif k==0 and i in [3,4,7] or k==4 and i==2 or k==7 and i==0:
		shot(id,.163 if k==0 and i==3 else .621,.617,2.751+.193*u)
	elif k==1 and i in [0,5,7] or k==7 and i==2:
		shot(id,.059+.063*u,.473 if i!=7 else .697,1.596+.127*u)
	elif k==8 and i in [4,8] or k==13 and i==6:
		shot(id,.498+.063*u,.431,1.542+.124*u)
	elif plain:
		shot(id,.608-.101*u if k>3 else .322+.078*u,.387 if k!=9 else .588,1.239+.069*u)
	else:
		shot(id,.34 if k<4 and not left else .736 if k>=4 and left else .521,.457,1.237+.053*u)
		face(s,left,1.042 if i%3 else 1.115)

# Witnesses may see the old repair. Fitting data never travels to the
# public platform. Evidence miniatures may be reopened in a later chapter.
func liner_marks(id,tm,shade,only=""):
	var ink=PEN*shade
	var cinnabar=Color("923937")*shade
	if id=="mendingbay25":
		if only=="" or only=="vcarry":
			center("升降口   /   05:04",872,495,225,22,ink,"bold")
			ln(865,504,1111,505,ink,1.19)
			txt("搬运     丘余舟",866,536,21,ink,"serif")
			txt("改作公用",851,568,20,cinnabar,"bold")
			ln(941,568,1085,569,ink,1.32)
		if only=="" or only=="vlog":
			center("冷槽入库   /   05:11",1366,467,308,23,COOL*shade,"bold")
			ln(1364,477,1666,477,fade(COOL,.48)*shade,1.55)
			for j in 3:
				center(["车组","器材","私物"][j],1350+96*j,506,88,18,PALE*shade,"bold")
				center("63",1344+96*j,536,88,25,LAMPS*shade,"mono")
	elif id=="switchlid25":
		if only=="" or only=="vschool":
			center("学员中心   /   领用单",857,432,280,24,ink,"bold")
			ln(857,444,1130,444,ink,1.32)
			txt("训练壳   1",852,480,20,ink,"bold")
			txt("衬套   0",1005,480,20,cinnabar,"bold")
			txt("于榕",958,522,27,ink,"serif")
		if only=="" or only=="vtime":
			ln(454,584,465,582,ink,1.88)
			ln(455,592,467,590,ink,1.88)
	elif id=="linerroom25":
		var rental=only in ["vworker","vfilled","vistore"] if only!="" else g.flow.active().get("bag25","")=="11"
		if only=="" or only in ["vworker","vpermit"]:
			center("工段   /   明日排班" if rental else "冷槽后室   /   暂存",1310,493,366,26,ink,"bold")
			ln(1315,508,1660,510,ink,1.5)
			txt("轻岗      半日" if rental else "低柜      明早复检",1346,555,29,cinnabar,"bold")
			txt("骆麦冬",1498,608,25,ink,"serif")
		if only=="" or only in ["vfract","vfilled"]:
			var height=513+64.*sin(tm*2.5)
			var width=81.+absf(height-528.)*.09
			ln(954-width,height,954+width,height,fade(COOL,.67)*shade,2.28)
			if not rental:
				ln(936,449,936,467,cinnabar,2.5)
				ln(937,468,965,468,cinnabar,2.5)
				ln(966,468,973,457,cinnabar,2.4)

func liner_return(s,b,k,i,t,u):
	var code=b.bag25
	var id={"00":"mendingbay25","01":"linerroom25","10":"switchlid25","11":"linerroom25"}[code]
	var who=s.who
	var left=who in ["b","丘余舟","于榕","贺絮","西口班工"]
	var plain=who in ["n","s"]
	var d=g.stage.directing
	if k==1:
		var item=g.stage.dock().file_at(s,b).get("id","")
		var key="085."+item
		if g.exhibits.HARBOR25.has(key):
			var part=g.exhibits.HARBOR25[key][1]
			var p=part.get_center()/Vector2(1860.,846.)
			var reading=item in ["vlog","vslit","vfilled","vschool","vistore"]
			var z=clampf(482./part.size.y,1.63,3.7)+.124*u
			var offset=264./(1980.*z) if reading else .0
			shot(id,p.x-offset,p.y,z)
			if reading and not plain:g.stage.portrait(who,s.mood,302,true,.994,927.)
			if item in ["vfold","vident","vslit"]:
				var cx=619. if item=="vfold" else 604. if item=="vident" else 1697.
				var cy=575. if item=="vfold" else 620. if item=="vident" else 533.
				var pos=d.at(cx/1860.,cy/846.)
				var travel=smoothstep(.0,.85,t) if not g.cfg.instant and g.flow.visible<s.quote.length() else 1.
				var wide=51.*d.loc.size.x/1860.
				for side in [-1.,1.]:
					var x=pos.x+(wide+64.*(1.-travel))*side
					ln(x,pos.y-61,x,pos.y+69,COOL,2.5)
					for a in [-1.,1.]:ln(x,pos.y+a*65,x-side*29.,pos.y+a*65,COOL,2.5)
			return
	if k==0 and i==0:
		shot(id,.341+.16*u,.41,1.144-.131*u)
		return
	if k==3 and code=="01" and i==3:
		d.draw_cel("halfsleeve25",.447+.058*u,.68-.056*u,1.33-.217*u,.469)
		water(.341,.546,.0,.54,g.time,.27)
		if g.cfg.motion:
			var w=d.loc.size.x
			for j in 4:
				var q=fposmod(t*.43+.26*j,1.)
				var p=d.at(.294+.013*sin(q*6.+1.3*j),.617-.149*q)
				var f=sin(PI*q)
				g.draw_arc(p,w*.009,1.,2.65,17,fade(PAPER,.089*f),1.9,true)
		return
	if k==3 and code in ["01","11"]:
		shot("darktower25",.183+.068*u,.556,1.289+.094*u)
		water(.473,.911,.0,.685,g.time,.19)
		if not plain:face(s,left,1.081)
		return
	if k==0 and i==3 and code=="01" or k==2 and i==2 and code=="11":
		shot(id,.516 if k==0 else .783,.537,2.369+.124*u)
		return
	if k==0 and i==4 and code=="10":
		shot(id,.433+.123*u,.53,1.013+.038*u)
		return
	if plain:
		shot(id,.763-.052*u if k==2 else .259+.072*u,.614,1.615+.189*u)
	else:
		shot(id,.51 if left else .371,.458,1.196+.043*u)
		face(s,left,1.066 if k==0 else 1.114)

func response_marks(id,tm,shade,only=""):
	var dark=PEN*shade
	if id=="silverbook":
		if only=="" or only=="notice":
			center("M-13     改址",1486,511,101,13,dark,"mono")
		if only=="" or only=="audit":
			txt("退回",1121,489,13,Color("98392a")*shade,"bold")
		if only=="" or only=="admit":
			center("转交",645,523,83,14,dark,"bold")
			center("拦退",808,523,80,14,dark,"bold")
		if only=="" or only=="register":
			for j in 2:
				var x=278+j*159
				ln(x-14,486,x+28,487,dark,1.)
				disc(x-7,497,2.6,Color("98392a")*shade)
				ln(x,497,x+20,498,dark,1.1)
		return
	var current=only=="" and not g.s.is_empty()
	var beat=int(g.flow.active().get("dark25",0)) if current else 2
	var safe=not current or g.flow.active().get("rescue25",false)
	var back=safe and beat>=2
	# The circumstances are deliberately unresolved until the player
	# starts reading the independent documents, after the call.
	if only=="" or only=="exit":
		var line1="北路   /   门外值守" if back else "三号冷井   /   警戒"
		center(line1,953,418,280,22,COOL*shade,"bold")
		ln(966,434,1211,434,fade(COOL,.48)*shade,1.61)
		center("去程已报    回程缺报" if back else "侧廊停用" if safe else "三号门封闭",944,472,302,25,LAMPS*shade,"bold")
		center("副门    已接返" if back else "接返核对中",951,502,296,17,PALE*shade,"bold")
	if back:
		if only=="" or only=="meet":center("旧东栏",404,492,137,23,dark,"bold")
		if only=="" or only=="seal":
			for j in 2:
				var x=667+j*102
				center(["改址","到场"][j],x,437,66,16,dark,"bold")
				center("已签",x,501,66,15,dark,"bold")
		if only=="" or only=="joint":
			center("退回",1363,434,53,13,dark,"bold")
			center("法院",1423,435,56,13,dark,"bold")
	if only!="":return
	var h=1. if not g.cfg.motion else .5+.5*sin(tm*4.4)
	ln(887,250,978,250,fade(Color("ff7956"),h*.56)*shade,16.)
	disc(1795,211,9.+6.*h,fade(Color("ff7164"),h*.59)*shade)

func dispatch86(s,b,k,i,t,u):
	var code=g.stage.dock().file_at(s,b).get("id","")
	var key="086."+code
	if not g.exhibits.HARBOR25.has(key):return false
	var tile=g.exhibits.HARBOR25[key]
	var pt=tile[1].get_center()/Vector2(1860.,846.)
	var who=s.who
	if i==0:
		shot(tile[0],pt.x,pt.y,clampf(410./tile[1].size.y,1.86,3.11)+.119*u)
		if code=="seal":
			audio_trace86("鹿声     /     医务点原声",t)
		elif code=="notice":
			rect(168,240,466,282,Color("f5e2bc"))
			txt("改址联     /     旧东栏",212,301,28,PEN,"bold")
			ln(212,323,582,323,PEN,1.4)
			txt("转交岗     M-13",213,381,28,PEN,"bold")
			txt("送件签领     卢桃",213,449,28,PEN,"serif")
			ln(215,468,215+355*u,468,Color("91424a"),1.83)
		elif code=="audit":
			edge_band(143,216,"移交保管    /    退回")
		elif code=="admit":
			edge_band(882,215,"供述原件    /    白栩")
		return true
	shot(tile[0],pt.x+(.09 if pt.x<.5 else -.09),pt.y-.094,1.491+.089*u)
	if who not in ["n","s"]:face(s,pt.x>.5)
	return true

func audio_trace86(title,t):
	rect(131,417,394,139,fade(NAVY,.894))
	txt(title,162,464,23,LAMPS,"bold")
	for j in 38:
		var amp=2. if not g.cfg.motion or g.flow.visible>=g.s.quote.length() else 1.+24.*absf(sin(j*.89+t*3.4)*cos(j*.36-t*1.82))
		ln(164+8.7*j,505.-amp,164+8.7*j,505.+amp,COOL,3.15)

func council86(s,b,k,i,t,u):
	var d=g.stage.directing
	var alt=b.rescue25
	var id="countervacant25"
	if k==14 and not alt:
		if i==3:
			d.draw_cel("countervacant25",.912,.667,3.218+.338*u,.441)
			g.draw_set_transform(d.loc.position,0.,d.loc.size/Vector2(1672.,941.))
			var lit=smoothstep(.036,.427,t)
			ln(1430,628,1506,636,fade(COOL,lit),5.36)
			g.draw_set_transform(Vector2.ZERO)
			return
		shot(id,.262,.617,1.598+.132*u)
		if i==2:face(s,false);return
		rect(0,0,W,H,fade(NAVY,.42))
		g.draw_set_transform(Vector2(817,389),-.097+.039*u)
		if i==0:
			rect(-334,-211,676,433,Color("ecd9b2"))
			var pts=PackedVector2Array([Vector2(-240,73),Vector2(-174,73),Vector2(-174,16),Vector2(-83,16),Vector2(-83,-74),Vector2(60,-74)])
			g.draw_polyline(pts,PEN,4.52,true)
			for j in 7:ln(59+21*j,-74,71+21*j,-74,PEN,3.45)
			txt("北楼", -272,119,23,PEN,"serif")
			txt("侧廊", -56,-98,23,PEN,"serif")
			txt("深门",144,-27,25,PEN,"serif")
			ln(-238,-160,250,-160,fade(PEN,.25))
			txt("芙蕾·瑟恩",126,154,25,PEN,"serif")
		else:
			rect(-257,-138,539,291,Color("ece8cb"))
			ln(-257,-138,-257,153,Color("c48945"),12.)
			txt("鹿声",-192,-44,46,PEN,"heading")
			txt("记者",13,-42,25,PEN,"bold")
			ln(-194,-9,198,-9,fade(PEN,.54))
			txt("住址",-192,64,23,PEN,"serif")
			for j in 5:ln(-110,54.+j*2.-2.*sin(j),202,42.+j*3.,PEN,3.51)
			for j in 61:
				var x=-218+fposmod(j*317.,391.)
				var y=108.+24.*sin(5.371*j)+.044*x
				disc(x,y,8.+9.*sin(j)*sin(j),fade(Color("214f71"),.19))
		g.draw_set_transform(Vector2.ZERO)
		return
	if i==0:
		shot(id,.147+.071*u,.398,1.521+.118*u if k!=12 else 2.113)
		if k==12:
			rect(623,204,626,278,fade(NAVY,.91))
			txt("望津分院     /     交班",675,260,26,LAMPS,"bold")
			ln(674,283,1180,283,fade(COOL,.56))
			for j in 2:
				txt(["主持","见证"][j],675,346+76*j,26,PALE,"bold")
				ln(774,353+76*j,1158,353+76*j,PALE,1.45)
	elif alt and i==5 or k==11 and i==8:
		shot(id,.514,.831,2.486+.166*u)
	elif alt and i==6:
		shot(id,.149,.487,2.22+.091*u)
	elif k==11 and i==6 or k==12 and i==5:
		shot(id,.247,.601,2.484+.11*u)
	else:
		shot(id,.584 if s.who=="林镜川" else .343,.471,1.139+.034*u)
		face(s,s.who=="林镜川",1.123 if i%2 else 1.034)

func response86(s,b,k,i,t,u):
	var alt=b.rescue25
	var who=s.who
	var plain=who in ["n","s"]
	var d=g.stage.directing
	var left=who in ["b","韩远","女教师湛楠","鹿声","卢桃","递件跑腿卢桃"]
	if k<=1:
		var id="clearance25"
		if k==0 and i==0:
			shot(id,.029+.216*u,.404,1.367-.331*u)
		elif k==0 and i==2 or k==1 and plain:
			shot(id,.407 if not alt else .591,.529,2.155+.263*u)
		elif plain:
			shot(id,.178 if i==5 else .852,.366,1.565+.197*u)
		else:
			shot(id,.552 if left else .423,.417,1.203+.043*u)
		water(.0,.157,.0,.76,g.time)
		water(.888,1.,.017,.726,g.time)
		if not plain:face(s,left,1.062 if i%2 else 1.117)
		return
	if k==7 or alt and k==2:
		if dispatch86(s,b,k,i,t,u):return
	if alt and k==6 or not alt and k>=11:
		council86(s,b,k,i,t,u)
		return
	if alt:
		if k==3 and i==0:
			d.draw_cel("soakednote25",.36+.06*u,.429,1.014+.052*u)
		elif k==3 and i==3:
			d.draw_cel("soakednote25",.428,.686,1.85+.144*u,.508)
		elif k==3 and i in [5,6,8] or k==4 and i in [0,1]:
			d.draw_cel("soakednote25",.75+.032*u,.312 if i!=8 else .546,1.423+.148*u)
		elif who=="鹿声":
			d.draw_cel("soakednote25",.336,.334,1.524+.086*u)
		else:
			shot("harbormedic",.608 if left else .371,.476,1.28+.055*u)
			if not plain:face(s,left)
		return
	if k in [2,5]:
		if k==2 and i==0:
			d.draw_cel("smallshoes25",.487+.06*u,.475,1.07+.032*u)
		elif k==5 and i==2:
			d.draw_cel("benchwet25",.573,.824,2.147+.337*u,.442)
		elif k==2 and i==5:
			d.draw_cel("smallshoes25",.57,.482,2.029+.261*u)
		elif k==2 and i==8:
			d.draw_cel("smallshoes25",.282,.38,1.427+.097*u)
		else:
			# Only the corridor and the cot behind the bench are in this
			# reverse shot; the shoes cannot appear under it prematurely.
			d.draw_cel("benchwet25",.841 if left else .769,.327,1.642+.045*u)
			if not plain:face(s,left,1.121 if i%2 else 1.065)
		return
	if k==6:
		if plain:
			if i==7:
				d.draw_cel("benchwet25",.561,.688,1.852+.062*u)
				rect(378,203,731,349,Color("f1e5c9"))
				txt("三号井    /    值守交接",444,284,36,PEN,"heading")
				ln(443,322,1033,322,PEN,1.62)
				txt("接回时间",444,391,23,PEN,"bold")
				txt("本人签名",444,477,23,PEN,"bold")
				for j in 2:ln(612,401+84*j,966,401+84*j,PEN,1.21)
			else:d.draw_cel("benchwet25",.568+.072*u,.479,1.007+.065*u)
		else:
			d.draw_cel("benchwet25",.746 if left else .371,.391,1.38+.047*u)
			face(s,left,1.132 if i in [2,6] else 1.037)
		return
	if k==10 and plain:
		shot("silverbook",.396 if i==0 else .615,.611,2.879+.115*u)
	else:
		shot("silverbook",.619 if left else .332,.445,1.242+.045*u)
		if not plain:face(s,left,1.084)

# Civil court, first joint record. The four originals are laid out in the
# same order in the room, case book and magnifier.
func hall_marks(tint,id=""):
	var col=Color("433759")*tint
	if id in ["","tape"]:
		txt("七月五日",283.,513.,14,col,"serif")
		txt("09:40",286.,567.,17,col,"mono")
	if id in ["","desk"]:
		txt("关素蘅",661.,504.,14,col,"serif")
		ln(647,531,743,534,fade(col,.67),1.5)
		ln(624,566,678,568,fade(col,.64),1.5)
		ln(691,566,716,568,fade(col,.64),1.5)
	if id in ["","other"]:
		# Emulsion side turned away. The serial is on the other side.
		ln(1039,534,1083,536,LAMPS*tint,2.07)
		ln(1034,541,1078,543,LAMPS*tint,1.72)
	if id in ["","copies"]:
		for j in 4:
			ln(1353.+j*3.,505.+15.*j,1461.+j*4.,498.+15.*j,fade(col,.38),.96)
			ln(1504.+j*5.,498.+15.*j,1612.+j*6.,503.+15.*j,fade(col,.38),.96)

func landing(s,i,t,u):
	var d=g.stage.directing
	if i==6:
		g.stage.watch(Rect2(0.,0.,W,H),minf(t,3.4),21599. if g.cfg.motion else 21600.,"公  示")
		return
	if i<4:
		d.draw_cel("cg_firstrecord",.462 if i==3 else .551,.416,2.037+.067*u if i==3 else 1.018+.031*u)
		return
	if i==4:d.draw_cel("twoways25",.526-.025*u,.42,1.012+.013*u)
	else:d.draw_cel("twoways25",.286,.468,1.684+.032*u)
	g.stage.dust(Rect2(0.,0.,839.,385.),LAMPS,13)
	if not g.cfg.motion or g.shell.panel!="":return
	var actor=g.stage.acting
	if actor.last_stamp!=g.time:
		actor.evidence.clear()
		actor.last_stamp=g.time
	for who in ["b","j"]:
		if actor.utter(who):
			d.pose_layer("twoways25speech",Rect2(480,533,78,43) if who=="b" else Rect2(1184,378,72,37))
			actor.evidence["speech_twoways25_"+who]=true
		if actor.blink_at(who):
			if who=="b":
				d.pose_layer("twoways25speech",Rect2(394,448,89,52))
				d.pose_layer("twoways25speech",Rect2(507,412,60,54))
			else:
				d.pose_layer("twoways25speech",Rect2(1102,301,51,37))
				d.pose_layer("twoways25speech",Rect2(1180,264,91,52))
			actor.evidence["blink_twoways25_"+who]=true

func signhall(s,b,k,i,t,u):
	if k==15:
		landing(s,i,t,u)
		return
	var id="coverdesk25"
	var plain=s.who in ["n","s"]
	var left=s.who in ["b","姚荻","桑达","许芮","卢桃","修鞋匠苗柯","阿湛的妈妈","简冬青"]
	var d=g.stage.directing
	if k==0 and i==0:
		shot(id,.114+.273*u,.459,1.31-.231*u)
		return
	if k==5:
		var spot=g.stage.dock().file_at(s,b).get("id","")
		var x={"desk":.37,"tape":.172,"other":.582,"copies":.804}.get(spot,.495)
		if spot=="other" and i==1:
			shot(id,.591,.64,2.49)
			rect(0,0,W,H,fade(NAVY,.55))
			queue_photo(t)
		elif i==0 and spot=="copies":
			shot(id,x,.63,2.572+.161*u)
			g.draw_set_transform(Vector2(1201.,458.),.049)
			txt("白",-173,82,48,fade(PEN,.98*u),"serif")
			g.draw_set_transform(Vector2.ZERO)
		else:
			shot(id,x+.079 if x<.5 else x-.079,.614,1.701+.064*u)
			if not plain:face(s,x>.5,1.054)
		return
	if k==6 and i in [0,4]:
		shot(id,.578,.605,1.72+.147*u)
		rect(0,0,W,H,fade(NAVY,.54))
		if i==0:queue_photo(t);return
		for h in 3:
			var flight=smoothstep(h*.203,.734+h*.203,t)
			g.draw_set_transform(Vector2(787+(h-1)*413.*flight,384.-41.*sin(h*1.63)),(h-1)*.062)
			rect(-198.,-144.,404.,307.,fade(NAVY,.4))
			rect(-201.,-156.,397.,301.,Color("fae9c9"))
			center("三号窗     /     印件 "+["甲","乙","丙"][h],-184,-85,368,26,PEN,"bold")
			ln(-164,-54,153,-54,fade(PEN,.42),1.94)
			txt("底片号",-157,3,21,PEN,"serif")
			txt("W3·0705·07",-159,72,43,Color("903413"),"mono")
		g.draw_set_transform(Vector2.ZERO)
		return
	if k==8 and i==2:
		shot(id,.813,.508,1.69+.051*u)
		rect(0,0,W,H,fade(NAVY,.41))
		g.draw_set_transform(Vector2(794.,384.),-.036)
		rect(-426,-183,872,385,fade(NAVY,.61))
		rect(-438,-199,871,385,Color("f6e6c5"))
		txt("共同记录     /     0001",-351,-113,32,PEN,"heading")
		ln(-348,-78,366,-78,fade(PEN,.42),1.66)
		txt("七月五日",-351,14,28,PEN,"serif")
		txt("领件人",-161,14,34,PEN,"serif")
		var cut=smoothstep(.24,.782,t)
		ln(-169,1.,-169+125*cut,1.-7.*cut,Color("8f361f"),3.8)
		txt("在场人",-145,96,36,fade(PEN,smoothstep(.82,1.49,t)),"serif")
		g.draw_set_transform(Vector2.ZERO)
		return
	if k==14 or k==12:
		shot(id,.936 if plain else .865,.312,2.372+.121*u if plain else 1.614+.073*u)
		if not plain:face(s,left,1.12 if s.who=="修鞋匠苗柯" else 1.058)
		return
	if k==1 and i==4:
		shot(id,.511,.641,2.141)
		g.draw_set_transform(Vector2(789.,394.),-.048)
		rect(-328,-192,658,379,Color("f7e8cb"))
		var tail=PackedVector2Array([Vector2(94,-13),Vector2(173,-75),Vector2(167,-1),Vector2(198,43),Vector2(103,23)])
		g.draw_polyline(tail,PEN,3.7,true)
		var arc=PackedVector2Array()
		for j in 65:arc.append(Vector2(-54.+156.*cos(j*TAU/64.),71.*sin(j*TAU/64.)))
		g.draw_polyline(arc,PEN,3.26,true)
		circle(-161,-17,13,PEN,2.7)
		disc(-159,-19,5.,PEN)
		for j in 7:
			var a=j*.42
			var x=-98+47*j
			g.draw_set_transform(Vector2(789.,394.)+Vector2(x,61.+47.*sin(a+.449)).rotated(-.048),.445*cos(a+.449)-.048)
			txt("••17•26".substr(j,1),-10,12,32,Color("425997"),"serif")
		g.draw_set_transform(Vector2.ZERO)
		return
	if plain:
		shot(id,.742 if k in [0,7,9] else .228,.603 if k not in [1,4] else .371,1.627+.123*u)
	else:
		shot(id,.381 if left else .641,.422,1.24+.061*u)
		face(s,left,1.112 if i%3 else 1.02)


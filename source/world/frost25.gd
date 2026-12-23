extends "res://ui/ink.gd"
# 058. The inspection desk uses the same two contacts as the working model.
# The panel at the scale is a filing terminal, never a second thermometer.
const NAVY=Color("101e39")
const CARD=Color("38283a")

func devices(id,r,shade):
	var s=g.s
	var taken=s.get("ev",{}).keys()
	taken.append(s.get("temp",{}).get("pending",""))
	var t=g.stage.scene_age if g.cfg.motion else 3.
	g.draw_set_transform(r.position,0.,r.size/Vector2(1860.,846.))
	if id=="frostlane25":
		var opened="heat" in taken
		center("三号柜   /   控制端",1599,445,154,16,shade*LIT,"bold")
		ln(1619,457,1735,457,shade*LINE,1.6)
		center("01:20" if opened else "归档副本",1597,485,156,21,shade*SUN,"bold")
		for k in 2:
			# Treads point down the slope, away from the present wheelbase.
			for i in 21:
				var x=492.+k*137.+i*9.6
				var y=677.-i*2.72
				ln(x,y,x+6,y+5,fade(NAVY,.48),3.)
				ln(x+5,y+7,x+11,y+10,fade(NAVY,.46),2.)
		for i in 13:
			var x=1130.+i*54.+19.*sin(i*2.31+t*.57)
			var y=374.+fmod(i*19.,84.)
			ln(x,y,x+32.-(i%5)*4.,y,fade(shade*PAPER,.67),1.4)
		# Seal rails and service lock are independent of the status lamp.
		for i in [234,376,940,1078]:
			ln(i,568,i,605,shade*SUN,6.)
			ln(i,579,i,591,shade*NAVY,5.)
		if "weigh" in taken:
			ln(1292,539,1362,539,shade*MINT,4.)
			ln(1307,552,1347,552,shade*PAPER,1.)
	elif id=="frostdock25":
		var seen="bell" in taken
		# The nurse has answered at the window. The lamp's red surround
		# stays red, but the central call indicator switches to acknowledged.
		var cx=701.
		var cy=527.
		var energy=.32+.25*sin(t*4.)
		disc(cx,cy,24,shade*Color("5f2942"))
		disc(cx,cy,15,shade*(MINT if seen else SUN))
		circle(cx,cy,29,shade*(MINT if seen else fade(PAPER,energy)),2.5)
		center("W-71",141,415,96,21,shade*CARD,"bold")
		for i in 3:
			ln(175,430+i*5,207+(i%2)*14,430+i*5,shade*CARD,1.1)
		rect(1697,428,31,111,shade*Color("eee0c2"))
		for j in 8:ln(1703,438+j*6,1722,438+j*6,shade*CARD,2. if j%2 else 1.)
		disc(1712,516,9,shade*Color("ae413b"))
		for i in 8:
			var x=1008.+i*63.+14.*sin(t*.65+i*.66)
			ln(x,411+i%4*8,x+20,411+i%4*8,fade(shade*Color("ffa26c"),.66),1.2)
	elif id=="frostbench25":
		var checked="bolt" in taken or "training" in taken
		center("内侧    /    逃生闩",583,367,283,23,shade*PAPER,"bold")
		center("外侧    /    门框",986,367,278,23,shade*PAPER,"bold")
		ln(924,343,924,515,shade*LINE,1.8)
		ln(667,409,667,463,shade*LIT,6.)
		ln(667,433,817,433,shade*SUN,10.)
		for j in 10:
			ln(713+j*7,433+12*(1 if j%2 else -1),720+j*7,433+12*(-1 if j%2 else 1),shade*MINT,2.)
		rect(1047,408,24,52,shade*PAPER)
		rect(1074,408,18,52,shade*PAPER)
		ln(1091,433,1173,433,shade*MINT,3.)
		disc(1186,433,14,shade*Color("70f8a0"))
		center("空柜试压" if checked else "报修三次",596,511,265,23,shade*SUN)
		center("门关信号" if checked else "复查两次",990,511,261,23,shade*LIT)
		for j in 3:
			for k in 3:ln(194+79*j,526+k*7,228+79*j,526+k*7,shade*CARD,1.6)
		center("01:09" if "schedule" in taken else "巡检",1495,493,133,23,shade*CARD,"bold")
	g.draw_set_transform(Vector2.ZERO)

func show(s,x=447,z=1.074):
	if s.who in ["n","s"]:return
	g.stage.portrait(s.who,s.mood,x,true,z,953)

func room(a,x,y,z):
	g.stage.shore().drawing(a,x,y,z,.436)

func exhibit(n,z=1.,x=.5,y=.5):
	exhibit25("delivered25",n,Rect2(0,0,W,H),z,Vector2(x,y))

func delivery(s,i,t,u):
	var c=g.stage.directing
	if i==0 or i==4:
		# A separate insert of both covered bowls. Allow room for the lower
		# caption rather than stretching the drawing to clear the speaker.
		var zoom=1.84+.066*u if i==0 else 1.51+.044*u
		var x=800.-1600.*zoom*.623
		var y=655.-900.*zoom
		draw_tex("twobowls25",x,y,1600.*zoom,900.*zoom)
		rect(0,655,W,H-655,NAVY)
		gradient(0,596,W,59,fade(NAVY,0.),NAVY)
		return
	if i==6:
		exhibit(2,1.296+.117*u,.612,.44)
		if g.cfg.motion:
			var a=sin(PI*minf(t/.89,1.))
			gradient(615,183,526,418,fade(SUN,.0),fade(SUN,.19*a))
		return
	if i==1:c.draw_cel("twobowls25",.504,.441,1.+.049*u,.435)
	elif i==2:c.draw_cel("twobowls25",.456,.358,1.26+.036*u,.428)
	elif i==3:c.draw_cel("twobowls25",.637,.353,1.466+.042*u,.445)
	else:c.draw_cel("twobowls25",.639,.314,1.85+.054*u,.441)
	if not g.cfg.motion or g.shell.panel!="":return
	if g.stage.acting.blink_at("袁小汀"):
		for area in [Rect2(1021,232,82,56),Rect2(1140,237,93,58)]:
			c.pose_layer("twobowls25speech",area)
	if g.stage.acting.utter("袁小汀"):
		c.pose_layer("twobowls25speech",Rect2(1076,338,80,50))

func slips(i,t):
	exhibit(0)
	for j in 2:
		var x=202.+706.*j
		center("货场管理仓" if not j else "地磅站    /    附页",x,371,506,31,CARD,"bold")
		ln(x+37,395,x+468,395,fade(CARD,.5),1.5)
		center("三号柜    01:20     停机确认",x,450,509,27,CARD)
		center("确认人    袁长顺",x,500,506,26,CARD,"bold")
		if i>=4:
			ln(x+184,598,x+324,598,Color("7f3432"),2.)
	if i>=5:
		var a=smoothstep(.06,.42,t) if i==5 else 1.
		var h=114.*a
		rect(896,619.-h,377,h,Color("ead5b7"))
		if a>.88:center("（另附接收页）",899,582,369,28,CARD,"bold")

func rain(k,u):
	exhibit(k,1.041+.059*u,.53,.503)
	if not g.cfg.motion:return
	# Only the uncovered lane takes rain. Near ribs catch drops along
	# the overhang. Rain never draws over a witness.
	if k==1:
		for n in 50:
			var x=16.+fmod(n*137.,497.)
			var y=fposmod(n*89.+g.time*(342.+n%4*31.),848.)
			ln(x,y,x-6.,y+22.,fade(PAPER,.33),1.6)

func decision(b):
	match b.id:
		"terms":exhibit(2,1.158,.477,.503)
		"care":room("frostdock25",.737,.491,1.327)
		_:room("frostbench25",.186,.491,1.282)
	rect(0,0,W,H,fade(NAVY,.48))
	g.stage.portrait("b","calm",379,true,1.06,946)

func back(s,part,i,t,u):
	if part in [13,14]:rain(1,u)
	elif part>=15:rain(2,u)
	elif part in [11,12]:room("baycourt25",.485,.475,1.216+.061*u)
	elif part==10:
		if i==2:room("frostbench25",.158,.619,2.423+.066*u)
		else:room("frostlane25",.143,.485,1.664+.086*u)
	elif part>=6:room("frostbench25",.475,.499,1.242+.036*u)
	else:room("frostlane25",.413,.448,1.186+.037*u)

func examine(s,b,u,plate):
	for entry in b.spots:
		if s.dialogue!=entry.lines:continue
		var xy=entry.at
		var z=1.53 if entry.id in ["training","tire"] else 2.189
		room(plate,xy[0],xy[1],z+.073*u)
		if entry.id in ["training","tire","shell"]:return true
		if s.who=="j":
			# Ji faces towards frame left. Hold on the evidence even if
			# his usual over-shoulder position would conceal this record.
			if entry.id=="schedule":return true
			room(plate,xy[0]+.084,xy[1],z+.073*u)
			show(s,1260,1.05)
		else:show(s,325 if xy[0]>.5 else 1244,1.045)
		return true
	return false

func rescue(s,b,i,t,u,part):
	if part==1:return examine(s,b,u,"frostdock25")
	if part==5:
		exhibit(3,1.036+.064*u,.523,.54)
		if i==3:
			# Place the carbon copy above the subtitle safe area.
			rect(0,0,W,H,fade(NAVY,.43))
			exhibit25("delivered25",3,Rect2(394,172,810,436),2.603,Vector2(.5,.824))
			center("闻庭川",655,421,293,25,PAPER,"bold")
			txt("收货人",674,459,20,LIT,"bold")
			ln(748,461,904,461,PAPER,1.7)
		else:show(s,391 if s.who=="b" else 684,1.123)
		return true
	var pace=.478
	var z=1.123
	if part==0:
		pace=[.511,.338,.22,.379,.597,.116,.674][i]
		z=[1.,1.466,1.232,1.674,1.327,2.128,1.742][i]
	elif part==3:
		pace=.304 if i in [0,2] else .702
		z=1.406 if i!=3 else 1.892
	room("frostdock25",pace,.5,z+.04*u)
	if part==0 and i==5:return true
	if part==3 and i==0:
		rect(0,0,W,H,NAVY)
		draw_tex("stepdown25",129,19,1342,755)
		gradient(0,707,W,69,fade(NAVY,.0),NAVY)
		return true
	show(s,395 if s.who in ["b","护士","袁长顺","许荫"] else 1177,1.111 if part==2 else 1.052)
	return true

func scene(s,b,i,t,u,part):
	if b.get("intercept25",false):return rescue(s,b,i,t,u,part)
	var c=g.stage.shore().bridge()
	var isleft=s.who in ["b","袁长顺","关珮"]
	match part:
		0,1:
			if i==0 and part==0:room("lobbydawn25",.391-.061*u,.396,1.049+.073*u)
			elif part==1 or i in [6,7]:
				var map_seen=s.flags.get("057.soup",0)==1 if part==1 else i>=6
				c.room(3 if map_seen else 2,1.069+.093*u,.552,.552)
			else:
				room("lobbydawn25",.417,.397,1.177+.038*u)
				if s.who=="x":c.handset(s,"白栩   /   通话中",t)
				else:show(s,429)
		2:
			if i==0:room("frostlane25",.461-.058*u,.433,1.016+.024*u)
			elif i==1:
				room("frostlane25",.399,.369,1.371+.033*u)
				g.stage.portrait("袁长顺","calm",577,true,1.031,974)
			elif i==7:exhibit(3,1.65+.122*u,.667,.638)
			else:
				room("frostlane25",.195 if i in [2,5,6] else .413,.469,1.589+.092*u)
				show(s,637 if s.who=="袁长顺" else 425 if s.who=="b" else 1183,1.117)
		3:return examine(s,b,u,"frostlane25")
		7:return examine(s,b,u,"frostbench25")
		6:
			room("frostbench25",.159 if i==0 else .501,.547,1.969+.034*u if i==0 else 1.401+.022*u)
			show(s,457 if isleft else 1193,1.089)
		11,12:
			if (part==11 and i==0) or (part==12 and i in [4,5,6]):
				slips(i,t)
			else:
				room("baycourt25",.574 if isleft else .382,.474,1.437+.063*u)
				if s.who=="n":g.stage.portrait("袁长顺","eyes",668,false,.997,966)
				else:show(s,423 if isleft else 1167,1.146 if i in [1,5] else 1.06)
		17:delivery(s,i,t,u)
		_:
			back(s,part,i,t,u)
			show(s,426 if isleft else 1201,1.162 if part in [8,13] else 1.067)
	return true

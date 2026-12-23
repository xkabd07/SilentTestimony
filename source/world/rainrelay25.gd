extends "res://ui/ink.gd"
# 061. The first terminal receives reports. The other one is operated
# under supervision and does not grant access merely by being visited.
const BASE=Color("0c203b")
const BLUE=Color("375572")
const FACE=[Rect2(937,296,92,43),Rect2(1071,286,88,45),Rect2(1029,399,76,47)]
const SIZE=Vector2(1860.,846.)

func imprint(xray,shade):
	for k in 3:
		var p=Vector2(733-2*k,426+11*k)
		var ink=fade(PAPER,1. if k<2 else .12+.86*xray)
		g.draw_line(p,p+Vector2(16,-4),shade*ink,1.78,true)
		if k==2:g.draw_line(p+Vector2(16,-4),p+Vector2(12,1),shade*ink,1.4,true)
	# The cut continues one millimetre below the standard string notch.
	poly(PackedVector2Array([Vector2(760,417),Vector2(766,422),Vector2(756,425)]),shade*BLUE)

func screen(id,r,shade):
	g.draw_set_transform(r.position,0.,r.size/SIZE)
	var s=g.s
	var b=g.flow.active()
	var n=int(b.get("shore25",-1))
	var k=int(s.get("line",0))
	var pending=""
	if n in [1,5] and b.get("type","")=="field" and s.get("mode","") in ["talk","bench"]:
		pending=s.get("temp",{}).get("pending","")
	var seen=s.get("ev",{}).keys()
	seen.append(pending)
	var alt=b.get("intercept25",false)
	var t=g.flow.char_time if g.cfg.motion else 3.
	var age=g.stage.scene_age if g.cfg.motion else 2.
	if id=="routelab25":
		imprint(1. if "receipt" in seen or "paper" in seen or n>=2 else .0,shade)
		var title="南岸中继    /    停发回执" if alt else "南岸中继    /    本地接收"
		var value="发信锁未开" if alt else "等候接收"
		var detail="昨晚至今晨" if alt else "待验封"
		if n==0 and not alt and (k>1 or k==1 and t>.42):
			value="03.22   签收"
			detail="03.23   启封" if k>1 or t>1.17 else "核对封签"
		if not alt and (n in [1,2] or n==0 and k>=5):
			title="南岸    /    到件间隔"
			value="40 秒" if n or k>5 or t>=1.42 else "第一份"
			detail="两份旧件" if value=="40 秒" else "深井转件"
			for j in 2:
				var strength=.56 if not j else smoothstep(.85,1.43,t)*.56 if n==0 and k==5 else .56
				var x=1086.+70*j
				rect(x,399,39,75,fade(MINT,strength))
				ln(x,421,x+35,421,fade(LIT,strength),2.)
		if alt and n==0 and k==4:
			value="R71-3"
			detail="未发出"
		if n==4:
			title="候班席    /    领用单"
			value="当班   3 笔"
			detail="领用人自认"
		if n in [1,2]:
			title="东线    /    维护组"
			value="R71-3"
			detail="待核实来源"
			if pending=="probe":
				value="分路电表"
				detail="独立供电记录"
			elif "receipt" in seen or "paper" in seen:detail="外部报告"
			if pending in ["users","cover"]:detail="H-19   /   共享工位"
			if pending in ["docket","claim"]:detail="已停发" if alt else "通告已转出"
		center(title,751,200,353,20,shade*PAPER,"bold")
		ln(772,215,1083,215,shade*LINE,1.6)
		center(value,748,264,361,33,shade*LIT,"heading")
		center(detail,750,308,356,22,shade*SUN,"bold")
		for j in 3:center(str(j+1),1428+j*38,459,34,16,shade*BASE,"mono")
		for j in 8:
			var cx=345.+j*3.6
			ln(cx,426.-sin(age*1.82+j*1.6)*12,cx,450.,fade(shade*LIT,.48),1.31)
	elif id=="routevault25":
		var show_keys="oldpass" in seen or n>=6
		for q in 3:
			var x=1440.+54*q
			if show_keys:disc(x,451,14,shade*MINT)
			center(str(q+1),x-18,457,36,17,shade*BASE,"mono")
			for f in 3:ln(769.-q*10.-f,378.+q*40+f*6,779.-q*10.-f,376.+q*40+f*6,fade(shade*LIT,.872 if f!=2 else .44),1.2)
		center("已核对三枚" if show_keys else "内侧权限柜",1402,297,181,17,shade*LIT,"bold")
		ln(1417,308,1566,308,shade*LINE)
		center("转交  允许" if show_keys else "待试验",1401,338,181,19,shade*MINT,"bold")
		center("签发  禁止" if show_keys else "工位签",1401,373,181,19,shade*(SUN if show_keys else LIT),"bold")
		if pending=="rootdoc":
			rect(955,206,325,63,fade(BASE,.92))
			center("照片签收    /    登记处",965,247,305,20,LIT,"bold")
			var line=378.+85.*smoothstep(.08,1.09,t)
			ln(1060,line,1165,line,MINT,3.2)
	elif id=="rainrail25":
		if n==12:
			gradient(0,0,1860,846,fade(Color("482a52"),.51),fade(BASE,.48))
		# This local lamp only acknowledges return of a shift key.
		if n==3 and k<2 and (not alt or k==0):
			var q=smoothstep(.0,1.2,t)
			ln(300,451,333,451,shade*(MINT if q>.62 and not alt else SUN),4.)
		if n==3 and alt and k==6:
			var q=sin(t*6.) if t<1.95 else .9
			ln(299,451,334,451,fade(MINT,.55+q*.45),4.4)
	if g.cfg.motion:
		var low=261 if id=="routelab25" else 643 if id=="rainrail25" else 228
		var span=382 if id=="routelab25" else 1190 if id=="rainrail25" else 165
		for j in 46:
			var cx=low+fposmod(j*74.9,span)
			if id=="routelab25" and j%2:cx+=917.
			var d=fposmod(age*1.646+j*.316,1.)
			var h=(61.+d*403.) if id=="rainrail25" else 208.+d*169.
			g.draw_line(Vector2(cx,h),Vector2(cx-1,h+5+j%17),fade(shade*PAPER,.331*sin(d*PI)),1.13,true)
	g.draw_set_transform(Vector2.ZERO)

func handback(t,album=false):
	# Hand-drawn action. Hold the initial curl of the fingers and finish
	# with the finger pads bearing down. Never interpolate knuckles.
	var index=0 if t<.42 else 1 if t<.49 else 2 if t<.57 else 3 if t<.68 else 4 if t<.81 else 5
	var dst=Rect2(0,0,1600,900) if album else Rect2(0,-133,1600,900)
	if not album:rect(0,0,W,H,BASE)
	if index in [0,5]:
		var art="returnsign25" if not index else "firstslip25"
		draw_tex(art,dst.position.x,dst.position.y,dst.size.x,dst.size.y)
	else:
		var hm=g.tex("movefile25").get_size()
		var half=Vector2(835,470)
		var x=0 if index in [1,3] else hm.x-half.x
		var y=0 if index in [1,2] else hm.y-half.y
		image_part("movefile25",Rect2(x+1,y+2,833,466),dst)
	if not album:
		gradient(0,705,W,64,fade(BASE,0.),BASE)
		if index==5:
			g.stage.directing.loc=dst
			g.stage.shore().visit().face("firstslip25speech","x",FACE)

func meeting(s,b,i,t,u):
	var c=g.stage.directing
	if i==7:
		if t<1.78:
			handback(t)
		else:
			g.stage.shore().south().room("rainrail25",.161,.528,1.833)
			# The return tray goes dark when the staff member clears the gate.
			var off=smoothstep(1.81,2.11,t)
			var tray=c.at(.169,.53)
			ln(tray.x-24,tray.y,tray.x+22,tray.y,fade(MINT,1.-off),3.8)
		if t>1.59 and t<1.97:rect(0,0,W,H,fade(BASE,1.-absf(t-1.78)/.19))
		return
	if i==4:
		# A detail of the curled hand, after Bai withdraws his own.
		var w=2610.+40.*u
		draw_tex("returnsign25",800.-w*.428,679.-w*.5628,w,w*.5628)
		rect(0,678,W,222,BASE)
		return
	if i==0 or i==1 or i==3:
		var f=g.stage.shore().south()
		f.room("routelab25",.464 if i==0 else .264,.434,1.239+.03*u if i==0 else 1.79+.049*u)
		f.show(s,1126 if s.who=="j" else 452)
		return
	if i==6:
		c.draw_cel("returnsign25",.59,.432,1.344+.013*u,.456)
	else:
		c.draw_cel("firstslip25",.627,.367,(1.331 if i==2 else 1.682)+.024*u,.405)
		g.stage.shore().visit().face("firstslip25speech","x",FACE)
	if g.cfg.motion:
		for k in 23:
			var p=c.at(.03+fposmod(k*.193,.39),fposmod(g.time*.31+k*.713,.529))
			ln(p.x,p.y,p.x-.9,p.y+12.,fade(LIT,.37),1.2)

func ramp(s,b,i,t,u):
	var f=g.stage.shore().south()
	var alt=b.get("intercept25",false)
	if i in [0,9] or (alt and i==6):
		var gate=i==0 or (alt and i==6)
		f.room("rainrail25",.173 if gate else .34,.541 if gate else .42,(1.947 if gate else 1.066)+.056*u)
	elif i==8 and not alt or alt and i==7:
		# His reaction calls back the actual earlier choice, it does not
		# put the soup bucket in his brother's hands at the relay.
		var remembered=s.flags.get("057.soup",0)==1
		g.stage.shore().bridge().room(3 if remembered else 2,1.203+.053*u,.728 if remembered else .255,.447)
		gradient(0,0,W,H,fade(BLUE,.26),fade(BASE,.5))
		rect(122,145,361,56,fade(BASE,.83))
		center("此前    /    淮安里旅社",124,181,356,23,PAPER,"bold")
	elif not alt and i==6:
		f.room("routelab25",.391,.539,2.872+.094*u)
		gradient(0,0,W,H,fade(BLUE,.31),fade(BASE,.37))
		rect(513,166,574,51,fade(BASE,.92))
		center("封套原照       /       R71-3",521,201,558,23,LIT,"bold")
	else:
		var x=s.who=="x"
		f.room("rainrail25",.181 if x else .739,.392,1.462+.027*u)
		f.show(s,1091 if x or s.who=="j" else 492,1.131 if x else 1.069)

func decision(b):
	var alt=b.get("intercept25",false)
	g.stage.shore().drawing("rainrail25" if alt else "routevault25",.358,.442,1.352)
	rect(0,0,W,H,fade(BASE,.37))
	g.stage.portrait("b","focus",414,true,1.04,956)

func scene(s,b,i,t,u,n):
	var f=g.stage.shore().south()
	var alt=b.get("intercept25",false)
	var left=s.who in ["b","值班杨望"]
	if n==1 or n==5:
		for entry in b.spots:
			if s.dialogue!=entry.lines:continue
			var a="routelab25" if n==1 else "routevault25"
			var beside=s.who in ["j","冉亮"] or entry.id=="probe"
			var offset=.0 if s.who=="n" else .084 if beside else -.084
			var xpos=clampf(entry.at[0]+offset,.222,.786)
			var zoom=2.627 if entry.id in ["receipt","paper"] and not i else 1.912
			f.room(a,xpos,.465,zoom+.043*u)
			if entry.id=="probe":
				rect(247,161,679,96,fade(BASE,.94))
				center("制冷机电流     /     首次中断  05:48",251,197,670,23,LIT,"bold")
				for q in 28:
					var x=304+q*20
					ln(x,222 if q<23 else 242,x+20,222 if q<23 else 242,MINT,2.1)
				ln(764,222,764,242,MINT,2.)
				ln(404,201,404,247,SUN,1.64)
				center("01:20",316,249,85,18,PAPER,"mono")
			f.show(s,1260 if beside else 352,1.052)
			return true
		return false
	if n==3:ramp(s,b,i,t,u)
	elif n==4 and not alt:meeting(s,b,i,t,u)
	elif n==4 or n==12:
		f.room("rainrail25",.734 if n==12 else .452,.744 if n==12 and i==3 else .48,(2.512 if n==12 and i==3 else 1.175)+.038*u)
		if n==12 and i==1:g.stage.shore().bridge().handset(s,"纪行舟     /     南岸中继",t)
		else:f.show(s,462 if left else 1147)
	elif n in [0,2]:
		var close=n==0 and (i==1 and not alt or i==5 or alt and i==4)
		var x=.194 if not i and n==0 else .33 if left else .67
		if close:x=.236 if i==1 else .54
		f.room("routelab25",x,.375 if close else .441,(1.586 if close else 1.188 if s.who=="n" else 1.389)+.054*u)
		f.show(s,498 if left else 1114,1.05)
	else:
		var doorway=n==7 and i in [0,1,5]
		f.room("routevault25",.23 if doorway else .388 if left else .639,.454,(1.55 if doorway else 1.276)+.043*u)
		if n==7 and i==5:position_witness(t)
		elif n==9 and s.who=="n" or n==10 and i==0:position_witness(t,true,n==10)
		else:f.show(s,508 if left else 1141,1.099 if s.who=="值班杨望" else 1.06)
	return true

func position_witness(t,north=false,filed=false):
	if north or filed:t=maxf(1.,t)
	var a=smoothstep(.05,.697,t)
	rect(0,0,W,H,fade(BASE,.552))
	var x=309.
	var y=217.
	rect(x,y,982,387,fade(BASE,.937))
	txt("杨望    /    当班位置",x+54,y+65,22,PAPER,"bold")
	var eye=Vector2(x+156,y+202)
	# A physical sightline stops at the partition.
	var left=Vector2(x+437,y+146)
	var right=Vector2(x+754,y+213)
	var edge=eye.lerp(right,.62)
	var cut=Vector2(edge.x,edge.y-43)
	g.draw_line(eye,eye.lerp(left,a),MINT,2.2,true)
	g.draw_line(eye,eye.lerp(edge,a),SUN,2.2,true)
	g.draw_line(cut,cut+Vector2(0,92),PAPER,9.,true)
	if north:
		var p=Vector2(x+720,y+71)
		g.draw_line(p,p+Vector2(121,0),PALE,3.,true)
		center("北窗",p.x,p.y-13,121,17,PAPER)
		var amount=1. if filed else smoothstep(.19,.68,g.flow.char_time) if g.cfg.motion else 1.
		g.draw_line(p+Vector2(34,70),p+Vector2(34+55*amount,70-17*amount),SUN,3.,true)
		if amount>.98:center("路过的人    姓名未记",x+352,y+349,412,19,SUN)
	for p in [eye,left,right]:circle(p.x,p.y,19.,PAPER,2.2)
	if a>.8:disc(left.x,left.y,12,MINT)
	for q in [[eye,"站位"],[left,"领件台"],[right,"内页"]]:
		center(q[1],q[0].x-80,q[0].y+59,160,21,LIT)
	center("隔板",cut.x-58,cut.y+128,116,18,PAPER)

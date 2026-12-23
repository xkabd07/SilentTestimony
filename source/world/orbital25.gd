extends "res://ui/ink.gd"
# One set of station instruments, seen from both the walking lane and
# the witness camera. No inference about a real destination is on a seal.
const NIGHT=Color("0b1930")
const AZURE=Color("86e7ff")
const WARM=Color("ffc16e")
const PORTS=["邦联","外环","槐安"]
const ROWS=["未列入","准予通行","准予通行"]
const SLOTS=["union","outer","republic"]
const XS=[339.,941.,1500.]
const HUES=[AZURE,WARM,MINT]
const LEFT=["b","柯惟真","岳守宁","飞掠值班员","蓝芩","麦芬","卜婵","旧刻工","贺槿","外环法务","邮工解芬","书记见习","护士","司机","搬花工","唐蒲"]
const RIGHT=["j","观测技师","姚璟","库勒","黎少恒","保管学徒","旧舟工","鹿声","档案交接员","秦满","栾亭","夏秋鹭","程雁青","顾镜尘","邬梅","旅客邬梅","司乘陈顾","老妇傅苓","展柜管理员","现场引导","芙蕾·瑟恩","返件值班员","年轻档案工"]

func clock():
	return g.stage.scene_age if g.cfg.motion else 0.

const MAP=preload("res://world/star_positions.gd")
func old_chart(x,y,w,h,lean,c,ink,beacon_on):
	for j in 8:
		var p=MAP.pin(j,x,y,w,h,lean)
		circle(p.x,p.y,7.,fade(c,.47),1.45)
		disc(p.x,p.y,2.96,c)
	if beacon_on:
		var p=MAP.lift(MAP.BEACON,x,y,w,h,lean)
		dia(p.x,p.y,6.4,ink)

func paper_lab(id,shade,moving):
	var s=g.s
	var part=g.flow.active().get("dock25",-1)
	if id=="portatlas25":
		old_chart(157.,421.,164.,142.,0.,AZURE*shade,WARM*shade,true)
		var ink=Color("482d37")*shade
		old_chart(528.,437.,247.,112.,49.,ink,ink,true)
		var p=MAP.lift(MAP.FILE,528.,437.,247.,112.,49.)
		var window=.5-.5*cos(moving*1.6)
		var x0=525.+244.*window
		if part in [0,1,2,3,5]:
			for n in 4:ln(x0,428,x0-59,564,fade(PAPER*shade,.53/(1.+n)),2.1+n*4.)
		if part!=2 or s.line>0:
			rect(p.x-20,p.y-13,63,27,Color("8e3525")*shade)
			center("31",p.x-20,p.y+7,63,18,LIT*shade,"bold")
		rect(908,466,115,95,fade(NIGHT*shade,.88))
		center("XI",911,502,107,23,PALE*shade,"mono")
		ln(925,513,1004,513,LINE*shade)
		center("六－31",911,539,107,19,WARM*shade,"bold")
		for n in 7:ln(1240+n*13,503,1240+n*13,533,fade(ink,.65 if n!=2 else .24),4.)
	else:
		var present=not (part==7 and s.get("temp",{}).get("pending","")=="coord")
		old_chart(173.,388.,282.,195.,0.,AZURE*shade,WARM*shade,present)
		var ink=Color("412437")*shade
		center("拟用地址",644,480,121,19,ink,"bold")
		center("31",643,530,121,31,ink,"mono")
		center("皋兰",845,482,119,25,ink,"heading")
		for j in 4:ln(852,506+j*9,944-j%2*34,506+j*9,fade(ink,.53),2.3)
		if part>=7 or (part==6 and s.line==4):
			var alpha=.61+.26*sin(3.1*moving)
			corner(1475.,400.,44.,116.,fade(SUN*shade,alpha),12.,3.)
			ln(1483.,459.,1507.,459.,fade(SUN*shade,alpha),3.)

func cargo_fx(id,shade,moving):
	var s=g.s
	var part=g.flow.active().get("dock25",-1)
	if id=="ringcargo25":
		# Four independent issue channels, a shared source. The source is
		# exposed when inspected, after the player brings the list into view.
		for j in 4:
			var f=.5+.5*cos(moving*2.3-j*.32)
			if part==4 and s.line==0:f=1.-smoothstep(.0,.68,g.flow.char_time if g.cfg.motion else 1.)
			var x=687.+j*59.
			rect(x-15,455,30,81,fade(NIGHT*shade,1.-f*.52))
			ln(x-9,472+f*49,x+9,472+f*49,fade(LIT*shade,.33+.61*f),2.7)
		if part==2 and s.mode=="talk" and file_at(s,g.flow.active()).get("id","")=="set":
			for j in 4:
				var x=688.+j*59.
				ln(x,528,x,552,MINT*shade,2.2)
			ln(688,552,865,552,MINT*shade,2.)
			circle(776.,552.,9.,WARM*shade,3.)
		var scan=.5+.5*cos(moving*1.51)
		var speed=scan if part!=0 or s.line!=6 else smoothstep(.02,1.72,g.flow.char_time if g.cfg.motion else 1.73)
		var p=Vector2(1172,476)
		g.draw_arc(p,49.,speed*TAU,speed*TAU+1.35,26,AZURE*shade,3.,true)
		return
	if s.chapter=="070":
		txt("短驳    /    三合口",1354,503,31,MINT*shade,"heading")
		var f=smoothstep(.2,1.1,g.flow.char_time if g.cfg.motion and s.line==0 else 2.)
		ln(1356,528,1356+288*f,528,MINT*shade,3.5)
		if f>.95:txt("登船",1660,508,24,PAPER*shade,"bold")
		return
	var ledge=part==5 and s.mode=="talk" and s.line==5
	var t=g.flow.char_time if g.cfg.motion else 4.
	if ledge:
		# Use the same clockwise turn and driver-relative water side as
		# the playable reconstruction. Screen y increases downwards.
		g.cases.berth.path_line(Vector2(1519,463),Vector2.RIGHT,1,-1,ROUTE_INK*shade,t,true)
		txt("出舱",1355,471,20,PAPER*shade,"bold")
		if t>1.33:txt("补水口",1572,517,20,AZURE*shade,"bold")
		return
	var p=Vector2(1528,505)
	for r in [29.,46.,68.]:g.draw_arc(p,r,0.,TAU,45,fade(AZURE*shade,.26),1.4,true)
	for j in 6:
		var out=Vector2.RIGHT.rotated(j*TAU/6.-PI*.5)
		var a=p+out*40.
		var c=p+out*63.
		var b=a+(-out).rotated(g.cases.berth.DOCKS[j][0]*PI*.5)*20.
		var col=WARM*shade if part>=7 and j==4 else AZURE*shade
		ln(c.x,c.y,a.x,a.y,col,2.)
		ln(a.x,a.y,b.x,b.y,col,2.)
		disc(c.x,c.y,4.,col)
		var f=c.lerp(a,.5-.5*cos(1.81*moving+j))
		disc(f.x,f.y,3.,PAPER*shade)
	center("北辰",1313,515,124,24,PAPER*shade,"heading")
	center("05" if part>=7 else "06:42",1610,515,138,23,WARM*shade,"mono")

const ROUTE_INK=Color("72ebd1")
func fold_glass(shade,moving):
	# Deliver only what is on the OUTSIDE of a letter. The same three
	# fibres and stamp are drawn from the same origin in the enlarger.
	trace_fork(345,487,1.,shade)
	var brown=Color("79382d")*shade
	ln(254,411,402,411,brown,1.3)
	center("36 乙",266,400,139,19,brown,"bold")
	center("出站前  •  留照",260,544,144,14,brown,"bold")
	center("36 乙",1464,506,150,29,brown,"bold")
	for j in 3:ln(1079,469+6*j,1098,466+6*j,(Color("ffecc9") if j!=2 else Color("663333"))*shade,2.8)
	var focus=file_at(g.s,g.flow.active()) if g.s.mode=="talk" else {}
	var selected=focus.get("id","")=="v6stitch"
	if selected:
		corner(1069,448,49,44,AZURE*shade,10.,2.5)
		var y=452.+35.*(.5+.5*sin(moving*2.2))
		ln(1070,y,1116,y,fade(LIT*shade,.77),1.8)

func trace_fork(x,y,r,shade):
	for j in 3:
		var point=Vector2(x+[-11.,4.,20.][j]*r,y+[-16.,-11.,-15.][j]*r)
		ln(x,y,point.x,point.y,Color("673129")*shade,3.3*r)
		ln(x,y,point.x,point.y,Color("fff0b5")*shade,1.52*r)

func transit_mail(shade,t):
	var s=g.s
	var k=int(g.flow.active().get("dock25",-1))
	var graph=g.routes.threads["6"].nodes.a00.beats[2]
	var info=[Vector2(699,432),Vector2(803,379),Vector2(803,487),Vector2(918,379),Vector2(918,487),Vector2(1038,432),Vector2(1150,432)]
	var path=[0,2,4,5,6] if k>=2 else []
	for entry in graph.edges:
		var p=info[int(entry[0])]
		var q=info[int(entry[1])]
		g.draw_line(p,q,fade(AZURE*shade,.53),2.1,true)
	if path:
		var f=smoothstep(.1,1.45,t) if k==2 and s.line==0 else 1.
		for i in 4:
			var p=info[path[i]]
			var q=info[path[i+1]]
			if f*4.<=i:break
			g.draw_line(p,p.lerp(q,minf(1.,4.*f-i)),MINT*shade,4.,true)
	for j in 7:
		var p=info[j]
		disc(p.x,p.y,7.,NIGHT*shade)
		disc(p.x,p.y,5.,(MINT if j in path else AZURE)*shade)
		center(str(graph.nodes[j]),p.x-40,p.y+29,80,17,LIT*shade,"bold")
	# The deadline concerns transfer of the case, not receipt by any addressee.
	for j in 2:
		var y=480+j*42
		rect(228,y-26,143,35,fade(NIGHT,.91))
		center((["推车   12 分","双签     2 分"] if k<3 else ["到达转投口","外封交接完成"])[j],229,y,141,18,PAPER*shade,"bold")
	center("↑",1548,522,79,32,Color("692f1c")*shade,"bold")

func mail_fx(id,shade,moving):
	var s=g.s
	var b=g.flow.active()
	var age=g.flow.char_time if g.cfg.motion else 3.
	var branch=b.get("mail25","")
	var k=int(b.get("dock25",-1))
	if id=="stitchroom20":
		fold_glass(shade,moving)
		return
	if branch=="a00" and id=="portmail25":
		transit_mail(shade,age)
		return
	if id=="portfront25":
		var ink=Color("572a30")*shade
		var names=k!=0 or s.line==6
		for j in 2:
			var x=726.+j*129.
			center("36",x-39.,418,78,23,ink,"mono")
			if names:
				rect(x-40,443,80,39,fade(NIGHT,.83))
				center(["三合口","北辰"][j],x-40,470,80,19,PAPER*shade,"bold")
		center("36",403,512,67,19,ink,"mono")
		center(("已更正" if k==3 else "一律退回") if branch=="a10" else "退件保管",1493,440,182,23,PALE*shade,"heading")
		ln(1512,454,1649,454,fade(AZURE*shade,.64))
		center(("按号领取" if k==3 else "待核对原件") if branch=="a10" else "争议件留存",1493,482,182,18,MINT*shade)
		var y=412.+93.*(.5+.5*sin(moving*1.44))
		ln(1148,y,1314,y-36,fade(LIT*shade,.54),2.4)
		return
	if id=="portbook25":
		# Keep the permission seal closed on read-only requests.
		disc(390.,562.,16.,NIGHT*shade)
		circle(390,562,11.,MINT*shade,1.6)
		dia(390,562,3.8,MINT*shade)
		var mail_log=branch=="a11"
		var viewable=not mail_log and (s.mode!="talk" or k>0 or s.line>=4)
		if viewable:
			rect(816,449,225,32,Color("ffdfaa")*shade)
			center("36   /   待领通知",817,472,223,18,Color("79382d")*shade,"bold")
		if mail_log or b.get("type","")=="field":
			rect(1407,428,85,61,fade(NIGHT*shade,.94))
			center("乙" if mail_log else "私下",1407,453,85,20,MINT*shade,"heading")
			center("待答复" if mail_log else "通知",1407,479,85,18,PAPER*shade)
		for j in 3:
			var x=795.+j*28.
			disc(x,590,6.,NIGHT*shade)
			if k!=0 or s.line==5 and age>.17*j:disc(x,590,4.,MINT*shade)
		return
	# The gate trace and delayed replay are taken from the actual trial.
	# The four blank seconds are local lead-in, not the flight time of a signal.
	var trial=g.routes.threads["6"].nodes.a0.beats[2]
	var samples=trial.shape
	var n=samples.size()
	var margin=absi(int(trial.offset))
	var phase=fposmod(moving*.205,.999)
	for j in 2:
		var color=(AZURE if j==0 else WARM)*shade
		var base=421.+89.*j
		txt(["闸口原片","远站回放"][j],679,base-13,20,color,"bold")
		var start=800.
		var pts=PackedVector2Array()
		if j==1:pts.append(Vector2(start,base))
		for i in n:
			pts.append(Vector2(start+(i+margin*j)*15.,base-5.2*samples[i]))
		g.draw_polyline(pts,color,2.6,true)
		ln(start,base,1157.,base,fade(color,.52),1.4)
	var x=800.+phase*(n+margin-1)*15.
	ln(x,369,x,522,fade(PAPER*shade,.83),1.7)
	center("36",1548.,512.,86.,26,Color("633830")*shade,"mono")
	var delta=phase*99.+441.
	ln(230.,delta,366.,delta,fade(PAPER*shade,.86),2.3)
	for j in 3:disc(253.+47.*j,485.-[0,15,-4][j],4.,PAPER*shade)

func old_man(raised,t,album=false):
	var id="oldanswer25" if raised else "oldreader25"
	var tex=g.tex(id)
	if not tex:return
	var u=smoothstep(.0,3.2,t)
	var zoom=1.+.033*u if raised else (1. if album else 1.16-.046*u)
	var bias=Vector2(.61,.27) if raised else Vector2(.51,.98)
	var wh=tex.get_size()
	var scale=maxf(W/wh.x,H/wh.y)*zoom
	var start=(Vector2(W,H)-wh*scale)*bias
	draw_tex(id,start.x,start.y,wh.x*scale,wh.y*scale)
	if raised:g.stage.acting.in_shot(id,zoom,bias,t,album)

func inn_fx(id,shade,moving):
	var s=g.s
	var b=g.flow.active()
	var k=int(b.get("dock25",-1))
	var i=int(s.line)
	var live=g.flow.char_time if g.cfg.motion else 3.
	if id=="portrelay25":
		center("出站  /  31-B",253,484,284,25,WARM*shade,"bold")
		ln(270,502,517,502,fade(AZURE*shade,.4))
		center("09:00",252,553,285,36,PAPER*shade,"mono")
		center("31",900,450,57,25,PAPER*shade,"mono")
		center("A",900,493,57,29,MINT*shade,"mono")
		txt("回放  /  09:20",1304,437,21,AZURE*shade,"bold")
		for j in 2:
			var y=498+j*59
			ln(1304,y-34,1606,y-34,fade(AZURE,.39))
			txt(["08:52","09:07"][j],1304,y,24,PAPER*shade,"mono")
			txt(["实收","誊录"][j],1407,y,24,MINT*shade,"bold")
			txt("0472",1526,y,24,WARM*shade,"mono")
		var x=1286.+340.*fposmod(moving*.33,1.)
		ln(x,462,x,573,fade(AZURE*shade,.37),1.7)
		return
	var brown=Color("57322e")*shade
	var reading=k!=0 or i==4
	if reading:
		for j in 2:
			var x=421.+j*11.
			ln(x,317,x+1.,333,brown,3.2)
		center("C • 16",524,397,70,17,brown,"bold")
		if k==0 and i==4 or k==1 and s.mode=="talk":
			var v=smoothstep(.0,1.38,live)
			if v<1.:
				var y=237.+176.*v
				ln(389.,y,594.,y,fade(AZURE,.73),2.7)
				gradient(389,y-26,205.,26.,fade(AZURE,0.),fade(AZURE,.53))
	for j in 2:
		var y=427+j*39
		var w=[85.,105.][j]
		txt(["07","08"][j],954,y,18,brown,"mono")
		ln(996.+30.*j,y-6,996+w,y-6,brown,6.)
		ln(1026.,y-12,1026,y+1,brown,1.1)
		ln(1081.,y-12,1081,y+1,brown,1.1)
		var x=1440.+117.*fposmod(moving*.34+j*.52,1.)
		ln(x,364+j*104,x,402+j*104,fade(LIT,.48),1.5)

func cup_detail(t):
	# Three drawn keys. After release, water beads fall from the lower
	# edge of the angled socket before the automatic shutoff.
	var let_go=t>=.57
	var plate="inncup25" if let_go else "innreach25" if t<.475 else "innloose25"
	var wh=g.tex(plate).get_size()
	var r=maxf(W/wh.x,H/wh.y)
	var p=(Vector2(W,H)-wh*r)*.5
	draw_tex(plate,p.x,p.y,wh.x*r,wh.y*r)
	if not let_go:return
	var ms=clampf(t-.59,0.,1.66)
	g.draw_set_transform(p,0.,Vector2.ONE*r)
	for j in 8:
		var v=ms-j*.084
		if v<0.:continue
		var age=minf(.39,v)
		var stop=Vector2(413.-87.*age,488.+1430.*age*age)
		if v<.39:
			var old=maxf(.0,age-.026)
			var start=Vector2(413.-87.*old,488.+1430.*old*old)
			g.draw_line(start,stop,Color("4479a8"),7.,true)
			g.draw_line(start,stop,Color("c0eeff"),4.6,true)
			disc(stop.x,stop.y,3.,LIT)
		elif v<.61:
			for sign_ in [-1.,1.]:
				var impact=v-.39
				disc(stop.x+sign_*112.*impact,stop.y-248.*impact+1189.*impact*impact,3.,AZURE)
	if ms>.29:
		var length=57.*smoothstep(.29,1.26,ms)
		ln(377.-length,707.,377.+length,707.,fade(AZURE,.61),3.1)
		ln(396.-length*.61,711.,412.+length*.74,711.,fade(LIT,.71),2.)
	g.draw_set_transform(Vector2.ZERO)

func petition_scene(s,b,room,k,i,t,u):
	var n=int(b.petition25)
	if s.who=="鹿声":return false
	if n==2 and k==3 and i==0:
		cup_detail(t)
		return true
	if k==1:return witness(s,b,room,u)
	if s.who=="n":
		if n==0:
			if k==0 and i==0:view(room,.367,.403,1.149+.09*u)
			elif k==0:view(room,.342,.48,1.9+.166*u)
			else:view(room,.817,.455,1.73+.072*u)
		elif n==1:view(room,.744 if k==0 else .504,.539 if k==0 else .394,1.623+.074*u if k==0 else 1.051+.072*u)
		elif k==0 and i==0:view(room,.373,.365,1.045+.119*u)
		else:view(room,.262,.378 if k==0 else .589,2.29+.141*u if k==0 else 1.856+.12*u)
		return true
	var left=s.who in LEFT
	var x=.342 if left else .681
	if n==2 and not left:x=.316
	view(room,x,.481,1.369+.05*u)
	player(s,473 if left else 1191,1.115 if k==0 else 1.066)
	return true

func court_fx(id,shade,moving):
	var s=g.s
	var b=g.flow.active()
	var t=g.flow.char_time if g.cfg.motion else 3.
	var k=int(b.get("dock25",-1))
	var i=int(s.line)
	var petition=b.has("petition25")
	if id=="portfull25":
		var show_source=k>3 or (k==3 and s.get("temp",{}).get("pending","")=="file")
		var ruling=k>=9
		center("口岸签发" if not ruling else "公示附件",171,452,174,22,WARM*shade,"heading")
		for j in 3:
			var y=491.+j*44.
			txt(PORTS[j],183,y,19,PAPER*shade,"bold")
			var note=["就医","七组","七组"][j] if show_source else "收件"
			if ruling:note=["就医","承认","承认"][j]
			txt(note,279,y,18,HUES[j]*shade)
			ln(184,y+10,328,y+10,fade(AZURE*shade,.28))
		if ruling:
			txt("外环   /   照护许可",1343,503,21,WARM*shade,"bold")
			ln(1344,517,1712,517,fade(AZURE*shade,.53))
			txt("私人学籍",1343,554,21,PAPER*shade)
			var mask=1. if k>9 else smoothstep(.35,1.13,t) if i==5 else 0.
			# No resident name, even one frame before the privacy mask closes.
			for j in 4:
				for m in 3:
					var x=1476.+j*60.
					var y=539.+m*8.
					ln(x,y,x+37.-m*6.,y,fade(PAPER*shade,.56),2.5)
			if mask>0.:rect(1464,529,229.*mask,33.,MINT*shade)
			if mask>.95:txt("已遮盖",1571,589,19,MINT*shade)
		else:
			txt("第七组",1337,540,21,WARM*shade,"bold")
			for j in 3:
				var y=486.+47.*j
				ln(1432,533,1469,y,fade(AZURE*shade,.67),1.9)
				ln(1469,y,1598,y,fade(AZURE*shade,.67),1.9)
				disc(1469.+129.*fposmod(moving*.33+j*.28,1.),y,4.,HUES[j]*shade)
				txt(PORTS[j],1622,y+7,20,HUES[j]*shade,"bold")
		for j in 4:
			var step=fposmod(moving*.32+j*.64,1.)
			circle(662.+j*25.+5.*sin(j+step*6.),582.-55.*step,2.5+j*.7,fade(PAPER,.54*sin(step*PI)),1.45)
		return
	var open_file=k>=6 or k==5 and i==6
	if petition or k==7 and s.mode=="talk" or k>7:open_file=false
	var show_11=k==5 and i==0 or k==7 and s.mode=="talk" or petition
	if show_11:
		rect(602,353,73,51,fade(NIGHT*shade,.95))
		center("11",602,387,73,24,PAPER*shade,"mono")
	if open_file:
		var f=smoothstep(.07,.55,t) if k==5 else 1.
		ln(721,481,721,432,fade(AZURE,.51*f),2.)
		var y=331.+62.*(1.-f)
		rect(572,y,213,108,fade(NIGHT*shade,.97*f))
		corner(572,y,213,108,fade(MINT*shade,f),16.,1.9)
		center("银行回件",572,y+43,213,21,fade(MINT*shade,f),"heading")
		for j in 4:
			ln(597,y+61+j*8.,748-j%3*29.,y+61+j*8.,fade(PAPER*shade,f*.63),2.6)
	var ink=Color("693b42")*shade
	for j in 7:
		var a=889.+j%2*19.-j*1.8
		var y=378.+j*15.
		ln(a,y,a+48.+j%3*9.,y,fade(ink,.51),2.6)
		ln(1056,y,1126.-j%3*11.,y,fade(ink,.51),2.6)
	var title="第十一席" if petition or k==5 and i<6 else "个人申请"
	center(title,1395,300,228,29,WARM*shade,"heading")
	ln(1404,328,1610,328,fade(AZURE*shade,.56))
	var terms=["本人更正","单独申诉","就诊资格   有效"]
	if petition:terms=["未到席","意见未填","无异议" if k<3 else "未参与"]
	elif k==5 and i<6:terms=["保留座位","等候书面意见",""]
	for j in 3:
		var tint=PAPER if j!=2 else WARM if petition and k<3 else MINT
		if k==5 and i==6 and t<.47+j*.22:continue
		center(terms[j],1390,388+j*70,238,22,tint*shade,"bold")

func hearing(s,b,room,k,i,t,u):
	if k in [3,6]:return witness(s,b,room,u)
	if k==0 and i==6 or k==5 and i==2:
		old_man(k==5,t)
		return true
	if s.who=="n":
		if k==0 and i==0:view("porthaven25",.68,.428,1.08+.109*u)
		elif k==0:view("portfull25",.506,.255,1.31-.21*u)
		elif k==5:
			if i<2:view(room,.257,.469,1.48+.056*u if i==0 else 1.958+.049*u)
			else:view(room,.57,.425,1.07+.066*u)
		elif k==7:view(room,.328,.452,1.91+.059*u)
		elif k==12 and i==3:
			view("portpetition25",.543,.532,2.155+.093*u)
		elif k==9 or k==12:
			view(room,.157 if i==0 else .822,.61,1.93+.063*u if i==0 else 2.24+.071*u)
		elif k>=13:
			view(room,.334 if i==0 else .66,.443,1.246+.04*u)
			if k==15 and i==5 and not g.text_hidden:
				var alpha=smoothstep(.0,.21,t)
				rect(416,276,766,197,fade(NIGHT,alpha*.975))
				txt("更正回执    /    听证厅书记席",463,329,23,fade(MINT,alpha),"bold")
				ln(464,351,1133,351,fade(AZURE,alpha*.38))
				txt("受理期限",463,416,28,fade(PAPER,alpha))
				txt("永久有效",861,417,36,fade(WARM,alpha),"heading")
				ln(856,436,856+155*smoothstep(.23,1.16,t),436,fade(WARM,alpha),2.2)
		else:view(room,.525,.479,1.23+.04*u)
		return true
	var left=s.who in LEFT
	var far_away=k==5 and i in [3,4] or k==9 and i==2
	view(room,.344 if left else .678,.365 if k==0 else .498,(1.163 if far_away else 1.467)+.049*u)
	player(s,524 if left else 1100,1.131 if far_away else 1.057)
	return true

func post_scene(s,b,room,k,i,t,u):
	var node=b.mail25
	if k==1:return witness(s,b,room,u)
	if s.who=="n":
		if node=="a00":
			if k==2:view(room,.496,.479,2.165+.139*u)
			elif k==3:view(room,.81,.548,1.824+.089*u)
			else:view(room,.21 if i==0 else .622,.548,1.578+.164*u)
		elif node=="a01":
			if k==3:view(room,.266 if i==0 else .82,.53,1.61+.063*u)
			else:view(room,.516 if i==0 else .179,.526,1.177+.098*u if i==0 else 2.229+.061*u)
		elif node=="a10":view(room,.2 if i==0 else .848,.514,1.252+.054*u if i==0 else 1.89+.041*u)
		elif node=="a":
			view(room,.409 if i!=2 else .229,.425 if i==0 else .567,(1.15 if i==0 else 1.997)+.051*u)
		elif node=="a0":view(room,.812 if i==0 else .498,.534,1.675+.081*u if i==0 else 2.068+.043*u)
		elif k==0 and i==0:view(room,.712,.356,1.147+.069*u)
		elif k==4:view(room,.839,.174,1.466+.038*u)
		else:view(room,.452,.635,1.898+.087*u)
		return true
	var l=s.who in LEFT
	view(room,.366 if l else .634,.478,(1.457 if k==0 else 1.186)+.043*u)
	player(s,494 if l else 1111,1.096 if k==2 else 1.057)
	return true

func vault_fx(id,shade,age):
	var s=g.s
	var part=int(g.flow.active().get("dock25",-1))
	var t=g.flow.char_time if g.cfg.motion else 4.
	if id=="ringfolio25":
		# This is the fourth edition sky, without the later administrative
		# overlay. Only its plate is masked, retaining the glass and mount.
		rect(700,516,86,69,Color("30214e")*shade)
		for j in 8:
			var p=MAP.pin(j,703.,521.,79.,56.)
			disc(p.x,p.y,3.5,fade(WARM*shade,.37))
			disc(p.x,p.y,1.46,PAPER*shade)
		var rail=918.+151.*(.5+.5*sin(.87*age))
		ln(rail,321,rail-8.,354,fade(AZURE*shade,.62),2.)
		var scanning=part==3 or (part==1 and s.mode=="talk" and file_at(s,g.flow.active()).get("id","")=="native")
		var faded=Color("70412c")*shade
		for j in 8:
			for start in [222.,334.]:
				var a=start-j*2.
				ln(a,503.+8.*j,a+11+(j%3)*4.,503.+8.*j,fade(faded,.63),1.5)
				ln(a+27.,503.+8.*j,a+43+(j%2)*6.,503.+8.*j,fade(faded,.55),1.2)
		if scanning:
			var y=488.+79.*smoothstep(.05,1.49,t)
			for j in 4:ln(175,y+j,408,y+j,fade(PAPER,.83/(1.+j)),1.8)
		# Playback remains disabled in the absence of a signed release.
		disc(1146,535,41.,fade(NIGHT*shade,.96))
		center("停播",1104,542,84,22,WARM*shade,"bold")
		for j in 2:
			var p=Vector2(1477.+66*j,547)
			ln(p.x-13,p.y,p.x+13,p.y,WARM*shade,2.)
			ln(p.x,p.y-14,p.x,p.y+15,WARM*shade,2.)
		return
	# Two separate permissions remain visible; approval for a single
	# excerpt never opens the patient's whole archival cylinder.
	var p=Vector2(936,432)
	var ongoing=part==4 and s.line==0
	var ready=not ongoing or t>.9
	for j in 2:
		var ink=MINT if j==0 else WARM
		var v=smoothstep(.03+.31*j,.69+.31*j,t) if ongoing else 1.
		var a=-PI*.5+PI*j
		g.draw_arc(p,139.,a,a+PI*v,65,ink*shade,4.,true)
		center(["工务  可查","病历  限阅"][j] if ready else ["工务","病历"][j],855,419.+42.*j,162,22,Color("482735")*shade,"bold")
	ln(865,430,1006,430,Color("693c3d")*shade,2.2)
	for j in 3:
		var x=[345.,383.,419.][j]
		var y=[453.,399.,427.][j]+(.5+.5*sin(age*1.45+j))*42.
		ln(x-8.,y,x+8.,y,LIT*shade,3.)
	var before=part<8 or (part==8 and s.line<5)
	var after=part==10 and s.mode=="talk"
	if before or part==8 or after:
		# Borrow the adjoining empty tube, with its reflections and light
		# spill. The capsule slides under the rim instead of fading in.
		var phase=0. if before else (1.-smoothstep(.31,1.33,t) if after and s.line==0 else (0. if after else smoothstep(.08,1.13,t)))
		var unit=g.tex(id).get_size()/Vector2(1860,846)
		if phase<1.:
			image_part(id,Rect2(Vector2(1414,343)*unit,Vector2(60,163)*unit),Rect2(1504,343,60,163),shade)
			var dy=185.*(1.-phase)
			var high=366.-dy
			var cut=maxf(0.,322.-high)
			if cut<140.:
				image_part(id,Rect2(Vector2(1506,366+cut)*unit,Vector2(56,140.-cut)*unit),Rect2(1506,high+cut,56,140.-cut),shade)
	else:
		var y=384.+103.*(.5+.5*sin(age*1.34))
		ln(1502,y,1566,y,fade(LIT*shade,.7),2.3)

# Interview subjects cannot see the comparison material before their
# interviews are sealed. Keep it covered on skip, reload and low motion.
func lesson_cover(shade):
	var frame=Color("182e55")*shade
	var trim=Color("aabfdd")*shade
	poly([Vector2(537,414),Vector2(839,414),Vector2(863,563),Vector2(513,563)],frame)
	poly([Vector2(539,416),Vector2(836,416),Vector2(857,558),Vector2(519,558)],trim)
	poly([Vector2(546,421),Vector2(830,421),Vector2(849,552),Vector2(526,552)],Color("325279")*shade)
	poly([Vector2(546,421),Vector2(689,421),Vector2(596,552),Vector2(526,552)],Color("41648c")*shade)
	ln(540,416,838,416,PAPER*shade,2.1)
	ln(542,526,836,526,trim,1.6)
	ln(537,541,841,541,frame,3.1)
	for j in 3:
		ln(558+j*11,439,563+j*11,432,trim,2.)
	rect(595,460,187,45,frame)
	ln(596,504,779,504,trim,1.2)
	disc(611,482,4.,WARM*shade)
	center("访谈中　遮光",624,488,145,18,PAPER*shade,"bold")

func station_fx(id,shade,moving):
	var s=g.s
	var k=int(g.flow.active().get("dock25",-1))
	var i=int(s.line)
	var t=g.flow.char_time if g.cfg.motion and s.mode=="talk" else 4.
	if id=="portindex25":
		var off=smoothstep(.37,.98,t) if k==0 and i==0 else 1.
		var clocked=k>=2
		var east=MINT*shade
		# The local guide loses just one destination. The remote light
		# belongs to an earlier transmission, shown on its own clock.
		for n in 5:
			var p=Vector2(837+n*49,478-n%2*37)
			disc(p.x,p.y,4.,PAPER*shade)
			if n<4:ln(p.x,p.y,p.x+49,478-(n+1)%2*37,fade(AZURE*shade,.72),2.)
		txt("东口收件" if clocked else "三合口",817,415,19,AZURE*shade,"bold")
		txt("16:06" if clocked else "16:00",961,415,22,PAPER*shade,"mono")
		if off<1.:
			ln(1033,478,1084,451,fade(WARM,1.-off),2.8)
			disc(1084,451,6.,fade(WARM,1.-off))
			txt("皋兰",1062,492,18,fade(WARM,1.-off))
		if off>0.:
			corner(1060,431,48,61,fade(PAPER*shade,.75*off),8.,1.8)
			if off<1.:rect(1061,431+58*off,46,3,fade(LIT,.93))
		ln(1128,393,1128,502,fade(PALE*shade,.65),1.)
		txt("东外环",1148,417,19,PALE*shade,"bold")
		if not clocked:disc(1346,453,9.,Color("33435c")*shade)
		if clocked:
			disc(1271,410,7.,east)
			circle(1271,410,10.+fposmod(moving*8.,7.),fade(east,.47),1.3)
			txt("采样  15:54",1146,456,20,east,"bold")
			txt("回执   待收",1146,494,20,WARM*shade)
		else:txt("回件途中",1147,472,21,WARM*shade)
		# Turn off the local memory cue, not the original passenger archive.
		if off>0.:
			rect(610,447,63,49,fade(NIGHT,.92*off))
			center("停用",607,478,70,17,fade(PAPER*shade,off),"bold")
	elif id=="portdelivery25":
		var cleared=k>=8
		center("东区",863,386,140,20,PAPER*shade,"bold")
		center("09" if cleared else "↑  4F",864,432,139,34,MINT*shade,"mono")
		center("导航",1542,345,239,23,PAPER*shade,"bold")
		for n in 4:
			var x=1576.+55*n
			var y=396.+16*(n%2)
			disc(x,y,4.5,AZURE*shade)
			if n!=1 and n<3:ln(x,y,x+55,396.+16*((n+1)%2),AZURE*shade,2.2)
		ln(1651,396,1669,414,WARM*shade,3.)
		ln(1651,414,1669,396,WARM*shade,3.)
		center("已报修" if cleared else "找不到地址",1540,466,241,21,WARM*shade,"bold")
		if k==6 and i==5 or k==7 and s.get("temp",{}).get("pending","")=="drug":
			var f=smoothstep(.05,.8,t)
			var x=407.+248.*f
			ln(x,482,x,565,fade(MINT,.7),2.)
			rect(405,384,240,52,fade(NIGHT,.92))
			center("出库   ··· 314" if f>.62 else "核验出库签",405,418,240,20,MINT*shade,"bold")
	else:
		# Later visit. Blank appointment slots must stay blank: listening
		# to family mail is not permission for another clinical interview.
		center("下次回访",1285,466,228,22,MINT*shade,"bold")
		ln(1324,480,1472,480,LINE*shade)
		center("未预约",1285,533,228,25,WARM*shade,"heading")
		rect(728,546,48,9,Color("804138")*shade)
		# A recessed tile on the recorder shows the owner's play latch.
		rect(694,486,116,32,fade(NIGHT,.91))
		center("手动播放",694,508,116,16,PAPER*shade,"bold")

func delivery(s,b,room,k,i,t,u):
	if k in [2,7,10]:return witness(s,b,room,u)
	if s.who=="n":
		if k==0:
			if i==0:view(room,.563,.49,1.763+.447*smoothstep(.0,1.64,t))
			elif i==1:view(room,.121,.52,1.532+.129*u)
			else:view(room,.801,.588,2.236+.066*u)
		elif k==1:view(room,.256,.544,1.821+.072*u)
		elif k==6:
			if i==0:view(room,.467,.46,1.076+.113*u)
			else:view(room,.286,.542,2.233+.09*u)
		elif k==8:
			view(room,.502,.442,1.811+.067*u)
			if i==0:
				rect(877,228,494,291,fade(NIGHT,.962))
				corner(885,237,476,274,LINE,14.,1.6)
				txt("床旁验收　/　东区",917,293,24,AZURE,"bold")
				for n in 3:
					var done=t>.19+.43*n
					var c=MINT if done else PALE
					circle(924,343+55*n,6.,c,2.)
					if done:disc(924,343+55*n,3.,c)
					txt(["完整病历号","本次用药码","领用人签收"][n],951,351+55*n,21,PAPER)
					right((["一致","一致","已签收"][n] if done else "核对中"),1135,351+55*n,173,22,c,"bold")
		elif k>=9:
			if k==9 and i==0:view(room,.367,.502,1.332+.134*u)
			elif k==13 and i==3:view(room,.866,.371,1.644+.079*u)
			else:view(room,.559,.564,1.993+.138*u)
		else:view(room,.466,.389,1.19+.046*u)
		return true
	var l=s.who in LEFT
	if k==0 or k==3 or k==5:
		view(room,.433 if l else .709,.487,1.418+.043*u)
	elif k==6 or k==8:
		view(room,.234 if l else .618,.493,1.256+.037*u)
	else:view(room,.358 if l else .635,.477,1.38+.055*u)
	player(s,535 if l else 1081,1.096 if i in [2,4] else 1.034)
	return true

func medical_fx(id,shade,moving):
	var s=g.s
	var b=g.flow.active()
	var k=int(b.get("dock25",-1))
	var i=int(s.line)
	var t=g.flow.char_time if g.cfg.motion else 4.
	var brown=Color("613b36")*shade
	if id=="portinterview25":
		if k==0 or k==1:
			var chan=0 if i<5 else 1 if i<7 else 2
			lesson_cover(shade)
			# Only Qin's own re-take goes to file.
			if i>=7:chan=-1
			if k==1:chan=2 if t<.81 else -1
			for j in 3:
				var x=345+j*47
				if j!=chan:
					rect(x-4,469,10,37,Color("34495f")*shade)
					ln(x-2,472,x-2,502,Color("576b86")*shade,1.8)
					continue
				var power=.5+.5*cos(4.5*moving)
				circle(x,450,16.+3.*power,fade(HUES[j]*shade,.77),1.7)
		var signs=k>2 or k==2 and ("uid" in s.get("ev",{}) or s.temp.get("pending","")=="uid")
		if signs:
			for j in 2:
				for q in 11:
					var x=965.+q*4.4
					ln(x,474+j*63,x,472+j*63+6.*sin(q*3.3),brown,2.6)
			if k==3 and s.who=="贺槿":
				var advance=smoothstep(.15,1.15,t)
				var y=477+63*advance
				ln(937,y,1035,y,fade(MINT,.8),2.3)
		for j in 2:center(["32°","41°"][j],1472+j*81,520,41,18,brown,"bold")
		return
	if id=="portcare25":
		center("儿科复诊",1285,464,228,21,MINT*shade,"heading")
		for j in 3:
			var x=1328.+j*69.
			circle(x,494,16.,fade(AZURE*shade,.8),1.7)
			center(str(j+1),x-24,501,48,17,PAPER*shade,"mono")
		var on=k!=5 or i==0 and t<.8
		if on:
			var x=697.+112.*fposmod(moving*.39,1.)
			ln(x,491,x,518,LIT*shade,2.)
		else:rect(728,546,48,9,Color("804138")*shade)
		if k==5 and i==4:
			for j in 2:
				var f=clampf((t-.25*j)/.38,0.,1.)
				if f>0. and f<1.:circle(1766,348,24.+39.*f,fade(AZURE*shade,1.-f),2.5)
		return
	center("安置站  /  补助",1215,474,223,20,AZURE*shade,"heading")
	ln(1237,484,1422,484,fade(AZURE,.58))
	center("基本保障  ·  交通",1213,523,228,19,PAPER*shade)
	for j in 2:
		var x=850.+j*85.
		var y=486.+j*22.
		center(["报名","补登"][j],x,y+20,97,18,PAPER*shade,"bold")
		for q in 3:
			ln(x+12,y+31+q*6,x+78.-q%2*23.,y+31+q*6,fade(PALE*shade,.69),2.)
		var v=465.+91.*(.5-.5*cos(moving*2.2-j*.32))
		ln(x-9,v,x+58,v,fade(LIT*shade,.51),2.)
	if k<12:
		# The notebook and knot belong to Ke. Keep them outside the earlier two-shots.
		return
	if k==13:
		var progress=1. if i>0 else smoothstep(.2,.92,t)
		if progress>.1:txt("九",1573,512,15,brown,"serif")
		if progress>.5:txt("级",1589,512,15,brown,"serif")
		if i==3:
			var u=smoothstep(.12,.9,t)
			if u>.02:g.draw_arc(Vector2(1613,504),5.5,-1.,-1.+TAU*u,17,brown,1.26,true)
			if t>1.:txt("鞋",1572,541,15,brown,"serif")

func clinic(s,b,room,k,i,t,u):
	if k in [2,6,9]:return witness(s,b,room,u)
	if s.who=="n":
		if k==0:
			if i==0:view(room,.145,.41,1.398+.094*u)
			elif i==1:view(room,.374,.571,2.679+.105*u)
			else:
				var x=.21 if i==5 else .24
				view(room,x,.58,2.901+.084*u)
		elif k==1:view(room,.232,.566,2.107+.089*u)
		elif k==5:
			if i==0:view(room,.263,.43,1.094+.14*u)
			else:view(room,.867,.404,1.901+.085*u)
		elif k==7:view(room,.439,.553,2.11+.129*u)
		elif k==8:view(room,.494 if i==0 else .336,.557,1.619+.092*u)
		elif k==10:view(room,.234,.484,1.28+.13*u)
		else:view(room,.891,.626,3.23+.095*u if k==13 else 2.18+.133*u)
		return true
	var l=s.who in LEFT
	if k==0:
		if i in [2,3,4]:view(room,.305 if l else .415,.39,1.71+.051*u)
		elif i==6:view(room,.84,.419,1.529+.073*u)
		else:view(room,.583,.448,1.259+.039*u)
		player(s,543 if l else 1088,1.097 if i in [4,8] else 1.051)
	elif k==5 or k==7:
		view(room,.235 if l else .615,.431,1.296+.058*u)
		player(s,559 if l else 1094,1.072)
	elif k>=8:
		view(room,.312 if l else .542,.495,1.676+.035*u if k==8 else 1.444+.041*u)
		player(s,531 if l else 1095,1.099 if i==2 else 1.044)
	else:
		view(room,.418 if l else .58,.462,1.579+.031*u)
		player(s,508 if l else 1076,1.094)
	return true

func lab(id,r,shade):
	g.draw_set_transform(r.position,0.,r.size/Vector2(1860.,846.))
	var s=g.s
	var moving=clock()
	if id in ["portgarden25","portaccess25"]:terrace_fx(id,shade,moving)
	if id in ["portinn25","portrelay25"]:inn_fx(id,shade,moving)
	if id in ["portfull25","portpetition25"]:court_fx(id,shade,moving)
	if id in ["portindex25","portdelivery25"] or id=="portcare25" and s.get("chapter","")=="073":station_fx(id,shade,moving)
	elif id in ["portinterview25","portcare25","portconsent25"]:medical_fx(id,shade,moving)
	if id in ["portatlas25","portledger25"]:paper_lab(id,shade,moving)
	if id in ["ringcargo25","ringberth25b"]:cargo_fx(id,shade,moving)
	if id in ["ringfolio25","ringprivacy25"]:vault_fx(id,shade,moving)
	if id in ["portfront25","portmail25","portbook25","stitchroom20"]:mail_fx(id,shade,moving)
	if id=="portsignal25":
		var f=fposmod(moving*.35,1.)
		for j in 3:
			var x=1094.+69.*j
			for n in 6:
				if n==3:continue
				var y=458.+13.*n
				var right_edge=14.-(n%3)*3.
				ln(x-14,y,x+right_edge,y,fade(PAPER*shade,.38+.48*sin(f*PI)),2.9)
		txt("飞掠点",1413,455,20,PALE*shade,"bold")
		right("近台",1630,455,99,20,MINT*shade)
		ln(1429,485,1720,485,LINE*shade,2.4)
		disc(1429,485,6.,WARM*shade)
		disc(1720,485,6.,AZURE*shade)
		disc(1429.+f*291.,485,5.,LIT*shade)
		center("单程    17 秒",1424,526,302,21,PAPER*shade,"bold")
		var phase=fposmod(moving*.08+.2,1.)*TAU
		var v=Vector2(cos(phase)*169.,sin(phase)*23.).rotated(-.244)
		disc(270.+v.x,482.+v.y,5.,WARM*shade)
	if id=="portthermal25" and s.get("chapter","")!="074":
		var focus=file_at(s,g.flow.active()) if s.get("mode","")=="talk" else {}
		var keys=["att","rad","acc"]
		var data=[Vector2(269,442),Vector2(915,358),Vector2(1388,455)]
		for j in 3:
			var p=data[j]
			var selected=focus.get("id","")==keys[j]
			var read=s.get("ev",{}).has(keys[j])
			var hue=([WARM,AZURE,MINT][j])*shade
			if selected or read or s.get("mode","")=="field":
				var r0=61.+4.*sin(moving*1.9+j)
				corner(p.x-r0,p.y-r0,r0*2.,r0*2.,fade(hue,.82 if selected or read else .33),14.,2.)
			if read or selected:
				var y=p.y+91.
				rect(p.x-92,y,184,46,fade(NIGHT,.89))
				center(["姿态脉冲","边缘结霜","自由下落"][j],p.x-92,y+31,184,22,hue,"bold")
	if id=="portglass25":
		var sight=g.cases.sky
		for j in 2:
			var ax=Vector2(313.+450*j,427.)
			disc(ax.x,ax.y,141.,Color("091841")*shade)
			var v={"roll":3,"shift_x":3,"shift_y":-2}
			for i in 9:
				var p=ax+(sight.FIELD[i] if j==0 else sight.pt(i,v)-sight.C)*.528
				if j:dia(p.x,p.y,4.,WARM*shade)
				else:circle(p.x,p.y,5.,AZURE*shade,1.7)
			center("北台" if j==0 else "舟台",ax.x-66.,213.,132.,23,(AZURE if j==0 else WARM)*shade,"bold")
		var a=.12*sin(moving*1.1)
		ln(1260.,363.,1260.+199.*cos(a),363.+199.*sin(a),AZURE*shade,1.9)
	if id=="portscope25":
		if g.flow.active().get("dock25",0)>=8 and s.get("chapter","")=="066":
			# The historical window is a local projection behind the first plate.
			var f=.28+.15*sin(moving)
			for j in 5:
				ln(133+j*3,509+j*7,245+j*3,496+j*7,fade(PALE*shade,f/(j+1.)),7.)
		for j in 2:
			var t=fposmod(moving*.47+j*.23,.99)
			var x=1121.+(-84. if j==0 else 102.)*t
			var y=401.+127.*t
			disc(x,y,4.6,LIT*shade)
	if id=="portseals25":
		for j in 3:
			var x=XS[j]
			var color=HUES[j]*shade
			var read=s.get("ev",{}).has(SLOTS[j])
			var active=s.mode=="talk" and g.flow.active().get("dock25",-1)==1 and s.temp.get("pending","")==SLOTS[j]
			center(PORTS[j],x-77,395,154,21,color,"bold")
			ln(x-63,409,x+63,409,fade(color,.44),1.6)
			center(ROWS[j] if read or active else "附表  /  31",x-78,442,156,22,PAPER*shade,"heading")
			if read:
				disc(x,460,4.,color)
			else:
				var sx=x-59.+118.*(.5-.5*cos(2.25*moving+j))
				ln(sx-8,461,sx+8,461,color,2.2)
	if id=="portbinding25":
		var f=.5+.5*sin(moving*1.27)
		var y=337.+161.*f
		ln(189.,y,357.,y,fade(PAPER*shade,.77),2.)
		for j in 3:ln(1495.+j*3,466.+40.*j,1501.+3*j,466.+40.*j,fade(AZURE*shade,.92),1.8)
		var y2=442.+67.*f
		ln(578,y2,824,y2,fade(Color("7fcdfa")*shade,.71),2.1)
		if s.get("ev",{}).has("press"):
			circle(706,511,27.+f*2.,Color("7c4531")*shade,2.)
	if id=="portbirth25":
		for i in 3:
			var u=.36+.64*maxf(.0,sin(moving*1.84-1.96*i))
			ln(1217.+59*i,564,1240.+59*i,564,fade(AZURE*shade,u),5.)
	if id=="portlanes25":
		var route_=[Vector2(751,441),Vector2(879,397),Vector2(1057,453),Vector2(1151,411),Vector2(1307,455)]
		var side=[route_[0],Vector2(936,501),Vector2(1148,500),route_[4]]
		for i in 3:
			var a=side[i]
			var stop=side[i+1]
			for j in 9:
				var v=a.lerp(stop,j/9.)
				var w=a.lerp(stop,(j+.55)/9.)
				ln(v.x,v.y,w.x,w.y,fade(PALE*shade,.52),2.)
		for i in 4:
			var p=route_[i]
			var q=route_[i+1]
			ln(p.x,p.y,q.x,q.y,MINT*shade,3.)
		for i in 5:
			var p=route_[i]
			disc(p.x,p.y,9.,NIGHT)
			if i==2:dia(p.x,p.y,9.,SUN*shade)
			else:circle(p.x,p.y,7.,MINT*shade,2.2)
		circle(751,441,14.+4.*sin(moving*2.),fade(MINT,.56),1.4)
		txt("三合口",706,407,22,LIT*shade,"heading")
		txt("邦联关口",1013,409,21,SUN*shade,"bold")
		txt("望津",1278,423,22,LIT*shade,"heading")
		center("外环绕行   /   今日无客班",827,532,429,18,PALE*shade)
		if s.get("ev",{}).has("lane"):txt("泊位   /   未离站",707,366,19,SUN*shade,"bold")
	if id=="portclinic25":
		var c=g.flow.active()
		if c.get("dock25",-1)==7 or s.get("chapter","")!="064":
			txt("临床授权    /    本人确认",708,268,25,AZURE*shade,"heading")
			ln(710,293,1276,293,LINE,1.5)
			txt("院内诊疗",712,350,22,PALE*shade)
			txt("转交调查",1039,350,22,PALE*shade)
			circle(871,343,13.,MINT*shade,1.7)
			circle(1194,343,13.,SUN*shade,1.7)
		else:
			var ready=c.get("dock25",-1)!=8 or s.get("line",0)>0
			if ready:
				water().table(706.,225.,568.,168.,-1,shade)
			else:
				txt("本次骨检   /   隐去姓名",709,273,24,AZURE*shade,"heading")
				ln(710,295,1276,295,LINE,1.5)
				txt("右侧预览    ›    手部骨片",711,352,22,PAPER*shade,"bold")
	if id=="porthaven25":
		# The recorded list is on a trapezoidal projection surface.
		# Do not show an unverified arrival or an individual's name.
		for i in 3:
			var x=690.-5.*i
			center(["行程","登记","31"][i],x-38.,407.+i*20.,78.,15,PAPER*shade,"bold" if i<2 else "mono")
		var f=317.+60.*cos(.5*moving)
		for j in 5:
			var x=39.+j*111.
			if j==2 or j==4:continue
			ln(x,359,x+7.,359,fade(PAPER,.6+.28*sin(f*.12+j)),2.)
	g.draw_set_transform(Vector2.ZERO)

func view(id,x,y,z):
	var c=g.stage.directing
	c.draw_cel(id,x,y,z,.456)
	g.stage.room_fx(id,c.loc)

func player(s,where,h=1.04,y=933):
	if s.who in ["n","s"]:return
	g.stage.portrait(s.who,s.mood,where,true,h,y)

func transit(s,i,t,u):
	if i==0:
		view("shoeberth25",.48,.48,1.01+.028*u)
		return
	if i==1:
		view("orbit",.447,.487,1.41+.026*u)
		if not g.text_hidden:
			var settle=smoothstep(.0,.66,t)
			var y=85.*(1.-settle)
			gradient(0,0,W,y+1.,Color("49587d"),NIGHT)
			rect(109,485,431,97,fade(NIGHT,.95*settle))
			fit("三合口   /   客舱已对接",147,548,357,25,fade(MINT,settle),"bold")
		return
	if i<5:
		view("porthaven25",.855,.545,1.49+.023*u)
		if s.who=="勤务员":
			# He is speaking over the transfer gate. Name and source remain
			# visible even if the player has already muted all speech.
			rect(825,186,579,276,fade(NIGHT,.96))
			txt("接驳口    /    引导通话",874,251,21,AZURE,"bold")
			for j in 36:
				var h=5.5+sin(j*.82)*3.+(13.+11.*cos(j*.396))*absf(sin(.54*j+t*9.))*(1. if g.cfg.motion and g.flow.visible<s.quote.length() else .2)
				ln(878+13*j,308-h,878+13*j,308+h,MINT,4.)
			ln(874,361,1350,361,LINE)
			txt("二号候检厅    ›    前方通廊",874,418,26,PAPER,"heading")
		else:player(s,553,1.09)
		return
	view("porthaven25",.596 if i==5 else .69,.504,1.06+.052*u if i==5 else 1.43+.023*u)
	if i>5:player(s,512 if s.who=="岳守宁" else 525,1.084)

func file_at(s,b):
	for spot in b.get("spots",[]):
		if s.dialogue==spot.get("lines",[]):return spot
	return {}

func witness(s,b,room,u):
	var focus=file_at(s,b)
	if focus.is_empty():return false
	var fx=float(focus.at[0])
	var fy=float(focus.at[1])
	var left=s.who in LEFT
	# Frame speaker and exhibit on opposite sides; never flip an actor's
	# badge, eye markings or camera axis to compensate for edge clamping.
	var z=1.86 if s.who!="n" else 2.28
	var raw=fx+(-.125 if left else .125)
	view(room,fx if s.who=="n" else raw,fy,z+.037*u)
	var at=g.stage.directing.at(fx,fy)
	var w=457. if left else 1127.
	if absf(at.x-w)<433.:
		# A cut to the witness after the exhibit, rather than reversing their eyeline.
		if u<.009 and g.flow.visible<s.quote.length():return true
		view(room,.43 if left else .57,.418,1.22+.032*u)
		w=638. if left else 972.
	player(s,w,1.073)
	return true

func route(s,tag,i,t):
	if tag==12:
		# The intercepted line never travels in less than a light-time.
		rect(245,178,1110,434,fade(NIGHT,.969))
		txt("本地智核     /     已发出",298,245,22,AZURE,"bold")
		txt("三合口",298,334,34,PAPER,"heading")
		right("望津",960,334,341,34,PAPER,"heading")
		for j in 2:
			var c=MINT if not j else WARM
			var y=385.+80*j
			ln(314,y,1286,y,fade(c,.28),1.8)
			for k in 9:ln(314+121.5*k,y-6.,314+121.5*k,y+6.,fade(c,.54),1.4)
			disc(1286 if j else 314,y,6.,c)
			center("单程四十光分" if not j else "回件尚未收到",603,y-10,394,20,c,"bold")
		txt("回信最快也要八十分钟，另计调档用时。",296,560,25,LIT)
	else:
		var pos=[Vector2(408,374),Vector2(532,322),Vector2(677,386),Vector2(723,261),Vector2(837,362),Vector2(935,295),Vector2(986,411),Vector2(1122,307),Vector2(1191,351)]
		rect(216,159,1168,441,Color("efe2c7"))
		var ink=Color("293e54")
		txt("柯惟真   /   临河旧桥",264,220,22,ink,"bold")
		for k in 9:
			var p=pos[k]
			if k<8:
				disc(p.x,p.y,5.8,ink)
				circle(p.x,p.y,12.3,fade(ink,.51),1.6)
			else:g.draw_arc(p,6.7,-1.76,1.39,20,fade(ink,.64),3.4,true)
		for k in 7:
			g.draw_arc(Vector2(423.+126*k,536),62.,PI,TAU,30,fade(ink,.79),2.2,true)
		ln(314,470,1289,470,ink,3.)
		if i==7:
			var f=smoothstep(.0,.46,t)
			g.draw_arc(pos[8],39.,-PI*.5,TAU*f-PI*.5,50,Color("b25933"),2.,true)

func office(s,b,room,k,i,t,u):
	if k==0:
		transit(s,i,t,u)
		return true
	if k in [1,6,10]:return witness(s,b,room,u)
	if k in [2,5,7,8,11]:
		var left=s.who in LEFT
		if s.who=="n":
			view(room,.242 if k==5 else .34,.576,1.78+.051*u)
		else:
			view(room,.368 if left else .681,.46,1.22+.042*u)
			player(s,482 if left else 1120,1.085)
		return true
	if k in [3,4,9,12]:
		var person=s.who in LEFT
		var x=.641 if person else .316
		if s.who=="n":x=.483 if k==3 and i==0 else .258 if k in [9,12] else .671
		view("porthaven25",x,.492,1.105+.045*u if k==3 and not i else 1.40+.033*u)
		if k==12 and (i==0 or i>=5):route(s,12 if i==0 else 13,i,t)
		elif k==3 and i==8:
			var p=smoothstep(.0,1.7,t)*9.
			rect(431,429,732,133,fade(NIGHT,.95))
			for j in 9:
				var x0=519.+j*70.
				var y0=497.+(6. if j==8 else 0.)
				if p>j:disc(x0,y0,4.5 if j==8 else 6.5,MINT)
		elif k==9 and i==3:
			rect(316,232,968,259,fade(NIGHT,.94))
			txt("站内公示    /    联合返乡",372,300,26,WARM,"heading")
			txt("登记人数   31",375,364,22,PAPER)
			txt("同一城区   19",745,364,22,MINT)
			for j in 31:ln(380.+27*j,409,380.+27*j,445,MINT if j<19 else LINE,12.)
		else:player(s,519 if person else 1085,1.139 if k==3 and i in [7,10] else 1.048)
		return true
	return false

var instrument
func water():
	if not instrument:instrument=preload("res://world/strontium25.gd").new(g)
	return instrument

func files(s,b,room,k,i,u):
	if s.who=="鹿声":return false
	if k in [2,5]:return witness(s,b,room,u)
	if k in [7,8,9,10]:
		if s.who=="n":
			if k==7:view(room,.332 if i==0 else .181,.51,1.011+.024*u if i==0 else 1.72+.036*u)
			elif k==8 and i==6:view(room,.211,.594,1.87+.041*u)
			elif k==8 and i==0:view(room,.606,.398,1.502+.032*u)
			else:view(room,.537,.395,1.885+.037*u)
		else:
			var l=s.who in LEFT
			view(room,.441 if l else .629,.399,1.264+.024*u)
			player(s,389 if l else 1227,1.045)
		return true
	if k==1 and i<=4:
		view(room,.44,.52,1.15+.032*u)
		if i<=2:
			rect(237,159,1127,425,fade(NIGHT,.97))
			txt("三合口    /    已收存第一份回件",291,231,25,MINT,"bold")
			right("02:17",985,234,323,38,PAPER,"mono")
			var marks=[319.,665.,933.,1279.]
			for j in 3:
				var start=marks[j]
				var stop=marks[j+1]
				var tint_=AZURE if j!=1 else WARM
				ln(start,361,stop,361,tint_,2.2)
				center(["去程   40 分","望津   31 分","回程   40 分"][j],start,329,stop-start,22,tint_,"bold")
			for j in 4:
				disc(marks[j],361,5.,PAPER)
				center(["发问","推算抵达","回件发出","本地收到"][j],marks[j]-78,411,156,21,PAPER)
			ln(292,456,1307,456,LINE)
			fit("抄录、排队共八分钟。另有二十三分钟，等望津的签收记录。" if i==2 else "去程按光程倒推，望津的签收时间还没核实。",291,533,1002,24,SUN if i==2 else PALE)
		else:player(s,551 if s.who in LEFT else 1081,1.067)
		return true
	if k==4 and i==3:
		view("wellman20",.35,.63,1.265+.025*u)
		rect(933,223,434,268,fade(NIGHT,.97))
		txt("背面    /    冲印戳",971,285,23,AZURE,"bold")
		txt("临河井口",971,378,39,PAPER,"serif")
		txt("日期残缺    ·    后添字迹",971,444,19,SUN)
		return true
	if k in [0,1,3,4,6,11]:
		var left=s.who in LEFT
		view(room,.414 if left else .661,.48,1.27+.036*u)
		player(s,504 if left else 1094,1.053)
		return true
	return false

func sleeves(t):
	# Separate angles cut on the fold; do not tween the joint or the fingers.
	if t<1.26:
		view("tuckcuff25",.52,.756,1.694+.058*smoothstep(.0,1.35,t))
	elif t<2.93:
		view("namecuff25",.53,.552,1.034+.032*smoothstep(1.26,2.93,t))
	else:
		view("namecuff25",.508,.725,1.855+.042*smoothstep(2.93,5.17,t))

func passport(s,b,room,k,i,t,u):
	if k==3 and i==4:
		if g.cfg.motion:sleeves(t)
		else:view("namecuff25",.5,.5,1.)
		return true
	if k in [1,6,10]:return witness(s,b,room,u)
	var l=s.who in LEFT
	if s.who=="n":
		if k in [0,3,4]:
			var x=.422 if k==0 else .653 if k==3 else .159
			var y=.522
			if k==0 and i==5:x=.658
			view("portbinding25",x,y,1.2+.24*u if k==0 and i==0 else 1.879+.038*u)
		elif k==5:
			view(room,.173 if not i else .531,.519,1.605+.057*u)
		elif k in [9,11]:
			view("portbirth25",.465 if k==9 and not i else .69,.51,1.14+.031*u if not i else 1.75+.031*u)
		elif k==12:
			view("portbirth25",.934 if i<6 else .663,.477,1.92+.083*u)
			if i==1:
				rect(211,207,752,313,fade(NIGHT,.95))
				txt("医务区   /   站内短驳",260,273,25,MINT,"bold")
				for j in 3:
					var f=smoothstep(.15+j*.51,.61+j*.51,t)
					var x=363.+j*221.
					circle(x,365,27.,fade(AZURE,.44),1.6)
					if f>.01:disc(x,365,16.*f,SUN)
					center(["行李","领件人","座位"][j],x-80,445,160,24,PAPER,"bold")
		elif k==14:view(room,.247 if i==0 else .687,.474,1.157+.043*u)
		else:return false
		return true
	if s.who=="边检班员":
		view("portbirth25",.938,.469,2.027+.02*u)
		rect(142,242,683,236,fade(NIGHT,.94))
		txt("转运门    /    当班边检",207,319,24,MINT,"bold")
		ln(203,354,754,354,LINE)
		txt("医务区短驳     ›     随车医生邻座",207,411,26,PAPER,"heading")
		return true
	if k==12 or k==13:view("portbirth25",.843 if l else .635,.472,1.59+.048*u)
	else:view(room,.364 if l else .61,.479,1.205+.035*u)
	player(s,494 if l else 1123,1.071 if k not in [2,11] else 1.14)
	return true

func remember(t,album=false):
	var elapsed=t if g.cfg.motion else 4.
	if album and elapsed<1.24:
		sketch(elapsed,true)
		return
	var u=smoothstep(.0,4.7,elapsed-(1.24 if album else 0.))
	view("rememberlight25",.42+.11*u,.476,1.007+.046*u)

func sketch(t,mark):
	# Nine dots on a hand-drawn chart, not an extra tenth star.
	view("portglass25",.225,.453,1.57)
	rect(0,0,W,H,fade(DEEP,.54))
	g.draw_set_transform(Vector2(824,388),-.091)
	var page=[Vector2(-426,-257),Vector2(357,-266),Vector2(438,-205),Vector2(409,239),Vector2(-381,251),Vector2(-436,147)]
	var pen=Color("54424b")
	poly(page,Color("ffe4b4"))
	poly([page[1],Vector2(350,-200),page[2]],Color("d7ad80"))
	ln(-385,-225,-338,233,fade(pen,.19),1.2)
	ln(-408,86,404,65,fade(pen,.12),2.2)
	for j in 9:
		var p=g.cases.sky.FIELD[j]*Vector2(1.57,1.18)
		p+=Vector2(-34,14)
		if j==8:p=Vector2(278,36)
		if j==8:
			disc(p.x,p.y,3.,pen)
			if mark:
				var end=smoothstep(.06,1.03,t)*TAU
				if end>.01:g.draw_arc(p,15.,-.86,end-.86,36,pen,2.9,true)
		else:
			for k in 4:
				var d=Vector2(8.+cos(j*.51)*2,0).rotated(.28*k+j*1.4)
				ln(p.x-d.x,p.y-d.y,p.x+d.x,p.y+d.y,fade(pen,.83),2.6)
	g.draw_set_transform(Vector2.ZERO)

func linked_seats(i,t):
	# The touch on 同行 is the cut, not a flag for an irreversible relationship decision.
	var pair=smoothstep(.08,.78,t) if i==4 else 0.
	var screen=Color("0d243b")
	rect(354,167,892,437,fade(screen,.969))
	corner(354,167,892,437,AZURE,23.,2.)
	txt("三合口    /    下周返程",403,235,25,PALE,"bold")
	right("待确认" if i==0 else "两人同行",930,235,258,22,SUN if i==0 else MINT,"bold")
	ln(403,262,1190,262,LINE)
	var cabin=Vector2(483,303)
	for j in 5:
		var x=cabin.x+j*137.
		for k in 2:
			var y=cabin.y+k*82.
			var selected=j==2
			var hue=fade(AZURE,.47) if not selected else [SUN,MINT][k]
			rect(x,y,74,57,fade(hue,.19))
			corner(x,y,74,57,hue,9.,1.9)
			ln(x+8,y+10,x+8,y+47,hue,3.)
			center("0"+str(j+5)+("A" if k==0 else "B"),x+5,y+37,66,21,hue,"mono")
			if k==0:ln(x-9,y-17,x+82,y-17,fade(AZURE,.62),3.)
	txt("舷窗侧",378,342,20,SUN)
	txt("过道侧",378,424,20,MINT)
	center("07A",556,518,136,24,SUN,"mono")
	center("07B",901,518,136,24,MINT,"mono")
	disc(681,510,5.,SUN)
	disc(913,510,5.,MINT)
	if pair>.0:ln(681,510,681.+232.*pair,510,AZURE,2.7)
	center("同行改签" if pair>.96 else "可分别改签",573,564,447,20,PALE)

func chart_scene(s,b,room,k,i,t,u):
	if k in [1,7]:return witness(s,b,room,u)
	if k==10 and i in [0,4]:
		view(room,.615,.379,1.33+.037*u)
		linked_seats(i,t)
		return true
	if s.who=="n":
		var aim=Vector3(.445,.46,1.11)
		if k==0 and i==5:aim=Vector3(.277,.538,2.05)
		if k==2:aim=Vector3(.249,.534,1.99) if not i else Vector3(.52,.535,2.16)
		if k==5:aim=Vector3(.684,.528,2.045)
		if k==6 and i==4:aim=Vector3(.798,.505,2.07)
		if k==10 and i==6:aim=Vector3(.814,.314,1.56)
		view(room,aim.x,aim.y,aim.z+.048*u)
		if k==10 and i==6:
			rect(169,262,712,200,fade(NIGHT,.94))
			txt("第七组    /    长程基线",213,325,22,AZURE,"bold")
			ln(212,353,824,353,LINE)
			txt("转运站     ›     望津外层",213,416,31,PAPER,"heading")
		return true
	var l=s.who in LEFT
	var x=.344 if l else .635
	if s.who=="保管学徒":x=.458
	if s.who=="姚璟":x=.325 if k<6 else .594
	if k==10:x=.78 if i==5 else .52
	view(room,x,.446,1.223+.041*u if k in [0,6,9] else 1.48+.031*u)
	player(s,461 if l else 1050 if s.who=="保管学徒" else 1146,1.081 if k not in [2,8] else 1.122)
	return true

func book_match(t):
	var f=smoothstep(.46,1.9,t)
	rect(161,156,1278,458,fade(NIGHT,.96))
	corner(161,156,1278,458,fade(AZURE,.72),24.,2.)
	txt("蓝卷    /    试点目录",225,235,26,AZURE,"heading")
	txt("灰卷    /    外发目录",1084,235,26,PALE,"heading")
	ln(225,264,1369,264,LINE)
	for j in 3:
		var y=331.+91*j
		var n=["天文","教育","登记"][j]
		txt(["引力演算","课堂故事","北辰安置"][j],240,y,25,PAPER)
		right(["实测引力","居民回忆","异星沿革"][j],1043,y,295,25,PAPER)
		var dx=236.*(1.-f)
		for sign_ in [-1.,1.]:
			if f>.99 and sign_>0:break
			var x=800.+dx*sign_
			var c=WARM if f>.99 else AZURE if sign_<0 else PALE
			corner(x-96,y-41,192,55,c,12.,2.)
			center(n+"    /    同号" if f>.99 else n+"    /    档号",x-94,y,188,21,c,"bold")
		if f>.99:
			ln(397,y-12,698,y-12,MINT,1.5)
			ln(902,y-12,1195,y-12,MINT,1.5)

func freight(s,b,room,k,i,t,u):
	if k in [2,6]:
		if k==2 and file_at(s,b).get("id","")=="proof":
			view(room,.849,.542,1.591+.038*u)
			book_match(t)
			return true
		return witness(s,b,room,u)
	if s.who=="n":
		if k==0 and i==0:view(room,.397,.25,1.24+.051*u)
		elif k==0:view(room,.647 if i==6 else .084,.528,2.05+.095*u)
		elif k==4:view(room,.425 if i==0 else .633,.49,1.921+.072*u)
		elif k==5:view(room,.823 if i==5 else .388,.544,2.339+.072*u if i==5 else 1.123+.063*u)
		elif k==9:
			view(room,.724 if i else .357,.521 if i else .182,1.86+.071*u if i else 1.255+.035*u)
			if i==4:
				rect(343,231,911,286,fade(NIGHT,.955))
				txt("待证者本人",425,336,33,PAPER,"serif")
				ln(425,371,1168,371,LINE)
				ln(425,451,1168,451,LINE)
				corner(418,294,764,165,fade(AZURE,.242+.6*u),15.,2.)
		else:return false
		return true
	var l=s.who in ["b"]
	if k==5 and s.who=="旧舟工":
		view(room,.344,.477,1.25+.023*u)
		player(s,1084,1.073)
	elif k==0 and i<4:
		view(room,.456 if l else .647,.311,1.513+.043*u)
		player(s,541 if l else 1054,1.04)
	else:
		view(room,.435 if l else .58,.474,1.415+.057*u)
		player(s,518 if l else 1033,1.115 if k in [3,7] else 1.051)
	return true

func archives(s,b,room,k,i,t,u):
	if k in [1,9]:return witness(s,b,room,u)
	if s.who=="n":
		if k==0:
			view(room,.538 if i==0 else .161,.351 if i==0 else .61,1.264+.136*u if i==0 else 2.026+.071*u)
		elif k==3:
			view(room,.163,.632,2.58+.25*u)
			var ink=Color("65372c")
			var move_=smoothstep(.04,1.24,t)
			rect(867,238,519,270,fade(Color("ffe5bb"),.986))
			corner(876,247,501,252,ink,15.,1.5)
			txt("北辰     /     入学登记",919,302,24,ink,"bold")
			ln(918,326,1339,326,ink,1.5)
			txt("原籍",921,421,32,ink,"heading")
			ln(1027,326,1027,463,ink,1.5)
			txt("待查",1081,401,53,fade(ink,.12+.31*move_),"serif")
			txt("皋兰",1096,424,54,ink,"serif")
			ln(918,463,1339,463,ink,1.5)
			var sx=1075.+move_*175.
			ln(sx,339,sx-36,451,fade(PAPER,.58),6.)
		elif k==4:
			view(room,.502,.499,1.65+.18*u)
			if i==4:
				rect(971,194,431,316,fade(NIGHT,.966))
				txt("调卷许可   /   副联",1011,258,26,PAPER,"heading")
				ln(1013,285,1356,285,LINE)
				txt("工务原件    本次调查可阅",1011,344,23,MINT,"bold")
				txt("病历节录    只发本人同意页",1011,396,23,WARM,"bold")
				txt("逐页登记领取人",1011,467,20,PALE)
		elif k==8:
			if i==5:view(room,.828,.522,1.88+.078*u)
			else:
				view(room,.509,.527,1.223+.048*u)
				# Only the isolated hook is compared. No resident identifier
				# appears in a projection above the public desk.
				rect(416,201,761,327,fade(NIGHT,.96))
				txt("签名末笔    /    隐去姓名",468,268,24,PAPER,"bold")
				ln(468,298,1127,298,LINE)
				for j in 2:
					var dy=64.*j*(1.-smoothstep(.21,1.37,t))
					var dx=127.*j*(1.-smoothstep(.21,1.37,t))
					var ink=AZURE if not j else fade(WARM,.78)
					ln(677+dx,349+dy,877+dx,336+dy,ink,5.)
					ln(877+dx,336+dy,865+dx,416+dy,ink,5.)
					ln(865+dx,416+dy,834+dx,393+dy,ink,6.)
				if t>=1.39:txt("两份登记的姓氏相差一笔",470,485,23,WARM,"bold")
		elif k==10:view(room,.822,.517,1.914+.1*u)
		elif k==11:
			view(room,.733 if i==0 else .32,.217 if i==0 else .51,1.313+.12*u)
			if i==5:
				rect(443,229,728,285,fade(NIGHT,.969))
				txt("预备清册    /    照片",496,304,29,PAPER,"heading")
				ln(497,341,1116,341,LINE)
				txt("收到副本",498,422,27,MINT,"bold")
				txt("日期待查",918,422,27,WARM,"bold")
		else:return false
		return true
	var left=s.who in LEFT
	var close=k in [3,6,7,11]
	view(room,.379 if left else .631,.492 if not close else .43,1.622+.036*u if close else 1.183+.037*u)
	player(s,(530 if left else 1064) if close else (429 if left else 1173),1.114 if close else 1.064)
	return true

func pastry(s,b,room,k,i,t,u):
	var tag=b.pastry25
	var f=tag.length()
	var folder=g.stage.directing
	var ref=s.who=="n" and (i in [7,10] if f==1 else i in [3,6,8,10] if tag=="a0" else i in [1,4,6] if f==3 else false)
	if ref or (f==3 and s.who=="n" and k==3):
		var crack=tag in ["a0","a00","a01"] and i!=1 and k!=3
		var x=.27 if crack else .5
		var y=.664 if crack else .483
		folder.draw_cel("portmould25",x,y,2.368+.147*u if crack else 1.+.071*u,.446)
		if not g.text_hidden:
			rect(95,116,331,55,fade(NIGHT,.94))
			txt("三合口  /  入库留照",121,153,23,AZURE,"bold")
		return true
	if f==3:
		# The supper list has already been put aside. Keep the camera on faces
		# or the window, never cut to standing figures in an empty lounge.
		if s.who=="b":return homeward(s,13,2 if i%2==0 else 12,t,u)
		if s.who=="j":return homeward(s,13,1 if i%2 else 11,t,u)
		if i==0 or i==9:return homeward(s,13,7,t,u)
		folder.draw_cel("porthome25",.564,.405,1.376+.041*u,.479)
		return true
	if s.who=="n":
		var px=.731 if i%2==0 else .273
		view(room,.5 if i==0 else px,.442 if i==0 else .488,1.066+.07*u if i==0 else 1.581+.098*u)
		return true
	var l=s.who in LEFT
	view(room,.329 if l else .629,.43,1.34+.057*u)
	player(s,511 if l else 1127,1.115 if i in [6,8] else 1.058)
	return true

func homeward(s,k,i,t,u):
	var d=g.stage.directing
	var n=i+(10 if k==14 else 0)
	if n==8:
		d.draw_cel("porthome25",.146,.265,2.728+.073*u,.42)
		if not g.text_hidden:
			rect(241,205,672,322,fade(NIGHT,.949))
			corner(252,216,650,300,AZURE,17.,1.)
			txt("历史附表     /     中继队列",297,290,24,AZURE,"bold")
			for j in 3:
				var here=j<2
				disc(311,343+57*j,6.,MINT if here else WARM)
				txt(["接收站  01","接收站  02","外环站"][j],339,351+57*j,24,PAPER)
				right("已回执" if here else "尚未回信",619,351+57*j,231,24,MINT if here else WARM)
		return true
	var raised=n==10 and t>=.46 or n>=11
	var key="portask25" if raised else "porthome25"
	match n:
		0:
			if t<.94:d.draw_cel(key,.166,.287,2.393+.08*u,.43)
			else:d.draw_cel(key,.379,.849,3.768+.064*u,.51)
		1,3,6,11:d.draw_cel(key,.745,.3,1.986+.042*u,.429)
		2,5,12:d.draw_cel(key,.396,.317,1.716+.04*u,.427)
		4:d.draw_cel(key,.355,.848,3.789+.139*u,.454)
		7:d.draw_cel(key,.135,.288,3.229+.108*u,.407)
		9:d.draw_cel(key,.347,.856,4.189+.1*u,.444)
		10:d.draw_cel(key,.7,.787,2.639+.091*u,.406)
		13:
			if t<1.19:d.draw_cel(key,.364,.895,4.269+.13*u,.411)
			else:d.draw_cel(key,.546,.371,1.13-.126*u,.421)
		_:d.draw_cel(key,.542,.416,1.037+.024*u,.434)
	if n in [1,2,3,5,6,7,11,12] or n==13 and t>1.18:
		if g.cfg.motion and g.shell.panel=="":
			var act=g.stage.acting
			for who in ["b","j"]:
				if act.blink_at(who):
					var lids=[Rect2(596,278,62,29),Rect2(698,294,53,27)] if who=="b" else [Rect2(1154,257,51,30),Rect2(1238,233,69,38)]
					if raised:lids=[Rect2(618,247,61,37),Rect2(718,233,33,38)] if who=="b" else [Rect2(1147,246,39,35),Rect2(1218,229,62,32)]
					for patch in lids:d.pose_layer(key+"speech",patch)
				if act.utter(who)!=raised:
					# The second key drawing already has parted lips.
					var lips=Rect2(626,361,65,31) if who=="b" else Rect2(1211,324,71,32)
					if raised:lips=Rect2(668,318,61,34) if who=="b" else Rect2(1195,310,66,38)
					d.pose_layer(key+"speech",lips)
	# Draw the same handwriting at the same position on both exposure sheets.
	# The paper stays on the table. The nib lifts when the box moves over.
	var sc=d.loc.size.y/941.
	g.draw_set_transform(d.at(555./1672.,867./941.),-.052,Vector2.ONE*sc)
	var ink=Color("3c3950")
	var strokes=[[1,0,13,0],[7,0,5,3],[2,3,2,11],[2,3,12,3],[12,3,12,11],[5,3,5,10],[9,3,9,10],[5,5,9,5],[5,8,9,8],[2,11,12,11]]
	if n>=9:strokes.append_array([[21,2,29,2],[19,10,31,10]])
	for j in strokes.size():
		var a=strokes[j]
		var v=1.
		if n==0:v=smoothstep(1.+j*.072,1.113+j*.072,t)
		if n==9 and j>=10:v=smoothstep(.42+(j-10)*.36,.684+(j-10)*.36,t)
		if v>.0:ln(a[0],a[1],lerpf(a[0],a[2],v),lerpf(a[1],a[3],v),ink,.877)
	g.draw_set_transform(Vector2.ZERO)
	return true

func application_sent(s,b,k):
	return k>10 or k==10 and s.mode=="talk" and s.dialogue==b.options[2].lines

func terrace_fx(id,shade,moving):
	var s=g.s
	var b=g.flow.active()
	var k=int(b.get("dock25",-1))
	if id=="portgarden25":
		# Here the plaintiff approved an anonymized excerpt; his name never appears.
		center("工区记录",231,505,222,24,AZURE*shade,"bold")
		for j in 3:
			dia(271+51*j,546,9.,WARM*shade)
			ln(268+51*j,546,274+51*j,546,NIGHT*shade,2.3)
		for j in 2:
			for m in 4:
				var p=Vector2(611.+91*j,565.+5*m)
				ln(p.x-19-m*5,p.y,p.x+23-m*5,p.y-4,fade(NIGHT*shade,.35),1.46)
		for j in 3:
			var ph=fposmod(moving*.5+j*.332,1.)
			for m in 8:
				var x=836+17*j+sin(m*.64+ph*5.)*3.
				disc(x,515.-ph*19.-3.*m,1.74,fade(PAPER*shade,.57*(1.-ph)))
		var a=moving*.52
		for j in 3:
			var r=34.+15.*j
			circle(1515,468,r,fade(AZURE*shade,.36),1.5)
			var pos=Vector2(1515,468)+Vector2.from_angle(a/(j+1)+j*2.36)*r
			disc(pos.x,pos.y,4.6,(MINT if j else WARM)*shade)
		disc(1515,468,7.,PAPER*shade)
		return
	var approved_rows=k>8 or k==8 and s.line>=5
	var actual=k>9 or k==9 and (s.get("ev",{}).has("leak") or s.mode=="talk" and file_at(s,b).get("id","")=="leak")
	var sent=application_sent(s,b,k)
	center("封存",370,531,70,18,PAPER*shade,"bold")
	center("申诉复核    /    限本人查阅",643,336,575,25,AZURE*shade,"bold")
	ln(655,356,1208,356,fade(AZURE*shade,.69),1.6)
	if approved_rows:
		for n in 3:
			var y=393.+42.*n
			txt((["07:12","07:13","19 日"][n] if actual else ["01","02","03"][n]),674,y,23,PAPER*shade,"mono")
			txt((["读取旧案摘要","撤销次日早班","早班复核"][n] if actual else ["工时有误","工时有误","早班撤销"][n]),801,y,23,PAPER*shade)
			right((["本地副本","服刑记录","已受理" if sent else "待提交"][n] if actual else "本人勾选"),1004,y,180,22,(MINT if sent or not actual else WARM)*shade,"bold")
	else:
		center("等待本人选择出示的记录",649,435,563,26,PALE*shade)
	disc(1451,472,6.6,(MINT if sent else PAPER)*shade)
	circle(1451,472,41.+3.*sin(moving*2.13),fade(MINT if sent else LIT,.68),2.)
	if sent:
		for j in 4:ln(1447+j*3,584+7*j,1479+j*3,584+7*j,NIGHT,1.7)

func terrace(s,b,room,k,i,t,u):
	if k>=13:return homeward(s,k,i,t,u)
	if k==9 and file_at(s,b).get("id","")=="leak":
		view(room,.437,.463,1.525+.038*u)
		player(s,258,1.005)
		return true
	if k in [2,9]:return witness(s,b,room,u)
	var left=s.who in LEFT or s.who=="x"
	if s.who=="n":
		if k==0:view(room,.349 if i==0 else .451,.589,1.61+.175*u if i==0 else 2.19+.119*u)
		elif k==1:view("portdelivery25",.258,.397,1.1+.058*u)
		elif k==4:view(room,.295 if i==0 else .37,.323 if i==0 else .683,1.337+.053*u if i==0 else 2.03+.031*u)
		elif k==8:view(room,.504,.44,1.068+.097*u if i==0 else 1.644+.128*u)
		elif k==11:view(room,.783 if i==0 else .171,.625 if i==0 else .235,2.063+.091*u if i==0 else 1.453+.064*u)
		elif k==12:
			if i==5:
				view(room,.369,.388,1.88+.105*u)
				var offset=12.*sin(3.3*t) if g.cfg.motion else 0.
				g.draw_set_transform(Vector2(427,291+offset),-.074,Vector2.ONE)
				rect(0,0,781,714,Color("ffe8c8"))
				txt("提案    /    第二次修订",81,83,26,Color("836961"),"serif")
				txt("停止公开检索",81,186,61,Color("382e38"),"serif")
				ln(73,200,459,197,Color("8e3839"),3.)
				ln(78,205,452,204,Color("8e3839"),2.3)
				for m in 4:ln(83,272+57*m,631+54*(m%2),272+57*m,Color("cdb79b"),4.)
				g.draw_set_transform(Vector2.ZERO)
			else:view(room,.508,.201 if i==9 else .372,1.627+.058*u if i==9 else 1.053+.084*u)
		else:view(room,.359,.453,1.438+.04*u)
		return true
	if k==12:
		view(room,.613 if left else .355,.414,1.533+.051*u)
		player(s,547 if left else 1078,1.123 if i in [2,8] else 1.048)
	else:
		view(room,.367 if left else .609,.504,1.203+.041*u if k in [4,8] else 1.477+.054*u)
		player(s,532 if left else 1082,1.104 if i in [3,4] else 1.04)
	return true

func scene(s,b,room):
	if s.mode!="talk" or s.key in ["callback","reunion"] or s.shot!="" or s.get("remote","")!="":return false
	var t=g.flow.char_time if g.cfg.motion else 5.
	var u=smoothstep(.0,3.26,t)
	var k=int(b.dock25)
	var i=int(s.line)
	if b.has("pastry25"):return pastry(s,b,room,k,i,t,u)
	if b.has("petition25"):return petition_scene(s,b,room,k,i,t,u)
	if b.has("mail25"):return post_scene(s,b,room,k,i,t,u)
	if s.chapter=="063":return office(s,b,room,k,i,t,u)
	if s.chapter=="064":return files(s,b,room,k,i,u)
	if s.chapter=="074":return terrace(s,b,room,k,i,t,u)
	if s.chapter=="073":return delivery(s,b,room,k,i,t,u)
	if s.chapter=="072":return clinic(s,b,room,k,i,t,u)
	if s.chapter=="071":return hearing(s,b,room,k,i,t,u)
	if s.chapter=="070":return archives(s,b,room,k,i,t,u)
	if s.chapter=="069":return freight(s,b,room,k,i,t,u)
	if s.chapter=="068":return chart_scene(s,b,room,k,i,t,u)
	if s.chapter=="067":
		if k in [1,9]:return witness(s,b,room,u)
		var l=s.who in LEFT
		if s.who=="n":
			if k==0 and i==0:view(room,.465,.182,1.29+.14*u)
			elif k==4 or k==2:view(room,.838 if i!=0 else .62,.523,1.85+.124*u)
			elif k==15 and i==0:view(room,.506,.11,1.42+.034*u)
			elif k>=8:view(room,.48 if i==0 else .64,.46,1.08+.081*u if i==0 else 1.81+.068*u)
			else:view(room,.677 if k!=0 else .39,.479,1.54+.051*u)
			return true
		if k in [2,6]:
			view(room,.703 if l else .791,.503,1.814+.036*u)
			player(s,523 if l else 1120,1.093)
		elif k>=8:
			view(room,.342 if l else .647,.501,1.078+.055*u if k==8 else 1.488+.051*u)
			player(s,367 if l else 1210,1.071)
		else:
			view(room,.355 if not l else .51,.538,1.306+.029*u)
			player(s,523 if l else 1046,1.084)
		return true
	if s.chapter=="066":
		if k==6 and s.dialogue==b.get("done",[]):
			if i==0:
				sketch(t,true)
				return true
			if i==1:
				remember(t)
				return true
		if k==0 and i==6:
			sketch(t,false)
			return true
		if k in [1,3,9]:return witness(s,b,room,u)
		if s.who=="s":
			view("portscope25",.51,.29,1.66+.035*u)
			rect(244,229,1112,298,fade(NIGHT,.95))
			txt("引力观测    /    收件摘要",313,310,26,AZURE,"bold")
			for j in 3:
				var x=317.+j*314
				txt(["回件  01","回件  02","回件  03"][j],x,390,23,LIT)
				txt("原始数据未附",x,459,21,WARM)
			return true
		if s.who=="n":
			var x=.35 if k==0 and i==0 else .144 if k in [0,2,7,8,10,14] else .851
			var z=1.25 if k==0 and i==0 else 1.85
			view(room,x,.255 if z<1.4 else .526,z+.038*u)
			return true
		var l=s.who in LEFT
		view(room,.297 if l else .618,.485,1.381+.042*u)
		player(s,563 if l else 1054,1.077 if k in [0,2,8,15] else 1.142)
		return true
	if s.chapter=="065":return passport(s,b,room,k,i,t,u)
	return false


extends "res://ui/ink.gd"

# The signal goes only as far as the relay socket. The broken lamp is
# upstairs, not observable through this room's counters.
const BOOTH="ballotdoor25"
const RELAY="relayvote25"
const INK_BLUE=Color("203054")
const OFFICIAL=Color("a2372e")

# Diagnostic controls are local to a single viewing. No lamp repairs, votes,
# collected evidence, dates or results are written back to the case.
var selection=0
var started=0.
var spoken=false
var receipt_targets:Array[Rect2]=[]

func window(s,b):
	if s.mode!="talk" or s.shot!="" or s.key in ["callback","reunion"] or b.get("type","")!="talk":return ""
	if s.chapter=="039" and b.get("huai25",-1)==12 and s.line==1:return "glass"
	if s.chapter=="040" and b.get("huai25",-1)==4 and s.line==3:return "relay"
	if s.chapter=="043" and b.get("huai25",-1)==3 and s.line==1:return "trial"
	if s.chapter=="045" and b.get("huai25",-1)==2 and s.line==1:return "seats"
	if s.chapter=="046" and b.get("huai25",-1)==7 and s.line==0:return "notices"
	return ""

func reset_playback(restored=false):
	selection=0
	started=-3. if restored else .0
	spoken=restored

func switch_track(id):
	var key=window(g.s,g.flow.active())
	if key=="" or g.text_hidden or id not in ["inspect25:1","inspect25:2","inspect25:3"]:return
	g.auto=false
	g.fast=false
	selection=int(id.right(1))
	started=g.flow.char_time
	spoken=false
	g.flow.visible=g.s.quote.length()

func cue():
	if spoken or selection==2 or g.fast:return
	var threshold=.79 if g.cfg.motion else .04
	if g.flow.char_time-started>=threshold:
		g.sound.fx("signal",.28,.89)
		spoken=true

func controls(s,b):
	var k=window(s,b)
	if k=="":return
	var label=["听唱票","看计票屏","两路合放"] if k=="relay" else ["看原景","对席位号","重看亮灯"]
	if k=="trial":label=["看申请","看答复","查签发簿"]
	if k=="seats":label=["查令牌座","看门岗簿","定位席位"]
	if k=="notices":label=["看护理联","查维修号","查托管联"]
	var x=522.
	for i in 3:
		rect(x+i*187.,642.,179.,48.,fade(DEEP,.94))
		tag("inspect25:"+str(i+1),"%d    %s"%[i+1,label[i]],x+i*187.,642.,179.,48.,i+1==selection,21)
	if k=="relay":
		hit("inspect25:1",53,270,328,300)
		hit("inspect25:2",1156,270,403,300)
		hit("inspect25:3",666,234,400,378)
	if k=="seats" and selection==0:
		hit("inspect25:1",123,384,411,210)
		hit("inspect25:2",618,403,419,209)
		hit("inspect25:3",1209,196,381,411)
	# close_caption registers the full-screen advance zone. Install moving
	# paper targets afterwards, using the exact rectangles drawn this frame.
	if k=="notices":
		for j in receipt_targets.size():
			var r=receipt_targets[j]
			hit("inspect25:"+str(j+1),r.position.x,r.position.y,r.size.x,r.size.y)

func riverbank(numbered,restart,t):
	# The curved frieze spans the near half of a ring of 121 seats. Keep
	# the unlit lens on the seventh seat, not at the end of a visible arc.
	var show_id=numbered and selection!=1
	var age=t-started if numbered and selection!=0 else t
	if not g.cfg.motion:age=4.
	var zoom=(1.79+.035*smoothstep(.05,2.47,age)) if show_id else 1.015
	var size=Vector2(W,H)*zoom
	var p=Vector2(W,H)*.5-size*Vector2(.5,.535 if show_id else .50)
	draw_tex("nightvote25",p.x,p.y,size.x,size.y)
	var scale2=size/Vector2(1672.,941.)
	g.draw_set_transform(p,0.,scale2)
	for index in range(-29,30):
		var phi=index*TAU/121.
		var eff=cos(phi)
		var x=836.+785.*sin(phi)
		var y=517.+39.*(1.-eff)
		var on=smoothstep(.17+(index+29)*.027,.34+(index+29)*.027,age) if restart else 1.
		if index==0:on=.0
		var light=Color("ffbf54").lerp(Color("fff4b8"),.75*on)
		g.draw_set_transform(p+Vector2(x,y)*scale2,0.,scale2*Vector2(eff,1.))
		for r in [30,23,16]:
			disc(0,0,r,fade(Color("ffa548"),on*.105))
		dia(0,0,15,Color("835430"))
		dia(0,0,14,Color("ffc978"))
		dia(0,0,12,Color("0f1936"))
		dia(0,0,10,Color("354679").lerp(light,on))
		ln(-5,0,0,-5,Color("91aacb").lerp(Color("ffffff"),on),1.4)
		if show_id and abs(index)<=6:
			var stamp=posmod(index+6,121)+1
			center("%02d"%stamp,-19.,-18.,38.,13,Color("d3e7fe"),"mono")
	g.draw_set_transform(Vector2.ZERO)
	if show_id and not g.text_hidden:
		var q=p+Vector2(836,517)*scale2
		ln(q.x,q.y+31,q.x,q.y+61,MINT,1.7)
		rect(q.x-179,q.y+61,358,49,fade(DEEP,.91))
		center("上午的席位图    /    第七墓园",q.x-179,q.y+94,358,21,MINT,"bold")

func devices(id,r,shade,replay=-1.):
	var dim=shade*Color("abcadf")
	var tim=g.time if g.cfg.motion else 1.29
	g.draw_set_transform(r.position,0.,r.size/Vector2(1860.,846.))
	if id=="northroad25":
		var progress=fposmod(tim*.65,1.)
		if g.cfg.motion:
			ln(1592.,552.,lerpf(1504,1614,progress),678.,fade(shade*SUN,.74*sin(progress*PI)),2.)
		var power=.72+.25*cos(tim*3.)
		disc(1591,545,6,fade(SUN*shade,power))
		ln(223.,483.,292.,483.,MINT*shade,2.)
		for j in 9:
			dia(226.+j*8.,472.,3,PAPER*shade)
		g.draw_set_transform(Vector2.ZERO)
		return
	if id=="verdictbay25":
		# Only the two pieces of published legislation can be read from
		# the walkway. The two hoods expose no names or other case details.
		center("长明厅",126,397,192,22,shade*PAPER,"bold")
		ln(145,413,302,413,GOLD_BAY*shade,1.5)
		center("裁定公报",126,452,192,24,shade*SUN,"heading")
		center("02  /  16",126,489,192,17,shade*MINT,"mono")
		for k in 2:
			var x=1336+300*k
			var c=shade*(SUN if k==0 else MINT)
			ln(x-26,408,x+26,408,c,1.45)
			center("限阅",x-46,388,92,18,c,"bold")
			for phase in 2:
				var f=fposmod(tim*.42+.5*phase,1.)
				circle(x,441,5.+20.*f,fade(c,(1.-f)*.79),1.5)
		g.draw_set_transform(Vector2.ZERO)
		return
	if id=="clerkbay25":
		var advance=replay>=0
		var count=145 if advance else 144
		# Both cards are sealed in the same live register. Only the green
		# one is notched. No branch exposes a name on this public board.
		for i in 2:
			var x=594.+91.7*i
			var green=shade*Color("b6e9cc")
			var body=shade*Color("fff7e9") if not i else green
			rect(x-1.,458.,80.,95.,shade*DEEP)
			rect(x+.6,459.5,76.8,91.,body)
			if i:
				poly([Vector2(x+2.,458.),Vector2(x+20.,458.),Vector2(x+13.,469.)],shade*DEEP)
			for j in 2:ln(x+1.,524.+7.*j,x+77.,524.+7.*j,shade*INK_BLUE,1.75)
			center(["本人","代投"][i],x,508,78,17,shade*INK_BLUE,"bold")
		center("赞成票    /    "+("复核通过" if advance else "待复核"),1415,416,287,21,MINT*shade,"bold")
		center(str(count),1415,482,287,57,SUN*shade,"mono")
		for j in 8:
			var strength=pow(maxf(0.,cos(tim*2.08-j*.82)),6.)
			ln(173,393.+j*15.,257,393.+j*15.,fade(shade*PAPER,.28+.64*strength),1.7)
		for j in 3:
			var r0=10.+fposmod(tim*15.+j*12.,36.)
			circle(1130.,440.,r0,fade(shade*PAPER,.56*(1.-r0/46.)),1.5)
		g.draw_set_transform(Vector2.ZERO)
		return
	if id=="proxyvault25":
		# Nineteen sockets per row. The last fifteen have no assignment.
		rect(852,369,477,36,fade(shade*Color("031018"),.90))
		center("第  17  席",1414,242,248,36,shade*SUN,"heading")
		center("地下二层",43,345,267,21,shade*INK_BLUE,"bold")
		center("影像",1729,380,86,20,shade*INK_BLUE,"bold")
		center("保留",1729,415,86,20,shade*INK_BLUE,"bold")
		center("30 日",1729,450,86,21,shade*INK_BLUE,"bold")
		if replay>=0. and selection==3:
			var phase=smoothstep(.0,.56,replay) if g.cfg.motion else 1.
			for j in range(int(16.*phase)+1):
				var x=741.+31.57*j
				if j==16:circle(x,282.,14.,shade*MINT,2.3)
				else:ln(x-6.,296.,x+5.,296.,shade*DIM,1.8)
		g.draw_set_transform(Vector2.ZERO)
		return
	if id=="rollporch25":
		var late=g.s.get("clock","")=="傍晚"
		var columns=[203.,383.,558.]
		for j in 9:
			var x=columns[j%3]
			var y=356.+floori(j/3.)*79.
			for n in 4:
				var w=63.+16.*sin(6.5*n+j)
				ln(x-w*.5,y-11.+n*7.,x+w*.5,y-11.+n*7.,fade(shade*SUN,.5),1.5)
		if late:
			rect(0,0,1860,846,fade(Color("b95a42"),.22))
			poly([Vector2(0,89),Vector2(1430,846),Vector2(0,846)],fade(Color("172649"),.24))
		# Eroded middle stroke in the name underfoot.
		for j in 3:
			ln(415.-7.*j,706.+10.*j,446.-7.*j,706.+10.*j,fade(shade*DEEP,.43),1.55)
		for x in [415,446]:ln(x,706.,x-14.,726.,fade(shade*DEEP,.45),1.55)
		ln(430.,706.,416.,726.,fade(shade*DEEP,.081),1.4)
		for j in 10:
			var age=fposmod(tim*.177+j*.131,1.)
			var x=fposmod(248.*j+563.*age,1870.)
			var y=386.+317.*age+26.*sin(x*.02)
			ln(x,y,x+6.,y+sin(age*16.)*4.,fade(shade*SUN,.8*sin(age*PI)),2.2)
		g.draw_set_transform(Vector2.ZERO)
		return
	if id=="tideshelf25":
		center("阅览申请",176,472,63,13,shade*INK_BLUE,"bold")
		center("馆藏目录",1450,449,149,24,shade*INK_BLUE,"heading")
		g.draw_set_transform(Vector2.ZERO)
		return
	if id=="quorumbay25":
		for m in 8:
			var spin=tim*.47+TAU*m/8.
			g.draw_arc(Vector2(646,396),123.+6.*m,spin,spin+.41,15,fade(shade*MINT,.54),3.1,true)
			for x in [1519.,1743.]:
				var phase=fposmod(tim*.43+float(m)*.125,1.)
				if x>1700:phase=1.-phase
				var off=12.*cos(m*1.7+phase*4.6)
				circle(x+off,358.+100.*phase,2.+2.*sin(phase*PI),fade(shade*PAPER,.53),1.3)
		var panel=["公文处理    /    07:00 留档","公共保障      单独运行","维护费          等待确认"]
		var ink=SUN
		if replay>=0:
			var line=int(g.s.line)
			var slot=3 if g.flow.active().get("huai25",-1)==10 else selection if line==1 and selection!=0 else 2
			if line==3:panel=["私人询问    /    离线","窗台上的花","公开资料未收录"]
			elif slot==1:panel=["急诊转院    /    昨日副本","申请调派    06 号舱","值班医师已签名"]
			elif slot==2:panel=["测试答复    /    仅供查验","建议准予出车","草稿    ·    未签发"]
			else:
				panel=["正式签发簿    /    只读","测试期间新增    0","无指令送往调车台"]
				ink=MINT
			if not g.text_hidden:
				var marks=int(smoothstep(.01,.61,replay)*22.) if g.cfg.motion else 22
				panel[2]=panel[2].left(marks)
		txt(panel[0],1023,306,22,shade*LIT,"bold")
		ln(1024,328,1337,328,fade(shade*LIT,.57),1.4)
		txt(panel[1],1023,384,30,shade*PAPER,"heading")
		txt(panel[2],1023,432,27,shade*ink,"bold")
		g.draw_set_transform(Vector2.ZERO)
		return
	if id in ["fleetdesk25","fleetout25"]:
		# The heart of the lock stays red even when dispatch is available.
		center("急诊",379,499,62,17,shade*PAPER,"bold")
		if id=="fleetdesk25":
			center("06",1006,348,77,30,shade*INK_BLUE,"mono")
			for x in [702,1007]:
				disc(x,252.,27.,fade(shade*SUN,.08+.07*sin(tim*3.7)))
		center("暂停采购",1337,523,186,19,shade*OFFICIAL,"bold")
		if g.cfg.motion:
			for x in [1578,1700]:
				for j in 6:
					var spin=tim*.97+TAU*j/6.
					g.draw_arc(Vector2(x,338),24.,spin,spin+.39,6,fade(shade*SUN,.58),3.5,true)
		g.draw_set_transform(Vector2.ZERO)
		return
	if id=="huainight25":
		center("夜间收件",818,398,118,21,shade*INK_BLUE,"bold")
		center("呼叫值班",990,398,118,21,shade*INK_BLUE,"bold")
		var ring=.68+.21*sin(tim*2.9)
		circle(1181,504,13.,fade(MINT*shade,ring),2.7)
		g.draw_set_transform(Vector2.ZERO)
		return
	if id in [BOOTH,"nightbooth25"]:
		center("K – 1 7",761,158,338,41,shade*PAPER,"mono")
		if id=="nightbooth25":
			g.draw_set_transform(Vector2.ZERO)
			return
		var frost=0.52+0.21*sin(tim*3.)
		var pending=g.s.get("temp",{}).get("pending","")
		if pending=="maint" or g.s.ev.has("maint"):
			circle(672,423,48.,fade(SUN*shade,frost),2.)
		if pending=="fail" or g.s.ev.has("fail"):
			var position=1083.+fposmod(tim*.81,1.)*126.
			ln(position,380,position,387,shade*Color("b9f9fc"),3.5)
		if pending=="paper" or g.s.ev.has("paper"):
			var v=fposmod(tim*.29,1.)
			var x=1515.-25.*v
			ln(x-16.,392+v*135.,x+16.,392+v*135.,fade(INK_BLUE,.67*sin(v*PI)),2.)
		g.draw_set_transform(Vector2.ZERO)
		return
	center("07",621,564,48,26,OFFICIAL*shade,"mono")
	center("断线",620,595,50,18,INK_BLUE*shade,"bold")
	if replay<0.:
		txt("长明厅    /    首轮计票",1346,420,23,dim,"bold")
		ln(1345,440,1727,440,fade(dim,.69),1.6)
		txt("赞成",1352,501,29,MINT*shade,"bold")
		txt("61",1427,503,42,PAPER*shade,"mono")
		txt("反对",1557,501,29,SUN*shade,"bold")
		txt("60",1630,503,42,PAPER*shade,"mono")
	else:
		txt("离线回放    /    第七墓园席",1339,426,24,dim,"bold")
		ln(1338,441,1721,441,fade(dim,.61),1.6)
		if selection==1:txt("计票屏暂停",1340,504,32,shade*PALE)
		elif replay<.79:txt("等待主控指令",1340,504,32,shade*PALE)
		else:
			txt("赞成",1344,505,42,shade*MINT,"heading")
			txt("23:58:41",1484,503,34,shade*PAPER,"mono")
		signal_split(replay,shade)
	g.draw_set_transform(Vector2.ZERO)

func signal_split(t,shade):
	var u=smoothstep(.05,.79,t)
	var paths=[
		[Vector2(880,349),Vector2(840,332),Vector2(828,301),Vector2(792,280),Vector2(348,280),Vector2(317,316)],
		[Vector2(1143,353),Vector2(1174,337),Vector2(1188,307),Vector2(1229,280),Vector2(1605,280),Vector2(1645,309)]]
	for j in 2:
		if selection==2-j:continue
		var list=paths[j]
		var index=clampf(u*5.,.0,4.9999)
		var beam=shade*Color("ddfbfd")
		for i in 5:
			if i>index:break
			var a=list[i]
			var b=a.lerp(list[i+1],minf(index-i,1.))
			ln(a.x,a.y,b.x,b.y,fade(beam,.84),4.)
			if i==floori(index):disc(b.x,b.y,6.,beam)
	if t>=.79:
		var pulse=1.-smoothstep(.79,1.72,t)
		if selection!=2:circle(140,448,66+12*pulse,fade(MINT*shade,.73+pulse*.22),3.5)
		for j in 2:
			if selection==2-j:continue
			var x=367. if j==0 else 1493.
			rect(x-164.,553.,328,48,fade(DEEP,.92))
			center(("播音台" if j==0 else "计票屏")+"    /    指令  121",x-164.,585.,328,22,shade*MINT,"bold")

func extract(plate,fx,fy,z,target_y=.43,replay=-1.):
	var size=g.tex(plate).get_size()
	var wh=size*maxf(W/size.x,H/size.y)*z
	var top=(Vector2(W*.5,H*target_y)-wh*Vector2(fx,fy)).clamp(Vector2(W,H)-wh,Vector2.ZERO)
	var area=Rect2(top,wh)
	draw_tex(plate,top.x,top.y,wh.x,wh.y)
	if plate=="nightseal25":
		g.stage.room_fx(plate,area)
		return
	devices(plate,area,Color.WHITE,replay)

var coach_uv=PackedVector2Array()
var coach_points=PackedVector2Array()
func depart(t):
	var dt=clampf((t-.44)/2.54,0.,1.) if g.cfg.motion and started>=0. else 1.
	# A rigid body accelerating along its actual guide rail, behind the
	# stationary mullion. The projection switches off as the clamps release.
	var wh=Vector2(1860.,846.)
	var factor=1.103
	var origin=Vector2(800,408)-Vector2(871.+smoothstep(.0,.93,dt)*106.,364.)*factor
	var view=Rect2(origin,wh*factor)
	draw_tex("fleetout25",origin.x,origin.y,view.size.x,view.size.y)
	devices("fleetout25",view,Color.WHITE)
	if dt>=1.:return
	if coach_points.is_empty():
		var pts=[226,382,229,361,241,337,261,315,274,297,301,289,340,275,408,265,661,263,687,242,723,242,738,263,951,263,973,244,1013,244,1031,263,1114,264,1207,284,1301,302,1360,319,1420,340,1472,359,1495,376,1490,385,1466,399,1392,412,1258,429,1224,432,1214,442,1177,452,1159,452,1141,439,685,439,658,452,551,452,533,439,422,438,403,453,306,453,273,440,244,419,231,402]
		for j in range(0,pts.size(),2):
			coach_points.append(Vector2(pts[j],pts[j+1]))
			coach_uv.append(coach_points[-1]/wh)
	var xoff=dt*dt*1650.
	g.draw_set_transform(origin+Vector2(xoff*factor,0.),0.,Vector2.ONE*factor)
	g.draw_polygon(coach_points,PackedColorArray([Color.WHITE]),coach_uv,g.tex("fleetdesk25"))
	image_part("fleetdesk25",Rect2(1220,300,6,129),Rect2(1227,300,15,129))
	# The next cradle remains visible through the glazing as 06 leaves.
	center("06",1006,348,77,30,INK_BLUE,"mono")
	for x in [702,1007]:disc(x,252.,29.,fade(SUN,.12+.08*sin(10.*t)))
	g.draw_set_transform(origin,0.,Vector2.ONE*factor)
	ln(1264,237,1264,456,Color("846340"),3.3)
	ln(1265,237,1265,456,SUN,1.2)
	g.draw_set_transform(Vector2.ZERO)

func watch(s,part,i,t):
	var pump=s.flags.get("042.watch",0)==1
	var reported=part==12
	var on_air=part==11 and i in [3,5]
	var u=smoothstep(.02,.59,t) if g.cfg.motion else 1.
	if pump:
		extract("fleetout25",.867,.385,1.48+.032*u,.416)
		rect(111.,190.,691.,374.,fade(DEEP,.93))
		txt("供水站    /    出水压力",158,261,22,LIT,"bold")
		txt("02.01    00:00",506,261,21,MINT,"mono")
		var elapsed=g.time if g.cfg.motion else 1.
		ln(161,382,748,382,fade(MINT,.49),1.4)
		for k in 118:
			var x=161.+5.*k
			var v=k*.27-elapsed*2.8
			var y=382.+sin(v)*3.1+sin(v*.35)*6.7
			if k>0:ln(x-4.,y,x,y,fade(MINT,.96),2.)
		txt("泵组运行正常" if not reported else "已向交接室发送实测值",158,499,27,PAPER,"heading")
		if not g.text_hidden:
			txt("礼厅直播    ·    "+("靳平" if on_air else "公职系统" if s.who=="s" else "已接通"),161,539,18,PALE)
	else:
		photo("handover25",Rect2(0,0,W,H))
		txt("本地接任簿",812,309,24,LIT,"bold")
		txt("02.01    00:00",1197,310,22,MINT,"mono")
		ln(812,344,1396,344,fade(MINT,.41))
		txt("就职书",813,405,26,PALE,"heading")
		txt("未收件",1031,405,31,SUN,"heading")
		txt("签章状态",813,469,26,PALE,"heading")
		txt("原办公室代守",1031,469,29,MINT,"heading")
		if not g.text_hidden:
			txt("00:11    供水站回报    /    水压正常" if reported else "礼厅直播    /    "+("靳平" if on_air else "交接现场"),814,541,20,PALE)

func scene(s,b,house):
	if s.mode!="talk" or s.key in ["reunion","callback"] or s.shot!="":return false
	var i=int(s.line)
	var part=int(b.huai25)
	var t=g.flow.char_time if g.cfg.motion else 2.9
	var u=smoothstep(.02,2.47,t)
	if s.chapter=="050":
		if part==2 and s.temp.get("pending","") in ["roster","route"]:
			restricted_view(s.temp.pending=="roster",t,0 if i==0 and started>=0 else 1)
			return true
		if part in [3,4] and s.who=="n":
			restricted_view(true,t,3 if part==4 else 2 if i>0 else 1)
			return true
		if part in [2,10] and b.type=="field" and i==0:
			for e in b.spots:
				if s.dialogue==e.lines:
					extract(house,e.at[0],e.at[1],1.65+.13*u,.45)
					return true
		if part in [0,5] and i==0:
			extract(house,.34+.11*u,.505,1.17+.057*u)
			return true
		if part==5 and s.who=="芙蕾·瑟恩":
			g.stage.ambient_frame(s.bg,true)
			g.stage.portrait(s.who,s.mood,639,true,1.026 if i<5 else 1.146,930)
			return true
		if part==9 and i in [0,4]:
			extract("northroad25",.85 if i==4 else .39,.59,1.81+.14*u if i else 1.01+.067*u)
			return true
		if part==11 and s.flags.has("050.north_wait25") and s.after=="next":
			var which=int(s.flags["050.north_wait25"])
			g.stage.ambient_frame(s.bg,true)
			g.stage.portrait(s.who,s.mood,1154,true,1.06,928)
			rect(129,256,534,212,fade(DEEP,.92))
			txt("工务回执    /    第七墓园北道",161,308,23,MINT,"bold")
			ln(161,328,631,328,LINE)
			txt("候修灯号",161,400,24,PALE)
			right("%02d    %02d"%[floori(which/100.),which%100],325,410,296,48,SUN,"mono")
			return true
		if part==14 or part==25 and i==4:
			var n=i if part==14 else 7
			g.stage.directing.homepass(n,t)
			if n in [1,6] and not g.text_hidden:admission(n==6,t)
			return true
		if part==20 and i in [0,1,7] or part==25 and i in [0,3]:
			var wide=part==20 and i==0
			var bill=part==25 and i==3
			extract("nightseal25",.574 if wide else .866 if bill else .169,.533 if not wide else .494,(1.05 if wide else 2.78)+.069*u,.445)
			return true
		if part==21 and i==0:
			for entry in b.spots:
				if s.dialogue==entry.lines:
					extract("nightseal25",entry.at[0],entry.at[1],1.79+.073*u,.442)
					return true
		if part==25 and i==1 and not g.stage.portrait_info(s.who,s.mood).is_empty():
			g.stage.ambient_frame(s.bg,true)
			g.stage.portrait(s.who,s.mood,868,true,1.071,930)
			return true
	if s.chapter=="049":
		if part==0 and i in [1,7]:
			if i==1:extract("clerkbay25",.366,.57,2.7+.18*u)
			else:extract("clerkbay25",.836,.51,2.21+.09*u)
			return true
		if b.type=="field" and i==0:
			for o in b.spots:
				if s.dialogue==o.lines:
					extract(house,o.at[0],o.at[1],1.77+.11*u,.42)
					return true
		if part==3 and i==0:
			g.stage.ambient_frame(s.bg)
			g.stage.portrait("乔蓁","focus",983.-36.*u,false,.83+.057*u,904)
			return true
		if part==5 and s.dialogue==b.done and i in [0,1,3]:
			if i==1:extract("clerkbay25",.848,.5,2.11+.16*u,.456,1.)
			elif i==0:cast_vote(t)
			else:issue_receipt(t)
			return true
		if part==16 and i in [0,4]:
			photo("westwindow25",Rect2(0,0,W,H),Color.WHITE,1.17-.086*u if not i else 1.25+.055*u,Vector2(.04 if not i else .87,.37))
			if not i:g.stage.portrait("冉拂","focus",337.+u*83,false,.79+.078*u,869)
			return true
	if s.who in ["议长","书记员","工务会计","托管经理"]:
		g.stage.ambient_frame(s.bg,true)
		g.stage.portrait(s.who,s.mood,{"议长":578,"书记员":801,"工务会计":984,"托管经理":1013}[s.who],true,1.057,934)
		return true
	if s.chapter in ["047","048"]:
		if b.type=="field" and i==0 and s.who not in ["申请人","靳平"]:
			for item in b.spots:
				if s.dialogue==item.lines:
					extract(house,item.at[0],item.at[1],1.69+.16*u)
					return true
		if s.chapter=="047" and part==7 and i==1:return false
		if s.who in ["托管代办","申请人","托管经理"]:
			g.stage.ambient_frame(s.bg,true)
			g.stage.portrait(s.who,s.mood,587 if s.who=="托管代办" else 816,true,1.04,935)
			return true
	if s.chapter=="046":
		if part in [6,7,11] and i==0 or part==11 and i in [1,4]:
			stone(part,i,t)
			return true
		if part==4 and s.dialogue==b.done and i==0:
			var wh=Vector2(1860,846)*1.141
			var top=Vector2(W-wh.x,-89.)
			draw_tex("northforum25",top.x,top.y,wh.x,wh.y)
			g.cases.writ.gate().devices("northforum25",Rect2(top,wh),Color.WHITE)
			return true
		if part==0 and i in [0,8] or part==2 and i in [0,4]:
			var detail=1.185+.12*u if i==0 else 2.146+.135*u
			var aim=Vector2(.443,.633) if i!=4 else Vector2(.741,.512)
			var wh=Vector2(1860,846)*1.065*detail
			var top=(Vector2(800.,379.)-wh*aim).clamp(Vector2(W,H)-wh,Vector2.ZERO)
			draw_tex("northforum25",top.x,top.y,wh.x,wh.y)
			g.cases.writ.gate().devices("northforum25",Rect2(top,wh),Color.WHITE)
			return true
		if b.type=="field" and i==0:
			for e in b.spots:
				if s.dialogue==e.lines:
					var wh=Vector2(1860,846)*(1.82+.13*u)
					var top=(Vector2(800.,374.)-wh*Vector2(e.at[0],e.at[1])).clamp(Vector2(W,H)-wh,Vector2.ZERO)
					draw_tex(house,top.x,top.y,wh.x,wh.y)
					g.cases.writ.gate().devices(house,Rect2(top,wh),Color.WHITE)
					return true
		if part==7 and i==3:
			g.stage.directing.draw_cel("westrail25",.298,.526,1.176+.202*u,.45)
			return true
		if part==9 and i==2:
			g.stage.ambient_frame(s.bg)
			g.cases.writ.gate().icon(2,237.+977.*u,739.-46.*u,268.-55.*u)
			return true
	if s.chapter=="045":
		if part==0 and i in [0,1,5] or part==13 and i==0:
			if part==13:
				extract("rollporch25",.673,.44,1.43+.074*u)
				g.stage.portrait("芙蕾·瑟恩","focus",1018,false,.858,923)
			elif i==1:extract("rollporch25",.21,.751,2.41+.19*u,.423)
			elif i==5:extract("rollporch25",.43+.069*u,.573,1.55,.463)
			else:extract("rollporch25",.665-.13*u,.401,1.27-.13*u)
			return true
		if part==2 and i in [0,1,5]:
			if i==0:extract("proxyvault25",.175+.22*u,.49,1.42-.26*u)
			elif i==5:extract("proxyvault25",.274,.559,3.17+.34*u,.458)
			else:
				var k=selection
				var page_t=maxf(.0,t-started)
				var f=smoothstep(.01,.81,page_t) if g.cfg.motion else 1.
				extract("proxyvault25",[.634,.285,.549,.724][k],[.5,.583,.556,.397][k],[1.,2.81,2.27,1.65][k]+(.06*f if k>0 else .0),.46,page_t)
			return true
		if part==3 and b.type=="field" and i==0:
			for e in b.spots:
				if s.dialogue==e.lines:
					extract("proxyvault25",e.at[0],e.at[1],1.99+.13*u,.426)
					return true
		if part==8 and i==0:
			g.stage.ambient_frame(s.bg)
			g.stage.portrait("韩砚珠","calm",571,true,.97+.046*u,943)
			return true
		if part==9 and i==0:
			g.stage.directing.draw_cel("rollporch25",.864,.704,1.437+.108*u,.515)
			return true
		if part==13 and i==4:
			g.stage.directing.draw_cel("winterinn",.544,.416,1.48-.284*u,.42)
			return true
		if s.who in ["b","j"] and s.other in ["简卓","韩砚珠","蔺霁","应棠"]:
			g.stage.ambient_frame(s.bg,true)
			g.stage.portrait(s.who,s.mood,625 if s.who=="b" else 989,true,1.086,935)
			return true
	if s.chapter=="043":
		if part==0 and i==0:
			extract("quorumbay25",.24,.511,1.216-.115*u)
			return true
		if part==0 and i==5:
			extract("quorumbay25",.124,.561,2.41+.19*u,.479)
			return true
		if part==3 and i in [0,1,3]:
			extract("quorumbay25",.59,.422,1.552,.43,maxf(.0,t-started))
			return true
		if part==4 and i in [0,2,5] or part==6 and i==2:
			extract("tideshelf25",.566 if i==0 else .388,.547,1.179+.083*u if i==0 else 2.051+.145*u,.413)
			return true
		if part in [1,5] and b.type=="field" and i==0:
			for e in b.spots:
				if s.dialogue==e.lines:
					extract(house,e.at[0],e.at[1],1.48+.081*u,.443)
					return true
		if part==10 and i==0:
			extract("quorumbay25",.59,.422,1.227,.443,3.)
			return true
	if s.chapter=="042":
		if part in [11,12]:
			watch(s,part,i,t)
			return true
		if part==6 and b.done==s.dialogue:
			if i==0:
				depart(t)
				return true
			if i==3:
				extract("fleetout25",.472,.489,1.22+.12*u,.518)
				return true
		if part==4 and i in [0,5]:
			extract("fleetdesk25",.50 if i==0 else .755,.431 if i==0 else .623,1.02+.053*u if i==0 else 1.68+.22*u)
			return true
		if part==5 and b.type=="field" and i==0:
			for e in b.spots:
				if s.dialogue==e.lines:
					extract("fleetdesk25",e.at[0],e.at[1],1.77+.22*u,.468)
					return true
		if part==0 and i in [0,1,5,7,8]:
			g.stage.directing.draw_cel("mandatewing",.626,.545,1.12+.08*u if i in [0,1] else 1.68+.054*u,.47)
			return true
	if s.chapter=="041":
		if part==2 and b.type=="field" and s.dialogue==b.spots[3].lines:
			g.stage.directing.draw_cel("jammed25",.368,.776,1.24+.03*u if i==0 else 2.53+.109*u,.459)
			return true
		if part==5:
			if i==0:
				extract("nightbooth25",.616,.642,1.26+.128*u,.52)
				return true
			if i==2:
				g.stage.directing.draw_cel("presswheel25",.465,.506,1.008+.076*u,.45)
				return true
			if i==4:
				g.stage.directing.draw_cel("presswheel25",.391,.638,1.843+.08*u,.425)
				return true
		if part in [4,8] and s.who=="n" and i>0:
			g.stage.ambient_frame(s.bg,true)
			if not g.stage.channels:g.stage.channels=preload("res://world/channels.gd").new(g)
			g.stage.channels.draw_link(b.channel[0],s)
			return true
	if b.type=="field" and house in [RELAY,BOOTH] and i==0:
		for e in b.spots:
			if s.dialogue==e.get("lines",[]):
				var z=2.39 if e.id in ["wax","service","paper"] else 1.72
				extract(house,e.at[0],e.at[1],z+.08*u,.465)
				return true
	if s.chapter=="040" and part==4 and i==3:
		extract(RELAY,.5,.485,1.00,.49,maxf(.0,t-started) if g.cfg.motion else 2.9)
		return true
	if s.chapter=="039" and part==12 and i in [0,1,9]:
		riverbank(i!=0,i==0 or i==1 and selection==3,t)
		return true
	if s.chapter=="040" and part==4 and i==4:
		extract(RELAY,.363,.6,2.219+.063*u)
		return true
	if s.chapter=="040" and part==7 and i==4:
		extract(BOOTH,.226,.746,2.076+.098*u,.54)
		return true
	if s.chapter=="039" and part==11 and i==0:
		extract(BOOTH,.476,.5,1.17-.134*u,.5)
		return true
	if s.who in ["冉拂","桑筠","谢闻章","乔蓁","靳平","典礼官","旧礼官","洗衣工","邵律师","法官","清算员","简卓","应棠","詹瑛","韩砚珠","蔺霁","家属会周姨","老访客","警员","现场引导"]:
		g.stage.ambient_frame(s.bg,true)
		var focus={"桑筠":602,"谢闻章":977,"乔蓁":683,"靳平":971,"典礼官":553,"洗衣工":998,"旧礼官":634}.get(s.who,844)
		if s.chapter=="044":focus={"邵律师":524,"法官":796,"清算员":1012,"冉拂":960}.get(s.who,focus)
		focus={"简卓":568,"应棠":828,"詹瑛":1034,"韩砚珠":599,"蔺霁":789,"家属会周姨":1031,"老访客":569,"警员":816,"现场引导":1013}.get(s.who,focus)
		g.stage.portrait(s.who,s.mood,focus,true,1.078 if part in [1,4,6] else 1.016,928)
		return true
	return false

const GOLD_BAY=Color("d6a668")
func restricted_view(roster,t,phase):
	var u=smoothstep(.0,.44,t) if phase==0 else 1.
	var x=1636. if roster else 1336.
	extract("verdictbay25",x/1860.,.511,3.54+.16*u,.47)
	var light=smoothstep(.04,.32,t) if phase==0 else 1.
	if phase==2:light=1.-smoothstep(.14,1.23,t)
	if phase==3:light=0.
	for side in [-1,1]:
		var edge=800.+side*lerpf(815.,477.,u)
		var color=Color("0f2b39")
		rect(0 if side<0 else edge,0,maxf(0.,800.-absf(edge-800.)),H,fade(color,.93))
		ln(edge,0,edge,H,GOLD_BAY,3.)
		for k in 6:ln(edge+side*(11+k*13),0,edge+side*(11+k*13),H,fade(MINT,.18),3.)
	rect(360,168,880,452,fade(DEEP,.971))
	corner(360,168,880,452,GOLD_BAY,39,2.)
	txt("限阅席    /    已核对调阅许可",419,239,25,MINT,"bold")
	ln(419,267,1181,267,LINE)
	if not g.text_hidden:
		if roster:
			txt("H-19    /    报名原件",419,330,27,PAPER,"heading")
			txt("姓名",419,430,25,PALE)
			if light>0.:txt("白栩",674,439,44,fade(SUN,light),"heading")
			if light<1.:rect(677,397,152,45,fade(LINE,1.-light))
			txt("本人签收",419,538,25,PALE)
			ln(674,548,1154,548,LINE,2)
		else:
			txt("代维费    /    H-19",419,330,27,PAPER,"heading")
			for j in 3:
				var xx=481.+315.*j
				if j<2:g.draw_dashed_line(Vector2(xx+30,437),Vector2(xx+288,437),MINT if not j else LINE,2.,8.)
				circle(xx,437,14,MINT if j<2 else SUN,2.)
				if j<2:disc(xx,437,9,MINT)
				center(["槐安发件","首站已转发","深井"][j],xx-111,502,222,24,PAPER,"bold")
				center(["01.22","02.15 槐安收到回执","尚无签收记录"][j],xx-134,551,268,22,MINT if j<2 else SUN)
		if phase>=2:center("已收起    /    姓名待核",359,588,882,20,fade(SUN,1.-light))

func pass_caption(s,b,sz):
	if s.who!="n" or not (b.get("huai25",-1)==14 or b.get("huai25",-1)==25 and s.line==4):return false
	# Keep wrist projection and fingers clear even at the largest text size.
	gradient(0,577,778,136,fade(DEEP,.0),fade(DEEP,.96))
	rect(0,713,778,187,fade(DEEP,.96))
	for j in 19:
		var alpha=.96*(1.-float(j)/18.)
		gradient(778.+j*8.,577,8.1,136,fade(DEEP,.0),fade(DEEP,alpha))
		rect(778.+j*8.,713,8.1,187,fade(DEEP,alpha))
	para(s.quote,99,725,657,sz,38,PAPER,"serif",3,int(g.flow.visible))
	if g.flow.visible>=s.quote.length():dia(773,805,6,MINT,false)
	return true

func admission(agree,t):
	var u=smoothstep(.06,1.19,t)
	var pin=g.stage.directing.at(1038.4/1672.,755.1/941.)
	var edge=pin.x-127.
	var tone=MINT if agree else SUN
	var beam=fade(tone,.56)
	ln(edge,pin.y-30,pin.x-48,pin.y-30,beam,1.75)
	ln(pin.x-48,pin.y-30,pin.x-36,pin.y-17,beam,1.75)
	dia(edge,pin.y-30,4,tone)
	gradient(edge-691,pin.y-313,689,299,fade(DEEP,.96),fade(Color("0d2337"),.87))
	ln(edge-691,pin.y-313,edge,pin.y-313,tone,2.)
	txt("望津    /    住宅通行签",edge-656,pin.y-261,24,PAPER,"heading")
	right("已续用" if agree else "今晚到期",edge-250,pin.y-261,210,23,tone,"bold")
	ln(edge-655,pin.y-231,edge-39,pin.y-231,LINE)
	for j in 2:
		var p=Vector2(edge-570.+j*279.-(52.*u if agree and not j else 0.),pin.y-158.)
		var col=MINT if j==0 else tone
		circle(p.x,p.y,30.,fade(col,.79),2.)
		circle(p.x,p.y,39.,fade(col,.26),1.5)
		dia(p.x,p.y,11,col,j==0 or agree)
		txt(["纪行舟","白序"][j],p.x+63,p.y-2,25,PAPER,"heading")
		txt("本人住所" if not j else "来访许可",p.x+63,p.y+31,20,col)
	if agree:
		var x=edge-380.-30.*u
		for j in 3:dia(x+20*j,pin.y-158,3.5,fade(MINT,.42+.18*j))
	txt("来访仍须本人核验    ·    白序可随时撤回" if agree else "等待白序确认",edge-656,pin.y-54,21,PALE)

func issue_receipt(t):
	# The voter's copy rises on her own side of the slot. Never display it
	# on the public tally. This insert comes after the ballot has gone in.
	var u=smoothstep(.13,1.28,t)
	photo("mandateseats",Rect2(0,0,W,H),Color("7a91a5"),1.57,Vector2(.42,.23))
	gradient(0,0,W,H,fade(DEEP,.21),fade(DEEP,.76))
	poly([Vector2(257,707),Vector2(371,522),Vector2(1229,522),Vector2(1343,707)],Color("be9358"))
	rect(257,705,1086,140,Color("143a44"))
	rect(387,570,826,41,DEEP)
	var top=561.-359.*u
	rect(456,top,688,596.-top,Color("ebf4de"))
	for j in 2:ln(456,top+24+j*8,1144,top+24+j*8,INK_BLUE,3.)
	if top+107.<596.:
		center("名册厅    /    投票人留存联",456,top+94,688,29,INK_BLUE,"bold")
	if top+183.<596.:
		ln(490,top+117,1110,top+117,fade(INK_BLUE,.4),2.)
		txt("席位",526,top+168,25,INK_BLUE)
		txt("秦绍川",736,top+168,29,INK_BLUE,"heading")
	if top+268.<596.:
		txt("投票人",526,top+247,25,INK_BLUE)
		txt("乔蓁",736,top+247,37,INK_BLUE,"heading")
	if top+337.<596.:txt("11843.02.15",526,top+326,22,INK_BLUE,"mono")
	ln(407,598,1193,598,MINT,5.)

func cast_vote(t):
	# Slide light across the slot in its actual plane. A small camera
	# push on the wide shot keeps her hand, sleeve and ballot together.
	var u=smoothstep(.0,2.2,t)
	var wh=Vector2(W,H)*(1.008+.036*u)
	var pos=Vector2(-12.*u,-4.-19.*u)
	draw_tex("lastballot25",pos.x,pos.y,wh.x,wh.y)
	g.draw_set_transform(pos,0.,wh/Vector2(1672.,941.))
	var x=lerpf(229.,664.,smoothstep(.12,1.82,t)) if g.cfg.motion else 507.
	var power=sin(PI*smoothstep(.0,2.08,t)) if g.cfg.motion else .28
	for q in [13.,9.,5.,2.]:
		ln(x-18.,720.,x+18.,720.,fade(MINT,.46*power),q)
	ln(x-16.,720.,x+16.,720.,fade(PAPER,power),2.)
	g.draw_set_transform(Vector2.ZERO)

func stone(part,i,t):
	receipt_targets.clear()
	var brought=g.s.flags.get("046.marker",1)==0
	var view=selection if part==7 else 0
	var near=1. if view else .0
	var z=1.+near*.26+.025*smoothstep(.0,3.4,t)
	var pos=Vector2(-69.*near,-21.*near)
	var wh=Vector2(1600,900)*z
	draw_tex("stoneproof25",pos.x,pos.y,wh.x,wh.y)
	g.draw_set_transform(pos,.0,wh/Vector2(1672,941))
	var title=["我的爱人" if brought else "护理    07","公共维修","人格托管"]
	for j in 3:
		var x=166.+(j%2)*297.
		var y=163.+floori(j*.5)*192.
		if j==2:x+=145.
		if part==11:
			rect(x,y,261.,165.,fade(PAPER,.10))
			continue
		if part==6 and j>0:continue
		var active=view==j+1
		if part==7 and not g.text_hidden:
			var k="inspect25:"+str(j+1)
			var xy=pos+Vector2(x,y)*wh/Vector2(1672,941)
			receipt_targets.append(Rect2(xy,Vector2(260.,165.)*wh/Vector2(1672.,941.)))
			if over(k):active=true
		var slip=Color("fff2d2") if view==0 or active else Color("ccb999")
		var ink=Color("5c3d34") if j==0 else Color("183949")
		rect(x+7,y+10,260,165,fade(DEEP,.27))
		rect(x,y,260,165,slip)
		rect(x+78,y-7,108,15,fade(Color("d5a969"),.82))
		if active:frame(x-3,y-3,266,171,MINT,3.)
		txt(title[j],x+20,y+49,23,ink,"heading")
		ln(x+19,y+63,x+240,y+63,fade(ink,.47),1.5)
		center(["97 天","G-462","G-462"][j],x+9,y+109,241,30,ink,"bold")
		center(["退回三天","西坡扶手","季度公示"][j],x+6,y+144,248,20,ink)
	g.draw_set_transform(Vector2.ZERO)

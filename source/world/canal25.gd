extends "res://ui/ink.gd"
# The station, repair counter and two measurement tables share room
# coordinates with the field view, even when the camera is on an insert.
const PUMP=[0,2,7,9,5,1,0,0,0,1,6,4,2,1,0,0,0,0]
const TOP=Color("f4d999")
const CYAN=Color("76e9f1")
const DEPOT=Color("101e38")
const RECORDS={
	"bus00":["轮椅托板","现场复测","开放已测位置"],
	"bus01":["换乘坡","现场改道","新指引已亮"],
	"bus10":["昨晚  /  夜校","接车回执","已核到站记录"],
	"bus11":["昨晚  /  末班","座位复核","六人　货舱两件"],
	"a01":["临时接送","暖棚  →  公房","到站交接"]
}

func line_graph(series,x,y,dx,dy,skip,ink):
	var points=PackedVector2Array()
	for j in range(skip,series.size()):
		var a=Vector2(x+(j-skip)*dx,y-series[j]*dy)
		points.append(a)
		if j in [3,10]:disc(a.x,a.y,3.,ink)
	g.draw_polyline(points,ink,2.2,true)

func pumps(shade,query,sec):
	var original=query!="v5out"
	for j in 2:
		var x=315+j*866
		var copy=j==0 and not original
		center(("三号泵   /   原片" if original else "调度   /   邻区") if not j else "转接签   /   当班工单",x,464,347,20,shade*LIT,"bold")
		if not j:
			line_graph(PUMP,x+33,526,16.7,5.4,3 if copy else 0,shade*(TOP if copy else CYAN))
			txt("NC-305-17",x+126,550,16,shade*PAPER,"mono")
		else:
			ln(x+36,479,x+316,479,LINE,1.35)
			txt("旧巷  /  旁路",x+40,512,25,shade*PAPER,"bold")
			right("回查  ＿＿",x+164,512,144,21,shade*TOP)
			center("短时排水    用后封隔",x,546,350,17,shade*LIT)
	if not original:
		# The middle station projects the retained scan over the sample rack.
		var y=421.+66.*smoothstep(.01,1.,sec)
		ln(854,y,1014,y,shade*TOP,2.4)
		rect(734,246,392,159,fade(DEPOT,.97))
		center("调度留存  /  邻区   NC-305-17",734,281,392,21,shade*TOP,"bold")
		for j in 3:ln(770+18*j,344,771+18*j,379,shade*PALE,2.)
		line_graph(PUMP,824,379,18.,7.5,3,shade*TOP)
		ln(774,379,1088,379,shade*LINE,1.)

func retest(shade,query,sec):
	# The wet surface seen today must never overwrite the dry steps on 3/5.
	center("03.05    /    最早水线",345,518,323,21,shade*LIT,"bold")
	for j in 3:
		var x=405+102*j
		disc(x,551,9.,shade*(CYAN if not j else PAPER))
		if j<2:ln(x+14,551,x+89,551,shade*CYAN,1.4)
		center(["旧槽","墙根","门内"][j],x-48,592,96,19,shade*PAPER)
	center("旧槽    /    旁路加压时",1194,516,325,19,shade*LIT,"bold")
	for j in 2:
		var y=545+40*j
		var col=shade*(TOP if not j else CYAN)
		txt("封隔前" if not j else "封隔后",1217,y+6,19,col)
		line_graph([0,0,2,4,4,4,4,4] if not j else [0,0,0,0,0,0,0,0],1310,y+7,26.,4.,0,col)
	if query=="v5tag":
		rect(725,232,409,190,fade(DEPOT,.95))
		for j in 3:
			var y=291.+j*48.
			var series=[0,0,1,5,7,2,0,0,0,0,0,0,0]
			if j>0:series[9]=3
			txt(["饮用水","旁路留样","墙面残留"][j],751,y-3,20,shade*PAPER)
			line_graph(series,869.,y,18.,4.7,0,shade*(CYAN if j!=1 else TOP))
		var x=870.+117.*smoothstep(.0,1.36,sec)
		ln(x,515,x,570,shade*LIT,2.)
		for j in 3:disc(871+58*j,578,3.,shade*TOP)

func shop(shade,b,query):
	var public_record=b.get("canal25","")=="a10"
	var accepted=int(b.get("shore25",-1))==3 or (g.s.mode=="talk" and b.has("hit") and b.hit==g.s.get("dialogue",[]))
	var title="换锁申请" if public_record else "临住申请"
	var count=("撤回换锁单" if accepted else "申报  10 户") if public_record else "借住  2 晚"
	center(title,1250,377,278,22,shade*LIT)
	ln(1281,395,1498,395,shade*LINE,1.45)
	center(count,1248,441,282,26,shade*TOP,"bold")
	center(("暂停清空" if accepted else "等候核对") if public_record else "保留租约",1248,473,282,18,shade*CYAN)
	if public_record:
		# Surface projection from the register on the left end of the counter.
		rect(406,342,263,145,shade*Color("1d3140"))
		center("社区留档",412,378,250,18,shade*CYAN)
		center("申请  3   /   撤回  1",411,423,252,23,shade*PAPER,"bold")
		center("签名仅本人可见",411,465,252,16,shade*LIT)
	else:
		for i in 2:ln(274+6*i,460,268+6*i,475,shade*CYAN,3.)
	var source=cached_label(query)
	if source!="":
		rect(748,306,370,91,fade(DEPOT,.95))
		center(source,748,363,370,23,shade*PAPER,"bold")
		ln(931,398,931,437,shade*TOP,1.75)

func cached_label(query):
	if query=="v5load":return "入户  2 户    /    门钥已还"
	if query=="v5borrow":return "机主签认    /    同意续借"
	return ""

func occluder(path,shade):
	var contour=PackedVector2Array()
	var uv=PackedVector2Array()
	for v in path:
		var p=Vector2(v[0],v[1])
		contour.append(p)
		uv.append(p/Vector2(1860.,846.))
	g.draw_colored_polygon(contour,shade,uv,g.tex("quayshuttle25"))

func quay(shade,s,b,branch,query,sec):
	var active=b.get("shore25",0)==3
	var replay=branch in ["bus10","bus11"]
	var plate=RECORDS.get(branch,RECORDS.a01)
	var hour=g.flow.char_time if g.cfg.motion else 3.2
	var drive=active and (not replay or branch=="bus11")
	var dt=clampf(hour-.41,.0,2.) if drive else .0
	var x=24.-390.*dt*dt
	if x> -1090.:
		var body=shade*(Color("afcbdf") if replay else Color.WHITE)
		draw_tex("northcoach25",x,166,1062,442,body)
		for j in 3:
			var h=x+215.+j*313.
			gradient(h-69.,512.,138.,24.,fade(CYAN,.56),fade(CYAN,.0))
		occluder([[273,553],[280,411],[287,372],[301,365],[311,353],[344,352],[357,364],[366,367],[392,455],[390,551]],shade)
		occluder([[785,507],[785,449],[799,437],[871,437],[876,408],[926,407],[925,437],[989,437],[1003,452],[1002,511],[934,514],[935,543],[856,543],[856,515]],shade)
	center(plate[0],1243,325,274,21,shade*LIT,"bold")
	ln(1267,342,1495,342,shade*LINE,1.42)
	center(plate[2] if active else plate[1],1244,392,272,26,shade*TOP,"heading")
	for j in 7:
		var n=int(fposmod(sec*3.,7.)) if g.cfg.motion else 3
		ln(1292+j*26,408,1309+j*26,408,shade*(CYAN if n==j else PALE),2.)
	if query=="v5vest" or query=="v5ent":
		var gate=query=="v5ent"
		var focus=900 if gate else 344
		rect(focus-176,249,352,116,fade(DEPOT,.94))
		center("老人本人签名" if gate else "归队倒计时",focus-174,291,348,20,shade*LIT)
		center("临住   /   租约有效" if gate else "15 分钟   ·   含交药",focus-174,339,348,27,shade*TOP,"bold")
		ln(focus,366,focus,404,shade*TOP,1.85)
	if query=="v5time":
		rect(1228,274,309,164,shade*DEPOT)
		center("沿途换班已计入",1228,321,309,22,shade*PAPER,"bold")
		center("终点交药",1228,371,309,20,shade*LIT)
		center("另留  2  分钟",1228,415,309,23,shade*TOP)
	if replay:rect(0,0,1860,846,fade(Color("082249"),.19))

func equipment(id,shade):
	var s=g.s
	var b=g.flow.active()
	var query=s.get("temp",{}).get("pending","") if s.mode=="talk" else ""
	var sec=g.flow.char_time if g.cfg.motion else 3.
	match id:
		"canalpressure25":pumps(shade,query,sec)
		"canaltest25":retest(shade,query,sec)
		"canalrepair25":shop(shade,b,query)
		"quayshuttle25":quay(shade,s,b,b.get("canal25",""),query,sec)

func view(id,x,y,z,cy=.441):
	g.stage.shore().drawing(id,x,y,z,cy)

func scene(s,b,house,t,u):
	var branch=b.canal25
	var part=int(b.shore25)
	var i=int(s.line)
	var n=s.who=="n"
	if b.type=="field":
		for entry in b.spots:
			if s.dialogue!=entry.lines:continue
			var target=entry.at
			var z=1.805 if branch=="a1" else 2.28
			if entry.id=="v5machine":photo("canalfoot25",Rect2(0,0,W,H),Color.WHITE,1.083+.041*u,Vector2(.601,.377))
			elif entry.id in ["v5tag","v5out"]:
				view(house,.5,.442 if entry.id=="v5tag" else .416,1.74+.036*u,.44)
			elif branch=="a1":
				view(house,target[0],.55,1.55+.032*u,.411)
				register(entry.id,t)
			else:
				var dy=-.086 if entry.id in ["v5vest","v5ent","v5load","v5borrow"] else .0
				view(house,target[0],target[1]+dy,z+.061*u,.419)
			return true
	if branch.begins_with("bus"):
		var arrival=branch in ["bus10","bus11"]
		var marquee=part==0 and i==0 or part==2 and not n
		if part==3:view(house,.51,.47,1.06)
		elif marquee:view(house,.723,.429,1.59+.04*u)
		elif branch=="bus01" and n:view(house,.899,.432,1.65+.09*u)
		else:view(house,.341,.434,1.27+.036*u)
		if not n:g.stage.portrait(s.who,s.mood,485 if marquee or s.who in ["b","成德"] else 1074,true,1.069,952)
		if n and arrival and part==0:
			rect(107,516,390,83,fade(DEPOT,.91))
			center("昨晚  /  站台记录",110,571,383,27,PAPER,"bold")
		return true
	if branch=="a00" and part==3:
		# Do not cut to the school changing room at the tenants' own door.
		var take=0 if i==0 else 1 if i==1 or t<.48 else 2 if t<.69 else 3
		g.stage.cinema().cut("brushreturn25",take)
		if g.cfg.motion:g.stage.drizzle(Rect2(141,45,307,248),16,.38,.84)
		return true
	if branch=="a01" and part==2 and b.done==s.dialogue:
		journey(0 if i==0 else 1,u,i==2)
		return true
	if branch=="a01" and part==3:
		journey(2 if i==0 else 3,u,i==2)
		return true
	if branch=="a10" and part==3 and i==3:
		view("canaltest25",.069,.537,2.628+.051*u,.444)
		return true
	if branch=="a11" and (part==0 and i==4 or part==2 and n):
		photo("canalfoot25",Rect2(0,0,W,H),Color.WHITE,1.02+.046*u,Vector2(.677,.37))
		return true
	if n:
		if branch=="a" and i in [0,6]:view(house,.243 if i==0 else .382,.641,1.736+.042*u)
		elif branch=="a00" and i==4:view(house,.937,.463,2.224+.055*u)
		elif branch=="a0" and i==4:view(house,.266,.575,2.12+.072*u)
		elif branch=="a10" and part==0 and i==1:
			view(house,.426,.421,1.56)
			g.stage.portrait("熊瑗","calm",674,true,1.221,1023)
		elif branch=="a01" and part==0 and i==4:
			view(house,.367,.443,1.45)
			g.stage.portrait("漕善里老人","calm",974,true,1.022,940)
		else:view(house,.431+.084*u,.456,1.066)
		return true
	var right_side=s.who in ["熊瑗","j","屋产办登记人","娄同"]
	var inserting=part==2 and b.type=="cross" and i==0
	var near=1.138 if inserting else 1.05
	view(house,.606 if right_side else .36,.432,1.412+.025*u)
	g.stage.portrait(s.who,s.mood,(980 if right_side else 611) if inserting else (1105 if right_side else 474),true,near,957)
	return true

func journey(take,u,closer=false):
	# Matte above the dialogue keeps the hand on the bowl and the key visible.
	rect(0,0,W,H,DEPOT)
	var z=1.+.017*u
	if closer and take==1:z=1.21+.043*u
	if closer and take==3:z=1.096+.037*u
	var frame=Rect2(0,0,W,734)
	if take==0 or take==3:
		# Window and shoulder are both part of a single continuous drawing.
		var w=1305.
		frame=Rect2((W-w)*.5,0,w,734.)
		gradient(0,0,frame.position.x,734,DEPOT,Color("365c73"),true)
		gradient(frame.end.x,0,frame.position.x,734,Color("365c73"),DEPOT,true)
	exhibit25("quaykey25",take,frame,z,[Vector2(.496,.525),Vector2(.416 if not closer else .735,.58),Vector2(.562,.645),Vector2(.5,.515)][take])
	if take==1:g.stage.drizzle(Rect2(0,6,W,708),36,.31,.84)
	if take==2:
		# Keep the stable holder and the detachable key visually distinct.
		var a=1.-smoothstep(.23,.62,u)
		if a>.0:
			ln(1164,372,1255,296,fade(CYAN,a*.8),1.9)
			ln(1255,296,1406,296,fade(CYAN,a*.8),1.9)
			txt("旧屋门钥",1261,284,24,fade(PAPER,a),"bold")

func register(key,t):
	# Present only the authorized, de-identified fields of the school register.
	var n=["v5blank","v5owner","v5visit"].find(key)
	if n<0:return
	var reveal=smoothstep(.0,.33,t)
	var panel=Color("123553")
	var x=411.+67.*n
	var z=74.*reveal
	rect(x,243.-z,677,345+z,fade(panel,.98))
	corner(x,243.-z,677,345+z,LIT,22,2.)
	txt("江北小学     /    "+["物资室","安置处","夜班交接"][n],x+38,299.-z,26,CYAN,"bold")
	txt(["领毯单","临时留宿办法","留宿记录"][n],x+38,369.-z,38,PAPER,"heading")
	var entries=[["领取人   已签名","归还日期   待填","本页只登记毛毯借还"],["首晚   直接入住","续住   依房屋状况和空床数","退租   本人另填申请"],["领取毛毯   10 户","实际留宿    6 户","邻居家借住  2 户    /    去向未记  2 户"]][n]
	for i in 3:
		ln(x+38,408+i*64-z,x+633,408+i*64-z,LINE,1.)
		txt(entries[i],x+41,453+i*64-z,24,TOP if i==2 else PAPER,"bold")
	ln(x+338,588,x+338,624,fade(CYAN,.93),2.)
	disc(x+338,624,7.,CYAN)

extends "res://world/binder.gd"
# Crops are 627 units square, with the origin in the top left of each cell.
# [original x, y, short feature, registry annotation, pin offset x, y]
# Offsets keep the brass ties off the mark being examined. The circular lens
# samples the very same pixels as the wide view, never an independent asset.
const SCALES={"thermal":0,"receipt":1,"raw":2,"extension":3}
const DYE={"tag":0,"civil":1,"map":2,"stamp":3}
const PIER={"bank":0,"dock":1,"plan":2,"cargo":3}
const MARKS={
 "bank":[[241,193,"收线点","东堤",-99,-12],[454,281,"存档间隔","五分钟",87,1],[207,371,"时段","22:15–20",-90,16]],
 "dock":[[407,202,"作业时刻","22:18",100,-7],[208,341,"照明","白灯一次",-89,-5],[442,476,"接收组","东线",75,6]],
 "plan":[[193,216,"原申请","停查留存",-82,-4],[473,336,"附页库位","02、05、09",84,-4],[196,462,"批准人","空白",-82,12]],
 "cargo":[[155,147,"牌面","空箱交接",-74,-9],[515,297,"下一站","市政厅",69,3],[146,453,"架号","02、05、09",-70,9]],
 "tag":[[277,168,"核封","五日 09:40",-139,-4],[299,298,"签收清单","表链、书袋",143,-4],[318,427,"交还","七月六日",-161,21]],
 "civil":[[304,221,"发生日","七月十一日",147,-5],[311,335,"类别","03",-142,-4],[319,454,"办理内容","亲领遗体",149,3]],
 "map":[[324,201,"旧表","各部门",-147,-11],[326,333,"类别","03 亲领",150,-5],[326,473,"日期","递交日",-146,10]],
 "stamp":[[316,253,"登记","失联",-126,-24],[311,364,"依据","重印件",130,-6],[313,474,"经办","收到名单",-127,16]],
 "thermal":[[194,205,"确认时间","01:20.000",-80,-15],[405,332,"事件号","R71-3",79,-15],[396,443,"出件章","管理仓",-103,37]],
 "receipt":[[486,274,"外部接收","引用 R71-3",76,-45],[126,365,"本机采样","移柜 03:12",-63,48],[310,466,"保管站","地磅站",87,31]],
 "raw":[[279,382,"机修封签","三月二十日",-102,37],[358,339,"法警封签","昨日封存",97,-24],[242,122,"记录方式","只写原卡",-76,12]],
 "extension":[[263,148,"文书类别","R71",-87,21],[340,306,"转件来源","深井分站",98,-4],[495,504,"续页","另有一页",-87,20]],
 "p7":[[175,222,"成文栏","13:07:12.000",-69,-59],[275,554,"同源点列","P-7",91,0],[210,364,"降温线","4 ℃",-95,10]],
 "stub":[[366,158,"登记号","W-7-0311-442",91,-31],[172,481,"末次追加","13:07:12",100,38],[81,548,"摘要带","输出摘要",-93,-45]],
 "dental":[[328,380,"左上第二磨牙","T-3-8827",62,48],[349,167,"交存扣","织女三号",87,-21],[154,466,"签章轨","船医签章",-68,-39]],
 "local":[[506,179,"账联","现金结清",52,-46],[270,267,"银汞补面","望津 11841",-77,-26],[266,532,"随附签","外套内袋",79,-12]],
 "twins":[[461,185,"在册双环","W-7-0311-442",83,12],[272,335,"复核角标","六年前",-81,-32],[280,414,"姓名栏","陆原",78,36]],
 "chair":[[130,107,"位置标","地下二层",-49,53],[492,273,"弧形内沿","软垫",64,-13],[311,446,"收缩边缘","焦屑 × 3",-77,42]],
 "contract":[[197,148,"存契页","身份法庭",-66,-41],[418,166,"适用期","远航期间",66,-26],[316,339,"承名分缝","陆衡",33,69]],
 "statement":[[204,266,"原声","约 13:20",-97,-31],[478,239,"预约复查","预约表",52,-61],[442,383,"上次时长","40 分钟",74,34]],
 "rlplate":[[319,131,"檐面雨痕","雨天",-102,6],[214,323,"楼梯刻线","二层",-62,65],[423,405,"两层门号","17 → 27",79,39]],
 "rlstub":[[246,510,"代收笔迹","一层药铺",-77,-36],[376,145,"手工双联","两晚",82,6],[407,354,"份数","一盒",73,10]],
 "rlcab":[[310,141,"盖内时段","熬粥",-72,-24],[393,486,"遮盖处","旧 17 · 新 27",80,3],[190,305,"分格","小份",-71,-15]]
}
# The source and carrier are distinguished. These are observation copies, not
# custody of a device, a body or the court's irreplaceable original.
const LABELS={
 "bank":"缓存段","dock":"存根抄件","plan":"申请两联","cargo":"空箱牌背",
 "tag":"核封副联","civil":"重印回执","map":"栏目表","stamp":"挂牌记录",
 "thermal":"原联","receipt":"接收页","raw":"封存外观","extension":"转件",
 "p7":"成文副页","stub":"只读摘要","dental":"交存副页","local":"检材复形与账联",
 "twins":"公示片","chair":"照片复形","contract":"原契抄页","statement":"录音与查表记录",
 "rlplate":"门牌记录图","rlstub":"纸联副本","rlcab":"备餐记录图"
}
const MAT=Color("0f1b37")
const FATIGUE=Color("e9b479")
const DELTA=Color("77eee2")
const FOCUS=Color("fff2b9")
const WAX=Color("ad403e")
const RAD=78.
const SIDE=428.
const HOME=[Vector2(454,376),Vector2(1146,376)]
const EYE=[Vector2(218,644),Vector2(1382,644)]
const GRAIN=Color("364665")

func draw(p,b,v):
	env("bifolio20",.056)
	# The file is supported under two different hands. Keep their silhouettes
	# and the exposed binding cord visible outside the active study area.
	gradient(0,0,550,196,fade(BACK,.63),fade(BACK,0.))
	gradient(0,730,W,170,fade(BACK,.0),fade(BACK,.84))
	p.row_pins.clear()
	var index=p.index_of(b,v.a,v.b)
	var ask=b.pairs[index].why if index>=0 else "有没有直接联系，能把这两件一起查？"
	if v.phase=="read":read_table(p,v,ask)
	elif index>=0:ruling(p,v,p.FINDINGS[p.finding(b.pairs[index])],ask)
	instruction(p,v)

func instruction(p,v):
	var study=v.phase=="read"
	var offset=sin(35.*p.alert)*p.alert*10. if g.cfg.motion else .0
	pill("plait_cancel","‹   合上档夹" if study else "‹   重选依据",95,789,218,62)
	var msg="在两件物证上各取一处。沿着铜扣牵线，或依次点选。"
	if study:
		if v.left>=0 and v.right>=0:msg="核对两处读数。要换依据，点别的铜扣就能改。"
		elif v.left>=0:msg="已扣住左侧。到右边选一处能和它互相检验的细节。"
		elif v.right>=0:msg="已扣住右侧。到左边选一处能和它互相检验的细节。"
	elif v.opinion>=0:msg="入卷后，在行动回顾里可查两处依据和复核意见。"
	else:msg="两边的依据已扣好。只勾选眼下能证实的一句。"
	if v.msg!="":msg=v.msg
	var lines=text_lines(msg,818,21,"bold")
	var top=827.-15.*(mini(3,lines.size())-1)
	para(msg,363.+offset,top,818,21,30,RED if v.msg!="" else PALE,"bold",3)
	pill("plait_ok","核对依据    ›" if study else "打结入卷    ›",1226,788,279,64,true,true,22)

func header(v,ask):
	edge(800.-clampf(measure(ask,27,"heading")*.5+37.,189.,500.),88.,clampf(measure(ask,27,"heading")+74.,378.,1000.),56.,11.,fade(BACK,.96),fade(BRONZE,.52))
	fit(ask,300,126,1000,27,SNOW,"heading",0)
	for i in 2:
		var key=v.a if i==0 else v.b
		var x=145. if i==0 else 1060.
		var align=-1 if i==0 else 1
		# A thermal tag sits over the sunlight in the upper left corner.
		edge(x-7,97,409,64,10,fade(BACK,.88))
		fit(g.s.ev[key].name,x+9,129,382,29,PAPER,"heading",align)
		fit(LABELS[key]+"   /   "+g.s.ev[key].source,x+9,154,382,17,MINT,"bold",align)

func specimen25(key):
	if key in PIER:
		var cell_id=PIER[key]
		return ["pierstub25",Rect2(627*(cell_id%2),627*floori(cell_id*.5),627,627)]
	if key in DYE:
		var n=DYE[key]
		return ["courtslip25",Rect2(627*(n%2),627*floori(n*.5),627,627)]
	if key not in SCALES:return g.exhibits.exhibit(key)
	var k=SCALES[key]
	return ["scalefile25",Rect2(627*(k%2),627*floori(k*.5),627,627)]

func photograph(key,centre,side,tilt,dim=1.):
	var obj=specimen25(key)
	var crop=obj[1]
	var area=Rect2(0,0,627,627)
	var k=side/627.
	var start=centre-Vector2.ONE.rotated(tilt)*(side*.5)
	place(start+Vector2(6.,10.),tilt,k)
	image_part(obj[0],crop,area,Color(.015,.016,.085,.81))
	place(start,tilt,k)
	image_part(obj[0],crop,area,Color(dim,dim,dim,1.))
	engrave(key)
	if key=="stub":
		place(start+Vector2(173,480).rotated(tilt)*k,tilt+.427,k)
		center("13:07:12",-48.,6.,96.,17,MAT,"mono")
	restore()

func engrave(key):
	# All legible type is painted from the case record. No incidental
	# microprint or letters from the illustrations are trusted as a clue.
	match key:
		"bank":
			center("东 堤",191,204,252,31,DELTA,"bold")
			center("离线   /   每五分钟",186,287,268,26,FOCUS,"bold")
			center("22:15 – 22:20",178,378,276,28,SNOW,"mono")
			for y in [232,318]:ln(213,y,433,y,fade(DELTA,.5),1.82)
		"dock","plan":
			var col=[["七月九日 · 泊位钟","22:18"],["定位照明","白光一次"],["接收组 · 东线","船名   __________"]] if key=="dock" else [["原申请","停查   /   保留原件"],["销毁附页 · 望津过渡库","02    05    09"],["转交   /   收悉","批准   __________"]]
			var x=313 if key=="dock" else 337
			for j in 3:
				var y=MARKS[key][j][1]
				center(col[j][0],x-164,y-24,328,22,WAX,"bold")
				center(col[j][1],x-164,y+21,328,32,MAT,"bold")
				if j!=2:ln(x-140,y+46,x+140,y+46,fade(GRAIN,.49),2.)
		"cargo":
			for j in 3:
				var y=MARKS[key][j][1]
				center("空箱交接     /     望津过渡库",116,y-10,416,21,WAX,"bold")
				center(["02","05","09"][j]+" 架     →     旧市政厅地下库",111,y+21,433,25,MAT,"bold")
				ln(489,y+31,534,y+31,GRAIN,1.82)
		"tag","civil","map","stamp":
			var col={"tag":[["遗物核封","七月五日 09:40"],["家属签收","表链、书袋"],["七月六日","关素蘅"]],
				"civil":[["发生日","七月十一日"],["重印类别","03"],["港务 · 午后","亲领遗体"]],
				"map":[["旧表汇入","各部门"],["类别 03","统一填「亲领」"],["递交日","→ 发生日"]],
				"stamp":[["原登记","失联"],["补写依据","重印件"],["夏帆签收","收到名单"]]}[key]
			var cx={"tag":294,"civil":310,"map":326,"stamp":314}[key]
			var half=100 if key=="stamp" else 133
			for j in 3:
				var row=MARKS[key][j][1]
				var x=cx+(21 if key=="tag" and j==2 else 0)
				center(col[j][0],x-half,row-27,half*2,22,Color("7b443e"),"bold")
				fit(col[j][1],x-half,row+17,half*2,32,MAT,"bold",0)
				if j!=2:ln(x-half,row+40,x+half,row+40,fade(MAT,.35),1.62)
			if key=="civil":
				txt("家属签字",165,529,21,Color("7b443e"),"bold")
				ln(256,532,455,532,MAT,1.46)
		"thermal":
			center("三号柜  /  停机确认",190,161,239,23,MAT,"bold")
			center("01:20.000",190,219,239,35,MAT,"mono")
			ln(212,253,410,253,fade(MAT,.49),2.)
			center("事件号",190,296,239,23,NIB,"bold")
			center("R71-3",190,346,239,41,NIB,"mono")
			center("货场管理仓",183,448,182,23,MAT,"bold")
		"receipt":
			txt("地磅站    /    接收页",141,229,24,NIB,"bold")
			txt("01:20.000   接收   R71-3",137,282,26,NIB,"bold")
			ln(133,304,489,304,fade(MAT,.52),2.)
			txt("03:12          本机称重",137,355,26,NIB,"bold")
		"raw":
			center("只写原卡",160,125,177,25,NIB,"bold")
			center("机修",243,351,72,18,MAT,"bold")
			center("法警",317,359,72,18,PAPER,"bold")
		"extension":
			center("R71     /     继承裁定",113,152,386,28,NIB,"bold")
			for i in 4:ln(154,184+i*19,420-i%2*113,184+i*19,fade(MAT,.41),2.)
			center("深井分站",133,319,371,30,NIB,"bold")
			center("接下页",212,384,276,23,MAT,"bold")
		"p7":
			txt("13:07:12.000",102,210,26,GRAIN,"mono")
			txt("4 ℃",244,322,24,GRAIN,"mono")
			for x in [242,367,449]:txt("P-7",x,533 if x==242 else 520,23,WAX,"mono")
		"stub":
			center("W-7-0311-442",226,141,311,23,PULP,"mono")
			ln(337,171,427,171,fade(SNOW,.65),1.6)
		"dental":
			txt("T-3-8827",255,321,28,SEA,"mono")
			ln(325,327,323,350,SEA,3.)
			disc(323,350,5.,SEA)
			txt("09",180,157,35,PULP,"mono")
			seal_brand(154,469,40,"医",WAX)
		"local":
			txt("乔氏",433,150,31,GRAIN,"bold")
			txt("11842",439,180,23,GRAIN,"mono")
			center("B-114",144,442,245,25,PULP,"mono")
		"contract":
			txt("身份法庭",126,161,29,GRAIN,"serif")
			txt("远航期",367,173,29,GRAIN,"serif")
			center("陆原",136,308,91,28,GRAIN,"bold")
			center("陆衡",385,308,91,28,GRAIN,"bold")
			ln(149,183,268,183,GRAIN,1.6)
			ln(368,191,456,191,GRAIN,1.6)
		"twins":
			txt("陆原",111,424,36,MAT,"serif")
			txt("W-7",431,312,26,MAT,"mono")
			txt("W-7",119,362,26,MAT,"mono")
		"chair":
			txt("B2",123,114,29,MAT,"mono")
		"statement":
			txt("40",439,398,25,SNOW,"mono")
		"rlplate":
			center("新   27",264,306,240,55,GRAIN,"bold")
			center("现   17",305,437,212,42,GRAIN,"bold")
		"rlstub":
			txt("17",248,346,38,SEA,"mono")
			txt("一盒",394,347,25,MAT,"bold")
		"rlcab":
			for j in 3:
				ln(216,104.+30.*j,398,104.+30.*j,GRAIN,1.6)
				ln(216.+91.*j,104.,216.+91.*j,165.,GRAIN,1.6)
			txt("粥",244,157,29,SEA,"bold")
			txt("27",271,497,37,SEA,"mono")
			txt("17",380,513,32,WAX,"mono")

func lens(pos,key,mark,tone):
	var sheet=specimen25(key)
	var tex=g.tex(sheet[0])
	var uv=PackedVector2Array()
	var pts=PackedVector2Array()
	var at=sheet[1].position+Vector2(mark[0],mark[1])
	disc(pos.x+6,pos.y+9,RAD+6.,fade(BACK,.64))
	disc(pos.x,pos.y,RAD+6.,GRAIN)
	disc(pos.x,pos.y,RAD,MAT)
	for j in 60:
		var ray=Vector2.from_angle(j*TAU/60.)
		uv.append((at+ray*50.)/tex.get_size())
		pts.append(pos+ray*RAD)
	g.draw_polygon(pts,PackedColorArray([Color.WHITE]),uv,tex)
	if (key in DYE or key in SCALES or key in PIER) and not (key=="thermal" and mark[2]=="出件章" or key=="receipt" and mark[2]=="保管站" or key=="extension" and mark[2]=="续页"):
		# Typography is a separate layer on these documents. Do not enlarge
		# the blank print substrate and pretend the annotation is missing.
		edge(pos.x-66.,pos.y-21.,132.,42.,6.,fade(PULP,.97))
		fit(mark[3],pos.x-63.,pos.y+7.,126.,23,MAT,"bold",0)
	circle(pos.x,pos.y,RAD+4.,BRONZE,3.4)
	circle(pos.x,pos.y,RAD,tone,1.7)
	g.draw_arc(pos,RAD-5.,-2.88,-1.86,24,fade(SNOW,.86),3.4,true)
	g.draw_arc(pos,RAD+4.,.14,1.37,22,tint(BRONZE,.36),4.6,true)
	for j in 4:
		var n=Vector2.from_angle(PI*.5*j)
		g.draw_line(pos+n*73.,pos+n*62.,MAT,3.5,true)
		g.draw_line(pos+n*73.,pos+n*62.,SNOW,1.55,true)
	var width=clampf(measure(mark[3],17,"bold")+36.,98.,191.)
	edge(pos.x-width*.5,pos.y+57,width,33.,9.,MAT,BRONZE)
	fit(mark[2] if key in SCALES or key in DYE or key in PIER else mark[3],pos.x-width*.5+6,pos.y+81,width-12.,17,SNOW,"bold",0)

func pointer_stud(mark,at,pin,i,colour,lit,chosen):
	var width=measure(mark[2],17,"bold")+24.
	var h=pin.y+44. if mark[5]>=0 and pin.y<518. else pin.y-33.
	var a=at.direction_to(pin)
	var edge_point=at+a*9.
	g.draw_line(edge_point,pin,fade(BACK,.87),5.1,true)
	g.draw_line(edge_point,pin,colour,1.9,true)
	circle(at.x,at.y,10.,fade(MAT,.94),4.)
	circle(at.x,at.y,10.,colour,2.1)
	if lit or chosen:
		var tick=clock()*1.5
		g.draw_arc(at,15.7,tick,tick+4.63,36,colour,2.1,true)
	disc(pin.x+1,pin.y+2,23.,fade(BACK,.71))
	disc(pin.x,pin.y,20.,colour)
	disc(pin.x,pin.y,17.,MAT if not chosen else JADE)
	g.draw_arc(pin,19.,PI*1.1,PI*1.7,12,SNOW,1.65,true)
	center(str(i+1),pin.x-19.,pin.y+7.,38.,20,colour,"bold")
	if lit or chosen:
		circle(pin.x,pin.y,24.+sin(clock()*4.),colour,1.7)
		if chosen:
			var v=pin+Vector2(15.,-16.)
			peg(v.x,v.y,7.,colour)
	edge(pin.x-width*.5,h-20.,width,27.,6.,fade(BACK,.954),fade(colour,.84 if lit else .30))
	center(mark[2],pin.x-width*.5,h,width,17,colour if lit or chosen else SNOW,"bold")

func read_table(p,v,ask):
	header(v,ask)
	var arrival=1.-smoothstep(.0,.38,p.elapsed) if g.cfg.motion else 0.
	var pins=[]
	var targets=[]
	var marked=[v.left,v.right]
	var preview=[-1,-1]
	var ends=[]
	var ids=[]
	var keys=[v.a,v.b]
	for i in 2:
		var a=keys[i]
		var direction=-1. if i==0 else 1.
		var centre=HOME[i]+Vector2(direction*18.,-13.)*arrival
		var rot=direction*(.033+.063*arrival)
		photograph(a,centre,SIDE,rot)
		for j in 3:
			var m=MARKS[a][j]
			var id="line:"+("left" if i==0 else "right")+":"+str(j)
			var at=centre+((Vector2(m[0],m[1])-Vector2.ONE*313.5)*SIDE/627.).rotated(rot)
			var pin=at+Vector2(m[4],m[5])
			ids.append(id)
			targets.append(at)
			pins.append(pin)
			p.row_pins[id]=pin
			# One continuous target, from the optical index to the top of its
			# cap. Active rectangles remain comfortable at 1280 × 720.
			var foot=Rect2(pin-Vector2(33.,31.),Vector2(66.,62.)).merge(Rect2(at-Vector2(21.,21.),Vector2(42.,42.)))
			var low=pin.y+(44. if m[5]>=0 and pin.y<518. else -33.)
			foot=foot.merge(Rect2(pin.x-39.,low-19.,78.,26.))
			var hover=hit(id,foot.position.x,foot.position.y,foot.size.x,foot.size.y)
			if hover or (p.dragging and p.from_row==id):preview[i]=j
			if marked[i]==j:ends.append(pin)
	var settle=exp(-p.elapsed*6.)*cos(p.elapsed*20.) if g.cfg.motion else 0.
	if p.dragging and p.row_pins.has(p.from_row):
		p.cord(p.row_pins[p.from_row],p.row_pins.get(g.hover,p.pointer),SUN,28.,true,.91,false)
	elif ends.size()==2:
		p.cord(ends[0],ends[1],RED if v.msg!="" else Color("ffb764"),-55.,true,1.+.8*settle)
	for i in 2:
		var key=keys[i]
		var choice=marked[i]
		var pick=preview[i] if preview[i]!=-1 else choice
		for j in 3:
			var ix=i*3+j
			var binding=choice==j or (p.dragging and p.from_row==ids[ix])
			var rejected=v.msg!="" and binding and (key+"."+str(v.left)+"."+str(v.right)) in v.failed
			var col=RED if rejected else DELTA if binding else FOCUS if j==preview[i] else FATIGUE
			pointer_stud(MARKS[key][j],targets[ix],pins[ix],j,col,preview[i]==j,binding)
		var m=MARKS[key][pick if pick>=0 else 0]
		var x=331. if i==0 else 849.
		var tone=DELTA if pick==choice and pick>=0 else FOCUS
		var text=p.EXTRACTS[key].lines[pick] if pick!=-1 else g.s.ev[key].note
		if pick>=0:
			lens(EYE[i],key,m,tone)
			txt(("已取  /  " if choice==pick else "细看  /  ")+m[2],x,630,21,tone,"bold")
		else:
			var obj=EYE[i]
			disc(obj.x,obj.y,61.,fade(BACK,.62))
			flake(obj.x,obj.y,57.,BRONZE)
			center("取 证",obj.x-45.,obj.y+8.,90.,22,PULP,"heading")
			txt("所见记录",x,630,20,MINT,"bold")
		ln(x,644.,x+423.,644.,fade(tone,.44))
		para(text,x,675.,421.,22 if pick>=0 else 19,29,SNOW if pick>=0 else PALE,"bold" if pick>=0 else "ui",3)

func ruling(p,v,q,ask):
	var k=1.-smoothstep(.0,.39,p.elapsed) if g.cfg.motion else .0
	var drop=24.*k
	var span=clampf(measure(ask,30,"heading")+73.,390.,1050.)
	edge(800.-span*.5,103,span,64,13,fade(BACK,.966),fade(BRONZE,.38))
	fit(ask,300,146,1000,30,SNOW,"heading",0)
	for i in 2:
		var direction=-1. if i==0 else 1.
		var key=v.a if i==0 else v.b
		var j=v.left if i==0 else v.right
		var x=285. if i==0 else 1315.
		var pos=Vector2(x,354.)+Vector2(-direction*52.,5.)*k
		var m=MARKS[key][j]
		var rot=direction*(.061-.038*k)
		var side=296.+36.*k
		photograph(key,pos,side,rot)
		var at=pos+((Vector2(m[0],m[1])-Vector2.ONE*313.5)*side/627.).rotated(rot)
		var q0=Vector2(800.+direction*321.,453.+drop)
		p.cord(at,q0,DELTA,19.*direction,true,1.,false)
		peg(at.x,at.y,8.,DELTA)
		circle(at.x,at.y,16.,FOCUS,2.)
		fit(g.s.ev[key].name,x-153.,552.,306.,25,SNOW,"heading",0)
		fit("已取   /   "+m[2],x-147.,595.,294.,19,DELTA,"bold",0)
		ln(x-134.,607.,x+134.,607.,fade(DELTA,.5))
		var summary=p.EXTRACTS[key].lines[j]
		if key=="dental":summary=summary.replace("，T-3-","\nT-3-")
		elif key=="local":summary=summary.replace("同一齿位，","同一齿位\n")
		elif key=="twins":summary=summary.replace("都以","\n都以")
		elif key=="stub":summary=summary.replace("，面前","\n面前")
		else:summary=summary.replace("，","\n")
		var parts=summary.split("\n")
		for r in parts.size():fit(parts[r],x-143.,642.+31.*r,286.,21,PAPER,"bold",0)
	var top=212.+drop
	var left=465.
	var crop=Rect2(36.,110.,1600.,714.)
	var slot=Rect2(left-4.,top-4.,682.,494.)
	image_part("courtcounter20",crop,Rect2(slot.position+Vector2(9.,12.),slot.size),Color(.01,.014,.05,.76))
	image_part("courtcounter20",crop,slot)
	fit(q.get("ask","下面哪一项能收入笔录？"),left+41.,top+78.,588.,26,NIB,"heading",0)
	ln(left+35,top+106,left+635,top+106,BRONZE,1.8)
	for j in 3:
		var y=top+166.+93.*j
		var hot=hit("line:opinion:"+str(j),left+25,y-44.,621.,83.)
		var marked=v.opinion==j
		var ink=WAX if marked and v.msg!="" else SEA if marked or hot else NIB
		if hot or marked:
			ln(left+113.,y+9.,left+616.,y+7.,fade(BRONZE,.31),13.)
		ln(left+38.,y+42.,left+632.,y+42.,EMBOSS,1.)
		circle(left+73.,y-3.,16.,ink,1.9)
		if marked:
			if v.msg!="":
				ln(left+60.,y-18.,left+84.,y+11.,WAX,3.)
				ln(left+86.,y-18.,left+60.,y+11.,WAX,3.)
			else:
				path([Vector2(left+58.,y-3.),Vector2(left+69.,y+7.),Vector2(left+94.,y-23.)],SEA,4.)
		fit(q.choices[j],left+109.,y+7.,517.,23,ink,"serif")
	center("复核意见    /    随两件材料一并留档",left,top+448.,670.,19,EDGE,"bold")

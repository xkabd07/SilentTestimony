extends "res://ui/ink.gd"
# The two jurisdiction hearings use an optical file. Only the projection
# changes. Proof identifiers and the two save pages remain those of 0.24.
const COOL_INK=Color("aef6ef")
const PEN=Color("1b2942")
const FAINT=Color("455b6d")
const SEAL=Color("963527")
const JADE=Color("056760")
const FOLDS=[
	["三号窗口现场","地下二层现场","同源转写","不能给人定位","两处钟差","路程下限"],
	["本地可核实","另案追责","同源转写","限制公开","仅能确认收讫"]]
const RULES=[
	["谁来领过证","谁在馆里办过事","几页共用一份底稿","缺少当日到场记录","要校到同一面钟","两地最快多久"],
	["有人独立见证的事","不能随救档一笔勾销","同一张表抄了几次","当事人授权到哪儿","没有外地的表决意见"]]
const ORDER=[[0,4,6,2,8,1,5,7,3],[2,0,6,4,3,5,1]]
const SHORT=[["领取","实到","封签","家属","重印","指纹","温度","对钟","通行"],["样册","纠错","收讫","复审","零三","羁押","家属"]]
const LOW=[-5,-5,0]
const HIGH=[5,5,19]
const FORMS=["一人赶了两处","有人冒名领证","身份锚被复制"]
var ruler=0
var last_turn=-1
var slide=.0
var flash=-1
var glow=.0

func reset():
	flash=-1
	ruler=0
	last_turn=-1
	slide=.0
	glow=.0
	g.device.dragging=false
	g.device.drag_id=""
	g.device.meter.clear()

func active():
	return g.s.get("mode","")=="device" and g.flow.active().get("id","") in ["witness","accord"]

func guide():
	if not g.s.temp.stage:return "index25"
	return "interval25" if g.flow.active().id=="witness" else "notice25"

func valid(s,b):
	if s.get("mode","")!="device" or b.get("id","") not in ["witness","accord"]:return true
	var t=s.get("temp",{})
	if not t is Dictionary or not t.get("stage") is int or t.stage not in [0,1] or not t.get("memo") is String:return false
	var style=1 if b.id=="accord" else 0
	if not t.get("read") is int or t.read<0 or t.read>=b.keys.size():return false
	if not t.get("slot") is int or t.slot< -1 or t.slot>=b.keys.size():return false
	if not t.get("v") is Array or not t.get("log") is Array or not s.get("ev") is Dictionary:return false
	if t.v.size()!=g.device.KEYS[b.id][t.stage].size():return false
	for k in b.keys:
		if not s.ev.get(k) is Dictionary:return false
	for i in t.v.size():
		var x=t.v[i]
		if not x is int:return false
		if t.stage==0:
			if x< -1 or x>=FOLDS[style].size():return false
		elif style==1:
			if x not in [0,1]:return false
		elif i==3:
			if x not in [-1,0,1,2]:return false
		elif x<LOW[i] or x>HIGH[i]:return false
	return true

func key(code):
	var t=g.s.temp
	var b=g.flow.active()
	if t.stage==0:
		var ids=ORDER[1 if b.id=="accord" else 0]
		if code>=KEY_1 and code<KEY_1+ids.size():g.activate("part:"+str(ids[code-KEY_1]))
		elif code in [KEY_LEFT,KEY_RIGHT]:g.activate("part:"+str(ids[posmod(ids.find(t.read)+(1 if code==KEY_RIGHT else -1),ids.size())]))
		else:return false
	elif b.id=="witness":
		if code in [KEY_UP,KEY_DOWN]:
			ruler=posmod(ruler+(1 if code==KEY_DOWN else -1),3)
			g.sound.fx("tick",.44)
		elif code in [KEY_LEFT,KEY_RIGHT]:
			g.activate("dialshift:%d:%d"%[ruler,1 if code==KEY_RIGHT else -1])
		elif code>=KEY_1 and code<=KEY_3:g.activate("param:3:"+str(code-KEY_1))
		else:return false
	elif code>=KEY_1 and code<=KEY_5:g.activate("toggle:"+str(code-KEY_1))
	else:return false
	return true

func update(dt):
	slide=maxf(0.,slide-dt)
	glow=maxf(0.,glow-dt)
	if g.s.temp.read!=last_turn:
		if last_turn>=0 and g.cfg.motion:slide=.212
		last_turn=g.s.temp.read

func handle(id):
	var t=g.s.temp
	var b=g.flow.active()
	var style=1 if b.id=="accord" else 0
	var mode=id.get_slice(":",0)
	var n=int(id.get_slice(":",1))
	var arg=int(id.get_slice(":",2))
	if mode=="devnext":
		if (t.stage==0 or style==0) and -1 in t.v:
			t.memo="还有材料没归档。" if t.stage==0 else "请先选一项判断。"
			return true
		return false
	if mode=="devclear":
		reset()
		return false
	if mode=="ev":return n<0 or n>=b.keys.size()
	if t.stage==0:
		if mode=="part" and n in range(b.keys.size()):
			g.sound.fx("paper",.61)
			return false
		if mode=="bucket" and n in range(FOLDS[style].size()):
			if t.slot>=0:
				flash=n
				t.read=t.slot
				glow=.28
			return false
		return true
	if style:return mode!="toggle" or n not in range(5)
	if mode in ["slider","dialshift"] and n in range(3):
		ruler=n
		if mode=="slider" or arg in [-1,1]:return false
	return mode!="param" or n!=3 or arg not in [0,1,2]

func wrong(b,t,i):
	if t.stage==0:
		t.read=i
		t.slot=i
		var why=["照片上露出的三角标在什么地方？","谁记下了窗口的交付时刻？","谁和范伯在原联上一起签字？","关素蘅亲眼看到了哪一步？","六页都来自同一份导入，能算六位证人吗？","两次取指纹，哪一次是在七月五日？","知道室温能确认当时房间里都有谁吗？","它记的是报时盘和两面钟的差值。","两地相隔多远，最快多久能到？"]
		if b.id=="accord":why=["三本样册的原表有几份？","更正前后能不能分别查到经手人？","收到了异地的材料，就代表对方投过票吗？","可申请复查和公开全部内容，是一回事吗？","白线两边各有一个人。两人见证了哪一步？","救回档案，能免掉另一次审查吗？","家属同意公开的范围到哪儿？"]
		return "再看《"+g.s.ev[b.keys[i]].name+"》。"+why[i]
	if b.id=="accord":return ["归档和羁押得分开记录，请保留两次处理的实际结果。","订正后的值需要经手人签字，原来的记录也须能查。","来自远处的收件戳不能替发件方签字。","家属只同意公开案件编号和处理结果。","要追究改错的责任，还得看得到改动前的记录。"][i]
	ruler=mini(i,2)
	if i==0:return "看三号窗的实到簿。钟走得快，要把这几分钟加回去还是减掉？"
	if i==1:return "范伯的钟走慢了。抬头看见九点四十时，广场已经几点了？"
	if i==2:return "最大间隔要从最早的一端数到最晚的一端。刻度之间才是一分钟。"
	return "拿两段时间最外侧的间隔和通行图对照。窗口有过核锚结果吗？"

func draw(b,t):
	var d=g.device
	d.meter.clear()
	var style=1 if b.id=="accord" else 0
	draw_tex("hearingdesk25",0,0,1600,900)
	txt("望津    /    "+("公开听证" if style else "七月五日"),102,103,19,SUN,"bold")
	right("0"+str(t.stage+1)+"     /     02",1222,101,223,19,PAPER,"mono")
	if not t.stage:
		page(b,t,style)
		registers(b,t,style)
	elif not style:
		time_lab(t)
	else:
		notice(t)
	var msg=t.memo
	var warn=msg!=""
	if not warn:
		if t.stage==0:
			msg="点下沿的页签看材料，选右页的一行归档。也可以把页签直接拖过去。"
			if t.slot>=0:msg="已选《"+g.s.ev[b.keys[t.slot]].name+"》。它能证明哪件事？"
			elif not -1 in t.v:msg="每份材料都已归档。要修改，重新点选页签。"
		elif not style:msg="上下键换行，左右键微调。先校好两个时刻，再把下方的间隔尺拉到两端相差的分钟数。"
		else:msg="逐行签认。右边的条款将进入公示稿，左页会随你的选择改变。"
	para(msg,95,810,846,21,32,SUN if warn else PAPER,"ui",2)
	pill("devclear","本页重置",974,782,193,66)
	pill("devnext",("预览公示" if style else "校准两地时间") if t.stage==0 else "签署公示" if style else "提交判断",1185,782,326,66,true,-1 not in t.v,22)
	if d.dragging and g.cfg.motion and not t.stage and d.drag_id.begins_with("part:"):
		var k=int(d.drag_id.get_slice(":",1))
		var p=g.mouse
		g.draw_set_transform(p,-.09)
		rect(-91,-23,200,71,Color("ffefca"))
		center(SHORT[style][k],-89,21,191,22,PEN,"bold")
		g.draw_set_transform(Vector2.ZERO)

func page(b,t,style):
	var pick=clampi(t.read,0,b.keys.size()-1)
	var item=g.s.ev[b.keys[pick]]
	var chosen=t.slot==pick
	var shift=round(26.*slide/.212)
	fit(item.name,148.+shift,222,495,32,PEN,"heading")
	right("已选" if chosen else "未归档" if t.v[pick]<0 else "已归入  "+String.chr(65+t.v[pick]),533,220,176,21,SEAL if chosen else JADE,"bold")
	ln(145,241,708,241,fade(PEN,.39),1.6)
	var pics=["applicant25","exhibithall25","morilight","memorial25","emulsionglass20","policebay25","coldgate20","deedhall25","portfilm20"]
	if style:pics=["ringfolio25","exhibithall25","darktower25","hearingdesk25","protective","silverbook","memorial25"]
	var pic=pics[pick]
	rect(148,268,316,178,fade(PEN,.24))
	photo(pic,Rect2(144,263,316,178),Color.WHITE,2.25 if pic=="exhibithall25" else 1.,Vector2(.005,.737))
	if not style and pick==0:circle(411,421,11,COOL_INK,1.9)
	txt("来源",492,288,20,FAINT,"bold")
	para(item.source,490,328,223,21,31,PEN,"bold",3)
	if not style and pick in [0,1,2,8]:
		right(["预约  09:40","到场  09:42","封签  09:40","","","","","","最短  17 分"][pick],466,431,246,23,SEAL,"bold")
	elif t.v[pick]>=0:right(FOLDS[style][t.v[pick]],474,431,237,21,JADE,"bold")
	para(item.note,144,488,570,22,34,PEN,"serif",4)
	var w=581./b.keys.size()
	for i in b.keys.size():
		var id=ORDER[style][i]
		var x=138.+w*i
		var raised=id==pick
		var y=617. if raised else 626.
		var hot=hit("part:"+str(id),x,608,w-2.,91.)
		var ink=Color("134858") if raised else Color("ead3ae") if not hot else Color("ecc48e")
		var fg=PAPER if raised else PEN
		poly([Vector2(x,y+10),Vector2(x+10,y),Vector2(x+w-3,y),Vector2(x+w-3,693),Vector2(x,693)],ink)
		center(str(i+1)+" · "+String.chr(65+t.v[id]) if t.v[id]>=0 else str(i+1),x,y+24,w-3,16,SUN if raised else SEAL if t.v[id]>=0 else FAINT,"bold")
		center(SHORT[style][id],x,y+53,w-3,20,fg,"bold")
	hit("part:"+str(pick),135,255,580,347)



func registers(b,t,style):
	var title="这份材料能证明什么？" if not style else "这份材料能用到哪一步？"
	txt(title,893,215,28,PAPER,"heading")
	right("%02d  /  %02d"%[t.v.size()-t.v.count(-1),t.v.size()],1258,214,160,20,SUN,"mono")
	var h=430./FOLDS[style].size()
	for j in FOLDS[style].size():
		var y=243.+j*h
		var hot=hit("bucket:"+str(j),873,y,569,h-3.)
		var assigned=t.v[t.read]==j
		var bloom=(glow/.28 if j==flash and g.cfg.motion else .0)
		var accent=SUN if assigned else MINT
		if hot or assigned:rect(873,y,566,h-3.,fade(accent,.167 if hot else .091+.14*bloom))
		ln(876,y,1439,y,fade(accent,.39),1.15)
		var mid=y+h*.5
		circle(907,mid,18,accent,1.6)
		center(String.chr(65+j),885,mid+7.,44,20,accent,"bold")
		txt(FOLDS[style][j],949,mid-5.,22,PAPER,"bold")
		txt(RULES[style][j],950,mid+22.,18,DIM)
		var members=[]
		for pos in ORDER[style].size():
			if t.v[ORDER[style][pos]]==j:members.append(str(pos+1))
		if members.size():fit("  ".join(members),1185,mid+7.,236,21,accent,"mono",1)
	ln(877,673,1441,673,LINE)

func clock_face(x,y,minute,a):
	circle(x,y,49,FAINT,1.6)
	for k in 12:
		var unit=Vector2.UP.rotated(k*TAU/12.)
		var p=Vector2(x,y)+unit*41
		g.draw_line(p,p+unit*6,PEN,1.72,true)
	g.draw_line(Vector2(x,y),Vector2(x,y)+Vector2.UP.rotated(TAU*(9+minute/60.)/12.)*26,PEN,4.,true)
	g.draw_line(Vector2(x,y),Vector2(x,y)+Vector2.UP.rotated(TAU*minute/60.)*39,a,3.2,true)
	disc(x,y,4.,PEN)

func range_arm(idx,y,t,lo,hi):
	var x=971.
	var wide=375.
	g.device.meter[idx]=[x,wide,lo,hi]
	var active_bar=hit("slider:"+str(idx),x-10.,y-23.,wide+20.,46.)
	var val=t.v[idx]
	var px=x+(val-lo)*wide/(hi-lo)
	var color=[MINT,SUN,LIT][idx]
	ln(x,y,x+wide,y,LINE,2.)
	for j in range(hi-lo+1):
		var xx=x+wide*j/(hi-lo)
		var h=11. if (j+lo)%5==0 else 6.
		ln(xx,y-h,xx,y+h,fade(PAPER,.84 if (j+lo)%5==0 else .42),1.4)
	ln(px,y,x+wide*(0-lo)/(hi-lo),y,color,3.4)
	disc(px,y,8.,color)
	if ruler==idx or active_bar:circle(px,y,14.,color,2.)
	pill("dialshift:%d:-1"%idx,"−",882,y-21,57,44,false,val>lo,22)
	pill("dialshift:%d:1"%idx,"＋",1379,y-21,57,44,false,val<hi,22)

func time_lab(t):
	txt("七月五日的两处记录",147,220,30,PEN,"heading")
	ln(147,241,708,241,fade(PEN,.4),1.54)
	for k in 2:
		var x=204.+k*289.
		var m=42 if not k else 40
		var hue=JADE if not k else SEAL
		clock_face(x,321,m,hue)
		txt("三号窗" if not k else "核封室",x+70,296,21,FAINT,"bold")
		txt("09:%02d"%m,x+69,334,28,PEN,"mono")
		txt("快 2 分钟" if not k else "慢 1 分钟",x+70,366,20,hue,"bold")
	txt("南广场报时盘    /    两边各留前后一分钟",145,424,21,FAINT,"bold")
	var one=42+int(t.v[0])
	var two=40+int(t.v[1])
	var earliest=mini(one,two)-1
	var latest=maxi(one,two)+1
	for idx in range(33,50):
		var x=162.+(idx-33)*32.
		ln(x,476,x,584,fade(FAINT,.31 if idx%2==0 else .14),1.3)
		if idx%2==0:center(str(idx),x-21,464,42,16,FAINT,"mono")
	for k in 2:
		var x=162.+((one if not k else two)-33)*32.
		var y=499.+k*55.
		var hue=JADE if not k else SEAL
		rect(x-32,y-13,64,26,fade(hue,.23))
		ln(x-32,y,x+32,y,hue,2.2)
		for j in [-1,1]:ln(x+j*32,y-15,x+j*32,y+15,hue,2.)
		dia(x,y,7,hue)
		var side=1 if x<504 else -1
		center("三号窗" if not k else "核封室",x+side*103-52,y+6.,104,19,hue,"bold")
	var a=162.+(earliest-33)*32.
	var end=a+32.*int(t.v[2])
	var aim=162.+(latest-33)*32.
	ln(a,583,a,611,PEN,2.)
	ln(aim,583,aim,611,PEN,2.)
	ln(a,601,minf(end,696.),601,SEAL,3.)
	if end<=696:dia(end,601,6,SEAL)
	else:txt("›",693,611,27,SEAL)
	ln(142,632,704,632,fade(PEN,.4))
	txt("三号窗  →  地下二层",143,675,21,PEN,"bold")
	right("最快 17 分钟",415,675,283,24,SEAL,"bold")
	txt("白序来得及赶过去吗？",893,211,28,PAPER,"heading")
	for k in 3:
		var y=258.+k*108
		var color=[MINT,SUN,PAPER][k]
		txt(["三号窗     /     校正","核封室     /     校正","两次到场最多相隔"][k],888,y,22,color,"bold")
		var label=("%+d 分     09:%02d"%[t.v[k],one if not k else two]) if k<2 else str(t.v[2])+" 分钟"
		right(label,1149,y,281,23,color,"bold")
		range_arm(k,y+43,t,LOW[k],HIGH[k])
	ln(882,556,1431,556,LINE)
	for j in 3:
		var y=560.+j*43.
		var hot=hit("param:3:"+str(j),884,y,546,42.)
		var color=SUN if t.v[3]==j else MINT if hot else PAPER
		circle(906,y+21,9.,color,1.7)
		if t.v[3]==j:disc(906,y+21,4.6,color)
		txt(FORMS[j],940,y+29,22,color,"bold")
		right(str(1+j),1341,y+29,79,19,color,"mono")

func notice(t):
	var rare=g.s.director.gate
	txt("望津    /    公示稿",146,222,32,PEN,"heading")
	right("未签发",546,222,152,19,SEAL,"bold")
	ln(145,248,715,248,fade(PEN,.5))
	var phrases=["救档、误押各自立案。" if not rare else "救档另记。错拘提案已被拦下，未执行。","具名更正，原值与改后记录并存。","望津签署本地事项。异地来件只记收讫。","随文公开家属住址和就诊编号。","新记录覆盖原案，不留历史页。"]
	var labels=["分开登记救档与误押" if not rare else "分开登记救档与未执行的错拘提案","保留署名、旧值和订正理由","仅签署望津亲历的部分","附上住址和就诊编号","用订正页替换并销毁原页"]
	txt("哪些条款可以签发？",888,213,28,PAPER,"heading")
	var count=0
	for k in 5:
		var y=248.+k*84.
		var selected=t.v[k]==1
		var hot=hit("toggle:"+str(k),880,y,557.,81.)
		ln(882,y,1432,y,LINE)
		var c=SUN if selected else MINT if hot else PAPER
		dia(905,y+41,10.,c,selected)
		fit(labels[k],941,y+49,433,22,c,"bold")
		txt(str(k+1),1390,y+49,19,c,"mono")
		if selected:
			var line=306.+count*65.
			txt("%02d"%(count+1),143,line,21,SEAL,"mono")
			fit(phrases[k],195,line,510,21,PEN,"serif")
			count+=1
		else:continue
	if not count:para("点选右页条款，查看公示文字。这里会保留你签下的每一条。",156,321,493,22,37,FAINT)
	ln(143,620,704,620,fade(PEN,.29))
	fit("已选 %d 条      /      以当事人授权和本地权限为限"%count,143,667,560,21,PEN,"bold")

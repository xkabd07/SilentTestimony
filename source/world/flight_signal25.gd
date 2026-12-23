extends "res://ui/ink.gd"
# Time of flight and projected acceleration, measured independently.
# Keep the original two arrays to accept a partly adjusted 0.24 instrument.
const CYAN=Color("82f3ea")
const AMBER=Color("ffc67b")
const SLATE=Color("10283c")
const EC=Color("7abacc")
const X=282.
const DX=22.
const GX=141.
const STEP=16.68

func active():
	return g.s.get("mode","")=="device" and g.flow.active().get("id","")=="gravity"

func valid(s,b):
	if s.get("mode","")!="device" or b.get("id","")!="gravity":return true
	var t=s.get("temp")
	if not t is Dictionary or not t.get("stage") is int or t.stage not in [0,1] or not t.get("v") is Array:return false
	if not t.get("read") is int or t.read not in range(4):return false
	if t.v.size()!=t.stage+2 or not t.v.all(func(a):return a is int):return false
	if t.stage==0:return t.v[0] in range(31) and t.v[1] in range(-1,3)
	return t.v[0] in range(1,51) and t.v[1] in range(-1,2) and t.v[2] in range(-1,2)

func wrong(t,i):
	if t.stage==0:
		if i==0:
			return "还没到近台。信号从飞掠点出发，图上的每一小格代表一秒。" if t.v[0]<17 else "信号已经到过近台了。把读针退回它第一次到达的地方。"
		return "看收件时间。哪一组在信号抵达后才收到，而且有各自的天线记录？"
	if i==0:return "量尺还没碰到橙色带。往右再拉。" if t.v[0]<20 else "量到橙色带的左边就够了。多出来的格子也算进去了。"
	if i==1:return "实测上限是青色的第一格。模型给出的最小值也落在这一格里吗？"
	return "这次只算了档案里指定的质量和轨道。换个位置，结果还会一样吗？"

func key(code):
	if code==KEY_LEFT or code==KEY_RIGHT:
		g.activate("dialshift:0:"+("-1" if code==KEY_LEFT else "1"))
		return true
	return false

func meter(x,width,y,lo,hi):
	g.device.meter[0]=[x,width,lo,hi]
	var hot=hit("slider:0",x-12,y-95,width+24,196)
	var v=g.s.temp.v[0]
	var px=x+width*float(v-lo)/float(hi-lo)
	var col=PAPER if hot else AMBER
	ln(px,y-93,px,y+79,col,2.)
	disc(px,y+32,16,SLATE)
	circle(px,y+32,15,col,2.)
	dia(px,y+32,6,col)
	pill("dialshift:0:-1","−",817,489,69,44,false,v>lo,24)
	pill("dialshift:0:1","＋",897,489,69,44,false,v<hi,24)

func transit_signal(t):
	var secs=t.v[0]
	var station=X+DX*17.
	var head=X+DX*secs
	txt("飞掠点",X-34,247,21,CYAN,"bold")
	txt("近台",station-22,247,21,CYAN,"bold")
	# In this diagram horizontal position is time, vertical separation is range.
	for j in range(-6,31):
		var px=X+j*DX
		var major=j%5==0
		ln(px,280,px,459,fade(EC,.14 if major else .055),1.1)
		ln(px,414,px,430 if major else 421,EC,1.6)
		if major and j>=0:center("%02d"%j,px-26,454,52,16,PALE,"mono")
	ln(X,283,station,370,fade(CYAN,.5),2.3)
	ln(station,370,X+30*DX,370,fade(CYAN,.26),1.6)
	for j in 2:
		var xx=X if j==0 else station
		var yy=283 if j==0 else 370
		circle(xx,yy,15.,EC,1.8)
		circle(xx,yy,24.,fade(EC,.4),1.3)
		dia(xx,yy,6.,CYAN)
		ln(xx,yy+24,xx,414,EC,1.2)
	txt("甲",139,331,19,RED)
	ln(X-132,346,X-132,416,RED,2.)
	dia(X-132,345,6,RED)
	txt("21:39:54",111,473,17,RED,"mono")
	center("单程   17 秒",345,276,250,20,PAPER)
	txt("21:40  +  秒",822,248,17,DIM)
	var p=Vector2(minf(head,station),283.+87.*minf(secs/17.,1.))
	ln(X,283,p.x,p.y,CYAN,3.4)
	disc(p.x,p.y,16.,fade(CYAN,.18))
	disc(p.x,p.y,6.5,PAPER)
	if g.cfg.motion and secs>0:
		var time_=fposmod(g.time*.52,1.)
		var wave=Vector2(X,283.).lerp(p,time_)
		disc(wave.x,wave.y,4.,PAPER)
	meter(X,DX*30,363,0,30)
	txt("读针   21:40:%02d"%secs,128,520,22,AMBER,"bold")
	txt("未到近台" if secs<17 else ("刚到近台" if secs==17 else "已过近台 %d 秒"%(secs-17)),461,520,21,CYAN)
	ln(126,554,981,554,LINE)
	txt("哪一份能当作本次飞掠的独立实测？",128,602,22,PAPER)
	g.device.options(1,["甲的完整曲线","乙的两份天线记录","三个站转发的甲"],630)

func compare(t):
	var n=t.v[0]
	txt("模型预计   0.060 至 0.130",131,253,22,AMBER)
	right("单位   米每二次方秒",614,253,360,19,PALE)
	var end=GX+STEP*.130/.003
	ln(GX,304,GX+STEP*50,304,LINE,1.6)
	rect(GX+20*STEP,283,end-(GX+20*STEP),43,fade(AMBER,.29))
	ln(GX+20*STEP,279,GX+20*STEP,433,AMBER,2.)
	ln(end,283,end,327,AMBER,2.)
	center("预计范围",GX+20*STEP,312,end-(GX+20*STEP),20,AMBER,"bold")
	for i in 50:
		var x=GX+STEP*i
		if i<n:rect(x,377,STEP-2,31,CYAN if i==0 else fade(CYAN,.33))
		if i%5==0:ln(x,354,x,369,LINE,2.)
	rect(GX,377,STEP-2,31,CYAN)
	txt("一格   实测上限 0.003",132,453,20,CYAN)
	meter(GX+STEP,49.*STEP,351.,1,50)
	txt("× %d     =     %.3f"%[n,n*.003],133,519,23,PAPER,"bold")
	ln(126,553,981,553,LINE)
	g.device.options(1,["实测允许这组参数","排除档案里的质量与轨道"],577)
	g.device.options(2,["其他天体还得另查","周围没有任何天体"],651)

func draw(b,t):
	var d=g.device
	d.meter.clear()
	photo("portsignal25",Rect2(0,0,W,H),Color(.24,.39,.44),1.13)
	gradient(0,70,1600,830,fade(DEEP,.52),fade(DEEP,.93))
	rect(82,122,946,619,Color("091c2e",.955))
	ln(82,122,1028,122,EC,2.)
	var target="把读针拖到信号刚到近台的时刻" if not t.stage else "把实测尺拉到预计范围的左边界"
	txt(target,123,183,28,PAPER,"heading")
	right("0%d   /   02"%(t.stage+1),771,181,202,18,CYAN,"mono")
	ln(126,204,981,204,LINE,1.4)
	if t.stage:compare(t)
	else:transit_signal(t)
	d.draw_evidence(b,t)
	var label="甲是排程台收下的图。乙是两座天线各自存下的原始记录。" if t.stage==0 else "橙色是模型预计的范围。青色第一格，是实测能容许的最大值。"
	if t.memo!="":label=t.memo
	para(label,92,788,842,21,31,AMBER if t.memo!="" else PALE,"ui",2)
	txt("← →   微调读针       B   查接收日志",92,869,18,DIM)
	pill("devclear","本页复位",983,776,195,61)
	pill("devnext","比对航迹" if not t.stage else "封存结果",1200,776,305,61,true,-1 not in t.v,22)

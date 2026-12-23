extends "res://ui/ink.gd"
# The point of view is always the dispatch desk. Nothing below reads a
# remote state. The pale beam is a prediction based on the player's input.
const START=9*3600+12*60+11
const NOW=9*3600+34*60
const RANGES=[[[1,20],[-10,10],[0,18]],[[0,50],[0,50],[-1,2]]]
const WARM=Color("fcab72")
const BLUE=Color("79bdff")
const NIGHT=Color("081b2a")
var lesson=false
var began=0.
var frozen=false
var hold_time=0.

func reset():
	lesson=false
	frozen=false
	hold_time=0.
	began=g.time

func valid(s,b):
	if s.get("mode","")!="device" or b.get("id","")!="delay":return true
	var t=s.get("temp",{})
	if not t is Dictionary or not t.get("stage") is int or t.stage not in [0,1]:return false
	if not t.get("read") is int or t.read<0 or t.read>=4 or not t.get("v") is Array or t.v.size()!=3:return false
	if not t.get("log") is Array or not t.get("memo") is String:return false
	if not s.get("ev") is Dictionary:return false
	for id in b.keys:
		if not s.ev.get(id) is Dictionary:return false
	for i in 3:
		var limits=RANGES[t.stage][i]
		if not t.v[i] is int or t.v[i]<limits[0] or t.v[i]>limits[1]:return false
	return t.log.is_empty() if t.stage==0 else t.log==[[14,7,10]]

func mistake(t,i):
	if not t.stage:
		if i==0:return "校验记录从发出算到返回。两段路一样长，单程该用其中的几分之几？"
		if i==1:return "同时比对两只钟。井底显示的时间较晚，向加号方向调，单位是秒。"
		return "值班员核对完，第二个人才能签。试办专线不用排队，把这两段用时加起来。"
	if i==0:return "自动回执从井底发出，得再走一程。试着沿青色路线往返一次。"
	if i==1:return "人工答复比自动回执多等了哪两道手续？往返路程相同，别把钟差算成耗时。"
	return "把 09:34 和两条回程的终点比一比。只有井口收到的记录才能算证据。"

func click(id):
	match id:
		"light_example","light_close":
			lesson=not lesson
			frozen=false
			began=g.time
		"light_pause":
			if frozen:began=g.time-hold_time
			else:hold_time=g.time-began
			frozen=not frozen
		"light_replay":
			began=g.time
			frozen=false
		_:return false
	g.sound.fx("tick")
	return true

func stamp(seconds):
	var n=int(seconds)
	return "%02d:%02d:%02d"%[floori(n/3600.),floori(n/60.)%60,n%60]

func beacon(x,y,c,near):
	disc(x,y,22,NIGHT)
	circle(x,y,19,fade(c,.55),1.8)
	for k in 3:
		var a=TAU*k/3.+(.3 if near else -.3)
		g.draw_arc(Vector2(x,y),24,a,a+1.1,12,c,2.3,true)
	if near:
		dia(x,y,11,c,false)
		dia(x,y,5,c)
	else:
		for n in range(-1,2):
			ln(x-8,y+n*5,x+8,y+n*5,c,2.5)

func pulse(x,y,c):
	disc(x,y,12,fade(c,.19))
	disc(x,y,6,c)
	disc(x,y,2,PAPER)

func circuit(t):
	# Synchronized outbound pulse, then two independent paths. The automatic
	# ack returns while the human desk is still busy. Display offsets never
	# change the position, speed or departure of the physical pulses.
	var v=t.log[0] if t.stage==1 else t.v
	var one=3 if lesson else int(v[0])
	var work=2 if lesson else int(v[2])
	var delay=0 if lesson else int(v[1])
	var period=float(one*2+work)
	var now=hold_time if frozen else g.time-began
	var phase=clampf(fposmod(now,9.)/7.6,0.,1.) if g.cfg.motion else 1.
	var at=phase*period
	var start=8*3600 if lesson else START
	var show=stamp(start+int(at*60.))
	var x0=190.
	var x1=913.
	var y=345.
	var c=BLUE if lesson else MINT
	txt("练习线路   /   独立示范" if lesson else "井口    /    本地推演",123,245,20,c,"bold")
	fit("模拟时刻  "+show,457,245,290,19,PAPER,"mono")
	if g.cfg.motion:
		pill("light_pause","继续" if frozen else "暂停",789,219,86,38,false,true,16)
		pill("light_replay","重放",887,219,92,38,false,true,16)
	txt("井口",167,302,19,PALE,"bold")
	txt("井底",890,302,19,PALE,"bold")
	for n in 16:
		var x=lerpf(x0+35,x1-35,n/15.)
		ln(x,y-23,x,y+23,fade(c,.10))
	for lane in [-1,0,1]:
		var level=y+lane*22.
		var tone=WARM if lane==1 else c
		var points=PackedVector2Array([Vector2(x0,y),Vector2(x0+44,level),Vector2(x1-44,level),Vector2(x1,y)])
		g.draw_polyline(points,fade(tone,.58 if lane else .82),2.2,true)
		var sign=1 if lane==0 else -1
		for x in [317,547,777]:
			poly([Vector2(x+sign*6,level),Vector2(x-sign*3,level-4),Vector2(x-sign*3,level+4)],tone)
	beacon(x0,y,c,true)
	beacon(x1,y,WARM,false)
	if at<one:pulse(lerpf(x0,x1,at/one),y,c)
	else:
		for i in 2:
			var f=clampf((at-one-i*work)/one,0.,1.)
			var q=lerpf(x1,x0,f)
			var bend=clampf(minf(x1-q,q-x0)/44.,0.,1.)
			pulse(q,y+(22. if i else -22.)*bend,WARM if i else c)
	if at>=one and at<one+work:
		g.draw_arc(Vector2(x1,y),30,-PI/2.,-PI/2.+TAU*(at-one)/maxf(1,work),40,WARM,2.8,true)
	txt("收件即回",125,412,18,c,"bold")
	txt("复签后回",844,412,18,WARM,"bold")
	var phase_label="申请发往井底"
	if at>=one:phase_label="自动回执已发出，等待复签"
	if at>=one+work:phase_label="两份回件都在路上"
	if at>=one*2:phase_label="自动回执已到，人工答复还没到"
	if at>=period:phase_label="两份回件均已到达"
	center(phase_label,233,411,584,19,PAPER)
	if lesson:
		center("练习线路单程 3 分钟，复签用 2 分钟。08:00 发出，08:06 和 08:08 先后收到回件。",106,464,894,18,BLUE)
	elif t.stage==0:
		center("按当前设置，申请到达时井底的钟显示  "+stamp(START+one*60+delay),155,463,787,19,PALE)
	else:
		center("申请发出于 09:12:11     /     两次返回都按井口时间计算",145,464,812,19,PALE)

func return_rail(t,i,o):
	var y=497.+i*65.
	var x=395.
	var width=374.
	var val=t.v[i]
	var c=MINT if i==0 else WARM
	o.meter[i]=[x,width,0,50]
	txt("自动回执" if i==0 else "人工答复",122,y+26,19,c,"bold")
	txt(str(val)+" 分后",226,y+26,17,PALE)
	pill("dialshift:%d:-1"%i,"−",315,y,49,40,false,val>0,21)
	var hot=hit("slider:"+str(i),x-11,y-5,width+22,54)
	ln(x,y+20,x+width,y+20,LINE,2.)
	var q=x+val*width/50.
	ln(x,y+20,q,y+20,c,2.5)
	for k in 51:
		var xk=x+width*k/50.
		var h=9 if k%5==0 else 3
		ln(xk,y+20-h,xk,y+20+h,fade(c,.46))
	var mark=x+width*(NOW-START)/3000.
	ln(mark,y-4,mark,y+44,fade(PAPER,.82),1.6)
	dia(q,y+20,11,c)
	dia(q,y+20,5,NIGHT)
	if hot:circle(q,y+20,16,fade(c,.7))
	pill("dialshift:%d:1"%i,"＋",798,y,49,40,false,val<50,21)
	txt(stamp(START+val*60),867,y+28,20,c,"mono")

func draw(b,t,o):
	o.meter={}
	gradient(0,84,1600,816,fade(DEEP,.25),fade(DEEP,.82))
	txt("03    /    光程对时",92,136,18,MINT,"bold")
	fit(b.get("brief25",b.goal),88,181,733,26,PAPER,"heading")
	pill("light_example","返回本案" if lesson else "看示范",838,136,174,50,lesson,true,19)
	rect(83,203,947,542,fade(NIGHT,.95))
	corner(83,203,947,542,BLUE if lesson else MINT,19.)
	ln(118,270,997,270,LINE)
	circuit(t)
	if not lesson and not t.stage:
		o.scale_bar(0,"单程要走多久",495,1,20,"分")
		o.scale_bar(1,"井底钟比井口钟快",563,-10,10,"秒")
		o.scale_bar(2,"人工手续共需",631,0,18,"分")
		txt("拖动光标或按加减键。负数表示井底的钟较慢。",122,720,18,DIM)
	elif not lesson:
		for i in 2:return_rail(t,i,o)
		txt("白线标出 09:34。此刻井口能确认什么？",122,644,19,PALE,"bold")
		o.options(2,["已发，仍在等回执","井底的人已读过","井底拒绝回复"],665)
	o.draw_evidence(b,t)
	if lesson:
		rect(90,479,934,261,Color("0d263a"))
		txt("试着跟一次信号",132,530,24,BLUE,"bold")
		txt("去程三分钟。信一到井底，自动回执就沿原路返回。",133,579,21,PAPER)
		txt("值班员多花两分钟复签，人工答复也就晚两分钟到。",133,621,21,PAPER)
		txt("回到本案，读右边四份记录，再调光标。这次练习不会改变你的答案。",133,689,19,PALE)
		pill("light_close","返回本案    ›",1200,776,305,61,true,true,22)
		return
	if o.pulse>0:frame(83,203,947,542,fade(RED,o.pulse))
	var help="沿两条刻度分别标出最早到达时间，再判断井口现在能确认的事。" if t.stage else "选右侧材料，依次核对往返时间、校时记录和办理规程。上方光路随设置变化。"
	para(t.memo if t.memo!="" else help,88,805,854,19,29,RED if t.memo!="" else PALE,"ui",2)
	pill("devclear","本页重置",983,776,196,61)
	pill("devnext","比较回件时间    ›" if not t.stage else "提交判断    ›",1200,776,305,61,true,t.stage==0 or t.v[2]!=-1,22)

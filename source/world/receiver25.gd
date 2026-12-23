extends "res://ui/ink.gd"
# Three local read heads, one pulse per serial. Duplicate, stale and
# incomplete returns are deliberately different from a missing serial.
const EMPTY={"slot":0,"viewed":1,"missing":0}
const RING=Vector2(447,471)
const WATER=Color("6bb1d2")
const BLUE=Color("123757")
const BRASS=Color("e8b775")
const MARINE=Color("081d32")
const PAIR=["本轮","上轮","未验"]
const NAMES=["前槽","中槽","后槽"]
var touch=-100.
func active():
	return g.s.get("mode","")=="dial" and g.s.chapter=="090" and g.flow.active().has("pulses25")
func count(bits):
	var n=0
	for i in 12:
		if bits&(1<<i):n+=1
	return n
func valid(s,b):
	if s.get("mode","")!="dial":return true
	var t=s.temp
	if not b.has("pulses25"):return not t.has("receiver25")
	if not t.has("receiver25"):return true
	var d=t.receiver25
	if not d is Dictionary:return false
	for k in ["slot","viewed","missing"]:
		if not d.get(k) is int:return false
	return d.slot in range(3) and d.viewed in range(1,8) and d.viewed&1 and d.viewed&(1<<d.slot) and d.missing in range(4096) and count(d.missing)==t.n
func expected(data):
	var bits=4095
	for tray in data:
		for sample in tray:
			if sample[1]==0:bits&=~(1<<(int(sample[0])-1))
	return bits
func hint(deep):
	if deep:return "把三组写着“本轮”的编号放在一起。重号只算一次。环上剩下的号都要标记，包括只在上轮出现的和还没验过的。"
	return "先看前槽，再碰中槽和后槽。找遍三处，都没有本轮回执的编号才算缺帧。点圆环上的编号做标记。"
func feedback(data,d):
	if d.viewed!=7:return "还没看完三个槽。同一帧可能从另一处传回来。"
	var correct=expected(data)
	for i in 12:
		if d.missing&(1<<i) and (correct&(1<<i))==0:
			for k in 3:
				for record in data[k]:
					if record[0]==i+1 and record[1]==0:
						return "%02d 号在%s有本轮回执，已经收到了。再点一下，撤下标记。"%[i+1,NAMES[k]]
	for i in 12:
		if (d.missing&(1<<i))==0 and correct&(1<<i):
			for k in 3:
				for record in data[k]:
					if record[0]==i+1 and record[1]!=0:
						return "%s的 %02d 号标的是“%s”。这能证明本轮收到了吗？"%[NAMES[k],i+1,PAIR[int(record[1])]]
			return "还有编号在三处都找不到。按顺时针从 01 号再看一圈。"
	return ""
func click(id):
	var t=g.s.temp
	if not t.has("receiver25"):t.receiver25=EMPTY.duplicate()
	var d=t.receiver25
	var b=g.flow.active()
	if id in ["inc","dec"]:
		id="pickup25:"+str(posmod(d.slot+(1 if id=="inc" else -1),3))
	if id.begins_with("pickup25:"):
		var i=int(id.get_slice(":",1))
		if i not in range(3):return
		d.slot=i
		d.viewed|=1<<i
		touch=g.time
		g.sound.fx("scan",.58,.96+.1*i)
	elif id.begins_with("dropout25:"):
		var i=int(id.get_slice(":",1))
		if i not in range(12):return
		d.missing^=1<<i
		g.sound.fx("clack",.57,.96+.013*i)
	elif id=="resetpulse":d.missing=0
	elif id=="submit":
		var why=feedback(b.pulses25,d)
		t.n=count(d.missing)
		if why=="" and t.n==b.answer:
			g.s.log.append(["台架复验","三个接收槽共七个不同的有效编号。未证实的五帧留空。",g.s.loc])
			g.cases.say_after(b.done)
		elif d.viewed==7:g.cases.miss(why)
		else:
			t.memo=why
			g.checkpoint()
		return
	else:return
	t.n=count(d.missing)
	t.memo=""
	g.checkpoint()
func bulb(i):
	return RING+Vector2.UP.rotated(TAU*i/12.)*257.
func draw():
	var b=g.flow.active()
	var t=g.s.temp
	var d=t.get("receiver25",EMPTY)
	var tm=g.time if g.cfg.motion else .0
	var step=smoothstep(.0,.32,g.time-touch) if g.cfg.motion else 1.
	photo("shafttest25",Rect2(0,0,W,H),Color("435570"),1.29)
	gradient(0,70,W,H,fade(DEEP,.54),fade(DEEP,.87))
	# The brass ring expands in place. Its discrete sockets have a real state.
	disc(447,475,332,fade(DEEP,.86))
	circle(447,471,315,BRASS,3.)
	circle(447,471,308,BLUE,8.)
	circle(447,471,196,BRASS,3.)
	disc(447,471,186,MARINE)
	circle(447,471,179,fade(WATER,.39),1.9)
	for n in 84:
		var ray=Vector2.UP.rotated(TAU*n/84.)
		var p=RING+ray*298.
		var q=p-ray*(14 if n%7==0 else 6)
		ln(p.x,p.y,q.x,q.y,BRASS,1.6)
	if g.cfg.motion:
		var ang=tm*.53
		g.draw_arc(RING,174,ang,ang+.87,47,fade(MINT,.5),2.7,true)
	for i in 12:
		var p=bulb(i)
		var marked=d.missing&(1<<i)
		var hot=hit("dropout25:"+str(i),p.x-45,p.y-44,90,88)
		disc(p.x,p.y,43,fade(DEEP,.87))
		circle(p.x,p.y,39,MINT if hot else SUN if marked else BRASS,4.1 if hot else 2.8)
		disc(p.x,p.y,32,SUN if marked else BLUE)
		center("%02d"%(i+1),p.x-37,p.y+10,74,27,INK if marked else PAPER,"mono")
		if marked:dia(p.x,p.y+37,7,PAPER)
	center("缺帧标记",301,409,292,23,PALE,"bold")
	center("%02d"%count(d.missing),308,506,278,76,SUN,"mono")
	center("再点一次可撤回",303,556,288,19,LIT)
	fit("白栩    /    旧港中继站     ·     独立接收台",77,137,672,20,LIT,"bold")
	fit("哪些帧还不能签收？",860,170,657,39,PAPER,"heading")
	para("一轮发出十二帧。查遍三个槽，只认本轮，重发只算一次。在左边标出缺了哪些号。",865,221,642,22,33,PALE,"ui",3)
	for j in 3:
		var x=861+220*j
		var seen=d.viewed&(1<<j)
		var lit=hit("pickup25:"+str(j),x,307,203,74)
		var color_=MINT if j==d.slot else PAPER if lit else DIM
		rect(x,307,203,74,fade(BLUE,.87))
		rect(x,377,203,3,color_)
		disc(x+25,344,7,MINT if seen else LINE)
		center(NAMES[j]+(" · 已查" if seen else " · 待查"),x+28,352,165,20,color_,"bold")
	for j in 4:
		var record=b.pulses25[d.slot][j]
		var k=int(record[1])
		var y=423+60*j
		var ink=[LIT,SUN,RED][k]
		var start=873.+(1.-step)*15.
		ln(865,y+25,1502,y+25,fade(WATER,.36))
		txt("%02d 号"%int(record[0]),start,y+6,23,PAPER,"bold")
		var size=step*4.+.5
		for q in 76:
			var amp=2.+size*exp(-pow((q-27.)/10.,2.))*3.7
			var h=amp*sin(q*1.85+record[0])
			ln(start+133.+4.*q,y-2.,start+133.+4.*q,y+h-2.,ink,2.)
		right(PAIR[k],1324,y+6,164,22,ink,"bold")
	if t.memo!="":para(t.memo,861,694,636,21,31,RED,"ui",3)
	else:fit("←  →   切换接收槽      /      选环上的编号标记缺帧",862,711,660,19,DIM)
	pill("resetpulse","清掉标记",860,790,199,61,false,true,21)
	pill("submit","签收其余各帧     ›",1084,790,425,61,true,true,22)

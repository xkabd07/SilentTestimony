extends "res://ui/ink.gd"

# The two movable index marks are hypotheses, never timestamps on the
# original record. Time is represented by minutes since local dispatch.
const CELADON=Color("71e6d8")
const SLATE=Color("102744")
const IVORY=Color("ffdb9c")
const X0=348.
const PITCH=35.
const LOCAL=303.
const REMOTE=463.
const SPAN=32
const REST=[7,19]
var held=-1
var preview=-1
var lesson=false
var zero=.0
var demonstration=0

func active():
	return g.s.get("mode","")=="sort" and g.s.get("temp",{}).has("flight25")

func init():
	held=-1
	lesson=false
	preview=-1
	zero=g.time
	if g.s.get("mode","")!="sort" or not g.flow.active().has("flight25"):return
	var t=g.s.temp
	if t.has("flight25"):return
	# Preserve any pre-upgrade yes/no marks as marginalia. They are not
	# proof that the player has reconstructed the travel of this request.
	t.flight25={"ver":1,"pins":REST.duplicate(),"selected":0,"fixed":false,"q":0,
			"answers":[-1,-1,-1,-1,-1],"prior":t.slots.duplicate(),"error":-1}
	t.memo=""

func correct(a,m):
	return m.pins[0]==int(a.leg) and m.pins[1]==2*int(a.leg)

func valid(s,b):
	if s.get("mode","")!="sort":return true
	var t=s.get("temp",{})
	if not b.has("flight25"):return not t.has("flight25")
	if not t.get("slots") is Array or t.slots.size()!=5 or not t.get("order") is Array or t.order.size()!=5:return false
	for k in 5:
		if k not in t.order or not t.slots[k] is int or t.slots[k] not in [-1,0,1]:return false
	for id in b.flight25.evidence:
		if not s.get("ev",{}).get(id,{}).get("note") is String:return false
	if not t.has("flight25"):return true
	var m=t.flight25
	if not m is Dictionary or not m.get("ver") is int or m.get("ver",0)!=1 or not m.get("fixed") is bool:return false
	if not m.get("pins") is Array or m.pins.size()!=2:return false
	for k in m.pins:
		if not k is int or k<0 or k>SPAN:return false
	for k in ["answers","prior"]:
		if not m.get(k) is Array or m[k].size()!=5:return false
	for k in 5:
		if not m.prior[k] is int or m.prior[k]!=t.slots[k] or not m.answers[k] is int or m.answers[k] not in [-1,0,1,2]:return false
		if m.answers[k]!=-1 and not m.fixed:return false
	if not m.get("q") is int or not m.get("error") is int or not m.get("selected") is int:return false
	if m.get("q",-1) not in range(5) or m.get("selected",-1) not in [0,1]:return false
	if m.get("error",-2) not in range(-1,5):return false
	if m.error>=0 and (not m.fixed or m.q!=m.error or m.answers[m.q]<0 or m.answers[m.q]==int(b.flight25.rows[m.q][3])):return false
	return not m.fixed or correct(b.flight25,m)

func hint(deep=false):
	var m=g.s.temp.flight25
	if lesson:return "示范用的是另一条线。出站到对方收件是一程，回件抵达本站还要再走一程。按“回到原件”继续。"
	if m.fixed:
		var row=g.flow.active().flight25.rows[m.q]
		return row[4] if deep else "对照左边的原件和上方的光路图。看看两地的记录各写了哪一步，别把两处回执混在一起。"
	return "从 23:28 起往后数十四格，放下远端收件标。再从那个时刻往后数十四格，放下本站回件标。" if deep else "假设对方收到就回信。去程和回程各用十四分钟，开工时间不会改变信号的速度。"

func stamp(a,minute):
	var n=posmod(int(a.departure)+int(minute),1440)
	return "%02d:%02d"%[floori(n/60.),n%60]

func axis(k):
	return REMOTE if k==0 else LOCAL

func point(k,minute):
	return Vector2(X0+minute*PITCH,axis(k))

func minute_at(px):
	return clampi(roundi((px-X0)/PITCH),0,SPAN)

func down(id,p):
	held=-1
	if g.s.temp.flight25.fixed or lesson:return
	if id.get_slice(":",0) in ["cursor25","ruler25"]:
		held=int(id.get_slice(":",1))
		preview=minute_at(p.x)

func move(p):
	if held>=0:preview=minute_at(p.x)

func drop(id,dest,p):
	var grip=held
	held=-1
	if grip>=0:
		if absf(p.y-axis(grip))<=74. and p.x>=X0-25. and p.x<=X0+PITCH*SPAN+30.:
			set_pin(grip,minute_at(p.x))
		else:g.s.temp.memo="已放回原处。把时标放在同一条轨道上，松手后再核对。"
		return
	if id==dest:click(id)

func set_pin(i,n):
	var t=g.s.temp
	if t.flight25.fixed or lesson:return
	t.flight25.pins[i]=clampi(n,0,SPAN)
	t.flight25.selected=i
	t.memo=""
	g.sound.fx("tick",.31,.96+i*.11)
	g.checkpoint()

func key(code):
	if not active() or lesson or g.s.temp.flight25.fixed:return false
	var m=g.s.temp.flight25
	if code in [KEY_LEFT,KEY_RIGHT]:
		set_pin(m.selected,m.pins[m.selected]+(1 if code==KEY_RIGHT else -1))
	elif code in [KEY_UP,KEY_DOWN]:
		m.selected=0 if code==KEY_DOWN else 1
		g.reset_focus()
	else:return false
	return true

func click(id):
	var t=g.s.temp
	var m=t.flight25
	var b=g.flow.active()
	var a=b.flight25
	var key_=id.get_slice(":",0)
	var i=int(id.get_slice(":",1))
	if id=="demo25" and not m.fixed:
		lesson=not lesson
		demonstration=0
		zero=g.time
		held=-1
		g.reset_focus()
		return
	if lesson:
		if id=="demoNext25":
			demonstration=(demonstration+1)%3
			zero=g.time
		return
	if not m.fixed:
		if key_ in ["cursor25","ruler25","leg25"] and i in [0,1]:
			m.selected=i
		elif key_=="nudge25" and i in [-1,1]:
			set_pin(m.selected,m.pins[m.selected]+i)
			return
		elif id=="clear":
			m.pins=REST.duplicate()
			m.selected=0
			t.memo=""
		elif id=="submit":
			if not correct(a,m):
				var k=0 if m.pins[0]!=int(a.leg) else 1
				m.selected=k
				var offset=m.pins[k]-(m.pins[0] if k==1 else 0)
				var leg_name="去程" if k==0 else "回程"
				var message=leg_name+"只走了 %d 分钟，信号还在路上。"%offset if offset<a.leg else leg_name+"用了 %d 分钟。只算传输，不用加上等人签字的时间。"%offset
				if offset<=0:message="对方要先收到这份申请才能回信。两地之间的传输也得花时间。"
				g.cases.miss(message)
				return
			m.fixed=true
			zero=g.time
			t.memo=""
			g.sound.fx("signal",.48)
		else:return
	elif id=="repeat25":
		zero=g.time
		g.sound.fx("signal",.48)
		return
	elif key_=="review25" and i in range(5):
		m.q=i
		m.error=-1
		t.memo=""
	elif key_=="conclude25" and i in range(3):
		m.answers[m.q]=i
		m.error=-1
		t.memo=""
	elif id=="next25":
		if m.answers[m.q]<0:
			t.memo="先点选一条结论。仍有疑问，可以先看别的原件。"
			return
		for step in range(1,6):
			var at_=(m.q+step)%5
			if m.answers[at_]==-1 or -1 not in m.answers:
				m.q=at_
				break
		m.error=-1
		t.memo=""
	elif id=="submit":
		for k in 5:
			if m.answers[k]<0:
				m.q=k
				m.error=-1
				t.memo="这份原件还没核对。"
				break
			if m.answers[k]!=int(a.rows[k][3]):
				m.q=k
				m.error=k
				g.cases.miss(a.rows[k][4])
				return
		if -1 not in m.answers:
			for k in 5:t.slots[k]=int(b.items[k][1])
			g.s.log.append(["链路复核","申请最早 %s 才到远端。对方马上回信，本站也得等到 %s 才收得到。开工时，申请还在路上。"%[stamp(a,m.pins[0]),stamp(a,m.pins[1])],g.s.loc])
			g.cases.say_after(b.done)
			return
	else:return
	g.reset_focus()
	g.sound.fx("tick",.4)
	g.checkpoint()

# Two station times expressed on one clock. The moving light only appears
# once the player's geometric construction is physically possible.
func ray(p,q,c,amount,solved):
	var d=q-p
	if not solved:
		for i in range(0,24,2):
			var pt=p+d*(i/24.)
			var end=p+d*((i+1)/24.)
			ln(pt.x,pt.y,end.x,end.y,fade(c,.58),2.)
		return
	ln(p.x,p.y,q.x,q.y,fade(c,.44),2.)
	var lead=p.lerp(q,amount)
	ln(p.x,p.y,lead.x,lead.y,c,3.)
	if amount>0. and amount<1.:
		var tail=p.lerp(q,maxf(0.,amount-.1))
		ln(tail.x,tail.y,lead.x,lead.y,fade(c,.38),8.)
		circle(lead.x,lead.y,11,fade(c,.55),2.)
		disc(lead.x,lead.y,5,PAPER)

func track(a,m):
	var pins=m.pins.duplicate()
	if held>=0 and not lesson:pins[held]=preview
	var solved=m.fixed or lesson
	var start=Vector2(X0,LOCAL)
	var stop=point(0,pins[0])
	var home=point(1,pins[1])
	var works=X0+PITCH*a.work
	var clockage=maxf(.0,g.time-zero)
	var now=clampf(clockage/1.55,0.,2.) if g.cfg.motion else 2.
	if lesson:now=clampf(now,0.,1.)+demonstration-1
	if solved:
		if not lesson or demonstration>0:
			if not lesson or demonstration>1:ray(stop,home,IVORY,clampf(now-1.,0.,1.),true)
			ray(start,stop,CELADON,clampf(now,0.,1.),true)
	else:
		ray(start,stop,CELADON,0.,false)
		ray(stop,home,IVORY,0.,false)
	for i in range(0,SPAN+1):
		var x=X0+i*PITCH
		var big=i%4==0
		var r=10 if big else 5
		if big:
			ln(x,LOCAL-23,x,REMOTE+21,fade(PALE,.14))
			center(stamp(a,i),x-46,270,92,18,DIM,"mono")
		for y in [LOCAL,REMOTE]:ln(x,y-r,x,y+r,fade(PALE,.72 if big else .5),1.4 if big else 1.)
	for k in [1,0]:
		var y=axis(k)
		var hot=hit("ruler25:"+str(k),X0-17,y-27,SPAN*PITCH+34,54,not solved)
		var selected=not solved and k==m.selected
		var ink=CELADON if k==0 else IVORY
		ln(X0-18,y,X0+SPAN*PITCH+18,y,ink if selected or hot else DIM,2.)
		if selected or hot:rect(X0-17,y-23,SPAN*PITCH+34,46,fade(ink,.065))
		var xx=96.
		for j in 2:
			g.draw_arc(Vector2(xx,y),12+7*j,-.94,.94,22,ink,2.,true)
		disc(xx,y,4.5,ink)
		txt("远端授权台" if k==0 else "本站",139,y+8,23,PAPER,"bold")
		if not lesson:
			if k==1:txt("申请发出 · 灯亮",138,y+41,17,DIM)
			elif not m.fixed:txt("最早收到申请",138,y+41,17,DIM)
	disc(start.x,start.y,10,DEEP)
	circle(start.x,start.y,10,CELADON,2.)
	disc(start.x,start.y,5,CELADON)
	if not lesson:
		ln(works,LOCAL+15,works,REMOTE-14,fade(RED,.75),1.6)
		disc(works,LOCAL,6,RED)
		var xpos=works-163
		rect(xpos,LOCAL+53,154,40,Color("3a2330"))
		center(stamp(a,a.work)+"  开工",xpos,LOCAL+80,154,19,Color("ffb59d"),"bold")
	for k in 2:
		if lesson and k>=demonstration:continue
		var p=stop if k==0 else home
		var c=CELADON if k==0 else IVORY
		var hover=hit("cursor25:"+str(k),p.x-20,p.y-24,40,48,not solved)
		var picked=not solved and (held==k or (held<0 and m.selected==k) or hover)
		if picked:circle(p.x,p.y,21,c,2.)
		dia(p.x,p.y,15,c)
		dia(p.x,p.y,7,DEEP)
		var tx=clampf(p.x-84,318,1369)
		var ty=REMOTE+26 if k==0 else LOCAL-109
		if k==0:ln(p.x,ty,p.x,p.y+15,c,1.6)
		else:
			ln(p.x,ty+42,p.x,ty+54,c,1.6)
			ln(p.x,LOCAL-26,p.x,LOCAL-15,c,1.6)
		rect(tx,ty,168,42,c if picked else Color("132c42"))
		center(("收件 " if k==0 else "回件 ")+stamp(a,pins[k]),tx,ty+29,168,21,INK if picked else c,"bold")
	if not solved and held>=0:
		var loc=point(held,preview)
		ln(loc.x,loc.y-57,loc.x,loc.y+55,PALE,1.6)
	if solved and not lesson:
		txt("往返下限   %d 分钟"%(2*int(a.leg)),81,222,20,IVORY,"bold")
		if g.cfg.motion:pill("repeat25","重放光路",82,495,178,46,false,true,19)

func study(a,m):
	var k=m.q
	var row=a.rows[k]
	var ev=g.s.ev[a.evidence[int(row[1])]]
	var sz=[20,22,24][int(g.cfg.size)]
	var old=m.prior[k]
	ln(610,560,610,785,LINE)
	txt("案卷摘录    /    "+ev.name,76,595,21,CELADON,"bold")
	para(ev.note,76,634,502,sz,32,PAPER,"ui",5)
	if old>=0:
		fit("旧笔记   "+g.flow.active().items[k][0]+" · "+g.flow.active().groups[old],76,797,505,18,DIM)
	fit(row[0],652,596,874,sz+2,PAPER,"bold")
	for i in 3:
		var y=615+i*56
		var hot=hit("conclude25:"+str(i),651,y,868,50)
		var active_=m.answers[k]==i
		var ink=RED if m.error==k and active_ else CELADON
		if active_ or hot:rect(651,y,868,50,fade(ink,.2 if active_ else .12))
		ln(651,y+50,1519,y+50,fade(DIM,.26))
		circle(677,y+25,10,ink if hot or active_ else DIM,1.6)
		if active_:disc(677,y+25,5,ink)
		fit(row[2][i],706,y+33,785,sz,ink if active_ else PAPER)
	for i in 5:
		var x=952+i*69
		pill("review25:"+str(i),str(i+1),x,118,58,49,k==i,true,21)
		if m.answers[i]!=-1:rect(x,171,58,3,RED if i==m.error else CELADON)
	right("已核对   %d / 5"%(5-m.answers.count(-1)),1311,153,203,20,IVORY,"bold")
	var completed=-1 not in m.answers
	if not completed:pill("next25","下一份",1282,804,238,60,true,true,22)
	else:pill("submit","提交复核",1282,804,238,60,true,true,22)
	if g.s.temp.memo!="":para(g.s.temp.memo,77,837,1168,sz,30,RED,"ui",2)
	else:txt("点击上方编号可回看。只签手头材料能证明的事。",77,851,sz,PALE)

func draw():
	var t=g.s.temp
	var m=t.flight25
	var a=g.flow.active().flight25
	var sz=[20,22,24][int(g.cfg.size)]
	rect(0,84,1600,816,fade(Color("07142a"),.89))
	gradient(0,175,1600,382,fade(SLATE,.59),fade(DEEP,.23))
	gradient(0,544,1600,356,fade(DEEP,.87),DEEP)
	txt("28    /    深井   ·   光路复核" if not lesson else "练习    /    单程  8 分钟",73,128,20,CELADON,"bold")
	var title="开工前，本站来得及收到远端的回信吗？"
	if lesson:title="收到就回信，最快要多久？"
	elif m.fixed:title="昨晚这张申请，哪些事已经查清了？"
	fit(title,72,171,848,31,PAPER,"heading")
	ln(72,554,1523,554,LINE)
	if lesson:
		track({"departure":540,"leg":8,"work":5},{"pins":[8,16],"fixed":true})
		pill("demo25","回到原件",1275,117,238,54,false,true,22)
		var tips=["09:00，申请离开本站。亮灯的时间就在这里。","从发出位置向右数八格，在下方轨道标出远端收到申请的时间。","即使对方立刻回信，也得从远端的收件时刻再往后数八格。"]
		txt("演示    %d  /  3"%(1+demonstration),74,629,23,IVORY,"bold")
		para(tips[demonstration],74,693,1085,sz+2,39,PAPER)
		txt("本次示范使用练习数据，原件上的标记会保留。",74,835,20,DIM)
		pill("demoNext25","下一步" if demonstration<2 else "再看一遍",1236,671,277,61,true,true,21)
		return
	track(a,m)
	if m.fixed:study(a,m);return
	pill("demo25","看一次示范",1276,117,238,53,false,true,21)
	txt("每格 1 分钟",84,224,20,IVORY,"bold")
	txt("12 月 24 日    /    本站提交联",75,605,21,CELADON,"bold")
	para("23:28 发出申请，确认灯随即亮起。单程要走十四分钟。先假设对方收到就回信。",76,652,500,sz,35,PAPER)
	ln(616,588,616,763,LINE)
	for i in 2:
		var pos=653+i*448
		var n=preview if held==i else m.pins[i]
		var label=("①  远端最早收到" if i==0 else "②  本站最早收回信")+"   "+stamp(a,n)
		pill("leg25:"+str(i),label,pos,595,411,59,m.selected==i,true,sz)
	para("拖动菱形时标，或直接点两条轨道。上下键换轨，左右键微调。",657,706,862,sz,32,PALE)
	pill("nudge25:-1","− 1 分",661,800,129,62,false,true,20)
	pill("nudge25:1","＋ 1 分",801,800,129,62,false,true,20)
	pill("clear","重置",965,800,138,62,false,true,20)
	pill("submit","核对两处时标",1137,800,380,62,true,true,22)
	if t.memo!="":para(t.memo,76,814,551,sz,31,RED,"ui",3)
	else:para("虚线是你的推算。核对通过后，智核会重放信号沿途的位置。",76,813,529,sz,32,DIM)

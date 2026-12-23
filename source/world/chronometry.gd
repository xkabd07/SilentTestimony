extends "res://ui/ink.gd"
# Local readout, not a universal clock. The player chooses the evidence
# and the scope of the claim. The instrument just converts their readings.
const AT=Vector2(412,473)
const START=PI*.735
const SPAN=PI*1.53
const AQUA=Color("9bf3e9")
const GOLD=Color("ffd297")
const LAYER=Color("0a1b2c")
const SILVER=Color("7596af")

func active():
	return not g.s.is_empty() and g.s.get("mode","")=="dial" and g.flow.active().has("chronometry")

func valid(s,b):
	if s.mode!="dial" or not b.has("chronometry"):return true
	var t=s.temp
	var c=b.chronometry
	if not t.get("slots") is Array or not t.get("selected") is int:return false
	if t.slots.size()>c.pick or t.selected< -1 or t.selected>=c.choices.size():return false
	if t.slots.size()!=c.pick and t.selected!=-1:return false
	for n in t.slots:
		if not n is int or n<0 or n>=c.points.size() or t.slots.count(n)!=1:return false
	for note in c.points:
		if not s.ev.has(note[3]):return false
	return true

func hint(deep):
	var c=g.flow.active().chronometry
	return c.hint2 if deep else c.hint

func value(c,t):
	if c.pick==1:return int(c.points[t.slots[0]][0]+c.diff[t.selected]-c.ref)
	return int(c.points[t.slots[1]][0]-c.points[t.slots[0]][0])

func stamp(c,offset):
	var raw=int(c.base+offset)
	if c.unit=="秒":
		return "%02d:%02d:%02d"%[floori(raw/3600.),floori(raw/60.)%60,raw%60]
	return "%02d:%02d"%[floori(raw/60.)%24,raw%60]

func click(id):
	var t=g.s.temp
	var b=g.flow.active()
	var c=b.chronometry
	var piece=id.get_slice(":",0)
	var n=int(id.get_slice(":",1))
	match piece:
		"read","arc":
			if n<0 or n>=c.points.size():return
			if n in t.slots:t.slots.erase(n)
			elif t.slots.size()<c.pick:t.slots.append(n)
			else:t.slots[t.slots.size()-1]=n
			t.selected=-1
			t.memo=""
			g.sound.fx("ink")
		"interpret":
			if n<0 or n>=c.choices.size() or t.slots.size()!=c.pick:return
			t.selected=n
			t.memo=""
			g.sound.fx("link")
		"stepback","clear":
			if piece=="clear":t.slots.clear()
			elif t.selected<0 and not t.slots.is_empty():t.slots.pop_back()
			t.selected=-1
			t.memo=""
		"inc","dec":g.move_focus(1 if piece=="inc" else -1);return
		"submit":
			if t.slots.size()!=c.pick or t.selected<0:return
			for k in t.slots.size():
				if t.slots[k]!=int(c.targets[k]):
					g.cases.miss(c.error if k==0 else c.error2)
					t.slots.resize(k)
					t.selected=-1
					g.checkpoint()
					return
			var got=value(c,t)
			if t.selected!=int(c.right):
				g.cases.miss(c.fault[t.selected])
				t.selected=-1
				g.checkpoint()
				return
			if got!=int(b.answer):
				g.cases.miss("两处读数没对上。请撤回读数，重新检查来源。")
				return
			t.n=got
			g.cases.say_after(b.done)
			return
		_:return
	g.checkpoint()

func angle(c,v):return START+SPAN*v/c.span

func xy(a,r):return AT+Vector2.RIGHT.rotated(a)*r

func ring(c,t):
	var choices=t.slots
	var moving=g.cfg.motion
	var phase=g.time if moving else 0.
	for q in [[306.,.13],[290.,.29],[274.,.84]]:
		disc(AT.x,AT.y,q[0],fade(LAYER,q[1]))
	circle(AT.x,AT.y,277,fade(SILVER,.62),1.)
	circle(AT.x,AT.y,272,fade(SILVER,.32),2.)
	for i in 3:
		g.draw_arc(AT,285,phase*.047+i*TAU/3.,phase*.047+i*TAU/3.+.43,30,fade(AQUA,.49),1.55,true)
	g.draw_arc(AT,217,START,START+SPAN,160,fade(SILVER,.66),1.5,true)
	g.draw_arc(AT,194,START,START+SPAN,160,fade(AQUA,.15),1.,true)
	for i in int(c.span)+1:
		var th=angle(c,i)
		var major=i%(10 if c.span>80 else 5)==0
		g.draw_line(xy(th,219),xy(th,239 if major else 227),fade(SILVER,.91 if major else .55),1.6 if major else 1.,true)
	var sweep=fposmod(phase*.069,1.) if moving else .27
	g.draw_line(xy(angle(c,sweep*c.span),175),xy(angle(c,sweep*c.span),239),fade(MINT,.32),1.7,true)
	for a in [0,c.span]:
		var p=xy(angle(c,a),253)
		center(stamp(c,a),p.x-72,p.y+8,144,18,DIM,"mono")
	var ready=choices.size()==c.pick
	var complete=ready and t.selected>=0
	var diff=c.pick==2
	if ready and (diff or complete):
		var t0=angle(c,c.points[choices[0]][0])
		var t1=angle(c,c.points[choices[1]][0]) if diff else angle(c,c.points[choices[0]][0]+c.diff[t.selected])
		if absf(t1-t0)>.001:
			g.draw_arc(AT,190,minf(t0,t1),maxf(t0,t1),109,fade(GOLD,.22),13,true)
			g.draw_arc(AT,190,minf(t0,t1),maxf(t0,t1),109,GOLD,2,true)
		if not diff:
			var p=xy(t1,190)
			dia(p.x,p.y,9,GOLD)
			g.draw_line(p,xy(t1,237),GOLD,1.8,true)
	for i in c.points.size():
		var pt=c.points[i]
		var a=angle(c,pt[0])
		var p=xy(a,217.)
		var selected=choices.find(i)
		var hot=hit("arc:"+str(i),p.x-21,p.y-21,42,42) or over("read:"+str(i))
		var col=GOLD if selected==1 else (AQUA if selected==0 or hot else PALE)
		var pos=xy(a,248)
		g.draw_line(xy(a,174),xy(a,235),fade(col,.84),1.5,true)
		disc(p.x,p.y,14 if hot else 11,LAYER)
		circle(p.x,p.y,12 if hot else 10,col,2)
		if selected>=0:dia(p.x,p.y,5,col)
		center(String.chr(65+i),pos.x-18,pos.y+6,36,18,col,"mono")
	var display="···"
	var caption="先取一个读数"
	if choices.size()>0:
		display=stamp(c,c.points[choices[0]][0])
		caption="再选另一处" if diff else ("选择信号路径" if g.flow.active().has("relay_clock25") else "选择校正方向")
	if ready and (diff or complete):
		caption=c.out
		if diff:
			display=str(value(c,t))+(" 秒" if c.unit=="秒" else " 分钟")
			if value(c,t)<0:caption="读数顺序相反"
		else:display=stamp(c,c.ref+value(c,t))
	center(caption,AT.x-165,AT.y-41,330,21,DIM)
	fit(display,AT.x-160,AT.y+29,320,53,GOLD if ready else AQUA,"bold",0)
	if ready and (diff or complete):
		var chain=stamp(c,c.points[choices[0]][0])
		if choices.size()==2:chain+="   →   "+stamp(c,c.points[choices[1]][0])
		center(chain,AT.x-180,AT.y+83,360,21,PALE,"mono")
	for i in range(int(c.pick)+1):
		var p=AT+Vector2((i-c.pick*.5)*21,224)
		dia(p.x,p.y,4,MINT if i<choices.size()+int(complete) else SILVER)

func paint():
	var s=g.s
	var c=g.flow.active().chronometry
	var t=s.temp
	var n=t.slots.size()
	var done=n==int(c.pick)
	if g.flow.active().has("relay_clock25"):g.stage.dock().view("portrelay25",.67,.46,1.19)
	else:g.stage.ambient_frame(s.bg,true)
	rect(0,0,W,H,fade(Color("061120"),.76))
	gradient(620,0,980,H,fade(LAYER,0),fade(LAYER,.95),true)
	txt("智核    /    光程" if g.flow.active().has("relay_clock25") else "智核    /    本地校时",99,135,19,AQUA,"bold")
	ln(306,128,729,128,fade(AQUA,.42))
	ring(c,t)
	var left=778.
	fit(c.title,left,162,733,32,PAPER,"heading")
	fit(c.purpose,left,207,735,21,PALE)
	if not done:
		txt("01    取读数" if n==0 else "02    取第二个读数",left,270,22,GOLD,"bold")
		right("再点一次可撤下",left+408,270,306,18,DIM)
		var row=minf(116.,412./c.points.size())
		for i in c.points.size():
			var tab=c.points[i]
			var y=299.+i*row
			var v=t.slots.find(i)
			var on=hit("read:"+str(i),left,y,715,row-4) or over("arc:"+str(i))
			var accent=AQUA if on or v>=0 else PALE
			ln(left,y,left+715,y,fade(accent,.35))
			if v>=0 or on:gradient(left,y,710,row-4,fade(AQUA,.14),fade(AQUA,0),true)
			var mid=y+row*.5
			dia(left+22,mid,15,accent,v>=0)
			center(String.chr(65+i),left+1,mid+6,42,17,DEEP if v>=0 else accent,"mono")
			txt(stamp(c,tab[0]),left+63,mid+9,28,accent,"mono")
			fit(tab[1],left+247,mid-3,457,23,PAPER,"bold")
			fit(tab[2]+"    ·    "+s.ev[tab[3]].name,left+247,mid+24,460,17,DIM)
	else:
		txt("核对依据",left,276,21,GOLD,"bold")
		fit(c.rule,left,320,724,21,PALE)
		fit(c.question,left,389,728,26,PAPER,"heading")
		for i in c.choices.size():
			var y=421+i*85
			var hot=hit("interpret:"+str(i),left,y,719,75)
			var col=AQUA if t.selected==i or hot else PALE
			ln(left,y,left+714,y,fade(col,.49))
			if hot or t.selected==i:gradient(left,y,719,75,fade(AQUA,.13),fade(AQUA,0),true)
			circle(left+27,y+38,11,col,1.7)
			if t.selected==i:disc(left+27,y+38,6,col)
			fit(c.choices[i],left+64,y+46,648,23,col,"bold")
		fit("所选    "+("、".join(t.slots.map(func(i):return c.points[i][1]))),left,726,716,19,DIM)
	ln(98,765,1503,765,LINE)
	if not t.memo.is_empty():para(t.memo,99,807,840,21,31,RED,"ui",2)
	else:fit("点选环上的字母或右边的记录。按 / 看演示。" if not done else "先选一项判断。提交前可以撤回，改用别的记录。",99,823,853,21,PALE)
	pill("stepback","撤回",980,787,143,62,false,n>0,21)
	pill("clear","重选",1138,787,133,62,false,n>0,21)
	pill("submit","提交判断     ›",1287,787,217,62,true,done and t.selected>=0,22)

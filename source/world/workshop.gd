extends "res://ui/ink.gd"
# Measurements belong to one local observation. The calibrated object and the
# ruler live in the same coordinate space. Pointer, keyboard and reload share it.
const AX=158.
const WIDTH=768.
const Y0=632.
const RISE=352.
const IVORY=Color("f8ead1")
const IVORY2=Color("d1bfab")
const STEEL=Color("8596ae")
const INSET=Color("202c43")
const OUT=Color("081423")
const SKY=Color("79bfe6")
const RUBBER=Color("d9903b")
const BRASS=Color("ffcd66")
const THREAD=Color("65cfb2")
const INK2=Color("172b3a")
const VERT=["window","height","glove"]
var rows
var lunch
var port
func _init(game):
	super(game)
	port=preload("res://world/westshed25.gd").new(g)
	lunch=preload("res://world/lunch.gd").new(g)
var head=.0
var pulse=.0
var shift=.0
var dragger=false
var seconds=0.
var wave_age=-1.
var tone=0
var fade_fail=.0

func recover():
	lunch.reset()
	dragger=false
	wave_age=-1.
	seconds=.0
	pulse=.0
	fade_fail=.0
	shift=.0

# Reconstruct the job from the selected assignment. Old workshop saves predate
# the contact mask, so already stamped samples stay valid without a mask.
func valid(s,p):
	if rows==null:rows=g.files.read_json("res://data/meters.json")
	var v=s.get("vol")
	if typeof(v)!=TYPE_INT or not rows.has(str(v)):return false
	if int(g.files.books[p.src].vol)!=v:return false
	var m=p.get("meter")
	if not m is Dictionary:return false
	var expected=rows[str(v)][p[p.actor]]
	if not m.get("tasks") is Array or m.tasks.size()!=expected.size():return false
	for k in ["next","cursor","index","attempts"]:
		if typeof(m.get(k))!=TYPE_INT or m[k]<0:return false
	if not m.get("stamps") is Array or not m.get("played") is Array:return false
	var count=expected.size()
	if m.index>=count or m.next!=m.stamps.size() or m.next>count:return false
	if m.next<count and (m.index!=m.next or p.step!="measure"):return false
	if m.cursor>expected[m.index].high or (m.next==count and m.cursor!=m.stamps[m.index]):return false
	for i in range(count):
		var q=m.tasks[i]
		if not q is Dictionary:return false
		for key in ["kind","high","aim","step","unit"]:
			if q.get(key)!=expected[i][key]:return false
		if i<m.next and (typeof(m.stamps[i])!=TYPE_INT or m.stamps[i]!=expected[i].aim):return false
	var unique={}
	for i in m.played:
		if typeof(i)!=TYPE_INT or i<0 or i>=count or i>m.next or expected[i].kind!="sound" or unique.has(i):return false
		unique[i]=true
	if p.src=="080":
		if not port.valid(m):return false
	elif m.has("port"):return false
	var mask=m.get("support",0)
	if typeof(mask)!=TYPE_INT or mask<0:return false
	var available=0
	if p.src=="001":
		for k in range(mini(m.next+1,count)):
			if k==0 or expected[k].kind in ["bar","glove"]:available|=1<<k
	if mask&(~available):return false
	# Only the measurements are archival. Use the current instructions and
	# artwork for re-reading, even when a string in an old save has changed.
	m.tasks=expected
	return true

func begin():
	if rows==null: rows=g.files.read_json("res://data/meters.json")
	var p=g.s.partner
	var tasks=rows[str(int(g.s.vol))][p[p.actor]]
	p.meter={"tasks":tasks,"next":0,"cursor":0,"stamps":[],"index":0,"attempts":0,"played":[]}
	recover()
	prepare()

func active():
	return g.s.get("partner",{}).get("step","")=="measure"
func meter():
	return g.s.partner.meter
func task():
	var m=meter()
	return m.tasks[m.index]
func prepare():
	lunch.reset()
	var m=meter()
	var q=task()
	m.cursor=floori(q.high*.32) if q.aim>q.high*.5 else floori(q.high*.81)
	if q.kind=="glove": m.cursor=1
	if q.kind=="balance": m.cursor=3
	head=m.cursor
	m.attempts=0
	fade_fail=.0
	wave_age=-1.
	pulse=.0
	shift=.24 if g.cfg.motion else .0

func ready():
	return meter().stamps.size()==meter().tasks.size()

func update(dt):
	if not active(): return
	seconds+=dt
	lunch.tick+=dt
	fade_fail=maxf(fade_fail-dt,0.)
	pulse=maxf(pulse-dt,0.)
	shift=maxf(shift-dt,0.)
	head=lerpf(head,float(meter().cursor),1.-exp(-dt*24.)) if (g.cfg.motion and not dragger) else meter().cursor
	if wave_age>=0.:
		wave_age+=dt
		if wave_age>=.32 and tone==0:
			tone=1
			g.sound.fx(("knock" if g.s.vol==5 else "clack") if short_pair() else ("latch" if g.s.vol==5 else "copper"),1.1,.975)
		if wave_age>=(.78 if mixed() else 1.18) and tone==1:
			tone=2
			if short_pair(): g.sound.fx("traylid" if mixed() else ("knock" if g.s.vol==5 else "clack"),1.14,1.1 if mixed() else 1.21)
		if wave_age>2.24: wave_age=-1.

func short_pair():
	return task().kind=="sound" and (task().aim in [8,5])
func mixed():
	return task().kind=="sound" and task().aim==5
func reading(q,n):
	return ("%.1f"%(q.step*n) if q.step<1 else str(int(n*q.step)))+q.unit
func value_to_x(n):
	if lunch.special():return lunch.xat(task(),n)
	return AX+WIDTH*float(n)/float(task().high)
func value_to_y(n):
	return Y0-RISE*float(n)/float(task().high)

func hint(deep):
	if ready(): return "按右下方的按钮收好记录。可点右侧已完成的条目重新观察。"
	var q=task()
	if lunch.special() and lunch.required(meter())!="":return lunch.TIPS[lunch.required(meter())]
	if port.active():return port.hint(meter(),deep)
	if deep:
		return "将刻度调到 "+reading(q,q.aim)+"，再确认读数。" if q.unit!="" else "沿边缘仔细看，第 "+str(int(q.aim))+" 格是目标位置。用方向键逐格调整。"
	return q.lead+"用手拖标线，或用左右键小步移动。"

func set_mark(n):
	if lunch.special() and lunch.required(meter())!="":return
	if ready(): return
	var m=meter()
	var old=m.cursor
	m.cursor=clampi(n,0,task().high)
	if old!=m.cursor:
		if pulse<=0.: g.sound.fx("tick",.33,1.+.25*m.cursor/float(task().high))
		pulse=.068
		fade_fail=.0

func adjust(p):
	var ratio=(Y0-p.y)/RISE if task().kind in VERT else (p.x-AX)/WIDTH
	if lunch.special() and task().kind not in VERT:ratio=(p.x-lunch.x0(task()))/(task().high*lunch.pitch(task()))
	set_mark(roundi(ratio*task().high))

func start_drag(id,point):
	if id!="ws_slide" or ready() or port.active(): return
	if lunch.special() and lunch.required(meter())!="":return
	dragger=true
	adjust(point)
func move(id,point):
	if id=="ws_slide" and dragger: adjust(point)
func drop(id,_dest,point):
	if id!="ws_slide": return false
	if not ready() and dragger: adjust(point)
	dragger=false
	g.checkpoint()
	return true

func click(id,point):
	var m=meter()
	var q=task()
	if port.active() and port.click(self,id):return
	if lunch.special():
		if lunch.probe(id,m) or lunch.required(m)!="":return
	if id=="listen":
		tone=0;wave_age=0.
		if m.index not in m.played: m.played.append(m.index)
		return
	if id.begins_with("ws_view:"):
		var n=int(id.get_slice(":",1))
		if ready() and n in range(m.tasks.size()):
			m.index=n
			head=m.stamps[n]
			m.cursor=m.stamps[n]
			wave_age=-1.
		return
	if ready(): return
	if id=="ws_slide": adjust(point)
	if id=="ws_minus": set_mark(m.cursor-1)
	if id=="ws_plus": set_mark(m.cursor+1)
	if id!="read_scale": return
	if m.cursor!=q.aim:
		m.attempts+=1
		fade_fail=3.
		g.sound.fx("fault",.42)
		return
	m.stamps.append(m.cursor)
	g.sound.fx("confirm",.87,1.+m.index*.12)
	wave_age=-1.
	fade_fail=.0
	m.next+=1
	if not ready():
		m.index=m.next
		prepare()
	else:
		g.sound.fx("pencil",.59)
		head=m.cursor
		pulse=.26

func draw():
	if port.active():
		port.draw(self)
		return
	if lunch.special():
		lunch.draw(self)
		return
	var m=meter()
	var q=task()
	var p=g.s.partner
	var e=g.partners.site()
	var actor=g.partners.TEAM[p.actor]
	var ink=g.partners.SHADE[p.actor]
	var vert=q.kind in VERT
	var v=value_to_y(m.cursor) if vert else value_to_x(m.cursor)
	rect(56,126,966,742,fade(Color("102433"),.98))
	frame(56,126,966,742,LINE,1.)
	rect(56,126,966,66,Color("1a3140"))
	txt("现场描图      /      "+e.title,84,168,21,PAPER,"bold")
	right("FIG. %02d  –  %02d"%[p[p.actor]+1,m.index+1],729,167,263,16,MINT,"mono")
	for y in range(15):
		ln(79,215+y*32,997,215+y*32,fade(SKY,.072),1)
	for x in range(29):
		ln(92+x*32,212,92+x*32,665,fade(SKY,.065),1)
	if vert: vertical_sheet(q,m)
	else: specimen(q,m)
	if vert: upright_ruler(q,m,v)
	else: ruler(q,m,v)
	if shift>0: rect(61,193,953,537,fade(MINT,.17*shift/.24))
	if not ready():
		hit("ws_slide",100,212,883,536)
		pill("ws_minus","−",91,783,61,55,false,true,26)
		pill("ws_plus","＋",340,783,61,55,false,true,25)
	else:
		ln(97,815,147,815,MINT)
		ln(348,815,407,815,MINT)
	center(reading(q,m.cursor) if q.unit!="" else "第 "+str(int(m.cursor))+" 格",153,822,187,23,SUN,"bold")
	var how="上下拖横线" if vert else "横拖标线"
	if q.kind=="sound": pill("listen","试听" if wave_age<0 else "重播",420,783,111,55,false,true,19)
	if ready(): fit("两次观察已齐。点右侧的读数可重看。",545,819,435,18,MINT,"ui",1)
	else: fit(how+"    /    单击定位    ·    ← → 微调",544,819,438,17,DIM,"ui",1)
	ln(1061,126,1061,865,LINE)
	fit("分头走     /     "+actor+"的观察",1100,163,395,19,ink,"bold")
	fit(e.item,1098,225,411,36,PAPER,"heading")
	var y=292
	for i in range(m.tasks.size()):
		var sub=m.tasks[i]
		var done=i<m.stamps.size()
		var sel=i==m.index
		var lit=hit("ws_view:"+str(i),1099,y-15,420,84,ready())
		var cc=ink if sel or done else DIM
		rect(1099,y-15,420,84,fade(cc,.17 if lit else .092 if sel else .032))
		rect(1099,y-15,3,84,cc if sel else LINE)
		txt("%02d"%(i+1),1117,y+38,17,cc,"mono")
		fit(sub.title,1160,y+37,196,19,cc,"bold")
		var readout=reading(sub,m.stamps[i]) if done and sub.unit!="" else "已记" if done else "读数中" if sel else "待查"
		right(readout,1353,y+36,144,17,cc)
		y+=97
	var explanation=q.lead if not ready() else e.note
	txt("现场观察" if ready() else "怎么量",1102,522,19,ink,"bold")
	para(explanation,1100,570,419,22,34,PAPER,"ui",6)
	if fade_fail>0. and not ready():
		var reason="游标还没对准参照物。"
		if m.attempts>=2: reason=("向上" if vert else "向右") if m.cursor<q.aim else ("向下" if vert else "向左")
		if m.attempts>=2: reason+="调一点，再看看两条边。"
		fit(reason,1101,721,418,18,RED,"bold")
	if ready():
		var back=g.s.ev.has("split_"+p.src+"_"+p.actor)
		pill("accept_record","回到手记     ›" if back else "收起量规      ›",1099,772,420,72,true,true,22)
	else: pill("read_scale","记下这一处   ›",1099,772,420,72,true,true,22)

func tick_size(q):
	if q.high<=16: return 1
	if q.high<=48: return 4 if int(q.high)%4==0 else 5
	return 10 if q.high<=100 else 20
func marker(x,top,bottom,col):
	ln(x,top,x,bottom,col,2.)
	poly([Vector2(x-8,top-10),Vector2(x+8,top-10),Vector2(x,top+2)],col)
	disc(x,bottom,9,INSET)
	circle(x,bottom,8,col,2.)
	disc(x,bottom,3,col)
	
func ruler(q,m,x):
	var n=tick_size(q)
	rect(AX-25,660,WIDTH+50,71,fade(OUT,.82))
	ln(AX,661,AX+WIDTH,661,PALE,1.4)
	for i in range(int(q.high)+1):
		var xx=value_to_x(i)
		var major=i%n==0
		ln(xx,661,xx,682 if major else 670,PALE if major else DIM,1.5 if major else .88)
		if major: center(reading({"unit":"","step":q.step},i),xx-24,712,48,16,PALE,"mono")
	if m.index==1 and q.kind=="box":
		ln(value_to_x(m.stamps[0]),287,value_to_x(m.stamps[0]),659,MINT,2)
		var d=abs(m.stamps[0]-m.cursor)
		dimension(value_to_x(m.stamps[0]),x,588,str(int(d))+" cm")
	marker(x,250,661,SUN if not ready() else MINT)
	if not ready():
		rect(x-6,247,12,410,fade(SUN,.06))
		corner(x-18,630,36,57,SUN,8.)

func upright_ruler(q,m,y):
	var x=882
	ln(x,Y0-RISE,x,Y0,PALE,2.)
	for i in range(int(q.high)+1):
		var yy=value_to_y(i)
		var major=i%tick_size(q)==0
		ln(x,yy,x+19 if major else x+8,yy,PALE if major else DIM,1.3 if major else .8)
		if major: txt(str(int(i)),x+26,yy+6,16,DIM,"mono")
	ln(128,y,x,y,SUN if not ready() else MINT,2.3)
	disc(x,y,10,INK2)
	circle(x,y,9,SUN,2.)
	ln(115,Y0,881,Y0,PALE)
	txt("cm",912,678,15,DIM,"mono")

func dimension(xa,xb,y,label,col=MINT):
	var a=minf(xa,xb);var b=maxf(xa,xb)
	ln(a,y,b,y,col,1.8)
	for x in [a,b]:
		ln(x,y-9,x,y+9,col,1.5)
	var span=measure(label,17,"bold")+26
	rect((a+b-span)*.5,y-16,span,32,INK2)
	center(label,(a+b-span)*.5,y+6,span,17,col,"bold")

func oval(x,y,rx,ry,c):
	g.draw_set_transform(Vector2(x,y),0.,Vector2(1.,float(ry)/float(rx)))
	disc(0,0,rx,c)
	g.draw_set_transform(Vector2.ZERO)
func pin(x,y,r=10.,c=IVORY):
	disc(x,y,r+3,OUT);disc(x,y,r,c)
	disc(x,y,r*.68,STEEL);disc(x,y,r*.46,OUT)
	ln(x-r*.56,y-r*.62,x+.6*r,y-r*.62,IVORY,1.4)

func cutbox(x,y,w,h,depth,base,lid):
	var d=minf(h*.31,9)
	poly([Vector2(x,y),Vector2(x+w,y),Vector2(x+w,y+h+depth-d),Vector2(x+w-d,y+h+depth),Vector2(x+d,y+h+depth),Vector2(x,y+h+depth-d)],OUT)
	rect(x+3,y+3,w-6,h+depth-8,base)
	rect(x+3,y+3,w-6,h-5,lid)
	ln(x+6,y+5,x+w-7,y+5,fade(PAPER,.66),2.)
	rect(x+6,y+h-4,w-12,3,fade(OUT,.5))

func flat_end(x,y,round_end,holes=false):
	if round_end:
		disc(x,y,22,OUT);disc(x,y,18,STEEL);disc(x-3,y-3,13,IVORY)
		disc(x,y,7,OUT)
	else:
		cutbox(x-28,y-13,56,25,4,STEEL,IVORY)
		if holes:
			pin(x-11,y,6);pin(x+11,y,6)
		else: rect(x-20,y-5,40,10,OUT)

func bento(q,m):
	var left=value_to_x(2);var right_edge=value_to_x(11)
	var cx=(left+right_edge)*.5
	oval(cx,487,337,115,fade(OUT,.74))
	oval(cx,454,327,119,OUT)
	rect(cx-327,397,654,63,OUT)
	oval(cx,452,322,116,STEEL)
	rect(cx-322,393,644,62,STEEL)
	rect(cx-233,422,112,123,Color("bac7d3"))
	rect(cx-212,440,38,104,IVORY)
	rect(cx+95,443,153,86,Color("5e7491"))
	rect(cx+185,440,25,69,SKY)
	oval(cx,404,329,125,OUT)
	oval(cx,399,325,122,PALE)
	oval(cx,398,309,109,STEEL)
	oval(cx,402,301,105,IVORY)
	oval(cx,406,296,100,Color("cad6da"))
	oval(cx,406,253,87,Color("aec0c8"))
	oval(cx,409,247,82,Color("dae1e2"))
	for i in range(2):
		var x=[left,right_edge][i]
		oval(x,410,44,32,STEEL)
		oval(x,406,40,29,PALE)
		if i==0:
			rect(x-29,397,58,18,OUT);rect(x-28,396,54,3,Color("d89f4c"))
			rect(x-25,399,51,4,Color("364254"))
		else:
			oval(x,406,21,17,OUT)
			oval(x,404,17,12,Color("33465b"))
			oval(x,409,15,9,OUT)
		lineguide(x,411,635)
	rect(cx-7,493,14,71,IVORY)
	ln(cx-7,496,cx-7,564,STEEL,1.6)
	center("白线",cx-80,550,160,16,INK,"bold")
	ln(cx,505,cx,521,IVORY,3.)
	if m.index==0:
		txt("原盒    /    开口俯看",116,252,18,DIM,"bold")

func lineguide(x,top,bottom):
	g.draw_dashed_line(Vector2(x,top),Vector2(x,bottom),fade(SKY,.72),1.4,6.)
func bar(q,m):
	var l=AX;var r=value_to_x(q.aim)
	var y=526
	var yellow=m.index==0 and g.s.vol==1
	var high=y-245 if yellow else y-147
	if g.s.vol!=1: high=311
	var c=BRASS if yellow else Color("b9cada")
	var shadow=RUBBER if yellow else STEEL
	for a in [0,1,2]:
		var thick=[53.,45.,28.][a]
		var col=[OUT,shadow,c][a]
		var h=high-3*a
		var z=Vector2(l,h+49)
		var pts=PackedVector2Array([Vector2(l,y),z])
		for k in range(15): pts.append(Vector2(l+54,h+54)+Vector2.from_angle(PI+(PI*.5)*k/14.)*54.)
		for k in range(15): pts.append(Vector2(r-54,h+54)+Vector2.from_angle(1.5*PI+(PI*.5)*k/14.)*54.)
		pts.append(Vector2(r,y))
		g.draw_polyline(pts,col,thick,true)
	cutbox((l+r)*.5-92,high-30,184,45,9,Color("33465b"),INSET)
	for i in range(8): ln((l+r)*.5-69+i*20,high-22,(l+r)*.5-75+i*20,high+7,LINE,3.)
	for x in [l,r]:
		cutbox(x-31,462,62,83,14,STEEL,IVORY)
		flat_end(x,y,x==l)
		lineguide(x,y,654)
	if g.s.vol==1:
		dimension(l+80,r-80,594,"端头  /  架上朝向",PALE)
		ln(r+68,high+26,r+68,y,PALE)
		ln(r+56,high+26,r+80,high+26,PALE)
		ln(r+56,y,r+80,y,PALE)
		txt("5 cm" if yellow else "3 cm",r+81,(high+y)*.5+16,17,PALE,"mono")
		if yellow:
			var u=Vector2(r-95,high)
			cutbox(u.x-38,u.y-29,75,52,7,STEEL,PALE)
			ln(u.x-13,u.y+21,u.x+5,u.y-22,Color("268361"),5.)
			ln(u.x-6,u.y+21,u.x+12,u.y-22,Color("268361"),2.)
			poly([u+Vector2(-2,31),u+Vector2(2,1),u+Vector2(18,-4),u+Vector2(11,14),u+Vector2(23,31)],INK2)
	else:
		for x in [l,r]:
			poly([Vector2(x-16,y),Vector2(x+16,y),Vector2(x+30,y+40),Vector2(x-30,y+40)],Color("9fafbd"))

func foil(_q,m):
	var l=value_to_x(2);var r=value_to_x(10)
	# The local design preserves the green trace across the crescent point.
	var c=[Vector2(l,357),Vector2(l+158,313),Vector2(r-132,350),Vector2(r-47,340),Vector2(r-68,371),Vector2(r-51,406),Vector2(r,420),Vector2(r-38,449),Vector2(r-91,450),Vector2(r-149,486),Vector2(l+117,543),Vector2(l,534)]
	poly(c,Color("bbcad2"))
	g.draw_polyline(PackedVector2Array(c+[c[0]]),OUT,5.,true)
	poly([c[1],c[2],c[7],c[9],c[10],c[0]],Color("8597b3"))
	poly([c[1],c[3],c[5],c[6],Vector2(l+219,397)],Color("e7f3ee"))
	poly([c[7],c[9],c[10],Vector2(l+67,525)],Color("627790"))
	for i in range(2):
		var y=358+i*86
		oval(l+33,y+49,39,48,OUT)
		oval(l+35,y+48,35,43,PALE)
		oval(l+40,y+46,25,34,STEEL)
		oval(l+44,y+47,15,25,INSET)
		ln(l+36,y+45,l+71,y+43,PALE,7.)
	ln(l+64,492,r,420,Color("116c5b"),9)
	ln(l+64,481,r-11,416,THREAD,4)
	ln(l+104,352,l+376,371,PALE,3)
	var now=value_to_x(m.cursor)
	rect(now-18,266,36,328,fade(IVORY,.18))
	lineguide(r,421,645)
	lineguide(l,498,645)
	txt("背光    /    铅垂狭缝",118,252,18,DIM,"bold")

func strap(_q,_m):
	var r=value_to_x(9)
	var y=434
	var pts=PackedVector2Array()
	for i in range(101):
		var t=float(i)*.01
		pts.append(Vector2(lerpf(AX,r,t),y-87.*sin(t*PI)+31.*sin(t*PI*3)))
	g.draw_polyline(pts,OUT,81.,true)
	g.draw_polyline(pts,IVORY2,74.,true)
	g.draw_polyline(pts,IVORY,62.,true)
	g.draw_polyline(pts,Color("fffdfa"),7.,true)
	for i in range(4,97,4):
		ln(pts[i].x,pts[i].y+19,pts[i+1].x,pts[i+1].y+19,RUBBER,1.8)
		ln(pts[i].x,pts[i].y-20,pts[i+1].x,pts[i+1].y-20,RUBBER,1.8)
	for x in [AX,r]:
		cutbox(x-31,414,62,116,8,STEEL,IVORY2)
		flat_end(x,508,x==r,true)
		lineguide(x,519,651)
	dimension(AX+50,r-50,575,"白线朝上",PALE)


func vertical_sheet(q,m):
	var y=value_to_y(q.aim)
	var x=191
	if q.kind=="glove":
		# A 4 cm clearance gauge stands in for the wearer's chosen hand position.
		cutbox(213,255,31,379,8,STEEL,IVORY)
		cutbox(772,255,31,379,8,STEEL,IVORY)
		var t=value_to_y(m.cursor)
		cutbox(188,t-42,644,38,6,STEEL,IVORY)
		for xx in [227,787]: pin(xx,t-20,11)
		# Padded work glove section facing the user, with a single folded thumb.
		var mitt=PackedVector2Array([Vector2(264,610),Vector2(264,496),Vector2(328,495),Vector2(359,464),Vector2(390,452),Vector2(519,y),Vector2(653,y),Vector2(685,476),Vector2(693,495),Vector2(733,516),Vector2(728,546),Vector2(711,551),Vector2(715,576),Vector2(689,592),Vector2(688,608),Vector2(654,624),Vector2(427,629),Vector2(356,611)])
		poly(mitt,Color("daa661"))
		g.draw_polyline(mitt,OUT,5.,true)
		poly([Vector2(375,580),Vector2(543,593),Vector2(679,574),Vector2(676,606),Vector2(641,622),Vector2(428,624)],RUBBER)
		cutbox(260,482,111,132,8,Color("5a6384"),Color("435275"))
		for k in range(7): ln(278+k*13,494,271+k*13,599,STEEL,2.)
		g.draw_polyline(PackedVector2Array([Vector2(411,522),Vector2(461,506),Vector2(552,507),Vector2(626,482),Vector2(681,493)]),OUT,4.,true)
		ln(549,551,710,550,Color("946039"),3.)
		ln(527,589,688,581,Color("946039"),3.)
		ln(391,495,521,466,IVORY,3.)
		if t>y: rect(249,y,514,t-y,fade(RED,.33))
		txt("手套试样    /    侧面",118,245,18,DIM,"bold")
	elif q.kind=="height":
		if g.s.vol==4:
			var rr=506
			cutbox(238,582,558,40,9,STEEL,IVORY)
			poly([Vector2(262,581),Vector2(286,y+52),Vector2(330,y+28),Vector2(710,y+28),Vector2(750,y+60),Vector2(773,581)],STEEL)
			poly([Vector2(267,581),Vector2(292,y+61),Vector2(342,y+32),Vector2(523,y+32),Vector2(493,581)],PALE)
			cutbox(rr-45,y,90,25,4,STEEL,IVORY)
			ln(238,577,795,577,OUT,6)
		else:
			var seat=value_to_y(39) if g.partners.entry().vol==8 and g.s.partner[g.s.partner.actor]==0 else y
			for xx in [307,660]:
				cutbox(xx,seat+16,36,Y0-seat-23,6,RUBBER,IVORY2)
			cutbox(260,seat,483,27,7,RUBBER,IVORY)
			if y<seat:
				cutbox(764,275,32,354,7,STEEL,PALE)
				ln(714,y,821,y,RED,5.)
				txt("肘痕",627,y+7,18,RED)
			elif g.s.partner[g.s.partner.actor]==2 and m.index==0: pin(336,seat,8)
		g.draw_dashed_line(Vector2(507,y),Vector2(875,y),MINT,1.6,8.)
	elif q.kind=="window":
		var lower=value_to_y(95)
		var upper=value_to_y(115)
		if g.s.vol==6:
			var proj=g.s.partner[g.s.partner.actor]==0
			lower=value_to_y((134 if m.index==0 else 84) if proj else 70)
			upper=value_to_y((148 if m.index==0 else 98) if proj else 120)
		cutbox(x,253,585,361,12,OUT,INSET)
		frame(213,270,540,336,STEEL)
		rect(x+38,upper,508,lower-upper,SKY)
		rect(x+43,upper+4,496,lower-upper-6,MINT if g.s.vol==2 else PALE)
		ln(x+536,lower,871,lower,MINT)
		ln(x+536,upper,871,upper,MINT)
		if g.s.vol==2:
			var hy=value_to_y(105)
			ln(524,upper-48,524,hy,OUT,5.)
			pin(524,hy,16)
		else:
			var yy=(lower+upper)*.5
			disc(391,yy,10,MINT);disc(510,yy,10,MINT)
		txt("视带    /    地面零点",119,235,17,DIM,"bold")

func specimen(q,m):
	match q.kind:
		"box": bento(q,m)
		"bar": bar(q,m)
		"strap": strap(q,m)
		"foil": foil(q,m)
		"sound": waveform(q,m)
		"balance": balance(q,m)
		"portal": silhouette(q,m)
		"light","color","wind","rain": physical_field(q,m)
		_: planar(q,m)

func balance(q,m):
	var fulcrum=value_to_x(m.cursor)
	var angular=(m.cursor-q.aim)*-.05
	var len_l=fulcrum-AX;var len_r=AX+WIDTH-fulcrum
	var y=398.
	var pa=Vector2(fulcrum-len_l*cos(angular),y-len_l*sin(angular))
	var pb=Vector2(fulcrum+len_r*cos(angular),y+len_r*sin(angular))
	var load=Rect2(0,0,70,45)
	ln(fulcrum,234,fulcrum,y,STEEL,7)
	g.draw_line(pa,pb,OUT,15.,true)
	g.draw_line(pa,pb,BRASS,10.,true)
	for u in [pa,pb]:
		pin(u.x,u.y,10)
		ln(u.x,u.y+6,u.x,u.y+52,PALE,3.)
		cutbox(u.x-load.size.x*.5,u.y+52,load.size.x,load.size.y,7,RUBBER,IVORY)
		ln(u.x,u.y+53,u.x,u.y+102,RED,4.)
	pin(fulcrum,y,16)
	g.draw_dashed_line(Vector2(104,398),Vector2(979,398),MINT,1.,8.)

func silhouette(q,m):
	var r=value_to_x(m.cursor)
	if m.index==0:
		poly([Vector2(174,383),Vector2(198,410),Vector2(216,384),Vector2(793,384),Vector2(711,509),Vector2(305,509)],IVORY)
		poly([Vector2(461,256),Vector2(453,364),Vector2(299,364)],IVORY)
		poly([Vector2(486,291),Vector2(622,361),Vector2(483,361)],IVORY)
	else:
		cutbox(215,370,644,95,7,STEEL,PALE)
		for i in range(3): rect(257+i*211,465,67,93,PALE)
	for i in ([4,7] if m.index==0 else [3,6,10]):
		var x=value_to_x(i)
		disc(x,422,23,OUT)
		if abs(x-r)<26:
			disc(x,422,18,SUN)
			disc(x,422,38,fade(BRASS,.13))
	lineguide(r,290,650)

func physical_field(q,m):
	var x=value_to_x(m.cursor)
	var l=value_to_x(3);var r=value_to_x(9)
	if q.kind=="rain":
		cutbox(l-150,284,292,297,15,Color("7c4551"),Color("9c5d55"))
		cutbox(r-150,284,292,297,15,STEEL,IVORY)
		for i in range(1,5):
			ln(l-149,284+59*i,l+138,284+59*i,fade(OUT,.4),2.)
			ln(r-149,284+59*i,r+138,284+59*i,fade(OUT,.4),2.)
		for i in range(97):
			var at=Vector2(l-127+fposmod(i*171.,241),301+fposmod(51.*i+seconds*57.*int(g.cfg.motion),264.))
			ln(at.x,at.y,at.x-5,at.y+14,SKY,1.4)
		oval(l,538,113,21,fade(SKY,.79))
		txt("南角",l-26,633,19,PAPER,"bold")
		txt("东段",r-26,633,19,PAPER,"bold")
		cutbox(x-27,363,54,115,4,OUT,SKY if x<500 else PAPER)
	elif q.kind=="wind":
		cutbox(220,482,255,28,7,STEEL,IVORY)
		cutbox(550,375,347,34,7,STEEL,IVORY)
		for i in range(8):
			var pos=512+fposmod(i*67.+seconds*88.*int(g.cfg.motion),337)
			ln(pos,271+i*11,pos+65,268+i*11,fade(SKY,.6),2.4)
		var speed=exp(-pow((r-x)/140.,2.))
		var dx=113.*speed
		var top=276 if x>508 else 370
		poly([Vector2(x,top),Vector2(x+27,top),Vector2(x+dx+28,top+97-dx*.5),Vector2(x+dx,top+97-dx*.5)],RED)
		center("矮桌",l-60,545,120,18,PALE)
		center("外沿",r-60,459,120,18,PALE)
	elif q.kind=="color":
		for z in [l,r]:
			var c=PALE if z==l else BRASS
			disc(z,278,25,c)
			poly([Vector2(z-15,284),Vector2(z+15,284),Vector2(z+161,541),Vector2(z-161,541)],fade(c,.44))
			rect(z-136,474,272,46,IVORY)
			for i in range(2):
				ln(z-109,488+i*18,z+111,488+i*18,(Color("7f4230") if i==0 else INSET) if z==l else Color("5f472f"),6.)
		corner(x-44,455,88,78,SUN)
	elif q.kind=="light":
		var pen=Vector2(559,528)
		var lamp=Vector2(x,284)
		cutbox(198,463,664,134,11,STEEL,IVORY)
		var far_right=clampf(478.+(478.-x)*.97,224.,850.)
		poly([Vector2(423,472),Vector2(513,488),Vector2(far_right+41,574),Vector2(far_right-40,593)],fade(INSET,.63))
		ln(392,393,pen.x,pen.y,RUBBER,13)
		disc(pen.x,pen.y,6,OUT)
		rect(114,254,851,11,STEEL)
		for z in [l,r]: pin(z,258,12)
		disc(lamp.x,lamp.y,27,IVORY)
		poly([lamp+Vector2(-17,17),lamp+Vector2(17,17),pen+Vector2(112,36),pen+Vector2(-198,35)],fade(SUN,.19))
		for i in range(3): ln(590,508+17*i,774,508+17*i,STEEL,1.8)
	if q.kind in ["wind","rain","color","light"]:
		for z in [l,r]:
			lineguide(z,546,650)
			dia(z,641,6,MINT,false)

func waveform(_q,_m):
	var x0=value_to_x(2)
	var x1=value_to_x(10)
	var x2=value_to_x(8)
	rect(132,273,829,316,fade(OUT,.56))
	ln(144,429,931,429,LINE)
	if mixed(): x2=value_to_x(5)
	var t=seconds if g.cfg.motion else 0.
	var second=short_pair()
	if not second: ln(x0,321,x1,321,fade(SKY,.68),1.3)
	for k in range(385):
		var x=AX+k*2
		var amp=0.
		if x>=x0 and x<=x1:
			amp=exp(-(x-x0)/337.) if not second else (maxf(0.,1.-(x-x0)/67.))
			if x>=x2 and second: amp=maxf(0.,1.-(x-x2)/67.) if not mixed() else exp(-(x-x2)/315.)
		var a=1.2+amp*(36+59*absf(sin(k*16.2)*cos(k*.29))+5.*sin(t*.4+k*.93))
		ln(x,429-a,x,429+a,SKY,1.8)
	lineguide(x0,288,642)
	lineguide(x2 if second else x1,317,641)
	if wave_age>=0.:
		var mid=.78 if mixed() else 1.18
		var ux=lerpf(AX,x0,wave_age/.32) if wave_age<.32 else lerpf(x0,x2,(wave_age-.32)/(mid-.32)) if wave_age<mid else lerpf(x2,926,(wave_age-mid)/(2.24-mid))
		ln(ux,280,ux,590,MINT,3.)
		gradient(ux-52,280,52,307,fade(MINT,0),fade(MINT,.15),true)
	txt("声响轮廓    /    示意",116,252,17,DIM,"bold")

func planar(q,m):
	var x=value_to_x(q.aim)
	var w=x-AX
	var a=g.s.partner[g.s.partner.actor]
	match q.kind:
		"span":
			rect(AX-29,301,29,244,STEEL)
			rect(x,301,27,244,STEEL)
			ln(AX-29,544,x+26,544,IVORY,4.)
			ln(AX,303,x,303,fade(IVORY,.78),1.7)
			gradient(AX,305,w,238,fade(SKY,.23),fade(SKY,.014))
			if g.s.vol==4 and m.index==1:
				for k in range(3): cutbox(188+k*36,476+k*23,w-188,18,7,STEEL,IVORY)
			else:
				for k in range(12): ln(AX+18+k*10,346,AX+k*10,364,fade(SKY,.32),2.)
		"wheel":
			for u in [AX,x-62]: cutbox(u,306,62,250,12,OUT,STEEL)
			cutbox(AX+62,342,w-124,179,13,STEEL,Color("435e72"))
			frame(AX+93,372,w-186,124,PALE,2.)
		"clamp":
			cutbox(AX-36,301,36,276,12,STEEL,IVORY)
			cutbox(x,301,148,276,12,STEEL,IVORY)
			var moving=value_to_x(m.cursor)
			rect(AX,401,moving-AX,42,SKY if moving<=x else RED)
			if moving>x: rect(x,401,moving-x,42,fade(RED,.66))
			pin(x+36,335)
			pin(x+36,539)
		"book":
			cutbox(AX,303,w,248,13,STEEL,IVORY)
			ln(AX+w*.5,305,AX+w*.5,550,STEEL,4.)
			for i in range(2):
				for k in range(8):
					ln(AX+21+i*w*.5,342+k*25,AX+w*.5-22+i*w*.5,342+k*25,STEEL)
		"holes":
			cutbox(AX-25,331,w+50,184,11,STEEL,Color("77a4cb"))
			for u in [AX,x]: pin(u,423,13)
			frame(AX+43,379,w-86,84,IVORY)
		"parcel":
			var wid=w/(m.index+1.)
			for i in range(m.index+1):
				var xx=AX+i*wid
				cutbox(xx,308,wid,243,12,RUBBER,IVORY)
				ln(xx+12,321,xx+wid*.5,417,IVORY2,4.)
				ln(xx+wid-12,321,xx+wid*.5,417,IVORY2,4.)
				ln(xx+wid*.5,309,xx+wid*.5,551,RED,6.)
		"tray":
			cutbox(AX,320,w,204,16,Color("6c4b42"),IVORY2)
			frame(AX+18,337,w-36,168,RUBBER,6.)
			if g.s.vol==4 and m.index==1:
				for u in [AX+59,x-77]: rect(u,388,17,59,INSET)
			if g.s.vol==7:
				for u in [AX,x-48]: rect(u,534,48,34,IVORY)
		"cloth":
			if g.s.vol==3 and a==0:
				cutbox(AX-34,279,601,277,14,RUBBER,Color("ca976c"))
				var end=AX+WIDTH*.5
				var points=PackedVector2Array()
				for k in range(23):
					points.append(Vector2(AX+k*(end-AX)/22.,422+sin(k*41.7)*8.))
				g.draw_polyline(points,OUT,7.,true)
				for k in range(10): ln(AX+5+k*39,418,AX+15+k*39,428,Color("702317"),2.)
				if m.index==1:
					ln(AX-20,341,value_to_x(m.cursor)-20,341,MINT,3.)
					txt("缝量   + 0.5 cm   ×   2",383,593,18,SUN,"bold")
				x=end
			else:
				var color=Color("6c94bb") if g.s.vol==5 and m.index==1 else IVORY2
				cutbox(AX,337,w,162,9,STEEL,color)
				for i in range(1,roundi(w/23.)):
					ln(AX+12+23*i,346,AX-8+23*i,491,fade(INK,.17))
				for k in range(4):
					ln(AX,356+28*k,x,356+28*k,fade(IVORY,.49))
	lineguide(AX,442,650)
	lineguide(x,442,650)


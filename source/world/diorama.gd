extends "res://ui/ink.gd"
# Four snapshots. The only copy of play state lives in the save. Preview motion,
# drag capture, and hover emphasis are intentionally transient.
const AREA=Rect2(60,190,972,501)
const ABC="ABCD"
const COLORS=[Color("ffbe74"),Color("a9e5ff"),Color("b4f9ce")]
var rules=preload("res://world/constraints.gd").new()
var held=-1
var moving=false
var drag_start=Vector2.ZERO
var point=Vector2.ZERO
var preview=false
var age=.0
var last_tick=-1
var acc=.0
var impact=-1
var kick=.0
var notice=""
var notice_age=.0
var restore_frame=-1

func reset():
	cancel_drag()
	preview=false
	age=.0
	acc=.0
	kick=.0
	impact=-1
	notice=""
	notice_age=.0
	restore_frame=-1

func cancel_drag():
	held=-1
	moving=false

func state():
	return g.s.rehearsal

func stage_data():
	return g.rehearsals.current().layout

func status():
	return rules.assess(state().slots,stage_data(),g.rehearsals.facts())

func step(dt):
	age+=dt
	kick=maxf(.0,kick-dt)
	notice_age=maxf(.0,notice_age-dt)
	if not preview: return
	acc+=dt/1.42
	var k=floori(acc)
	if k>=4:
		preview=false
		g.sound.fx("latch",.51)
	elif k!=last_tick:
		last_tick=k
		g.sound.fx("tick",.72)

func jump(t):
	if t not in range(4): return
	var p=state()
	preview=false
	cancel_drag()
	p.frame=t
	impact=-1
	if p.slots[t][p.who]>=0 and -1 in p.slots[t]: p.who=p.slots[t].find(-1)
	g.sound.fx("wheel",.45)
	g.checkpoint()

func turn(direction):
	jump(posmod(state().frame+direction,4))

func msg(text,iserror=false):
	notice=text
	notice_age=3.85
	if iserror: g.sound.fx("fault",.46)

func stamp():
	var p=state()
	p.undo.append([p.frame,p.who,p.slots[p.frame].duplicate()])
	while p.undo.size()>64: p.undo.pop_front()

func undo():
	var p=state()
	if p.undo.is_empty() or p.reading or preview: return
	var e=p.undo.pop_back()
	p.frame=e[0]
	p.who=e[1]
	p.slots[p.frame]=e[2].duplicate()
	kick=0.
	notice_age=0.
	g.sound.fx("return",.55)
	g.checkpoint()

func plant(actor,dest):
	var p=state()
	if p.reading or preview or actor not in range(3) or dest not in range(4): return
	var current=p.slots[p.frame]
	var occupied=current.find(dest)
	if occupied==actor:
		p.who=actor
		g.checkpoint()
		return
	if occupied>=0:
		msg("这里已有"+stage_data().actors[occupied]+"。先移动它，或点下方「取回」。",true)
		p.who=occupied
		g.checkpoint()
		return
	p.who=actor
	stamp()
	current[actor]=dest
	kick=.24
	impact=actor
	notice_age=.0
	var report=status()
	g.sound.fx("tile" if report.issue=="" else "clack",.73)
	if report.good: g.sound.fx("confirm",.62)
	for k in range(1,4):
		if current[(actor+k)%3]<0:
			p.who=(actor+k)%3
			break
	g.checkpoint()

func clear(actor):
	var p=state()
	if p.reading or preview: return
	var f=p.slots[p.frame]
	if f[actor]<0: return
	p.who=actor
	stamp()
	f[actor]=-1
	g.sound.fx("return",.45)
	notice_age=.0
	g.checkpoint()

func toggle():
	cancel_drag()
	if preview:
		preview=false
		return
	if status().filled!=12:
		msg("先把四刻的十二处都摆好。",true)
		return
	last_tick=-1
	acc=.0
	preview=true

func click(id,_where):
	var p=state()
	var k=int(id.get_slice(":",1))
	if id=="model_play":
		toggle()
		return
	if id.begins_with("model_time:"):
		p.proof=-1
		jump(k)
		return
	if id.begins_with("model_fact:"):
		var r=g.rehearsals.facts()[k].rule
		var times=rules.relevant(r)
		var i=times.find(p.frame)
		jump(times[(i+1)%times.size()] if p.proof==k and i>=0 else times[0])
		p.proof=k
		notice_age=.0
		g.checkpoint()
		return
	if preview: return
	if id=="model_check":
		var q=status()
		if q.good: g.rehearsals.verify()
		elif q.issue!="":
			if not q.invalid.is_empty(): jump(q.invalid[0])
			elif q.first>=0: click("model_fact:"+str(q.first),Vector2.ZERO)
			msg(q.issue,true)
		else:
			for t in range(4):
				if -1 in p.slots[t]:
					jump(t)
					msg("请补齐这一刻的落点。")
					break
		return
	if p.reading: return
	if id=="model_undo": undo()
	elif id=="model_recall": clear(p.who)
	elif id=="model_copy" and p.frame>0:
		if p.slots[p.frame-1]!=p.slots[p.frame]:
			stamp()
			p.slots[p.frame]=p.slots[p.frame-1].duplicate()
			g.sound.fx("paper",.48)
			notice_age=.0
	elif id.begins_with("model_actor:") and k in range(3):
		p.who=k
		g.sound.fx("focus",.41)
	elif id.begins_with("model_socket:") and k in range(4):
		var actor=p.slots[p.frame].find(k)
		if actor>=0:
			p.who=actor
			msg("选中"+stage_data().actors[actor]+"。点空位移动，或取回。")
		else: plant(p.who,k)
	g.checkpoint()

func start_drag(id,pos):
	if preview or state().reading: return
	var p=state()
	cancel_drag()
	if id.begins_with("model_actor:"): held=int(id.get_slice(":",1))
	elif id.begins_with("model_socket:"): held=p.slots[p.frame].find(int(id.get_slice(":",1)))
	drag_start=pos
	point=pos

func move(_id,pos):
	if held<0: return
	point=pos
	if drag_start.distance_squared_to(pos)>36.0: moving=true

func drop(_id,dest,pos):
	var actor=held
	var dragged=moving or (actor>=0 and pos.distance_squared_to(drag_start)>36.0)
	cancel_drag()
	if actor<0 or not dragged: return false
	if dest.begins_with("model_socket:"): plant(actor,int(dest.get_slice(":",1)))
	elif dest=="model_recall" or dest.begins_with("model_actor:"): clear(actor)
	else: msg("拖到图中的地名处，松开落子。")
	return true

func hint(deep):
	var l=stage_data()
	var p=state()
	if p.reading: return "当前是只读回放。点四个时刻看每一帧，按「返回判断」继续。"
	if deep: return rules.diagnose(l,g.rehearsals.facts(),p.slots,p.frame)
	var report=status()
	if report.issue!="": return report.issue+" 点右侧的观察跳到对应时刻修正。"
	if report.good: return "所有观察都成立，点「核对现场」听取补充说明。"
	return "先把直接点名位置的观察摆上。每一刻有一处空着。点右侧观察能跳转，跨时刻的再点一次可切换。"+l.discipline

func anchor(index):
	var v=stage_data().positions[index]
	return AREA.position+Vector2(v[0],v[1])*AREA.size

func draw_stand(index,bottom,maxw,maxh,mod=Color.WHITE):
	var id="stand"+str(int(g.rehearsals.current().vol))
	var r=g.rehearsals.roles.get(id,[])
	if r.size()<=index or not g.has_tex(id):
		var a=stage_data().actors[index]
		disc(bottom.x,bottom.y-28,31,DEEP)
		circle(bottom.x,bottom.y-28,31,COLORS[index],2.)
		fit(a,bottom.x-27,bottom.y-21,54,17,COLORS[index],"bold",0)
		return
	var b=r[index]
	var w=float(b[2])
	var h=float(b[3])
	var scale=minf(maxw/w,maxh/h)
	var area=Rect2(bottom.x-w*scale*.5,bottom.y-h*scale,w*scale,h*scale)
	image_part(id,Rect2(b[0],b[1],b[2],b[3]),area,mod)

func edge_marks(i,j,lit):
	var p=anchor(i)
	var q=anchor(j)
	var unit=(q-p).normalized()
	var a=p+unit*38
	var b=q-unit*38
	ln(a.x,a.y,b.x,b.y,fade(DEEP,.72),6.5)
	ln(a.x,a.y,b.x,b.y,fade(SUN if lit else PAPER,.99 if lit else .86),2.1)
	var mid=(a+b)/2.
	dia(mid.x,mid.y,7,DEEP)
	dia(mid.x,mid.y,4,SUN if lit else PAPER)
	if lit and g.cfg.motion:
		var pos=a.lerp(b,.5-.5*cos(age*1.65))
		disc(pos.x,pos.y,4.3,SUN)
		circle(pos.x,pos.y,7,fade(SUN,.75),1.4)

func piece(who,pos,lift=0.,large=false):
	var c=COLORS[who]
	var y=pos.y
	# Contact ellipse and a separate solid plinth leave the piece legible
	# on high-contrast illustrations, with no projection over the face.
	g.draw_set_transform(Vector2(pos.x,y+5),0.,Vector2(1.,.31))
	disc(1,2,47,fade(DEEP,.54))
	disc(0,-9,40,DEEP)
	disc(0,-16,39,c)
	disc(0,-17,34,DARK)
	g.draw_set_transform(Vector2.ZERO)
	draw_stand(who,Vector2(pos.x,y+1.-lift),114 if large else 98,122 if large else 104)
	if moving and held==who: return
	var tagpos=pos+Vector2(0,-4-lift)
	var x=tagpos.x+(-107 if tagpos.x>AREA.get_center().x else 42)
	rect(x,tagpos.y-35,74,30,fade(DEEP,.92))
	fit(stage_data().actors[who],x+4,tagpos.y-14,66,16,c,"bold",0)

func draw_map(p,l,report,t):
	var a=g.rehearsals.current()
	photo(g.rehearsals.backdrop(a),AREA,Color("e9eaf0"))
	var hover=g.hover if not g.keyboard else g.focus_id
	var focus=-1
	if hover.begins_with("model_socket:"): focus=int(hover.get_slice(":",1))
	var chosen=p.slots[p.frame][held if held>=0 else p.who]
	for e in l.edges:
		var i=ABC.find(e[0])
		var j=ABC.find(e[1])
		edge_marks(i,j,focus in [i,j] or (not preview and chosen in [i,j] and chosen>=0))
	var tile=stage_data().locations
	for i in range(4):
		var pos=anchor(i)
		var x=pos.x
		var y=pos.y
		var found=p.slots[t].find(i)
		var hot=hit("model_socket:"+str(i),x-85,y-96,170,166,not p.reading and not preview)
		var color=SUN if hot else COLORS[found] if found>=0 else PAPER
		disc(x,y,36,fade(DEEP,.67 if hot else .48))
		circle(x,y,35,color,3. if hot else 1.6)
		circle(x,y,29,fade(color,.74),1.3)
		if found<0: center(ABC[i],x-30,y+8,60,23,color,"mono")
		if hot: corner(x-82,y-94,164,161,SUN,12,2.)
		rect(x-73,y+35,146,33,fade(DEEP,.98 if hot else .88))
		rect(x-73,y+35,3,33,color)
		fit(ABC[i]+"   "+tile[i],x-67,y+58,134,18,color,"bold",0)
	var entries=[]
	for i in range(3):
		var j=p.slots[t][i]
		if j<0 or (held==i and moving): continue
		var q=anchor(j)
		var lift=.0
		if preview and g.cfg.motion and t<3:
			var target=p.slots[t+1][i]
			if target!=j and target>=0:
				var u=smoothstep(.46,.96,acc-t)
				q=q.lerp(anchor(target),u)
				lift=sin(PI*u)*19.
		elif not preview and impact==i and kick>.0 and g.cfg.motion:
			lift=sin(kick/.24*PI)*10.
		entries.append([q.y,i,q,lift])
	entries.sort_custom(func(u,v):return u[0]<v[0])
	for w in entries: piece(w[1],w[2],w[3])
	if preview:
		rect(580,20,298,43,fade(DEEP,.91))
		center("回放    /    "+l.times[t],580,50,298,19,SUN,"bold")
	corner(AREA.position.x,AREA.position.y,AREA.size.x,AREA.size.y,MINT,15,2.)

func draw_clock(p,l,report,t):
	var related=[]
	if p.proof>=0: related=rules.relevant(g.rehearsals.facts()[p.proof].rule)
	for i in range(4):
		var x=60+245*i
		var hot=hit("model_time:"+str(i),x,112,237,62)
		var chosen=t==i
		var col=SUN if i in related else MINT if chosen else DIM
		rect(x,112,237,62,fade(col,.22 if chosen or hot else .068))
		rect(x,172,237,2,col if hot or chosen or i in related else LINE)
		if i>0 and i in report.invalid:
			dia(x-4,142,9,RED)
			center("!",x-11,147,14,14,DEEP,"bold")
		txt("0"+str(i+1),x+16,151,17,col,"mono")
		fit(l.times[i],x+54,151,118,21,PAPER if chosen else PALE,"bold")
		for j in range(3):
			var pos=p.slots[i][j]
			var px=x+181+j*17
			if pos>=0: center(ABC[pos],px-6,150,16,16,COLORS[j],"mono")
			else: dia(px+2,145,4,DIM,false)

func draw_facts(p,l,report):
	var notes=g.rehearsals.facts()
	var tail=notes.size()-1
	txt("核对观察",1067,138,23,PAPER,"heading")
	right("吻合  %02d  /  %02d"%[report.status.count(1),notes.size()],1329,136,209,18,MINT)
	for i in range(notes.size()):
		var note=notes[i]
		var y=156+i*74
		var score=report.status[i]
		var col=MINT if score==1 else RED if score==-1 else DIM
		var active=p.proof==i
		var hot=hit("model_fact:"+str(i),1064,y,476,70)
		rect(1064,y,476,70,fade(SUN if active else col,.16 if active or hot else .066))
		rect(1064,y,3,70,SUN if active else col)
		txt("%02d"%(i+1),1080,y+25,15,col,"mono")
		fit(("独家  /  " if i==tail else "")+note.source,1121,y+25,298,15,SUN if i==tail else DIM)
		right("成立" if score==1 else "冲突" if score==-1 else "待核",1446,y+25,75,15,col,"bold")
		fit(note.label,1080,y+55,443,18,PAPER)
	if tail==6:
		fit("点观察可跳转。再点一次，切换相关时刻。",1068,715,469,17,DIM)
	var help="每段至少动一枚。只能走直连线，不可迎面互换。"
	var col=DIM
	if report.good: help="十二处位置均已核对。可回放检查每一段。"; col=MINT
	elif report.issue!="": help=report.issue; col=RED
	elif p.proof>=0: help="再点同一条观察，依次查看有关的时刻。"; col=SUN
	if notice_age>.0: help=notice; col=SUN
	para(help,1068,778,470,17,22,col,"ui",2)

func draw_tray(p,l,report,t):
	for i in range(3):
		var x=60+i*327
		var y=708
		var selected=i==p.who and not p.reading and not preview
		var hot=hit("model_actor:"+str(i),x,y,318,81,not p.reading and not preview)
		var c=COLORS[i]
		rect(x,y,318,81,fade(c,.18 if selected or hot else .073))
		rect(x,y,3,81,c)
		var pos=p.slots[t][i]
		draw_stand(i,Vector2(x+54,y+76),72.,74.)
		fit(l.actors[i],x+108,y+34,160,21,c,"bold")
		fit("待放置" if pos<0 else ABC[pos]+"  /  "+l.locations[pos],x+108,y+63,185,17,PALE)
		if selected or hot: corner(x,y,318,81,c,11)
		if selected: dia(x+294,y+24,5,c)
	if not p.reading:
		pill("model_undo","撤销   Z",60,810,142,54,false,not preview and not p.undo.is_empty(),18)
		pill("model_recall","取回",213,810,114,54,false,not preview and p.slots[t][p.who]>=0,18)
		pill("model_copy","照前一刻摆",339,810,167,54,false,not preview and t>0,18)
		var highlight="拖动棋子或先选棋子再点地名"
		for i in range(3):
			if over("model_actor:"+str(i)): highlight=l.figures[i]
		for i in range(4):
			if over("model_socket:"+str(i)): highlight=l.visuals[i]
		fit(highlight,530,846,501,18,PALE)
	else: fit("只读回放   /   选择一刻看清位置，再返回判断。",60,844,783,20,SUN)
	pill("model_play","停止回放" if preview else "回放",1065,810,173,54,false,report.filled==12,19)
	pill("model_check","返回判断    ›" if p.reading else "核对现场    ›" if report.good else "检查落点    %02d / 12"%report.filled,1251,810,289,54,report.good,not preview,19)

func draw():
	var p=state()
	var l=stage_data()
	var q=status()
	var t=clampi(floori(acc),0,3) if preview else p.frame
	draw_clock(p,l,q,t)
	draw_map(p,l,q,t)
	draw_facts(p,l,q)
	draw_tray(p,l,q,t)
	if held>=0 and moving:
		piece(held,point+Vector2(0,24),10.,true)


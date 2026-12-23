extends "res://ui/ink.gd"
# Compare sparse sampled signals in source space; reconstruct a route with one-way weighted transfers.
var grab=Vector2.ZERO
var grabbed=0
var step=32.
var age=0.
var dragging=false
var desk
var played_mark=-20
var compare_start=false

func _init(game):
	super(game)
	desk=preload("res://world/dispatch25.gd").new(g)

func start(b):
	var t=g.s.temp
	t.shift=0
	t.route=[0]
	t.passed=[]
	t.cost=0
	t.playing=b.get("carrier25","")!="a1"
	played_mark=-20
	compare_start=false
	t.caret=0
	age=0.
	dragging=false
	if b.type=="path":desk.reset(b)
	g.sound.fx("signal")

func hint(deep):
	var b=g.flow.active()
	if b.type=="path":return desk.hint(b,g.s.temp,deep)
	if not deep:return b.hint
	return "对准两段里间隔最短的那一对峰。下排往"+("左" if b.offset<0 else "右")+"移 "+str(absi(int(b.offset)))+" 格后复查。"

func solve(b,node,budget,history):
	if budget<0 or desk.stair(b,history): return []
	if node==b.nodes.size()-1: return [history]
	var answers=[]
	for e in b.edges:
		if int(e[0])==node and int(e[1]) not in history:
			answers.append_array(solve(b,int(e[1]),budget-int(e[2]),history+[int(e[1])]))
	return answers

func update(dt):
	if g.s.mode=="path":desk.update(dt);return
	var t=g.s.temp
	if not t.playing:return
	age+=dt
	var b=g.flow.active()
	if b.get("carrier25","")!="a1":return
	var v=t.shift-int(b.offset)
	var pos=floori(age)+mini(0,v)
	if pos>13+maxi(0,v):
		t.playing=false
		age=.0
		played_mark=-20
		compare_start=false
		return
	if pos==played_mark:return
	played_mark=pos
	for lane in 2:
		var idx=pos-(0 if not lane else v)
		var pitch=1.16 if not lane else .87
		match idx:
			2:g.sound.fx("opticsnap22",.76,pitch*1.26)
			6:g.sound.fx("wheel",.85,pitch)
			10:g.sound.fx("reedlock22",.85,pitch)
			_:continue
		if g.is_replay:print("WIND PLAY ",lane," ",idx," ",pos)

func change(value):
	var t=g.s.temp
	var x=clampi(value,-6,6)
	if x==t.shift: return
	t.shift=x
	if g.flow.active().get("carrier25","")=="a1":
		age=.0
		played_mark=-20
		compare_start=false
	t.memo=""
	g.sound.fx("tick",.71,1.+x*.044)

func click(id,_point):
	if g.s.mode=="path":desk.click(id);return
	var b=g.flow.active()
	var t=g.s.temp
	var number=int(id.get_slice(":",1))
	match id.get_slice(":",0):
		"traceleft": change(t.shift-1)
		"traceright": change(t.shift+1)
		"tracego":
			t.playing=not t.playing
			compare_start=t.playing or age>.0
		"tracepos": change(number)
		"resetgraph": t.memo="";change(0)
		"submit":
			if t.shift==int(b.offset):g.cases.say_after(b.done);return
			else:g.cases.miss(b.hint)
	g.checkpoint()

func start_drag(id,p):
	if g.s.mode=="path":desk.start_drag(id,p);return
	dragging=false
	grab=p
	grabbed=g.s.temp.shift

func move(id,p):
	if g.s.mode=="path":desk.move(p);return
	if grab.distance_to(p)>7.: dragging=true
	if id=="trace_arm": change(grabbed+roundi((p.x-grab.x)/step))

func drop(id,dest,p):
	if g.s.mode=="path":desk.drop(id,dest,p);return
	if id==dest: click(id,p)
	dragging=false
	g.checkpoint()

func draw(b):
	var t=g.s.temp
	if b.type=="path":desk.draw(b,t);return
	txt("TRACE     /     逐格对读",88,142,17,MINT,"bold")
	fit(b.get("brief25",b.goal),86,191,1426,28,PAPER,"heading")
	draw_trace(b,t)

func draw_trace(b,t):
	var n=b.shape.size()
	var wind=b.get("carrier25","")=="a1"
	step=1362./(n+22)
	var x=118.+step*11.
	var v=t.shift-int(b.offset)
	var missing=3 if b.get("canal25","")=="a0" else 0
	var active=hit("trace_arm",91,423,1415,165)
	for k in range(-11,n+12):
		var xx=x+k*step
		ln(xx,258,xx,590,fade(LINE,.69 if k%5==0 else .33))
	for j in range(2):
		var base=388+186*j
		var color=MINT if j==0 else SUN
		var shift=0 if j==0 else v
		var points=PackedVector2Array()
		fit(b.labels[j],110,base-135,376,20,color,"bold")
		if wind:
			txt("短铃                 车轮压缝                 挡板回弹",443,base-135,19,LIT,"bold")
			for k in [2,6,10]:
				var xx=x+(k+shift)*step
				center({2:"铃",6:"轮",10:"响"}[k],xx-24.,base-12.*b.shape[k]-12,48.,18,color,"bold")
		if b.get("mail25","")=="a0":
			txt("三合口   /   闸口独立采样" if j==0 else "远站回放   /   含片头空白",491,base-135,20,LIT)
			if j==1:
				var start=x+v*step
				var pause=absi(int(b.offset))*step
				rect(start-pause,base-112.,pause,112.,fade(SUN,.104))
				center("片头",start-pause,base-67.,pause,18,SUN)
				ln(start-pause,base,start,base,SUN,2.6)
		if missing:
			txt("NC-305-17    /    "+("泵内原片" if not j else "调度留存   ·   左端缺样"),509,base-135,18,LIT)
		rect(91,base-119,1415,125,fade(color,.084 if active and j>0 else .026))
		ln(92,base,1506,base,LINE,1.5)
		for i in range(missing if j else 0,n):
			var p=Vector2(x+(i+shift)*step,base-12.*b.shape[i])
			points.append(p)
			ln(p.x,base,p.x,p.y,fade(color,.27),5.)
			dia(p.x,p.y,4,color)
		g.draw_polyline(points,color,2.7,true)
	var pos=clampi(int(fposmod(age*.37,1.)*n),0,n-1) if g.cfg.motion else int(n/2.)
	if wind:pos=floori(age)+mini(0,v) if compare_start or t.playing else 2
	var x1=x+pos*step
	ln(x1,265,x1,591,fade(PAPER,.76),1.3)
	var other=pos-v
	var sample="—" if other<missing or other>=n else "%02d"%int(b.shape[other])
	var offset_text=("+" if t.shift>0 else "")+str(t.shift)+" "+b.unit
	right("位移     "+offset_text,1019,250,471,20,SUN,"bold")
	var base_read="—" if pos<0 or pos>=n else "%02d"%int(b.shape[pos])
	right("采样    %s    /    %s"%[base_read,sample],995,431,494,16,DIM)
	for k in range(-6,7):
		var left=245+(k+6)*84
		tag("tracepos:"+str(k),("+" if k>0 else "")+str(k),left,632,78,53,t.shift==k,18)
	pill("traceleft","‹",102,630,114,56,false,t.shift> -6,25)
	pill("traceright","›",1360,630,135,56,false,t.shift<6,25)
	pill("tracego","暂停" if t.playing else ("试听" if wind else "播放"),948,768,134,60)
	pill("resetgraph","重置",1099,768,134,60)
	pill("submit","保留对齐     ›",1252,768,252,60,true,true,21)
	if t.memo=="": para("试听时上排音高，下排音低。拖动下排，或点刻度移动。每格一秒，向左为负。三处都要对上。" if wind else "拖动下方记录，或点选刻度逐格移动。比较不同峰值的距离。左移为负，右移为正。",91,794,798,19,30,DIM,"ui",2)

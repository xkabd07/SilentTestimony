extends "res://ui/ink.gd"
# Playback is on the same local clock. A closed-door lighting trial uses
# electricity; only the intersection of these records counts as a viewing.
const T0=1128
const STEP=3
const LAST=11
const SPOTS=[Vector2(493,306),Vector2(902,408),Vector2(145,478)]
const RECORDS=[
	["日照幕","18:51 亮幕　19:18 熄灭","演示灯的计时器只管用电。",1,10],
	["门禁","19:00 放行　19:21 锁门","散场后留了三分钟让人离开。",4,11],
	["值守台","19:00 首张晚班入场联","进场前厅里只有试灯的值守员。",4,11]]
const COLS=[Color("ffb672"),Color("87e4d9"),Color("b3bffc")]
var held=-1
var pointer=-1
var demo=-10.

func recover():
	held=-1
	pointer=-1
	demo=-10.

func init(t):
	t.suntrace25=1
	t.method="sun25"
	# First three bits mark read instruments. The last two values are
	# actual user marks, ordered on commit, never the demonstration.
	t.v=[0,0,0,-1,-1]
	t.initial=t.v.duplicate()

func valid_mark(row):
	if not row is Array or row.size()!=5:return false
	for n in row:
		if not n is int:return false
	for i in 3:
		if not row[i] in [0,1]:return false
	return row[3]>=-1 and row[3]<=LAST and (row[4]==-1 or row[3]>=0 and row[3]<row[4] and row[4]<=LAST)

func valid(s,b):
	var t=s.temp
	if b.get("id","")!="mail3_a" or b.get("sun25","")!="a" or t.get("method","")!="sun25" or t.has("cloth25"):return false
	if t.suntrace25!=1 or t.get("initial")!=[0,0,0,-1,-1] or not valid_mark(t.get("v")):return false
	if not t.get("undo") is Array or t.undo.size()>40 or not t.undo.all(valid_mark):return false
	for key in ["stage","moves","attempts","checked","sel"]:
		if not t.get(key) is int:return false
	if t.sel!=-1 or t.moves<0 or t.attempts<0 or not t.get("feedback") is String:return false
	if not t.get("failed") is Array or t.failed.size()>2:return false
	for i in t.failed:
		if not i is int or i not in [0,1,2] or i==int(b.doc.correct) or t.failed.count(i)!=1:return false
	if t.stage==0:return t.failed.is_empty() and t.checked==-1
	if not done(t) or not s.ev.has(b.id) or not t.undo.is_empty():return false
	if t.stage==1:return t.checked in t.failed or (t.checked==-1 and t.failed.is_empty())
	return t.stage==2 and t.checked==int(b.doc.correct)

func intersection():
	var a=0
	var z=LAST
	for r in RECORDS:
		a=maxi(a,r[3])
		z=mini(z,r[4])
	return [a,z]

func done(t):
	return not 0 in t.v.slice(0,3) and t.v.slice(3,5)==intersection()

func hint(t,deep):
	for i in 3:
		if not t.v[i]:return "先看"+["幕上的夕阳，查出哪会儿亮着灯。","右边的门禁，查门什么时候开。","左边的值守台，确认夜班的人何时进场。"][i]
	if not deep:return "亮幕、放行、有人入场。这三项从哪一刻起才同时成立？哪一项最先结束？"
	return "左端取最后一项满足的时刻，右端取最早结束的时刻。看看门禁和熄灯记录。"

func check(t):
	demo=-10.
	if done(t):return true
	var m=t.v
	var both=intersection()
	if 0 in m.slice(0,3):t.feedback=hint(t,false)
	elif m[3]<0:t.feedback="从第一处符合条件的刻度拖到最后一处，或逐个点选起止。"
	elif m[4]<0:t.feedback="还要选另一个端点。往前、往后都可以。"
	elif m[3]<both[0]:t.feedback="起点太早。这时候门还关着。"
	elif m[4]>both[1]:t.feedback="最后几分钟还能出门，可幕上已经看不到太阳了。"
	elif m[3]>both[0]:t.feedback="选的这段确实能看，不过漏了先入场的那几分钟。"
	else:t.feedback="选的这段确实能看，再核一下熄灯的时刻。"
	t.attempts+=1
	g.sound.fx("fault",.47)
	g.checkpoint()
	return false

func begin(id):
	demo=-10.
	if id.begins_with("minute25:"):
		held=int(id.get_slice(":",1))
		pointer=held

func move(pos):
	if held>=0:pointer=clampi(roundi((pos.x-90.)/73.),0,LAST)

func drop(id,dest,pos):
	var a=held
	held=-1
	pointer=-1
	if id==dest:g.activate(id,pos)
	elif a>=0 and dest.begins_with("minute25:"):
		var k=int(dest.get_slice(":",1))
		if k>=0 and k<=LAST and k!=a and g.s.temp.stage==0:mark(g.s.temp,a,k)

func change(t):
	t.feedback=""
	demo=-10.
	g.sound.fx("tick",.58)
	g.checkpoint()

func mark(t,a,k):
	g.postal.remember(t)
	t.v[3]=mini(a,k)
	t.v[4]=maxi(a,k)
	change(t)

func click(id,t):
	var key=id.get_slice(":",0)
	var k=int(id.get_slice(":",1))
	demo=-10.
	if id=="sun_demo":
		demo=g.time
		g.sound.fx("scan",.4)
		return
	if id=="mailundo":
		if t.undo.is_empty():return
		t.v=t.undo.pop_back()
		t.moves+=1
	elif id=="restartpost":
		g.postal.remember(t)
		t.v=t.initial.duplicate()
	elif key=="beam25" and k in range(3):
		if not t.v[k]:
			g.postal.remember(t)
			t.v[k]=1
		g.sound.fx("scan",.38)
	elif key=="minute25" and k>=0 and k<=LAST:
		var a=t.v[3]
		if a>=0 and a!=k and t.v[4]<0:
			mark(t,a,k)
			return
		g.postal.remember(t)
		t.v[3]=-1 if k==a and t.v[4]<0 else k
		t.v[4]=-1
	else:return
	change(t)

func stamp(k):
	var m=T0+k*STEP
	return "%02d:%02d"%[floori(m/60.),int(m)%60]

func px(k):return 90.+73.*k

func draw(b,t):
	var v=t.v
	var elapsed=g.time-demo
	var lesson=elapsed<4.4 and t.stage==0
	var version=t.stage
	var end=version>0
	var hot=-1
	if not end:
		for k in LAST+1:
			if hit("minute25:"+str(k),px(k)-35,591,70,197):hot=k
	var preview=pointer if held>=0 else hot
	var a=v[3]
	var z=v[4]
	if held>=0 and held!=pointer:
		a=mini(held,pointer)
		z=maxi(held,pointer)
	if lesson:
		var phase=smoothstep(1.63,3.38,elapsed) if g.cfg.motion else 1.
		if elapsed>1.6 or not g.cfg.motion:
			a=1
			z=1+roundi(2.*phase)
			preview=z
	var cursor=preview if preview>=0 else z if z>=0 else a
	var lit=cursor<0 or (cursor>=RECORDS[0][3] and cursor<RECORDS[0][4])
	rect(0,0,W,H,DEEP)
	var pane=Rect2(0,94,976,549)
	photo("sunhall25" if lit else "sunoff25",pane)
	gradient(0,94,976,105,fade(DEEP,.81),fade(DEEP,0.))
	gradient(0,510,976,135,fade(DEEP,0.),DEEP)
	gradient(935,94,45,550,fade(DEEP,0.),DEEP,true)
	if cursor>=0:
		var status=stamp(cursor)+"     /     "+("幕亮" if lit else "幕暗") if v[0] else stamp(cursor)
		if v[1]:status+="      "+("放行中" if cursor>=4 and cursor<11 else "门闭")
		txt(status,58,145,22,PAPER,"bold")
	else:txt("昨晚     /     本地留存",58,145,21,PAPER,"bold")
	for i in 3:
		var p=SPOTS[i]
		var over_point=hit("beam25:"+str(i),p.x-65,p.y-40,130,103,not end)
		var color=SUN if over_point or (lesson and i==0) else COLS[i] if v[i] else PAPER
		disc(p.x,p.y,22,fade(DEEP,.89))
		circle(p.x,p.y,18,color,2.)
		dia(p.x,p.y,7,color,v[i]==1)
		rect(p.x-60,p.y+25,120,35,fade(DEEP,.89))
		center(RECORDS[i][0],p.x-60,p.y+50,120,20,color,"bold")
	for i in 3:
		var y=600.+39.*i
		var r=RECORDS[i]
		ln(px(0),y,px(LAST),y,LINE,1.6)
		if v[i]:
			var c=COLS[i]
			# The ticket is a one-time event, not a log of personal movements.
			if i!=2:ln(px(r[3]),y,px(r[4]),y,c,6.)
			dia(px(r[3]),y,8,c)
			if i!=2:dia(px(r[4]),y,6,c)
		fit(["亮","门","票"][i],37,y+7,39,19,COLS[i] if v[i] else DIM)
	if a>=0:
		if z>a:rect(px(a),576,px(z)-px(a),148,fade(SUN,.145))
		for k in [a,z]:
			if k<0:continue
			ln(px(k),572,px(k),732,SUN,2.)
			dia(px(k),727,8,SUN)
	for i in LAST+1:
		var x=px(i)
		var col=SUN if i in [a,z,hot] else PAPER
		ln(x,714,x,724,col,1.5)
		center(stamp(i),x-36,761,72,18,col,"mono")
	if lesson:
		var hint_pos=SPOTS[0] if elapsed<1.6 and g.cfg.motion else Vector2(px(z),729)
		circle(hint_pos.x,hint_pos.y,31,SUN,2.)
		disc(hint_pos.x,hint_pos.y,9,SUN)
		fit("操作示范    /    点亮幕读取计时，再拖出一小段试试看。示例不计入结果。",65,835,871,21,SUN,"bold")
	elif a>=0:
		var duration=stamp(a)+"   —   "+stamp(z)+"       共 %d 分钟"%[(z-a)*STEP] if z>=0 else stamp(a)+"     /     再点一处刻度"
		fit(duration,86,834,829,25,MINT,"heading")
	else:fit("时间轴    /    每格 3 分钟。拖动，或依次点两个刻度。",82,831,826,21,PALE)
	draw_notes(t,b.doc,lesson)

func draw_notes(t,n,lesson):
	var x=1017.
	fit("留港信箱    /    今天几点天黑    ·    01",x,133,511,19,MINT,"bold")
	fit("谁用掉了晚班的时间？" if t.stage==0 else "更正使用记录",x,192,520,34,PAPER,"heading")
	if t.stage>0:
		para(n.prompt,x,255,498,23,32,PAPER,"ui",2)
		para(n.reveal,x,312,501,20,31,PALE,"serif",4)
		for j in 3:
			var y=456.+j*73.
			var over_answer=hit("interpret:"+str(j),x,y,509,64,t.stage==1 and j not in t.failed)
			var ink=RED if j in t.failed else MINT if t.stage==2 and t.checked==j else SUN if over_answer else PALE
			if over_answer:gradient(x,y,503,64,fade(ink,.2),fade(ink,0.),true)
			ln(x,y+64,x+509,y+64,fade(ink,.43))
			txt(String.chr(65+j),x+8,y+41,20,ink,"mono")
			fit(n.answers[j],x+46,y+42,461,22,ink,"bold")
		if t.feedback!="":para(t.feedback,x,734,504,21,30,MINT if t.stage==2 else RED,"ui",3)
		if t.stage==2:pill("mailpass","送回更正联    ›",x,811,514,57,true,true,22)
		return
	para("昨晚报表记了二十七分钟。查三处记录，标出晚班能进厅看日落的完整时段。",x,244,504,22,34,PAPER,"ui",3)
	for i in 3:
		var y=348.+i*106.
		var r=RECORDS[i]
		ln(x,y-29,x+511,y-29,LINE)
		dia(x+9,y,7,COLS[i],t.v[i]==1)
		fit(r[0],x+35,y+8,129,22,COLS[i],"heading")
		right(r[1] if t.v[i] else "待查阅",x+139,y+8,372,20,PAPER if t.v[i] else DIM)
		fit(r[2] if t.v[i] else ["看幕上的夕阳","查右侧出入口","查左下方的票台"][i],x+34,y+51,465,20,PALE)
	var tip=t.feedback
	if lesson:tip="点现场或刻度，就能中断示范。"
	elif not tip:tip="三种记录都齐了。点选起止时刻，再核对。" if not 0 in t.v.slice(0,3) else "点现场的白色标记。也可以用 Tab 选中，回车查看。"
	para(tip,x,690,510,21,31,RED if t.feedback!="" and not lesson else MINT,"ui",2)
	tag("sun_demo","操作示范",x,759,143,43,lesson,19)
	pill("mailundo","撤销",x+171,759,152,43,false,not t.undo.is_empty(),19)
	pill("restartpost","重查",x+343,759,167,43,false,true,19)
	pill("readpost","核对时段    ›",x,815,510,57,t.v[4]>=0,true,22)

extends "res://ui/ink.gd"
# Eight writable instruments. Deliberately independent of model scores.
const IDS=["merge","predict","delay","vote","zero","gravity","witness","accord"]
const NAMES=["同次核验","隔离复算","光程对时","逐席验票","零值溯源","飞掠比测","两地对勘","共同事实"]
var drag_id=""
var drag_from=Vector2.ZERO
var dragging=false
var meter={}
var age=0.
var pulse=0.
var clock_run=0.
var view=""
var last_knob=-1
var speed=1.
var layers={}
var reader
var clinic
var path_clock
var ballots
var scores
var flyby
var port_hearing
func _init(owner_game):
	super(owner_game)
	port_hearing=preload("res://world/port_hearing25.gd").new(g)
	flyby=preload("res://world/flight_signal25.gd").new(g)
	scores=preload("res://world/empty_score25.gd").new(g)
	ballots=preload("res://world/ballots25.gd").new(g)
	path_clock=preload("res://world/path_clock25.gd").new(g)
	clinic=preload("res://world/clinic_replay.gd").new(g)
	reader=preload("res://world/assay_merge.gd").new(g)

# Each stage has an explicit, falsifiable predicate. The right column binds to the original evidence.
const KEYS={
"merge":[[1,0,2],[20,20,1]],"predict":[[1,0,1],[1,2]],"delay":[[14,7,10],[28,38,0]],
"vote":[[217,145],[1,1,0,0,1]],"zero":[[1,0,1,0],[1,2]],"gravity":[[17,1],[20,1,0]],
"witness":[[0,0,1,1,2,3,3,4,5],[-2,1,3,1]],"accord":[[2,0,4,3,0,1,3],[1,1,1,0,0]]}
const INIT={
"merge":[[-1,-1,-1],[700,700,-1]],"predict":[[3,-1,-1],[-1,-1]],"delay":[[7,0,0],[14,24,-1]],
"vote":[[144,96],[-1,-1,-1,-1,-1]],"zero":[[-1,-1,-1,-1],[-1,-1]],"gravity":[[0,-1],[1,-1,-1]],
"witness":[[-1,-1,-1,-1,-1,-1,-1,-1,-1],[0,0,0,-1]],"accord":[[-1,-1,-1,-1,-1,-1,-1],[0,0,0,0,0]]}
const HINTS={
	"merge":[["对照事务的先后和垫面切层。三张成文页的上游相同。","排在前的是第五次提交。保护随后。同型对照配原垫，生命终止另取法医样本。"],["查一月保管联和十月设备回执，各读一个版本。","两张快照都写 0.020，只能确认这两个时点。"]],
	"predict":[["先找三组拍法相同的片子。对照外科手术登记，看看哪个字段值得重算。","取初查和两次平扫复查。副本选「试填尚未处置」「只换处置栏」。"],["试验只回答输入变化，留意哪些事还没有证据。","读出会诊提示。不要预判治疗结局。"]],
	"delay":[["回路测的是来回两程。再对照两只钟和两道人工手续。","单程十四分钟，井底钟快七秒，人工处理十分钟。"],["井底收到申请后，回执还要走回井口。只有人工答复需要等复签。","自动回执最早要等 28 分钟，人工答复要等 38 分钟。09:34 还不能断定对方读过。"]],
	"vote":[["看看两份原册的日期和议题，今天要表决什么？","把二月十五日的名册厅原册放入读槽。"],["合同管的是哪件事？撤回联注销了哪张卡？同一席只能投一次。","白卡和代理绿卡两批照计。托管合同与代办卡另存。乔蓁亲自投的那张计入。"]],
	"zero":[["原屏只留两位小数。在副屏把小数调到四位，再把空栏改成留空。哪几条记录还剩数字？","A、C 有评分，B 和甘勤未评分。先试四位和留空，点芯片给各条记录标记。"],["两张底单显示相同，配对簿也得相符。另找亲自查验过伤情的那一份。","选 B 对照甘勤。另附法医的尸检摘要。"]],
	"gravity":[["把黄线拉到信号第一次碰到近台的位置，再查甲的收件时刻。","近台最早在飞掠十七秒后收到信号，提前到的文件属于预演。"],["比较区间下界和观测上限。不要把同源镜像当第二测量。","下界是上限的二十倍，排除此组合，保留邻域其他可能。"]],
	"witness":[["把现场记录和转写分开。只证明温度或旧样本的材料不能给人定位。","领取联、实到簿归三号窗，封签和关女士的证词归馆内。重印件单列，指纹和温度都不能定位。"],["实到用当值册的钟。校正两处钟面后，把两边误差都算上。","市政减二，馆内加一，最多相差三分钟。另有人使用了登记名。"]],
	"accord":[["逐页问一句，这里能由谁签、能给谁看？","同源归转写，更正规则与救档归本地。深井只收到，封存原稿与个人信息受限，羁押另案。"],["保留异议和修订痕迹，不能替异地作出决定。","选择两案分列、具名可更正、只签望津。个人地址和病号不公开，旧值不擦除。"]]}
func start(b):
	var t=g.s.temp
	t["v"]=INIT[b.id][0].duplicate()
	t["stage"]=0
	t["read"]=0
	t["log"]=[]
	t["slot"]=-1
	t["pane"]=0
	age=0.
	clock_run=0.
	drag_id=""
	pulse=0.
	if b.id=="merge":reader.start()
	if b.id=="predict":clinic.recover()
	if b.id=="delay":path_clock.reset()
	if b.id=="vote":ballots.reset()
	if b.id=="zero":scores.init(t)
	if b.id=="gravity":t.read=3
	if b.id in ["accord","witness"]:port_hearing.reset()
	g.sound.fx("focus")

func update(delta):
	if port_hearing.active():port_hearing.update(delta)
	if reader.active():reader.advance(delta)
	if clinic.active():clinic.advance(delta)
	age+=delta
	pulse=maxf(0.,pulse-delta)
	if g.cfg.motion: clock_run=fposmod(clock_run+delta,6.)

func hint(deep=false):
	return HINTS[g.flow.active().id][int(g.s.temp.stage)][1 if deep else 0]

func commit():
	var t=g.s.temp
	var b=g.flow.active()
	if b.id=="merge" and not reader.ready():return
	if b.id=="zero" and scores.objection(t)!="":return
	var expected=KEYS[b.id][t.stage]
	if t.v!=expected:
		var i=0
		while i<expected.size() and t.v[i]==expected[i]: i+=1
		var msg=reader.note_wrong(t,i) if b.id=="merge" else hint()
		if b.id=="delay":msg=path_clock.mistake(t,i)
		if b.id=="gravity":msg=flyby.wrong(t,i)
		if b.id in ["witness","accord"]:msg=port_hearing.wrong(b,t,i)
		if b.id=="predict" and t.stage==0 and i==0: msg="术后清除字段与外科登记矛盾。原件保持只读，另选可检验的代码。"
		g.cases.miss(msg)
		pulse=.7
		return
	g.s.log.append(["专案复核",NAMES[IDS.find(b.id)]+"    /    第 "+str(t.stage+1)+" 项检验通过",g.s.loc])
	if t.stage==0:
		t.log.append(t.v.duplicate())
		t.stage=1
		if b.id=="gravity":t.read=0
		if port_hearing.active():port_hearing.reset()
		t.v=INIT[b.id][1].duplicate()
		if b.id=="merge":reader.start()
		if b.id=="delay":path_clock.reset()
		t.slot=-1
		t.pane=0
		t.memo=""
		t.valid=false
		g.sound.fx("confirm")
		age=0.
		g.fade_cut(.18)
		g.reset_focus()
		g.checkpoint()
	else: g.cases.say_after(b.done)

func click(id,at):
	if port_hearing.active() and port_hearing.handle(id):return
	if ballots.active():ballots.click(id);return
	if scores.active():scores.click(id);return
	if reader.active():reader.click(id);return
	if clinic.active():clinic.click(id);return
	var t=g.s.temp
	if g.flow.active().get("id","")=="delay":
		if path_clock.click(id):return
		if path_clock.lesson and not id.begins_with("ev:"):return
		if id=="devclear":path_clock.reset()
	var mode=id.get_slice(":",0)
	var i=int(id.get_slice(":",1))
	var n=int(id.get_slice(":",2))
	if id=="devnext":
		commit()
		return
	t.memo=""
	match mode:
		"ev": t.read=i
		"part":
			t.read=i
			t.slot=i
		"bucket":
			if t.slot>=0:
				t.v[t.slot]=i
				t.slot=-1
				g.sound.fx("link")
			else: t.memo="先选一份材料，再选它能证明的范围。"
		"toggle":
			t.v[i]=1-t.v[i]
			g.sound.fx("ink")
		"param":
			t.v[i]=n
			g.sound.fx("wheel",.66)
		"dialshift":
			if not meter.has(i):return
			var r=meter[i]
			t.v[i]=clampi(t.v[i]+n,r[2],r[3])
			g.sound.fx("wheel",.52)
		"slider": adjust(i,at)
		"devclear":
			t.v=INIT[g.flow.active().id][int(t.stage)].duplicate()
			t.slot=-1
	g.checkpoint()

func adjust(i,pos):
	if not meter.has(i): return
	var r=meter[i]
	var v=roundi(lerpf(float(r[2]),float(r[3]),clampf((pos.x-r[0])/r[1],0.,1.)))
	if v!=last_knob: g.sound.fx("wheel",.28,1.+.04*(v%4))
	last_knob=v
	g.s.temp.v[i]=v

func start_drag(id,pos):
	if port_hearing.active() and id.begins_with("slider:"):port_hearing.ruler=clampi(int(id.get_slice(":",1)),0,2)
	if ballots.active():ballots.press(id,pos);return
	if scores.active():scores.press(id,pos);return
	if reader.active():reader.press(id,pos);return
	if clinic.active():clinic.down(id,pos);return
	drag_id=id
	drag_from=pos
	dragging=false
	if id.begins_with("slider:") and not (path_clock.lesson and g.flow.active().get("id","")=="delay"): adjust(int(id.get_slice(":",1)),pos)

func move(id,pos):
	if ballots.active():ballots.move(pos);return
	if scores.active():scores.move(pos);return
	if reader.active():reader.move(id,pos);return
	if clinic.active():clinic.move(pos);return
	if id.begins_with("slider:") and not (path_clock.lesson and g.flow.active().get("id","")=="delay"): adjust(int(id.get_slice(":",1)),pos)
	elif id.begins_with("part:") and drag_from.distance_to(pos)>5.: dragging=true

func drop(id,dest,pos):
	if ballots.active():ballots.release(id,dest,pos);return
	if scores.active():scores.release(id,dest,pos);return
	if reader.active():reader.release(id,dest,pos);return
	if clinic.active():clinic.release(id,dest,pos);return
	if dragging and dest.begins_with("bucket:") and id.begins_with("part:"):
		g.s.temp.slot=int(id.get_slice(":",1))
		click(dest,pos)
	elif id==dest: click(id,pos)
	dragging=false
	drag_id=""
	g.checkpoint()

func draw(b):
	if b.id=="gravity":flyby.draw(b,g.s.temp);return
	if b.id=="vote":ballots.draw(b);return
	if b.id=="zero":scores.draw(b);return
	if reader.active():reader.draw(b);return
	if b.id=="predict":clinic.draw(b);return
	if b.id=="delay":path_clock.draw(b,g.s.temp,self);return
	if b.id in ["witness","accord"]:port_hearing.draw(b,g.s.temp)

func draw_evidence(b,t):
	rect(1056,121,451,624,fade(DEEP,.9))
	txt("原始材料",1081,166,21,MINT,"bold")
	right("%02d    /    %02d"%[t.read+1,b.keys.size()],1295,166,178,17,DIM,"mono")
	var h=minf(54.,315./b.keys.size())
	for i in range(b.keys.size()):
		var id=b.keys[i]
		var y=194+i*h
		var hot=hit("ev:"+str(i),1076,y,410,h-3)
		var act=i==t.read
		if act or hot: rect(1076,y,408,h-3,fade(MINT,.14))
		txt("%02d"%(i+1),1091,y+h*.5+6,15,SUN if act else DIM,"mono")
		fit(g.s.ev[id].name,1144,y+h*.5+6,320,18,SUN if act else PALE,"bold")
	var e=g.s.ev[b.keys[t.read]]
	var top=189+h*b.keys.size()+31
	ln(1083,top-22,1481,top-22,LINE)
	fit(e.source,1081,top+7,392,17,SUN)
	para(e.note,1081,top+47,399,18,28,PALE,"ui",6)

func heading(name,sub=""):
	fit(name,121,258,864,23,LIT,"bold")
	if sub!="": fit(sub,122,298,864,18,DIM)

func option(idx,v,label,x,y,w,h=55):
	var on=g.s.temp.v[idx]==v
	var hot=hit("param:%d:%d"%[idx,v],x,y,w,h)
	var c=MINT if on else PAPER
	rect(x,y,w,h,fade(MINT,.21 if on else .12 if hot else .039))
	dia(x+25,y+h*.5,6,c,on)
	fit(label,x+46,y+h*.5+7,w-58,19,c,"bold" if on else "ui")

func options(idx,labels,y,x=120.,w=868.):
	var span=(w+11.)/labels.size()
	for i in range(labels.size()): option(idx,i,labels[i],x+span*i,y,span-11.)

func toggle(i,label,y,ontext="",x=120.,w=864.):
	var on=g.s.temp.v[i]==1
	var active=hit("toggle:"+str(i),x,y,w,55)
	rect(x,y,w,55,fade(MINT,.17 if on else .104 if active else .038))
	frame(x+18,y+17,21,21,MINT if on else DIM,1.5)
	if on:
		ln(x+22,y+27,x+27,y+33,MINT,2.2)
		ln(x+27,y+33,x+38,y+19,MINT,2.2)
	fit(label,x+64,y+35,w-211,20,MINT if on else PALE,"bold")
	if ontext!="": right(ontext,x+w-153,y+35,128,18,SUN if on else DIM)

func scale_bar(i,description,y,mi,ma,unit):
	var val=g.s.temp.v[i]
	var x=485.
	var wide=320.
	meter[i]=[x,wide,mi,ma]
	fit(description,122,y+30,266,19,PALE,"bold")
	pill("dialshift:%d:-1"%i,"−",405,y,54,44,false,val>mi,22)
	var active=hit("slider:"+str(i),x-9,y-5,wide+18,53)
	ln(x,y+22,x+wide,y+22,LINE,3.1)
	var ratio=clampf(inverse_lerp(float(mi),float(ma),float(val)),0.,1.)
	for j in range(11): ln(x+j*wide/10.,y+15,x+j*wide/10.,y+29,fade(PALE,.44))
	ln(x,y+22,x+ratio*wide,y+22,MINT,3.1)
	dia(x+ratio*wide,y+22,10,SUN if active else LIT)
	pill("dialshift:%d:1"%i,"＋",830,y,54,44,false,val<ma,22)
	fit(str(val)+" "+unit,893,y+30,101,19,SUN,"bold",1)

func time_stamp(seconds):
	return "%02d:%02d:%02d"%[9+int(seconds/3600.),int(seconds/60.)%60,int(seconds)%60]

func draw_delay(t):
	heading("井口 09:12:11 发出    /    共同时间轴","上行、下行各自有光程。钟差只影响显示，等待处理另计。")
	var v=t.v if t.stage==0 else t.log[0]
	var start=731
	var x0=144.
	var x1=953.
	var point=x0+(x1-x0)*float(v[0])/62.
	var c=point+(x1-x0)*v[2]/62.
	var end=c+(point-x0)
	for y in [355,453]: ln(x0,y,x1,y,LINE)
	ln(x0,355,point,453,MINT,2.8)
	ln(point,453,c,453,SUN,4.)
	ln(c,453,end,355,MINT,2.8)
	if t.stage:
		g.draw_dashed_line(Vector2(point,453),Vector2(point*2-x0,355),PALE,1.4,7.)
		var anim=clock_run/6.
		var path=PackedVector2Array([Vector2(x0,355),Vector2(point,453),Vector2(c,453),Vector2(end,355)])
		var n=mini(2,floori(anim*3))
		var pos=path[n].lerp(path[n+1],anim*3-n)
		disc(pos.x,pos.y,6,LIT)
	dia(x0,355,7,MINT)
	dia(point,453,7,MINT)
	dia(end,355,7,SUN)
	txt("发件口",124,342,15,DIM)
	txt("井底收件表    "+time_stamp(start+60*v[0]+v[1]),clampf(point-116,125,716),485,17,MINT)
	if t.stage==0:
		scale_bar(0,"单程传播",509,1,20,"分")
		scale_bar(1,"井底钟面偏差",578,-10,10,"秒")
		scale_bar(2,"人工处理",647,0,18,"分")
	else:
		scale_bar(0,"运输回执最早返回",516,0,50,"分后")
		scale_bar(1,"人工答复最早返回",571,0,50,"分后")
		txt("09:34 井口可知",120,655,18,PALE)
		options(2,["已发，等待回执","已读","拒绝回复"],664)



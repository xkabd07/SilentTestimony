extends "res://world/worktop.gd"
# Reconstruct a 200-place drawing from the qualitative statements. There
# are no pressure units, absolute times or identities in this illustration.
const LABELS=["校验弹迹","10 月 12 日","10 月 16 日"]
const DYE=[Color("7c4657"),SEA,Color("3b4678")]
const STOW=[Vector2(1346,217),Vector2(1346,420),Vector2(1346,623)]
const MAT=[Vector2(364,275),Vector2(857,275)]
const START=Vector2(221,591)
const SCALE=792.
func begin():
	return init_state({"used":[],"stop":0,"marks":0,"bound":false})
func done(v):return v.bound
func receipt(_v):return "10.12 与 10.16 的两条压感轨迹近重合，行笔段所用压力固定。仅据曲线不能核准权限或认定本人落笔。"
func duo(v):return v.used.size()==2 and not 0 in v.used
func react(v,op):
	match op:
		"film0","film1","film2":
			var i=int(op.right(1))
			if v.bound:return false
			v.marks=0
			v.stop=0
			if i in v.used:
				v.used.erase(i)
				return set_msg(v,op,LABELS[i]+"已取下。重新抽查须留在同一组片上。","tick")
			if v.used.size()>=2:v.used.pop_front()
			v.used.append(i)
			if duo(v):return set_msg(v,op,"两行放在同一基准上了。用下方读针各取一段，留意笔碰纸时的压力。","scan")
			if i==0:return set_msg(v,op,"这片是校验用的弹迹，轻重起伏明显。它不是案中签名。","paper")
			return set_msg(v,op,"归档日已核。铜耳对齐第一点，可再放一片比照。","paper")
		"rising","level","rest","endstroke":
			if v.used.is_empty() or v.bound:return false
			var pos=["rising","level","rest","endstroke"].find(op)
			v.stop=pos
			if not duo(v):
				return set_msg(v,op,"对照槽里需留两天的案卷片。红标留给照读座校验。","tick")
			if pos==0:return set_msg(v,op,"刚起笔的地方在变。往右挪一点，单看笔还压在纸上时的起伏。","tick")
			if pos==2:
				v.marks|=2
				return set_msg(v,op,"在这段间隙，笔尖的压力降了下来。把两条轨迹分开看，间隙几乎对齐。","pencil")
			v.marks|=1
			return set_msg(v,op,"行笔期间是一段平线，两份压感记录几乎重合。","pencil")
		"identity","mechanic":
			if v.bound or not duo(v) or v.marks!=3:return false
			if op=="identity":return set_msg(v,op,"即使轨迹一模一样，同一设备也能重复动作。本人意思和授权范围还得另查。","fault")
			v.bound=true
			return set_msg(v,op,receipt(v),"stamp")
	return false
func hint(v,deep):
	if done(v):return "两片都留原编号，和其他物证分开查。"
	if not duo(v):
		if deep:return "选 10 月 12 日和 16 日的两片。再选同一片会退回，第三片放入时会顶走最早的一片。"
		return "把右手的两片案卷压感记录拖入槽内，或分别点按装片。"
	if v.marks!=3:
		if deep:return "点读针下的「行」和「抬」，分别观察行笔段与抬笔的间隙。"
		return "横移读针或点下方铜钮。行笔和抬笔间隙各取一段。"
	return "同样的曲线能说明什么？选择有依据的那一句。"
func window(n):return ["rising","level","rest","endstroke"][n]
func needle(n):return [11,54,100,163][n]
func closest(x):
	var best=0
	for i in range(1,4):
		if absf(x-mark_x(i))<absf(x-mark_x(best)):best=i
	return window(best)
func mark_x(i):return START.x+SCALE*needle(i)/199.
func gesture(v,id,to,d,p):
	if id=="pin" or id in ["rising","level","rest","endstroke"]:return closest(p.x)
	if id.begins_with("film"):return id if (p.x<1135.)!=(id.right(1).to_int() in v.used) else ""
	return super.gesture(v,id,to,d,p)
func filter_click(v,id,p):
	if id=="pin":return closest(p.x)
	return super.filter_click(v,id,p)
func pressure(i,index):
	var x=index/199.
	var taper=smoothstep(.001,.108,x)*(1.-smoothstep(.895,.999,x))
	var gap=1.-smoothstep(.433,.469,x)*(1.-smoothstep(.544,.566,x))
	var gain=taper*gap
	if i==0:return gain*(.62+.18*sin(x*20.)+.14*cos(49.*x))
	if i==1:return gain*.74
	return gain*.752
func curve(i,p,span,height,col,width=1.8):
	var pts=PackedVector2Array()
	for j in 200:pts.append(p+Vector2(span*j/199.,-pressure(i,j)*height))
	path(pts,col,width)
func handle(i,v):
	var k="film"+str(i)
	var used=i in v.used
	var p=MAT[v.used.find(i)] if used else STOW[i]
	var old_slots=old.get("used",v.used)
	var before=MAT[old_slots.find(i)] if i in old_slots else STOW[i]
	var t=progress()
	var spot=before.lerp(p,t)+delta(k)
	var width=lerpf(426. if i in old_slots else 337.,426. if used else 337.,t)
	var f=width/426.
	var hot=area(k,p,width,width*.419,not v.bound)
	if hot and pressed!=k:spot.y-=4.
	piece("relief20",i,spot+Vector2(4,10),width,0.,fade(BACK,.69))
	piece("relief20",i,spot,width)
	place(spot,0.,f)
	center(LABELS[i],-124,-24,248,22,DYE[i],"bold")
	ln(-118,37,108,37,fade(TINT,.32),1.)
	curve(i,Vector2(-115,30),221,49,DYE[i],2.75)
	disc(-136,-32,6,DYE[i])
	if hot:circle(-136,-32,12,DYE[i],1.7)
	restore()
func draw_state(v):
	env("assaytable",.18)
	gradient(1106,0,494,900,fade(BACK,.56),fade(BACK,.94),true)
	for i in 2:
		var p=MAT[i]
		edge(p.x-193,p.y-73,386,146,61,fade(BACK,.72),fade(LIT,.58))
		peg(p.x-169,p.y,12.)
		peg(p.x+169,p.y,12.)
		if i>=v.used.size():center("放入压感片   "+str(i+1),p.x-149,p.y+6,298,19,DIM)
	center("借阅槽    /    保留原编号",1165,106,361,19,SUN,"bold")
	txt("同起点   /   压力轨迹示意",167,410,20,PAPER,"bold")
	right("每份   200   点   ·   无绝对量值",596,410,435,16,DIM)
	for i in 5:
		var y=START.y-i*34
		ln(212,y,1025,y,fade(LIT,.18),1.)
	for i in 200:
		var x=START.x+SCALE*i/199.
		if i%10==0:ln(x,455,x,592,fade(LIT,.135),1.)
		ln(x,591,x,594+(6 if i%10==0 else 0),fade(PALE,.52),1.)
	for i in v.used:
		curve(i,START,SCALE,150,[RED,SUN,LIT][i],2. if i==2 else 4.8)
	var x0=mark_x(v.stop)
	var x=lerpf(mark_x(old.get("stop",v.stop)),x0,progress())
	if pressed in ["pin","rising","level","rest","endstroke"]: x=clampf(from.x+dragged.x,START.x,START.x+SCALE)
	if not v.used.is_empty():
		area("pin",Vector2(x0,523),65,196,not done(v))
		glass(x-29,443,58,170,fade(LIT,.116))
		ln(x,436,x,610,PAPER,1.7)
		peg(x,441,10)
		var ix=clampi(roundi((x-START.x)*199./SCALE),0,199)
		for row in v.used:
			var y=START.y-pressure(row,ix)*150.
			disc(x,y,7.2,TINT)
			circle(x,y,6.,[RED,SUN,LIT][row],2.9)
		for i in 4:sigil(window(i),["起","行","抬","收"][i],Vector2(mark_x(i),652),i==v.stop,25.,not done(v))
		for j in 2:
			var ok=v.marks&(1<<j)
			var t=Vector2(369.+j*271.,722.)
			optic_mark(t,13,LIT if ok else DIM,bool(ok))
			txt(["行笔压力","抬笔间隙"][j],t.x+28,t.y+6,18,PALE)
	for j in 3:
		if pressed!="film"+str(j):handle(j,v)
	if pressed.begins_with("film"):handle(int(pressed.right(1)),v)
	if v.marks==3:
		rect(1121,311,464,402,fade(BACK,.97))
		txt("能说明谁签的吗？",1165,389,25,SUN,"heading")
		over_text("identity","足以认定本人签署",1150,485,403,false,not v.bound)
		over_text("mechanic","只支持机械重复落款",1150,558,403,v.bound,not v.bound)
		para("签名和授权要分别查。抽样曲线用来理解形状，不能推算真实力度。",1169,626,337,19,29,PALE,"ui",3)
func key_action(v,id):
	if id=="pin":return window((v.stop+1)%4)
	return super.key_action(v,id)

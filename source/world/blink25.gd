extends "res://world/parallax.gd"
# A camera starts at an arbitrary point in a repeating signal. These eight
# relative bins illustrate cadence, not a clock, distance or actual frequency.
const TRACES=["11010000","10001000","00110100","11001000"]
const MARKER=["初班","甲","乙","丙"]
const NEAR=[Vector2(-80,36),Vector2(-76,-61),Vector2(69,3),Vector2(47,115)]
func begin():
	var v=super.begin()
	v.sample=0
	v.phase=0
	v.paired=false
	return v

func same_signal(n,phase):
	for k in 8:
		if TRACES[0][k]!=TRACES[n][(k+phase)%8]:return false
	return n!=0

func receipt(_v):
	return "两次瞭望中有一组闪光节拍相同。船换了位置，灯相对远星也移了位。另一艘船看见了新灯。旧号没有撤销，两次转发都沿用换灯前的测量，不能据此定航。"

func react(v,op):
	if op in ["point4","point5"]:return false
	if op in ["point0","point1","point2","point3"]:
		if not v.locked or v.paired:return false
		return set_msg(v,op,"远星已经对齐。圆圈里的星是参照物，挑标有甲、乙、丙的光点看灯号。","tick")
	if op=="lock":
		if not super.react(v,op):return false
		if v.locked:return set_msg(v,op,"初班只录到一盏灯。次班画面里有三处闪光，哪一处和它闪得一样？","scan")
		return true
	if op in ["lamp1","lamp2","lamp3"]:
		if not v.locked or v.paired:return false
		var n=int(op.right(1))
		if n!=v.sample:v.phase=0
		v.sample=n
		return set_msg(v,op,"已选「"+MARKER[n]+"」。拖动下面的光带，对齐两次长闪的起点，再看后面那次短闪。","tick")
	if op in ["earlier","later"] or op.begins_with("slip"):
		if v.sample==0 or v.paired:return false
		var amount=1 if op=="earlier" else -1
		if op.begins_with("slip"):
			if op.length()!=5 or not op.right(1) in ["0","1","2","3","4","5","6","7"]:return false
			v.phase=int(op.right(1))
		else:v.phase=posmod(v.phase+amount,8)
		return set_msg(v,op,"两条光带按同一比例循环显示。看清亮暗间隔，再确认是否同一组灯号。","tick")
	if op=="compare":
		if v.sample==0 or v.paired:return false
		if not same_signal(v.sample,v.phase):
			var why="这组光每次只亮一格。初班有一次连亮两格，调起点也变不出来。" if v.sample==1 else ("两次长闪可以对上，但长闪后停了两格才短闪。初班只停了一格。" if v.sample==3 else "初班从长闪的第一格开始。把下面那次长闪也挪到最左边，再看短闪。")
			return set_msg(v,op,why,"fault")
		v.paired=true
		return set_msg(v,op,"灯号相符，乙和初班的光点却没有重合。换过窗口，船也走了一段。你能据此告诉舵手什么？","link")
	if op in ["keep","revise","measure"]:
		if not v.paired or v.found:return false
		if op=="keep":return set_msg(v,op,"同一灯号能帮你认灯。旧坐标在换灯前测得，哪份记录把新灯也定在那儿了？","fault")
		if op=="revise":return set_msg(v,op,"乙标在舷窗画面上，表示看过去的方向。船在移动，不能把图上的点当作通航坐标。","fault")
		v.found=true
		return set_msg(v,op,"把两段瞭望记录交给引航台复测。现在查旧灯号为什么还会出现在导航屏上。","link")
	return super.react(v,op)

func hint(v,deep):
	if not v.locked or v.found:return super.hint(v,deep)
	if v.paired:return "船动了，能从两个光点读出绝对坐标吗？" if not deep else "选「请引航台复测」。先让舵手避开有争议的旧航线。"
	if deep:return "点乙，把下面的光带向左挪两格，确认灯号。"
	if v.sample==0:return "点舷窗里的甲、乙或丙，读出那一点的闪光记录。"
	return "横拖光带，或点两侧箭头逐格移动。比较两次闪光有多长，中间停了多久。"

func filter_click(v,id,p):
	if id=="ribbon":return "earlier"
	if id=="pane":return ""
	return super.filter_click(v,id,p)

func gesture(v,id,to,d,p):
	if id=="ribbon":
		if absf(d.y)>66 or absf(d.x)<14.:return ""
		return "slip"+str(posmod(v.phase-roundi(d.x/34.),8))
	return super.gesture(v,id,to,d,p)

func beams(v,disp):
	var phase=floori(elapsed*3.5)%8
	for n in 4:
		if v.paired and n not in [0,v.sample]:continue
		var e=PORT+NEAR[n]+Vector2(disp if n else 0.,0.)
		var col=SUN if n==0 else LIT
		var bright=1. if not g.cfg.motion or TRACES[n][phase]=="1" else .42
		for j in 4:disc(e.x,e.y,9.+j*4.6,fade(col,.1*bright))
		disc(e.x,e.y,6.4,fade(SNOW,bright))
		star(e,col,17.,true)
		if not v.locked:continue
		var h=n>0 and not v.paired and area("lamp"+str(n),e+Vector2(0,6),76,82)
		var pick=n==v.sample or n==0
		if h or pick:orbit(e,26.,col,.92 if pick else .64)
		center(MARKER[n],e.x-40,e.y+49,80,20,col,"bold")
	if v.paired and not v.found:tie(PORT+NEAR[0],PORT+NEAR[v.sample],BRONZE,29.)

func trace_line(n,shift,y,tint):
	var width=34.
	for k in 8:
		var x=1149.+k*width
		var dark=TRACES[n][(k+shift)%8]=="0"
		rect(x,y-16,30.,32.,fade(tint,.05))
		if dark:ln(x+5,y,x+25,y,fade(PAPER,.52),2.5)
		else:rect(x+1,y-12,28,24,tint)
		if k==0 or k==7:ln(x+(-5. if k==0 else 35.),y-22,x+(-5. if k==0 else 35.),y+22,fade(PAPER,.51),1.7)

func draw_state(v):
	env("nearfar32",.012)
	gradient(1020,60,580,706,fade(BACK,.22),fade(BACK,.68),true)
	stars(v)
	if v.found:
		evidence(v)
		return
	txt("枯灯号    /    舷窗观测副本",1080,154,20,LIT,"bold")
	if not v.locked:
		fit("先把远星对齐",1080,224,428,31,PAPER,"heading")
		para("船换过位置，两班取景的方向也不同。先把远处的星星叠起来，才看得出近处的灯挪了多少。",1081,298,403,22,34,PALE,"ui",4)
		# Demonstration is deliberately separate from the live plate.
		var t=fposmod(elapsed,4.4)
		var gap=68.*(1.-smoothstep(.58,2.8,t)) if g.cfg.motion else 0.
		for i in 2:
			var x=1136.+i*205.
			star(Vector2(x,502),PAPER,14.)
			star(Vector2(x+gap,502),LIT,23.,true)
		center("示范　/　横拖星图，让星落进圈内",1054,588,447,20,LIT)
		route_tag("lock","固定镜框",Vector2(1276,681),275)
		return
	if v.paired:
		fit("可以按哪个位置走？",1080,222,441,30,PAPER,"heading")
		para("两班都拍下了这组灯号。导航屏上还有一个换灯前测得的坐标，舵手在等答复。",1081,297,411,22,34,PALE,"ui",4)
		for i in 3:route_tag(["keep","revise","measure"][i],["继续按旧坐标走","把乙点当新坐标","请引航台复测"][i],Vector2(1280,469+i*92),346)
		return
	fit("哪一点和初班闪得一样？",1078,218,447,29,PAPER,"heading")
	para("开录时刻不同。两段都从长闪开始比，看短闪会不会跟着对齐。",1081,283,410,21,33,PALE,"ui",3)
	txt("初班    /    一轮闪光",1100,392,19,SUN,"bold")
	trace_line(0,0,431,SUN)
	if v.sample==0:
		fit("点左边的甲、乙或丙，调出记录",1086,550,413,22,LIT,"bold")
		return
	txt("次班    /    "+MARKER[v.sample],1100,499,19,LIT,"bold")
	var view=v.phase
	if pressed=="ribbon" and absf(dragged.y)<66:
		view=posmod(v.phase-roundi(dragged.x/34.),8)
	var over_trace=area("ribbon",Vector2(1283,541),276,70)
	trace_line(v.sample,view,541,LIT)
	for i in 2:
		var x=1100.+365.*i
		var h=area("earlier" if i==0 else "later",Vector2(x,541),70,68)
		arrow(x,541,PAPER if h else LIT,1.36,i==0)
	center("拖动光带或点箭头    /    亮一格，计一拍",1058,606,450,18,LIT if over_trace else PALE)
	route_tag("compare","核对灯号",Vector2(1282,689),275)

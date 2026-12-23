extends "res://ui/ink.gd"
# This is a rehearsal of the law at the library, not a live electoral roll.
# A seat is part of the denominator even when its proxy casts no ballot.
const ORIGIN=Vector2(133.,242.)
const PITCH=Vector2(28.,62.)
const DIRECT=156
const TOTAL=217
const COBALT=Color("23365a")
const INACTIVE=Color("5b7795")

func active():
	return g.s.get("mode","")=="dial" and g.flow.active().has("quorum25")

func valid(s,b):
	if s.mode!="dial":return true
	var t=s.temp
	if not b.has("quorum25"):return not t.has("proxies25")
	if not t.get("n") is int or not t.get("proxies25",true) is bool:return false
	return t.n>=0 and t.n<=capacity(t)

func capacity(t):
	# 0.24 already counted every seat, and has no separate proxy latch.
	return TOTAL if t.get("proxies25",true) else DIRECT

func passes(ballots,base):
	return 3*ballots>=2*base

func solved(t):
	var total=capacity(t)
	return total==TOTAL and passes(t.n,total) and not passes(t.n-1,total)

func hint(deep):
	if deep:return "三分之二乘二百一十七，得一百四十四又三分之二。不能投半张票，试试下一张。"
	return "靳平要的是全体席位的三分之二。即使没人来代投，那一席也还在。先把名册补全，再试着减去一票。"

# Every lamp has a constant hit pitch. The bowed banks are flattened
# analytically on input, including during a captured drag beyond the frame.
func bend(col):
	return 46.*(1.-pow((col-15.)/15.,2.))

func lamp(index):
	var col=index%31
	var y=ORIGIN.y+floori(index/31.)*PITCH.y+bend(col)
	return Vector2(ORIGIN.x+col*PITCH.x,y)

func pick(pos):
	var col=clampi(roundi((pos.x-ORIGIN.x)/PITCH.x),0,30)
	var row=clampi(roundi((pos.y-ORIGIN.y-bend(col))/PITCH.y),0,6)
	return row*31+col+1

func aim(pos):
	var t=g.s.temp
	var value=pick(pos)
	if value>capacity(t):
		t.memo="这里是代投席。先决定要不要把它们计入全体席位。"
		return
	change(t,value)

func change(t,value):
	value=clampi(value,0,capacity(t))
	if t.n!=value:
		t.n=value
		g.sound.fx("tick",.23,1.01+value*.001)
	t.memo=""

func click(id,where):
	var t=g.s.temp
	match id:
		"quorum:proxy":
			t.proxies25=not t.get("proxies25",true)
			change(t,t.n)
			g.sound.fx("link",.53)
		"quorum:clear":change(t,0)
		"dial":aim(where)
		"inc","dec":change(t,int(t.n)+(1 if id=="inc" else -1))
		"submit":
			if solved(t):
				g.cases.say_after(g.flow.active().done)
				return
			if capacity(t)!=TOTAL:t.memo="把代投席撤掉了。宪章按全体议席计，没人出席会让席位消失吗？"
			elif not passes(t.n,TOTAL):t.memo="赞成票还不够。看右边的验算，三倍票数得赶上两倍总席数。"
			else:t.memo="减一票还能通过。靳平问的是最少需要多少票，再往回试试。"
			g.sound.fx("paper",.65)
		_:return
	g.checkpoint()

func key(code):
	if code in [KEY_Q,KEY_HOME,KEY_PAGEUP,KEY_PAGEDOWN]:
		if code==KEY_Q:g.activate("quorum:proxy")
		elif code==KEY_HOME:g.activate("quorum:clear")
		else:
			var t=g.s.temp
			change(t,t.n+(31 if code==KEY_PAGEUP else -31))
			g.checkpoint()
		return true
	return false

func draw():
	var t=g.s.temp
	var n=int(t.n)
	var base=capacity(t)
	var on=base==TOTAL
	var touch=hit("dial",105.,212.,896.,481.)
	var hovered=pick(g.mouse)-1 if touch and not g.keyboard else -1
	var tm=g.time if g.cfg.motion else .0
	photo("mandateseats",Rect2(0,0,W,H),Color("8e9cb0"),1.09)
	gradient(0,0,W,H,fade(DEEP,.21),fade(DEEP,.61))
	# Glass voting fan. Two differently cut caps distinguish the cast
	# categories even when the overlay color is hard to see.
	rect(67,119,965,600,fade(DEEP,.77))
	ln(67,119,1032,119,fade(MINT,.54),1.6)
	txt("名册厅   /   试投",97,172,28,PAPER,"heading")
	txt("青灯为模拟赞成票，未点亮的席位仍计入总数",337,170,20,PALE)
	for row in 7:
		for col in 30:
			var p=lamp(row*31+col)+Vector2(0,13)
			var q=lamp(row*31+col+1)+Vector2(0,13)
			ln(p.x,p.y,q.x,q.y,fade(INACTIVE,.63),1.3)
	for index in TOTAL:
		var a=lamp(index)
		var proxy=index>=DIRECT
		var present=index<base
		var yes=index<n
		var c=MINT if yes else (SUN if proxy else INACTIVE)
		if not present:c=fade(INACTIVE,.52)
		var size=8. if hovered==index else 6.5
		if yes:
			disc(a.x,a.y,13.,fade(MINT,.13))
			ln(a.x,a.y+7,a.x,a.y+13.,fade(MINT,.75),1.7)
		if proxy:
			dia(a.x,a.y,size+1.4,c,yes)
			if not present:ln(a.x-7,a.y+6,a.x+7,a.y-6,c,1.5)
		else:
			circle(a.x,a.y,size,c,1.65)
			if yes:disc(a.x,a.y,size-2.,LIT)
		if n==index+1:
			circle(a.x,a.y,11.8+sin(tm*3.)*.8,PAPER,1.7)
			dia(a.x,a.y-18,3.8,PAPER)
		if hovered==index:circle(a.x,a.y,13.5,SUN,1.4)
	var hint_text="点到哪一席，就从第一排亮到那里。也可拖动。"
	if hovered>=0:hint_text="试投到第  %d  席    ·    %s"%[hovered+1,"代投席" if hovered>=DIRECT else "本人席"]
	txt(hint_text,101,695,19,PALE)
	right("每排 31 席    ×    7 排",714,695,284,18,DIM)
	gradient(1028,98,534,657,fade(DEEP,.76),fade(DEEP,.96))
	txt("撤回公职委任",1089,168,29,SUN,"heading")
	txt("须全体席位的三分之二以上赞成",1089,208,21,PAPER)
	ln(1089,230,1502,230,LINE,1.3)
	txt("本人席    156",1089,278,21,PALE)
	pill("quorum:proxy","Q   "+("已计入" if on else "未计入")+"代投席  61",1254,240,248,59,on,true,19)
	txt("计入总数",1089,340,21,DIM)
	right("%d   席"%base,1319,340,183,26,LIT,"bold")
	txt("模拟赞成",1089,405,22,PALE)
	right("%d   票"%n,1265,411,237,40,PAPER,"heading")
	pill("dec","减一票",1089,441,137,56,false,n>0,19)
	pill("inc","加一票",1232,441,137,56,false,n<base,19)
	pill("quorum:clear","撤回全部",1376,441,126,56,false,n>0,18)
	var a=3*n
	var b=2*base
	var sufficient=passes(n,base)
	var mark="≥" if sufficient else "＜"
	txt("三倍票数       "+mark+"      两倍席数",1091,551,20,DIM)
	txt("%d × 3 = %d"%[n,a],1090,596,20,LIT,"bold")
	txt(mark,1250,596,23,PAPER)
	txt("%d × 2 = %d"%[base,b],1323,596,20,PAPER,"bold")
	var k=404./float(3*TOTAL)
	ln(1093,624,1497,624,LINE,6.)
	ln(1093,624,1093.+a*k,624,MINT,6.)
	ln(1093.+b*k,613,1093.+b*k,636,SUN,2.)
	var verdict="还差一些" if not sufficient else ("少一票仍够" if passes(n-1,base) else "恰好达线")
	txt("按所选席数   /   "+verdict,1090,684,22,SUN if sufficient else PALE,"bold")
	gradient(0,731,W,169,fade(DEEP,.66),DEEP)
	var advice="Q 切换代投席    ·    ← → 增减一票    ·    PgUp / PgDn 增减一排    ·    B 查原件"
	para(t.memo if t.memo!="" else advice,84,813,1063,21,33,SUN if t.memo!="" else PALE,"ui",2)
	pill("submit","报出最低票数",1218,776,283,74,true,true,23)

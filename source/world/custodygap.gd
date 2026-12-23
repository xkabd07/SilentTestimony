extends "res://world/worktop.gd"
# The three numbers live in separate namespaces. A receipt ending in 47
# is NOT a third sighting of the roll identifier K-047. The time axis is
# integer seconds relative to midnight, not a 24-hour modulo subtraction.
const NS=["K-17","·· 47","K-047"]
const IDLABEL=["箱号","试读尾号","名册整号"]
const FOLIO=Vector2(409.,361.)
const MIRROR=Vector2(1169.,361.)
const SLOTS=[-120,-79,-41,120,180,240]
const KNOBS=["a0","a1","a2","b0","b1","b2"]
const ZERO=704.
const PX=2.83
const BAN=Color("893a46")
const CYAN=Color("54e6df")
const JADE_GLASS=Color("134857")
const BANDS=[Color("f4cc85"),Color("83e2dd")]
const WHEN=["末次动作","双签封箱"]
const DATE=["当夜","次日"]
func begin():
	return init_state({"cut":0,"skim":false,"open":false,"clamped":false,"pos":[0,5],"marks":0,"checked":false,"bound":false})
func done(v):return v.bound
func receipt(_v):return "K-047 在纸册注销，冻结镜像留作可恢复。末次动作到双签封箱相隔 4 分 19 秒。申请保全原件，不能认定白纸何时进入或谁经手。"
func hint(v,deep):
	if done(v):return "另记待核的保管经过，不把空档写成换票事实。"
	if not v.clamped:
		if not v.skim:return "把低角度读光引到纸页上。原件不受光，左页是胶封件的照读副本。"
		if not v.open:return "依次拨开右侧绿片，读冻结镜像保留的状态。"
		if deep:return "箱号 K-17 和试读尾号 47 都不能代替名册整号。把两页间的铜扣对到 K-047，按「压合比对」。"
		return "纸本和镜像能按哪个编号对读？拖铜扣或点编号，压合比对。"
	if not v.checked:
		if deep:return "上夹找 23:58:41，在 23:59 前 19 秒。下夹找次日 00:03。刻带只展开零点前后的七分钟。"
		return "对照签条，把上、下夹拖到各自时刻，或点刻带两侧的铆扣。按合页量出间隔。"
	if deep:return "空档说明保管过程记不全，不能从白纸直接推断放入时间和经手人。"
	return "对照保管空档与卷尾白纸，决定这两件材料能支持的请求。"
func clock_text(n):
	var t=posmod(n,86400)
	return "%02d:%02d:%02d"%[floori(t/3600.),floori(t/60.)%60,t%60]
func mark_x(i):return ZERO+PX*SLOTS[i]
func on_knob(id):return id in KNOBS or id in ["top","bottom"]
func side(id):return 0 if id=="top" or id in ["a0","a1","a2"] else 1
func row_pivot(i):return Vector2(734.,289.+i*78.)
func clamp_pos(i,x):
	var row=i*3
	for j in [row+1,row+2]:
		if absf(mark_x(j)-x)<absf(mark_x(row)-x):row=j
	return row
func shift(id):return id in ["selector","code0","code1","code2"]
func gesture(v,id,to,d,p):
	if shift(id):return "code"+str(clampi(roundi((p.y-row_pivot(0).y)/78.),0,2))
	if id=="skim":return id if d.x>20. else ""
	if id=="fan":return id if d.x< -20. else ""
	if on_knob(id):return KNOBS[clamp_pos(side(id),p.x)]
	return super.gesture(v,id,to,d,p)
func filter_click(v,id,p):
	if id=="top" or id=="bottom":return KNOBS[clamp_pos(side(id),p.x)]
	if id=="selector":return "code"+str((v.cut+1)%3)
	return super.filter_click(v,id,p)
func react(v,op):
	if v.bound:return false
	if not v.clamped:
		if op=="skim" and not v.skim:
			v.skim=true
			return set_msg(v,op,"胶封下的一行显出来了。第七墓园卷，秦绍川，K-047。原纸上是注销章。","scan")
		if op=="fan" and not v.open:
			v.open=true
			return set_msg(v,op,"镜像共留一百四十六个空号。K-047 是可恢复封存，仍能接受登记代持凭证。","paper")
		if not v.open or not v.skim:return false
		if op in ["code0","code1","code2"]:
			v.cut=op.right(1).to_int()
			return set_msg(v,op,["随箱票券标作 K-17。","试读回执上留下的是尾号。","这串字符同时出现在第七墓园卷和冻结镜像上。"][v.cut],"tick")
		if op=="pair":
			if v.cut==0:return set_msg(v,op,"这是封箱编号，只能找到那只箱子。再比两边的名册栏。","fault")
			if v.cut==1:return set_msg(v,op,"两位尾数相同，不保证是同一个登记号。","fault")
			v.clamped=true
			return set_msg(v,op,"同一整号在两个材料上的状态不同。把随箱纸卷的末次动作和封箱原签移到同一条时带上。","paper")
		return false
	if op in KNOBS and not v.checked:
		var i=side(op)
		var j=KNOBS.find(op)
		v.pos[i]=j
		v.marks|=1<<i
		return set_msg(v,op,WHEN[i]+"夹现在停在"+DATE[i]+" "+clock_text(SLOTS[j])+"。检查夹口和原签的时刻是否一致。","tick")
	if op=="measureGap" and v.marks==3 and not v.checked:
		if v.pos[0]!=1:return set_msg(v,op,"上夹没有对上最后动作。先看分钟，再找 41 秒。","fault")
		if v.pos[1]!=4:return set_msg(v,op,"封箱发生在次日。用下夹对原签，别把双签时刻写到前一天。","fault")
		v.checked=true
		return set_msg(v,op,"过零点前还差 1 分 19 秒，零点后又过了 3 分钟。双签只覆盖封箱动作。","stamp")
	if v.checked and op in ["fraud","vote","retain"]:
		if op=="fraud":return set_msg(v,op,"空档中无人署为保管人。没有人看见白纸是什么时候放进去的。","fault")
		if op=="vote":return set_msg(v,op,"试读尾号与卷尾的白纸不能认定投票人，镜像可恢复也不等于有人用过。","fault")
		v.bound=true
		return set_msg(v,op,receipt(v),"stamp")
	return false
func comparison(v):
	var skim=1. if v.skim else move_of("skim",Vector2(273.,.0))
	var spread=1. if v.open else move_of("fan",Vector2(-197.,.0))
	if v.skim and not old.get("skim",true):skim=progress()
	if v.open and not old.get("open",true):spread=progress()
	var l=FOLIO
	var r=MIRROR
	# Thread-bound carbon slip. Lettering is set here, never in the art.
	edge(l.x-238,l.y-151,475,344,25,Color("4d3443"),BRONZE)
	edge(l.x-226,l.y-142,455,328,16,Color("b19872"),PULP)
	shim(l.x-213,l.y-136,434,311,PULP)
	shim(l.x-217,l.y-142,434,311,Color("f5ebce"))
	for t in 7:
		var y=255.+t*41.
		ln(185,y+3,211,y-4,fade(NIB,.71),6.5)
		ln(185,y+1,211,y-6,BRONZE,3.5)
	txt("第七墓园  /  选民册原页",248,272,22,TINT,"heading")
	for j in 7:
		ln(242.,302.+j*32.,604.,302.+j*32.,fade(INK2,.35),1.1)
	for j in [0,1,5]:
		for i in range(3):
			var x=254+i*119
			ln(x,319+j*32,x+67-j*3,319+j*32,fade(INK2,.21),3.2)
	var ink=INK2.lerp(TINT,skim)
	var color=fade(ink,.035+.965*skim)
	txt("K-047",251,399,29,color,"mono")
	txt("秦绍川",394,397,24,color,"bold")
	txt("卒  11840.03",254,442,18,color,"mono")
	seal_brand(550,402,46,"注销",BAN)
	tie(Vector2(176,542),Vector2(282,548),BRONZE,31.)
	# Angled slit in the clamp supplies temporary raking light.
	var x0=246.+skim*254.
	poly([Vector2(x0-33,482),Vector2(x0-11,482),Vector2(x0+34,293),Vector2(x0+13,293)],fade(SNOW,.48))
	for j in range(7):ln(x0+4+j*2,403,x0+28+j*2,293,fade(SNOW,.26),1.)
	edge(232,496,341,22,9,INK2,BRONZE)
	edge(x0-23,487,55,38,9,TINT,BRONZE)
	ln(x0-10,497,x0+19,497,CYAN,3.)
	var hot=area("skim",Vector2(392,368),416,323,not v.skim)
	if hot:corner(205,240,405,267,SUN)
	center("胶封读光  /  已读" if v.skim else "顺着纸面向右扫光    →",175,612,464,21,MINT if v.skim else SUN,"bold")
	for j in range(3):
		var x=r.x-(219.-33.*j)+spread*(j-2)*-25.
		var y=r.y-141.+j*13.
		place(Vector2(x,y),(.06-spread*.035)*(1-j))
		glass(-11,2,368,266,Color("123655") if j<2 else JADE_GLASS)
		edge(4,8,80,13,4,BRONZE)
		light_strip(12,16,327,230)
		peg(339.,22.,8.)
		restore()
	for j in range(7):
		var y=301.+j*29.
		ln(1044.,y,1366.,y,fade(LENS,.19),1.)
		if j not in [2,3,4]:
			for i in 8:ln(1051.+i*39,y+12,1074.+i*39,y+12,fade(MINT,.36),1.8)
	edge(1029.,346.,341.,92.,18.,fade(JADE,.96),fade(MINT,.64))
	txt("冻结镜像    /    146 个空号",1044.,286.,19,PALE,"bold")
	if v.open:
		txt("K-047",1054,386,29,LIT,"mono")
		txt("可恢复封存",1176,385,23,LIT,"bold")
		txt("登记代持凭证  ·  接收",1055,421,18,MINT)
	else:
		center("查镜像",1031,400,338,22,MINT)
	edge(1073.+(1.-spread)*205.,491.,63.,28.,7.,BRONZE,SUN)
	if area("fan",Vector2(1185,384),403,309,not v.open):corner(994,246,392,273,SUN)
	center("冻结副页  /  已读" if v.open else "←    拨开封片读镜像",952,612,460,21,MINT if v.open else SUN,"bold")
	if not v.skim or not v.open:
		center("先核对纸页和镜像",620,384,334,23,PALE,"bold")
		return
	ln(699.,266.,699.,474.,BRONZE,5.)
	var y=lerpf(row_pivot(old.get("cut",v.cut)).y,row_pivot(v.cut).y,progress())
	if shift(pressed):y=clampf(from.y+dragged.y,289.,445.)
	for i in 3:
		var h=row_pivot(i)
		var hovering=area("code"+str(i),h+Vector2(88.,0.),199.,66.)
		edge(723.,h.y-29.,207.,58.,12.,fade(BACK,.79),fade(MINT,.36))
		txt(NS[i],746.,h.y+8.,21,SUN if hovering or i==v.cut else PAPER,"mono")
		txt(IDLABEL[i],820.,h.y+7.,17,PALE)
		peg(699.,h.y,7.)
	area("selector",Vector2(695.,y),47,51)
	edge(678.,y-18.,38.,37.,8.,Color("974e2b"),SUN)
	ln(684.,y-5.,710.,y-5.,SNOW,1.95)
	ln(684.,y+3.,710.,y+3.,SNOW,1.95)
	dia(721.,y,7.,SUN)
	route_tag("pair","压合比对",Vector2(805.,550.),183.)
	center("两页能用哪个号对读？",497,697,612,22,SUN,"bold")
func paper_strip():
	# Full axis spans seven minutes. Marks run to one second at constant pitch.
	edge(96,365,1408,132,15,fade(BACK,.77),BRONZE)
	rect(121,378,1357,107,PULP)
	for i in 30:
		for y in [385.,477.]:disc(124.+i*46.,y,2.7,JADE)
	weave(162.,397.,1244.,82.,INK2)
	for i in range(-180,241):
		var x=ZERO+PX*i
		if i%60==0:
			ln(x,384,x,414,BAN if i==0 else INK2,2.7)
			ln(x,447,x,477,BAN if i==0 else INK2,2.7)
			center(clock_text(i).left(5),x-48.,438.,96.,20,BAN if i==0 else TINT,"mono")
		else:
			var h=14 if i%10==0 else 8 if i%5==0 else 4
			ln(x,397.,x,397.+h,fade(INK2,.62),1.)
			ln(x,467.,x,467.-h,fade(INK2,.62),1.)
	for x in [119.,1477.]:
		edge(x-5,373.,15,121,5,Color("a88556"),BRONZE)
		ln(x-1,380,x-1,482,SNOW,2.1)
	ln(ZERO,331,ZERO,379,fade(RED,.76),2.6)
	dia(ZERO,330.,5.,RED)
	center("次日零点",ZERO-71.,308.,142,19,RED,"bold")
func fixture(v,i):
	# Only a copy of the clamp rides the ribbon. The signed docket never
	# slides or rewrites its time.
	var key="top" if i==0 else "bottom"
	var x=mark_x(v.pos[i])
	var start=lerpf(mark_x(old.get("pos",v.pos)[i]),x,progress())
	if on_knob(pressed) and side(pressed)==i and dragged.length()>8.:
		start=clampf(from.x+dragged.x,mark_x(i*3),mark_x(i*3+2))
	var y=350. if i==0 else 512.
	var sign_y=1 if i==0 else -1
	var c=BANDS[i]
	var docked=(v.marks&(1<<i))!=0
	var nearest=clamp_pos(i,start)
	var root=Vector2(start,y)
	ln(mark_x(i*3)-46.,y,mark_x(i*3+2)+46.,y,fade(BACK,.74),17.)
	ln(mark_x(i*3)-46.,y,mark_x(i*3+2)+46.,y,fade(c,.60),1.7)
	for j in range(i*3,i*3+3):
		var p=Vector2(mark_x(j),y)
		peg(p.x,p.y,7.,c)
		var h=area(KNOBS[j],Vector2(p.x,y-sign_y*32),92.,103.,not v.checked)
		var cy=y-sign_y*53.
		if j==nearest or h:
			ln(p.x,y-sign_y*8.,p.x,cy+sign_y*8.,c,1.6)
			edge(p.x-50.,cy-17.,100.,34.,8.,c if docked else PALE)
		center(clock_text(SLOTS[j]),p.x-54.,cy+6.,108.,18,TINT if j==nearest or h else PALE,"mono")
	edge(start-23.,y-17.,46.,34.,10.,c,INK2)
	for j in [-1,0,1]:ln(start+j*7.,y-9.,start+j*7.,y+9.,INK2,1.85)
	poly([root+Vector2(-14.,sign_y*15.),root+Vector2(14.,sign_y*15.),root+Vector2(0.,sign_y*48.)],c)
	ln(start,y+sign_y*21.,start,y+sign_y*71.,BAN if i==0 else SEA,2.1)
	area(key,Vector2(x,y),53.,40.,not v.checked)
	if not v.checked and not docked:optic_mark(Vector2(start,y),11.,MINT,false)
func strip(v):
	paper_strip()
	var span=SLOTS[v.pos[1]]-SLOTS[v.pos[0]]
	var x1=mark_x(v.pos[0])
	var x2=mark_x(v.pos[1])
	if v.marks==3:
		rect(x1,413,x2-x1,36,fade(SEA,.123))
		for x in [x1,x2]:ln(x,401.,x,461.,fade(BAN,.67),1.2)
		if not v.checked:route_tag("measureGap","量间隔",Vector2(ZERO+63.,546.),152.,true)
	fixture(v,0)
	fixture(v,1)
	ticket(262.,161.,334.,96.,"K-17     /    末次动作",SEA)
	txt("23:58:41",288.,228.,29,TINT,"mono")
	txt("试读尾号 47",462.,224.,20,INK2,"bold")
	rect(595.,161.,69.,96.,PULP)
	ln(595.,167.,595.,250.,fade(BAN,.48),1.9)
	for j in 6:disc(597.,177.+j*13.,2.,TINT)
	ln(664.,199.,705.,199.,SUN,1.45)
	txt("后联  ·  无字",718,205,17,SUN)
	ticket(888.,160.,447.,113.,"K-17     /    封箱原签",BAN)
	txt("次日 00:03:00",912.,235.,24,TINT,"mono")
	for i in 2:
		var x=1178.+i*87.
		edge(x-38.,191.,77.,57.,11.,fade(BAN,.10),BAN)
		center(["桑筠","邓渠"][i],x-36.,228.,72.,20,BAN,"heading")
	if not v.checked:
		center("一小格一秒    /    上夹对末次动作，下夹对封箱原签",281,666,1040,22,PALE,"bold")
		return
	center("%d 分 %02d 秒"%[floori(span/60.),span%60],588,525,349,29,SUN,"heading")
	center("这段时间里，保管栏没有署名。可以提出什么？",449,623,711,20,PAPER,"bold")
	over_text("fraud","双签人换入了白纸",248,699,299,false,not v.bound)
	over_text("retain","先申请保全，再核保管经过",577,699,404,v.bound,not v.bound)
	over_text("vote","K-047 确实投过票",1039,699,316,false,not v.bound)
func draw_state(v):
	env("seamwell20",.066)
	if v.clamped:strip(v)
	else:comparison(v)
func key_action(v,id):
	if id in ["top","bottom"]:
		var i=side(id)
		return KNOBS[i*3+(v.pos[i]+1)%3]
	return super.key_action(v,id)

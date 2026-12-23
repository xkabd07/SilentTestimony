extends "res://ui/ink.gd"
# Port side inspection. Evidence remains under glass. All movement is in the
# recorded view. The two seal numbers are game props, not new characters or dates.
const IDENTIFIERS=["翼 71","翼 17"]
const MASS=33
const RACK=8
const LEFT=Vector2(479,583)
const RIGHT=Vector2(1132,583)
const PRESS=[Vector2(1315,320),Vector2(1322,590)]
const PLACE=Rect2(165,226,760,452)
const SEAT=Rect2(833,449,511,212)
var held=""
var from=Vector2.ZERO
var at=Vector2.ZERO
var moving=false
var original=0
var age=0.
var last_i=-1
var sink=-1.
var cleared=-1.
var shock=-1.

func applies(s,b):
	return s.get("chapter","")=="001" and s.get("bg","")=="cargo" and s.get("mode","") in ["dial","sort"] and b.get("route_title","")=="交接中失踪的盒子" and b.type==s.mode

func active():
	return g.s.get("mode","") in ["dial","sort"] and g.s.get("bg","")=="cargo" and g.s.get("temp",{}).has("transfer")

func valid(s,b):
	if not applies(s,b):return not (s.get("mode","") in ["dial","sort"] and s.get("temp",{}).has("transfer"))
	var t=s.temp
	if not t.has("transfer"):return true
	var q=t.transfer
	if not q is Dictionary or q.get("version")!=1 or not q.get("phase") in [0,1,2] or not q.get("marks") in [0,1,2,3] or not q.get("open") in [-1,0,1] or not q.get("stamp") in [-1,0,1]:return false
	if s.mode=="dial":
		return t.get("n") in range(14,41) and q.marks==0 and q.open==-1
	if not t.get("slots") is Array or t.slots.size()!=4 or not t.get("order") is Array or t.order.size()!=4:return false
	for i in range(4):
		if not t.slots[i] in [-1,0,1] or not i in t.order:return false
		if q.phase!=2 and t.slots[i]!=-1:return false
	if q.phase==2:return q.marks==3 and q.open==-1
	return q.marks!=3 and ((q.phase==0 and q.open==-1) or (q.phase==1 and q.open>=0 and ((int(q.marks)>>int(q.open))&1)==0))

func reset():
	held=""
	age=0.
	last_i=-1
	moving=false
	sink=-1.
	cleared=-1.
	shock=-1.
	var s=g.s
	if s.get("mode","") not in ["dial","sort"] or not applies(s,g.flow.active()):return
	var t=s.temp
	if not t.has("transfer"):
		t.transfer={"version":1,"phase":0,"marks":0,"open":-1,"stamp":-1}
		if s.mode=="dial":t.n=MASS
		else:t.slots.fill(-1)
		t.selected=-1
		t.memo=""
		t.valid=false
	for key in ["phase","marks","open","stamp"]:t.transfer[key]=int(t.transfer[key])
	t.n=int(t.n)
	for i in range(t.order.size()):t.order[i]=int(t.order[i])
	for i in range(t.slots.size()):t.slots[i]=int(t.slots[i])

func update(dt):
	age+=dt
	if sink>=0:sink-=dt
	if cleared>=0:cleared-=dt
	if shock>=0:shock-=dt
	if held!="" and g.down=="":
		held=""
		moving=false

func hint(deep):
	var q=g.s.temp.transfer
	if g.s.mode=="dial":
		match q.phase:
			0:return "发站原联写的是翼 71，封在左角。" if deep else "两盒同色，先找发货联上争议件的封号。按 B 翻记录。"
			1:return "将封盒底下的轮架拖到黄线右侧，或点轮架。" if deep else "看清货梯黄线。入库时，哪一件留在了线内？"
			_:return "发站 33 公斤，移出空轮架 8 公斤，净盒应为 25 公斤。" if deep else "在净重记录处上下拖动数字。发站的数减去另行登记的部分。"
	match q.phase:
		0:return "在两只盒子的外侧靠近红色纸封处取景。" if deep else "看左右两角，检查哪一条封带还没有拍。"
		1:return ("照读片要对应「"+IDENTIFIERS[q.open]+"」。将同号、同向的底纹拖到左侧封带上。") if deep else "看贯穿折痕的两条纤维。把方向一致的发站底片叠在库端纸封上。"
		_:return "核对发运和轮架的重量用蓝记。看封条、看交接人用橙记。" if deep else "将右侧压记拖到原联中的行上。点压记再点行也可以。每行只记一项。"

func set_phase(n,sound="ink"):
	var t=g.s.temp
	t.transfer.phase=n
	t.memo=""
	t.valid=false
	t.selected=-1
	age=.0
	g.reset_focus()
	g.sound.fx(sound,.74)
	g.checkpoint()

func note(message):
	g.s.temp.memo=message
	g.s.temp.valid=true
	g.checkpoint()

func miss(message):
	shock=.5
	g.cases.miss(message)

func stamp(i,j):
	var t=g.s.temp
	if i not in [0,1,2,3] or j not in [0,1] or t.transfer.phase!=2:return
	t.slots[i]=j
	t.memo=""
	t.transfer.stamp=j
	last_i=i
	sink=.31
	g.sound.fx("crimp",.95,1.16 if j==0 else .82)
	g.checkpoint()

func turn(num):
	var t=g.s.temp
	var new_n=clampi(num,14,40)
	if t.n==new_n:return
	t.n=new_n
	t.memo=""
	g.sound.fx("tick",.38,1.02+.03*int(t.n%10))
	g.checkpoint()

func inspect_seal(which):
	var t=g.s.temp
	var q=t.transfer
	if q.phase!=0 or which not in [0,1]:return
	if ((q.marks>>which)&1)==1:
		note("已附入"+IDENTIFIERS[which]+"的封纸照读片，还要看另一角。")
		return
	q.open=which
	set_phase(1,"focus")

func overlay(which):
	var q=g.s.temp.transfer
	if q.phase!=1 or q.open<0:return
	if which!=q.open:
		miss("折线相近，斜纤却在折角断开。两只同色封盒的留片不能混用。")
		return
	var id=IDENTIFIERS[which]
	q.marks|=(1<<q.open)
	q.open=-1
	set_phase(2 if q.marks==3 else 0,"sightplate")
	note(id+"　折角的长纤维连续，编号与发站留片一致。"+("两人核收只证明在场那一段。" if q.phase==2 else "再看另一盒。"))

func click(id,where):
	if not active():return false
	var action=id.get_slice(":",0)
	var idx=int(id.get_slice(":",1))
	var s=g.s
	var t=s.temp
	var q=t.transfer
	if s.mode=="dial":
		match action:
			"box":
				if q.phase==0:
					if idx==0:set_phase(1,"focus")
					else:miss("这件右角是翼 17。发货联所指的争议件是左角翼 71。")
			"base":
				if q.phase==1:
					set_phase(2,"wheel")
					cleared=.49
					note("轮架留在黄线内。把发站整组的读数换成单独的盒重。")
			"return_group":
				q.phase=0
				t.n=MASS
				set_phase(0,"paper")
			"dec","inc":
				if q.phase==2:turn(int(t.n)+(1 if id=="inc" else -1))
			"submit":
				if q.phase<2:miss("先看哪一件与发站那份联单相配，再分出没有入库的部分。")
				elif t.n!=int(g.flow.active().answer):
					if t.n==MASS:miss("这还是发站的总数。黄线右边的轮架已经单独登记。")
					elif t.n>MASS:miss("轮架留在外面，盒子不应比发出时的整组更重。")
					else:miss("把发站整组减去独立检定那一项，核对你记下的净盒重。")
				else:
					s.log.append(["计重复核","翼 71　整组 33 kg，空轮架 8 kg，净盒 25 kg。"])
					g.cases.submit(g.flow.active())
			"reel":
				if q.phase==2:turn(t.n+(1 if where.y<660 else -1))
	else:
		match action:
			"band":inspect_seal(idx)
			"imprint":overlay(idx)
			"closeband":
				if q.phase==1:
					q.open=-1
					set_phase(0,"paper")
			"stampdie":
				if q.phase==2:
					q.stamp=idx
					t.memo=""
					g.sound.fx("paper")
			"folio":
				if q.phase==2:
					if q.stamp==-1:note("请先拿起一枚压记，或直接把压记拖到行上。")
					else:stamp(idx,q.stamp)
			"clear":
				t.slots.fill(-1)
				t.memo=""
				q.stamp=-1
			"submit":
				if q.phase<2:miss("尚有纸封没有对照。重量核对不能替代原封检查。")
				elif t.slots.has(-1):miss("只签自己观察到的部分。每一行都需要压记。")
				else:
					var n=t.slots.duplicate()
					var pass_=true
					for k in range(t.slots.size()):
						if t.slots[k]!=g.flow.active().items[k][1]:pass_=false
					if pass_:s.log.append(["纸封复核","翼 71 左角，翼 17 右角。封纸核验另记，原件留在原处。"])
					g.cases.submit(g.flow.active())
					if g.s.mode=="sort":
						var first=-1
						for j in t.order:
							if t.slots[int(j)]==-1:first=int(j);break
						t.memo="「"+str(g.flow.active().items[first][0])+"」"+("量得出，见证人只签在场所见。" if n[first]==1 else "是经手人所见，无法靠重量得出。")
					else:
						g.files.earn("custody")
	g.checkpoint()
	return true

func start(id,p):
	if not active():return false
	if id.get_slice(":",0) not in ["base","reel","stampdie","imprint"]:return true
	held=id
	from=p
	at=p
	original=g.s.temp.n
	moving=false
	return true

func move(id,p):
	if not active():return false
	if held!=id or held=="":return true
	at=p
	if from.distance_to(p)>7.:moving=true
	if id=="reel" and moving:turn(original+roundi((from.y-p.y)/12.))
	return true

func release(id,dest,p):
	if not active():return false
	if id==held:move(id,p)
	held=""
	if not moving:
		if id==dest:click(id,p)
		return true
	moving=false
	match id.get_slice(":",0):
		"base":
			if SEAT.has_point(p):click("base",p)
			else:miss("把轮架放到黄线另一侧的空槽里。只挪复演里的影像。")
		"imprint":
			if PLACE.has_point(p):click(id,p)
			else:note("把透明留片拖到放大的封带上，或直接点选。")
		"stampdie":
			if dest.begins_with("folio:"):stamp(int(dest.get_slice(":",1)),int(id.get_slice(":",1)))
			else:note("压在行尾的留白里。也可先点压记，再点原联。")
	g.checkpoint()
	return true

func casket(i,x,y,w,show=true):
	var src=Rect2(732+724*i,165,697,412)
	var h=w*src.size.y/src.size.x
	var mod=Color.WHITE
	var foot=Vector2(x-w*.5,y-h)
	image_part("transferkit",src,Rect2(foot,Vector2(w,h)),mod)
	var band=x+w*(-.367 if i==0 else .407)
	var yy=y-h*.314
	if show:
		for j in range(2):
			var xx=band+(j-1)*.3
			center(IDENTIFIERS[i].right(2)[j],xx-10,yy-10.+j*19.,20.,19,Color("ffecd3"),"mono")
	return Vector2(band,yy)

func background(pic):
	photo(pic,Rect2(0,0,W,H))
	gradient(0,0,W,186,DEEP,fade(DEEP,.04))
	rect(0,0,W,148,fade(DEEP,.73))
	gradient(0,690,W,124,fade(DEEP,.0),fade(DEEP,.94))
	rect(0,814,W,86,fade(DEEP,.94))

func draw():
	var s=g.s
	var t=s.temp
	var q=t.transfer
	var weigh=s.mode=="dial"
	var msg=""
	var actions=["认出争议件","分开计重","填写净重"] if weigh else ["拍下纸封","复核折角","分存签印"]
	var lead=["找出发货联所指的争议盒。只查看货站的留影，原件不离开车架。","让封盒留在计重区。拉出下面的轮架，移至黄线右边。","把净重写入照读片。上下拖动数字，或用左右方向键逐公斤调整。"] if weigh else ["左右两角的纸封都要核收。按红带放大，查看折痕和夹在纸里的两根长纤维。","把发站的透明留片套上放大的折角。看两根长纤维有没有沿着纸封接起来。","拖动两枚压记，在交接原联上分别标出计重和见证。压错可以覆盖。"]
	if q.phase==0:
		background("cargoscene")
		draw_both(q,weigh)
		msg="查阅证物簿可核对发货联。留影中的编号、方向均按站内正面为准。" if weigh else "封号相符与封纸连续，能和签收见证互相核对。"
	elif weigh:
		background("railbed")
		draw_measure(q,t)
		msg="拖动轮架，或轻点移入空槽。" if q.phase==1 else "发货时，盒与架一同计重。入库时只计算封盒。"
	elif q.phase==1:
		background("carbonport")
		draw_magnified(q)
		msg="点击留片也能叠合。只移动照读底片，不碰原封。"
	else:
		background("carbonport")
		draw_sign(t,q)
		msg="每行一枚压记。选中后可连续点按原联，换一枚可改签。"
	txt(actions[q.phase],66,127,20,MINT,"bold")
	fit(lead[q.phase],260,127,1265,20,PALE)
	if t.memo!="":para(t.memo,66,823,996,20,29,MINT if t.valid else RED,"bold",2)
	else:fit(msg,66,836,996,19,PALE)

func draw_both(q,weigh):
	var a=.5+.5*cos(3.*age) if g.cfg.motion else .45
	var seen=0
	for i in range(2):
		var x=493.+i*580.
		var pos=casket(i,x,568,502.)
		var ok=(q.marks>>i)&1
		seen+=ok
		var hot=hit(("box:" if weigh else "band:")+str(i),x-239,310,482,264)
		var c=MINT if ok else SUN if hot else PAPER
		if hot or ok or g.hint_depth>0:corner(pos.x-25,pos.y-109,50,177,c,13.,2.5)
		var y=229.
		ln(pos.x,y+20,pos.x,pos.y-98,fade(DEEP,.87),5.)
		ln(pos.x,y+20,pos.x,pos.y-98,c,2.)
		dia(pos.x,pos.y-99,6,c)
		rect(pos.x-105,y-36,210,60,fade(DEEP,.88))
		center(IDENTIFIERS[i] if weigh else ("已核对" if ok else "拍下折角"),pos.x-102,y+3,204,25,c,"bold")
		if not ok and not weigh:circle(pos.x,pos.y-99,10+a*7,fade(SUN,.88-.45*a),2.)
		if hot:ln(pos.x-104,y+24,pos.x+104,y+24,c,3.)
	gradient(0,604,W,146,fade(DEEP,.42),fade(DEEP,.89))
	center("发站    /    待复核    翼 71" if weigh else "纸封留片    /    %d    已核    /    2"%seen,236,668,1128,30,PAPER,"heading")
	center("同窗发出的两只封盒。按封号选取其中一件。" if weigh else "检查两个角，不把一只盒子的封号记在另一只上。",196,713,1208,21,PALE)
	
func draw_measure(q,t):
	gradient(0,148,1600,440,fade(DEEP,.54),fade(DEEP,.23))
	gradient(758,152,842,579,fade(DEEP,.08),fade(DEEP,.85),true)
	var separate=q.phase==2
	var prog=1.-smoothstep(0.,.49,cleared) if separate and cleared>=0 and g.cfg.motion else float(separate)
	var x=465.
	var y=503.+29.*prog
	gradient(0,557,W,201,fade(DEEP,.16),fade(DEEP,.88))
	ln(806,182,806,736,DEEP,10)
	ln(806,182,806,736,SUN,5)
	for k in [0,1]:
		var xx=319.+660.*k
		rect(xx-64,186,300,53,fade(DEEP,.82))
		center("净盒    /    入库" if k==0 else "轮架    /    留在梯口",xx-60,221,292,22,PAPER if k==0 else SUN,"bold")
	if separate:
		rect(876,323,493,166,fade(DEEP,.67))
		txt("轮架独立检定",906,380,21,PALE,"bold")
		txt("8.0 kg",902,449,50,SUN,"mono")
		if prog>.8:corner(876,323,493,166,fade(SUN,.76),15,1.75)
	else:
		center("空槽",906,447,443,24,SUN,"bold")
		corner(SEAT.position.x,SEAT.position.y,SEAT.size.x,SEAT.size.y,MINT if SEAT.has_point(at) and held=="base" else SUN,25,2.3)
		var progress=fposmod(age*.79,1.) if g.cfg.motion else .4
		var xx=803+110*progress
		for i in range(3):arrow(xx+i*28,590,fade(PAPER,1.-.22*i),1.25)
	var at_=Vector2(465,609).lerp(Vector2(1117,621),prog)
	if held=="base" and moving:at_=Vector2(clampf(at.x,253.,1322.),clampf(at.y+56.,479.,698.))
	g.slip.rail.chassis(at_.x,at_.y,531.)
	casket(0,x,y,510.)
	if not separate:
		var hot=hit("base",196,510,541,117)
		if not moving:corner(198,518,536,101,MINT if hot else PAPER,12.,2.)
		center("封盒连轮架       33 kg",132,692,666,29,PAPER,"heading")
		center("向右移出轮架",168,737,589,21,SUN,"bold")
	else:
		gradient(0,587,812,134,fade(DEEP,.43),fade(DEEP,.98))
		txt("净盒",173,644,21,PALE,"bold")
		txt("发站整组　33 kg",165,711,21,DIM,"bold")
		pill("dec","−",387,625,69,77,false,t.n>14,38)
		pill("inc","＋",661,625,69,77,false,t.n<40,32)
		rect(467,605,181,119,Color("f3ecde"))
		rect(471,613,173,6,Color("b7ccda"))
		rect(471,711,173,6,Color("b7ccda"))
		center("%02d"%t.n,471,686,121,64,INK,"mono")
		txt("kg",591,682,23,INK,"mono")
		if hit("reel",461,589,190,150):corner(461,597,191,133,MINT,14,2.)
		center("在此上下拖动",430,765,235,17,PALE)
		pill("submit","确认净盒重    ›",1254,795,281,62,true)
	pill("return_group","重看留影",1064,797,165,57)

func fiber(i,x,y,scale_,col,dash=false):
	# Both lines cross the folded edge. Off-axis samples never create a single line.
	var sign_=1. if i==0 else -1.
	for stripe in [0,1]:
		var off=(-15 if stripe==0 else 20)*scale_
		var sk=sign_*(1. if stripe==0 else .72)
		var prev=Vector2(x+off-sk*43.*scale_,y-92.*scale_)
		for m in range(1,17):
			var u=(float(m)-8.)/8.
			var bend=(42.*u+5.*sin(u*7.)+4.*sin(u*2.8))*scale_
			var v=Vector2(x+off+sk*bend,y+u*92.*scale_)
			if not dash or m%2:ln(prev.x,prev.y,v.x,v.y,col,3.7*scale_ if stripe==0 else 2.1*scale_)
			prev=v

func draw_glass(i,loc,scale_,floating):
	var c=Color("87ede0") if i==0 else Color("f2cd96")
	var w=163*scale_
	var h=216*scale_
	var x=loc.x
	var y=loc.y
	var pane=[Vector2(x-w*.5,y-h*.5+18),Vector2(x-w*.5+18,y-h*.5),Vector2(x+w*.5,y-h*.5),Vector2(x+w*.5,y+h*.5-18),Vector2(x+w*.5-18,y+h*.5),Vector2(x-w*.5,y+h*.5)]
	poly(pane,fade(Color("122e4e"),.24 if floating else .89))
	pane.append(pane[0])
	g.draw_polyline(PackedVector2Array(pane),fade(c,.93),2.,true)
	for k in [-1.,1.]:
		ln(x+k*.3*w,y,x+k*.48*w,y,c,3.)
		ln(x+k*.4*w,y+5,x+k*.4*w,y-5,c,1.7)
	fiber(i,x,y,scale_,LIT if floating else PAPER,true)
	if not floating:center(IDENTIFIERS[i],x-94,y+144,188,22,PAPER,"bold")

func draw_magnified(q):
	var i=q.open
	var x=519.
	var y=411.
	gradient(128,163,850,598,fade(DEEP,.57),fade(DEEP,.89))
	image_part("sealfiber",Rect2(269+371*i,40,116,500),Rect2(x-67,y-234,134,572))
	# The inset ends where the reader clips the strip. Show its two sides across the fold.
	var accent=Color("fff2bf")
	fiber(i,x,y,1.,accent)
	for side in [-1.,1.]:
		var a=x+side*78
		ln(a,y,x+side*241,y,fade(PAPER,.82),1.8)
		dia(a,y,6,MINT)
	txt("折角",226,402,19,MINT,"bold")
	txt("纸纤维",711,402,19,MINT,"bold")
	txt("库端  /  侧光照读",193,243,24,PAPER,"heading")
	txt("封带正向",196,292,19,PALE)
	center("翼",x-55,585,110,30,Color("ffefcf"),"heading")
	center(IDENTIFIERS[i].right(2),x-63,628,126,43,Color("ffefcf"),"mono")
	gradient(128,697,849,130,fade(DEEP,.0),DEEP)
	if g.cfg.motion:
		var offset=sin(1.72*age)*137.
		gradient(x-71,y+offset-23,141,23,fade(PAPER,0),fade(PAPER,.13))
		ln(x-71,y+offset,x+70,y+offset,fade(PAPER,.64),1.5)
	if shock>.0:
		circle(x,y,106,RED,3.)
		circle(x,y,113,fade(RED,.43),1.4)
	gradient(1075,148,525,604,fade(DEEP,.64),fade(DEEP,.85))
	txt("发站    /    原封留片",1132,244,28,PAPER,"heading")
	para("沿折角套准。两根长纤维要从上端接到下端。",1133,307,384,20,31,PALE,"ui",2)
	for k in [0,1]:
		var loc=Vector2(1212+218*(1-k),489)
		var id="imprint:"+str(k)
		var hot=hit(id,loc.x-92,loc.y-121,184,280)
		if not moving or held!=id:draw_glass(k,loc,1.,false)
		if hot:corner(loc.x-91,loc.y-119,182,237,MINT,13.,2.)
	if moving and held.begins_with("imprint:"):
		var idx=int(held.get_slice(":",1))
		var where=Vector2(x,y) if PLACE.has_point(at) else at
		draw_glass(idx,where,1.,true)
		if PLACE.has_point(at):corner(x-113,y-134,226,270,MINT if i==idx else RED,16,3.)
	pill("closeband","回到两件封盒",1253,794,281,62)

func die(i,x,y,size_,mod=Color.WHITE):
	var src=Rect2(52,101,855,686) if i==0 else Rect2(968,103,730,681)
	var w=src.size.x/src.size.y*size_
	image_part("dockstylus",src,Rect2(x-w*.5,y-size_*.5,w,size_),mod)

func press_mark(i,x,y,k):
	var accent=Color("196669") if i==0 else Color("994e2c")
	if g.cfg.motion and k==last_i and sink>0:
		var p=1.-sink/.31
		circle(x,y,30+15*p,fade(accent,1.-p),1.7)
	if i==0:
		var outline=PackedVector2Array([Vector2(x,y-28),Vector2(x+37,y+22),Vector2(x-37,y+22),Vector2(x,y-28)])
		g.draw_polyline(outline,accent,2.3,true)
		center("量",x-23,y+12,46,19,accent,"bold")
	else:
		circle(x,y,26,accent,2.3)
		circle(x,y,22,accent,1.3)
		center("见",x-25,y+8,50,22,accent,"bold")

func draw_sign(t,q):
	var cream=Color("fbf1d9")
	var indigo=Color("2a4563")
	var b=g.flow.active()
	gradient(1070,149,530,621,fade(DEEP,.61),fade(DEEP,.89))
	rect(199,198,737,573,fade(DEEP,.59))
	rect(209,182,715,571,Color("badbe1"))
	poly([Vector2(173,161),Vector2(861,161),Vector2(905,205),Vector2(905,726),Vector2(173,726)],cream)
	poly([Vector2(861,161),Vector2(905,205),Vector2(861,205)],Color("dcc99f"))
	txt("附件交接    /    补记",217,228,30,INK,"heading")
	right("计重、见证分行记录",566,225,285,21,indigo)
	ln(213,260,858,260,indigo,2.)
	txt("翼 71　左角       翼 17　右角",219,298,19,indigo,"bold")
	right("压记",737,298,110,19,indigo,"bold")
	for order in range(4):
		var k=t.order[order]
		var y=362+83*order
		var hot=hit("folio:"+str(k),193,y-40,696,80)
		if hot:rect(206,y-38,664,74,Color("e4dbbd"))
		txt("%02d"%(order+1),220,y+8,20,indigo,"mono")
		fit(b.items[k][0],286,y+9,419,23,INK,"bold")
		ln(211,y+40,860,y+40,fade(indigo,.3))
		if t.slots[k]>=0:press_mark(t.slots[k],821,y,k)
		else:corner(779,y-28,84,57,indigo if hot else fade(indigo,.6),9,1.5)
	txt("见证范围    /    双人在场核收期间",221,694,20,indigo,"bold")
	for k in [0,1]:
		var pos=PRESS[k]
		var id="stampdie:"+str(k)
		var hot=hit(id,pos.x-173,pos.y-108,346,224)
		var c=MINT if k==0 else SUN
		var on=q.stamp==k or hot
		var lift=7 if hot and g.cfg.motion else 0.
		if held!=id or not moving:die(k,pos.x,pos.y-18.-lift,152.)
		else:die(k,pos.x,pos.y-18.,152.,fade(PAPER,.21))
		if on:ln(pos.x-150,pos.y+119,pos.x+150,pos.y+119,c,2.5)
		center(["△　计重组成","○　保管见证"][k],pos.x-177,pos.y+102,354,23,c,"bold")
	if moving and held.begins_with("stampdie:"):
		die(int(held.get_slice(":",1)),at.x,at.y-43,112.)
	pill("clear","重新压记",1059,796,167,59)
	pill("submit","分联留存    ›",1252,793,282,65,true,not t.slots.has(-1),21)


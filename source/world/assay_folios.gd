extends "res://world/assay_shared.gd"
# The folded folios are prepared for two different people. The hinge keeps
# each original in place. No one may forge a signature with this action.
const ARMS=["writefive","clock","scope"]
const ASSOCIATED=[[0],[1],[2],[0,2],[0,1],[2]]
const CARBON=["终端回执","事件原页","授权摘录"]
const MISFILED=[
	"第五次的引用值有终端原始回执。勾出有读数的那一栏。",
	"硬件页已将两个动作归在同一笔。相邻序号与打出的时间是两种记录。",
	"权限摘录里有模块可写入的范围。别把权限本身也抹掉。",
	"有写入权的人和实际执行的人可以不同。还需要具体执行记录。",
	"核验终端记了第五次引用值，谁把申请送进来仍缺前一环。",
	"权限条款没有逐字记载交谈。要核实原话，需另调当时的记录。"]
const BRIEF=[
	"引用判据    0.020     ·    11842.10.06",
	"同笔追加    第五次写入提交后，设备进入保护",
	"承名者模块    在获委托的范围内可以写入参数"]
const POST=Vector2(997.,752.)
var held=""
var origin=Vector2.ZERO
var current=Vector2.ZERO
var moving=false
var last=-1
var touched=-10.
var contact=-1

func active():
	var s=g.s
	return s.get("mode","")=="sort" and s.get("chapter","")=="008" and g.flow.active().get("type","")=="sort"

func reset():
	held=""
	moving=false
	contact=-1
	last=-1
	touched=-10.

func init():
	reset()
	if not active():return
	var t=g.s.temp
	if not t.has("ruling"):
		t.ruling={"rev":1,"source":-1,"linked":[-1,-1,-1,-1,-1,-1],"guide":false,"ready":false,"correction":-1}
		# Old decisions are retained. Require an origin for each new copy.
		for n in 6:
			if t.slots[n]>=0:t.ruling.linked[n]=ASSOCIATED[n][0]

func valid(s,b):
	if s.mode!="sort" or s.chapter!="008":return true
	var t=s.temp
	if b.get("type","")!="sort" or not (t.get("slots") is Array) or t.slots.size()!=6:return false
	if not (t.get("order") is Array) or t.order.size()!=6 or t.get("selected",-10) not in [-1,0,1,2,3,4,5]:return false
	for n in 6:
		if n not in t.order or t.slots[n] not in [-1,0,1]:return false
	if not t.has("ruling"):return true
	var r=t.ruling
	if not r is Dictionary or r.get("rev")!=1 or not r.get("linked") is Array or r.linked.size()!=6:return false
	if not r.get("guide") is bool or not r.get("ready") is bool or r.get("source",-10) not in [-1,0,1,2]:return false
	if r.get("correction",-10) not in [-1,0,1,2,3,4,5]:return false
	for n in 6:
		if (t.slots[n]==-1 and r.linked[n]!=-1) or (t.slots[n]!=-1 and r.linked[n] not in [0,1,2]):return false
		if r.ready and (b.items[n][1]!=t.slots[n] or r.linked[n] not in ASSOCIATED[n]):return false
	return true

func info(deep=false):
	if g.s.temp.ruling.ready:return "握住蓝瓷笔的尾孔，将它向右滑到交接端。纪行舟会为自己的申请具名。"
	if deep:return "找容差先看终端回执，排先后读事件原页，查可写范围翻授权摘录。具体经手、申请来源和告知原话都需要另调。"
	return "取一行待审事项，压住相关原件的页耳。已经能写进意见的抄在上联，仍缺凭据的列入调阅申请。"

func press(id,p):
	held=id
	origin=p
	current=p
	moving=false
	contact=-1

func motion(id,p):
	if id!=held or held=="":return
	current=p
	if p.distance_to(origin)>7.:moving=true
	if moving and id=="handoff":
		var idx=clampi(floori((p.x-origin.x)/66.),0,4)
		if idx!=contact:
			contact=idx
			g.sound.fx("tick",.23,1.+idx*.09)

func release(id,dest,p):
	motion(id,p)
	var move_=moving
	var dx=p-origin
	held=""
	moving=false
	if id=="handoff" and move_:
		if dx.x>=214. and absf(dx.y)<88.:click("handoff")
		else:hint_line("把笔尾从扣点上推开，再沿槽向右递过去。")
		return
	if id.begins_with("item:") and move_ and dest.begins_with("cite:"):
		pick(int(id.get_slice(":",1)),false)
		click(dest)
		return
	if move_ and id.begins_with("cite:") and dest.begins_with("group:"):
		cite(int(id.get_slice(":",1)))
		click(dest)
		return
	if id==dest:click(id)

func hint_line(text_):
	g.s.temp.memo=text_
	g.sound.fx("paper",.52)
	g.checkpoint()

func pick(n,toggle=true):
	if n not in range(6):return
	var t=g.s.temp
	t.memo=""
	t.selected=-1 if toggle and t.selected==n else n
	var r=t.ruling
	r.guide=false
	r.source=t.ruling.linked[n] if t.selected>=0 else -1
	r.correction=-1
	g.sound.fx("leafup",.58)
	g.checkpoint()

func cite(n):
	if n not in [0,1,2]:return
	var t=g.s.temp
	t.ruling.guide=false
	t.ruling.source=n
	t.memo=""
	g.sound.fx("feeclip",.59)
	g.checkpoint()

func copy_to(n):
	if n not in [0,1]:return
	var t=g.s.temp
	var r=t.ruling
	if t.selected<0:hint_line("在左边点出要抄的那一行。");return
	if r.source<0:hint_line("压住一枚页耳作出处，再抄到合适的联上。");return
	last=t.selected
	touched=g.time
	r.linked[t.selected]=r.source
	t.slots[t.selected]=n
	r.source=-1
	r.correction=-1
	t.selected=-1
	t.memo=""
	g.sound.fx("pencil",.61)
	g.checkpoint()

func verify(t):
	var b=g.flow.active()
	var r=t.ruling
	if -1 in t.slots:hint_line("还有一行没有定去处。");return
	if t.selected>=0:hint_line("手里还有一行，抄定或再点原行放下。");return
	for n in t.order:
		if r.linked[n] not in ASSOCIATED[n] or t.slots[n]!=b.items[n][1]:
			r.correction=n
			t.selected=n
			r.source=r.linked[n]
			r.guide=false
			var msg=MISFILED[n]
			if r.linked[n] not in ASSOCIATED[n]:
				msg="对不上出处。"+["核验使用的是哪个值，要看终端实际引用的那一栏。","谁把保护和提交排进同一笔记录？","哪些人可以改参数，在哪一页有规定？","要分清能写和写过，翻权限清单或查实际调用的版本。","找十月六日那次调用留下的页，看看申请人有没有落名。","先查给承名者模块的委托范围，再看它有没有记录逐字告知。"][n]
			g.cases.miss(msg)
			return
	r.ready=true
	r.source=-1
	r.guide=false
	r.correction=-1
	t.memo=""
	g.sound.fx("railfull",.55)
	g.reset_focus()
	g.checkpoint()

func click(id):
	var t=g.s.temp
	var r=t.ruling
	if id=="foliohelp":
		r.guide=not r.guide
		g.sound.fx("paper",.59)
		g.checkpoint()
		return
	if r.ready:
		if id=="revise":
			r.ready=false
			r.guide=false
			g.reset_focus()
			g.checkpoint()
		elif id=="handoff":
			var b=g.flow.active()
			if not valid(g.s,b):return
			g.sound.fx("wheelhome",.72)
			g.s.log.append(["两份附页","技术核实和申请调阅各列三项，尚待各自署名。",g.s.loc])
			g.cases.say_after(b.done)
		return
	var i=int(id.get_slice(":",1))
	match id.get_slice(":",0):
		"item":pick(i)
		"cite":cite(i)
		"group":copy_to(i)
		"clear":
			reset()
			t.ruling.linked.fill(-1)
			t.ruling.source=-1
			t.ruling.correction=-1
			t.slots.fill(-1)
			t.selected=-1
			t.memo=""
			g.sound.fx("paper",.7)
			g.checkpoint()
		"submit":verify(t)

func draw():
	env("signingrail")
	var t=g.s.temp
	var b=g.flow.active()
	var r=t.ruling
	var on=t.selected
	var hover=-1
	var moving_item=moving and held.begins_with("item:")
	var pointing=moving and held.begins_with("cite:")
	var carry=int(held.get_slice(":",1)) if moving_item or pointing else -1
	if moving_item:on=carry
	var arm=carry if pointing else int(r.source)
	txt("待核事项",95,170,24,LIT,"heading")
	right("%02d   /   06"%[6-t.slots.count(-1)],396,169,187,18,SUN,"mono")
	edge(91,201,510,341,24,Color("0e345b"),Color("40629a"))
	shim(111.,183.,468.,355.,Color("deedf8"))
	for j in 6:
		var i=int(t.order[j])
		var y=218.+51.*j
		var hot=not r.ready and hit("item:"+str(i),125.,y-21.,444.,49.)
		var mark=t.slots[i]
		var c=SEA if mark==0 else (CARDINAL if mark==1 else INK2)
		if r.correction==i:c=VERMILION
		if on==i or hot:
			var y1=y-23.
			edge(119.,y1,475.,50.,9,Color("ffedbf") if on==i else Color("fcf6ed"),BRONZE)
			if hot:hover=i
		ln(142.,y+27.,550.,y+27.,fade(INK2,.28))
		disc(137.,y+4.,4.4,NIB)
		txt("%02d"%(j+1),158.,y+11.,17,c,"mono")
		fit(b.items[i][0],202.,y+12.,298.,21,NIB,"bold")
		if mark>=0:
			circle(534.,y+5.,17.,c,1.6)
			center("核" if mark==0 else "调",513.,y+12.,42.,18,c,"bold")
		elif i==on:dia(535.,y+5.,6.,c)
		else:ln(524.,y+5.,545.,y+5.,fade(INK2,.63))
	for i in 3:
		var x=93.+172.*i
		var h=not r.ready and hit("cite:"+str(i),x,545.,167.,78.)
		var up=h or arm==i
		var y=541. if up else 553.
		var tone=Color.WHITE if up else Color("c9d7e3")
		if pointing and carry==i:tone=Color("516385a9")
		shard(i,Vector2(x+82.,y+30.),tone)
		if up and not pointing:
			ln(x+33.,y+67.,x+125.,y+67.,MINT,1.6)
			dia(x+79.,y+67.,4.,MINT)
		if h:hover=i+6
	fronts(b,t,r,arm)
	var lead="选出要核的那一行"
	var more="下方有三枚页耳。按住相关页耳，查看原件上能支持这项意见的字句。"
	if on>=0:
		lead=b.items[on][0]
		more="按下相关的页耳，对照留存的原句。可把待审行拖到页耳，也可分别点按。"
	if hover>=6 and not pointing:arm=hover-6
	if arm>=0:
		var ev=g.s.ev[ARMS[arm]]
		lead=ev.name+"    /    "+ev.source
		more=ev.note
	if r.ready:
		lead="留给纪行舟的笔"
		more="蓝瓷尾孔扣住防滚销。握尾孔把笔往右推，圆头朝向接笔的人，签字端仍护在自己这边。"
	if r.guide:
		lead="为什么要分两联？"
		more="技术附页只能写明已经查到的事。若缺执行者、发起来源或原话，就在申请联标明从哪份材料接着调。两个人只签自己的部分。"
	fit(lead,95.,668.,520.,20,SUN,"bold")
	para(more,95.,706.,518.,18,27,LIT,"ui",4)
	if hit("foliohelp",95.,817.,242.,53.) or r.guide:ln(97.,866.,334.,866.,MINT,2.)
	dia(108.,844.,7.,SUN,r.guide)
	txt("收起注释" if r.guide else "技术与程序",130.,851.,19,MINT,"bold")
	var note="选一项，按相关页耳，再点要抄入的联。"
	if t.selected>=0 and r.source>=0:note="检查出处。把页耳拖到一联，或点联落字。"
	elif r.ready:note="拿笔尾，沿槽向右送。"
	elif -1 not in t.slots:note="点原行可改，请复核两联。"
	if t.memo!="":note=t.memo
	para(note,625.,833.,507.,19,29,RED if t.memo!="" else OPAL,"bold",2)
	pill("revise" if r.ready else "clear","再核一遍" if r.ready else "清空两联",1165.,806.,152.,58.)
	if not r.ready:pill("submit","复核两联    ›",1331.,806.,183.,58.,true,-1 not in t.slots and t.selected<0,20)
	if moving_item:
		var p=current
		shim(p.x-158,p.y-29,316.,56.,VELLUM)
		center(b.items[carry][0],p.x-154.,p.y+6.,308.,19,SEA,"bold")
	elif pointing and on>=0:
		peg(current.x,current.y,8.)
		g.draw_dashed_line(origin,current,fade(OPAL,.72),1.7,10.)
		shard(carry,current,Color.WHITE)
	pen(r)

func shard(i,p,tone):
	var src=[Rect2(22.,218.,664.,280.),Rect2(751.,217.,651.,297.),Rect2(1467.,219.,694.,292.)][i]
	var u=Vector2(168.,74.)
	image_part("indexshards",src,Rect2(p-u*.5+Vector2(0.,5.),u),Color(.02,.05,.1,.49))
	image_part("indexshards",src,Rect2(p-u*.5,u),tone)
	var ink_=BACK if i!=1 else PAPER
	var x=p.x-53.+[0.,3.,11.][i]
	if i==2:center(CARBON[i],x+1.,p.y+6.,101.,17,fade(SNOW,.56),"bold")
	center(CARBON[i],x,p.y+5.,101.,17,ink_,"bold")

func fronts(b,t,r,arm):
	for i in 2:
		var x=681.+i*59.
		var y=127.+i*269.
		var c=SEA if i==0 else CARDINAL
		var h=not r.ready and hit("group:"+str(i),x,y,731.,261.)
		var paper=Color("fcf2df") if i==0 else Color("efeee5")
		if h:paper=paper.lightened(.39)
		shim(x+6.,y+5.,719.,295.,BRONZE if not i else INK2)
		shim(x,y,719.,291.,paper)
		# Indexed clamp keeps the originals removable and unpunctured.
		place(Vector2(x+29.,y+134.),-PI*.5)
		image_part("leafclamp",Rect2(9.,227.,2150.,252.),Rect2(-130.,-21.,260.,42.))
		restore()
		txt("技术附页" if i==0 else "调阅申请",x+85.,y+52.,26,c,"heading")
		txt("本次查实" if not i else "尚缺原件",x+238.,y+51.,19,c,"bold")
		right("白序    /    待署名" if not i else "纪行舟    /    待署名",x+394.,y+51.,279.,18,INK2,"bold")
		ln(x+78.,y+71.,x+676.,y+71.,c,1.9)
		var k=0
		for index in t.order:
			if t.slots[index]!=i:continue
			var py=y+101.+k*28.
			var n=t.ruling.linked[index]
			var tone=VERMILION if r.correction==index else NIB
			if last==index and g.time-touched<.7 and g.cfg.motion:
				var progress_=smoothstep(.0,.54,g.time-touched)
				ln(x+82.,py+6.,x+88.+401.*progress_,py+6.,COPPER,1.8)
			txt("%02d"%(t.order.find(index)+1),x+87.,py,16,c,"mono")
			fit(b.items[index][0],x+127.,py,361.,19,tone,"bold")
			right(CARBON[n],x+496.,py,175.,17,c,"bold")
			k+=1
		if not k:
			for f in 3:ln(x+87.,y+128.+48.*f,x+656.,y+128.+48.*f,fade(INK2,.4),1.2)
			if h and t.selected>=0 and arm>=0:fit(b.items[t.selected][0],x+93.,y+119.,434.,22,c,"bold")
		if h:corner(x+64.,y+18.,629.,237.,c,18.)
	if not r.ready and arm>=0:
		edge(750.,656.,696.,43.,8,Color("f1d399"),BRONZE)
		fit(BRIEF[arm],778.,685.,643.,18,NIB,"bold")

func pen(r):
	# Back of the pen locks to the runner at 68% length, above the paper.
	var x=POST.x
	var y=POST.y
	var u=.0
	var docked=0.
	if r.ready:
		if held=="handoff" and moving:u=clampf((current.x-origin.x)/257.,.0,1.)
		docked=12.*sin(PI*minf(1.,u*3.))
		edge(657.,y-24.,779.,49.,22,fade(DEEP,.89),LIT)
		ln(700.,y,1414.,y,COPPER,3.)
		if u<.5:sweep_arrow(Vector2(1163.,y),Vector2(1390.,y))
		peg(1413.,y,12.)
	else:
		ln(711.,y,1161.,y,fade(SHIFT,.85),2.)
		edge(1088.,y-11.,47.,22.,8,BRONZE,EDGE)
	var tip=Vector2(x+u*257.-269.,y-docked)
	image_part("nibkit",Rect2(55.,214.,2064.,274.),Rect2(tip.x,tip.y-30.,418.,55.))
	peg(x,y,8.,Color("ffce8f"))
	if r.ready:
		var h=hit("handoff",x-84.,y-42.,237.,85.)
		if h or g.cfg.help:corner(tip.x+207.,tip.y-31.,203.,59.,MINT,13.)
	else:
		txt("纪行舟    /    笔尾入扣",1194.,y+7.,18,OPAL,"bold")


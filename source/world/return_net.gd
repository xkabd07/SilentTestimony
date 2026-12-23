extends "res://ui/ink.gd"
# Household return. Both ends are pressure boundaries. A dead end can
# still be wet, even when no water is circulating through a branch.
const A=Vector2(349,484)
const B=Vector2(956,484)
const JOINT=Vector2(652,484)
const TAPS=[Vector2(459,484),Vector2(844,484),Vector2(652,294),Vector2(652,629),Vector2(182,484),Vector2(1126,484)]
const NAMES=["舱内入口","舱内出口","跨接管","排入回收囊","总进","总回"]
const INITIAL=[true,true,false,false,true,true]
const TEAL=Color("60f7e9")
const AMBER=Color("ffb966")
const NIGHT=Color("06152e")
var lesson=-1.
var scan_time=.0
var pulse=-1.
var selected=-1
var splash=-1.
var example=-1
var drain_time=3.
const EXAMPLE_STEP=2.65
const ORDER=[2,0,1,3]
const DOT_TIME=.32


func restore():
	lesson=-1.
	example=-1
	drain_time=3.
	selected=-1
	scan_time=.0
	pulse=-1.
	splash=-1.

func prepare(b):
	restore()
	b.net={"open":INITIAL.duplicate(),"attempt":0,"old":-1,"why":-1,"seen":false,"leak":false}
	b.note=""
	b.step=0

static func diagnose(v):
	var loop=v[4] and v[5] and (v[2] or v[0] and v[1])
	# If one building port is shut, the other can still feed the leak
	# through the bypass. Pressure at an isolated stub implies no flow.
	var fed_l=v[0] and (v[4] or (v[2] and v[5]))
	var fed_r=v[1] and (v[5] or (v[2] and v[4]))
	return {"loop":loop,"left":fed_l,"right":fed_r,"dry":not fed_l and not fed_r and not v[0] and not v[1] and v[3],"ok":loop and not v[0] and not v[1] and v[3]}

static func valid(s):
	var b=s.get("bag",{})
	if b.get("tool")!="valve" or s.chapter!="001" or s.mode!="bench" or s.beat!=2:return false
	if not b.get("note") is String:return false
	if not b.get("step") is int or b.step not in [0,1,2,3]:return false
	var a=b.get("net")
	if not a is Dictionary or not a.get("open") is Array or a.open.size()!=6:return false
	for w in a.open:
		if not w is bool:return false
	for k in ["attempt","old","why"]:
		if not a.get(k) is int:return false
	if not a.get("seen") is bool or not a.get("leak") is bool:return false
	if a.attempt<0 or a.old not in [-1,0,1,2] or a.why not in [-1,0,1,2]:return false
	if b.step==0 and (a.open!=INITIAL or a.leak):return false
	if b.step>=1 and not a.seen:return false
	if b.step>=2 and (not a.leak or not diagnose(a.open).ok):return false
	if b.step<2 and a.old!=-1:return false
	if b.step==3 and a.old!=1:return false
	if b.step!=3 and a.why!=-1:return false
	return true

func hint(deep):
	match g.s.bag.step:
		0:return "智核已经扫描了接头。点「重放用水记录」，留意两次声响之间的间隔，再进入模拟。"
		1:return "打开跨接管，关闭舱内入口和出口，最后排入回收囊。总进和总回要保持开通。" if deep else "水能从两端压回来。先给邻居留条路，再把漏点两边都断开。管里的余水也得有去处。"
		2:return "选中间那帧。找三号接头，还要有旁边一段同样粗细的管壁作参照。" if deep else "压差和凹深是两种测量。哪一帧能和今天的扫描比？"
	return "两次读数相差约半毫米。扫描能测到变化，不能告诉你变化发生在哪一天。"

func respond(s,wrong=false):
	var b=g.s.bag
	b.note=s
	if wrong:b.net.attempt+=1
	g.sound.fx("reject" if wrong else "tick",.54)

func advance_to(b,i):
	b.step=i
	b.note=""
	restore()
	g.reset_focus()
	g.sound.fx("focus",.58)

func act(id,b):
	var q=b.net
	var v=q.open
	if id=="rn:demo":
		lesson=.0 if lesson<.0 else -1.
		example=-1
		return
	# Exit on the first touch, so none of the preview settings can be
	# mistaken for the player's saved switches or submitted as evidence.
	if lesson>=0.:
		lesson=-1.
		example=-1
		return
	if id=="rn:reset" and b.step==1:
		q.open=INITIAL.duplicate()
		selected=-1
		respond("模拟已重置。楼内供水不受试算影响。")
		return
	var ix=int(id.get_slice(":",1))
	match b.step:
		0:
			if id=="rn:play":
				q.seen=true
				pulse=.0
				g.sound.fx("water",.75)
				respond("楼上用水。看三号接头。")
			if id=="rn:begin" and q.seen and pulse<0.:advance_to(b,1)
		1:
			if id.begins_with("port:") and ix in range(6):
				selected=ix
				var was_empty=diagnose(v).dry
				v[ix]=not v[ix]
				var d=diagnose(v)
				if d.dry and not was_empty:drain_time=.0
				respond(NAMES[ix]+("已通" if v[ix] else "已断")+"　 /　"+status_for(d,v))
			elif id=="rn:test":
				var d=diagnose(v)
				if not d.ok:
					respond(status_for(d,v),true)
					return
				q.leak=true
				advance_to(b,2)
				splash=.0
				g.files.earn("home")
				g.sound.fx("water",.65)
			elif id=="rn:back":g.stage.return_field()
		2:
			if id.begins_with("past:") and ix in range(3):
				q.old=ix
				if ix==1:respond("同一处接头，旁边也有完整的管壁。可以叠合。")
				else:respond("这张只记了公共管段的压力，没拍到三号接头。" if ix==0 else "同样是三号接头，但缺了旁边的管壁，没法定出原来的外沿。",true)
			if id=="rn:join" and q.old==1:
				advance_to(b,3)
				g.files.earn("bytouch")
		3:
			if id.begins_with("read:") and ix in range(3):
				q.why=ix
				respond(["两次扫描之间隔了一个月，漏水声只能告诉你什么时候听见它。","同一段管壁作基准，凹陷加深了约半毫米。","这里只量了接头的凹陷。供暖压力还得查楼里的记录。"][ix],ix!=1)
			if id=="rn:save" and q.why==1 and valid(g.s):
				var s=g.s
				s.flags["001.return_net"]={"attempts":q.attempt,"reference":"09.13","source":"local","mm":[1.5,2.]}
				s.director.checks+=1
				if q.attempt==0:g.files.earn("datum")
				g.flow.obtain({"id":"delta","name":"三号接头 · 两期扫描","source":"住舱智核 · 本地留存","note":"以上月和今天都拍到的同径管壁为基准，凹深从约 1.5 毫米变为约 2 毫米。两次扫描都没记录损伤发生的时刻。"})
				if g.environs.active():g.environs.exit_all()
				s.bag={}
				g.sound.fx("confirm")
				g.flow.next()
				g.checkpoint()
				return
	g.checkpoint()

func status_for(d,v):
	if not v[4] or not v[5]:return "这样会切断楼里的总管。先恢复两端，别让其他住户停暖。"
	if not d.loop:return "公共回水断了。上面的跨接管能绕过这段住舱。"
	if v[3] and (d.left or d.right):return "回收囊会一直进水。先隔开接头两端。"
	if d.right and not d.left:return "出口还连着回水管。水会从右边倒灌。"
	if d.left and not d.right:return "左边的入口还在给接头加压。"
	if d.left and d.right:return "两端都有压力。三号接头还在漏。"
	if not v[3]:return "接头已经隔开，管里还存着水。往哪儿排？"
	return "三号接头已卸压。公共回水通畅，可以执行。"

func tick(dt):
	scan_time+=dt
	drain_time+=dt
	if lesson>=0.:
		lesson+=dt
		var step=g.s.bag.step
		if lesson>=(4 if step==1 else 3)*EXAMPLE_STEP:
			lesson=-1.
			example=-1
		elif lesson>=DOT_TIME:
			var index=floori((lesson-DOT_TIME)/EXAMPLE_STEP)
			if index!=example:
				example=index
				if step==1:g.sound.fx("tick",.36,1.06-.08*index)
				elif step==0 and index!=0:g.sound.fx("water",.46 if index==1 else .61)
	if pulse>=0.:
		pulse+=dt
		if pulse>=1.35:
			g.sound.fx("water",.73)
			pulse=-1.
			g.s.bag.note="隔了两拍，三号接头开始滴水。公共管路的压力传到了这里。"
	if splash>=0.:
		var t=splash
		splash+=dt
		if t<.57 and splash>=.57:g.sound.fx("water",.47)
		if splash>1.1:splash=-1.

func ribbon(p,q,on,reverse=false,water=true):
	var c=TEAL if on else Color("6689a3")
	var dir=(q-p).normalized()
	var l=p.distance_to(q)
	for w in [36,26,18,10]:
		var col=[Color("030d21"),Color("487697"),Color("0d233a"),fade(c,.29 if on else .12)][[36,26,18,10].find(w)]
		ln(p.x,p.y,q.x,q.y,col,w)
	if on and water:
		var count=maxi(1,int(l/47))
		for j in range(count):
			var u=fposmod(j+(g.time*1.6 if g.cfg.motion and water else .42),float(count))/count
			if reverse:u=1.-u
			var at=p.lerp(q,u)
			var d=dir*(1. if not reverse else -1.)
			ln(at.x-d.x*11,at.y-d.y*11,at.x,at.y,fade(c,.82),3.)
			# The arrowhead still conveys direction in reduced motion.
			for k in [-1.,1.]:
				var tail=at-d*6.+d.orthogonal()*k*4.
				ln(tail.x,tail.y,at.x,at.y,c,2.2)

func port(i,on,lit):
	var at=TAPS[i]
	var c=TEAL if on else AMBER
	var hover=hit("port:"+str(i),at.x-47,at.y-46,94,92)
	disc(at.x,at.y,40,NIGHT)
	circle(at.x,at.y,37,c,3 if hover or lit else 1.6)
	for j in [0.,PI]:
		g.draw_arc(at,31,j+.12,j+2.82,22,fade(c,.66),3.,true)
	var d=Vector2(17.,0.) if on!=(i==3) else Vector2(.0,17.)
	ln(at.x-d.x,at.y-d.y,at.x+d.x,at.y+d.y,c,6.)
	if hover or lit:circle(at.x,at.y,45,fade(PAPER,.71),1.7)
	var y=at.y+70 if i!=3 else at.y+65
	center(NAMES[i]+" · "+("通" if on else "断"),at.x-111,y,222,18,c,"bold")

static func example_net(index):
	var v=INITIAL.duplicate()
	for i in range(clampi(index+1,0,4)):
		v[ORDER[i]]=not v[ORDER[i]]
	return v

func network(v):
	var preview=lesson>=.0
	if preview:v=example_net(example)
	var d=diagnose(v)
	var fed=d.left or d.right
	var cross=v[2] and ((v[4] and v[5]) or (v[4] and d.right) or (v[5] and d.left))
	var from_return=not v[4]
	var show_out=d.loop and d.left and d.right and not v[3]
	var drain=v[3] and fed
	var wet=!d.dry
	var empty_time=lesson-3.*EXAMPLE_STEP-DOT_TIME if preview else drain_time
	var flushing=d.dry and empty_time<1.02 and g.cfg.motion
	# A shut port splits its line into two independently pressurised
	# lengths. Do not depict circulation through a dead end.
	var supply_runs=v[4] and (d.loop or fed)
	var return_runs=v[5] and (d.loop or (fed and not v[4]) or (d.right and not d.left))
	ribbon(Vector2(75,484),TAPS[4],true,false,supply_runs)
	ribbon(TAPS[4],A,v[4] or (v[2] and v[5]),false,supply_runs)
	ribbon(A,TAPS[0],v[4] or (v[2] and v[5]),false,d.left)
	ribbon(TAPS[0],JOINT,wet or flushing,false,d.left or flushing)
	ribbon(B,TAPS[1],v[5] or (v[2] and v[4]),show_out,d.right)
	ribbon(TAPS[1],JOINT,wet or flushing,show_out,d.right or flushing)
	ribbon(B,TAPS[5],v[5] or (v[2] and v[4]),not d.loop,return_runs)
	ribbon(TAPS[5],Vector2(1214,484),true,not d.loop,return_runs)
	var upper_left=Vector2(349,294)
	var upper_right=Vector2(956,294)
	var west=v[4] or (v[2] and v[5])
	var east=v[5] or (v[2] and v[4])
	ribbon(A,upper_left,west,from_return,cross)
	ribbon(upper_left,TAPS[2],west,from_return,cross)
	ribbon(TAPS[2],upper_right,east,from_return,cross)
	ribbon(upper_right,B,east,from_return,cross)
	ribbon(JOINT,TAPS[3],wet or flushing,false,drain or flushing)
	ribbon(TAPS[3],Vector2(652,738),drain or flushing,false,drain or flushing)
	if fed or flushing:
		var falling=fposmod(scan_time*1.3,1.) if g.cfg.motion else .6
		var drop_y=548.+falling*52.
		disc(708,drop_y,5.,TEAL)
		poly([Vector2(703,drop_y),Vector2(708,drop_y-11.),Vector2(713,drop_y)],TEAL)
	for p in [A,B,Vector2(349,294),Vector2(956,294)]:
		disc(p.x,p.y,16,Color("224463"))
		circle(p.x,p.y,16,Color("80a6be"),2)
		dia(p.x,p.y,6,LIT)
	var warn=RED if fed else AMBER if not d.dry else TEAL
	disc(652,484,64,NIGHT)
	circle(652,484,60,warn,2.)
	for i in range(8):
		var phi=i*TAU/8
		g.draw_arc(JOINT,52,phi+.04,phi+.66,15,fade(warn,.6),4.,true)
	center("03",602,495,100,30,warn,"mono")
	center("三号接头",535,404,234,19,warn)
	for i in range(6):port(i,v[i],i==(ORDER[example] if preview and example>=0 else selected if not preview else -1))
	txt("供热总管",76,435,21,LIT)
	txt("回水",1141,435,21,LIT)
	ln(1236,230,1236,706,LINE,1)
	txt("演示中  /  不会提交" if preview else "模 拟 结 果",1274,274,18,SUN if preview else DIM)
	for i in range(3):
		var y=327+123*i
		var ok=[d.loop,not fed,d.dry][i]
		txt(["公共回路","接头两端","管内余水"][i],1274,y,19,PALE)
		dia(1285,y+38,8,TEAL if ok else AMBER,ok)
		txt(["畅通","已隔离","已排空"][i] if ok else ["断流","仍有压力","未排净"][i],1309,y+46,25,TEAL if ok else AMBER,"bold")
	pill("rn:reset","还原模拟",1271,652,210,48)
	pill("rn:back","回到厨房",75,678,155,44)
	pill("rn:test","执行方案",1274,794,249,60,true,not preview)

func profile(x,y,w,depth,c,partial=false):
	var pieces=50
	var line=[]
	for i in range(pieces+1):
		var u=float(i)/pieces
		if partial and (u<.30 or u>.70):continue
		var h=depth*exp(-pow(absf((u-.52)*6.7),2.))
		var p=Vector2(x+w*u,y+h)
		if i>0 and not line.is_empty():
			var last=line.back()
			ln(last.x,last.y,p.x,p.y,c,3.4)
		if i%2==0:ln(p.x,p.y,p.x,y+depth+42,fade(c,.19),1.7)
		line.append(p)

func scans(b):
	var q=b.net
	var now=b.step==0
	var compare=b.step==3
	var y=314 if now else 286
	var x0=69
	var w=904
	var height=100 if now else 82
	for i in range(23):
		var x=x0+i*w/22.
		ln(x,y-64,x,y+height+97,fade(LIT,.086),1.)
	for i in range(6):
		var yy=y+i*height*.25
		ln(x0,yy,x0+w,yy,fade(LIT,.23),1.)
	profile(x0,y,w,height,TEAL)
	if compare or q.old==1:profile(x0,y,w,height*.75,AMBER)
	txt("10.13    04∶40    /    三号接头    +    同径管段",70,y-32,19,LIT)
	var sx=70+w*fposmod(scan_time*.38,1.) if g.cfg.motion else 540
	ln(sx,y-18,sx,y+height+64,fade(TEAL,.52),1.5)
	txt("本次  ≈ 2.0 mm",74,y+height+89,23,TEAL,"bold")
	if compare or q.old==1:txt("上月  ≈ 1.5 mm",301,y+height+89,23,AMBER,"bold")
	if now:
		txt("楼上用水",75,616,22,PALE)
		txt("水槽滴声",75,692,22,PALE)
		for row in range(2):
			var y0=611+row*76
			ln(210,y0,957,y0,LINE,1.5)
			for j in range(7):
				var x=244+j*112
				var light=(example>row) if lesson>=0. else q.seen and (pulse<0 or pulse>=.675*(j-1))
				var high=j==(1+2*row)
				var c=(TEAL if row==0 else AMBER) if light else DIM
				if high and light:
					for k in range(-6,7):
						var value=31*exp(-absf(k/3.))
						ln(x+6*k,y0-value,x+6*k,y0+value,c,3)
				else:disc(x,y0,3,c)
		if pulse>=0:ln(356+pulse*166,559,356+pulse*166,726,LIT,2)
		var unit=g.tex("pulse23")
		var viewport=Rect2(1070.,234.,389.,153.)
		var cut=Rect2(.244,.255,.518,.36)
		image_part("pulse23",Rect2(cut.position*unit.get_size(),cut.size*unit.get_size()),viewport,Color.WHITE)
		frame(1070,234,389,153,fade(TEAL,.51))
		if pulse>=0:
			var u=1073+382.*clampf(pulse/2.,.0,1.)
			ln(u,234,u,387,TEAL,2.5)
		txt("漏点在三号接头",1070,437,28,PAPER,"heading")
		para("楼上用热水时，换热器接通供热管。六点全楼恢复供暖，这里还得受压。先听一遍记录。",1070,479,392,21,32,PALE)
		pill("rn:play","重放用水记录",1070,607,339,60,not q.seen)
		pill("rn:begin","进入隔离模拟",1274,794,249,60,true,q.seen and pulse<0)
	else:
		txt("舱内存档    /    09.13",1085,289,20,AMBER)
		para("公共回路已恢复。想知道这处凹陷有没有加深，得找对上月的记录。" if not compare else "这两帧之间隔了一个月。维修单上，哪一项可以直接用它们作证？",1085,350,394,23,38,PAPER)
		for i in range(3):
			var x=73+490*i
			var which=q.why if compare else q.old
			var on=which==i
			var id=("read:" if compare else "past:")+str(i)
			var hovered=hit(id,x,533,458,184)
			var c=AMBER if on else LIT if hovered else DIM
			rect(x,533,458,184,fade(Color("203c58"),.66 if on or hovered else .21))
			ln(x,533,x+458,533,c,2)
			txt(["A","B","C"][i],x+23,570,17,c,"mono")
			if compare:
				para(["接头是今天凌晨四点四十漏的。","凹陷比上月深了约半毫米。","楼里的供暖压力比上个月高。"][i],x+46,615,357,23,37,c,"bold")
			else:
				if i>0:profile(x+60,578,340,30,c,i==2)
				else:
					for j in range(38):ln(x+60+j*9,614,x+60+j*9,614-15.*(1.+sin(.54*j)),c,3.)
				center(["公共回路　/　压力","三号接头　/　全段","三号接头　/　局部"][i],x,690,458,21,c)
		pill("rn:save" if compare else "rn:join","存入本舱" if compare else "叠合两帧",1274,794,249,60,true,(q.why if compare else q.old)==1)

func demo(b):
	var step=clampi(floori(lesson/EXAMPLE_STEP),0,3)
	var z=fposmod(lesson,EXAMPLE_STEP)/EXAMPLE_STEP
	var text=""
	var pt=Vector2.ZERO
	if b.step==1:
		pt=TAPS[ORDER[step]]
		text=["点圆环开通上方的跨接管。现在有两条路能把热水送回去。","再关左边。看接头右侧的箭头，水从出口压回来了，底下还在滴。","关住右边，水就进不来了。两头之间还留着一段水。","打开回收囊，排出余水。演示结束后会恢复你的方案。"][step]
	elif b.step==0:
		pt=[Vector2(1220,638),Vector2(356,609),Vector2(580,685)][step]
		text=["点这里听水声。","楼上用水会在第一行留下波峰。","第二行记的是水滴声。两个波峰之间隔了两拍。"][step]
	else:
		pt=Vector2(290.+step*490.,620)
		text=(["压力曲线里看不到管壁，不能拿它量深浅。","这张能看到接头两侧。对齐时要找没有凹下去的部分。","这张放得太大，凹陷两侧的管壁都在画面外。"] if b.step==2 else ["听见漏水的时刻，能算成漏水开始的时刻吗？","看看上面两条曲线，比较凹处离原来的管壁有多远。","这是两次外形扫描。能从中读到供暖压力吗？"])[step]
	var wave=absf(sin(PI*z)) if g.cfg.motion else .4
	circle(pt.x,pt.y,25+20*wave,SUN,3)
	dia(pt.x,pt.y+8.-8.*wave,7,PAPER)
	rect(60,781,1171,88,Color("142841"))
	fit("示范  "+str(step+1)+" / "+("4" if b.step==1 else "3")+"    "+text,82,832,1110,22,SUN)

func draw():
	var b=g.s.bag
	var q=b.net
	draw_tex("galleycell25",0,0,W,H,Color("728ebb"))
	rect(0,0,W,H,fade(NIGHT,.925))
	gradient(0,93,W,428,fade(Color("18486c"),.37),fade(NIGHT,0))
	txt(["01   听两次水声","02   让水绕过三号接头","03   找到能比较的旧图","04   填写维修单"][b.step],73,160,36,PAPER,"heading")
	fit(["舱内扫描已完成，点右侧的重放键。","点圆环切换通断。亮线里有水，箭头指向水流方向。模拟时不会影响邻居。","今天的扫描带着旁边的管壁。上月哪张图也能定出原来的外沿？","两张图用同一段管壁对齐。只记下图里能看出来的变化。"][b.step],73,207,1160,21,PALE)
	pill("rn:demo","结束演示" if lesson>=0 else "看操作演示",1298,126,197,49,false)
	if b.step==1:network(q.open)
	else:scans(b)
	ln(70,761,1525,761,LINE)
	fit(b.note if b.note!="" else ["智核负责测量。楼里的管路共用，换哪条路得由你确认。","目标　公共回路保持畅通，接头两端不再进水，排净余水。","上月的扫描存在本舱。楼里的公用记录只能查到管道压力。","本次只存入本舱，不向楼内其他住户开放。"][b.step],75,831,1156,22,AMBER if b.note!="" else LIT)
	if lesson>=0:demo(b)


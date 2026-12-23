extends "res://world/binder.gd"
# A folded report is examined on the physical desk and its observations accumulate
# on three hinged contact leaves. A field is never inferred from an unopened folio.
const CENTER=Vector2(487,442)
const PAGE=Rect2(171,136,636,609)
const RAIL=670.
const OPEN=[2,4,1]
const BASE=[5,0,4]
const DEST=[500.,440.,410.]
var slide=0.
var prior=0
var press_at=Vector2.ZERO
var from=0.
var sweep=0.
var animation=.0
var mark_flash=.0
var transfer=-1
var rollback=.0
var shortnote=""

func reset():
	slide=.0
	sweep=.0
	animation=.0
	mark_flash=.0
	transfer=-1
	rollback=.0
	shortnote=""

func hint(b):
	if b.stage==3:return g.bench.press_case.clue(b)
	return [
		"把三张原件从左侧缺口翻到手边。逐张在成文时刻上点一下，抄入拓片。",
		"只有靠散热速度反推的死亡时间需要估计。翻到法医页，检查蓝灰误差带。",
		"拖动下方透光片，让铜线与页脚的黑三角合拢。也可用左右键。读出编号后点一下，把它拓在对应的薄片上。",
		"每张拓片取一栏，压合后看哪些字能合在一起。"
	][clampi(int(b.stage),0,3)]

func ready(b):
	return b.stage==3 and b.turn and complete(b)

func complete(b):
	for i in [0,1,2,4,6,7,8]:
		if i not in b.tapped: return false
	return true

func update(dt):
	g.bench.press_case.update(g.s.bag,dt)
	var k=1. if g.cfg.motion else 100.
	slide=move_toward(slide,0.,dt*4.9*k)
	animation+=dt if g.cfg.motion else 0.
	mark_flash=move_toward(mark_flash,0.,dt*1.65*k)
	rollback=move_toward(rollback,0.,dt*2.*k)
	sweep=lerpf(sweep,.0,1.-exp(-dt*20.*k))

func step_of(b,n):
	return int(b.labels.get(str(n),BASE[n]))

func pupil(b):
	return 318.+67.*step_of(b,int(b.slot))

func aim(b):
	return 318.+67.*OPEN[int(b.slot)]

func set_step(b,n):
	var dest=clampi(n,0,5)
	if dest==step_of(b,int(b.slot)): return
	b.labels[str(int(b.slot))]=dest
	if dest==OPEN[int(b.slot)]: g.sound.fx("clue",.64,1.14)
	else: g.sound.fx("tick",.46,.87+.034*dest)

func press(id,p):
	if g.s.bag.stage==3:g.bench.press_case.down(id,p);return
	press_at=p
	if id=="glass": from=step_of(g.s.bag,int(g.s.bag.slot))

func move(id,p):
	if g.s.bag.stage==3:g.bench.press_case.move(id,p);return
	var b=g.s.bag
	if id=="glass" and b.stage==2: set_step(b,roundi(from+(p.x-press_at.x)/67.))
	if id.begins_with("leaf:") or id.begins_with("report:"):
		sweep=clampf((p.x-press_at.x)/309.,-.89,.89)

func up(id,dest,p):
	if g.s.bag.stage==3:return g.bench.press_case.up(id,dest,p,g.s.bag)
	var b=g.s.bag
	if id=="glass":
		if p.distance_to(press_at)<6. and b.stage==2:
			if step_of(b,int(b.slot))==OPEN[int(b.slot)]: click("report:"+str(int(b.slot)),p)
			else: set_step(b,roundi((p.x-318.)/67.))
		g.checkpoint()
		return true
	if id.begins_with("leaf:") and p.distance_to(press_at)>17.:
		flip(int(id.get_slice(":",1)))
		return true
	if id.begins_with("report:") and (dest=="jot" or p.x>908.):
		click(id,p)
		return true
	if id=="page_body" and absf(p.x-press_at.x)>79:
		flip(posmod(int(b.slot)+(-1 if p.x>press_at.x else 1),3))
		return true
	return false

func flip(i):
	var b=g.s.bag
	if i==b.slot: return
	prior=int(b.slot)
	b.slot=i
	slide=1. if g.cfg.motion else 0.
	sweep=.0
	b.note=""
	g.sound.fx("paper",.66,1.+i*.04)
	g.reset_focus()
	g.checkpoint()

func file(b,n):
	g.bench.mark(b.tapped,n)
	g.bench.press_case.add(b,n)
	transfer=n
	mark_flash=1.
	g.sound.fx("paper",.27,1.26)
	if b.stage==0 and b.tapped.has(0) and b.tapped.has(1) and b.tapped.has(2): b.stage=1
	if b.stage==1 and 4 in b.tapped: b.stage=2
	if b.stage==2 and complete(b):
		b.stage=3
		g.reset_focus()
	g.checkpoint()

func click(id,_p):
	if g.s.bag.stage==3:g.bench.press_case.click(id,g.s.bag,_p);return
	var b=g.s.bag
	var i=int(id.get_slice(":",1))
	var k=int(b.slot)
	b.note=""
	b.wrong=.0
	if id.begins_with("leaf:"): flip(i)
	elif id.begins_with("report:") and i==k and b.stage!=3:
		var idx=int(b.stage)*3+i
		if idx in b.tapped: b.note="这处已经拓下。用左侧页签翻到下一份。"
		elif b.stage==1 and i!=1:
			g.bench.wrong("这项直接读取记录。哪张纸从物体冷却的快慢倒推出时间？")
		elif b.stage==2 and step_of(b,i)!=OPEN[i]:
			g.bench.wrong("透光片还有重影。让铜刻线落在三角缺口处。")
		else: file(b,idx)
	elif b.stage==2 and id in ["glass_l","glass_r"]:
		set_step(b,step_of(b,k)+(1 if id=="glass_r" else -1))
	elif id=="page_body":
		b.note=["看页脚的毫秒，点下成文时刻。","看的是采样还是推算？核对图里的方法。","移动透光片，读出页脚的暗纹。","对照拓片上抄下来的设备代号。"][int(b.stage)]
	g.checkpoint()

func key(code):
	if g.s.bag.stage==3:return g.bench.press_case.key(code,g.s.bag)
	if code not in [KEY_LEFT,KEY_RIGHT,KEY_Q,KEY_E,KEY_1,KEY_2,KEY_3]: return false
	var b=g.s.bag
	if code in [KEY_1,KEY_2,KEY_3]: flip(code-KEY_1)
	elif b.stage==2 and code in [KEY_LEFT,KEY_RIGHT]: click("glass_l" if code==KEY_LEFT else "glass_r",Vector2.ZERO)
	else: flip(posmod(int(b.slot)+(-1 if code in [KEY_LEFT,KEY_Q] else 1),3))
	return true

func graph(i,x,y,w,h,col):
	for j in range(1,5):
		ln(x,y+j*h*.2,x+w,y+j*h*.2,fade(col,.14))
	if i==0:
		var cx=x+w/2.
		path([Vector2(cx-54,y+h-9),Vector2(x+24,y+h-9),Vector2(x+24,y+10),Vector2(x+w-24,y+10),Vector2(x+w-24,y+h-9),Vector2(cx+54,y+h-9)],col,2.7)
		for j in range(3):
			frame(x+39+j*58.,y+23,47,h-51,col,1.6)
			rect(x+42+j*58.,y+26,41,9,fade(col,.34))
		path([Vector2(cx+18,y+9),Vector2(cx+18,y+41),Vector2(x+w-24,y+41)],col,1.5)
		disc(cx-112,y+36,5.5,col)
		txt("B-114",cx+139,y+76,19,col,"mono")
		for side in [-1,1]:
			g.draw_set_transform(Vector2.ZERO)
			ln(cx+side*5,y+h-15,cx+side*45,y+h-15,col,2.)
			poly([Vector2(cx+side*44,y+h-20),Vector2(cx+side*44,y+h-10),Vector2(cx+side*52,y+h-15)],col)
	elif i==1:
		var pts=PackedVector2Array()
		var pts2=PackedVector2Array()
		for j in range(71):
			var f=j/70.
			var p=Vector2(x+f*w,y+h*(.07+.76*(1.-exp(-3.2*f))))
			var e=Vector2(0,4+18*sin(f*2.8))
			pts.append(p)
			pts2.append(p-e)
		for j in range(70,-1,-1): pts2.append(pts[j]+Vector2(.0,4+18*sin(j*.04)))
		poly(pts2,fade(INK2,.21))
		path(pts,col,2.6)
		var tick=26
		var pos=pts[tick]
		ln(pos.x,y,pos.x,pos.y,col,1.5)
		disc(pos.x,pos.y,5.,col)
		txt("4 ℃",x+w-70,y+35,20,col,"bold")
		txt("68 kg",x+w-162,y+35,18,col,"mono")
	else:
		for z in range(3):
			var pts=PackedVector2Array()
			for j in range(139):
				var f=j/138.
				var a=sin(f*53+z*3)+sin(f*93+z*5)*.82+cos(f*167.)*.63
				var strength=2.6+6*exp(-pow(9.*(f-.23-.28*z),2))
				pts.append(Vector2(x+f*w,y+h*(.17+z*.33)+a*strength))
			path(pts,col,2.1 if z==1 else 1.3)

func stack(b):
	var i=int(b.slot)
	var t=clock()
	for idx in [2,1,0]:
		var focused=i==idx
		var m=hit("leaf:"+str(idx),58,208+idx*161,119,139)
		var p=Vector2(87,219+idx*161)
		var found=(idx+6 in b.tapped) if b.stage>=2 else (idx in b.tapped)
		place(p+Vector2(-12 if m or focused else 0,0),-.048+.028*idx)
		edge(0,6,673,119,10,fade(BACK,.74))
		edge(0,0,666,119,10,ACCENT[idx].lightened(.17) if focused or m else ACCENT[idx],fade(PAPER,.67))
		ln(7,12,7,103,SUN if focused else fade(PAPER,.26),2.)
		center("0"+str(idx+1),8,38,80,20,PAPER,"mono")
		center(["现场","法医","身份锚"][idx],8,74,82,19,PAPER,"bold")
		if found: optic_mark(Vector2(49,97),10,MINT,true)
		elif focused: dia(48,97,5,SUN)
		restore()
	for n in [2,1]:
		place(Vector2(187+n*9,143+n*5),.013+n*.009)
		shim(0,0,634,610,Color("a8a4b0") if n==2 else Color("cec5bc"))
		restore()
	if slide>.02:
		place(Vector2(178+32*(1.-slide),145+42*(1.-slide)),.07*slide)
		shim(0,0,636,586,tint(PULP,.87))
		restore()
	var q=g.bench.REPORTS[i]
	var col=ACCENT[i]
	var x=PAGE.position.x
	var y=PAGE.position.y
	var ox=minf(36.,slide*48.)+sweep*36.
	if absf(ox)>.01: place(Vector2(ox,-absf(ox)*.26),sweep*.017)
	shim(x,y,PAGE.size.x,PAGE.size.y,PULP)
	light_strip(x+2,y+16,632,568)
	ln(x+38,y+86,x+598,y+86,col,1.94)
	txt("B - 114     /    "+q[0],x+41,y+38,17,col,"mono")
	txt(q[1],x+39,y+76,30,TINT,"heading")
	right("11842.10.06",x+290,y+75,306,18,INK2,"mono")
	for m in range(2):
		for k in range(5):
			var a=x+467+23*k+11*(1-m)
			poly([Vector2(a,y+15+m*10),Vector2(a+12,y+15+m*10),Vector2(a+6,y+25+m*10),Vector2(a-6,y+25+m*10)],col)
	txt(q[2],x+39,y+132,24,NIB,"bold")
	right(q[5] if i!=2 else "W-7-0311-442",x+264,y+131,332,18,INK2)
	# Animated top sheet may move a few pixels but all input targets have generous margins.
	restore()
	if absf(ox)>.01: place(Vector2(ox,-absf(ox)*.26),sweep*.017)
	graph(i,x+44,y+150,546,116,col)
	txt(q[3],x+40,y+302,21,INK2,"bold")
	txt(q[4],x+40,y+340,23,TINT,"ui")
	ln(x+39,y+366,x+596,y+366,col,1.4)
	txt("成文",x+40,y+430,23,INK2,"heading")
	txt("13:07:12.000",x+157,y+435,48,TINT,"mono")
	ln(x+40,y+464,x+596,y+464,EMBOSS,1.7)
	if i in b.tapped:
		rect(x+139,y+387,379,58,fade(BRONZE,.22))
		ln(x+147,y+446,x+503,y+444,VERMILION,2.15)
		optic_mark(Vector2(x+553,y+419),15,col,true)
	if i==1 and 4 in b.tapped:
		ln(x+38,y+353,x+405,y+350,VERMILION,1.9)
		fit("缺区间",x+487,y+331,90,21,VERMILION,"bold")
	for j in range(3):
		var pl=x+142.+j*143.
		rect(pl,y+563,32,11,col)
		if j<2: ln(pl,y+568,pl+143,y+568,col,1.6)
	for j in range(6):
		var centerx=318.+67.*j
		var tone=INK2 if j==OPEN[i] else tint(PULP,.69)
		var h=12 if j==OPEN[i] else 6
		poly([Vector2(centerx-7,617),Vector2(centerx+7,617),Vector2(centerx,617+h)],tone)
	if i==1:
		poly([Vector2(730,744),Vector2(793,672),Vector2(809,706),Vector2(790,733)],fade(TINT,.18))
		poly([Vector2(725,746),Vector2(771,686),Vector2(806,703),Vector2(751,742)],SNOW)
		ln(728,743,771,687,FAINT,1.5)
	restore()
	hit("page_body",181,145,624,581)
	if b.stage<=1:
		var yy=510 if b.stage==0 else 234
		var h=84 if b.stage==0 else 264
		var hot=hit("report:"+str(i),201,yy,559,h)
		if hot or g.hint_depth>0 or g.cfg.help:
			corner(201,yy,564,h,VERMILION if hot else fade(INK2,.65),11,2.1)
		optic_mark(Vector2(781,yy+65),10,VERMILION if hot else col,false)
		if i in b.tapped and b.stage==0: txt("已抄成文时刻",x+42,663,20,SEA,"bold")
		else: txt("页边暗纹    /    透光读口",x+42,663,18,INK2)
		ticks(558,650,34,5.,INK2)
	else:
		var v=pupil(b)
		var aligned=is_equal_approx(v,aim(b))
		var done=i+6 in b.tapped
		if b.stage==2:
			var hot=hit("glass",254,628,450,81)
			edge(253,637,458,63,19,Color("1d3756") if not aligned else JADE)
			ticks(275,646,71,5.95,fade(PALE,.43))
			if aligned:
				var read=hit("report:"+str(i),355,657,250,50)
				center("出单   P-7 / 04",347,688,267,23,SUN if read else PAPER,"mono")
			else:
				for d in [-1,1]:
					center("P  / 7   /  04",349+d*(aim(b)-v)*.31,688+d*3,267,24,fade(LIT,.48),"mono")
			edge(v-42,629,84,76,10,fade(LENS,.17),LENS if hot else BRONZE)
			ln(v,630,v,702,SUN,2.6)
			ln(v-38,636,v+37,636,fade(PAPER,.81),1.4)
			poly([Vector2(v,626),Vector2(v-6,637),Vector2(v+6,637)],SUN)
			ringtab("glass_l","‹",220,666,21,step_of(b,i)>0)
			ringtab("glass_r","›",746,666,21,step_of(b,i)<5)
			if aligned:
				var h=hit("report:"+str(i),353,701,249,39)
				center(("已拓印" if done else "拓下出单暗纹"),346,726,262,18,VERMILION if h else SEA,"bold")
		else:
			txt("出单设备    P-7  /  04",x+45,674,24,SEA,"bold")
			seal_brand(721,660,28,"印",VERMILION)

func draw():
	var b=g.s.bag
	var d=g.bench.press_case
	env("decktide",.11)
	g.stage.drizzle(Rect2(72,0,1130,57),37,1.35,.72)
	if b.stage==3:
		d.view.compare(d,b)
		return
	stack(b)
	d.view.gathering(d,b,self)

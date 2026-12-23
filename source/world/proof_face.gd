extends "res://world/binder.gd"
# The axle is shared by the reader and all three contact leaves. Rotations
# apply to the paper and the contact sites, never to the printing direction.
const PUPIL=Vector2(1158.,453.)
const SCALE=.567
const PIN=PUPIL+Vector2(-455.,4.)*SCALE
const POS=[-660.,-485.,-296.]
const ANGLES=[.352,.0,-.352]
const WIDTH=[132.,191.,147.]
const DYE=[Color("6adeff"),Color("ff9085"),Color("ffd17d")]
const TYPE=["现场","法医","身份锚"]
const CY=[234.,492.,750.]
const WHEEL=Vector2(610.,650.)
const CATCH=PUPIL+Vector2(484.,28.)*SCALE

func source_point(n):
	var i=floori(float(n)/3.)
	return PIN+Vector2(POS[n%3],-6.).rotated(ANGLES[i])

func outlet(i):
	return PUPIL+Vector2(.0,(i-1)*94.)

func body(c,k,pressed=.0):
	var pos=c-WHEEL*k
	var span=1254.*k
	draw_tex("sourceloom22",pos.x+7.,pos.y+19.-4.*pressed,span,span,Color(.02,.05,.16,.73))
	draw_tex("sourceloom22",pos.x,pos.y,span,span)
	var r=384.*k
	disc(c.x,c.y,r,Color("0b102c"))
	for i in 13:
		disc(c.x,c.y,r-i*r*.071,fade(Color("37719b"),.059))
	g.draw_arc(c,r-2.,-2.41,-.81,71,fade(LIT,.54),2.4,true)
	g.draw_arc(c,r-6.,.19,1.66,67,fade(LENS,.32),2.3,true)
	g.draw_arc(c,r-11.,.72,3.55,83,fade(DIM,.29),1.2,true)
	for j in 3:
		var a=-2.88+j*TAU/3.
		g.draw_arc(c,r*.902-pressed*4.,a,a+TAU/3.-.038,53,fade(DYE[j],.41+pressed*.22),1.9,true)
		var u=c+Vector2.from_angle(a-.019)*(r*.902-pressed*4.)
		dia(u.x,u.y,4.,DYE[j],j==2)
	var p=c+Vector2(493.,26.)*k
	if pressed>.0:
		# Shadow follows the edge of the sprung pedal as the pawl sinks.
		g.draw_arc(c,501.*k,-.203,.34,24,fade(BACK,.71*pressed),12.*pressed,true)
		g.draw_arc(c,456.*k,-.218,.304,24,fade(SNOW,.92*pressed),3.6,true)
		dia(p.x-pressed*10.,p.y,6.,fade(LIT,pressed))

func leaf(i,p,a,k,mirror,glow=false):
	var src=Rect2(0.,CY[i]-141.,1672.,255.)
	var dst=Rect2(-111.,-141.,1672.,255.)
	var scale=Vector2(-k if mirror else k,k*(.873 if mirror else .898))
	g.draw_set_transform(p+Vector2(2.,10.),a,scale)
	image_part("copyreeds22",src,dst,Color(.02,.04,.12,.69))
	g.draw_set_transform(p,a,scale)
	image_part("copyreeds22",src,dst,Color(1.14,1.106,1.,1.) if glow else Color.WHITE)
	restore()

func mechanical_code(x,y,j,i,col):
	# The cuts describe the pattern of one source, one time string, or one
	# issuing die. Unlike the ink colour, their pitch is the same on all leaves.
	var offsets=[[-41,-6,24,44],[-38,-16,1,37],[-40,-20,-5,18],[-45,-27,14,37],[-43,-19,8,31]]
	var cuts=offsets[i if j==0 else 3 if j==1 else 4]
	for k in cuts:
		var p=x+float(k)
		ln(p-3.,y+3.,p+3.,y-3.,col,2.6 if k==cuts[0] else 1.6)
	ln(x-52.,y,x-48.,y,col,1.)
	ln(x+48.,y,x+52.,y,col,1.)

func label(i,j,d):
	return d.TEXT[i][j]

func gathering(d,b,f):
	var p=Vector2(943.,402.)
	var t=clock()
	var k=.344
	var c=p+Vector2(455.,-4.)*k
	var hot=hit("jot",872.,226.,637.,367.)
	body(c,k)
	for i in [0,2,1]:
		var a=(i-1)*.331
		var copying=(f.transfer>=0 and f.transfer%3==i)
		var z=f.mark_flash if copying and g.cfg.motion else .0
		a+=.017*sin(z*PI)
		leaf(i,p,a,.386,false,hot and i==b.slot)
		place(p,a)
		var col=ACCENT[i]
		var x=183.
		center(TYPE[i],x-38.,2.,76.,20,col,"bold")
		if i==b.slot:
			ln(x-21.,11.,x+21.,11.,col,2.5)
		var time_set=i in b.tapped
		var mark=i+6 in b.tapped
		center(d.TEXT[i][1] if time_set else "·· : ·· : ··",216.,2.,183.,22,NIB if time_set else INK2,"mono")
		center(d.TEXT[i][2] if mark else "··· / ··",394.,2.,120.,20,SEA if mark else INK2,"mono")
		if copying and z>.0:
			ln(207.,13.,209.+281.*(1.-z),13.,fade(VERMILION,z),2.)
		if i==1 and 4 in b.tapped:
			dia(516,0.,7.,VERMILION)
			ln(516.,-3.,516.,1.,PULP,1.3)
		restore()
	peg(p.x,p.y,10.4)
	if g.down.begins_with("report:") and g.mouse.distance_to(f.press_at)>13.:
		g.draw_arc(c,149.+sin(3.*t)*2.,2.09,4.14,55,SUN,2.4,true)
		var i=int(b.slot)
		var msg=["13:07:12.000","体温推算","P-7 / 04"][b.stage]
		tie(g.mouse,p,DYE[i],14.)
		sample(g.mouse-Vector2(0.,37.),msg,i,.96,1.)
	var head=["取时刻","查方法","显暗纹"][b.stage]
	txt("0"+str(b.stage+1)+"   /    "+head,921.,157.,30,PAPER,"heading")
	ln(919.,178.,1289.,178.,fade(PALE,.52),1.3)
	for j in range(4):
		ln(920+j*93,178,966+j*93,178,SUN if j<=b.stage else LINE,3.)
	var prompt=["把三份报告的成文时间留在拓片上。","哪一种方法只能估出范围？","合拢页脚的三角缺口，找出单暗纹。"][b.stage]
	var help=[
		"点按成文时刻，或把它拖到右手边。用左侧彩签换到下一份报告。",
		"即使测温准确，衣物和周围空气也会改变散热速度。翻到相关页，在图上留疑。",
		"拖动透光片，让铜线与黑三角相接。每一张都要亲自拓下显出的字。"
	][b.stage]
	if b.stage==1 and g.bench.Morning.seen(g.s.ev.get("heater",{})):
		help="早晨碰过的瓷翼和金属帽，手印不同时退。哪一页把温度换成了时刻？点图留疑。"
	fit(prompt,919.,658.,578.,26,PAPER,"heading")
	para(help,920.,703.,539.,21,35,PALE,"ui",3)
	bottom("1 – 3    翻页       Q / E   上一页与下一页"+("       ←  →   移动透光片" if b.stage==2 else ""))

func sample(p,msg,i,alpha=1.,k=1.):
	place(p,.0,k)
	var col=DYE[i]
	var polyline=PackedVector2Array([Vector2(-130.,0.),Vector2(-110.,-23.),Vector2(109.,-23.),Vector2(130.,0.),Vector2(110.,23.),Vector2(-109.,23.)])
	poly(polyline,fade(BACK,.89*alpha))
	outline(polyline,fade(col,.88*alpha),1.78)
	dia(-105.,0.,5.,fade(col,alpha))
	center(msg,-102.,8.5,204.,24,fade(PAPER,alpha),"mono" if msg.contains("/") or msg.contains(":") else "bold")
	restore()

func fan(d,z,t,archive_mode=false,issued=[]):
	var play=t>=.97 and not archive_mode
	var p=PIN
	var a0=smoothstep(.0,.76,t)
	var tone=clampf((t-.76)/.24,.0,1.)
	for i in [2,0,1]:
		var ang=ANGLES[i]*smoothstep(.11,.94,t)
		var at=ang-.07*(1.-a0)
		var marked=d.focus_on==i and d.returns>.02 and not archive_mode
		var k=lerpf(.13,.544,a0)
		leaf(i,p,at,k,true,marked)
		if tone<=.001:continue
		place(p,at)
		for j in 3:
			var n=i*3+j
			var cp=source_point(n)
			var x=POS[j]
			var w=WIDTH[j]
			var id="reed:field:"+str(n)
			var enabled=not archive_mode or j in issued
			var hot=hit(id if not archive_mode else "reed:read:"+str(j),cp.x-w*.5,cp.y-36.,w,72.,enabled and (archive_mode or play))
			var selected=j==z.chosen[i]
			var col=ACCENT[i]
			if selected or hot:
				var shape=[Vector2(x-.5*w,-20.),Vector2(x-.5*w+12.,-40.),Vector2(x+.5*w-8.,-40.),Vector2(x+.5*w,21.),Vector2(x+.5*w-11.,30.),Vector2(x-.5*w+2.,29.)]
				poly(shape,fade(col,tone*(.2 if hot else .113)))
				ln(x-.43*w,30.,x+.43*w,30.,fade(col,tone),2.6)
				ln(x-.39*w,34.,x+.25*w,34.,fade(col,tone*.64),1.)
			if j==0:
				fit(TYPE[i]+"   /   0"+str(i+1),x-.5*w,-16.,w,16,fade(col,tone),"bold",0)
			elif j==1:
				center("成文时刻",x-w*.5,-16.,w,16,fade(col,tone),"bold")
			else:
				center("出单暗纹",x-w*.5,-15.,w,16,fade(col,tone),"bold")
			fit(label(i,j,d),x-w*.5+6.,10.,w-12.,25 if j!=1 else 24,fade(col if selected else NIB,tone),"bold" if j==0 else "mono",0)
			mechanical_code(x,19.,j,i,fade(col,tone))
			if j!=0:
				var v=x-.5*w-14.
				ln(v,-28.,v,14.,fade(INK2,.24*tone),1.4)
			if selected:
				dia(x+.5*w-11.,-25.,6.,fade(col,tone))
			elif hot:
				dia(x+.5*w-11.,-25.,6.,fade(col,tone),false)
		restore()
	peg(p.x,p.y,14.)
	if t>=.98:
		var pair=.73+.17*sin(clock()*2.)
		g.draw_arc(p,21.,-2.23,.13,32,fade(SUN,pair),2.,true)

func field(d,z,ratio,review=false):
	var p=PUPIL
	var t=clock()
	var locked=d.tested(z)
	var merge=smoothstep(.0,1.,ratio)
	var has_three=locked!=-2
	var equal=locked>0
	var live=not review and d.spread>=.97
	var dragging=not review and d.held.begins_with("reed:field:") and d.to.distance_to(d.from)>14.
	if live:
		hit("reed:glass",p.x-161.,p.y-156.,322.,312.)
	if dragging:
		g.draw_arc(p,178.,t*.35,t*.35+PI,91,fade(LIT,.71),2.4,true)
	var y_rail=p.y-148.
	var open_text="取 印     %d   /   3"%(3-z.chosen.count(-1))
	var title=open_text if ratio<.62 else "混 栏" if locked<0 else d.WHAT[locked]
	center(title,p.x-141.,y_rail,282.,19,SUN if ratio>.62 else PALE,"bold")
	var w=lerpf(137.,111.,merge)
	for i in 3:
		var j=int(z.chosen[i])
		var pt=outlet(i)
		var col=DYE[i]
		var hot=false
		if live and j>=0 and not z.held:
			hot=hit("reed:clear:"+str(i),pt.x-129.,pt.y-34.,258.,68.)
		var vanish=1.-merge if equal else 1.
		if j<0:
			var focus=d.focus_on==i and d.returns>.0 and not review
			var visible=.54+.45*d.returns if focus else .49
			ln(pt.x-w,pt.y,pt.x-67.,pt.y,fade(col,visible),1.5)
			ln(pt.x+67.,pt.y,pt.x+w,pt.y,fade(col,visible),1.5)
			dia(pt.x-w,pt.y,4.,col)
			dia(pt.x+w,pt.y,4.,col)
			center(TYPE[i],pt.x-70.,pt.y+6.,140.,21,fade(col,.90 if focus else .79),"bold")
			continue
		if d.layer==i*3+j and d.stamp>.0 and not review:continue
		pt=pt.lerp(p,merge if equal else .21*merge)
		var bend=28.*(1.-merge)
		var shade=(.85 if hot else .53)*vanish
		if shade>.01:
			path([pt+Vector2(-w-bend*.3,-4.),pt+Vector2(-w+4.,-28.),pt+Vector2(w-4.,-28.),pt+Vector2(w+bend*.3,-4.)],fade(col,shade*.45),1.25)
			dia(pt.x-w+4.,pt.y,6. if hot else 4.,fade(col,vanish))
			dia(pt.x+w-4.,pt.y,4.,fade(col,vanish))
			center(label(i,j,d),pt.x-114.,pt.y+7.,228.,26,fade(PAPER if hot else col,vanish),"bold" if j==0 else "mono")
			mechanical_code(pt.x,pt.y+21.,j,i,fade(col,vanish))
			if hot:center("移出",pt.x+106.,pt.y+5.,95.,15,SUN,"bold")
	if merge>.001 and has_three:
		if equal:
			var code=locked==2
			var msg="P–7  /  04" if code else "13:07:12.000"
			var tt=merge
			var accent=MINT if code else SUN
			var opt=p+Vector2(.0,-5.)
			for i in 3:
				var start=-PI*.5+i*TAU/3.
				g.draw_arc(opt,120.+(i-1)*5.,start,start+2.*merge,64,fade(DYE[i],tt*.69),2.8,true)
				var q=opt+Vector2.from_angle(start)*(120.+(i-1)*5.)
				dia(q.x,q.y,4.,fade(DYE[i],tt))
			place(opt,.0,1.+.08*sin(PI*tt))
			center(msg,-150.,11.,300.,38 if code else 30,fade(SNOW,tt),"mono")
			for i in 3:mechanical_code(.0,29.+(i-1)*3.,locked,i,fade(DYE[i],tt))
			center("同一出单端" if code else "同一秒值",-114.,70.,228.,19,fade(accent,tt),"bold")
			restore()
			ln(p.x-39.,p.y-54.,p.x+39.,p.y-54.,fade(accent,tt*.7),1.3)
			center("一 路" if code else ".000",p.x-88.,p.y-65.,176.,22,fade(accent,tt),"bold")
	var memo="调取原始记录" if locked==2 else "来源仍待核实" if locked==1 else "各有依据" if locked==0 else "分栏再比"
	if ratio>.92:center(memo,p.x-137.,p.y+160.,274.,18,PALE,"bold")
	elif ratio<.23:center("压 合" if has_three else "三 叶 匣",p.x-127.,p.y+161.,254.,18,SUN if has_three else DIM,"bold")

func thumb(d,b):
	var dragging=d.held=="reed:catch"
	var hot=hit("reed:catch",CATCH.x-47.,CATCH.y-85.,98.,168.,d.spread>=.97)
	var possible=-1 not in b.press22.chosen
	var k=clampf((d.from.x-d.to.x)*.017,.0,1.) if dragging else d.press
	var a=.68+.32*sin(clock()*2.2)
	if hot or possible and not b.press22.held:
		g.draw_arc(PUPIL,293.,-.19,.29,32,fade(SNOW,1. if hot else a),3.4,true)
		g.draw_arc(PUPIL,301.,-.09,.19,28,fade(SUN,.76 if hot else .45),1.4,true)
		arrow(1487.,CATCH.y,SUN,1.26,true)
	var slide=sin(PI*clampf(d.press,.0,1.))
	if dragging or slide>.002:
		var p=CATCH+Vector2(91.*(1.-slide)-k*19.,-23.*(1.-slide)) if not dragging else CATCH+Vector2(-16.*k,clampf(d.to.y-d.from.y,-32.,33.))
		var size=.269
		var q=p-Vector2(78.,688.)*size
		draw_tex("leafpush20",q.x+1.,q.y+12.,1774.*size,887.*size,Color(.02,.03,.08,.61))
		draw_tex("leafpush20",q.x,q.y,1774.*size,887.*size)
	if d.held.begins_with("reed:field:") and d.to.distance_to(d.from)>12.:
		var n=int(d.held.get_slice(":",2))
		var i=floori(n/3.)
		tie(source_point(n),d.to,DYE[i],15.)
		sample(d.to-Vector2(.0,24.),label(i,n%3,d),i)
	elif d.stamp>.0 and d.layer>=0:
		var x=smoothstep(.0,1.,1.-d.stamp)
		var dest=d.origin.lerp(d.destination,x)
		dest.y-=sin(x*PI)*62.
		var i=floori(d.layer/3.)
		sample(dest,label(i,d.layer%3,d),i,1.,.82+.18*x)

func compare(d,b):
	var z=b.press22
	var t=d.spread if g.cfg.motion else 1.
	body(PUPIL,SCALE,d.press)
	fan(d,z,t)
	field(d,z,d.press)
	thumb(d,b)
	fit("04     /     三张拓片",404.,147.,312.,26,PAPER,"heading")
	if not z.seen.is_empty():
		var words=[]
		for i in z.seen:words.append(d.WHAT[i])
		fit("已对过    "+"    ·    ".join(words),404.,187.,527.,19,PALE,"bold")
	gradient(0.,747.,1600.,99.,fade(BACK,.0),fade(BACK,.89))
	fit(d.explain(b),85.,797.,1425.,23,LIT if b.turn else PAPER,"bold")
	bottom("1 – 3    换页       ←  →   选栏       空格   取印       F   压合或松开")
	
func archive(d,e,which):
	env("decktide",.18)
	var proper=d.entry_ok(e)
	var v=e.press22.tests if proper else [2]
	var j=which if which in v else 2
	var z={"chosen":[j,j,j],"held":true}
	body(PUPIL,SCALE,1.)
	fan(d,z,1.,true,v)
	field(d,z,1.,true)
	fit("纸本夹层    /    三张时间页",402.,145.,461.,26,PAPER,"heading")
	fit(d.caption(e),404.,182.,529.,18,LIT,"bold")
	pill("back","返回手册",1312.,56.,198.,52.)
	gradient(0.,747.,1600.,99.,fade(BACK,.0),fade(BACK,.89))
	fit(d.NOTES[j],84.,796.,1412.,23,PAPER,"bold")
	var msg="这份摘录只保留出单端的结论。"
	if proper:
		var first=[]
		for i in e.press22.sheets:first.append(TYPE[i])
		var last=[]
		for i in e.press22.marks:last.append(TYPE[i])
		msg="摘时刻    "+" › ".join(first)+"        查暗纹    "+" › ".join(last)
		if v.size()>1:msg+="        点已合印的栏，回看比较结果。"
	fit(msg,87.,847.,1418.,19,SUN,"bold")

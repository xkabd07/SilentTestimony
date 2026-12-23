extends "res://world/binder.gd"
# The two steel arms share one spring. The first point is the fixed seat,
# the second has lost pre-load. The daylight under the right pad is visible.
const POSTS=[Vector2(225.,186.),Vector2(938.,186.)]
const TONIC=Color("21335a")
const JADE2=Color("14635f")
const WHITE2=Color("ffedda")
const CORNER=Vector2(1014.,806.)
const PIN=Vector2(874.,669.)
const TROUGH=Vector2(1281.,393.)
const STRIPS=[1,2,3,0]
const INKED=[Color("24569e"),Color("af423b"),Color("68458b"),Color("14615b")]
const NIB_R=Vector2(14.,606.)
const NIB_L=Vector2(91.,525.)
const TRACK=[Vector2(399.,879.),Vector2(1208.,879.)]
const TITLES=["以何时为准","如何区分两次修复","同号能证明什么"]
const INDEX_NAMES=["计时","齿科","在册"]
const LEDGES=[Vector2(1210.,287.),Vector2(1210.,476.),Vector2(1210.,651.)]
const BAND=Color("4b7083")
var cuffs
func _init(owner):
	super(owner)
	cuffs=preload("res://world/court_cuff.gd").new(g)

func table():
	draw_tex("leafcourt22",.0,.0,W,H)
	gradient(.0,.0,W,109.,fade(BACK,.83),fade(BACK,.0))
	gradient(.0,754.,W,110.,fade(BACK,.0),fade(BACK,.99))
	gradient(.0,812.,1061.,46.,fade(BACK,.0),fade(BACK,.88))
	rect(.0,864.,W,36.,BACK)
	
func pressure(d,b,live=true):
	var z=b.wing22
	var phases=d.touch
	var loose=1.-smoothstep(.0,1.,phases[1])
	for i in 2:
		var h=POSTS[i]
		var id="wing:grip:"+str(i)
		var hot=hit(id,h.x-58.,h.y-49.,116.,96.,live and z.state==0)
		var active=phases[i]
		var t=smoothstep(.0,1.,active)
		if d.holding==id:t=maxf(.33,t)
		var chip=absf(sin(d.spring*PI*2.0))*d.spring
		var shift=(9.+6.*phases[0]+5.*d.shudder)*loose if i else .0
		var level=h.y+17.-5.*t
		var wobble=chip*5. if g.cfg.motion and i==1 else .0
		# The two paper edges each carry one half of an incised diamond.
		var marker=h.x+(61. if i==0 else -61.)
		var pos=Vector2(marker,level+20.)
		var visible=(not live or z.state>0 or i==0 or shift<1.)
		var col=JADE2 if visible else VERMILION
		if i==1 and shift>1.:
			ln(h.x-14.,level+1.,h.x+18.,level+2.,fade(BACK,.51),5.)
			ln(h.x-17.,level+2.,h.x+14.,level+1.,Color("afdfe4"),2.)
		ln(marker-18.,pos.y,marker+17.+shift,pos.y,fade(BAND,.37),1.1)
		poly([pos+Vector2(-7.,-1.),pos+Vector2(.0,-11.),pos+Vector2(7.,-1.)],col)
		var lower=pos+Vector2(shift+wobble,.0)
		poly([lower+Vector2(-7.,1.),lower+Vector2(.0,11.),lower+Vector2(7.,1.)],col)
		if hot or (live and z.state==0 and b.stage==2 and z.grip!=1):
			var c=SUN if hot else LENS
			g.draw_arc(h,33.+3.*sin(2.53*d.tip),-3.12,-.39,27,fade(BACK,.67),6.2,true)
			g.draw_arc(h,33.+3.*sin(2.53*d.tip),-3.12,-.39,27,c,2.26,true)
			var sign="左压脚" if i==0 else "右压脚"
			fit(sign,h.x-47.,h.y+47.,94.,17,TONIC,"bold",0)
		if not live or t<=.001:continue
		var fig=int(d.who)
		var origin=TRACK[fig]
		var breathing=sin(d.tip*2.26)*.008*t if g.cfg.motion else .0
		var scale=(.310 if i else .391)+.007*(1.-t)
		var angle=(-.075-.11*(1.-t) if i else -.856-.072*(1.-t))+breathing
		var pressure_at=h+Vector2((-64. if i else -261.)*(1.-t),(-242. if i else -193.)*(1.-t)+2.+chip*1.4)
		var src=Rect2(836.*fig,.0,836.,941.)
		var dst=Rect2(src.position-origin,src.size)
		place(pressure_at+Vector2(7.,8.+6.*(1.-t)),angle,scale)
		image_part("bracing22",src,dst,Color(.075,.04,.126,.33))
		place(pressure_at,angle,scale)
		image_part("bracing22",src,dst)
		restore()
	
func twin(brief,n,p,lit=false,a=.0,k=1.):
	var v=brief.SOURCE[n]
	var row=STRIPS[n]
	var src=Rect2(0.,106.+194.0*row,1672.,179.)
	var w=467.
	var h=65.
	var dst=Rect2(-w*.5,-h*.5,w,h)
	place(p+Vector2(2.,14. if lit else 7.),a,k)
	image_part("doublet22",src,dst,Color(.006,.025,.085,.77))
	place(p,a,k)
	image_part("doublet22",src,dst,Color(1.07,1.08,1.12,1.) if lit else Color.WHITE)
	for j in 2:
		var pt=Vector2(-196.+31.8*j,.0 if not j else 2.5)
		var f=g.exhibits.exhibit(v[j])
		var part=f[1]
		var wh=Vector2(28.5,28.5)*part.size/maxf(part.size.x,part.size.y)
		disc(pt.x,pt.y,14.7 if not j else 13.3,TONIC)
		image_part(f[0],part,Rect2(pt-wh*.5,wh))
	fit(v[2],-123.,10.,294.,21,INKED[n] if lit else NIB,"bold",0)
	if lit:
		ln(-113.,16.,147.,16.,fade(INKED[n],.73),1.7)
		dia(168.,6.,4.7,INKED[n])
	restore()

func written(d,b,i,p,xend):
	var n=b.wing22.writers[i]
	if n<0:return
	var role=d.WHO[n]
	var hue=SEA if n==0 else UMBER
	var spot=Vector2(xend,p.y)
	dia(spot.x-51.,spot.y-5.,3.77,hue)
	fit(role,spot.x-39.,spot.y,70.,17,hue,"bold")

func page(brief,b,d,live=true):
	var q=b.wing22
	var loose=1.-smoothstep(.0,1.,d.touch[1])
	var wobble=sin(d.shudder*28.)*d.shudder*4.
	center("望 津    /    核 验 意 见 书",273.,204.,574.,30,NIB,"heading")
	center("港历   11842.10.14     ·     附件库     ·     B–114     /     校样",276.,239.,564.,18,INK2)
	ln(132.,254.,971.,254.,fade(EDGE,.87),1.58)
	ticks(135.,242.,9,4.,fade(EDGE,.78),1.4)
	for i in 3:
		var y=267+109.*i
		var id="clause:"+str(i)
		var hot=hit(id,118.,y,842.,98.,live)
		var selected=(b.stage!=2 and b.slot==i)
		var placed=brief.cited(b,i)
		var caption=brief.SOURCE[brief.RIGHT[i]]
		if hot or selected:
			gradient(105.,y+.0,850.,94.,fade(SEA,.092 if selected else .054),fade(SEA,.0),true)
			ln(122.,y+7.,122.,y+86.,SEA if selected else UMBER,2.5)
			dia(123.,y+16.,6.,SEA if selected else UMBER)
		txt(brief.ITEMS[i],149.,y+36.,25,TONIC,"heading")
		if placed:
			var p=Vector2(373.,y+23.)
			for j in 2:
				var center_p=p+Vector2(-83.+39.*j,.0)
				if d.shift==i:center_p+=Vector2(660.+j*32.,16.)*(1.-smoothstep(.0,1.,d.place_age))
				g.exhibits.stamp({"id":caption[j],"chapter":"001"},center_p,38.)
			fit(caption[2],364.,y+33.,386.,21,JADE2,"bold")
		else:fit(brief.CLAUSES[i],291.,y+32.,525.,20,INK2)
		if i in b.tapped:
			fit("已退回" if b.columns[i]==-1 else "已改",760.,y+30.,83.,18,VERMILION,"heading")
		if b.columns[i]!=-1 and placed:
			written(d,b,i,Vector2(0.,y+32.),902.)
			var text=g.bench.OPINIONS[i][int(b.columns[i])+1]
			if d.quill==i and d.arm>.0:
				var f=smoothstep(.09,.72,1.-d.arm)
				text=text.left(ceili(text.length()*f))
			fit(text,151.,y+77.,751.,24,NIB,"serif")
		elif b.notice==i:
			txt("待复核",151.,y+76.,23,VERMILION,"serif")
			ln(276.,y+71.,617.,y+62.,fade(VERMILION,.77),2.)
		else:
			fit("先按一行，再取右边的实物签。" if not placed else "在两种说法之间，留下有根据的那一句。",151.,y+76.,744.,20,fade(TINT,.66))
		ln(138.,y+95.,963.,y+95.,fade(EDGE,.32))
	txt("现场人员身份",150.,629.,21,INK2)
	ln(309.,632.,607.,632.,EMBOSS)
	txt("待查",339.,625.,23,VERMILION,"serif")
	for i in 2:
		var x=149.+277.*i
		txt(["重建","程序"][i],x,700.,20,INK2)
		ln(x+54.,704.,x+185.,704.,INK2)
		frame(x+202.,674.,49.,39.,VERMILION,1.47)
		center("退回",x+202.,700.,49.,16,VERMILION,"bold")
	var signature_id="impress"
	var lit=hit(signature_id,PIN.x-82.,PIN.y-75.,164.,150.,live and b.stage==2 and q.state==0)
	var off=Vector2(14.*loose+wobble,5.*loose)
	if q.state==0:
		for j in 2:
			var c=PIN+(off if not j else Vector2.ZERO)
			var ink=VERMILION if j==0 and off.length()>1. else JADE2 if j==0 or lit else UMBER
			for i in 3:
				var a=i*TAU/3.+.164
				g.draw_arc(c,61.-j*5.,a+.13,a+1.94,34,fade(ink,.88 if j else .67),2.,true)
				var v=c+Vector2.from_angle(a)*(61.-j*5.)
				dia(v.x,v.y,4.,ink,i!=1)
		center("压 口",PIN.x-73.,PIN.y+6.,146.,21,UMBER if not lit else JADE2,"bold")
	elif d.asserted>.1:
		brand(PIN,1.,false,d.asserted)
	if b.stage==2 and q.state==1:
		lit=hit("wing:lift",907.,697.,115.,106.,live)
		var c=Vector2(977.,767.)
		var t=8.+(6.*sin(d.tip*4.)) if g.cfg.motion else 8.
		for i in 3:
			var p=c-Vector2(1.,1.)*(i*9.+t)
			path([p+Vector2(17.,0.),p,p+Vector2(0.,17.)],SEA if lit else INK2,2.5)
		txt("揭角",856.,767.,21,SEA,"bold")
	if q.state==0 and live:
		fit("校样另纸起草      /      不在原件上落笔。试压仅核两联一并受力。",149.,765.,683.,18,INK2)
	if d.paper>.001:flap(d.paper)
	if live and q.state==2:
		var hot_corner=hit("wing:fold",779.,592.,213.,198.)
		if hot_corner:
			var edge=CORNER-Vector2(20.,20.)
			path([edge-Vector2(43.,0.),edge,edge-Vector2(0.,43.)],SEA,2.)
	pressure(d,b,live)

func brand(at,f,back_side,a=1.):
	var tint1=Color("497577") if back_side else Color("965645")
	var tint2=fade(tint1,a)
	var line=fade(Color("fffef7"),a)
	place(at+Vector2(1.,3.),.0,f)
	for col in [line,tint2]:
		circle(0.,.0,62.,col,2.4)
		for i in 3:
			var v=PI*(i*2.-.5)/3.
			if back_side:v=-.5*PI-v  # reflection about the diagonal x + y = constant
			g.draw_arc(Vector2.ZERO,52.,v-.86,v+.86,35,col,2.55,true)
			for n in (i+1):
				var q=Vector2.from_angle(v+float(n-i*.5)*.126*(-1. if back_side else 1.))
				path([q*46.,q*55.],col,2.13)
			var r=Vector2.from_angle(v)*29.
			var spine=PackedVector2Array()
			for j in 26:
				var t=j/25.
				spine.append(r+Vector2.from_angle(v+(2.73-t*2.89)*(-1. if back_side else 1.))*lerpf(21.,11.,t))
			path(spine,col,2.71)
		place(at+Vector2(-.8,-.7),.0,f)
	disc(.0,.0,6.2,tint2)
	restore()

func flap(lift):
	var t=smoothstep(.0,1.,clampf(lift,.0,1.))
	var d=389.*t
	if d<1.:return
	var a=CORNER-Vector2(d,.0)
	var b=CORNER-Vector2(.0,d)
	var at=CORNER-Vector2(d,d)
	# Cut ray is perpendicular to the direction in which the corner is pulled.
	# Reflecting (x,y) across x+y = x_corner+y_corner - d preserves arc length.
	var center_upper=at+Vector2(CORNER.y-PIN.y,CORNER.x-PIN.x)
	poly([a,b,CORNER-Vector2(0.,minf(17.,d*.25)),CORNER-Vector2(minf(17.,d*.25),0.)],Color("dbebdd"))
	var face=smoothstep(.75,.94,t)
	if face>.0:
		brand(PIN,.995,false,face)
		fit("下联",936.,779.,62.,18,fade(SEA,face),"bold")
	var v=Vector2(6.+16.*sin(t*PI),11.+8.*sin(t*PI))
	poly([a,b,at+v],fade(BACK,.49))
	poly([a,b,at],Color("f5e5cf"))
	var s=minf(1.,d/42.)
	poly([a,b,b-Vector2(26.,0.)*s,a-Vector2(.0,26.)*s],fade(BACK,.095))
	poly([a,b,b-Vector2(11.,0.)*s,a-Vector2(.0,11.)*s],fade(BACK,.071))
	ln(a.x,a.y,b.x,b.y,Color("fff8df"),3.)
	ln(at.x,at.y,a.x,a.y,EMBOSS,1.3)
	ln(at.x,at.y,b.x,b.y,EMBOSS,1.3)
	if face>.001:
		brand(center_upper,.996,true,face)
		fit("上联背面",at.x+17.,at.y+38.,125.,18,fade(SEA,face),"bold")
		var delta=PIN-center_upper
		for i in 4:
			var p=center_upper+delta*(.414+i*.056)
			disc(p.x,p.y,2.64,fade(SEA,face))

func exchange(b,d,live=true):
	var z=b.wing22
	var enabled=live and z.state==0
	var hot=hit("wing:pass",1066.,114.,438.,68.,enabled)
	var p=Vector2(1111.,144.)
	for i in 2:
		var loc=p+Vector2(i*106.,0.)
		var key=1-z.support if i else z.support
		disc(loc.x,loc.y,24.,INK)
		circle(loc.x,loc.y,23.,MINT if key==0 else SUN,1.8 if hot else 1.24)
		center("白" if key==0 else "纪",loc.x-24.,loc.y+7.,48.,21,MINT if key==0 else SUN,"heading")
	if enabled:
		arrow(p.x+52.,p.y-5.,SUN if hot else PALE,.92)
		arrow(p.x+52.,p.y+5.,SUN if hot else PALE,.92,true)
	else:
		ln(p.x+28.,p.y,p.x+77.,p.y,DIM)
	fit(("换  手    C" if enabled else "已 压 纹"),1291.,150.,194.,20,SUN if hot else PAPER,"bold")
	fit(d.signers(b),1074.,207.,430.,22,LIT,"bold")
	if hot:ln(1292.,165.,1406.,165.,SUN,1.77)

func hand(writer,p,rotate,up,zoom=.0,time=.0):
	var art="jisign22" if writer else "baicanon20"
	var apex=NIB_R if writer else NIB_L
	var size=g.tex(art).get_size()
	var k=(.368 if writer else .515) if zoom<=.01 else zoom
	k+=.026*up
	var a=rotate+up*.064
	var pos=p+Vector2(3.,7.)*up
	place(pos+Vector2(8.+19.*up,11.+13.*up),a,k)
	cuffs.extend(writer,apex,.37-.115*up)
	draw_tex(art,-apex.x,-apex.y,size.x,size.y,Color(.014,.026,.09,.37-.115*up))
	place(pos,a,k)
	cuffs.extend(writer,apex)
	draw_tex(art,-apex.x,-apex.y,size.x,size.y)
	if writer:
		if not g.stage.chronometer:g.stage.chronometer=preload("res://world/chronometer.gd").new(g)
		g.stage.chronometer.pen_pose(pos,a,k,apex,time)
	restore()

func transfer_hand(brief,d,b):
	if d.arm<=.001 or d.quill<0 or b.wing22.writers[d.quill]<0 or b.columns[d.quill]<0:return
	var i=d.quill
	var writer=int(b.wing22.writers[i])
	var delta=1.-d.arm
	var u=smoothstep(.09,.72,delta)
	var pull=smoothstep(.75,1.,delta)
	var up=1.-smoothstep(.0,.09,delta)+pull
	var x=measure(g.bench.OPINIONS[i][int(b.columns[i])+1],24,"serif")
	var p=Vector2(151.+u*minf(751.,x),344.+i*109.)
	p+=Vector2(885.,518.)*up
	p+=Vector2(-4.*sin(u*73.),4.*cos(u*88.))
	var a=.67-.156*u if writer else .268-.134*u
	hand(writer,p,a,up,0.,delta)

func deck(brief,b,d):
	var hover=-1
	fit("取一枚双联签",1073.,271.,418.,26,PAPER,"heading")
	fit(brief.ITEMS[b.slot]+"    /    "+brief.CLAUSES[b.slot],1076.,311.,449.,19,SUN)
	for k in 4:
		var n=[3,0,1,2][k]
		var p=Vector2(1282.,383.+85.*k)
		var id="cite:"+str(n)
		var lit=hit(id,p.x-226.,p.y-34.,454.,68.)
		if lit:hover=n
		if brief.lifted and g.down==id and g.mouse.distance_to(brief.start)>6.:continue
		var f=-.016 if k%2==0 else .016
		twin(brief,n,p-Vector2(8.,6.)*(1. if lit else .0),lit,f if g.cfg.motion else .0)
		if n in b.labels.values():optic_mark(p+Vector2(207.,.0),12.,MINT,true)
	if hover>=0:para(brief.SOURCE[hover][3],1071.,714.,431.,20,32,PALE,"ui",3)
	else:para("托住一枚双联签，交给左页的对应行。轻点也能留下引证。",1071.,714.,423.,20,32,PALE,"ui",3)
	if brief.lifted and g.down.begins_with("cite:") and g.mouse.distance_to(brief.start)>6.:
		twin(brief,brief.item,g.mouse-Vector2(.0,43.),true,-.075,1.06)
	bottom("先点一行，再取右边的双联签。要核原件可翻证物手册。")

func choices(brief,b,d):
	var i=int(b.slot)
	var n=brief.RIGHT[i]
	fit(TITLES[i],1072.,272.,426.,27,PAPER,"heading")
	twin(brief,n,Vector2(1284.,329.),true,.0,.965)
	para(brief.SOURCE[n][3],1078.,402.,435.,21,31,SUN,"ui",2)
	var who=int(1-b.wing22.support)
	for j in 2:
		var y=509.+110.*j
		var id="rule:"+str(i*2+j)
		var hot=hit(id,1066.,y-39.,449.,93.)
		var chosen=b.columns[i]==j and b.columns[i]!=-1
		var col=SUN if hot else LIT if chosen else PAPER
		var pt=Vector2(1086.,y+1.)
		if g.down==id and g.mouse.distance_to(d.start)>13.:
			pt=pt.lerp(g.mouse,.62)
			tie(pt,g.mouse,MINT,7.)
		# The two alternative lines are projected on the archive apron. Bring
		# the intended one to the sheet; the other stays off the original.
		dia(pt.x,pt.y,7.,col,hot or chosen)
		para(g.bench.OPINIONS[i][j+1],1114.,y+1.,381.,22,32,col,"serif",2)
		ln(1113.,y+46.,1500.,y+44.,fade(col,.68 if hot else .202),1.59)
	var again=hit("cite_again",1068.,710.,182.,59.)
	fit("取下双联签",1077.,747.,165.,20,SUN if again else DIM,"bold")
	var recall=hit("wing:recall:"+str(i),1280.,710.,225.,59.)
	fit("翻查"+["成文底页","齿科附件","两处公示"][i],1287.,747.,205.,20,SUN if recall else LIT,"bold")
	if again:ln(1077.,756.,1199.,756.,SUN,1.7)
	if recall:ln(1287.,756.,1411.,756.,SUN,1.7)
	if d.holding.begins_with("rule:") and d.end.distance_to(d.start)>9.:
		hand(who,d.end,.14,0.,.256 if who==1 else .353,.0)
	bottom(d.WHO[who]+"执笔。把能负责的那句话写上去。轻点或拖到纸上，写错可再改。")

func cone(p,r,a=.0,shadow=1.):
	place(p+Vector2(4.,9.)*shadow,a)
	draw_tex("cordseal",-r,-r*1.091,2.*r,2.*r,Color(.015,.02,.095,.74))
	place(p,a)
	draw_tex("cordseal",-r,-r*1.091,2.*r,2.*r)
	restore()
	
func margin(b,d,live=true):
	var q=b.wing22
	var placed=live and q.state==0
	var picked=hit("stamp",1167.,278.,225.,236.,placed)
	var dragging=placed and g.down=="stamp" and g.bench.brief.lifted
	var t=d.asserted
	var target=PIN if t<1. else TROUGH
	var drop=smoothstep(.0,.14,t)
	var carry=smoothstep(.36,.98,t)
	var arc=sin(carry*PI)
	var twist=sin(drop*PI*.58)-carry*sin(PI*.58)
	var p=target.lerp(TROUGH,carry)+Vector2(.0,-72.*arc)
	var r=lerpf(81.,121.,carry)+arc*17.
	if dragging:p=g.mouse-Vector2(.0,22.);r=94.
	elif b.pressed:p+=Vector2(-18.,-12.);r=130.
	disc(TROUGH.x,TROUGH.y,105.,Color("0b1535"))
	circle(TROUGH.x,TROUGH.y,106.,fade(BRONZE,.47),1.64)
	for u in [-1,1]:dia(TROUGH.x+u*108.,TROUGH.y,5.,BRONZE)
	if picked or b.pressed:g.draw_arc(TROUGH,124.,.12,2.73,47,SUN,2.2,true)
	if not dragging:cone(p,r,.32*twist,1.+.51*arc)
	if q.state==2:
		fit("下联留痕    /    三处相合",1073.,569.,418.,25,MINT,"heading")
		para("上联背面凸起，下联压出同样的三组短线。压纹只表明两联一并受压。谁来署名，仍要两人决定。",1078.,625.,409.,20,33,PALE,"ui",4)
		if live:
			var peek=hit("wing:peek",1066.,735.,232.,60.)
			var hot=hit("wing:again",1316.,735.,195.,60.)
			fit("再看下联   F" if d.reread_flat else "放平重读   F",1076.,774.,214.,21,SUN if peek else LIT,"bold")
			fit("重新试压",1336.,774.,175.,20,SUN if hot else DIM,"bold")
			if peek:ln(1078.,784.,1205.,784.,SUN,1.5)
			if hot:ln(1336.,784.,1415.,784.,SUN,1.5)
			bottom("有异议可点原行重写。若三行都能承担，送交复核，再决定如何署名。")
		return
	if q.state==1:
		fit("上联已有压纹",1073.,569.,418.,25,SUN,"heading")
		para("下面那张也压到了吗？从右下角揭开上联，借窗光看压出的三道痕。",1076.,625.,411.,21,35,PALE)
		bottom("沿蓝色边缘向左上翻起页角。也可轻点，或按 F。")
		return
	var good=q.grip==1
	var title="两联已经贴齐" if good else "左边稳，右边翘" if q.grip==0 else "铁夹有点松"
	fit(title,1074.,566.,419.,26,MINT if good else SUN,"heading")
	var message="页边各有两枚半菱。试一试上沿的两只瓷脚，找出藏不住浅蓝纸边的那只，按住它。"
	if q.grip==0:message="左边两半对得上，右边却更偏了。松动的那只需要有人按着。"
	if good:message="两处都合成整菱。移螺印到页脚的压口。试压只查两联，签名处先空着。"
	if b.pressed:message="螺印在手。轻点纸页右下的压口。"
	para(message,1076.,620.,415.,21,35,PALE,"ui",4)
	fit("尚未署名    /    可更正",1078.,775.,416.,18,DIM,"bold")
	if dragging:cone(p,r,-.11,1.38)
	bottom("←  →   按住一端         C   换手         F   取印与试压          也可直接拖动螺印")

func draw(brief,b,d):
	table()
	page(brief,b,d)
	exchange(b,d)
	match int(b.stage):
		0:deck(brief,b,d)
		1:choices(brief,b,d)
		2:margin(b,d)
	transfer_hand(brief,d,b)

func receipt(brief,d,e):
	if not d.valid_entry(e):return
	var r=e.draft22
	var q={"support":r.support,"writers":r.writers,"grip":1,"state":2}
	var b={"stage":2,"turn":true,"pressed":false,"wing22":q,"tapped":r.returned,"labels":{"0":1,"1":3,"2":0},"columns":[1,0,1],"notice":-1}
	var old=[d.paper,d.arm,d.shift,d.asserted,d.touch]
	d.paper=1. if d.selected_report<0 else .0
	d.arm=.0
	d.shift=-1
	d.asserted=1.
	d.touch=[.0,1.]
	table()
	page(brief,b,d,false)
	d.paper=old[0]
	d.arm=old[1]
	d.shift=old[2]
	d.asserted=old[3]
	d.touch=old[4]
	pill("back","返回手册",1310.,58.,195.,53.)
	fit("复核校样    /    附件库",1069.,204.,444.,27,PAPER,"heading")
	fit("校样不代替正式署名。",1071.,255.,450.,20,PALE)
	for i in 3:
		var y=348.+98.*i
		var id="wing:read:"+str(i)
		var selected=hit(id,1052.,y-44.,466.,84.) or d.selected_report==i
		var n=brief.RIGHT[i]
		twin(brief,n,Vector2(1280.,y-9.),selected,.0,.95)
		var w=r.writers[i]
		var record=d.WHO[w]+"执笔" if w>=0 else "执笔者未记录"
		fit(brief.ITEMS[i]+"    /    "+record+("    ·    曾退回" if i in r.returned else ""),1081.,y+39.,434.,17,LIT if selected else DIM,"bold")
	var note=brief.SOURCE[brief.RIGHT[d.selected_report]][3] if d.selected_report>=0 else d.WHO[r.support]+"按住铁夹右端。两联都留下压痕。"
	para(note,1072.,654.,414.,21,34,SUN,"ui",3)
	var hot=hit("wing:read:-1",1069.,736.,355.,55.)
	fit("下联压纹" if d.selected_report<0 else "再看下联",1072.,771.,424.,21,SUN if hot else PALE,"bold")
	fit("点一枚双联签放下页角，复查当时的证据边界。",95.,846.,1160.,21,SUN,"bold")

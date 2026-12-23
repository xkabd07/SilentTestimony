extends "res://world/binder.gd"
# Pocket experiments are explanatory models. All state belongs to the
# guide, never the case or save. Quantities in planes() use centimetre
# depth from a pinhole; the target and reticle are parallel to the film.
const LENS_RING=preload("res://world/teaching_lens.gd")
const MID=Vector2(528.,424.)
const BLUE=Color("162347")
const BLACK=Color("070e22")
const PLUM=Color("482e37")
const MAP={
	"住舱扫描":0,"同径对照":0,
	"同面留尺":1,"证物保全":1,
	"掠光":2,"磨损和夹带物":2,
	"交叉偏光":3,
	"身份锚":4,"登记号":4,"法定核验":4,
	"独立来源":5,"成文时间":5,
	"观测间隔":6,"定向留影":7,"第二磨牙":8,"恒牙编号":8}
const PLATES=[
	["对照","两帧能直接比较吗？","向右滑动扫描范围。要对比凹陷的深度，找一段两帧都拍到的完好管壁。","光看局部，管子的弧度也会被当作凹陷。留了原始扫描，往后才能复核。","仅看局部","展开全段","slip22"],
	["留尺","把参照物放在哪里？","前后推移两颗白菱。它们的实际距离始终是 20 毫米。","镜头正对样片。换算时用两点之间的像距相除，才看得出前后错位的影响。","靠近镜头","贴上样片","slide22"],
	["掠光","阴影往哪边走？","把光源从一侧拨到另一侧。比较两枚圆印的暗边。","表面的亮暗还受材质影响。这枚陶片在相同釉面上做了一凹一凸，便于比较。","从左照","从右照","tilt22"],
	["偏振","反光下面藏着什么？","按住两侧任一感应区，转动偏振环，让顶灯倒影从釉面退开。","这是偏振反射的示意。纸、磨砂和金属表面会有不同的余光。不能用亮度鉴定材料。","回到平行","交叉至直角","iris22"],
	["登记","同号能认定实物吗？","推开两张同号查询片，查看各自留下的验读凭据。","这是寄物处的类比。身份锚还要核对合法接触和交接过程。登记号不能反推出器件的物理状态。","叠合号码","分看底联","slip22"],
	["来源","三联回条，几次观察？","下拉装订夹，追到三张回条各自引用的原始记录。","两处独立观测才有机会相互检查。共同引用同一张底片的两份抄件，不能互相作证。","收回引线","拉出底联","packet22"],
	["间隔","哪一刻发生了变化？","横拖时间标记，试试不同的变化时间。看看左、右两次扫描的读数会不会变。","中间没有观测。能直接作证的只有两个端点。图上的阶梯是你提出的假设。","早一点","晚一点","tick"],
	["取景","弧线的哪一端？","釉片上有一道弧形缺口。转动铜扣，让开口框住缺口边的金屑。","取景方向是复查线索。单张照片没有给出痕迹的形成时间，也没有记录受力方向。","退一格","进一格","iris22"],
	["牙位","谁的左，谁的右？","面对一副上颌教具，从正中往里数。注意两边编号的第一位。","这里采用两位数恒牙编号。位置相同，只说明两张记录能按牙位对读。检查修复年月，还要找带日期的记录。","向门牙移","向后牙移","tick"]]
var samples
var lens
var k=0
var value=.0
var goal=.0
var dragging=false
var moved=false
var grab=.0
var started=Vector2.ZERO
var next_sound=.0
var origin_readout=""
var hint=""
var caption=""
var warm=false

func open(which):
	if not lens:lens=LENS_RING.new(g)
	g.shell.open("fieldlab")
	choose(which)
func choose(which):
	if not samples:samples=preload("res://world/field_samples.gd").new(g)
	samples.side=-1
	k=posmod(which,PLATES.size())
	value=.0
	goal=.0
	next_sound=.0
	warm=false
	dragging=false
	moved=false
	g.reset_focus()
func step(dt):
	if not g.cfg.motion or g.down=="lab:surface":value=goal
	else:value=move_toward(value,goal,dt*(3.78 if k!=3 else 2.7))
	next_sound=maxf(.0,next_sound-dt)
func push(dir):
	var u=clampf(goal+dir/[4.,12.,7.][k-6],.0,1.) if k>=6 else (1. if dir>0 else .0)
	if is_equal_approx(u,goal):return
	goal=u
	if not g.cfg.motion:value=goal
	tone(1. if dir>0 else .91)
func tone(rate):
	if next_sound<=.0:
		next_sound=.15
		g.sound.fx(PLATES[k][6],.66,rate)
func wheel(direction):
	if k>=6:push(-direction)
	else:
		goal=clampf(goal-.10*direction,.0,1.)
		tone(.97)
func key(code):
	if code in [KEY_LEFT,KEY_RIGHT]:
		push(1 if code==KEY_RIGHT else -1)
		return true
	if code in [KEY_PAGEUP,KEY_PAGEDOWN]:
		choose(k+(1 if code==KEY_PAGEDOWN else -1))
		return true
	return false
func cancel():
	dragging=false
	moved=false
func begin(id,p):
	cancel()
	if id!="lab:surface":return
	dragging=true
	started=p
	grab=value
	goal=value
func move(id,p):
	if not dragging or id!="lab:surface":return
	var v=p-started
	if v.length()<5. and not moved:return
	moved=true
	var u=grab
	match k:
		0:u+=v.x/372.
		1:u+=v.y/144.
		2:u+=v.x/646.
		3:
			var origin=started-MID
			if origin.length()<72.:u+=v.x/300.
			else:
				var delta=origin.angle_to(p-MID)
				u+=delta/LENS_RING.ARC if grab>.04 and grab<.96 else absf(delta/LENS_RING.ARC)*(1. if grab<.5 else -1.)
		4:u+=v.x/219.*(-1. if started.x<544. and grab>.25 else 1.)
		5:u+=v.y/201.
		6:u+=v.x/128.
		7:
			if p.distance_to(samples.CIRCLE)<62.:return
			u=samples.turn(p)
		8:
			var n=samples.trace(p)
			if n==-1:return
			u=n/7.
	var prev=floori(goal*4.)
	goal=clampf(u,.0,1.)
	if k==6:goal=roundf(goal*4.)/4.
	if k==7:goal=roundf(goal*12.)/12.
	if prev!=floori(goal*4.):tone(.88+.14*goal)
	value=goal
func release(id,p):
	if id!="lab:surface":return false
	move(id,p)
	var occupied=moved
	cancel()
	return occupied
func click(id,where):
	match id.get_slice(":",1):
		"prev":choose(k-1)
		"next":choose(k+1)
		"left":push(-1)
		"right":push(1)
		"surface":
			if k>=6:
				if g.keyboard:push(1 if goal<1. else -1)
				elif k==7:
					if where.distance_to(samples.CIRCLE)>28.:
						goal=roundf(samples.turn(where)*12.)/12.
						tone(.94)
				elif k==8:
					var n=samples.trace(where)
					if n>=0:
						goal=n/7.
						tone(.89+n*.027)
				else:push(1 if where.x>524. else -1)
			else:push(1 if goal<.5 else -1)
		"reset":choose(k)
func blurb(text_,x,y,w,c=PULP,size=19):
	center(text_,x-w*.5,y,w,size,c,"bold")
func baseline(l,r,y,c,amount=12.):
	ln(l,y,r,y,c,1.8)
	for a in [l,r]:
		ln(a,y-amount,a,y+amount,c,2.)
func stand(pt,w):
	place(pt,.0)
	edge(5.,9.,w,42.,9.,fade(BLACK,.68))
	edge(.0,.0,w,42.,9.,INK2,BRONZE)
	edge(5.,5.,w-10.,23.,7.,Color("b9c1d6"))
	ln(14.,7.,w-8.,7.,PULP,3.4)
	ln(9.,34.,w-9.,34.,Color("0b132f"),2.2)
	restore()
func scan_frame():
	var reach=63.+292.*value
	var x0=530.
	var yes=value>.83
	txt("三号接头   /   扫描覆盖范围",124.,187.,22,MINT,"bold")
	for i in 2:
		var y=278.+i*181.
		var c=SUN if i==0 else MINT
		txt(["上月","本次"][i],110.,y+24.,20,c,"bold")
		rect(x0-reach,y-32.,reach*2.,136.,fade(c,.09))
		for j in range(-85,85):
			var t=4.*j
			var d=52. if i==0 else 71.
			var a=d*exp(-pow(t/73.,2.))
			var b=d*exp(-pow((t+4.)/73.,2.))
			ln(x0+t,y+a,x0+t+4.,y+b,c if absf(t)<reach else fade(c,.23),3.)
		for dir in [-1.,1.]:
			var x=x0+dir*reach
			ln(x,y-32.,x,y+104.,c,2.5)
			circle(x0+dir*306.,y,12.,c if yes else DIM,2.)
		if yes:
			ln(x0-306.,y,x0+306.,y,fade(c,.55),1.3)
			txt("1.5 mm" if i==0 else "2.0 mm",644.,y+71.,24,c,"bold")
	origin_readout="有共同参照" if yes else "只看到凹陷"
	caption="两侧完好的管壁都在。深度相差约半毫米。" if yes else "端点处的圆环在扫描范围以外。试着把完好的管壁也扫进来。"
	warm=yes
	hint="向右拖动展开扫描，看看两边的小圆环何时亮起。"
const GRAPHITE=Color("41303c")
func twin_marker(first,scale_):
	# Matching the actual reference on the seal plate. Follow its contour
	# rather than lifting a rectangle of the blue door along with it.
	var t=g.tex("witness22")
	if not t:return
	var vertices=PackedVector2Array()
	var uv=PackedVector2Array()
	for a in [[410,658],[438,632],[475,632],[499,651],[511,658],[525,661],[538,658],[550,652],[574,632],[609,632],[639,658],[639,685],[609,712],[575,712],[551,693],[538,686],[525,683],[511,686],[498,693],[474,712],[438,712],[410,685]]:
		var pt=Vector2(a[0],a[1])
		vertices.append(first+(pt-Vector2(456.,672.))*scale_)
		uv.append(pt/t.get_size())
	var shade=vertices.duplicate()
	for n in range(shade.size()):shade[n]+=Vector2(4.,7.)
	poly(shade,fade(BLACK,.68))
	g.draw_polygon(vertices,PackedColorArray([Color.WHITE]),uv,t)

func planes():
	var depth=22.5+7.5*value
	var factor=30./depth
	var ratio=144.*factor
	# Side elevation of two square-on parallel strips. Both images
	# are sampled by the same pinhole at the same focal length.
	edge(92.,166.,262.,472.,19.,Color("152752"),Color("537990"))
	blurb("侧面",223.,206.,120.,MINT)
	var cy=277.
	var point=Vector2(223.,cy)
	var pos=point.y+9.*depth
	var plane=cy+270.
	edge(175.,227.,94.,44.,8.,PULP)
	edge(200.,256.,46.,22.,5.,BRONZE)
	disc(223.,277.,7.,BACK)
	poly([point,Vector2(123.,plane),Vector2(323.,plane)],fade(MINT,.09))
	for sign_ in [-1.,1.]:
		var pt=Vector2(223.+sign_*100.,plane)
		g.draw_line(point,pt,fade(MINT,.68),1.6,true)
		g.draw_line(point,Vector2(223.+sign_*33.33*factor,plane),fade(SUN,.7),1.5,true)
	stand(Vector2(123.,plane),200.)
	edge(182.,pos-9.,82.,11.,2.,BRONZE,INK2)
	for u in [-1.,1.]:dia(223.+u*33.333,pos,3.7,SNOW)
	blurb("%.1f cm"%depth,223.,373.,169.,SUN,23)
	blurb("样片距镜头 30 cm",223.,617.,252.,PALE,18)
	blurb("正对镜头的影像",687.,207.,565.,PAPER,21)
	var y=303.
	baseline(470.,902.,y-20.,MINT)
	blurb("样片   /   实长 60 mm",686.,y-49.,435.,MINT,20)
	shim(470.,y,432.,102.,Color("fff0cf"))
	for i in range(38):
		ln(503.+i*9.,y+75.,515.+i*9.,y+59.,fade(INK2,.18),1.)
	ticks(506.,y+15.,31,12.,INK2,11.)
	for j in [470.,902.]:
		g.draw_dashed_line(Vector2(j,y+103.),Vector2(j,534.),fade(PALE,.37),1.6,8.)
	var q=490.
	var xl=686.-ratio*.5
	twin_marker(Vector2(xl,q),ratio/136.)
	var xr=xl+ratio
	for j in [xl,xr]:
		ln(j,q+22.,j,564.,SUN,1.5)
		circle(j,q,26.*ratio/136.,SUN,1.6)
	baseline(xl,xr,563.,SUN)
	blurb("双菱中心距    20 mm",.5*(xl+xr),611.,327.,SUN,20)
	var mm=60./factor
	warm=absf(value-1.)<.001
	origin_readout="%.1f mm"%mm
	caption="陶标贴在样片上。两处缩放比例相同，换算结果回到 60 毫米。" if warm else "陶标比样片近 %.1f 厘米。照片里白菱离得更远，推算的样片长度偏小。"%(30.-depth)
	hint="上下拖动双菱，也可点一下放平。观察换算长度的变化。"

func die(p,lit,raised):
	# Profile h of a smooth vitreous impression, lit from a controllable
	# raking angle. Each span is quantised to the same cel steps as its mount.
	place(p)
	disc(.0,.0,119.,Color("241e39"))
	disc(.0,.0,116.,Color("b57958"))
	disc(.0,.0,112.,Color("f6ca91"))
	disc(.0,.0,106.,Color("62628a"))
	var s=1. if raised else -1.
	var c=Color("6886ab")
	disc(.0,.0,101.,c)
	for j in range(38):
		var rot=(j+.5)*TAU/38.
		var a=Vector2.from_angle(rot-.088)
		var b=Vector2.from_angle(rot+.088)
		var gain=s*lit*cos(rot)
		var shade=Color("34507e") if gain<-.44 else Color("526c9a") if gain<-.14 else c if gain<.22 else Color("85aac6") if gain<.58 else Color("cee6e6")
		poly([a*100.,b*100.,b*63.,a*63.],shade)
	disc(.0,.0,67.,Color("6483a8"))
	var sign_=PI if lit*s<.0 else .0
	var a=absf(lit)
	g.draw_arc(Vector2.ZERO,102.,sign_-.852,sign_+.852,37,fade(SNOW,a),3.1,true)
	g.draw_arc(Vector2.ZERO,104.,sign_+2.1,sign_+4.18,43,fade(BACK,.74*a),8.,true)
	for j in range(3):ln(-31+j*13.,9.,-16+j*13.,-9.,fade(SNOW,.43),1.5)
	restore()

func rake():
	var x=205.+646.*value
	var y=207.-42.*sin(value*PI)
	var light=Vector2(x,y)
	var a=value*2.-1.
	var rate=minf(1.,absf(a))
	var source=Vector2(536.,434.)
	stand(Vector2(115.,596.),842.)
	for j in range(2):
		var p=Vector2(313.+j*445,465.)
		var lip=PackedVector2Array()
		for i in range(13):
			var u=-1.+i/6.
			var q=p+Vector2(173.*u,-119.-13.*u*u)
			lip.append(q)
		edge(p.x-170.,p.y-145.,340.,275.,25.,Color("2f4568"),Color("0e1833"))
		edge(p.x-166.,p.y-142.,332.,256.,24.,Color("587597"),Color("a7c5e5"))
		ln(p.x-127.,p.y-138.,p.x+115.,p.y-138.,Color("e1eeff"),2.)
		for dx in [-1.,1.]:
			for dy in [-1.,1.]:peg(p.x+139.*dx,p.y-12.+dy*102.,5.6)
		die(p-Vector2(.0,11.),a,j==1)
		g.draw_polygon(PackedVector2Array([light,lip[0],lip[-1]]),PackedColorArray([fade(SUN,.32),fade(SUN,.06),fade(SUN,.04)]))
		blurb("浅凹" if j==0 else "微凸",p.x,668.,227.,PAPER,21)
	path([Vector2(153.,216.),Vector2(507.,155.),Vector2(567.,155.),Vector2(911.,220.)],fade(PULP,.46),2.)
	place(light,(source-light).angle()-PI*.5)
	edge(-76.,-33.,152.,66.,16.,Color("c0cde6"),INK2)
	edge(-68.,-28.,136.,44.,13.,Color("192649"),NIB)
	for j in range(6):
		ln(-51.+19.*j,-21.,-51.+19.*j,8.,Color("a0a9c9"),7.)
	edge(-55.,16.,110.,23.,7.,SUN,SNOW)
	ln(-44.,29.,44.,29.,SNOW,5.5)
	restore()
	warm=a>.55
	origin_readout="正面照明" if rate<.138 else "光从左来" if a<.0 else "光从右来"
	caption="凹处靠光源一边暗，凸处正好相反。换到另一边，暗边也会交换。" if rate>.38 else "两边亮度接近。光快要正对表面了，单凭此刻的照片很难分清凹凸。"
	hint="左右拨动灯座，比较相同釉面的两个圆。"

func polarizer():
	# Malus' law for the ideal reflected component only. Unpolarised
	# diffuse light remains under the filter in both views.
	var strength=cos(value*PI*.5)**2
	var origin=MID
	var radius=239.
	var c=Color("c9a588")
	var ceram=Color("366197")
	place(origin)
	disc(7.,11.,277.,fade(BLACK,.32))
	disc(.0,.0,273.,Color("101739"))
	circle(.0,.0,269.,BRONZE,2.)
	for side in [-1,1]:
		var x=side*277.
		edge(x-72.,-73.,144.,146.,21.,Color("182745"),INK2)
		edge(x-68.,-68.,136.,136.,18.,Color("888aa5"),NIB)
		peg(x+side*43.,.0,12.,BRONZE)
		for y in [-39.,39.]:ln(x+side*43.,y,x+side*16.,y,Color("393b58"),3.)
	disc(.0,.0,227.,ceram)
	for i in range(-5,6):
		var h=i*32.
		var w=sqrt(195.**2-h*h)
		ln(-w,h,w,h-12.,fade(SNOW,.13),1.3)
	var pts=[Vector2(-108.,35.),Vector2(-72.,19.),Vector2(-43.,26.),Vector2(-22.,13.),Vector2(-9.,-12.),Vector2(43.,-9.),Vector2(71.,-43.),Vector2(119.,-64.)]
	path(pts,Color("0c294f"),7.1)
	path(pts,Color("b7e8ee"),2.1)
	path([pts[3],Vector2(2.,32.),Vector2(37.,29.)],Color("15335e"),5.1)
	path([pts[3],Vector2(2.,32.),Vector2(37.,29.)],Color("9bdeeb"),1.5)
	for q in [Vector2(117.,84.),Vector2(-104.,-81.),Vector2(-96.,-75.)]:
		disc(q.x,q.y,4.,Color("173448"))
		disc(q.x+1.,q.y+1.,1.7,c)
	# Bound the reflected strip to a disk before the physical rim is laid over it.
	var streak=[Vector2(-179.,-8.),Vector2(81.,-171.),Vector2(174.,-95.),Vector2(183.,2.),Vector2(-83.,173.),Vector2(-171.,99.)]
	poly(streak,fade(Color("fffbf3"),.936*strength))
	poly([Vector2(-148.,-74.),Vector2(7.,-168.),Vector2(42.,-161.),Vector2(-164.,-38.)],fade(FLARE,.82*strength))
	path([Vector2(-160.,21.),Vector2(101.,-146.)],fade(SNOW,strength),5.)
	restore()
	lens.draw_at(origin,radius,value,g.hover=="lab:surface" or g.focus_id=="lab:surface")
	blurb("暗",origin.x-307.,origin.y-102.,106.,MINT,20)
	blurb("明",origin.x,origin.y-282.,113.,PALE,20)
	warm=value>=.844
	origin_readout="%d°     /     %.0f%%"%[roundi(value*90.),strength*100.]
	caption="偏振反射分量已降到极低。细痕分出了一支。由形状还推不出成因。" if warm else "从平行向交叉转动。这里的百分数只描述顶灯偏振反光，与釉面本身的亮度无关。"
	hint="沿镜环转动红菱。也可点按下方铜片，比较两种角度。"

const FLARE=Color("cef7fb")

func slip(x,y,reference,i,factor):
	var z=1. if i==1 else .965
	place(Vector2(x,y),(.056 if i else -.057)*factor,z)
	var color=Color("195e72") if i==0 else Color("87402b")
	shim(-186.,-185.,372.,371.,PULP if i==0 else Color("f4dfc3"))
	rect(-157.,-163.,314.,41.,color)
	center("望津   /   寄物处",-156.,-135.,312.,20,SNOW,"bold")
	txt("取件号",-148.,-86.,19,color,"bold")
	center(reference,-152.,-39.,304.,39,NIB,"mono")
	ln(-152.,-18.,152.,-18.,fade(color,.5),1.6)
	txt("交接原联",-147.,19.,21,color,"bold")
	center("甲库   /   早班" if i==0 else "乙库   /   晚班",-154.,77.,308.,27,INK2,"heading")
	ln(-149.,104.,149.,104.,color,1.3)
	if i==0:
		for j in 3:
			disc(-128.+29.*j,134.,8.,color)
	else:
		dia(-127.,134.,11.,color)
		dia(-92.,134.,11.,color)
	right("练习件",-126.,140.,267.,17,color,"bold")
	restore()

func registry():
	var d=219.*value
	var dy=47.*(1.-value)
	for j in 2:
		var sign_=2.*j-1.
		slip(544.+sign_*d,429.+sign_*dy,"Q · 083",j,value)
	blurb("取件号相同",543.,170.,430.,PAPER,25)
	if value<.12:
		arrow(798.,460.,SUN,1.2)
		ln(737.,460.,791.,460.,SUN,2.)
	else:
		for j in range(2):
			var x=544.+(2.*j-1.)*d
			if value>.67:blurb("甲库" if j==0 else "乙库",x,690.,214.,MINT if not j else SUN,21)
	warm=value>.76
	origin_readout="同号  /  两联" if warm else "Q · 083"
	caption="两张底联来自不同仓库、不同班次。只报取件号，还不知道对应哪一件实物。" if warm else "你能看到乙库的交接原联。压在下面那份，取件号相同，也在乙库吗？"
	hint="向右拉开查询片。对照原联上沿和压印。"

func provenance():
	var yy=345.+201.*value
	var c=Color("176573")
	var src=[Vector2(356.,216.),Vector2(829.,216.)]
	for j in range(2):
		var p=src[j]
		var co=c if j==0 else UMBER
		edge(p.x-113.,p.y-59.,226.,125.,16.,INK2,BRONZE)
		edge(p.x-105.,p.y-51.,210.,109.,12.,PULP)
		disc(p.x-61.,p.y,26.,co)
		if j==0:
			ln(p.x-82.,p.y,p.x-39.,p.y,PULP,1.9)
			ln(p.x-62.,p.y-18.,p.x-62.,p.y+18.,PULP,1.9)
			circle(p.x-61.,p.y,10.,PULP,2.)
		else:
			for a in range(5):
				var h=[6,12,18,9,6][a]
				ln(p.x-75+a*7,p.y-h,p.x-75+a*7,p.y+h,PULP,2.)
		txt("岗亭原片" if j==0 else "站钟采样",p.x-21.,p.y+6.,21,co,"bold")
		for sign_ in [-1.,1.]:peg(p.x-84.,p.y+40.*sign_,4.5)
	for i in range(3):
		var x=236.+i*293.
		var start=src[0 if i<2 else 1]
		var end=Vector2(x,yy-43.)
		var col=MINT if i<2 else SUN
		var p=start+Vector2(0.,61.)
		var height=maxf(16.,end.y-p.y)
		var mid1=p+Vector2(.0,height*.29)
		var mid2=Vector2(x,p.y+height*.74)
		var points=[p,mid1,mid2,end]
		path(points,fade(BLACK,.85),13.)
		path(points,fade(col,.79),7.)
		path(points,PULP,1.63)
		for a in [mid1,mid2]:peg(a.x,a.y,7.,col)
		shim(x-108.,yy-46.,216.,166.,PULP)
		center(["早班抄件","转交副页","站钟原簿"][i],x-99.,yy+7.,198.,25,INK2,"heading")
		center("08 : 42",x-106.,yy+46.,212.,26,NIB,"mono")
		ln(x-85.,yy+60.,x+85.,yy+60.,fade(INK2,.5),1.3)
		if value>.57:
			center("源   /   原片" if i<2 else "源   /   站钟",x-94.,yy+92.,188.,18,c if i<2 else UMBER,"bold")
		edge(x-31.,yy-53.,62.,20.,5.,INK2,col)
		ln(x-19.,yy-44.,x+19.,yy-44.,col,1.8)
	edge(154.,yy+110.,751.,22.,7.,BRONZE,NIB)
	edge(448.,yy+98.,161.,53.,9.,TINT,BRONZE)
	for j in range(7):ln(479.+j*16.,yy+114.,475.+j*16.,yy+134.,PULP,2.6)
	if value<.85:
		var end=yy+178.
		path([Vector2(508.,end),Vector2(528.,end+12.),Vector2(548.,end)],MINT,2.)
	warm=value>.78
	origin_readout="两处观察" if warm else "三联   08 : 42"
	caption="前两联都从同一张底片抄来，只有一次拍摄。站钟另有一份独立采样。" if warm else "三份文件上的时间相同。要知道观察过几次，还要追到每一份记录的出处。"
	hint="向下拉出铜夹，沿两条不同颜色的引线查到底。"

func interval():
	var x=256.+value*532.
	var a=167.
	var b=892.
	txt("三号接头   /   两次留影之间",113.,182.,22,MINT,"bold")
	for i in range(20):
		var h=lerpf(a,b,i/19.)
		ln(h,269.,h,544.,fade(LINE,.61),1.)
	ln(a,312.,x,312.,SUN,3.)
	ln(x,312.,x,490.,SUN,3.)
	ln(x,490.,b,490.,SUN,3.)
	ln(x,258.,x,563.,fade(SUN,.74),1.5)
	disc(x,452.,14.,SUN)
	circle(x,452.,23.,SUN,2.)
	for i in 2:
		var x1=a if i==0 else b
		var y=312. if i==0 else 490.
		disc(x1,y,10.,MINT)
		blurb(["1.5 mm","2.0 mm"][i],x1,y-27.,152.,MINT,23)
		blurb(["09.13","10.13"][i],x1,603.,176.,PAPER,21)
	blurb("假设  +%d 天"%roundi(30.*(x-a)/(b-a)),x,658.,244.,SUN,21)
	origin_readout="两次读数都没变"
	warm=value>.02
	caption="时间往后移了，两端的数值仍然对得上。还可能是慢慢变深的。" if warm else "如果凹陷是一下子变深的，这一天说得通。换一天呢？"
	hint="拖动琥珀色标记，或点右边调整假设。两端的青点是实际测量。"

func draw():
	photo("silkbed",Rect2(.0,.0,W,H))
	gradient(991.,.0,385.,H,fade(BLACK,.0),fade(BLACK,.97),true)
	rect(1376.,.0,W-1376.,H,fade(BLACK,.97))
	gradient(0.,.0,W,90.,fade(BACK,.96),fade(BACK,.77))
	gradient(0.,90.,W,74.,fade(BACK,.77),fade(BACK,.0))
	gradient(.0,711.,W,186.,fade(BLACK,.0),fade(BLACK,.96))
	var spec=PLATES[k]
	emblem(79.,68.,21.,MINT)
	txt("实物练习",121.,79.,31,PAPER,"heading")
	txt("%02d    /    %02d"%[k+1,PLATES.size()],314.,77.,18,MINT,"mono")
	pill("back","返回   B" if g.pad_active else "返回   ESC",1352.,38.,179.,55.,false,true,19)
	var bounds=[Rect2(66.,204.,943.,398.),Rect2(106.,205.,863.,409.),Rect2(108.,149.,855.,528.),Rect2(244.,154.,578.,567.),Rect2(85.,166.,912.,551.),Rect2(123.,173.,820.,550.),Rect2(111.,407.,842.,109.),Rect2(247.,139.,559.,544.),Rect2(147.,131.,770.,555.)][k]
	hit("lab:surface",bounds.position.x,bounds.position.y,bounds.size.x,bounds.size.y)
	match k:
		0:scan_frame()
		1:planes()
		2:rake()
		3:polarizer()
		4:registry()
		5:provenance()
		6:interval()
		7:samples.collar(self)
		8:samples.teeth(self)
	txt("望津    /    "+spec[0],1135.,187.,18,BRONZE,"bold")
	fit(spec[1],1133.,239.,389.,32,PAPER,"heading")
	para(spec[2],1136.,291.,385.,22,33,PALE,"ui",3)
	ln(1135.,392.,1522.,392.,fade(MINT,.47))
	fit(origin_readout,1135.,449.,387.,34,MINT if warm else SUN,"heading")
	para(caption,1137.,493.,387.,21,33,PAPER,"ui",4)
	para(spec[3],1137.,646.,387.,18,29,DIM,"ui",4)
	ln(97.,746.,994.,746.,fade(MINT,.25))
	fit(hint,98.,722.,919.,21,PAPER,"bold")
	tag("lab:prev","‹   上一件",1109.,793.,156.,51.,false,19)
	tag("lab:next","下一件   ›",1279.,793.,159.,51.,false,19)
	tag("lab:reset","复位",1452.,793.,97.,51.,false,18)
	pill("lab:left",spec[4],99.,777.,205.,60.,false,true,20)
	pill("lab:right",spec[5],324.,777.,205.,60.,false,true,20)
	fit("方向键调节  ·  肩键换件  /  结果不入卷" if g.pad_active else "左右键或滚轮调节   /   练习结果不入卷",572.,815.,431.,18,DIM,"bold")

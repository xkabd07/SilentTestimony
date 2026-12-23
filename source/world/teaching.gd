extends "res://world/assay_shared.gd"
# Demonstration hall: light-table interaction with three independently sealed
# items. None of the controls manipulates the underlying experimental setup.
const KEYS=["original","model","surrogate"]
const CELLS=[Rect2(66,130,642,519),Rect2(830,19,464,662),Rect2(1403,179,745,472)]
const NAMES=["原照片","控制项封签","教学封标"]
const TONES=[Color("ffbe83"),Color("fee494"),Color("88efd1")]
const ALGAE=Color("064c49")
const DUSK=Color("082d3d")
const TERRA=Color("aa5040")
const MAPINK=Color("1b473b")
const DEGREE=Color("2c5158")
const FOG=Color("d7e7d6")
const ARK=Color("0a665e")
const BRICK=Color("4a2933")
const REF0=[Vector2(345,406),Vector2(590,406),Vector2(836,406)]
const PULLEY=[Vector2(316,335),Vector2(564,335),Vector2(814,335)]
const SLIPS=["归档现场照","保留封签状态","留存教学标记"]
const MARZIPAN=Color("fff3d0")
const SKY=Color("a1efd8")
const SLAB=Color("cca57a")

func identifier(k):return KEYS.find(k)

func icon(i,p,w,a=.0,c=Color.WHITE):
	var cell=CELLS[i]
	var bounds=cell.size*(w/maxf(cell.size.x,cell.size.y))
	place(p,a)
	image_part("calmkit",cell,Rect2(-bounds*.5,bounds),c)
	restore()

func room(r,sec):
	var f=r.size.x/1859.
	var s=g.s
	var final_=s.ev.has("replica")
	var at1=r.position+Vector2(355.,537.)*f
	var arc=r.position+Vector2(972.,451.)*f
	var at3=r.position+Vector2(1526.,555.)*f
	var reduced=not g.cfg.motion
	var y=sin(sec*.81)*.034 if not reduced else .0
	var seen_=Color("c2d6cf")
	icon(0,at1,137.*f,-.042,seen_ if s.ev.has("original") else Color.WHITE)
	var seen=s.ev.has("model")
	var pivot=arc+Vector2(1.,33.)*f
	icon(1,pivot,111.*f,(-.079 if seen else .049)+y,seen_ if seen else Color.WHITE)
	var home=r.position+Vector2(966.,497.)*f
	if final_:
		icon(2,home,102.*f,-.034,seen_)
		ink_light(home+Vector2(133.,6.)*f,COPPER,f)
	else:icon(2,at3,164.*f,.0,seen_ if s.ev.has("surrogate") else Color.WHITE)
	var tea=r.position+Vector2(1733.,497.)*f
	if not reduced:
		for j in 2:
			var wind=PackedVector2Array()
			for ix in 31:
				var u=ix/30.
				wind.append(tea+Vector2(6.*sin(6.5*u+sec*1.26+j*1.85)+5.*j,-54.*u-3.)*f)
			path(wind,fade(MARZIPAN,.23 if j else .46),f*1.6)
		# A ferry following the horizon passes behind the window ribs.
		var ux=232.+fposmod(sec*9.2,1469.)
		var py=104.+cos(sec*.161)*4.
		var blocked=false
		for j in 7:
			if absf(ux-(105.+243.*j))<45.:blocked=true
		if not blocked:
			var tip=r.position+Vector2(ux,py)*f
			path([tip-Vector2(44.,2.)*f,tip-Vector2(17.,2.)*f,tip],fade(PAPER,.84),1.48*f)
			path([tip,tip+Vector2(13.,0.)*f,tip+Vector2(9.,-4.)*f,tip-Vector2(2.,-2.)*f],DUSK,2.*f)
	if not s.ev.has("original"):ink_light(at1+Vector2(-33,-37)*f,CHALK,f)
	if not seen:ink_light(arc-Vector2(1.,4.)*f,MINT,f)

func ink_light(p,col,f):
	disc(p.x,p.y,5.*f,BACK)
	disc(p.x,p.y,3.7*f,col)
	disc(p.x-1.,p.y-1.,1.5*f,SNOW)

func table():
	env("teachtop")
	gradient(977,109,187,680,fade(DUSK,.0),fade(DUSK,.97),true)
	rect(1164,109,436,680,fade(DUSK,.97))
	gradient(1045,79,555,30,fade(DEEP,.0),fade(DUSK,.72))
	gradient(1061,789,539,50,fade(DUSK,.94),fade(DEEP,.0))
	gradient(0,650,1120,158,fade(DUSK,.0),fade(DEEP,.86))
	gradient(0,808,1600,105,fade(DEEP,.72),fade(DEEP,.91))

func draw(d):
	table()
	var b=g.s.bag
	var i=KEYS.find(d.key())
	var e=g.stage.spot_from_id(d.key())
	var info=d.NOTE[d.key()][b.step]
	var n=d.ORDER[d.key()].size()
	var hot=TONES[i]
	match i:
		0:photo_plate(d,b)
		1:tile(d,b)
		2:mock(d,b)
	var x=1128.
	var w=399.
	fit(e.source,x,182.,w-74.,21,hot,"bold")
	right("留档" if d.ready() else "%d / %d"%[b.step+1,n],x+w-78.,180.,78.,18,MARZIPAN,"mono")
	for j in n:ln(x+j*w/n,207.,x+(j+1)*w/n-7.,207.,LIT if b.step==j else hot if b.step>j else LINE,2.8)
	fit(info[0],x,268.,w,31,PAPER,"heading")
	para(info[1],x,322.,w,21,34,OPAL,"ui",4)
	ln(x,471.,x+w,471.,fade(SKY,.66))
	if b.assay.explain:para(d.LEARN[d.key()],x,511.,w-5.,19,31,LIT,"ui",6)
	else:para(info[2],x,511.,w,21,34,hot,"ui",5)
	if hit("aq:learn",x,693,w,58) or b.assay.explain:ln(x,743.,x+w,743.,MINT,2.)
	dia(x+12,718,6.,hot,b.assay.explain)
	txt("合上注释" if b.assay.explain else ["照片与实物","同型能说明什么","为何使用教学件"][i],x+31.,726.,20,MINT,"bold")
	if b.note=="":fit("已核查，封签留在原处。" if d.ready() else "可拖动部位或直接点按。手柄与键盘用方向键选择，确认键操作。",244.,844.,936.,19,PALE)

func mark_at(q,rad,ash=Color("361b25"),inset=Color("c37a4a")):
	g.draw_arc(q,rad+3.,.37,2.79,32,inset,7.3,true)
	g.draw_arc(q,rad,.4,2.74,32,ash,6.2,true)
	g.draw_arc(q,rad-2.1,.61,1.71,13,BRICK,2.,true)
	for j in 9:
		var a=.46+j*.27
		var v=Vector2.from_angle(a)
		g.draw_line(q+v*(rad+1.),q+v*(rad+5.+2.*sin(j*3.1)),ash,1.3,true)

func photo_plate(d,b):
	var u=d.blend("salmon")
	if u<.992:
		var p=Vector2(462.+227.*u,442.)
		for dy in [-218.,228.]:
			ln(167.,p.y+dy,988.,p.y+dy,fade(SEA,.87),14.)
			ln(178.,p.y+dy,964.,p.y+dy,MARZIPAN,1.7)
			for j in range(3):peg(848.+39.*j,p.y+dy,5.3)
		icon(0,p,550.)
		for k in 3:mark_at(p+Vector2(-137.+118.*k,-5.+(7. if k==2 else .0)),18.+k*7.,Color("291a1c"),Color("88413d"))
		if b.step==0:
			hit("aq:spark",p.x-161.,p.y-128.,211.,83.)
			inspection_mark("aq:salmon",p+Vector2(215.,2.),57.,SUN,false)
			sweep_arrow(p+Vector2(257.,2.),p+Vector2(451.,2.))
		return
	var calibrate=d.blend("fiducial")
	var offset=105.*(1.-calibrate)
	var dx=d.blend("fore")
	edge(183.,245.,809.,290.,28,Color("842d34"),Color("df8357"))
	edge(206.,265.,763.,244.,15,Color("ad6744"),BRICK)
	for j in 15:
		var y=468.+j*2.24
		ln(216.,y,957.,y,Color("7c4634") if j%2 else Color("cd8154"),1.64)
	for i in 3:
		var p=REF0[i]
		var lift=29. if i==2 else .0
		center(["Ⅰ","Ⅱ","Ⅲ"][i],p.x-63.,304.,126.,19,MARZIPAN,"bold")
		mark_at(p+Vector2(.0,lift-55.-8.*i),31.+8.*i)
		ln(p.x,515.,p.x,536.,CHALK,2.1)
		for side in [-1.,1.]:ln(p.x+side*73.,321.,p.x+side*73.,449.,fade(CHALK,.31),1.3)
		if b.step==2:
			if i==2:inspection_mark("aq:low",p,67.,SUN,false)
			else:hit("aq:flat",p.x-82.,332.,164.,133.)
		elif b.step>2 and i==2:corner(p.x-73.,327.,146.,138.,MINT,16.,2.7)
	var ty=382.+29.*dx
	if b.step>=2:
		g.draw_dashed_line(Vector2(246.,382.),Vector2(946.,382.),MARZIPAN,1.94,9.)
		ln(723.,ty,939.,ty,MINT,2.)
		for i in range(7):
			var y=353.+i*9.667
			ln(928.,y,943. if i%3==0 else 936.,y,MARZIPAN,2.)
	if b.step==3:
		inspection_mark("aq:fore",Vector2(940.,ty),31.,MINT,false)
		sweep_arrow(Vector2(904.,389.),Vector2(904.,434.),MINT)
	if b.step<3:
		var x=274.+offset
		edge(x-42.,552.,657.,74.,18,MARZIPAN,UMBER)
		for i in range(21):
			var xx=x+28.*i
			ln(xx,559.,xx,583. if i%5==0 else 572.,NIB,1.9)
		for j in range(3):
			var xx=REF0[j].x+offset
			ln(xx,540.,xx,567.,CARDINAL,2.5)
		fit("原片内标    /    校正倍率",x+70.,611.,435.,18,INK2,"bold")
		if b.step==1:
			peg(x+9.,591.,18.)
			inspection_mark("aq:fiducial",Vector2(x+9.,591.),42.,MINT,false)
			sweep_arrow(Vector2(x-26.,591.),Vector2(181.,591.))
			hit("aq:reprint",221.,282.,689.,173.)
	else:
		center("偏移    %.1f mm"%(.5*dx),389.,613.,416.,26,LIT,"bold")
		ln(539.,625.,649.,625.,SUN,2.2)
	center("治安署留存    /    软垫正面    ·    局部放大示意",271.,669.,637.,18,FOG,"bold")

func tile(d,b):
	var pass_=b.step
	if pass_>=3:
		arc_comparison(d,b)
		return
	var rotation=d.blend("heel")
	if pass_<2:
		var pull=d.blend("ribbon")
		var p=Vector2(488.-147.*pull,414.)
		# Hanger rides on a captive pin. Inspection never breaks the strip.
		ln(331,251,820,251,TINT,17.)
		ln(331,247,820,247,BRONZE,7.)
		for k in 2:peg(330.+491.*k,251.,18.)
		edge(475.,311.,425.,303.,24,FOG,SLAB)
		edge(514.,338.,369.,257.,22,VELLUM,EDGE)
		fit("同型台    /    留样册",573.,387.,276.,24,NIB,"bold")
		ln(566.,404.,848.,404.,EMBOSS,1.8)
		for k in 3:
			var x=614.+91.*k
			ln(x,427.,x,462.,SEA,2.7)
			disc(x,436.,8.,SEA)
			g.draw_arc(Vector2(x,446.),20.+k*2.,.32,2.79,22,CARDINAL,3.,true)
		fit("装夹布局相同",618.,509.,206.,21,SEA,"bold")
		fit("限流    /    封存",583.,568.,251.,23,CARDINAL,"bold")
		stamp_oval(Vector2(844.,542.),"封",CARDINAL)
		icon(1,p,442.)
		var neck=p+Vector2(-6.,-161.)
		peg(neck.x,neck.y,14.)
		# The check stroke crosses the cover edge. The tab slides, the seal stays.
		var brace=p+Vector2(110.,43.)
		peg(brace.x,brace.y,23.,SLAB)
		if pass_==0:
			inspection_mark("aq:ribbon",brace,51.,MINT,false)
			sweep_arrow(brace+Vector2(-36.,-3.),brace+Vector2(-166.,-3.))
			hit("aq:peel",p.x-45.,p.y+52.,77.,102.)
		if pass_==1:
			inspection_mark("aq:record",Vector2(843.,543.),49.,COPPER,false)
			hit("aq:label",561.,427.,305.,88.)
		center("检验册的挂签沿轴退开，封条仍留在右下",191.,686.,786.,18,LIT,"bold")
		return
	var idx=2 if rotation>.62 else (1 if rotation>.02 else 0)
	var cell=SHOE[idx]
	var width_=572.
	var span=cell.size*(width_/cell.size.x)
	var grip=Vector2(566.,399.)
	var shape=Vector2(span.x,span.y*(1.-.66*sin(rotation*PI)))
	place(grip,.039*sin(PI*rotation))
	image_part("gaugearc",cell,Rect2(-shape*.5,shape))
	restore()
	var handle=grip+Vector2(0.,-93.+137.*rotation)
	inspection_mark("aq:heel",handle,62.,SUN,false)
	sweep_arrow(handle+Vector2(23.,-4.),handle+Vector2(23.,128.))
	hit("aq:pin",grip.x-284.,478.,104.,103.)
	center("指腹覆住脊背的朱点，向掌心翻半圈",183.,635.,764.,21,MARZIPAN,"bold")
	center("针尖藏在梭里。两足翻过来，轮面才会接触弧样。",179.,680.,771.,18,FOG,"ui")

func mock(d,b):
	var move_=d.blend("iris")
	var end=d.blend("empty")
	var upright=Vector2(562.,416.)
	icon(2,upright,737.)
	# A split beam moves across the observation window. Amber transport strip
	# and rim are undisturbed; the central badge is a teaching inventory seal.
	var seal=upright+Vector2(19.,-27.)
	var eye=upright+Vector2(-179.,44.)
	if b.step==0:
		inspection_mark("aq:amber",seal,61.,MARZIPAN,false)
		hit("aq:vents",682.,340.,185.,105.)
		center("找横跨上下两道接缝的封带",219.,680.,745.,20,LIT,"bold")
	if b.step>=1:
		var x=eye.x-68.+move_*122.
		var mid=eye.y-((x-eye.x)*.27)
		ln(x-10.,mid-32.,x+9.,mid+28.,fade(MINT,.37),21.)
		ln(x-10.,mid-32.,x+9.,mid+28.,MARZIPAN,2.4)
		if b.step==1:
			inspection_mark("aq:iris",Vector2(x,mid),51.,MINT,false)
			sweep_arrow(Vector2(x+38.,mid+7.),eye+Vector2(81.,-12.),LIT)
			hit("aq:open",776.,480.,134.,78.)
			center("只把读光移过蓝窗，橙封不用拆。",224.,679.,720.,20,LIT,"bold")
	if b.step>=2:
		var seat=Vector2(641.,567.)
		path([eye,eye+Vector2(73.,98.),seat],LIT,2.2)
		disc(eye.x,eye.y,6.,MINT)
		edge(456.,512.,507.,143.,29,Color("e9f5d8"),ALGAE)
		txt("教学库",491.,555.,21,SEA,"bold")
		txt("非活体   ·   模拟件",624.,555.,21,INK,"bold")
		ln(483.,571.,934.,571.,fade(MAPINK,.38),1.6)
		txt("个人登记",489.,619.,21,INK,"bold")
		fit("无    /    无真实写入功能",629.,619.,281.,21,VERMILION,"bold")
		if b.step==2:
			hit("aq:owner",479.,522.,448.,48.)
			if hit("aq:empty",483.,577.,449.,67.) or g.cfg.help:corner(481.,577.,449.,64.,SEA,13.,2.3)
		if end>.0:stamp_oval(Vector2(947.,585.),"留",CARDINAL)
		center("读出的只有教学库标记",229.,683.,704.,19,CHALK,"bold")

# The contour was sampled at x = 206 + 40*i on the production image. Allow
# the shoes to follow the rim in screen space; the printed nominal scale is
# independent of window dimensions. One tick is 0.5 mm in the enlargement.
const TOP=[436,409,387,366,347,330,314,300,287,275,265,255,246,239,232,226,221,217,214,211,209,208,208,208,209,211,214,218,222,227,233,240,248,257,266,277,289,302,316,332,350,368,389,412,439]
const SHOE=[Rect2(37,215,659,339),Rect2(758,215,666,339),Rect2(1457,203,687,352)]
const HEEL=[Vector2(657,531),Vector2(1382,531),Vector2(2092,536)]
const RAIL_BOUNDS=Rect2(106.,315.,957.,319.)
const LOCKS=[0,228,444]
const ALIGN=Vector2(538.,362.)
var track=[]
var seats=[]
var jump=false
var stored_peak=.0

func contour(x):
	var f=RAIL_BOUNDS.size.x/2172.
	var n=clampf(((x-RAIL_BOUNDS.position.x)/f-206.)/40.,.0,43.999)
	var i=floori(n)
	return Vector2(x,RAIL_BOUNDS.position.y+lerpf(TOP[i],TOP[i+1],n-i)*f)

func build_bow():
	if not track.is_empty():return
	var p=contour(444.)
	track.append(p)
	# 0.5 mm of travel per tick, calibrated between integral fiducials.
	const STEP=.624
	for i in range(444):
		var ex=p+Vector2(STEP,.0)
		for trial in range(4):
			var dy=contour(ex.x).y-p.y
			ex=contour(p.x+sqrt(maxf(.0,STEP*STEP-dy*dy)))
		track.append(ex)
		p=ex
	for i in LOCKS:seats.append(track[i])

func roller(p,idx=1,span=214.):
	var scale_=span/SHOE[idx].size.x
	var base=contour(p.x)
	var angle=.0
	var length=scale_*([584.,589.,581.][idx])
	for j in 5:
		var left=contour(p.x-cos(angle)*length)
		angle=(base-left).angle()
	place(p,angle)
	image_part("gaugearc",SHOE[idx],Rect2((SHOE[idx].position-HEEL[idx])*scale_,SHOE[idx].size*scale_))
	var u=Vector2(.0,-7.8)
	disc(u.x,u.y,7.3,SLATEC)
	circle(u.x,u.y,6.8,BRONZE,2.)
	for i in 3:
		var pos=u+Vector2.from_angle((p.x-444.)/7.4+i*TAU/3.)*6.
		ln(u.x,u.y,pos.x,pos.y,CHALK,1.4)
	restore()

const SLATEC=Color("263348")

func motion_vector(k):
	build_bow()
	var n=0 if k=="arcfirst" else 1
	return seats[n+1]-seats[n]

func mark_grip():
	jump=false
	stored_peak=.0

func ride(k,p,from_,t):
	build_bow()
	var n=0 if k=="arcfirst" else 1
	var intended=seats[n]+(p-from_)
	var q=contour(intended.x)
	var delta=absf(q.y-intended.y)
	stored_peak=maxf(delta,stored_peak)
	if delta>34. or intended.x>seats[n+1].x+47. or intended.x<seats[n].x-73.:jump=true
	return remap(intended.x,seats[n].x,seats[n+1].x,.0,1.)

func arc_comparison(d,b):
	build_bow()
	var step=b.step
	if d.transition>.0 and d.last in ["arcfirst","arcsecond"]:step-=1
	var id_="arcfirst" if step<=3 else "arcsecond"
	var running=d.grabbed==id_
	var n=0 if step<=3 else 1
	var fraction=d.blend(id_)
	var a=seats[n]
	var z=seats[n+1]
	var target_x=lerpf(a.x,z.x,fraction)
	var spot=contour(target_x)
	var tick=LOCKS[n]
	while tick<LOCKS[n+1] and track[tick+1].x<=spot.x+.05:tick+=1
	var lifted=false
	if running:
		var at_hand=a+d.at-d.from
		var height_=at_hand.y-spot.y
		if height_<-21.:
			spot.y+=maxf(-102.,height_+21.)
			lifted=true
		if jump:lifted=true
	var ruler=Rect2(0,0,2172.,724.)
	image_part("bowstand",ruler,RAIL_BOUNDS)
	center("同型台   ·   罩外弧样",284.,259.,597.,23,CHALK,"heading")
	for i in 3:
		var q=seats[i]
		var c=LIT if tick>=LOCKS[i] else SUN
		ln(q.x,q.y+2.,q.x,q.y+38.,c,3.3)
		peg(q.x,q.y+15.,6.8,BRONZE)
		center(["Ⅰ","Ⅱ","Ⅲ"][i],q.x-35.,q.y+71.,70.,18,CHALK,"bold")
		if i==n+1 and step!=5:
			if g.cfg.help or over("aq:"+id_):circle(q.x,q.y,16.,SUN,1.8)
			if step==3 and i==1:hit("aq:straight",a.x+47.,q.y+71.,100.,41.)
	if not (running and lifted):
		var line=PackedVector2Array()
		for j in range(0,tick+1,2):line.append(track[j]-Vector2(0,3))
		if line.size()>1:path(line,MINT,3.)
	if step<5 and not running and (g.cfg.help or over("aq:"+id_)):
		for j in range(LOCKS[n]+10,LOCKS[n+1]-7,13):
			var v=track[j]-Vector2(0,10.)
			var w=track[j+7]-Vector2(0,10.)
			ln(v.x,v.y,w.x,w.y,MARZIPAN,1.9)
		var goal=z-Vector2(8.,10.)
		path([goal-Vector2(11.,9.),goal,goal-Vector2(15.,-6.)],MARZIPAN,2.2)
	roller(spot,2,189.)
	if step<5 and step==b.step:
		if not running:
			var p=spot-Vector2(66.,39.)
			if hit("aq:"+id_,p.x-96.,p.y-62.,171.,115.) or g.cfg.help:
				corner(p.x-99.,p.y-59.,171.,119.,MINT,11.)
			if n==0:hit("aq:skipII",z.x+97.,z.y+5.,100.,116.)
		else:hit("aq:"+id_,a.x-145.,a.y-91.,171.,115.)
	if lifted:center("走轮已离开弧面",318.,599.,497.,18,Color("ffc6a7"),"bold")
	else:
		for j in 2:
			var x=222.+j*379.
			var value_="——"
			if j<n or step==5:value_=["11.4","10.8"][j]
			elif j==n:value_="%.1f"%(float(tick-LOCKS[j])*.05)
			edge(x,571.,326.,63.,20,fade(DUSK,.78),LIT if j==n else OPAL)
			txt(["Ⅰ 至 Ⅱ","Ⅱ 至 Ⅲ"][j],x+22.,612.,19,OPAL,"bold")
			txt(value_,x+162.,612.,25,CHALK,"mono")
			txt("cm",x+257.,610.,18,OPAL,"mono")
	if step==5:center("两段分别计长     /     仅作布置对照",215.,675.,723.,19,LIT,"bold")
	else:center("压着右足沿金边往右走，到下一处停下",219.,677.,724.,19,OPAL,"bold")


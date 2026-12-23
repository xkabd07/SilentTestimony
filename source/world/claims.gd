extends "res://world/assay_shared.gd"
# Receiver's desk. The ratchet scans each slot but cannot answer for any
# instruments outside this cabinet. A missing signature stays unfilled.
const ACCESS=[Rect2(31,212,452,286),Rect2(495,220,664,274),Rect2(1170,179,980,325)]
const NAVY=Color("102640")
const INK_BLUE=Color("193458")
const CREAM=Color("fae6bc")
const FUSE=Color("aecad0")

func other_tools():
	for i in 6:
		var which=int(i/2)
		var row=i%2
		var p=Vector2([269.,404.,598.][which],318.+99.*row)
		var size=ACCESS[which].size*([93.,145.,210.][which]*[.9,1.][row]/ACCESS[which].size.x)
		place(p,.089+which*.025)
		# Each tool rests in a loop. Nothing floats across someone else's handle.
		var span=size.x*(.96 if which else .85)
		ln(-.48*span,7.,.46*span,7.,fade(NAVY,.63),size.y*.62)
		for s in [-1.,1.]:
			ln(-.44*span,s*size.y*.51,.45*span,s*size.y*.51,fade(FUSE,.34),1.51)
		image_part("drymates",ACCESS[which],Rect2(-size*.5,size))
		restore()

func work(d,b,t):
	var step=b.step
	var latch=d.blend("popcover")
	var side=d.blend("backleaf")
	if step==0 or latch<.98:
		t.icon(5,Vector2(555.,446.-48.*latch),482.,-.08*latch)
		var nail=Vector2(555.,406.-48.*latch)
		if step==0:
			hit("aq:dye",355.,268.,118.,88.)
			inspection_mark("aq:popcover",nail,55.,MINT,false)
			sweep_arrow(nail+Vector2(56.,-12.),nail+Vector2(56.,-141.))
		center("船坞     /     工票",414.,536.,277.,22,NIB,"bold")
		return
	var turn=.99*PI*side
	var w=546.*(.05+.95*absf(cos(turn)))
	var x=558.-w*.5-106.*sin(turn)
	if step==1 or side<.993:
		edge(x,252.,w,398.,14.,PULP,EMBOSS)
		ln(x,266.,x,634.,AMBER,4.)
		for j in 5:peg(x+9.,315.+57.*j,5.4,UMBER)
		if side<.23:
			center("津渡七号   /   检修工票",x,319.,w,25,INK,"heading")
			ln(x+26.,351.,x+w-25.,351.,EMBOSS)
			center("项目     焊缝补缮",x,405.,w,25,NIB,"bold")
			ln(x+26.,457.,x+w-25.,457.,EMBOSS)
			center("交船看护     机修班组",x,517.,w,22,SEA,"bold")
		if side>.76:center("施工后记录",x,430.,w,22,NIB,"bold")
		if step==1:
			hit("aq:front",x+35.,361.,w-75.,93.)
			poly([Vector2(x+w-61.,650.),Vector2(x+w,590.),Vector2(x+w,650.)],FUSE)
			inspection_mark("aq:backleaf",Vector2(x+w-33.,622.),45.,SUN,false)
			sweep_arrow(Vector2(x+w-85.,611.),Vector2(x+w-228.,611.),NAVY)
		return
	edge(237.,238.,658.,430.,19.,PULP,EMBOSS)
	for i in 7:peg(858.,282.+54.*i,4.7)
	center("背面详单    /    同一张工票",293.,295.,531.,23,NIB,"bold")
	for i in 4:
		var y=357.+80.*i
		ln(271.,y-31.,821.,y-31.,EMBOSS)
		txt(["施工项目","施工后","交船看护","出厂"][i],315.,y+15.,22,INK2,"bold")
		txt(["焊缝补缮","待检测","机修班组",""][i],569.,y+15.,24,CARDINAL if i==1 else SEA,"bold")
		var key=""
		if step==2 and i in [0,1]:key="aq:"+["passweld","unfinished"][i]
		if step==3 and i in [2,3]:key="aq:"+["handover","blankweld"][i-2]
		if key!="" and hit(key,298.,y-27.,493.,73.):corner(298.,y-27.,493.,73.,SEA,13.)
		if (i==1 and step>2) or (i==2 and step>3):ln(564.,y+29.,711.,y+29.,CARDINAL,2.6)
		if i==3:g.draw_dashed_line(Vector2(568.,y+16.),Vector2(761.,y+16.),CELL,1.43,7.)
	center("右边的装订孔和正面相合",245.,701.,628.,18,CREAM,"ui")

const AMBER=Color("ffca87")
const PROOF_SLOT=4

# A slotted yoke converts one straight pull into seven ratchet advances.
# Two cheeks of the slot stay bolted to the carrier. The witness line runs
# through the same shaft as the painted wheel.
func feed_wheel(grip,amt):
	var axle=Vector2(783.,418.)
	var slider=Vector2(grip.x-14.,grip.y)
	for sy in [304.,547.]:
		var fork=[Vector2(754.,sy+(.0 if sy>400. else 19.)),Vector2(789.,sy),Vector2(847.,sy)]
		path(fork,NAVY,15.)
		path(fork,BRONZE,9.)
		path(fork,CREAM,2.3)
		peg(760.,fork[0].y,6.)
		peg(843.,sy,7.)
	ln(843.,305.,843.,546.,NAVY,20.)
	ln(843.,307.,843.,545.,Color("9a8269"),11.)
	ln(841.,307.,841.,545.,CREAM,2.7)
	for i in range(8):
		var ry=314.+218.*i/7.
		ln(848.,ry,858.,ry,FUSE if amt*7.<i else AMBER,2.5)
	var a=amt*7.*TAU/10.
	var pin=axle+Vector2.from_angle(a)*13.
	var curve=PackedVector2Array()
	for i in 14:
		var f=i/13.
		curve.append(pin.bezier_interpolate(pin+Vector2(18.,.0),slider+Vector2(-23.,.0),slider,f))
	path(curve,NAVY,15.)
	path(curve,BRONZE,10.)
	path(curve,CREAM,2.3)
	disc(axle.x,axle.y,26.,NAVY)
	circle(axle.x,axle.y,23.,BRONZE,4.)
	for i in 10:
		var spoke=Vector2.from_angle(a+TAU*i/10.)
		var tip=axle+spoke*22.
		var rim=axle+spoke*17.
		ln(rim.x,rim.y,tip.x,tip.y,CREAM if i else MINT,3.4)
	peg(axle.x,axle.y,7.,FUSE)
	peg(pin.x,pin.y,4.8,AMBER)
	edge(grip.x-27.,grip.y-21.,59.,42.,8.,TINT,AMBER)
	peg(slider.x,slider.y,6.)
	for i in 3:ln(842.,grip.y-7.+7.*i,865.,grip.y-7.+7.*i,AMBER,2.2)

func cassette(d,b,t):
	var step=b.step
	var amt=d.blend("turnfilms")
	var center_=Vector2(556.,441.)
	var width_=531.
	var f=width_/689.
	var base=center_-Vector2(344.5,343.5)*f
	t.icon(6,center_,width_)
	var count=mini(7,floori(amt*7.+.0001))
	var level=base.y+179.*f+amt*218.
	var grip=Vector2(844.,level)
	feed_wheel(grip,amt)
	for j in 7:
		var x=base.x+(111.+72.*j)*f
		var y=base.y+398.*f
		var light=clampf(amt*7.-j,.0,1.)
		if light>.0:
			rect(x-19.,y-85.,40.,178.,fade(BACK,.87*light))
			var shade=fade(AMBER if j==PROOF_SLOT else LIT,light)
			if j==PROOF_SLOT:
				for r in [4.,10.,15.]:circle(x,y,r,shade,1.7)
			else:
				var height_=15.+j*3.
				var contour=PackedVector2Array([Vector2(x,y-height_),Vector2(x+12.,y-9.),Vector2(x+10.,y+21.),Vector2(x-11.,y+23.),Vector2(x-13.,y-6.),Vector2(x,y-height_)])
				path(contour,shade,1.71)
				ln(x,y-height_,x,y+34.,shade,1.29)
				for h in range(1+j%3):ln(x-10.,y+6.*h,x+9.,y+6.*h,shade,1.4)
			center(str(j+1),x-23.,y+71.,46.,18,shade,"mono")
		if step==1 and amt>.99:
			var k="aq:proofglass" if j==PROOF_SLOT else "aq:repairship"+str(j)
			if hit(k,x-25.,y-102.,51.,205.):corner(x-24.,y-92.,49.,186.,AMBER,10.,1.6)
		if step>1 and j==PROOF_SLOT:corner(x-24.,y-92.,49.,186.,AMBER,10.,2.)
	if step==0:
		hit("aq:slots",450.,214.,207.,77.)
		inspection_mark("aq:turnfilms",grip,42.,MINT,false)
		if amt<.8:sweep_arrow(grip+Vector2(57.,12.),Vector2(grip.x+57.,level+178.*(1.-amt)))
		center("已照读     %d / 7"%count,322.,723.,451.,19,OPAL,"bold")
	if step==2:
		# Write the conclusion on one of two blank slips below the reader.
		for i in 2:
			var x=188.+404.*i
			var q=["proofnone","refute"][i]
			edge(x,650.,365.,63.,11.,VELLUM,BRONZE)
			center(["认定从未检查","本柜未见七号底片"][i],x,690.,365.,21,INK,"bold")
			if hit("aq:"+q,x,650.,365.,63.):corner(x-3.,647.,371.,69.,MINT,13.)
	elif step>2:center("六艘别船    /    一次机校    /    另查备用仪",153.,723.,808.,20,LIT,"bold")

func voucher(d,b,t):
	var step=b.step
	var f=d.blend("feed")
	if step==0 or f<.97:
		var p=Vector2(564.,417.-45.*f)
		t.icon(7,p,491.)
		var axle=p+Vector2(-205.,-18.)
		var turn=f*PI*1.5
		circle(axle.x,axle.y,44.,BRONZE,3.)
		for j in 3:
			var a=axle+Vector2.from_angle(turn+j*TAU/3.)*39.
			ln(axle.x,axle.y,a.x,a.y,BRONZE,3.)
		peg(axle.x,axle.y,14.)
		if f>.01:
			edge(520.,p.y+108.,190.,142.*f+32.,5.,PULP,CELL)
			for j in int(6*f):ln(536.,p.y+131.+18.*j,697.,p.y+131.+18.*j,EMBOSS)
		if step==0:
			hit("aq:stampclaim",524.,257.,181.,100.)
			inspection_mark("aq:feed",axle,53.,MINT,false)
			sweep_arrow(axle+Vector2(-73.,-9.),axle+Vector2(-73.,157.))
		center("拒付通知附件",507.,537.,193.,20,INK,"bold")
		return
	edge(235.,248.,376.,414.,6.,EMBOSS,CELL)
	edge(239.,241.,371.,416.,11.,VELLUM,CELL)
	edge(601.,273.,322.,391.,12.,PULP,EMBOSS)
	for j in 15:disc(605.,293.+j*24.,4.,NIB)
	center("理赔回执",247.,313.,350.,23,NIB,"bold")
	center("已见领取人",249.,391.,347.,21,INK2)
	center("13:06",253.,458.,338.,38,CARDINAL,"mono")
	ln(281.,496.,566.,496.,CELL)
	center("市政厅    /    应急重印",246.,588.,349.,20,SEA,"bold")
	center("附页",615.,329.,290.,22,NIB,"bold")
	center("领取人签字",615.,414.,290.,20,INK2,"bold")
	ln(648.,476.,882.,476.,CELL,1.6)
	center("付款流水号",615.,557.,290.,20,INK2,"bold")
	ln(648.,612.,882.,612.,CELL,1.6)
	if step==1:
		hit("aq:notdate",268.,514.,311.,112.)
		if hit("aq:clockface",283.,400.,289.,86.):corner(283.,400.,289.,86.,SEA)
	if step==2:
		hit("aq:pretend",275.,358.,292.,138.)
		if hit("aq:signedby",632.,362.,264.,264.):corner(631.,362.,264.,265.,SEA)
	if step==3:
		hit("aq:ownerclaim",271.,278.,319.,211.)
		if hit("aq:terminal",268.,523.,315.,98.) or g.cfg.help:corner(268.,523.,315.,98.,SEA)
	if step>=2:ln(341.,471.,497.,471.,CARDINAL,2.3)
	if step>=3:corner(630.,368.,266.,259.,CARDINAL,14.)
	if step==4:ln(334.,597.,520.,597.,SEA,2.7)


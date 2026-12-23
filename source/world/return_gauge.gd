extends "res://world/assay_shared.gd"
# The 0.24 acquisition codes are kept as wire identifiers only.
# Two independent optical passes replace manual vernier readings.
const WAY=["returnsite","uncatch","shimAgain","gapAgain","mm2","repeatline3"]
const NOTES=[
	["回到最大处","找回刚才那张水签对应的垫脚。换个光位，看读数会不会变。","船头在上。忘了方位可以翻看首测原单。"],
	["换个光位","把右边的光点往上拖到第二个光位，或点它切换照明。","漆边反光，智核可能会把亮斑当成金属边缘。别挪船，也别动垫脚。"],
	["重取准线","还是前右。沿着甲板把光点向右拖到缝口下方。","甲板不动。用同一处做参照，才看得出换光之后哪条边在动。"],
	["再次取样","把光点向上拖过缝口。留意补漆处的亮斑。","即使两次取到同一条亮边，也要先排除它只是反光。"],
	["哪条是垫脚底边？","两张都是前右的同一个缝口。比一比甲板上方的两道亮线，点位置没变的那一道。","用甲板做参照。移动照明后，高光会沿漆面移动，金属下沿仍在缝的上方。"],
	["在水签上留一句话","船主说开工前四角都平。你手里这两张照片，能证明什么？","甲板在下方，缝口上方第一条不随光位移动的边才是垫脚下沿。两次都在事故后，照片没有拍到开工时的甲板。"]]
const COVER=Color("0c1837")
const POLISH=Color("fbcb87")
const AQUA=Color("aaffef")
const PADS=[Vector2(306.,229.),Vector2(1221.,225.),Vector2(1221.,777.),Vector2(306.,777.)]
const ART_SCALE=.826
const BOW=Vector2(-60.,50.)

func current(b):
	if b.get("tool")=="assay" and b.get("assay",{}).get("id")=="base" and b.get("step")==13:
		var j=b.assay.get("second",-1)
		if j>=0 and j<WAY.size():return j
	return -1

func valid(b):
	var a=b.assay
	if not a.has("second"):return true
	if a.id!="base" or not a.second is int or a.second<0 or a.second>WAY.size():return false
	if b.step<13 and a.second>0:return false
	if b.step>13 and a.second!=WAY.size():return false
	return true

func record(b):
	if b.assay.get("second")!=WAY.size() or b.step<13:return {}
	return {"seat":1,"tenth_mm":[23,23],"line":3,"reset":true,"release":true}

func possible(row):
	return row is Dictionary and row.get("seat")==1 and row.get("tenth_mm")==[23,23] and row.get("line")==3 and row.get("reset")==true and row.get("release")==true

func click(d,b,part):
	var stage=current(b)
	if stage<0:return false
	if part!=WAY[stage]:
		if part.begins_with("repeatline"):
			d.decline(part,"事故前的甲板没有留下原片。换光复测了两次，也只能证明今天的情况。" if part=="repeatline4" else "缝口的读数里没有吊起的货重和方向。要查谁加了货，去找当班司索。")
		elif part.begins_with("mm"):
			d.decline(part,"换光后这条亮纹往右挪了，离甲板也更远。金属下沿不会跟着光跑。" if part=="mm3" else "这条是甲板本身，用它做参照，再找上面不动的那一道。")
		elif part=="retained":
			d.decline(part,"这是首测用的左光位。换右侧的灯再照一次，才能看出漆边的反光。")
		elif part=="different":
			d.decline(part,"这处另有一条原数。按船头方向找缝隙最大的垫脚。")
		return true
	d.age=.0
	d.last=part
	b.assay.second+=1
	b.assay.explain=false
	d.transition=.48 if g.cfg.motion and stage in [1,2,3] else .0
	if stage==3:d.retreat=1.74 if g.cfg.motion else .0
	g.sound.fx(["pencil","reedlock","shift","feeclip","tick","nibmark1"][stage],.72)
	if stage==5:g.notify("前右垫脚   /   初测 2.3，复测 2.3 毫米")
	g.reset_focus()
	g.checkpoint()
	return true

func boards(dock,b,recheck):
	# Only the deck within arm's reach is in view. The rope continues past
	# the lower boundary. Its broken end belongs to a separate examination.
	var seen=dock.inspected(b)
	var area=Rect2(BOW,Vector2(1536.,920.)*ART_SCALE)
	image_part("bowplates21",Rect2(0.,0.,1536.,920.),area)
	gradient(0.,.0,1210.,240.,fade(BACK,.97),fade(BACK,.0))
	gradient(0.,667.,1210.,180.,fade(BACK,.0),fade(BACK,.96))
	var p=Vector2(565.,153.)
	edge(p.x-84.,p.y-42.,168.,62.,27.,fade(COVER,.9),POLISH)
	path([p+Vector2(-46.,3.),p+Vector2(-40.,-21.),p+Vector2(-32.,3.),p+Vector2(-40.,-1.),p+Vector2(-46.,3.)],POLISH,2.4)
	center("船头",p.x-25.,p.y-2.,80.,21,DAYLIGHT,"bold")
	for j in 4:
		var q=BOW+PADS[j]*ART_SCALE
		var side=-1. if j in [0,3] else 1.
		var vertical=-1. if j<2 else 1.
		var marker=q+Vector2(-side*19.,vertical*82.)
		var visited=j in seen and not recheck
		var id="aq:"+("returnsite" if j==1 else "different") if recheck else "aq:"+("samefoot" if visited else "foot"+str(j))
		var hot=hit(id,q.x-62.,q.y-61.,124.,125.)
		hit(id,marker.x-88.,marker.y-37.,176.,74.)
		var c=AQUA if visited or hot else DAYLIGHT
		var radius=52. if hot else 46.
		for k in 3:
			g.draw_arc(q,radius,2.*PI*k/3.-.5,2.*PI*k/3.+.73,19,fade(COVER,.8),5.,true)
			g.draw_arc(q,radius,2.*PI*k/3.-.5,2.*PI*k/3.+.73,19,c,2.,true)
		if visited:
			dock.measure_paper(marker,j,false,false,seen.find(j))
		else:
			edge(marker.x-68.,marker.y-20.,136.,42.,15.,fade(COVER,.93))
			center(dock.FROM_BOW[j],marker.x-65.,marker.y+9.,130.,21,c,"bold")
	if recheck:
		g.gauge.grip.badge(Vector2(545.,717.),"按原单，回到最大的一处",POLISH,22)
	else:
		hit("aq:clouds",388.,334.,358.,189.)
		g.gauge.grip.badge(Vector2(545.,717.),"朝着船头     /     已量 %d 处"%seen.size(),POLISH,20)

const DAYLIGHT=Color("fff5de")
func uncover(d,dock,b):
	var u=d.blend("uncatch")
	var y=425.-99.*u
	dock.bow(566.,198.)
	var src=Rect2(0.,0.,1536.,920.)
	var dst=Rect2(223.,257.,664.,397.)
	image_part("bowplates21",src,dst,Color("98bcde"))
	var foot=dst.position+PADS[1]*dst.size/src.size
	dia(foot.x,foot.y,15.,POLISH)
	var p=Vector2(164.,326.)
	var p2=Vector2(971.,y)
	var c1=fade(AQUA,.94-.88*u)
	var c2=fade(POLISH,.25+.74*u)
	for a in [[p,c1],[p2,c2]]:
		var v=a[0]
		var c=a[1]
		poly([v,foot+Vector2(0,-39.),foot+Vector2(0,39.)],fade(c,c.a*.24))
		ln(v.x,v.y,foot.x,foot.y,c,2.)
		disc(v.x,v.y,15.,COVER)
		disc(v.x,v.y,8.,c)
	circle(foot.x,foot.y,33.,DAYLIGHT,2.)
	edge(66.,489.,174.,49.,14.,COVER)
	center("首测光位",67.,521.,171.,20,AQUA,"bold")
	edge(884.,494.,177.,49.,14.,COVER)
	center("复测光位",886.,527.,174.,20,POLISH,"bold")
	hit("aq:retained",103.,268.,122.,121.)
	sweep_arrow(Vector2(1024.,425.),Vector2(1024.,326.),MINT)
	circle(971.,326.,19.,POLISH,2.2)
	inspection_mark("aq:uncatch",p2,46.,POLISH,false)
	center("前右   /   初测  %.1f mm"%(.1*dock.ORIGINAL[1]),180.,697.,754.,24,DAYLIGHT,"bold")

func decode(dock,b):
	var picking=current(b)==4
	var depth=.1*dock.ORIGINAL[1]
	var read_y=449. if picking else 353.
	var bottom=read_y+63.
	edge(298.,123.,520.,68.,12.,COVER)
	center("前右垫脚   /   同一缝口，两个光位",97.,169.,908.,26,DAYLIGHT,"heading")
	for k in 2:
		var x=118.+k*484.
		var lit=POLISH if k else AQUA
		var origin=x+64.+164.*k
		edge(x-7.,208.,411.,bottom-137.,19.,COVER,fade(lit,.6))
		center("右侧照明" if k else "左侧照明",x,248.,395.,20,lit,"bold")
		var mul=63./(depth*10.*2.1)
		var src=Rect2(484.,575.-(read_y-268.)/mul,397./mul,(read_y-268.)/mul)
		image_part("ballastfoot",src,Rect2(x,268.,397.,read_y-268.))
		image_part("ballastfoot",Rect2(484.,577.,397./mul,55./mul),Rect2(x,bottom,397.,55.))
		var shine=read_y-(66. if k else 117.) if picking else read_y-(36. if k else 63.)
		var glow=Vector2(origin,shine)
		for j in 4:
			ln(glow.x-39.,glow.y,glow.x+69.,glow.y,fade(CHALK,.93/(1.+j)),4.+3.*j)
		ln(x,bottom,x+397.,bottom,AQUA,3.3)
		ln(x+4.,read_y,x+393.,read_y,DAYLIGHT,3.1)
		for j in 9:
			var a=x+17.+j*45.
			ln(a,bottom+6.,a,bottom+14.,MINT,1.5)
		if picking:
			for region in [["mm3",glow.x-57.,shine-26.,148.,52.],["mm2",x+4.,read_y-27.,389.,54.],["mm1",x+4.,bottom-28.,389.,57.]]:
				if hit("aq:"+region[0],region[1],region[2],region[3],region[4]):
					corner(region[1],region[2],region[3],region[4],lit,11.)
		else:
			ln(x+77.,read_y,x+77.,bottom,lit,2.)
			ln(x+68.,read_y,x+86.,read_y,lit,5.)
			ln(x+68.,bottom,x+86.,bottom,lit,5.)
			center("%.1f mm"%depth,x+95.,read_y+41.,181.,24,lit,"mono")
	if picking:
		center("两张图里的青线都在甲板上。",142.,662.,838.,23,MINT,"bold")
		center("点任意一边的亮线，选出垫脚的下沿。",135.,700.,863.,22,DAYLIGHT)
	else:
		var options=[["repeatline4","开工前，这个角就已经翘起了。"],["repeatline3","今天在同一个缝口两次量到 2.3 毫米。"],["repeatline2","最后一趟一定超载了。"]]
		for k in options.size():
			var y=494.+73.*k
			var selected=hit("aq:"+options[k][0],138.,y,842.,69.)
			edge(138.,y,842.,69.,6.,Color("f1dfb9") if selected else Color("e4dcc4"))
			ln(167.,y+8.,167.,y+61.,Color("ad5e48"),2.)
			fit(options[k][1],193.,y+45.,761.,24,Color("182c43"),"bold")

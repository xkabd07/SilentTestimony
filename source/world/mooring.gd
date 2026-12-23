extends "res://world/assay_shared.gd"
# The July readout is preserved as tenths of a millimetre. Readings travel
# with their corner, never with input order, and never before the survey.
const KEYS=["base","rope","annual","box","meter","weld","plate","claim"]
const NAMES=["绞车垫脚","断缆","塑封原单","三角套口","七月九日原页","检修工票","领片柜","拒付通知附件"]
const ORIGINAL=[18,23,19,17]
const FROM_BOW=["前左","前右","右后","左后"]
const MARK=[Vector2(337,367),Vector2(801,367),Vector2(801,596),Vector2(337,596)]
const TAB=[Vector2(351,348),Vector2(790,348),Vector2(790,550),Vector2(351,550)]
const CELLS=[Rect2(14,79,692,558),Rect2(48,239,723,295),Rect2(829,81,540,570),Rect2(1452,109,694,542),Rect2(829,81,540,570),Rect2(12,41,701,647),Rect2(718,5,689,688),Rect2(1463,22,709,677)]
const PAIR=[Rect2(737,198,692,327),Rect2(1454,181,714,370)]
const COLORS=[Color("ffc16d"),Color("a6edff"),Color("f3daa0"),Color("ffccaf"),Color("abd9fc"),Color("ffcf8c"),Color("9ee6f9"),Color("ffcaab")]
const SLIPS=["留四角原页","记录断口两侧","封存年检项目","注明已交还","附七月九日原页","留施工后状态","附柜内结果","保留缺签附页"]
const BAND=Color("092441")
const NIGHT_INK=Color("091732")
const LEMON=Color("ffe5a3")
const GO=Color("6eeadb")
const OX=Color("bc5932")
const AMBER=Color("e8a553")
const BLUEBACK=Color("153857")
const PORT=Color("1f3853")
const PAPERCLIP=Color("975632")
const PINK=Color("ffc19d")
const GOLDEN=Color("fec460")
const BLUSH=Color("f9dbaf")

var claims
var reseat
func _init(owner_game):
	super(owner_game)
	claims=preload("res://world/claims.gd").new(g)
	reseat=preload("res://world/return_gauge.gd").new(g)

func glyph(i):
	if i>=5:return "dockpackets"
	return "dockspec" if i==0 else "tidalgrip"

func icon(i,point,side,turn=.0,tone=Color.WHITE):
	var src=CELLS[i]
	var size=src.size*(side/maxf(src.size.x,src.size.y))
	place(point,turn)
	image_part(glyph(i),src,Rect2(-size*.5,size),tone)
	restore()

func ferry(sec,r,sky=true):
	var q=fposmod(sec*.0134+.614,1.) if sky else fposmod(.36+sec*.0271,1.)
	var x=lerpf(1666.,917.,q) if sky else lerpf(974.,1375.,q)
	var y=154.+15.*sin(sec*.134) if sky else 287.+sin(sec*2.31)*.88
	var f=r.size.x/1859.
	var p=r.position+Vector2(x,y)*f
	var a=smoothstep(.0,.126,q)*(1.-smoothstep(.882,1.,q))
	var cell=PAIR[1 if sky else 0]
	var wh=cell.size*((87. if sky else 52.)*f/cell.size.x)
	if not sky:
		g.draw_line(p+Vector2(-75.,12.)*f,p+Vector2(6.,9.)*f,fade(SNOW,a*.67),1.42*f,true)
	image_part("dockspec",cell,Rect2(p-wh*.5,wh),fade(Color("b1cbef") if sky else Color("a2ceeb"),a))
	if sky and cos(sec*5.)>.68:disc(p.x-11.*f,p.y+13.*f,1.9*f,fade(PINK,a))

func room(r,sec):
	var f=r.size.x/1859.
	var s=g.s
	if not s.ev.has("box"):
		icon(3,r.position+Vector2(117.,476.)*f,86.*f,-.62)
	if not s.ev.has("annual"):
		icon(2,r.position+Vector2(1418.,433.)*f,128.*f,-.02)
	else:icon(2,r.position+Vector2(1418.,459.)*f,112.*f,.055,Color("dbd4cd"))
	for i in 2:
		var id_=["base","rope"][i]
		if not s.ev.has(id_):continue
		for j in (4 if i==0 else 1):
			var q=r.position+(Vector2(332.+79.*j,599.) if i==0 else Vector2(1088.,606.))*f
			place(q,-.076+j*.064,f)
			poly([Vector2(-22,6),Vector2(21,6),Vector2(14,-18),Vector2(-17,-18)],PULP)
			center("%.1f"%(.1*ORIGINAL[j]) if i==0 else "缆",-17.,.0,34.,14,TINT,"bold")
			restore()
	ferry(sec,r)
	ferry(sec,r,false)
	if g.cfg.motion:
		var a=r.position+Vector2(1087.,298.)*f
		for j in 6:
			var p=a+Vector2(j*36.+5.*cos(sec*1.2+j),4.*sin(sec*2.27+j))*f
			ln(p.x,p.y,p.x+24.*f,p.y,fade(LIT,.51+.31*cos(j*3.6+sec*1.4)),1.4)
		for i in range(3):
			var p=r.position+Vector2(1616.+8.*i,569.+4.*i)*f
			var rad=14.5*(1.+sin(sec*.52+float(i)*.97))
			g.draw_set_transform(p,.0,Vector2(1.,.184))
			circle(0.,.0,3.+rad*f,fade(BLUSH,.29-rad*.009),1.3*f)
			restore()

func inspected(b):
	# Persist only complete sweeps. An interrupted scan has no reading.
	var result=[]
	for turn in range(mini(4,int(b.step/3))):
		result.append(int(b.assay.observed[turn*3].right(1)))
	return result

func expected(b):
	var seen=inspected(b)
	if b.step>=12:return ""
	if b.step%3==0:
		for j in 4:
			if j not in seen:return "foot"+str(j)
		return ""
	var which=b.assay.observed[b.step-b.step%3].right(1)
	return ("shim" if b.step%3==1 else "gap")+which

func valid_pos(a,j):
	var part=a[j]
	if j%3==0:return part in ["foot0","foot1","foot2","foot3"]
	return part==("shim" if j%3==1 else "gap")+a[j-j%3].right(1)

func stored(b):
	var log=[]
	var seen=inspected(b)
	for i in seen:log.append({"seat":i,"tenth_mm":ORIGINAL[i]})
	return log

func from_page():
	var book=g.s.ledger.get("075",{}).get("base",{})
	var rows=book.get("station_mm",[])
	if rows.size()!=4:return []
	var seen=[]
	for row in rows:
		if not row is Dictionary:return []
		var seat=row.get("seat",-1)
		if seat not in [0,1,2,3] or seat in seen or row.get("tenth_mm",-1)!=ORIGINAL[seat]:return []
		seen.append(seat)
	return seen

func draw(d):
	var b=g.s.bag
	var k=d.key()
	var i=KEYS.find(k)
	var repeat=reseat.current(b)
	var shown_step=b.step-1 if i==0 and d.retreat>.0 and repeat<0 else b.step
	var reading=i==0 and shown_step<12 and shown_step%3!=0
	if repeat>=0:
		if repeat==0:
			rect(0,0,1600.,900.,BAND)
			reseat.boards(self,b,true)
		elif repeat in [2,3] or d.retreat>.0:
			measuring(d,b,shown_step,true)
		else:
			env("velvetslots",.055)
			if repeat==1:reseat.uncover(d,self,b)
			else:reseat.decode(self,b)
	elif reading:
		measuring(d,b,shown_step)
	else:
		env("velvetslots",.036)
		match i:
			0:survey(d,b)
			1:filament(d,b)
			2:jacket(d,b)
			3:work_roll(d,b)
			4:recall(d,b)
			5:claims.work(d,b,self)
			6:claims.cassette(d,b,self)
			7:claims.voucher(d,b,self)
	gradient(967.,87.,180.,694.,fade(BAND,.0),fade(BAND,.955),true)
	rect(1147.,87.,453.,694.,fade(BAND,.955))
	gradient(1098.,781.,502.,52.,fade(BAND,.92),fade(BACK,.0))
	gradient(1106.,77.,494.,10.,fade(BACK,.0),fade(BAND,.87))
	var p=1128.
	var num=d.ORDER[k].size()
	var progress=shown_step
	if i==0:
		num=12
		progress=4+repeat if repeat>=0 else shown_step%3 if shown_step<12 else (3 if shown_step==12 else shown_step-3)
		if d.retreat>.0:progress=7 if repeat>=0 else 2
	var c=COLORS[i]
	var info=reseat.NOTES[repeat] if repeat>=0 else d.NOTE[k][shown_step]
	if d.retreat>.0:
		info=["换向采样","原片和这一次的缝口都已保存。","接下来要排除随灯光移动的亮斑。"] if repeat>=0 else ["四角留样","智核在四个位置记录了缝口。","核对四张水签，再换个光位复测最大值。"]
	var note=g.stage.spot_from_id(k)
	fit(note.source,p,189.,336.,20,c,"bold")
	right("已核" if d.ready() else "%d/%d"%[progress+1,num],1452.,190.,79.,18,OPAL,"mono")
	for j in num:
		var x=p+404.*j/num
		ln(x,218.,x+404./num-5.,218.,c if j<progress else PAPER if j==progress else LINE,2.5)
	fit((FROM_BOW[int(b.assay.observed[shown_step-shown_step%3].right(1))]+"   ·   " if reading and d.retreat<=.0 else "")+info[0],p,273.,405.,30,PAPER,"heading")
	para(info[1],p,328.,404.,21,34,OPAL,"ui",4)
	ln(p,472.,1530.,472.,fade(LEMON,.46))
	if b.assay.explain:para(reseat.NOTES[5][2] if repeat in [4,5] else "首测原单  ·  头朝上\n前左 1.8 毫米    前右 2.3 毫米\n后左 1.7 毫米    后右 1.9 毫米" if repeat==0 else d.LEARN[k],p,515.,403.,19,31,LIT,"ui",6)
	else:para(info[2],p,515.,398.,21,33,c,"ui",5)
	if hit("aq:learn",p,693.,396.,61.) or b.assay.explain:ln(p,751.,1524.,751.,MINT,2.)
	dia(p+9.,722.,6.,c,b.assay.explain)
	fit("合上注释" if b.assay.explain else "翻看首测原单" if repeat==0 else "怎么排除反光" if repeat in [4,5] else ["智核怎样量窄缝","断口能告诉我们什么","合格章的范围","船上的干区","哪些时间能确认","工票与验收","领片次数和船只","签收与模板"][i],p+27.,729.,360.,20,MINT,"bold")
	if b.note=="":fit("记录已备好，归档后可继续走动。" if d.ready() else "点选物件或拖动检查。方向键选择，确认键可操作。",244.,844.,899.,19,PALE)

func bow(x,y):
	path([Vector2(x-12.,y+9.),Vector2(x,y-9.),Vector2(x+12.,y+9.)],LEMON,2.3)
	ln(x,y-5.,x,y+21.,LEMON,2.4)
	center("船头",x-43.,y+48.,86.,18,LEMON,"bold")

func measure_paper(q,i,wide=false,chosen=false,count=-1):
	var size=Vector2(199.,95.) if wide else Vector2(170.,79.)
	var tl=q-size*.5
	place(q,(i-2)*.015)
	var off=-size*.5
	edge(off.x+2.,off.y+4.,size.x,size.y,6.,BACK)
	edge(off.x,off.y,size.x,size.y,6.,MIST_A if chosen else VELLUM,BRONZE)
	if chosen:ln(off.x+4.,off.y+5.,off.x+4.,-off.y-4.,CARMINE_A,6.)
	ln(off.x+10.,off.y+34.,-off.x-11.,off.y+34.,CELL,1.1)
	fit(FROM_BOW[i],off.x+17.,off.y+26.,89.,18,CELL,"bold")
	if count>=0:right("第"+str(count+1)+"笔",off.x+66.,off.y+26.,size.x-80.,16,SEA,"bold")
	center("%.1f"%(.1*ORIGINAL[i]),off.x+1.,off.y+size.y-11.,size.x-37.,30 if wide else 26,NIB,"mono")
	right("mm",off.x+85.,off.y+size.y-13.,size.x-98.,16,TINT,"mono")
	restore()

const MIST_A=Color("ffe4a8")
const CARMINE_A=Color("b03933")

func survey(d,b):
	var seen=inspected(b)
	var step=b.step
	if step<12:
		reseat.boards(self,b,false)
		return
	if step<14:
		bow(567.,247.)
		for i in 4:
			var q=TAB[i]
			measure_paper(q,i,true,i==1 and step==13,seen.find(i))
			var id_="peak" if step==12 and i==1 else "floor" if step==13 and i==3 else ("falsepeak" if step==12 else "falsefloor")
			if hit("aq:"+id_,q.x-108.,q.y-53.,215.,108.):corner(q.x-106.,q.y-53.,213.,107.,MINT,15.)
		if step==13:
			path([TAB[1]+Vector2(-66.,60.),Vector2(574.,442.),Vector2(459.,442.)],BRONZE,1.8)
			center("前右复测    2.3  /  2.3  mm" if b.assay.get("second")==reseat.WAY.size() else "最大值     2.3",340.,482.,467.,20,CHALK,"bold")
		elif step==12:
			center("四角间隙    /    事后原位测量",229.,457.,688.,22,LEMON,"bold")
		if hit("aq:firsttwo",316.,642.,501.,51.):ln(330.,696.,805.,696.,MINT,2.2)
		center("前左与前右相差    0.5 mm",242.,678.,653.,20,OPAL,"bold")
		return
	if step==14:
		center("前右   /   孔边局部",319.,237.,517.,22,LEMON,"bold")
		var p=Vector2(559.,437.)
		edge(231.,279.,676.,334.,52.,PORT,BRONZE)
		edge(253.,295.,636.,297.,45.,Color("496289"),BAND)
		for i in 3:
			var dc=Color("d8b586") if i==2 else Color("6d8eac")
			var q=Vector2(292.,357.+i*75.)
			path([q,q+Vector2(28.,-6.),q+Vector2(94.,-11.)],dc,3.)
		g.draw_arc(p,115.,-2.1,3.947,95,BLUEBACK,24.,true)
		g.draw_arc(p,103.,1.74,5.94,79,BRONZE,6.,true)
		peg(p.x,p.y,87.,Color("567fa0"))
		var triangle=[]
		for i in 3:triangle.append(p+Vector2.from_angle(-PI*.5+i*TAU/3.)*58.)
		poly(triangle,PORT)
		outline(triangle,BLUSH,3.)
		g.draw_arc(p,130.,-.27,.63,31,CHALK,13.,true)
		var line=[Vector2(675,470),Vector2(703,463),Vector2(727,477),Vector2(749,468),Vector2(765,481),Vector2(802,469)]
		path(line,BACK,5.)
		path([Vector2(733,474),Vector2(749,453),Vector2(748,434)],BACK,2.)
		ln(676.,542.,803.,542.,MINT,2.)
		for j in 5:ln(676.+31.75*j,535.,676.+31.75*j,549.,MINT,1.8)
		center("4 cm",677.,575.,126.,18,CHALK,"mono")
		inspection_mark("aq:hairline",Vector2(742,470),72.,SUN,false)
		hit("aq:reach",470.,349.,167.,171.)
		center("前两角相差 0.5 mm        四角全距 0.6 mm",202.,671.,730.,21,CHALK,"bold")
	else:
		for i in 4:measure_paper(TAB[i]-Vector2(0.,13.),i,true,i in [1,3],seen.find(i))
		center("2.3  −  1.7  =  0.6 mm",265.,454.,606.,26,LEMON,"mono")
		ln(373.,424.,757.,424.,BRONZE,1.4)
		center("前右孔边    /    裂纹约四厘米",302.,644.,531.,22,CHALK,"bold")
		center("智核原片已留在本机    ·    等船主核对四张水签",145.,706.,836.,20,OPAL)

func measuring(d,b,shown_step,second=false):
	var stage=(1 if b.assay.get("second")==2 else 2) if second else shown_step%3
	var slot=shown_step-stage
	var j=1 if second else int(b.assay.observed[slot].right(1))
	if not second and d.retreat>.0 and d.last.begins_with("gap"):j=int(d.last.right(1))
	var raw=ORIGINAL[j]
	var slide="shimAgain" if second else "shim"+str(j)
	var rise="gapAgain" if second else "gap"+str(j)
	var x=d.blend(slide)
	var t=d.blend(rise)
	var closing=d.retreat>.0
	var scale_=1600./1672.
	var floor_=576.*scale_
	# Keep the steel profile rigid. The only thing the player moves
	# is an optical sampling line on the magnified side view.
	var gap=raw*2.1
	var y0=floor_-gap
	var scan_x=391.+174.*x
	var scan_y=floor_+34.-124.*t
	var lock_x=565.
	gradient(0.,.0,1600.,floor_,Color("6a97c8"),Color("fbe5c1"))
	rect(474.,y0-9.,1126.,gap+10.,Color("0c1627"))
	image_part("ballastfoot",Rect2(0,0,1672,575),Rect2(.0,1.-gap,1600.,575.*scale_))
	image_part("ballastfoot",Rect2(0,576,1672,365),Rect2(0.,floor_,1600.,900.-floor_))
	gradient(0.,0.,1600.,152.,fade(BACK,.95),fade(BACK,.0))
	gradient(0.,669.,1600.,231.,fade(BACK,.0),fade(BACK,.94))
	if j==1:
		path([Vector2(541.,y0-37.),Vector2(557.,y0-29.),Vector2(580.,y0-48.),Vector2(591.,y0-43.),Vector2(616.,y0-59.)],TINT,3.1)
		g.draw_arc(Vector2(719.,329.-gap),31.,-.12,.84,13,CHALK,5.,true)
	var rim=WARM25 if second else GO
	var origin=Vector2(256. if not second else 372.,513. if not second else 394.)
	# The short ochre flare belongs to one view only. Cross-light it
	# from the opposite side for the repeat reading at the marked corner.
	var cx=501. if not second else 635.
	if j==1:
		ln(cx,y0-21.,cx+47.,y0-21.,LEMON,4.2)
		ln(cx+47.,y0-21.,cx+69.,y0-21.,fade(LEMON,.61),2.6)
	var cursor_=Vector2(scan_x,floor_ if stage==1 else scan_y)
	var goal=Vector2(lock_x,floor_ if stage==1 else floor_-90.)
	var err=clampf(d.at.y-d.from.y,-95.,42.) if d.grabbed==slide else .0
	cursor_.y+=err
	var tail=Vector2(358.,floor_) if stage==1 else Vector2(lock_x,floor_+34.)
	poly([origin,cursor_-Vector2(37.,0.),cursor_+Vector2(37.,0.)],fade(rim,.16))
	ln(origin.x,origin.y,cursor_.x,cursor_.y,fade(rim,.75),2.)
	disc(origin.x,origin.y,9.,NIGHT_INK)
	disc(origin.x,origin.y,4.,rim)
	for side in [-1,1]:
		var u=Vector2(38.,0.)*side
		ln(cursor_.x,cursor_.y,cursor_.x+u.x,cursor_.y,fade(rim,.23),13.)
		ln(cursor_.x,cursor_.y,cursor_.x+u.x,cursor_.y,SNOW,3.)
	ln(236.,floor_,846.,floor_,fade(GO,.66),2.)
	if stage!=1 and scan_y<=floor_:
		ln(481.,floor_,850.,floor_,GO,3.6)
	if stage!=1 and scan_y<=y0:
		ln(485.,y0,849.,y0,rim,3.6)
		ln(781.,y0,781.,floor_,SNOW,1.6)
		ln(773.,y0,789.,y0,SNOW,4.)
		ln(773.,floor_,789.,floor_,SNOW,4.)
	else:
		var adj=Vector2(.0,63.) if stage==1 else Vector2(101.,0.)
		var track=tail+adj
		var stop=goal+adj
		ln(track.x,track.y,stop.x,stop.y,fade(NIGHT_INK,.89),8.)
		sweep_arrow(track,stop,rim)
	disc(cursor_.x,cursor_.y,13.,NIGHT_INK)
	circle(cursor_.x,cursor_.y,13.,rim,2.9)
	disc(cursor_.x,cursor_.y,6.,rim)
	# A looping preview stops as soon as the player takes the handle.
	if not closing and d.grabbed=="" and g.cfg.motion and d.age>.64:
		var q=fposmod(d.age-.64,2.55)
		var p=cursor_.lerp(goal,smoothstep(.0,1.54,q))
		var v=1.-smoothstep(1.58,2.27,q)
		circle(p.x,p.y,15.,fade(BAND,.82*v),6.)
		circle(p.x,p.y,13.,fade(SNOW,.97*v),3.)
	if not closing and stage==1:
		hit("aq:paintlip",481.,y0-95.,174.,82.)
		inspection_mark("aq:"+slide,cursor_,43.,SUN,false)
	elif not closing:
		hit("aq:zeroonly",219.,floor_-21.,190.,56.)
		inspection_mark("aq:"+rise,cursor_,40.,MINT,false)
	edge(86.,157.,363.,164.,24.,fade(BAND,.94),rim)
	center("津渡七号    /    "+FROM_BOW[j],105.,204.,321.,22,CHALK,"bold")
	ln(119.,223.,422.,223.,rim,1.5)
	center("换向照明    ·    前右复测" if second else "智核侧扫    ·    缝口放大",90.,255.,358.,19,OPAL,"bold")
	center("采样完成" if closing else ("向右取准线" if stage==1 else "向上扫过两条边"),90.,295.,358.,20,GO,"bold")
	var measured="双光位待比对" if second else "%.1f mm"%(.1*raw)
	var state="已取甲板" if stage==2 else "等待准线"
	if stage==2 and t>.98:state=measured
	fit("甲板    /    垫脚下沿",171.,675.,266.,22,CHALK,"bold")
	right(state,532.,675.,331.,24,LIT if closing else OPAL,"bold")
	ln(172.,700.,869.,700.,fade(rim,.66),1.8)
	if closing and not second:
		for n in 4:
			var k=(j+n)%4
			var a=smoothstep(.0,.22,1.36-d.retreat-.16*n)
			center(FROM_BOW[k]+"   %.1f"%(.1*ORIGINAL[k]),132.+195.*n,743.,186.,21,fade(SNOW,a),"bold")

const WARM25=Color("ffd488")
const ACCESS=[Rect2(7,24,723,684),Rect2(772,21,689,673),Rect2(1466,39,689,641)]

func accessory(i,p,side,a=.0):
	var src=ACCESS[i]
	var size=src.size*(side/maxf(src.size.x,src.size.y))
	place(p,a)
	image_part("brinebag",src,Rect2(-size*.5,size))
	restore()

func filament(d,b):
	var t=d.blend("grazing")
	var grip=Vector2(308.+209.*t,611.)
	var stage=b.step
	center("断口     /    距绞车三米",218.,229.,668.,24,CHALK,"heading")
	var pos=Vector2(547.,429.)
	var low=Vector2(810.,489.)
	var high=Vector2(816.,326.)
	icon(1,pos,798.)
	var notch=Vector2(303.+t*209.,605.)
	if t<.995:
		var edge_x=638.+402.*t
		poly([Vector2(edge_x,247.),Vector2(1021.,247.),Vector2(1021.,635.),Vector2(edge_x-126.,635.)],fade(BACK,.68*(1.-t)))
		ln(edge_x,251.,edge_x-126.,631.,fade(SNOW,.84*(1.-t)),2.3)
	if t>.3:
		for j in 3:
			var y=455.+14.*j
			path([Vector2(669.,y-12.),Vector2(731.,y),Vector2(856.-10.*j,y+13.)],fade(SNOW,(t-.3)*.86),2.)
	accessory(2,grip,163.,-.14+t*.2)
	if stage==0:
		inspection_mark("aq:grazing",grip,49.,MINT,false)
		sweep_arrow(grip+Vector2(78.,1.),grip+Vector2(249.,1.),LEMON)
		hit("aq:direct",660.,278.,273.,273.)
	if stage==1:
		inspection_mark("aq:curl",high,73.,SUN,false)
		hit("aq:fold",681.,429.,257.,116.)
	if stage==2:
		inspection_mark("aq:drawn",low,69.,MINT,false)
		hit("aq:braid",256.,366.,270.,110.)
	if stage>=2:
		ln(710.,291.,770.,303.,LEMON,1.7)
		fit("卷曲",620.,291.,89.,20,CHALK,"bold")
	if stage>=3:
		ln(770.,519.,710.,565.,GO,1.7)
		fit("延展亮带",608.,577.,128.,20,LIT,"bold")
	if stage==3:
		# This is the unsupported inference the player may wish to file.
		for i in 2:
			var x=174.+488.*i
			edge(x,629.,303.,59.,13.,VELLUM,AMBER)
			var id_="hold" if i==0 else "wearout"
			center("保留两侧形态" if i==0 else "认定已经超期",x,668.,303.,21,NIB,"bold")
			if hit("aq:"+id_,x,629.,303.,59.):corner(x-4.,625.,311.,67.,GO,11.)
	elif stage==4:stamp_oval(Vector2(841.,625.),"留",LEMON)

func jacket(d,b):
	var t=d.blend("rift")
	var stage=b.step
	icon(2,Vector2(555.,450.),538.)
	var ink=NIB
	center("缆绳年检单",356.,322.,409.,27,ink,"heading")
	ln(394.,349.,714.,349.,CELL,1.5)
	center("本体   ·   外套",372.,405.,344.,24,SEA,"bold")
	center("旧签序号已核对",365.,472.,374.,20,ink,"bold")
	center("合格",472.,551.,193.,25,CARMINE_A,"heading")
	if stage==0:
		var p=Vector2(692.,345.-118.*t)
		ln(p.x-68.,p.y+32.,p.x+95.,p.y-13.,fade(SNOW,.3),15.)
		ln(p.x-68.,p.y+32.,p.x+95.,p.y-13.,SNOW,2.)
		peg(p.x+109.,p.y-18.,12.,BRONZE)
		inspection_mark("aq:rift",p+Vector2(109.,-18.),45.,MINT,false)
		sweep_arrow(p+Vector2(149.,6.),p+Vector2(149.,-97.))
		hit("aq:printed",323.,351.,62.,189.)
	if stage==1:
		var q=Vector2(351.,608.)
		inspection_mark("aq:overlap",q,40.,MINT,false)
		hit("aq:inside",468.,492.,240.,102.)
	if stage>=2:
		ln(349.,607.,260.,572.,GO,1.8)
		fit("跨边",181.,571.,94.,19,LIT,"bold")
	if stage==2:
		hit("aq:validwinch",470.,502.,207.,75.)
		if hit("aq:scope",392.,361.,321.,78.) or g.cfg.help:corner(393.,361.,321.,78.,SEA,16.,2.)
	if stage==3:
		ln(424.,419.,661.,419.,SEA,2.)
		stamp_oval(Vector2(839.,610.),"录",GO)

func work_roll(d,b):
	var stage=b.step
	var t=d.blend("tools")
	var close=d.blend("return")
	if stage<2:
		var frame_x=262.+208.*t
		edge(177.,242.,784.,389.,37.,Color("18374b"),BRONZE)
		for n in range(40):
			var y=271.+8.55*n
			ln(205.,y,930.,y-3.,fade(OPAL,.052),1.4)
		ln(200.,474.,704.,474.,fade(BACK,.92),8.)
		ln(205.,471.,701.,471.,fade(OPAL,.37),1.62)
		ln(714.,261.,714.,478.,fade(BACK,.74),9.)
		icon(3,Vector2(439.,551.),337.,-.635)
		claims.other_tools()
		accessory(1,Vector2(827.,413.),219.,.12)
		# A dry elastic lip rides in the carrier rails. It retracts clear of the
		# actual tools, not across the fingers.
		if t<.995:
			var edge_=lerpf(911.,206.,t)
			edge(186.,238.,edge_-182.,402.,31.,SEA,EMBOSS)
			ln(209.,424.,edge_-9.,424.,BAND,13.)
			ln(210.,432.,edge_-9.,432.,LEMON,3.)
			var p=Vector2(frame_x,415.)
			peg(p.x,p.y,24.,AMBER)
			if stage==0:
				inspection_mark("aq:tools",p,53.,MINT,false)
				sweep_arrow(p+Vector2(46.,-52.),p+Vector2(205.,-52.))
				hit("aq:cover",354.,293.,502.,86.)
		if stage==1:
			hit("aq:otherhandle",207.,276.,507.,188.)
			inspection_mark("aq:redtail",Vector2(628.,543.),53.,SUN,false)
		center("干区     /    七件扳手    ·    一副备用手套",218.,693.,689.,20,PAPER,"bold")
		return
	accessory(0,Vector2(782.,460.),389.)
	var p=Vector2(378.+209.*close,417.-62.*sin(close*PI))
	if close<.997:
		icon(3,p,382.-108.*close,-.33-.60*close,fade(SNOW,1.-smoothstep(.8,1.,close)))
	if stage==2:
		inspection_mark("aq:return",p,78.,MINT,false)
		sweep_arrow(p+Vector2(47.,-29.),p+Vector2(232.,-63.))
		hit("aq:keepwrench",188.,546.,335.,71.)
		label_note("扣作事发时物证",188.,546.,335.,71.)
	else:
		center("已由家属取回",184.,416.,387.,27,CHALK,"heading")
		center("干区领物   ·   当面交还",177.,461.,399.,19,OPAL,"bold")
		stamp_oval(Vector2(378.,551.),"讫",LEMON)

func label_note(t,x,y,w,h):
	var p=[Vector2(x,y+13.),Vector2(x+17.,y),Vector2(x+w-14.,y+2.),Vector2(x+w,y+h-15.),Vector2(x+w-12.,y+h),Vector2(x+6.,y+h-3.)]
	poly(p,VELLUM)
	center(t,x,y+h*.5+8.,w,21,NIB,"bold")

func recall(d,b):
	var stage=b.step
	var t=d.blend("orient")
	var shift=d.blend("carry")
	var earlier=from_page()
	var caption="随卷原页    /    未附当次测量次序" if earlier.is_empty() else "你的测量次序    /    "+"  ›  ".join(earlier.map(func(n):return FROM_BOW[n]))
	var top=228.+139.*(1.-t)
	center("船头",401.,201.,322.,19,LEMON,"bold")
	var p=Vector2(563.,top)
	if t<.99:bow(564.,231.)
	edge(261.,top,598.,359.,24.,VELLUM,CELL)
	place(p)
	path([Vector2(-13.,35.),Vector2(.0,13.),Vector2(13.,35.)],NIB,2.)
	ln(0.,17.,.0,46.,NIB,2.7)
	restore()
	fit("七月九日     甲板测页",297.,top+36.,251.,20,NIB,"bold")
	right("津渡七号",622.,top+36.,190.,19,SEA,"bold")
	for i in 4:
		var q=Vector2(375.+(185. if i in [1,2] else .0),top+93.+(75. if i>1 else 0.))
		center(FROM_BOW[i],q.x-63.,q.y-3.,145.,18,CELL,"bold")
		center("%.1f mm"%(.1*ORIGINAL[i]),q.x-62.,q.y+25.,146.,21,INK,"mono")
		ln(q.x-57.,q.y+33.,q.x+80.,q.y+33.,EMBOSS)
	icon(1,Vector2(749.,top+134.),166.,-.3)
	ln(291.,top+224.,828.,top+224.,CELL)
	fit("孔缘补漆    /    细裂",306.,top+265.,363.,19,INK2,"bold")
	fit("在场签认     卢盛",586.,top+266.,252.,22,SEA,"bold")
	ln(609.,top+278.,781.,top+278.,SEA,1.42)
	var row=g.s.ledger.get("075",{}).get("base",{}).get("remeasure",{})
	var checked=not earlier.is_empty() and reseat.possible(row)
	txt("前右另测  2.3 mm" if checked else "施工记录另附",301.,top+324.,19,CELL,"bold")
	txt("侧录      /      事后",598.,top+324.,18,INK2,"bold")
	if stage==0:
		inspection_mark("aq:orient",Vector2(563.,top+22.),46.,SUN,false)
		sweep_arrow(Vector2(594.,top),Vector2(594.,top-111.))
		hit("aq:backwards",281.,top+243.,243.,99.)
		return
	var left=177.+171.*shift
	edge(left,591.,471.,61.,13.,PORT,BRONZE)
	peg(left+23.,621.,12.)
	for i in 4:
		var v=left+41.+103.*i
		var station=i if earlier.is_empty() else earlier[i]
		center(FROM_BOW[station],v,613.,95.,16,OPAL,"bold")
		center("%.1f"%(.1*ORIGINAL[station]),v,639.,95.,22,GO if stage>1 else CHALK,"mono")
		if i<3:ln(v+100.,604.,v+100.,639.,fade(OPAL,.43),1.3)
	if stage==1:
		inspection_mark("aq:carry",Vector2(left+26.,621.),39.,MINT,false)
		sweep_arrow(Vector2(left+31.,665.),Vector2(left+193.,665.))
		hit("aq:stale",296.,511.,236.,59.)
	if stage==2:
		if hit("aq:witness",578.,459.,224.,64.) or g.cfg.help:corner(575.,459.,238.,64.,SEA)
		hit("aq:signedall",296.,466.,247.,105.)
	if stage>=3:
		stamp_oval(Vector2(849.,479.),"录",CARMINE_A)
		if stage==3:
			if hit("aq:afterwork",577.,516.,232.,57.) or g.cfg.help:corner(577.,518.,233.,51.,SEA)
			hit("aq:beforework",296.,514.,226.,61.)
	center(caption,172.,700.,779.,18,OPAL,"bold")

func booth(r,sec):
	var f=r.size.x/1859.
	for i in 3:
		var seen=g.s.ev.has(["weld","plate","claim"][i])
		var where=[Vector2(240,417),Vector2(1230,497),Vector2(1601,500)][i]
		icon(5+i,r.position+where*f,[123.,147.,117.][i]*f,(-.044 if i==0 else .0),Color("c4c6c4") if seen else Color.WHITE)
	var p=r.position+Vector2(722.,449.)*f
	var folded=g.s.ev.has("meter")
	place(p,-.034,f)
	edge(-96.,-31.,191.,73.,8.,PULP,CELL)
	ln(-2.,-29.,-2.,39.,EMBOSS,1.5)
	for i in 4:
		var x=-76.+i*41.
		ln(x,-9.,x+25.,-9.,TINT,1.6)
		ln(x,-1.,x+23.,-1.,EMBOSS,1.6)
	if folded:
		image_part("gauge",g.gauge.IMAGE_CLOSED,Rect2(-45.,-21.,90.,31.))
	restore()
	if g.cfg.motion:
		var light=r.position+Vector2(1141.+fposmod(sec*34.,160.),481.)*f
		ln(light.x,light.y,light.x,light.y+65.*f,fade(MINT,.42),4.)
	var d=r.position+Vector2(198.,229.)*f
	var radius=93.*f
	var needle=Vector2.from_angle(sec*.11-1.74)*radius
	g.draw_line(d,d+needle,CELL,3.7*f,true)
	g.draw_line(d,d+needle,LEMON,1.64*f,true)
	peg(d.x,d.y,8.*f)



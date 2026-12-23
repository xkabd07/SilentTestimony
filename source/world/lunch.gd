extends "res://ui/ink.gd"
# The scene, appointment map and measuring lens share original prop plates.
# Placement in the station is authored in the 1859 x 846 plate's coordinates.
const STATION=Vector2(1859,846)
const ITEMS=[
	["lunchcase",0,419.,537.,127.],
	["lunchcase",1,650.,552.,103.],
	["lunchcase",2,781.,541.,119.],
	["stitchproof",1,889.,692.,51.],
	["stitchproof",0,1428.,481.,86.]
]
const NAVY=Color("0c1735")
const COPPER=Color("f0b25d")
const LACQUER=Color("9f3b31")
const SURFACE=Color("1f4461")
const SEA=Color("93ece0")
var regions
var problem=""
var tick=.0
var loupe=false
func _init(owner_game):
	super(owner_game)
	regions=g.files.read_json("res://data/stands.json")
func reset():
	loupe=false
	tick=.0
	problem=""

func cut(id,n):
	if id=="xuworkarm":return Rect2(0,0,2172,724)
	var m=regions[id][n]
	return Rect2(m[0],m[1],m[2],m[3])

func layer(r,shade=Color.WHITE,viewport=Rect2()):
	# An item is shown on the contact map using the same crop as its shelf.
	# The glove is worn by the owner and has no world pickup.
	var scale_=r.size/STATION
	for item in ITEMS:
		var src=cut(item[0],item[1])
		var sz=src.size*(item[4]/src.size.x)
		var t=Rect2(r.position+(Vector2(item[2],item[3])-sz*Vector2(.5,1.))*scale_,sz*scale_)
		var intersect=t.intersection(viewport) if viewport.has_area() else t
		if not intersect.has_area():continue
		var region=Rect2(src.position+(intersect.position-t.position)*src.size/t.size,intersect.size*src.size/t.size)
		if not viewport.has_area():
			image_part(item[0],region,Rect2(intersect.position+scale_*Vector2(4,5),intersect.size),fade(NAVY,.39))
		image_part(item[0],region,intersect,shade)
	if viewport.has_area() or not g.cfg.motion:return
	# Condensation rises from the water nest's spout, never from a sealed meal.
	for j in 3:
		var p=fposmod(g.time*.42+.33*j,1.)
		var curve=PackedVector2Array()
		for i in 16:
			var t=p+i*.012
			var x=232.+11.*sin(t*8.+j*.78)+16.*p
			curve.append(r.position+Vector2(x,430.-83.*t)*scale_)
		g.draw_polyline(curve,fade(PAPER,.20*sin(PI*p)),(1.+p*6.)*scale_.x,true)
	var shine=.5+.5*sin(g.time*1.6)
	var pt=r.position+scale_*Vector2(904,682)
	for i in 2:
		var v=Vector2(2.+4.*shine,0.).rotated(i*PI*.5-.3)*scale_
		g.draw_line(pt-v,pt+v,fade(PAPER,shine*.62),1.4,true)

func clipped(src,area,tint_):
	var sz=STATION*area.size/src.size
	layer(Rect2(area.position-src.position*area.size/src.size,sz),tint_,area)

func special():
	return g.s.get("partner",{}).get("src","")=="001"

func x0(q):
	return 216. if q.kind=="box" else 168. if q.kind=="foil" else 247.
func pitch(q):
	return 46. if q.kind=="box" else 59. if q.kind=="foil" else 51.
func xat(q,num):
	return x0(q)+pitch(q)*num

# Two points in an illustration determine the scale. One isotropic transform.
# Source coordinates are measured in the original 2172 x 724 sprite strip.
# Glove clearance uses the upper envelope *of the sample profile* below.
func model(q,m):
	match q.kind:
		"box": return ["lunchcase",0,169.,561.,2.,11.,325.,321.]
		"bar":
			if m.index==0:return ["lunchcase",1,827.,1346.,0.,8.,606.,590.]
			return ["lunchcase",2,1546.,2062.,0.,9.,606.,590.]
		"strap":return ["stitchproof",0,110.,640.,0.,9.,510.,547.]
		"foil":return ["stitchproof",1,778.,1396.,2.,10.,298.,353.]
	return ["xuworkarm",0,0.,2148.,0.,8.,139.,456.]

func shape(q,m):
	var e=model(q,m)
	var r=cut(e[0],e[1])
	var z=(xat(q,e[5])-xat(q,e[4]))/(e[3]-e[2])
	var point=Vector2(xat(q,e[4]),e[7])
	if q.kind=="glove":
		z=176./495.
		point.x=-8.
	return Rect2(point+(r.position-Vector2(e[2],e[6]))*z,r.size*z)

func feature(q,m,x,y):
	var e=model(q,m)
	var t=shape(q,m)
	var src=cut(e[0],e[1])
	return t.position+(Vector2(x,y)-src.position)*t.size/src.size

# Action labels use surface names for keyboard navigation. Wrong contact leaves
# the object untouched. A resumed old reading keeps every already observed mark.
func required(m):
	if m.stamps.size()>=2:return ""
	var q=m.tasks[m.index]
	if m.get("support",0)&(1<<int(m.index)):return ""
	match q.kind:
		"box":return "stripe" if m.index==0 else ""
		"bar":return "clip" if m.index==0 else "peg"
		"foil":return "shade" if m.index==0 else ""
		"strap":return "stitch"
		"glove":return "sample"
	return ""
const TRAPS={"stripe":"release","clip":"pad","peg":"tab","shade":"tip","stitch":"knot","sample":"thumb"}
const TIPS={
	"stripe":"老许只同意量盒盖。找出标明正面的一道白漆，轻触它，别开盖。",
	"clip":"这根黄梁补过。找到肩头的补夹，借光辨一辨它缺了什么。",
	"peg":"灰梁还在架上。以圆插端为零位，先将它认出来。",
	"shade":"锡片留在拾取膜里。打开下方的透光片，别碰断口。",
	"stitch":"沿白线检查两头。轻点带两个手缝眼的扁舌，把这一端留在零位。",
	"sample":"手套不能脱。把薄样卡放到老许手边的托面上，让他自己试握。"
}
const CAUTION={
	"release":"红扣是泄汽口。动了它，两个饼就凉了。找盒边那道白线。",
	"pad":"握垫只有旧污。沿黄梁往右看，银色的双卷边才是后补的。",
	"tab":"这端宽而扁。先把另一侧的圆端当作起点，保留架上的朝向。",
	"tip":"锡边会划破拾取膜。换个办法，从下面照亮。",
	"knot":"这是拧成圆头的绳结。另一头有针脚，才是原来的扁舌。",
	"thumb":"别替他掰手指。让卡沿托面滑过去就好。"
}
const DETAIL={
	"stripe":"白漆朝身前。左边这道扁槽沾着薄油，保留原状。",
	"clip":"双卷补夹上有个月牙缺口。斜绿线在断缘截住了。",
	"peg":"圆端在左，扁端在右。现在读的是架上的朝向。",
	"shade":"光从膜下透过来。狭缝只负责找边，不给出实物长度。",
	"stitch":"两个缝眼完整。白线在上，另一端收成圆头。",
	"sample":"手指停在平时握物的姿势。贴着指节的最高点读就好。"
}
func datum_key(q,m):
	match q.kind:
		"box":return "stripe"
		"bar":return "clip" if m.index==0 else "peg"
		"foil":return "shade"
		"strap":return "stitch"
	return "sample"

func endpoints(q,m):
	match q.kind:
		"box":return [feature(q,m,357.,562.),feature(q,m,680.,429.)]
		"bar":
			if m.index==0:return [feature(q,m,1360.,282.),feature(q,m,1098.,143.)]
			return [feature(q,m,1546.,606.),feature(q,m,2062.,606.)]
		"foil":return [Vector2(505,598),feature(q,m,1388.,300.)]
		"strap":return [feature(q,m,110.,510.),feature(q,m,638.,534.)]
	return [Vector2(287,635),feature(q,m,1860.,213.)]

func probe(id,m):
	if not id.begins_with("seat:"):return false
	var which=id.get_slice(":",1)
	var wanted=required(m)
	if wanted=="":return true
	if which==wanted:
		m.support=int(m.get("support",0))|(1<<int(m.index))
		problem=""
		tick=.0
		g.sound.fx("paper" if wanted in ["sample","stitch"] else "focus" if wanted=="shade" else "tick",.72)
		g.reset_focus()
		g.checkpoint()
	elif which==TRAPS[wanted]:
		problem=CAUTION[which]
		g.sound.fx("paper",.43,.71)
		m.attempts+=1
	return true


func respond(q,m):
	if q.kind=="glove":
		return "卡边会压进手套。把净空再放一点。" if m.cursor<q.aim else "上面还透着空。找不压手套的最小值。"
	if q.kind=="box" and m.index==1 and m.cursor==m.stamps[0]:
		return "这里是已经留下的扁槽中心。另一端有个圆孔。"
	if q.kind=="foil":
		return "斜绿线还没到尖端。光缝要穿过断缘。" if m.index==0 else "找两个相连的小卷。它们从同一侧开始。"
	var more="向右" if m.cursor<q.aim else "向左"
	return "对准插端的中心。量到外壳会多算半个端头。" if m.attempts<2 and q.kind in ["bar","strap"] else "沿投影"+more+"挪一点，试着让两边留出一样宽的空隙。"

func mark(pt,id):
	var chosen=hit("seat:"+id,pt.x-45,pt.y-44,90,88)
	var c=SUN if chosen else PAPER
	var r=32.+(sin(g.time*4.)*2. if g.cfg.motion else .0)
	for j in 4:
		var ang=PI*.5*j
		g.draw_arc(pt,r,ang+.12,ang+1.16,13,fade(NAVY,.81),5,true)
		g.draw_arc(pt,r,ang+.12,ang+1.16,13,c,2.05,true)
	if chosen:circle(pt.x,pt.y,r+6,fade(c,.72),1.2)

func loupe_at(q,m,pt):
	var e=model(q,m)
	var r=shape(q,m)
	var a=cut(e[0],e[1])
	var where=(pt-r.position)/r.size
	var close=q.kind=="bar" and m.index==0
	var centre=Vector2(850 if pt.x<525 else 161,360.)
	var radius=112. if close else 94.
	var z=2.15
	var at=a.position+where*a.size
	var sw=a.size.x/r.size.x*radius/z
	# Radial UV fan, clamped to the current cel. Prevent sampling any other prop.
	var pos=PackedVector2Array([centre])
	var uv=PackedVector2Array([at/g.tex(e[0]).get_size()])
	var tex=g.tex(e[0])
	var limit=minf(sw,minf(minf(at.x-a.position.x,a.end.x-at.x),minf(at.y-a.position.y,a.end.y-at.y)))
	var local=at.clamp(a.position+Vector2.ONE*sw,a.end-Vector2.ONE*sw)
	if sw*2.>minf(a.size.x,a.size.y):return
	uv[0]=local/tex.get_size()
	var offset=pt+(local-at)*r.size/a.size
	if close:
		tex=g.tex("doublefold")
		local=Vector2(843,488)
		sw=372.
		offset=pt
	g.draw_line(offset,centre,fade(PALE,.72),1.55,true)
	disc(centre.x,centre.y,radius+9,NAVY)
	disc(centre.x,centre.y,radius,SURFACE)
	for i in range(65):
		var p=Vector2.from_angle(i*TAU/64.)
		pos.append(centre+p*radius)
		uv.append((local+p*sw)/tex.get_size())
	# Convex rim, with an exact source to view mapping.
	pos.remove_at(0)
	uv.remove_at(0)
	pos.remove_at(pos.size()-1)
	uv.remove_at(uv.size()-1)
	g.draw_polygon(pos,PackedColorArray([Color.WHITE]),uv,tex)
	circle(centre.x,centre.y,radius+2,PALE,3.)
	circle(centre.x,centre.y,radius+6,COPPER,1.2)
	circle(pt.x,pt.y,maxf(12.,minf(27.,limit)),SUN,1.6)
	disc(centre.x,centre.y+radius+4,6,SUN)

func outline(pt,c):
	circle(pt.x,pt.y,11,NAVY,4.)
	circle(pt.x,pt.y,11,c,2.)
	disc(pt.x,pt.y,2,c)

func carrier(q,m,w,ready):
	var first=g.s.partner.actor=="b"
	var x=xat(q,w.head)
	var l=x0(q)
	var r=xat(q,q.high)
	var z=clampf(tick*3.1,0.,1.) if g.cfg.motion else 1.
	var span=r-l
	var mid=(l+r)*.5
	var tone=SEA if ready else SUN
	var y=695.
	# Light reflected by the closed lip, or a pair of planted ivory feet.
	var backlit=q.kind=="foil"
	if backlit:
		ln(l-9,y,r+9,y,fade(SEA,.62),1.4)
		image_part("warptape",cut("warptape",2),Rect2(x-75,531,150,110))
	elif not first:
		# A tape is held taut over a straight baseline. The leather winding has
		# a fixed outlet, and extends only to the observer's chosen reading.
		ln(l-16,y,r+13,y,fade(PAPER,.26),1.)
		ln(l-9,y,x,y,NAVY,26.)
		ln(l-8,y,x,y,LACQUER,21.)
		ln(l-7,y-9,x,y-9,Color("eb8c62"),1.3)
		ln(l-7,y+8,x,y+8,Color("632620"),1.5)
		image_part("warptape",cut("warptape",0),Rect2(l-126,y-47,132,90))
	else:
		# Projected division of the same folding comparator. The fixed toe
		# distance is independent from the movable line inside the grating.
		var mount=mid
		ln(l-15,y+3,r+15,y+3,fade(NAVY,.85),18.)
		ln(l-15,y,r+15,y,Color("abc8d2"),6.)
		ln(l-15,y-2,r+15,y-2,PAPER,2.)
		g.gauge.shell(mount,y-72.,.0,.0,.0,z,.65)
		var xx=mount+(w.head/float(q.high)-.5)*137.
		for k in range(-12,13):
			var at=mount+k*5.35
			var h=9.-3.*pow(float(k)/12.,2.)
			ln(at,y-72.-h,at,y-72.+h,fade(SKY_TINT,.62),.8)
			var moved=at+(at-xx)*.044
			ln(moved,y-72.-h,moved,y-72.+h,fade(NAVY,.84),1.)
		dia(xx,y-72.,5.,tone)
	for k in range(int(q.high)+1):
		var u=xat(q,k)
		var c=PALE if backlit or first or u<=x+.1 else DIM
		if not backlit and not first and u<=x+.1:ln(u,y-6,u,y+5,COPPER,2.)
		dia(u,y+1,3 if k%3 else 4.5,SEA if backlit else NAVY if first else COPPER)
		if k%3==0 or k==m.cursor:center(str(k),u-21,y+35,42,18,tone if k==m.cursor else c,"mono")
	if not first and not backlit:
		image_part("warptape",cut("warptape",1),Rect2(x-20,y-30,40,63))
	var fixed=-1.
	if q.kind in ["bar","strap"]: fixed=l
	elif q.kind=="box" and m.index==1:fixed=xat(q,m.stamps[0])
	var ground=model(q,m)[7]
	if fixed>0.:
		ln(fixed,ground,fixed,y+4,fade(SEA,.82),2.)
		outline(Vector2(fixed,ground),SEA)
	if q.kind=="box":
		# The two ports lie in the same plane. Only their difference is useful.
		if m.index==1:
			ln(fixed,224,x,224,fade(NAVY,.86),6.)
			ln(fixed,224,x,224,SEA,2.)
			var s=str(int(absf(m.stamps[0]-m.cursor)))+" cm"
			centre_note(Vector2((x+fixed)*.5,224),s,100)
	if q.kind=="bar":
		var inside=feature(q,m,1090.,205.) if m.index==0 else feature(q,m,1808.,411.)
		var stop=feature(q,m,1090.,549.) if m.index==0 else feature(q,m,1808.,549.)
		var px=inside.x
		ln(px,inside.y,px,stop.y,fade(SEA,.95),1.5)
		for sy in [inside.y,stop.y]:ln(px-11,sy,px+11,sy,SEA,2.)
		centre_note(Vector2(px,(inside.y+stop.y)*.5),("5 cm" if m.index==0 else "3 cm"),91)
	if q.kind!="foil":
		var top=ground-54
		rect(x-6,top,12,y-top,fade(LIT,.10))
		ln(x,top,x,y,fade(NAVY,.72),4.)
		ln(x,top,x,y,tone,1.35)
		outline(Vector2(x,ground),tone)
		dia(x,top,7,tone)
	else:
		# Light through the slit, not a ruler pressed onto a fragile edge.
		rect(x-7,292,14,239,fade(PAPER,.28))
		ln(x,256,x,y,tone,1.35)
		ln(x,532,x,642,NAVY,1.3)
		for yy in [284.,495.]:dia(x,yy,5,tone)
		if ready:
			var mark_pt=feature(q,m,1390.,300.) if m.index==0 else feature(q,m,792.,380.)
			loupe_at(q,m,mark_pt)
	if first:dia(x,y,7,tone)
	if first or x>l+12:circle(x,y,14,tone,1.5)
const SKY_TINT=Color("a0cbe0")
func centre_note(p,content,width):
	var h=17.
	poly([p+Vector2(-width*.5,0),p+Vector2(-width*.5+11.,-h),p+Vector2(width*.5-11.,-h),p+Vector2(width*.5,0),p+Vector2(width*.5-11.,h),p+Vector2(-width*.5+11.,h)],fade(NAVY,.91))
	center(content,p.x-width*.5,p.y+6.,width,18,SEA,"mono")

func slot(q,m,w,ready):
	# He holds his own pose. The solid card stays beside the hand, only
	# its optical projection can overlap the drawn silhouette.
	var y=w.value_to_y(w.head)
	var invalid=y>457.
	var c=SEA if ready else RED if invalid else SUN
	var base=Vector2(1,632)
	ln(base.x,base.y,824.,base.y,PAPER,3.4)
	poly([Vector2(232,635),Vector2(265,629),Vector2(332,629),Vector2(315,641),Vector2(244,641)],Color("d5b177"))
	if not ready and required(m)!="":return
	ln(813,280,813,632,MINT,1.6)
	for k in 9:
		var yy=w.value_to_y(k)
		ln(803,yy,824,yy,PALE,1.6)
		right(str(k),820,yy+7,35,17,PAPER,"mono")
	poly([Vector2(274,y-13),Vector2(300,y-32),Vector2(334,y-32),Vector2(356,y),Vector2(285,y)],PAPER)
	dia(306,y-15,8,COPPER)
	rect(355,y-5,460,5,fade(c,.25))
	ln(330,y,815,y,c,2.1)
	disc(813,y,10,NAVY)
	circle(813,y,8,c,2.)
	dia(813,y,3,c)
	if invalid:centre_note(Vector2(553,333),"投影压到指节",176)
	elif not ready and y<450.:centre_note(Vector2(551,400),"仍有空隙",148)
	else:centre_note(Vector2(552,399),"与指节齐平",175)

func draw(w):
	var m=w.meter()
	var q=w.task()
	var p=g.s.partner
	var e=g.partners.site()
	var actor=g.partners.TEAM[p.actor]
	var color=g.partners.SHADE[p.actor]
	var ready=w.ready()
	var wait_for=required(m)
	var holding=wait_for!=""
	var primary=datum_key(q,m)
	var verts=q.kind=="glove"
	var info=model(q,m)
	var r=shape(q,m)
	var pic=info[0]
	var src=cut(pic,info[1])
	var bearing=endpoints(q,m)
	draw_tex("lunchmat",0,0,W,H)
	gradient(736,0,427,H,fade(NAVY,.0),fade(NAVY,.96),true)
	rect(1163,0,W-1163,H,fade(NAVY,.96))
	gradient(0,0,W,188,fade(NAVY,.76),fade(NAVY,0.))
	gradient(0,748,W,152,fade(NAVY,.0),fade(NAVY,.9))
	var foil=q.kind=="foil"
	if foil:
		# Only the light is touched, beneath a sealed evidence film.
		var strength=.08 if holding else .95
		var bezel=[Vector2(170,274),Vector2(839,274),Vector2(914,350),Vector2(914,483),Vector2(841,554),Vector2(196,554),Vector2(126,484),Vector2(126,322)]
		poly(bezel,NAVY)
		g.draw_polyline(PackedVector2Array(bezel+[bezel[0]]),PALE,2.1,true)
		var glass=[]
		for v in bezel:glass.append(v.lerp(Vector2(522,425),.09))
		poly(glass,Color("1d4361").lerp(Color("c4efef"),strength))
		g.draw_line(Vector2(287,297),Vector2(205,476),fade(PAPER,.26),7.,true)
		if holding:
			poly([Vector2(439,588),Vector2(471,572),Vector2(551,572),Vector2(579,588),Vector2(541,611),Vector2(476,611)],PAPER)
			dia(505,588,12,COPPER)
	# The borrowed strap and holder never move relative to their empty slots.
	image_part(pic,src,Rect2(r.position+Vector2(7,10),r.size),fade(NAVY,.36))
	image_part(pic,src,r,Color("849da4") if foil and holding else Color.WHITE)
	if verts:slot(q,m,w,ready)
	if holding:
		for i in 2:
			mark(bearing[i],wait_for if i==0 else TRAPS[wait_for])
		if over("seat:"+wait_for) and primary not in ["sample","shade","stripe"]:loupe_at(q,m,bearing[0])
	elif not verts:
		carrier(q,m,w,ready)
		if primary in ["clip","stitch"]:
			if ready or tick<3.3 or loupe or g.mouse.distance_to(bearing[0])<61.:loupe_at(q,m,bearing[0])
			else:outline(bearing[0],COPPER)
	if not holding and not ready:
		hit("ws_slide",104,201,854,549)
		pill("ws_minus","−",169,766,58,51,false,true,26)
		pill("ws_plus","＋",444,766,58,51,false,true,25)
	if not holding:
		var read=w.reading(q,m.cursor) if q.unit!="" else "第 "+str(int(m.cursor))+" 格"
		center(read,233,802,204,26,SUN,"bold")
		if ready:fit("两次观察已齐，可点右侧记录回看。",544,800,425,19,MINT)
		else:fit(("上下拖卡边" if verts else "横拖狭缝" if foil else "沿槽横拖")+"   /   ←  →  微调",546,800,419,18,PAPER)
	else:
		centre_note(Vector2(510,742),"轻触物件上的一处标记",292)
	centre_note(Vector2(197,149),e.place.get_slice(" · ",1),192)
	txt("SPLIT SHIFT    /    0"+str(p[p.actor]+1),1073,141,17,color,"mono")
	fit(e.item,1069,196,432,36,PAPER,"heading")
	var tool="透光片" if foil else "薄样卡" if verts else "折足比对尺" if p.actor=="b" else "皮刻带"
	fit(actor+"   ·   "+tool,1074,237,420,21,color,"bold")
	ln(1075,263,1513,263,fade(PALE,.24),1.)
	for i in 2:
		var y=309.+68.*i
		var staged=m.tasks[i]
		var checked=i<m.stamps.size()
		var active=m.index==i
		var hot=hit("ws_view:"+str(i),1068,y-40,445,66,ready)
		var c=SUN if active else PALE if hot or checked else DIM
		if active:dia(1084,y-6,6.,c)
		fit(staged.title,1104,y,221,22,c,"bold")
		var taken=w.reading(staged,m.stamps[i]) if checked and staged.unit!="" else ("第 "+str(m.stamps[i])+" 格") if checked else "定位" if active and holding else "照读" if active else "待查"
		right(taken,1330,y,183,19,c,"bold")
	ln(1075,411,1513,411,fade(PALE,.24),1.)
	var cap="现场记录" if ready else "先看实物" if holding else "复核" if m.index else "读数"
	txt(cap,1075,464,20,color,"bold")
	var error=problem if holding else respond(q,m) if w.fade_fail>.0 and not ready else ""
	var lead=e.note if ready else TIPS[wait_for] if holding else q.lead
	para(lead,1075,510,435,23,34,PAPER,"ui",7)
	if not ready:
		var aside=error if error!="" else DETAIL[primary] if not holding else "手柄或键盘可切换高亮处，再确认。"
		para(aside,1075,647,434,20,30,RED if error!="" else DIM,"ui",4)
	if ready:
		var past=g.s.ev.has("split_"+p.src+"_"+p.actor)
		pill("accept_record","回到手记     ›" if past else "收好记录     ›",1072,763,440,66,true,true,22)
	elif not holding:
		pill("read_scale","记下这一处    ›",1072,763,440,66,true,true,22)
	else:fit("选择落点后再读数",1075,802,432,20,PALE,"bold")


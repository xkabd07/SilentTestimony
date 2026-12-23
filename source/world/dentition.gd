extends "res://world/binder.gd"
# An FDI chart represents a patient facing the reader. No surface can be used
# as a timestamp. A date enters the result only with an independently sealed log.
const NAMES=["中切牙","侧切牙","尖牙","第一前磨牙","第二前磨牙","第一磨牙","第二磨牙","第三磨牙"]
const SHAPE=[Vector2(49,0),Vector2(136,22),Vector2(208,66),Vector2(260,124),Vector2(294,197),Vector2(311,285),Vector2(307,382),Vector2(284,470)]
const SIZE=[Vector2(43,32),Vector2(36,29),Vector2(38,34),Vector2(35,38),Vector2(36,42),Vector2(48,50),Vector2(46,49),Vector2(38,42)]
const ANGLE=[.13,.40,.77,1.1,1.27,1.48,1.73,1.86]
const DECK=Rect2(48,65,838,750)
const PHOTO=Rect2(58,196,961,541)
const JOINTS=[Vector2(.547,.402),Vector2(.438,.473)]
const WORDS=[
	["合金表面的浅磨耗","高处有几道细擦纹。咬合习惯和用料都会影响深浅，单凭磨耗推不出确切年月。"],
	["修复体边缘","合金与牙釉质的交线清楚。收据背面要求照旧病历成形，同处同形也可能是后做的。"]]
const TOOTH=Color("ffefda")
const GLAZE=Color("fffcf4")
const SHADOW=Color("a194ab")
const DENTIN=Color("d4b7af")
const VEIN=Color("876c78")
var seals
var etch
var phase=-1
func _init(game):
	super(game)
	seals=preload("res://world/medical_seals.gd").new(g)
	etch=preload("res://world/enamel_trace.gd").new(g)
var last_touch=-1
var following=false
var pupil=Vector2.ZERO
var teeth={}
func reset():
	seals.reset()
	etch.reset()
	if g.s.get("mode","")=="bench" and g.s.get("bag",{}).get("tool","")=="dental":
		var b=g.s.bag
		seals.init_sheet(b)
		# No surface observations were made in this old save. Old partial
		# and completed observations keep their original interactions.
		if b.step<2 and b.tapped.is_empty() and b.placed.is_empty() and not b.has("etched"):etch.fresh(b)
	last_touch=-1
	phase=-1
	following=false
	pupil=PHOTO.get_center()
func update(b,dt):
	if b.step!=phase:
		phase=b.step
		following=false
		pupil=PHOTO.get_center()
	if b.step==2:seals.update(dt)
	if etch.episode(b):etch.update(b,dt)
func spot(i):
	return PHOTO.position+JOINTS[i]*PHOTO.size
func on_scan(b,i):
	b.slot=i
	pupil=spot(i)
	if i not in b.tapped:
		g.bench.mark(b.tapped,i)
		g.sound.fx("scan",.5,1.+.15*i)
	b.note=""
func inspect(p):
	pupil=p.clamp(PHOTO.position+Vector2(57,57),PHOTO.end-Vector2(57,57))
	for i in 2:
		if pupil.distance_to(spot(i))<=43.:
			on_scan(g.s.bag,i)
			break
func press(id,p):
	if g.s.bag.step==2:seals.press(g.s.bag,id,p);return
	if etch.episode(g.s.bag):etch.press(g.s.bag,id,p);return
	following=id=="enamel" or id.begins_with("wear:")
	if following: inspect(p)
func move(p):
	if g.s.bag.step==2:seals.move(g.s.bag,p);return
	if etch.episode(g.s.bag):etch.move(g.s.bag,p);return
	if following: inspect(p)
func release(id,dest,p):
	if g.s.bag.step==2:return seals.release(g.s.bag,id,p)
	if etch.episode(g.s.bag):return etch.release(g.s.bag,id,dest,p)
	if not following: return false
	following=false
	if dest.begins_with("wear:"):
		on_scan(g.s.bag,int(dest.get_slice(":",1)))
	elif dest=="enamel":
		inspect(p)
		if spot(0).distance_to(pupil)>43. and spot(1).distance_to(pupil)>43.:
			g.s.bag.note="牙釉质在反光。把放大镜沿着银色填料的中心和左下边缘移动。"
	g.checkpoint()
	return true
func click(id,p):
	var b=g.s.bag
	var n=int(id.get_slice(":",1))
	match int(b.step):
		0:
			if not id.begins_with("tooth:") or n%10 not in range(1,9) or int(n/10.) not in [1,2]: return
			if n==27:
				b.step=1
				g.sound.fx("scan")
				g.reset_focus()
			else:
				last_touch=n
				g.bench.wrong("选到 %02d，患者%s%s。%s"%[n,"右上" if n<20 else "左上",NAMES[n%10-1],"面对患者，左右相反。" if n<20 else "从中线向后数，第一磨牙排在第六。"])
		1:
			if etch.episode(b):etch.click(b,id);return
			if id.begins_with("wear:") and n in [0,1]: on_scan(b,n)
			if id=="enamel": inspect(p)
			if id=="set_dental" and 0 in b.tapped and 1 in b.tapped:
				b.step=2
				b.selected=-1
				g.sound.fx("paper")
				g.reset_focus()
		2:seals.click(b,id)
func hint(b):
	if etch.episode(b):return etch.hint(b)
	if b.step==0: return "人在你对面。上颌中缝右手边往后，第七颗是患者的左上第二磨牙，齿位号 27。"
	if b.step==1: return "扫过银色充填面的细纹和左下角的交界。外形可以照着做，修复日期须拿原账核实。"
	return seals.hint(b)
func silhouette(i,side):
	# Incisors taper toward the palate. Molars have separate cusp contours.
	var key=i*side
	if teeth.has(key): return teeth[key]
	var sz=SIZE[i-1]
	var pts=PackedVector2Array()
	for k in 44:
		var a=k*TAU/44.
		var c=cos(a)
		var s=sin(a)
		var q=Vector2(c,s)
		if i<3:
			q=Vector2(signf(c)*pow(absf(c),.77)*(1.-.13*s),signf(s)*pow(absf(s),.65))
			q.y*=1.-.09*maxf(.0,-s)+.045*sin(a*3.)
		elif i==3:
			q*=1.+.12*cos(3*a+PI*.5)
		elif i<=5:
			q*=1.-.071*cos(2.*a)-.03*cos(5.*a-.25)
		else:
			q=Vector2(signf(c)*pow(absf(c),.73),signf(s)*pow(absf(s),.78))
			q*=1.-.072*cos(a*4.-.41)+.024*cos(a*5.+.5)
			q.x-=s*.131
			q.y+=.061*sin(6.*a+.38*i)
		q=q*sz
		q.x*=side
		pts.append(q)
	teeth[key]=pts
	return pts
func crown(i,side,lit,marked):
	var pts=silhouette(i,side)
	var sz=SIZE[i-1]
	var base=PackedVector2Array()
	var hi=PackedVector2Array()
	for pt in pts:
		base.append(pt+Vector2(0,7))
		hi.append(pt*.896+Vector2(.0,-3.4))
	poly(base,SHADOW)
	outline(base,TINT,2.)
	poly(pts,DENTIN)
	outline(pts,Color("695c77"),1.4)
	poly(hi,TOOTH)
	var border=PackedVector2Array()
	for k in range(25,41): border.append(pts[k]*.898+Vector2(0.,-2.8))
	path(border,GLAZE,3.7)
	if i<=3:
		var tip=Vector2(0,sz.y*.54)
		if i==3: tip.y=sz.y*.22
		poly([Vector2(-sz.x*.78,-1),tip,Vector2(sz.x*.78,-1),Vector2(0,sz.y*.24)],DENTIN)
		path([Vector2(-sz.x*.62,0),tip,Vector2(sz.x*.62,0)],fade(VEIN,.54),1.1)
		path([Vector2(-sz.x*.62,-sz.y*.42),Vector2(0,-sz.y*.55),Vector2(sz.x*.58,-sz.y*.48)],GLAZE,3.2)
	else:
		var split=5 if i==6 else 4 if i>5 else 2
		var c=Vector2(-.05*side,.025)*sz
		for k in split:
			var rot=TAU*k/split+.1*i
			var a=Vector2.from_angle(rot)*sz
			var b=Vector2.from_angle(rot+.68)*sz
			var t=Vector2.from_angle(rot+1.17)*sz
			poly([c,a*.49,b*.61,t*.73],Color("e4c8b6"))
			poly([a*.51,a*.82,b*.7,b*.31],GLAZE)
			path([a*.59,c+a*.33+Vector2(1,4),c+a*.21-Vector2(2,1),c],fade(VEIN,.8),1.42)
		if i<=5: path([Vector2(-15,0),Vector2(-3,1),Vector2(10,-3),Vector2(14,-1)],VEIN,1.24)
	if lit or marked:
		outline(pts,SUN if lit else RED,3.)
		disc(0,0,(39. if i>5 else 31.),fade(SUN,.22))
func arch(b):
	var aim=last_touch
	draw_tex("jawdeck",DECK.position.x,DECK.position.y,DECK.size.x,DECK.size.y)
	for side in [-1,1]:
		for i in range(1,9):
			var v=SHAPE[i-1]*Vector2(side,1.)
			var p=Vector2(467,208)+v
			var n=(10 if side<0 else 20)+i
			var z=SIZE[i-1]
			var box=Vector2(z.x*1.94,z.y*1.9)
			if i>3: box=Vector2(z.y*1.91,z.x*1.88)
			var hot=hit("tooth:"+str(n),p.x-box.x*.5,p.y-box.y*.5,box.x,box.y)
			if hot: aim=n
			var rise=6. if hot else 0.
			place(p-Vector2(0,rise),ANGLE[i-1]*side,1.09 if hot else 1.)
			crown(i,side,hot,last_touch==n)
			restore()
			var out=Vector2(side*sin(ANGLE[i-1]),-cos(ANGLE[i-1]))
			var tag=p+out*(z.y+22.)
			disc(tag.x,tag.y,16,fade(BACK,.93))
			center(str(n),tag.x-19,tag.y+6,38,17,SUN if hot else MINT,"mono")
			if n==27 and g.hint_depth>=2: circle(p.x,p.y,55,SUN,1.7)
	ln(467,278,467,369,fade(MINT,.55),1.7)
	dia(467,379,5,MINT)
	center("上  颌",363,427,208,26,PAPER,"heading")
	center("患者右      │      患者左",265,480,404,22,MINT)
	if aim>0:
		center("%s  /  %s"%[str(aim),NAMES[aim%10-1]],280,551,374,23,SUN,"bold")
	else: center("沿中线向两侧数",277,551,380,20,PALE)
	center("齿位示意    ·    非本人牙模",252,616,430,17,DIM)
	shim(945,178,525,519,PULP)
	edge(986,149,141,51,9,INK2,BRONZE)
	peg(1007,169,7)
	peg(1105,169,7)
	fit("左上第二磨牙",986,266,438,37,NIB,"heading")
	ln(989,294,1422,294,EDGE,1.2)
	for n in 2:
		var y=337+n*95
		txt(["织女三号     船医日志","乔氏齿科     门诊收据"][n],987,y,21,INK2)
		txt(["银汞合金充填","银汞充填，邻面成形"][n],988,y+39,24,NIB,"bold")
	ln(986,499,1423,499,FAINT)
	para("从一侧的中切牙起算。第六颗是第一磨牙，第七颗才是第二磨牙。",988,543,430,22,34,TINT)
	place(Vector2(1331,642),-.087)
	center("面对患者",-103,8,206,22,VERMILION,"serif")
	frame(-81,-23,162,43,VERMILION,1.6)
	restore()
	bottom("点选两份记录共同提及的齿位。患者面对你，左右方向相反。")
func detail(b):
	var area=PHOTO
	glass(area.position.x-18,area.position.y-18,area.size.x+36,area.size.y+36,INK2)
	draw_tex("crown",area.position.x,area.position.y,area.size.x,area.size.y)
	hit("enamel",area.position.x,area.position.y,area.size.x,area.size.y)
	fit("B–114   /   27      封存像 · 充填面",62,148,744,25,PALE,"bold")
	for i in 2:
		var p=spot(i)
		var hot=hit("wear:"+str(i),p.x-43,p.y-43,86,86)
		var col=SEA if i in b.tapped else INK2
		circle(p.x,p.y,30,fade(col,.81),1.6)
		g.draw_arc(p,35.,.35,1.75,24,SUN if hot else SNOW,2.25,true)
		if i in b.tapped:
			optic_mark(p+Vector2(-28,-20),13,MINT,true)
		elif hot or g.hint_depth>=2:
			circle(p.x,p.y,39.,SUN,2.2)
	var src=g.tex("crown").get_size()
	var p=pupil
	if not following and area.has_point(g.mouse) and not g.keyboard:
		p=g.mouse.clamp(area.position+Vector2(57,57),area.end-Vector2(57,57))
	elif not following and g.keyboard and g.focus_id.begins_with("wear:"):
		p=spot(int(g.focus_id.right(1)))
	var offs=(p-area.position)/area.size*src
	corner(p.x-51,p.y-51,102,102,INK2,16.,4.)
	corner(p.x-50,p.y-50,100,100,GLAZE,17.,2.)
	ln(p.x-13,p.y,p.x+13,p.y,TINT,1.6)
	ln(p.x,p.y-13,p.x,p.y+13,TINT,1.6)
	glass(1090,126,425,254,JADE)
	var crop=Vector2(380,212)/2.55/area.size*src
	image_part("crown",Rect2((offs-crop*.5).clamp(Vector2.ZERO,src-crop),crop),Rect2(1112,147,380,212))
	frame(1112,147,380,212,BRONZE,1.3)
	edge(1124,306,107,40,5,fade(DEEP,.91))
	txt("× 2.55",1135,334,22,LENS,"mono")
	if b.tapped.is_empty():
		txt("从银色的地方看起",1094,457,30,MINT,"heading")
		para("按住移动放大镜。检查填料表面和它与牙釉质相接的地方。",1098,518,410,23,38,PAPER)
	else:
		var n=int(b.slot)
		var r=WORDS[n]
		txt(r[0],1096,454,30,MINT,"heading")
		para(r[1],1097,509,412,22,36,PAPER)
	for i in 2:
		var yes=i in b.tapped
		optic_mark(Vector2(1114+i*205,639),13,MINT if yes else DIM,yes)
		txt(["表面磨耗","充填边缘"][i],1142+i*205,646,21,MINT if yes else DIM)
	if b.tapped.size()==2:
		pill("set_dental","转到两份交接记录    ›",1094,690,412,61,true)
	bottom("观察封存影像    /    点按或按住扫过标记，查看局部。用齿位定位，别把磨耗当成钟表。")
func draw(b):
	env("vaultdesk",.42)
	match int(b.step):
		0: arch(b)
		1:
			if etch.episode(b):etch.draw(b)
			else:detail(b)
		2: seals.draw(b)

extends "res://world/worktop.gd"
# The plate, enlargement and the reversible reading frame use a single
# coordinate system. Light rays belong to the test on the right wing.
# They never repaint a shadow or alter the deposited photograph.
const IMG=Rect2(-80,-45,1184,1680)
const PLATE=Rect2(185,190,370,525)
const VIEW=Rect2(782,250,538,241)
const CUE=[Vector2(271,1497),Vector2(671,1497),Vector2(349,238)]
const IDS=["zhou","jiang","ear"]
const HEADS=["左侧人物 · 周荻","右侧人物 · 江其远","周荻 · 耳后"]
const DUST=Color("1a365e")
const CIT=Color("ffddb0")
const PEACOCK=Color("567dac")
const SHIFT=[-31.,31.]
const SX=.3125
const SCHEM=Vector2(990.,508.)
const RAD=148.
const EDGES=[Vector2(351,205),Vector2(350,213),Vector2(348.7,220),Vector2(348,230),Vector2(345,243),Vector2(337.8,255),Vector2(328.,262.6)]
func begin():
	return init_state({"pick":-1,"marks":0,"x":499,"y":783,"back":false,"read":false,"side":0,"trial":false,"ok":false,"bound":false})
func done(v):return v.bound
func receipt(_v):return "第二页留原位。东窗单光可解释江其远的向左长影，周荻的短影反向，耳后有蓝缘。合影需查拼接，不能据此判断本人授权。"
func hint(v,deep):
	if done(v):return "把光收回夹页，留照片原编号。"
	if v.back:return "照读背号，翻回正面。东窗在画面右边。"
	if v.marks!=7:
		if deep:return "移动照读框到两人鞋跟，再到周荻靠画面中间的那只耳朵。点金色角标也能定位。"
		return "在左页拖动照读框或点选轮廓。比对两人脚边，再沿蓝布找一道细边。"
	if not v.read:return "翻看相片背面的棚号。附页按棚号调取。"
	if not v.trial:return "三处都看过了。点「试窗光」重建附页所记的入光方向。"
	if not v.ok:
		if deep:return "试着将窗移到弧线右端。若只有从右往左的光，哪一人的影子会朝左？"
		return "拖动右页弧线上的窗或点两端，判断哪一人的影向符合登记的单窗光。"
	return "照片和记录相互牵制。把可靠的那一项抄入案卷。"
func pt(c):return PLATE.position+(c-IMG.position)*SX
func inv(p):return IMG.position+(p-PLATE.position)/SX
func limit(c):return c.clamp(Vector2(92,32),Vector2(928,1550))
func choose(c):
	var best=0
	for j in [1,2]:
		if CUE[j].distance_squared_to(c)<CUE[best].distance_squared_to(c):best=j
	if absf(CUE[best].x-c.x)<150 and absf(CUE[best].y-c.y)<147:return IDS[best]
	c=limit(c)
	return "look_%d_%d"%[roundi(c.x),roundi(c.y)]
func cursor_key(k):return k=="loupe" or k in IDS
func dial_key(k):return k in ["west","east","sun"]
func gesture(v,id,to,move,p):
	if cursor_key(id):return choose(inv(p))
	if dial_key(id):return "east" if p.x>SCHEM.x else "west"
	if id=="flip" and absf(move.x)>36.:return id
	return super.gesture(v,id,to,move,p)
func filter_click(v,id,p):
	if id=="loupe":return choose(inv(p))
	if id=="sun":return "east" if v.side<=0 else "west"
	return super.filter_click(v,id,p)
func react(v,op):
	if v.bound:return false
	if op=="trial" and v.read and v.marks==7 and not v.back and not v.ok:
		v.trial=not v.trial
		v.side=0
		return set_msg(v,op,"附页的窗在哪一侧？将窗片转过去。原照留在左页。" if v.trial else "回来核对局部。照读框仍在上一次停留的地方。","paper")
	if op=="flip":
		if v.trial:return false
		v.back=not v.back
		if v.back:
			v.read=true
			return set_msg(v,op,"背号是民政三号棚。附页列东窗自然光，未登记补灯或两次曝光。","paper")
		return set_msg(v,op,"合影翻回正面。右页只重建来光的方向，原照的影子不会跟着变。","paper")
	if v.back:return false
	if op in IDS or op.begins_with("look_"):
		if v.trial:return false
		var i=IDS.find(op)
		if i<0:
			var a=op.split("_")
			if a.size()!=3 or not a[1].is_valid_int() or not a[2].is_valid_int():return false
			var c=Vector2(a[1].to_int(),a[2].to_int())
			if c!=limit(c) or choose(c)!=op:return false
			v.x=int(c.x)
			v.y=int(c.y)
			v.pick=-1
			return set_msg(v,op,"只记录原照上看得到的线。循衣料边缘和鞋跟处的明暗再找找。","tick")
		v.pick=i
		v.x=int(CUE[i].x)
		v.y=int(CUE[i].y)
		v.marks|=1<<i
		return set_msg(v,op,["周荻脚边有一道很短的暗影，向画面右方伸。","江其远的影子更长，从鞋跟往画面左边去。","耳廓外沿露出一道细蓝线。发梢暗边和背景布的颜色不一样。"][i],"scan")
	if v.marks!=7 or not v.read or not v.trial:return false
	if op in ["west","east"] and not v.ok:
		v.side=1 if op=="east" else -1
		if v.side==1:return set_msg(v,op,"窗在画面右侧。看立片的投影，再和原照比方向。","tick")
		return set_msg(v,op,"从左边照，影往右走。这一次试照与棚号附页的窗位不符。","tick")
	if op in ["leftMatch","rightMatch"] and v.side!=0 and not v.ok:
		if v.side!=1:return set_msg(v,op,"先核对光源。附页记的是东窗，画面右侧。","fault")
		if op=="leftMatch":return set_msg(v,op,"周荻的短影向右，和刚才试照的方向相反。留意鞋跟接地的位置。","fault")
		v.ok=true
		return set_msg(v,op,"江其远的影向相符。另一边仍有疑点，只凭附页空栏无法排除未登记的光源。","stamp")
	if op in ["consent","composite","stand"] and v.ok:
		if op=="consent":return set_msg(v,op,"来光和蓝边不能回答她签了哪张纸。授权另有原件。","fault")
		if op=="stand":return set_msg(v,op,"一处影向相合不能证明两人同一刻在场。未登记的照明和合成图都需另查。","fault")
		v.bound=true
		return set_msg(v,op,receipt(v),"stamp")
	return false
func flood(points,bounds,c):
	var polyline=PackedVector2Array(points)
	var clipper=PackedVector2Array([bounds.position,Vector2(bounds.end.x,bounds.position.y),bounds.end,Vector2(bounds.position.x,bounds.end.y)])
	for pts in Geometry2D.intersect_polygons(polyline,clipper):
		if pts.size()>2 and not Geometry2D.triangulate_polygon(pts).is_empty():poly(pts,c)
func imprint(b,x,y,dx,dy,rad):
	# Tangent to a sole. Opposite directions are intrinsic to the photo.
	var p=Vector2(x,y)
	var q=p+Vector2(dx,dy)
	var r=Vector2(rad,0)
	var pts=[p-r,p-Vector2(.89*rad,21),q-r*.55-Vector2(.0,27),q+r*.75-Vector2(.0,16),q+r,p+r*.93,p+Vector2(rad*.63,5),p+Vector2(-rad*.74,5)]
	if dx<0:pts=[p-r,p-Vector2(.83*rad,14),q-r*.77-Vector2(0,29),q+r*.48-Vector2(.0,25),p+r-Vector2(0,19),p+r,p+Vector2(rad*.63,5),p+Vector2(-rad*.74,5)]
	flood(pts,b,fade(DUST,.86))
func image_plane(c,z,target):
	var b=Rect2(c-target.size*.5/z,target.size/z)
	var valid=b.intersection(IMG)
	place(target.get_center()-c*z,0.,z)
	var c1=Color("365e9b")
	var c2=Color("759fce")
	gradient(valid.position.x,valid.position.y,valid.size.x,valid.size.y,c1.lerp(c2,(valid.position.y+45.)/1680.),c1.lerp(c2,(valid.end.y+45.)/1680.))
	for i in range(8):
		var x=-63.+i*162.
		var s=.62+.4*sin(i*4.7)
		flood([Vector2(x,-45),Vector2(x+36.,-45.),Vector2(x+66.,1059.),Vector2(x+32.,1398.),Vector2(x+32.,865.)],valid,fade(DUST,.135*s))
		flood([Vector2(x+36.,-45),Vector2(x+81.,-45.),Vector2(x+64.,804.)],valid,fade(LENS,.09*s))
	if valid.end.y>1350.:
		imprint(valid,227.,1517.,90.,-38.,29.)
		imprint(valid,295.,1516.,100.,-40.,28.)
		imprint(valid,607.,1518.,-146.,-67.,42.)
		imprint(valid,803.,1518.,-157.,-72.,49.)
	for j in 2:
		var x0=0. if j==0 else 454.
		var w=454. if j==0 else 570.
		var dst=Rect2(x0+SHIFT[j],0,w,1536).intersection(valid)
		if dst.has_area():image_part("civilproof20",Rect2(dst.position-Vector2(SHIFT[j],0.),dst.size),dst,Color("fbf7f8"))
	for i in range(1,EDGES.size()):
		var q=EDGES[i-1]
		var r=EDGES[i]
		if b.has_point(q) and b.has_point(r):
			ln(q.x,q.y,r.x,r.y,Color("16295f"),5.)
			ln(q.x+1.,q.y,r.x+1.,r.y,Color("26c4fa"),2.6)
	restore()
func backing():
	shim(181,183,378,540,Color("f1e8d1"))
	place(Vector2(370,374),-.065,1.)
	center("民政三号棚",-143,0,286,30,INK2,"heading")
	ln(-105,17,92,20,fade(INK2,.62),1.45)
	ln(82,15,104,22,INK2,1.25)
	restore()
	for i in 7:
		ln(227,519+i*16,493 if i<6 else 385,519+i*16,fade(INK2,.23),1.2)
func record_leaf():
	ticket(810,244,478,335,"民政三号棚",INK2)
	var head=["窗口朝向","拍摄时段","照明","补灯","再次曝光"]
	var values=["东窗  ·  画面右侧","09:00   —   11:00","自然光","未登记","未登记"]
	for i in 5:
		var y=357.+i*46.
		txt(head[i],844,y,18,INK2)
		txt(values[i],977,y,21,TINT,"bold")
		ln(840,y+10,1252,y+10,fade(INK2,.23),1.3)
	center("原照仍在夹内    /    附页只供照读",812,637,475,19,PALE)
func study_shadow(v):
	var at=SCHEM
	var before=old.get("side",v.side)
	var now=lerpf(before,v.side,progress())
	if dial_key(pressed):now=clampf((from.x+dragged.x-at.x)/136.,-1.,1.)
	var a=-PI*.5+now*1.065
	g.draw_arc(at,RAD,-2.65,-.49,70,fade(MINT,.52),1.9,true)
	for j in 23:
		var d=Vector2.from_angle(-2.635+j*.097)
		var p=at+d*RAD
		var q=p+d*(11. if j%11==0 else 4.)
		ln(p.x,p.y,q.x,q.y,SUN if j%11==0 else DIM,1.5)
	# For a distant source the rays run parallel. Project the top edge
	# onto the surface along that direction. The dial is not a point lamp.
	var up=Vector2.from_angle(a)
	var pos=at+up*RAD
	var a1=up.orthogonal()
	var foot=at+Vector2(.0,23.)
	var ceiling=at-Vector2(.0,53.)
	var end=ceiling+up*(76./up.y)
	var start=ceiling+up*94.
	var v0=foot+up*(up.dot(pos-foot))
	if absf(now)>.01:poly([v0,start,ceiling,foot],fade(CIT,.19))
	else:poly([pos+a1*12.,foot+a1*12.,foot-a1*12.,pos-a1*12.],fade(CIT,.14))
	ln(start.x,start.y,ceiling.x,ceiling.y,CIT,1.7)
	ln(ceiling.x,ceiling.y,end.x,end.y,fade(CIT,.72),1.7)
	ln(v0.x,v0.y,foot.x,foot.y,fade(CIT,.75),1.5)
	ln(at.x-175,foot.y,at.x+175,foot.y,PALE,2.)
	if absf(now)>.02:
		ln(foot.x,foot.y-4.,end.x,end.y-4.,Color("090d21"),10.)
		ln(foot.x,foot.y+8,end.x,end.y+8,MINT,2.4)
		arrow(end.x,end.y+8,MINT,.8,now>0.)
	edge(at.x-10.,ceiling.y,20.,76.,5.,PULP,BRONZE)
	var h=area("sun",at+Vector2(0.,-112.),320,165)
	place(pos,a+PI*.5,1.05 if h else 1.)
	edge(-29.,-17.,58.,34.,10.,Color("495985"),CIT)
	for i in [-1.,0.,1.]:
		edge(-19.+i*15.+15.,-12.,9.,24.,3.,CIT)
	restore()
	for j in [-1.,1.]:
		var x=at.x+176.*j
		var label="左" if j<0 else "右"
		sigil("west" if j<0 else "east",label,Vector2(x+(16.*j),438),v.side==j,26.)
	txt("棚号附页",1217,358,19,CIT,"bold")
	txt("东窗  ·  右侧",1217,402,23,PAPER,"bold")
	txt("09:00 — 11:00",1217,441,19,PALE)
	txt("自然光",1217,483,20,PALE)
	center("试照片   /   只比较方向",812,589,365,18,MINT)
	center("如果只开登记的窗，谁脚下的影向符合？",763,646,588,20,PAPER,"bold")
	over_text("leftMatch","周荻",875,698,135,false,v.side!=0)
	over_text("rightMatch","江其远",1064,698,150,false,v.side!=0)
func scope(v,c):
	var zoom=1.42 if v.pick==2 else .96
	var width=VIEW.size.x/zoom
	var height=VIEW.size.y/zoom
	c.x=clampf(c.x,IMG.position.x+width*.5,IMG.end.x-width*.5)
	c.y=clampf(c.y,IMG.position.y+height*.5,IMG.end.y-height*.5)
	edge(VIEW.position.x-6,VIEW.position.y-6,VIEW.size.x+12,VIEW.size.y+12,5.,DUST,BRONZE)
	image_plane(c,zoom,VIEW)
	corner(782,250,538,241,CIT,19.,2.)
	# The small finder bounds exactly the same rectangle of the source.
	var q=pt(c)-Vector2(width,height)*(.5*SX)
	var w=width*SX
	var h=height*SX
	frame(q.x,q.y,w,h,fade(DARK,.76),2.)
	corner(q.x,q.y,w,h,SNOW,13.,2.2)
	for j in [-1.,1.]:
		ln(q.x+w,q.y+h*(.5+.39*j),651.,370.+j*44.,fade(CIT,.64),1.35)
		ln(651.,370.+j*44.,782.,370.+j*104.,fade(CIT,.48),1.35)
	disc(651.,370.,5.,CIT)
	if v.pick==2:
		var u=VIEW.get_center()+(Vector2(349.,230.)-c)*zoom
		ln(u.x+19.,u.y-2.,u.x+78.,u.y-34.,CIT,1.9)
		ln(u.x+78.,u.y-34.,u.x+127.,u.y-34.,CIT,1.9)
		dia(u.x+17.,u.y,4.,CIT,false)
	center("照读框    /    拖动左页查看细部" if v.pick==-1 else HEADS[v.pick],765,546,574,22,PAPER,"bold")
	for i in 3:
		var x=855.+i*146.
		var have=(v.marks&(1<<i))!=0
		optic_mark(Vector2(x,598),10.,MINT if have else DIM,have)
		txt(["左  ·  鞋","右  ·  鞋","蓝布边"][i],x+22,606,18,MINT if have else PALE)
	if v.read and v.marks==7:route_tag("trial","试窗光",Vector2(1050.,678.),190.)
	elif v.read:center("棚号已核    /   东窗在画面右侧",761,664,574,19,CIT)
	else:center("背面有一行铅笔字",761,664,574,19,CIT)
func draw_state(v):
	env("easel20",.07)
	var rightside=v.trial
	if v.back:
		backing()
	else:
		rect(176,181,388,543,Color("eee4d9"))
		image_plane(IMG.get_center(),SX,PLATE)
		if not v.trial:area("loupe",PLATE.get_center(),370.,525.)
		for i in 3:
			var c=pt(CUE[i])
			var ok=v.marks&(1<<i)
			var hot=area(IDS[i],c,79.,59.,not v.trial)
			if not rightside:
				corner(c.x-31.,c.y-20,62.,40.,LIT if hot else MINT if ok else SUN,10.,2.)
				if hot or not ok:dia(c.x+(41. if i==2 else -41.),c.y,5.,SUN,true)
	if v.trial and not v.ok:route_tag("trial","回看局部",Vector2(370.,735.),192)
	if not v.trial:
		route_tag("flip","翻回正面" if v.back else "查看背号",Vector2(370.,735.),192)
	if not v.read and not v.back:txt("02",197.,758.,18,PALE,"bold")
	center("拍摄登记    /    三号棚" if v.back else ("东窗试照" if not v.ok else "附页摘记") if rightside else "民政分馆    /    第二页",751,209,604,26,CIT,"heading")
	if v.back:record_leaf()
	elif v.ok:
		para("东窗自然光。周荻鞋边的短影和江其远脚下的长影方向相反，耳后还能看到一条蓝边。",815,311,505,23,36,PALE,"ui",3)
		txt("复核意见",820,461,21,CIT,"bold")
		over_text("stand","两人必定同时到场",808,524,474,false,not v.bound)
		over_text("composite","留存拼接疑点，另核授权原件",808,588,474,v.bound,not v.bound)
		over_text("consent","周荻没有授权",808,652,474,false,not v.bound)
	elif rightside:
		center("拖动窗片模拟入光",761,278,574,20,PALE)
		study_shadow(v)
	else:
		var pos=Vector2(v.x,v.y)
		if cursor_key(pressed) and dragged.length()>9.:pos=limit(inv(from+dragged))
		scope(v,pos)
func key_action(v,id):
	if id=="loupe":return IDS[(v.pick+1)%3]
	return super.key_action(v,id)

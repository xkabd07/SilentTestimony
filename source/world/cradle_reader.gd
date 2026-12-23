extends "res://world/binder.gd"
# A camera carriage rides on the rigid bezel. Its stencil can be rotated
# over an enlarged LIVE crop of the soft surface. Nothing touches the pad.
const R=preload("res://world/cold_record.gd")
const AREA=Rect2(-107.,35.,1415.,1415.*941./1672.)
const CENTER=Vector2(1321.,361.)
const RADIUS=179.
const TRACK=[0,96,195,302,393,500,609,699,804,908,1000]
const SPINE=[Vector2(589,133),Vector2(486,206),Vector2(404,388),Vector2(485,548),Vector2(635,686),Vector2(837,744),Vector2(1024,680),Vector2(1177,548),Vector2(1260,423),Vector2(1187,219),Vector2(1071,128)]
const RAIL=[Vector2(479,107),Vector2(345,173),Vector2(253,383),Vector2(305,600),Vector2(516,808),Vector2(837,874),Vector2(1148,808),Vector2(1357,617),Vector2(1414,410),Vector2(1335,187),Vector2(1193,108)]
const STOPS=[0,96,195,302,393,500,609,699,804,908,1000]
const PINS=[195,302,500,699,804]
const OIL=Color("0b1228")
const GLAZE=Color("bed4f4")
const PELT=Color("354072")
const CUP=Color("171c3b")
const BRIGHT=Color("fbcd83")
const BLU=Color("25717d")
const EDGE_RED=Color("f27e63")
var ui_u=.0
var ui_a=.0
var start=Vector2.ZERO
var source=""
var moved=false
var idle=.0
var snap_time=.0
var last=-1
var ticks_wait=.0
var grid=PackedVector2Array()
var rails=PackedVector2Array()
var remember_drag=.0
var fresh=false

func _init(owner):
	super(owner)
	for j in range(201):
		grid.append(point_at(j*5,SPINE))
		rails.append(point_at(j*5,RAIL))

static func point_at(u,points=SPINE):
	var i=0
	while i<TRACK.size()-2 and u>TRACK[i+1]:i+=1
	var t=clampf((float(u)-TRACK[i])/(TRACK[i+1]-TRACK[i]),0.,1.)
	return points[i].cubic_interpolate(points[i+1],points[maxi(0,i-1)],points[mini(TRACK.size()-1,i+2)],t)
static func screen_at(pt):
	return AREA.position+pt/R.SIZE*AREA.size
static func frame_index(t):
	for i in range(3):
		if absf(t-R.SEAT[i])<.6:return i
	return -1
func focus_at(p):
	var local=(p-AREA.position)/AREA.size*R.SIZE
	var win=0
	var best=1.0e12
	for curve in [grid,rails]:
		for j in range(curve.size()):
			var d=local.distance_squared_to(curve[j])
			if d<best:
				best=d
				win=j
	if best>184.*184.:return -1
	for u in PINS:
		if absi(u-win*5)<31:return u
	return win*5

func eligible(id,p):
	if id=="cm:glass":return p.distance_to(CENTER)<=225.
	if id=="cm:scan":return focus_at(p)>=0
	return true
func reset(b):
	source=""
	moved=false
	idle=.0
	snap_time=.0
	last=-1
	ticks_wait=.0
	ui_a=b.cold.turn
	ui_u=b.cold.u
	fresh=false
func step(dt,b):
	ticks_wait=maxf(.0,ticks_wait-dt)
	snap_time=maxf(.0,snap_time-dt)
	idle+=dt
	if not g.cfg.motion or moved:ui_u=b.cold.u
	else:ui_u=move_toward(ui_u,b.cold.u,dt*1980.)
	var delta=wrapf(b.cold.turn-ui_a,-180.,180.)
	if not g.cfg.motion or absf(delta)<.05 or moved:ui_a=b.cold.turn
	else:ui_a=wrapf(ui_a+clampf(delta,-dt*698.,dt*698.),0.,360.)
	if source!="" and g.down!=source:
		moved=false
		source=""
func settled(b):
	return absf(b.cold.u-ui_u)<.25 and absf(wrapf(b.cold.turn-ui_a,-180.,180.))<.25
func feedback(what,amp=.52):
	if ticks_wait<=.0:
		g.sound.fx(what,amp)
		ticks_wait=.14
func slide(b,u):
	if u==b.cold.u or u<0:return
	var a=b.cold.u
	b.cold.u=u
	if not g.cfg.motion:ui_u=u
	idle=.0
	b.note=""
	b.wrong=.0
	if u in PINS:feedback("latch",.52)
	elif absi(a-u)>4:feedback("slip22",.47)
func dial(b,angle):
	var a=posmod(roundi(angle),360)
	if a==b.cold.turn:return
	var then=b.cold.turn
	b.cold.turn=a
	if not g.cfg.motion:ui_a=a
	idle=.0
	b.note=""
	b.wrong=.0
	if absf(wrapf(then-a,-180.,180.))>25.:feedback("iris22",.52)
	else:feedback("tick",.39)
func notice(b,why):
	if b.wrong>.3:return
	g.bench.wrong(why)
	idle=.0
func expose(b):
	var i=frame_index(b.cold.u)
	if i<0:
		if b.cold.u in [302,699]:
			notice(b,"暗线顺着软垫的接缝走，边沿平滑。这里没有翻起的细屑。")
		else:notice(b,"镜里只有垫面。试着把白圈沿着弧线移到一处皱缩的边缘。")
		return
	if i in b.tapped:
		b.note="这处已经拍下。照片里保留了弧痕和碎屑原来的相对位置。"
		g.sound.fx("paper",.36)
		return
	if not R.inside(i,b.cold.turn):
		if R.inside(i,posmod(b.cold.turn+180,360)):
			notice(b,"弧线进框了，细屑还留在另一头。把金色开口转到碎屑一端。")
		else:notice(b,"金色开口里没有碎屑。转动镜里的铜环，让它和暗弧旁的小亮点对齐。")
		return
	if not R.record(b,[i,b.cold.u,b.cold.turn]):return
	last=i
	snap_time=.68
	fresh=true
	idle=.0
	g.sound.fx("capture22",.82)
	g.reset_focus()
	g.checkpoint()
func align_turn(b,p):
	var v=p-CENTER
	if v.length()>24.:dial(b,rad_to_deg(v.angle()))
func next_stop(b,dir):
	var q=b.cold.u
	for n in range(STOPS.size()):
		var u=STOPS[n if dir>0 else -1-n]
		if (u-q)*dir>0:
			slide(b,u)
			g.checkpoint()
			return
func key(code,b):
	match code:
		KEY_LEFT,KEY_RIGHT: next_stop(b,1 if code==KEY_RIGHT else -1)
		KEY_Q,KEY_E,KEY_PAGEUP,KEY_PAGEDOWN:
			dial(b,b.cold.turn+R.PITCH*(1 if code in [KEY_E,KEY_PAGEDOWN] else -1))
			g.checkpoint()
		KEY_F:expose(b)
		_:return false
	return true
func click(id,p,b):
	if not id.begins_with("cm:"):return
	match id.get_slice(":",1):
		"scan":
			var target=focus_at(p)
			if target>=0:slide(b,target)
		"site":slide(b,int(id.get_slice(":",2)))
		"glass":
			if g.keyboard:dial(b,b.cold.turn+R.PITCH)
			else:align_turn(b,p)
		"left","right":dial(b,b.cold.turn+R.PITCH*(1 if id=="cm:right" else -1))
		"take":expose(b);return
		"prev","next":next_stop(b,1 if id=="cm:next" else -1);return
		_:return
	g.checkpoint()
func press(id,p,b):
	source=id if id=="cm:scan" or id.begins_with("cm:site:") or id=="cm:glass" else ""
	moved=false
	start=p
	remember_drag=b.cold.turn
func motion(id,p,b):
	if source=="" or source!=id or (not moved and p.distance_to(start)<4.):return
	moved=true
	if id=="cm:glass":
		if start.distance_to(CENTER)<35. or start.distance_to(CENTER)<RADIUS*.87:
			align_turn(b,p)
		elif p.distance_to(CENTER)>24.:
			var angle=(start-CENTER).angle_to(p-CENTER)
			dial(b,remember_drag+rad_to_deg(angle))
		return
	var u=focus_at(p)
	if u>=0:slide(b,u)
func release(id,p,b):
	if source=="" or source!=id:return false
	motion(id,p,b)
	source=""
	if not moved:return false
	moved=false
	g.checkpoint()
	return true
func hint(b,deep):
	var i=frame_index(b.cold.u)
	if b.tapped.size()==3:return "三个方向已经留照。先封存，时间得另外去查。"
	if i<0 or i in b.tapped:
		if deep:return "查软垫左侧、右侧和底部。暗色弧痕旁有零星小屑，圆滑的接缝没有。"
		return "看软垫的亮边。沿硬壳的轨道移镜，也能直接点可疑处。"
	if deep:return "镜圈金口对准"+["右上","下方偏左","右侧"][i]+"的细屑，再按「留影」。"
	return "把铜环上的开口转向散落的细屑。只有垫面皱褶的照片不能留档。"

# Magnification uses the very pixels under the carriage. The jaw on the
# upper side of the print is open, the opposite tail only marks the arc.
func crop(center_,radius,origin,width,art="cradle22",mod=Color.WHITE):
	var tex=g.tex(art)
	if not tex:return
	var pts=PackedVector2Array()
	var texel=PackedVector2Array()
	for j in 100:
		var d=Vector2.from_angle(float(j)*TAU/100.)
		pts.append(center_+d*radius)
		texel.append((origin+d*width)/tex.get_size())
	g.draw_polygon(pts,PackedColorArray([mod]),texel,tex)
func connector(u,dot,tone):
	var carriage=screen_at(point_at(u,RAIL))
	var advance=dot-carriage
	var rad=advance.angle()
	var L=advance.length()
	place(carriage,rad)
	var v=clampf(L-30.,22.,L)
	var shadow=Color("12162aab")
	poly([Vector2(-4.,-6.),Vector2(v,-3.),Vector2(v,17.),Vector2(-4.,22.)],shadow)
	edge(-8.,-12.,v+9.,24.,8.,CUP,OIL)
	edge(6.,-9.,v-8.,16.,6.,GLAZE)
	ln(10.,-7.,v-8.,-7.,SNOW,2.2)
	ln(13.,1.,v-14.,1.,PELT,4.1)
	ln(22.,1.,v*.53,1.,tone,1.8)
	for side in [-1.,1.]:
		edge(-16.,side*29.-7.,21.,14.,5.,CUP,OIL)
		ln(-12.,side*29.,1.,side*29.,BRONZE,2.5)
	var shape=[Vector2(-25,-18),Vector2(-16,-36),Vector2(3,-36),Vector2(22,-20),Vector2(27,-7),Vector2(27,9),Vector2(19,21),Vector2(3,36),Vector2(-16,36),Vector2(-25,18)]
	poly(shape,Color("fadbb4"))
	outline(shape,OIL,2.2)
	edge(-22.,-29.,20.,58.,7.,BRONZE,EDGE)
	for j in range(-2,3):
		ln(-17.,j*8.,-8.,j*8.,UMBER,3.)
		ln(-17.,j*8.+1.2,-8.,j*8.+1.2,PULP,1.2)
	disc(9.,0.,11.,BACK)
	circle(9.,0.,8.,tone,3.6)
	for y in [-22.,22.]:peg(2.,y,3.9,UMBER)
	restore()
func reticle(p,light,complete):
	circle(p.x,p.y,34.,fade(OIL,.77),4.1)
	circle(p.x,p.y,34.,light,1.5)
	for i in 4:
		var d=Vector2.from_angle(i*PI*.5)
		g.draw_line(p+d*26.,p+d*43.,OIL,4.8,true)
		g.draw_line(p+d*26.,p+d*43.,light,1.85,true)
	if complete:
		circle(p.x,p.y,44.,fade(MINT,.59),1.3)
func rotation_finder(at,radius,u,degrees,hot=false,saved=false,example=null):
	var z=radius/RADIUS
	var a=deg_to_rad(degrees)
	var k=frame_index(u)
	var good=example.aligned(degrees) if example else k!=-1 and R.inside(k,degrees)
	var col=MINT if saved or good else BRIGHT
	disc(at.x+7*z,at.y+10*z,radius+38.*z,fade(OIL,.79))
	disc(at.x,at.y,radius+36.*z,Color("495077"))
	circle(at.x,at.y,radius+35.*z,OIL,4.*z)
	circle(at.x,at.y,radius+31.*z,GLAZE,1.5*z)
	circle(at.x,at.y,radius+18.*z,Color("111732"),21.*z)
	circle(at.x,at.y,radius+5.*z,BRONZE,4.*z)
	# At the tips a circular view would spill above the plate. The centre
	# never gets closer than 128 source pixels to the top edge.
	if example:example.sample(at,radius)
	else:crop(at,radius,point_at(u),116.)
	for i in range(36):
		var d=Vector2.from_angle(TAU*i/36.)
		g.draw_line(at+d*(radius+9.*z),at+d*(radius+(23. if i%3==0 else 14.)*z),PULP if i%3==0 else GLAZE,1.6*z,true)
	for j in range(4):
		var phi=a+PI*.5*j
		g.draw_arc(at,radius+2.*z,phi-.28,phi+.28,21,col if j==0 else fade(GLAZE,.8),4.*z,true)
	# The small bracket encloses the flakes, while leaving the evidence
	# unobstructed. Hand-turning the crown picks the end of the mark.
	place(at,a,z)
	for s in [-1.,1.]:
		path([Vector2(31.,s*6.),Vector2(66.,s*6.),Vector2(94.,s*24.),Vector2(146.,s*35.),Vector2(185.,s*35.)],fade(OIL,.65),3.6)
		path([Vector2(31.,s*6.),Vector2(66.,s*6.),Vector2(94.,s*24.),Vector2(146.,s*35.),Vector2(185.,s*35.)],col,1.58)
		ln(-58.,s*12.,-45.,s*6.,PALE,1.5)
	g.draw_arc(Vector2.ZERO,170.,-.216,.216,32,col,2.4,true)
	g.draw_arc(Vector2.ZERO,16.,.55,2.58,18,PALE,1.4,true)
	g.draw_arc(Vector2.ZERO,16.,3.70,5.74,18,PALE,1.4,true)
	var wing=[Vector2(222.,-24.),Vector2(210.,-43.),Vector2(186.,-40.),Vector2(178.,-13.),Vector2(178.,13.),Vector2(186.,40.),Vector2(210.,43.),Vector2(222.,24.)]
	poly(wing,BRONZE)
	outline(wing,OIL,2.25)
	ln(212.,-25.,212.,25.,UMBER,2.1)
	for n in [-2,-1,1,2]:
		ln(193.,12.*n,210.,12.*n,UMBER,3.2)
		ln(193.,12.*n+1.6,210.,12.*n+1.6,SNOW,1.45)
	disc(199.,0.,8.7,OIL)
	dia(199.,0.,7.,col)
	poly([Vector2(173.,-9.),Vector2(158.,.0),Vector2(173.,9.)],col)
	restore()
	if hot:circle(at.x,at.y,radius+38.*z,MINT,1.76*z)
	return good
func flags(b,active):
	for i in range(TRACK.size()):
		var u=TRACK[i]
		var at=screen_at(point_at(u))
		var k=frame_index(u)
		var taken=k in b.tapped
		var col=MINT if taken else PULP
		var key="cm:site:"+str(u)
		var hot=hit(key,at.x-53.,at.y-49.,106.,98.)
		if hot and u!=b.cold.u:
			circle(at.x,at.y,32.,fade(PULP,.65),1.3)
			for s in [-1.,1.]:ln(at.x+23.*s,at.y,at.x+39.*s,at.y,col,1.8)
		if k<0:continue
		if taken:
			var where=at+[Vector2(60.,53.),Vector2(-64.,57.),Vector2(-98.,-44.)][k]
			g.draw_line(at+(where-at)*.46,where,col,1.35,true)
			disc(where.x,where.y,18.,OIL)
			circle(where.x,where.y,17.,col,1.5)
			center("%02d"%(1+b.tapped.find(k)),where.x-20.,where.y+6.,40.,17,col,"mono")
		elif u!=b.cold.u and (g.hint_depth>0 or (idle>7. and g.cfg.help)):
			g.draw_arc(at,46.,-1.,.25,23,fade(BRIGHT,.85),1.9,true)
			g.draw_arc(at,46.,2.14,3.39,23,fade(BRIGHT,.85),1.9,true)
	if active>=0 and active not in b.tapped and (g.hint_depth>0 or (idle>10. and g.cfg.help)):
		var spot=CENTER+(R.FLAKE[active]-R.LOCUS[active])*(RADIUS/116.)
		var r=23.+sin(clock()*4.)*2.
		circle(spot.x,spot.y,r,fade(BRIGHT,.83),1.6)
func dark_masks():
	gradient(1012.,.0,230.,H,fade(OIL,.0),fade(OIL,1.),true)
	rect(1242.,.0,358.,H,OIL)
	gradient(.0,.0,W,159.,fade(OIL,1.),fade(OIL,.0))
	gradient(.0,704.,W,132.,fade(OIL,.0),fade(OIL,.98))
	rect(.0,836.,W,64.,fade(OIL,.98))
func draw(b):
	rect(.0,.0,W,H,OIL)
	image_part("cradle22",Rect2(Vector2.ZERO,R.SIZE),AREA)
	dark_masks()
	hit("cm:scan",54.,104.,1042.,673.)
	var active=frame_index(ui_u)
	var at=screen_at(point_at(ui_u))
	var taken=active in b.tapped
	var color=MINT if taken else SUN if active>=0 else PAPER
	connector(ui_u,at,color)
	flags(b,active)
	reticle(at,color,taken)
	var hot=hit("cm:glass",CENTER.x-225.,CENTER.y-225.,450.,450.)
	var aligned=rotation_finder(CENTER,RADIUS,ui_u,ui_a,hot,taken)
	if snap_time>.0 and g.cfg.motion:
		var u1=1.-snap_time/.68
		var blend=clampf(1.-u1*1.65,.0,1.)
		circle(CENTER.x,CENTER.y,RADIUS*(1.-.33*u1),fade(MINT,blend),3.)
		var dst=screen_at(R.LOCUS[last])
		var t=smoothstep(.09,1.,u1)
		var a=CENTER.lerp(dst,t)-Vector2(.0,sin(PI*t)*107.)
		circle(a.x,a.y,lerpf(205.,36.,t),fade(MINT,.62*sin(PI*t)),1.9)
	var x=AREA.position.x+AREA.size.x*.5
	var y=279.
	edge(x-131.,y-37.,262.,91.,16.,fade(OIL,.78))
	center("留影     %d   /   3"%b.tapped.size(),x-125.,y-1.,250.,19,PULP,"bold")
	var info=R.PARTS[active] if active>=0 else "暗线" if roundi(ui_u) in [302,699] else "垫面"
	center(info+"   ·   "+("已留" if taken else "观察中"),x-122.,y+31.,244.,19,color,"heading")
	for j in range(3):
		dia(x-24.+24.*j,y+83.,6.,MINT if R.ORDER[j] in b.tapped else PALE,R.ORDER[j] in b.tapped)
	ringtab("cm:prev","‹",x-59.,y+146.,27.)
	ringtab("cm:next","›",x+59.,y+146.,27.)
	center("移镜",x-39.,y+152.,78.,17,PALE,"bold")
	var ready=b.tapped.size()==3
	var note="沿硬壳移镜，可直接点按可疑处。金口转向细屑后留影。"
	if ready:note="位置和焦屑已留照。没有时标，无法确定形成日期。"
	elif taken:note="已留影。沿软垫继续找有暗弧的部位。"
	elif active>=0:note="金口已框住细屑，按留影保存。" if aligned else "点镜中碎屑，或旋转铜环，让开口朝向亮屑。"
	elif b.cold.u in [302,699]:note="这里也有一道暗线。找找看，边沿有没有碎屑？"
	ringtab("cm:left","‹",1179.,632.,28.)
	ringtab("cm:right","›",1463.,632.,28.)
	pill("cm:take",("留  影    X" if g.pad_active else "留  影    F") if not taken else "已留影",1217.,601.,208.,62.,aligned and not taken,not taken,22)
	para(note,1128.,711.,408.,21,32,PAPER,"ui",3)
	if b.note=="":
		var how="十字键左右移镜        LB  /  RB  转动铜环         X  留影" if g.pad_active else "沿外缘移镜   ←  →          转动铜环   Q  E  或滚轮          观察镜悬在软垫上方"
		fit(how,253.,844.,943.,19,PALE)

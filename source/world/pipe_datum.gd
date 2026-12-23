extends "res://ui/ink.gd"
# Arc length s follows the socket. These are construction units in a magnified
# drawing, not the real radius of any pipe. 1 mm of radial relief is shown as 17.
# For the chosen radius the chord between the two swivels has a 17 unit sagitta.
const ORIGIN=629.5
const BASE_X=598.
const CROWN=459.
const ARM=200.
const UNIT=17.
const R=(ARM*ARM+UNIT*UNIT)/(2.*UNIT)
const HALF=265.5
const EXTENT=1.133
const PAD=14.
const OFFSET=R*asin(ARM/R)
const CENTER=Vector2(BASE_X,CROWN+R)
const KEY=["g_a","g_ref","g_b"]
const NAMES=["宽凹口","未磨段","窄凹口"]
const GOLDEN=Color("ffdb9c")
const COLOR=Color("291e37")
const PAPERLINE=Color("ffefc5")
const COIN=Color("c27a50")
const GLASS=Color("716187")
var contour=[]
var rimmed=[]
var cam_scale=1.
var cam_origin=Vector2.ZERO
var cam_rotation=.0

func angle(x):
	return (x-ORIGIN)*EXTENT/R

func actual(s,extra=.0):
	return CENTER+Vector2(.0,extra-R).rotated(s/R)

func arc_coord(x):
	return (x-ORIGIN)*EXTENT

func supported(x):
	var s=arc_coord(x)
	for side in [-1,1]:
		var toe=s+side*OFFSET
		for target in [-1,1]:
			if absf(toe-target*HALF*EXTENT)<(65. if target<0 else 37.)+PAD+1.:return side
	return 0

func fit_on(x):
	for j in [-1,0,1]:
		var q=ORIGIN+j*HALF
		if absf(x-q)<g.gauge.TOLERANCE:return q
	return clampf(x,ORIGIN-HALF,ORIGIN+HALF)

func is_empty_area(x):
	var s=absf(arc_coord(x))
	if s>HALF*EXTENT-66.:return false
	return supported(x)==0 and is_zero_approx(depth_at(x))

func depth_at(x):
	var s=arc_coord(x)
	var wide=absf(s+HALF*EXTENT)/65.
	var narrow=absf(s-HALF*EXTENT)/37.
	return 60.*pow(maxf(0.,1.-wide*wide),1.62)+34.*pow(maxf(0.,1.-narrow*narrow),1.62)

func contact(x):
	return actual(arc_coord(x),depth_at(x))

func pivot(x,u):
	return actual(arc_coord(x),UNIT-112.*g.gauge.ARM/g.gauge.TOE-(1.-u)*128.)

func slide_for_x(screen_x,grip=Vector2.ZERO):
	# Invert the raised trajectory of the actual pinched point. A drag started
	# on the left grip used to move the right grip first on the outside slopes.
	# Lowering then follows the local normal without changing the station.
	var v=pivot(ORIGIN,.0)-CENTER+grip
	var off=atan2(v.x,-v.y)
	var a=asin(clampf((screen_x-BASE_X)/v.length(),-.95,.95))-off
	return clampf(a*R/EXTENT+ORIGIN,ORIGIN-HALF,ORIGIN+HALF)

func footprint(x,i):
	return actual(arc_coord(x)+OFFSET*i)

func set_camera(ox,zoom,rotation=.0):
	cam_scale=zoom
	cam_origin=ox
	cam_rotation=rotation
	g.draw_set_transform(cam_origin,cam_rotation,Vector2.ONE*cam_scale)

func projected(p):
	return cam_origin+p.rotated(cam_rotation)*cam_scale

func transform():
	g.draw_set_transform(cam_origin,cam_rotation,Vector2.ONE*cam_scale)

func prepare():
	if not contour.is_empty():return
	for k in 451:
		var s=-900.+k*4.
		var d=depth_at(s/EXTENT+ORIGIN)
		contour.append(Vector2(s,d))
	for pair in [[77.,27.,Color("151937")],[70.,22.,Color("373156")],[62.,8.,Color("7b5773")],[58.,4.,Color("ea9266")],[30.,56.,Color("5d364d")],[26.,48.,Color("955054")],[20.,31.,COIN],[11.,10.,Color("ebb075")],[4.,12.,COLOR],[4.,6.,Color("f5c289")],[2.,2.,PAPERLINE]]:
		var pts=PackedVector2Array()
		for m in contour:
			var off=pair[0]
			pts.append(actual(m.x,m.y*clampf(1.-off/117.,.28,1.)+off))
		rimmed.append([pts,pair[2],pair[1]])

func film():
	# Centre the illustrated feed port behind the brass sleeve.
	draw_tex("pipecheek20",-282.,-108.,1906.,1073.,Color("d6e2f8"))

func ridge():
	prepare()
	for path in rimmed:g.draw_polyline(path[0],path[1],path[2],true)
	# These highlights sit on the edge of the sleeve. The local depth is also
	# used by the probe and the shadows. No flat bar substitution in close-up.
	for v in [[-639.,52.],[-485.,90.],[-409.,14.],[-186.,24.],[-126.,64.],[38.,21.],[139.,83.],[411.,26.],[595.,115.],[743.,13.]]:
		var s=v[0]
		var w=v[1]
		poly([actual(s,8.),actual(s+w,8.),actual(s+w-32.,42.),actual(s-29.,42.)],fade(PAPERLINE,.26))
	for v in [-591.,-421.,-59.,213.,566.,715.]:
		g.draw_line(actual(v,6.),actual(v-17.,44.),fade(Color("582a3f"),.72),2.,true)
		g.draw_line(actual(v+4.,6.),actual(v-13.,44.),fade(PAPERLINE,.38),1.7,true)
	for s in [-540.,-185.,263.,456.]:
		for j in range(4):
			var a=s+j*8.
			g.draw_line(actual(a,24.+sin(j)*6.),actual(a+1+j*1.7,31.+j*1.7),fade(Color("5a3040"),.34),2.,true)
	for i in [-1,1]:
		var u=HALF*EXTENT+i*OFFSET
		var p=actual(u,6.)
		disc(p.x,p.y,12.,Color("633442"))
		circle(p.x,p.y,12.5,PAPERLINE,2.)
		circle(p.x-.8,p.y-.4,8.,Color("371f32"),1.9)
		g.draw_line(actual(u,22.),actual(u,43.),COLOR,2.5,true)
		g.draw_line(actual(u-6.,22.),actual(u-6.,33.),COLOR,1.6,true)
		g.draw_line(actual(u+3.,22.),actual(u+3.,43.),PAPERLINE,1.3,true)

func lay(x,u,k,b,quiet=false):
	var m=g.gauge
	var side=supported(x)
	if side!=0:u=minf(u,.81)
	var a=angle(x)
	var c=pivot(x,u)
	var at=projected(c)
	var scale=cam_scale
	var rot=cam_rotation+a
	var depth=depth_at(x)
	var ok=side==0 and u>.986
	var on_surface=b.get("curve",{}).get("ref",true)
	for i in [-1,1]:
		var p=footprint(x,i)
		var tangent=a+OFFSET*i/R
		if k>.92:
			g.draw_set_transform(projected(p+Vector2(.0,2.)),tangent+cam_rotation,Vector2(1.,.22)*scale)
			disc(0,0,22.,fade(COLOR,(.18+.58*u)))
			transform()
		if quiet or m.busy() or b.step==6:continue
		var edge=side==i
		var matching=is_empty_area(x) if not on_surface else absf(x-m.RIGHT)<m.TOLERANCE
		var tone=RED if edge else (MINT if matching else SUN)
		var toe=c+Vector2(ARM*i,112.*ARM/m.TOE).rotated(a)
		var surface=actual(arc_coord(x)+i*OFFSET,depth_at(x+i*OFFSET/EXTENT))
		if surface.distance_to(toe)>9.:
			g.draw_dashed_line(toe,surface,fade(tone,.74),1.7,7.)
		circle(surface.x,surface.y,16,tone,1.9)
		if edge:dia(surface.x,surface.y+28,6.,RED)
	# The support chord is lower than the undamaged crown. The probe reaches
	# the actual surface by travelling depth minus sagitta past the chord.
	m.shell(at.x,at.y,u,b,(depth-UNIT)*scale,k,scale,rot,asin(ARM/R))
	if k>.6:
		g.draw_set_transform(at,rot,Vector2.ONE*scale)
		var val=(depth/UNIT)-(0. if on_surface else 1.)
		if b.step==6:val=float(b.reads[1])
		elif m.just_read>=.0:val=m.just_read
		m.dial(.0,.0,24.*u*val,LIT if on_surface else SUN,true,smoothstep(.82,.99,u) if not side else .0)
		g.draw_set_transform(Vector2.ZERO)
	m.grip.grasp(at,scale,rot,false)
	if quiet or m.busy():return
	if b.step!=6:
		hit("g_handle",c.x-201,c.y-79,402,192)
		if not m.grabbed and u<.87:
			for i in [-1.,1.]:
				var pp=c+m.grip.pad(i).rotated(a)
				circle(pp.x,pp.y,19.,SUN if g.keyboard and g.focus_id=="g_handle" else LIT,2.5 if g.keyboard else 1.5)
				disc(pp.x,pp.y,3.,LIT)
			var from=c+Vector2(.0,78.).rotated(a)
			var to=c+Vector2(.0,115.).rotated(a)
			g.draw_line(from,to,LIT,2.,true)
			g.draw_line(to,to+Vector2(-7.,-9.).rotated(a),LIT,2.,true)
			g.draw_line(to,to+Vector2(7.,-9.).rotated(a),LIT,2.,true)
	if side!=0 and (m.flash>0. or m.grabbed):
		m.grip.badge(c+Vector2(.0,-99.),"基准悬空",RED,23)
	elif ok:
		var n="%.2f mm"%float(b.reads[1]) if b.step==6 else ("同径基准" if is_empty_area(x) and on_surface else "两足着面")
		m.grip.badge(c+Vector2(.0,-101.),n,LIT,26)

func labels(x,b):
	var ref=b.get("curve",{}).get("ref",true)
	var can=b.step!=6
	for i in range(3):
		var aim=ORIGIN+(i-1)*HALF
		var p=contact(aim)
		var focus=g.keyboard and g.focus_id==KEY[i]
		var slot=actual(arc_coord(aim),213.)
		var px=slot.x+(i-1)*68.
		var chosen=absf(x-aim)<g.gauge.TOLERANCE
		var hot=hit(KEY[i],px-109,p.y-24.,218.,slot.y-p.y+80,can)
		var color=LIT if chosen or hot else PAPER
		g.draw_line(p+Vector2(.0,85.),Vector2(px,slot.y-14.),fade(color,.58),1.35,true)
		dia(px,slot.y-9.,5,color,chosen)
		if focus:
			g.draw_arc(CENTER,R-197.,-PI*.5+(px-BASE_X)/970.-.045,-PI*.5+(px-BASE_X)/970.+.045,18,SUN,3.,true)
			circle(p.x,p.y,24.,SUN,2.5)
		center(NAMES[i] if i!=1 or not ref else "弧差已校正",px-112.,slot.y+30.,224.,21,color,"bold")
	if ref:
		for j in [-1.,1.]:
			var t=footprint(g.gauge.RIGHT,j)
			ln(t.x,t.y+60,t.x,t.y+88,GOLDEN,1.6)
			center("旧印",t.x-46,t.y+114,92,18,GOLDEN,"bold")


func scene(x,u,k,b,quiet=false):
	film()
	gradient(0,0,W,223,fade(DEEP,.89),fade(DEEP,.0))
	set_camera(Vector2.ZERO,1.)
	ridge()
	if not quiet:
		# A translucent shadow follows the inside radius. In particular, cover
		# the ceramic highlight that otherwise cuts across all three labels.
		for j in range(7):
			g.draw_arc(CENTER,R-126.-j*13.,-PI*.5-.62,-PI*.5+.62,80,fade(Color("071129"),.25 if j in [0,6] else .63),25.,true)
		labels(x,b)
	g.draw_set_transform(Vector2.ZERO)
	lay(x,u,k,b,quiet)

func insert(x,b,wrong,t):
	var a=angle(x)
	var pivot_on=pivot(x,1.)
	var zoom=1.48+.075*t
	var c=Vector2(800.,337.)
	set_camera(c-pivot_on.rotated(-a*.34)*zoom,zoom,-a*.34)
	film()
	ridge()
	g.draw_set_transform(Vector2.ZERO)
	lay(x,1.,1.,b,true)
	if wrong:
		var sx=1232. if x<ORIGIN else 80.
		var mm=depth_at(x)/UNIT
		gradient(sx-20,149,322,188,fade(DEEP,.97),fade(DEEP,.28),true)
		txt("另一个测点",sx,197,21,SUN,"bold")
		txt("约 %.1f mm"%mm,sx,253,33,PAPER,"bold")
		fit("这处没有成对的旧印",sx,309,283,19,SUN)
		for i in [-1,1]:
			var p=projected(footprint(x,i))
			var match_at=projected(footprint(g.gauge.RIGHT,i))
			circle(p.x,p.y,30.,SUN,2.)
			if match_at.x>65 and match_at.x<1490:
				circle(match_at.x,match_at.y,24.,MINT,2.)
				center("旧印",match_at.x-44.,match_at.y-36.,88.,19,MINT,"bold")

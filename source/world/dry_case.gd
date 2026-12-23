extends "res://world/binder.gd"
# This tray swings out of the shelf. The indigo humidity shutter protects
# the two supports; it slides separately after the tray has tipped forward.
const TOP=Vector2(148.,146.)
const MATTE=Color("172042")
const PAINT=Color("d8deee")
const LIP=Color("a6a0bc")
const HONEY=Color("f9c775")
const GLASS=Color("416894")
const GRAPHITE=Color("212445")
const BRUSH=Color("a36133")
const SILVER=Color("b2c9e3")
const SIZE=Vector2(1859.,846.)
const SADDLE=Rect2(79,261,535,187)
const HANDLE=Vector2(1010.,568.)
const TRAVEL=61.

static func thumb(u):
	return (HANDLE+Vector2(0.,TRAVEL*smoothstep(0.,1.,u)))/SIZE

func shelf(r,pull,hue=Color.WHITE):
	# Registered section of the drawer in the original background.
	# One scale factor for body, tool, scratch and the hand rest.
	var sc=r.size/SIZE
	g.draw_set_transform(r.position,.0,sc)
	var p=clampf(pull,.0,1.)
	var dy=p*20.
	var x=953.
	var y=530.
	var hull=[Vector2(947.,530.),Vector2(1268.,530.),Vector2(1268.,649.),Vector2(951.,648.)]
	poly(hull,MATTE*hue)
	var pt=Vector2(x+7.,y+6.)
	var th=17.+TRAVEL*p
	var lip_y=y+th
	var tray=[pt,pt+Vector2(287.,0.),Vector2(1264.,lip_y+1),Vector2(952.,lip_y+1)]
	poly(tray,Color("252444")*hue)
	if p>.01:
		poly([pt,pt+Vector2(7,2),Vector2(965.,lip_y+3.),Vector2(952.,lip_y+3.)],LIP*hue)
		poly([pt+Vector2(284.,1),pt+Vector2(288.,1),Vector2(1264.,lip_y+2.),Vector2(1251.,lip_y+2.)],PAINT*hue)
		for i in range(3):
			var h=(th-7.)/3.
			var v=y+6.+i*h
			ln(967.,v,1249.+i,v,Color("413e61")*hue,1.)
		# Dry pocket tilts up. The date book never sits inside the drawer.
		if p>.124:
			var yp=y+10.+p*12.
			var flat=lip_y-(yp+11.*p)
			var alpha=smoothstep(.124,.465,p)
			var light=fade(hue,alpha)
			edge(977.,yp-10.*p,73.,flat+3.*p,7.,fade(Color("394266")*hue,alpha),fade(BRONZE*hue,alpha))
			edge(981.,yp-7.*p,65.,flat-2.*p,6.,fade(Color("161431")*hue,alpha))
			# The tilted tray is a four-corner projection of the full plate.
			# A separate icon here used to lack the stops and spring clips.
			var socket=PackedVector2Array([Vector2(983.,yp-8.*p),Vector2(1045.,yp-8.*p),Vector2(1050.,yp+32.*p),Vector2(978.,yp+32.*p)])
			var uv=PackedVector2Array()
			for v in [Vector2(147.,173.),Vector2(736.,219.),Vector2(630.,777.),Vector2(44.,742.)]:
				uv.append(v/Vector2(1672.,941.))
			g.draw_polygon(socket,PackedColorArray([light]),uv,g.tex("brass"))
			outline(socket,fade(MATTE*hue,alpha),1.2)
			# Tilted storage planes for the two dishes above the service rail.
			for n in 2:
				var cx=1103.+n*96.
				var cy=yp+11.*p
				var top=Color("dbc5af") if n==0 else Color("3b6484")
				g.draw_set_transform(r.position+Vector2(cx,cy)*sc,0.,sc*Vector2(1.,maxf(.047,.337*p)))
				disc(0,6,46.,fade(MATTE*hue,alpha))
				disc(0,0,43.,fade(top*hue,alpha))
				circle(0,0,36.,fade(GRAPHITE*hue,alpha),1.8)
				g.draw_arc(Vector2.ZERO,41.,3.4,5.08,30,light,2.2,true)
				g.draw_set_transform(r.position,.0,sc)
	var face=[Vector2(x-1.,lip_y),Vector2(x+313.,lip_y),Vector2(x+313.,648.+dy),Vector2(x-1.,648.+dy)]
	poly(face,LIP*hue)
	outline(face,MATTE*hue,1.6)
	poly([face[1],face[2],Vector2(1188.,648.+dy)],Color("565f87")*hue)
	poly([face[0],Vector2(x+185.,lip_y),Vector2(x+33.,648.+dy),face[3]],fade(PAINT*hue,.29))
	ln(x,lip_y+1.,x+311.,lip_y+1.,Color("fbd9ad")*hue,3.4)
	ln(x+3.,lip_y+5.,x+3.,644.+dy,PAINT*hue,2.)
	ln(x,646.+dy,x+310.,646.+dy,GRAPHITE*hue,2.)
	# A left-hand recess keeps the palm off the measuring surfaces.
	var cy=lip_y+21.
	edge(969.,cy-11.,82.,22.,10.,BRUSH*hue,PAINT*hue)
	edge(971.,cy-9.,78.,18.,8.,MATTE*hue)
	ln(977.,cy+5.,1034.,cy+5.,Color("a97455")*hue,1.)
	# Thumb coin and two tactile ribs are visible with the HUD hidden.
	edge(993.,cy-6.,34.,12.,5.,Color("874433")*hue,HONEY*hue)
	for j in 8:
		ln(998.+3.5*j,cy-4.,997.+3.5*j,cy+4.,HONEY*hue,1.36)
	ln(1057.,cy+2.,1075.,cy+2.,fade(PAINT*hue,.82),1.)
	for n in 2:ln(1062.+n*4.,cy+5.,1065.+n*4.,cy+9.,fade(GRAPHITE*hue,.64),1.3)
	if p<.119:
		var sight=Vector2(1013.,lip_y+64.)
		edge(sight.x-41.,sight.y-16.,82.,32.,12.,MATTE*hue,BRUSH*hue)
		image_part("brass",Rect2(170.,246.,489.,188.),Rect2(sight.x-28.,sight.y-10.,56.,20.),hue)
		ln(sight.x-28.,sight.y+10.,sight.x-13.,sight.y-11.,fade(PALE*hue,.55),3.4)
		ln(sight.x-21.,sight.y+10.,sight.x-6.,sight.y-11.,fade(PALE*hue,.32),1.4)
		# The sight is carried by the front. Its shutter closes as the
		# entire tray turns out, so the instrument is never duplicated.
		if p>.0:
			edge(sight.x-42.,sight.y-17.,84.,34.,13.,fade(LIP*hue,smoothstep(.0,.119,p)))
	restore()

func tongue(p,z,a,shade=Color.WHITE):
	var side=Vector2.RIGHT.rotated(a)*z
	var down=Vector2.DOWN.rotated(a)*z
	var pts=PackedVector2Array()
	for v in [Vector2(-71,-9),Vector2(-42,-21),Vector2(43,-21),Vector2(71,-9),Vector2(49,13),Vector2(18,20),Vector2(-17,20),Vector2(-49,13)]:
		pts.append(p+side*v.x+down*v.y)
	poly(pts,Color("b87038")*shade)
	outline(pts,Color("ffd68d")*shade,2.4*z)
	poly([pts[0],pts[1],pts[2],pts[3],p+side*27.,p-side*46.],HONEY*shade)
	path([pts[0],pts[1],pts[2]],PAINT*shade,3.2*z)
	var diamond=[p-down*16.,p+side*10.,p+down*17.,p-side*10.]
	poly(diamond,Color("92283a")*shade)
	outline(diamond,GRAPHITE*shade,1.4*z)
	poly([diamond[0],p,diamond[3]],Color("fa8662")*shade)
	for i in [-1.,1.]:
		var u=side*i
		path([p+u*37.-down*10.,p+u*47.-down*3.,p+u*38.+down*7.],Color("664029")*shade,3.5*z)

func rail(u,t):
	var top=TOP.lerp(Vector2(-2.,712.),t)
	var end=Vector2(696.,194.).lerp(Vector2(636.,764.),t)
	return top.lerp(end,u)
func shutter_part(t0,t1,col):
	var points=[rail(0.,t0),rail(1.,t0),rail(1.,t1),rail(0.,t1)]
	poly(points,col)
	path([points[0],points[1]],Color("ceb483"),2.4)
	path([points[0],points[3],points[2]],fade(MATTE,.75),6.1)
	for turn in [0,1]:
		var x=.54+.12*turn
		poly([rail(x,t0),rail(x+.086,t0),rail(x+.015,t1),rail(x-.071,t1)],fade(SILVER,.13 if turn else .24))
func canopy(progress,hot):
	if progress>=.999:return
	var top=lerpf(.0,.998,progress)
	# Each nested slat retracts only after its predecessor reaches it.
	for n in [2,1,0]:
		var t0=top+(.999-top)*n/3.
		var t1=top+(.999-top)*(n+1)/3.
		if t1-t0<.004:continue
		shutter_part(t0,t1,fade(Color("26365d"),.47 if n==0 else .89))
		var first=rail(.038,t0)
		var last=rail(.962,t0)
		path([first,last],SILVER,3.3)
		g.draw_line(first+Vector2(-1,4.),last+Vector2(-1,4.),MATTE,3.1,true)
	var p=rail(.5,minf(.94,top+.066))
	var z=clampf((1.-progress)*3.,.0,1.)
	if z<.05:return
	place(p,.087,z)
	edge(-94,-32,188,69,31,MATTE,BRONZE)
	edge(-73,-21,146,44,20,Color("100f26"))
	tongue(Vector2.ZERO,1.,.0)
	if hot:ln(-79.,36.,78.,36.,MINT,3.6)
	restore()

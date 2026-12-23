extends "res://world/binder.gd"
# Orthographic surface of a lenticular brass chassis. Each longitudinal
# insert is fixed in polar coordinates on the SAME solid. A face disappears
# at the tangent instead of being turned into a thin, flat scaling of a PNG.
const SHELL=Color("ede2d3")
const WEDGE=Color("6c657e")
const DYE=Color("14132f")
const GILT=Color("e2ad55")
const SUNLIT=Color("fff4dc")
const COPPER=Color("8c492b")
const DEEPSEA=Color("143744")
const ORANGE=Color("f38129")
const RAD=394.
var roll=.0
var home=false
var home_angle=0.
var amp=134.
var tilt=.0
var dark=Color("322953")
func meridian(u):
	return amp*pow(maxf(.0001,1.-u*u),.88)

func project(u,theta):
	var delta=clampf(theta-roll,-PI*.5,PI*.5)
	return Vector2(u*RAD,meridian(u)*sin(delta)+tilt*u)

func shell_slice(x1,x2,theta1,theta2,ink,edgec=Color.TRANSPARENT,tiles=32):
	if theta1-roll>=1.565 or theta2-roll<=-1.565:return
	var front=PackedVector2Array()
	var rear=PackedVector2Array()
	for i in range(tiles+1):
		var u=lerpf(x1,x2,float(i)/tiles)
		front.append(project(u,theta1))
		rear.append(project(u,theta2))
	rear.reverse()
	front.append_array(rear)
	if front.size()>2 and absf(front[0].y-front[-1].y)+absf(front[tiles].y-front[tiles+1].y)>.001:
		poly(front,ink)
		if edgec.a>.01:outline(front,edgec,2.)

func seam(u1,u2,t,c,weight=1.8):
	if absf(t-roll)>PI*.5:return
	var pts=PackedVector2Array()
	for i in 29:pts.append(project(lerpf(u1,u2,float(i)/28.),t))
	path(pts,c,weight)

func link(pts,ink,rim=Color.TRANSPARENT):
	# Clip a convex material inset in unwrapped angle space. Project the
	# intersections on the limb as well, not merely the vertices.
	var p=pts
	for sign_ in [-1.,1.]:
		if p.size()<3:return
		var r=[]
		var a=p[-1]
		for b in p:
			var ia=(a.y-roll)*sign_<=PI*.5
			var ib=(b.y-roll)*sign_<=PI*.5
			if ia!=ib:
				var m=roll+PI*.5*sign_
				r.append(Vector2(lerpf(a.x,b.x,(m-a.y)/(b.y-a.y)),m))
			if ib:r.append(b)
			a=b
		p=r
	if p.size()<3:return
	var pts2=PackedVector2Array()
	var prev=p[-1]
	for cur in p:
		var n=maxi(1,ceili(14.*absf(cur.x-prev.x)+5.*absf(cur.y-prev.y)))
		for j in n:
			var st=prev.lerp(cur,float(j)/n)
			var spot=project(st.x,st.y)
			if pts2.is_empty() or spot.distance_squared_to(pts2[-1])>.02:pts2.append(spot)
		prev=cur
	if pts2.size()>2 and not Geometry2D.triangulate_polygon(pts2).is_empty():
		poly(pts2,ink)
		if rim.a>.001:outline(pts2,rim,1.55)

func plate(c,a,b,c1,c2):
	if absf(c-roll)>2.0:return
	shell_slice(-.884,.884,c-a,c+a,DYE)
	shell_slice(-.843,.843,c-b,c+b,c1)
	seam(-.825,.825,c-b,c2,3.)
	seam(-.63,.41,c+b-.024,c2,1.2)
	for side in [-1.,1.]:
		var pt=[Vector2(side*.478,c+.167),Vector2(side*.569,c-.138),Vector2(side*.8,c-.284),Vector2(side*.992,c-.02),Vector2(side*.825,c+.28)]
		link(pt,GILT,DYE)
		link([pt[0],pt[1],pt[2],Vector2(side*.585,c-.052)],SUNLIT)
		link([pt[0],pt[3],pt[4]],COPPER)
		link([pt[1],pt[2],pt[3],Vector2(side*.67,c-.15)],Color("ffdc95"))
		seam(side*.57,side*.93,c-.11,SUNLIT,2.)

func diamond(c):
	link([Vector2(-.041,c),Vector2(.0,c-.18),Vector2(.041,c),Vector2(.0,c+.18)],Color("ad2441"),DYE)
	link([Vector2(-.039,c),Vector2(.0,c-.16),Vector2(.0,c+.115)],Color("ff7550"))
	link([Vector2(.039,c),Vector2(.0,c+.15),Vector2(-.017,c+.06)],Color("541b34"))

func ferrule(u,c,r):
	var f=cos(c-roll)
	if f<.085:return
	var p=project(u,c)
	var a=[]
	for i in 32:
		var angle=TAU*i/32.
		a.append(p+Vector2(cos(angle),f*sin(angle))*r)
	poly(a,GILT)
	outline(a,DYE,2.7)
	var b=[]
	for v in a:b.append(p+(v-p)*.74)
	poly(b,Color("7f4736"))
	var d=[]
	for v in b:d.append(p+(v-p)*.78)
	poly(d,DYE)
	path([a[16],a[18],a[21],a[23]],SNOW,2.1)
	if f>.2:disc(p.x,p.y,3.25*f,Color("697aa8"))

func bottom_hatch():
	var c=-PI if home else PI*.5
	shell_slice(-.935,.935,c-.492,c+.492,DYE)
	shell_slice(-.905,.905,c-.443,c+.443,dark)
	for side in [-1.,1.]:
		var k=[Vector2(side*.068,c),Vector2(side*.11,c-.209),Vector2(side*.211,c-.322),Vector2(side*.34,c-.3),Vector2(side*.64,c-.32),Vector2(side*.817,c-.44),Vector2(side*.816,c+.46),Vector2(side*.68,c+.29),Vector2(side*.38,c+.277),Vector2(side*.217,c+.304),Vector2(side*.104,c+.187)]
		link(k,SHELL,DYE)
		link([k[0],k[2],k[4],Vector2(side*.29,c-.15)],SNOW)
		link([k[0],Vector2(side*.26,c-.03),Vector2(side*.72,c+.02),k[7],k[9],k[10]],Color("b4a7b7"))
		seam(side*.073,side*.83,c,DYE,2.2)
		seam(side*.23,side*.62,c+.043,SNOW,2.)
		var u=side*.818
		shell_slice(u-.062,u+.062,c-.46,c+.46,WEDGE,DYE,6)
		shell_slice(u-.054,u+.04,c-.36,c+.27,Color("eadbd2"),Color.TRANSPARENT,6)
		seam(u-.05,u+.024,c-.21,SNOW,2.4)
	ferrule(.0,c,24.)
	for j in [-.081,.081]:seam(j-.008,j+.008,c,Color("9fedef"),3.)

func household_tab():
	# One fixed raised key on the near long edge. The underside starts
	# uppermost. Use the true thickness of the key, including past the rim.
	var v=Vector2(0.,-cos(home_angle))
	var t=Vector2(0.,sin(home_angle))
	var point=func(u,proud,side):
		return Vector2(u*RAD,tilt*u)+v*(174.*pow(1.-u*u,.88)+proud)+t*side
	var a=point.call(-.733,2.,14.)
	var b=point.call(-.528,2.,14.)
	var c=point.call(-.492,21.,-14.)
	var d=point.call(-.681,21.,-14.)
	var e=point.call(-.734,2.,-14.)
	var f=point.call(-.531,2.,-14.)
	var h=point.call(-.681,21.,14.)
	var m=point.call(-.492,21.,14.)
	var cap=[d,c,m,h]
	var face=[e,f,c,d] if home_angle>PI*.5 else [a,b,m,h]
	for band in [face,cap]:
		if not Geometry2D.triangulate_polygon(band).is_empty():
			poly(band,ORANGE if band==face else Color("ffb047"))
			outline(band,DYE,2.4)
	path([d,c],Color("ffe0b4"),2.)
	for u in [.36,.65]:
		var start=face[0].lerp(face[1],u)
		var end_=d.lerp(c,u)
		path([start,end_],DYE,2.8)
func display(center_,w,angle,little=false):
	roll=clampf(angle,.0,PI)
	home=little
	tilt=sin(angle*2.)*(-7.)
	amp=(154. if home else 134.)+15.*sin(roll)
	if home:
		home_angle=clampf(angle*2.,.0,PI)
		# Elliptical section projected about the long axis. Under roll,
		# apparent radius and visible longitude change together.
		var ellipse=Vector2(174.*cos(home_angle),-60.*sin(home_angle))
		roll=ellipse.angle()
		amp=ellipse.length()
	dark=DEEPSEA if home else Color("272347")
	var sc=w/(2.*RAD)
	place(center_+Vector2(4.,13.),0.,sc)
	shell_slice(-.998,.998,roll-PI*.5,roll+PI*.5,fade(DYE,.72))
	place(center_,0.,sc)
	shell_slice(-.998,.998,roll-PI*.5,roll+PI*.5,dark)
	shell_slice(-.993,.993,roll-1.37,roll+1.395,WEDGE)
	shell_slice(-.979,.979,roll-1.28,roll+.918,SHELL)
	shell_slice(-.93,.93,roll-1.16,roll-.72,SUNLIT)
	shell_slice(.28,.74,roll+.50,roll+1.155,Color("b5aab6"))
	for c in ([-PI*.29,-PI*.68] if home else [PI*.25,PI*.75]):
		seam(-.973,.973,c,WEDGE,2.8)
		seam(-.862,.648,c+.042,SNOW,1.9)
	if absf(roll)<1.96:
		plate(.0,.485,.395,Color("bc6326") if home else Color("353469"),Color("a5818f"))
		link([Vector2(-.33,.318),Vector2(.09,-.38),Vector2(.346,-.38),Vector2(-.06,.318)],Color("eba143") if home else Color("575896"))
		link([Vector2(.12,-.324),Vector2(.3,-.33),Vector2(.125,-.221)],Color("fffad4") if home else Color("b9dcef"))
		if not home:diamond(-.64)
	bottom_hatch()
	if not home and roll>PI*.5-.42:
		plate(PI,.269,.203,COPPER,Color("eca264"))
		if not home:diamond(PI+.68)
	if home:household_tab()
	for j in [-1.,1.]:
		var x=RAD*j*.94
		var y=tilt*j*.94
		disc(x,y,18.8,DYE)
		peg(x,y,16.,Color("ccc0b5") if home else BRONZE)
		var v=Vector2.from_angle(roll)*10.8
		path([Vector2(x,y)-v,Vector2(x,y)+v],Color("825642"),3.3)
		g.draw_arc(Vector2(x,y),19.9,-1.5,2.,15,Color("ffedc7"),1.5,true)
	restore()

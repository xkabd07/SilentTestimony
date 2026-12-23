extends "res://world/binder.gd"
# Fitted to the clear hole of aperture22. The backing stays put while the
# rotating analyser turns in its detent. The index is read from the rim.
const AXIS=Vector2(621.,632.)
const RADIUS=593.
const ARC=-PI*.5
const BLUE=Color("173462")

func draw_at(p,r,u,focus=false):
	var z=r/104.
	var c=MINT if focus else BRONZE
	# A bezel has no opaque backing. Keep both the teaching specimen and
	# the handheld axis lines visible through the moving aperture.
	circle(p.x+3.*z,p.y+7.*z,r-4.*z,fade(BACK,.51),27.*z)
	circle(p.x,p.y,r-4.*z,BACK,32.*z)
	circle(p.x,p.y,r+10.*z,c,1.5*z)
	for j in range(2):
		var a=PI*j+ARC
		var to=p+Vector2.from_angle(a+ARC)*(r+5.*z)
		g.draw_arc(p,r+5.*z,a+ARC,a,32,fade(c,.66),2.*z,true)
		for k in range(1,9):
			var d=Vector2.from_angle(a+ARC*k/9.)
			g.draw_line(p+d*(r+4.*z),p+d*(r+9.*z),c,z,true)
		disc(to.x,to.y,4.2*z,c)
		disc(to.x,to.y,1.86*z,SNOW)
	var red=p+Vector2.from_angle(ARC*(1.+u))*(r+4.*z)
	disc(red.x,red.y,3.9*z,Color("7e292f"))
	disc(red.x,red.y,2.6*z,Color("ff876e"))
	place(p,ARC*u,r/RADIUS)
	image_part("aperture22",Rect2(Vector2.ZERO,Vector2.ONE*1254.),Rect2(-AXIS,Vector2.ONE*1254.))
	restore()

func viewer(p,r,u,h):
	# The dial beside the forensic slides shows the analyser direction.
	# Actual optical plates sit under the covers of the two slides.
	place(p,ARC*u,r/RADIUS)
	disc(0.,0.,436.,Color("25447b"))
	for j in range(-8,9):
		var y=j*46.
		var x=sqrt(424.*424.-y*y)
		ln(-x,y,x,y,Color("81bacc"),8.)
	ln(-385.,.0,385.,.0,Color("f0d4ac"),14.)
	disc(.0,.0,62.,BLUE)
	circle(.0,.0,39.,PULP,8.)
	restore()
	draw_at(p,r,u,h)

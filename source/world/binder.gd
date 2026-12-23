extends "res://ui/ink.gd"
# Geometry and material language shared by the port's optical custody tools.
const PULP=Color("f1eadc")
const TINT=Color("272c50")
const NIB=Color("272642")
const INK2=Color("414e6a")
const EMBOSS=Color("c5bdaf")
const FAINT=Color("c8c4bb")
const VERMILION=Color("a93937")
const SEA=Color("14615b")
const EDGE=Color("75513e")
const SNOW=Color("fffcf1")
const UMBER=Color("825125")
const LENS=Color("86e9ef")
const JADE=Color("1f454a")
const BRONZE=Color("d6a36c")
const BACK=Color("0a162c")
const ACCENT=[Color("1265aa"),Color("ac403a"),Color("916017")]
func restore():
	g.draw_set_transform(Vector2.ZERO)
func place(p,a=.0,f=1.):
	g.draw_set_transform(p,a,Vector2(f,f))
func env(asset,shade=.0):
	photo(asset,Rect2(0,0,W,H))
	if shade>0.: rect(0,0,W,H,fade(BACK,shade))
	gradient(0,0,W,171,fade(DEEP,.94),fade(DEEP,.0))
	gradient(0,693,W,207,fade(DEEP,.0),fade(DEEP,.98))
func path(points,col,width=1.6):
	g.draw_polyline(PackedVector2Array(points),col,width,true)
func outline(points,col,width=1.6):
	var pts=PackedVector2Array(points)
	pts.append(pts[0])
	path(pts,col,width)
func cut(x,y,w,h,r):
	return [Vector2(x+r,y),Vector2(x+w-r,y),Vector2(x+w,y+r),Vector2(x+w,y+h-r),Vector2(x+w-r,y+h),Vector2(x+r,y+h),Vector2(x,y+h-r),Vector2(x,y+r)]
func edge(x,y,w,h,r,col,rim=Color.TRANSPARENT):
	var q=cut(x,y,w,h,minf(r,minf(w,h)*.5))
	poly(q,col)
	if rim.a>0.: outline(q,rim,1.4)
func peg(x,y,r,c=BRONZE):
	disc(x+1,y+3,r+1.6,fade(BACK,.6))
	disc(x,y,r,c)
	disc(x,y,r*.64,tint(c,.48))
	disc(x,y+1,r*.42,c)
	g.draw_arc(Vector2(x,y),r-.7,PI*1.1,PI*1.7,12,SNOW,1.45,true)
func flake(x,y,r,c):
	g.draw_arc(Vector2(x,y),r,-1.3,4.63,68,c,1.4,true)
	g.draw_arc(Vector2(x,y),r-4.,-2.6,3.1,57,c,2.5,true)
	for k in range(6):
		var p=Vector2(x,y)+Vector2.from_angle(k*PI/3.)*(r-10.)
		disc(p.x,p.y,1.8,c)
func ticks(x,y,n,dx,c,base=3.):
	for i in n: rect(x+dx*i,y,1.4,base+(7 if i%5==0 else 3 if i%2==0 else 0),c)
func weave(x,y,w,h,c):
	# Embedded fibres run straight through the tab. Never require reading microprint.
	for i in 12:
		var ax=x+fposmod(i*213.53,w-.16*w)
		var ay=y+fposmod(i*153.77,h-8.)
		ln(ax,ay,ax+13.+7*(i%3),ay+1.-i%3,fade(c,.12),.85)
func light_strip(x,y,w,h):
	poly([Vector2(x,y+h*.58),Vector2(x+w*.63,y),Vector2(x+w,y),Vector2(x+w,y+h*.035),Vector2(x,y+h*.929)],fade(SNOW,.21))
	poly([Vector2(x,y+h*.948),Vector2(x+w,y+h*.05),Vector2(x+w,y+h*.073),Vector2(x,y+h*.96)],fade(SNOW,.19))
func shim(x,y,w,h,c,shadow=true):
	var pts=[Vector2(x+16,y),Vector2(x+w*.29,y),Vector2(x+w*.29+6,y+6),Vector2(x+w*.44,y+6),Vector2(x+w*.44+6,y),Vector2(x+w,y),Vector2(x+w,y+h-21),Vector2(x+w-22,y+h),Vector2(x,y+h),Vector2(x,y+20)]
	if shadow:
		for i in [2,1]:
			var p=PackedVector2Array()
			for v in pts: p.append(v+Vector2(3,6)*i)
			poly(p,fade(BACK,.33))
	poly(pts,c)
	outline(pts,tint(c,.64),1.)
	ln(x+17,y+1.5,x+w*.28,y+1.5,SNOW,1.6)
	ln(x+1,y+22,x+1,y+h-2,SNOW,1.3)
	weave(x+10,y+9,w-20,h-19,INK2)
func ticket(x,y,w,h,code,tone,shadow=true):
	shim(x,y,w,h,PULP,shadow)
	for j in range(6):
		ln(x+w-96+j*12.,y+17,x+w-104+j*12.,y+25,fade(tone,.97 if j%2==0 else .5),5.)
	txt(code,x+18,y+32,16,tone,"mono")
func glass(x,y,w,h,col):
	edge(x+2,y+8,w,h,16,fade(DEEP,.63))
	edge(x,y,w,h,16,col,fade(LIT,.51))
	ln(x+23,y+1,x+w*.38,y+1,PAPER,1.8)
	path([Vector2(x+w-59,y+h-2),Vector2(x+w-17,y+h-2),Vector2(x+w-2,y+h-17),Vector2(x+w-2,y+h-54)],fade(MINT,.6),2.)
func ringtab(id,label,x,y,r,enabled=true,selected=false,col=SUN):
	var hot=hit(id,x-r-4,y-r-4,2.*r+8,2.*r+8,enabled)
	var c=col if selected or hot else PALE if enabled else LINE
	disc(x+3,y+4,r+3,fade(BACK,.84))
	disc(x,y,r+3,c)
	disc(x,y,r+1,INK)
	disc(x,y,r-3,fade(c,.28 if hot else .087))
	if selected: circle(x,y,r-4,c,1.7)
	center(label,x-r,y+7,r*2,20,c,"bold")
	if hot: g.draw_arc(Vector2(x,y),r+8.,-.46,2.36,19,c,2.2,true)
	return hot
func tie(p,q,c,slack=35.0):
	var pts=PackedVector2Array()
	for i in range(23):
		var f=i/22.
		var a=p.lerp(q,f)
		a.y+=slack*4.*f*(1.-f)
		pts.append(a)
	path(pts,fade(BACK,.78),5.1)
	path(pts,c,2.3)
	disc(p.x,p.y,4.7,c)
	disc(q.x,q.y,4.7,c)
func optic_mark(p,r,c,done=false):
	disc(p.x,p.y,r+1,fade(INK,.75))
	circle(p.x,p.y,r,c,1.9)
	if done:
		path([p+Vector2(-.49,.0)*r,p+Vector2(-.14,.32)*r,p+Vector2(.5,-.39)*r],c,2.45)
	else:
		dia(p.x,p.y,r*.31,c)
		g.draw_arc(p,r+4.,-.22,1.4,20,c,2.0,true)
func seal_brand(x,y,r,memo,c):
	flake(x,y,r,c)
	center(memo,x-r,y+7,r*2,21,c,"heading")
func bottom(message,x=86.0,w=1114.0):
	if g.s.bag.note=="": fit(message,x,845,w,20,SUN,"bold")
func clock(): return g.time if g.cfg.motion else 0.0
